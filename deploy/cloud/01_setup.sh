#!/usr/bin/env bash
# PillCheck cloud server setup: Ubuntu 22.04/24.04, arm64 (Oracle A1) or x86_64 (Hetzner).
# Follows HANDOVER_KO_v0.11.11 §4 (install) and §6 (systemd, nginx), with the changes a CPU-only
# cloud server needs: Python 3.13 via uv, CPU PyTorch, Oracle's iptables, 180 s proxy timeouts,
# a request limit on the photo endpoints. HTTPS is added afterwards by 03_https.sh.
#
# Run on the server as the default sudo user (ubuntu on Oracle, root on Hetzner), with both zips
# and the SHA256SUMS.txt from this folder in the home directory:
#   bash 01_setup.sh api.sianlab.kr
set -euo pipefail

DOMAIN="${1:?usage: bash 01_setup.sh <domain>}"
HERE="$(cd "$(dirname "$0")" && pwd)"
CORE_ZIP="$HOME/pillcheck_server_v0.11.11_core.zip"
IMG_ZIP="$HOME/pillcheck_national_images_v0.11.8-001.zip"
APP=/opt/pillcheck
PY_DIR=/opt/uv-python
SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO=sudo

echo "== 1/9 zip check (SHA256 must match the files on the PC)"
[ -f "$CORE_ZIP" ] && [ -f "$IMG_ZIP" ] || { echo "missing zip in $HOME"; exit 1; }
(cd "$HOME" && sha256sum -c "$HERE/SHA256SUMS.txt")

echo "== 2/9 packages"
$SUDO apt-get update -q
$SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y -q unzip curl nginx certbot python3-certbot-nginx

echo "== 3/9 firewall (Oracle Ubuntu images reject everything except SSH)"
if command -v iptables >/dev/null && $SUDO iptables -S INPUT | grep -q -- '-j REJECT'; then
  for port in 80 443; do
    if ! $SUDO iptables -C INPUT -p tcp -m state --state NEW --dport "$port" -j ACCEPT 2>/dev/null; then
      n=$($SUDO iptables -L INPUT --line-numbers -n | awk '$2=="REJECT"{print $1; exit}')
      $SUDO iptables -I INPUT "$n" -p tcp -m state --state NEW --dport "$port" -j ACCEPT
    fi
  done
  command -v netfilter-persistent >/dev/null && $SUDO netfilter-persistent save
fi

echo "== 4/9 unpack to $APP (both zips merge into one folder)"
$SUDO mkdir -p /opt
$SUDO unzip -q -o "$CORE_ZIP" -d /opt
$SUDO unzip -q -o "$IMG_ZIP" -d /opt
id pillcheck >/dev/null 2>&1 || $SUDO useradd -r -s /usr/sbin/nologin pillcheck

echo "== 5/9 Python 3.13 (the version the package was verified on) + venv"
if ! command -v uv >/dev/null; then
  curl -LsSf https://astral.sh/uv/install.sh | $SUDO env UV_INSTALL_DIR=/usr/local/bin INSTALLER_NO_MODIFY_PATH=1 sh
fi
$SUDO env UV_PYTHON_INSTALL_DIR=$PY_DIR uv python install 3.13
$SUDO env UV_PYTHON_INSTALL_DIR=$PY_DIR uv venv --python 3.13 --allow-existing "$APP/venv"
$SUDO chmod -R a+rX "$PY_DIR"

echo "== 6/9 CPU PyTorch 2.6 + requirements-lock.txt"
PY="$APP/venv/bin/python"
$SUDO uv pip install --python "$PY" torch==2.6.0 torchvision==0.21.0 --index-url https://download.pytorch.org/whl/cpu \
  || $SUDO uv pip install --python "$PY" torch==2.6.0 torchvision==0.21.0
$SUDO uv pip install --python "$PY" -r "$APP/requirements-lock.txt"

echo "== 7/9 key file (DUR key is added by 02_set_dur_key.sh) and ownership"
[ -f "$APP/.env" ] || $SUDO cp "$APP/.env.example" "$APP/.env"
$SUDO chown -R pillcheck:pillcheck "$APP"
$SUDO chmod 600 "$APP/.env"

echo "== 8/9 systemd service (HANDOVER §6.2)"
$SUDO cp "$APP/deploy/pillcheck.service" /etc/systemd/system/pillcheck.service
$SUDO systemctl daemon-reload
$SUDO systemctl enable pillcheck >/dev/null
$SUDO systemctl restart pillcheck
printf "loading models"
for _ in $(seq 1 72); do
  curl -sf http://127.0.0.1:8000/v1/health >/dev/null && break
  printf "."; sleep 5
done; echo
curl -s http://127.0.0.1:8000/v1/health; echo

echo "== 9/9 nginx, HTTP for now (HANDOVER §6.3; timeouts raised from 90 s to 180 s for a CPU server)"
$SUDO tee /etc/nginx/pillcheck_proxy.conf >/dev/null <<'EOF'
proxy_pass http://127.0.0.1:8000;
proxy_set_header Host $host;
proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
proxy_set_header X-Forwarded-Proto $scheme;
# CPU server: a photo with several pills can take over a minute; the app waits 150 s
proxy_read_timeout 180s;
proxy_send_timeout 180s;
proxy_request_buffering on;
EOF
$SUDO tee /etc/nginx/sites-available/pillcheck >/dev/null <<EOF
# photo endpoints: 10 per minute per IP, bursts of 10 (HANDOVER §10: no auth yet)
limit_req_zone \$binary_remote_addr zone=pc_photo:10m rate=10r/m;

server {
    listen 80;
    server_name $DOMAIN;
    # photos up to 20 MB, identify_sides sends two
    client_max_body_size 45m;

    location ~ ^/v1/identify {
        limit_req zone=pc_photo burst=10 nodelay;
        limit_req_status 429;
        include /etc/nginx/pillcheck_proxy.conf;
    }
    location / {
        include /etc/nginx/pillcheck_proxy.conf;
    }
}
EOF
$SUDO ln -sf /etc/nginx/sites-available/pillcheck /etc/nginx/sites-enabled/pillcheck
$SUDO rm -f /etc/nginx/sites-enabled/default
$SUDO nginx -t
$SUDO systemctl reload nginx

echo "== warm-up photo (so the first user does not wait for the first inference, HANDOVER §6.4)"
curl -s -o /dev/null -w "warm-up: %{http_code} in %{time_total}s\n" \
  -F "image=@$APP/eval/images/phone_wood_festal.jpg" http://127.0.0.1:8000/v1/identify

echo "== memory (Oracle reclaims a free VM idle for 7 days: CPU, network AND memory all < 20%)"
free -m
pid=$(systemctl show -p MainPID --value pillcheck)
echo "pillcheck RSS: $(( $(ps -o rss= -p "$pid") / 1024 )) MB"

echo
echo "done. next: bash 02_set_dur_key.sh (type the key yourself), then bash check.sh"
