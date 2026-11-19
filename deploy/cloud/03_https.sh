#!/usr/bin/env bash
# HTTPS certificate for the domain (Let's Encrypt, free, renews itself).
# Run it yourself in an SSH window: certbot asks for an e-mail and asks you to accept
# the Let's Encrypt terms, so the person who owns the domain answers those questions.
# Before running: in Cloudflare, the A record (e.g. api -> server IP) must exist with the proxy OFF
# (grey cloud, "DNS only"), and http://<domain>/v1/health must answer.
#   bash 03_https.sh api.sianlab.kr
set -euo pipefail
DOMAIN="${1:?usage: bash 03_https.sh <domain>}"
SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO=sudo

echo "DNS: $(getent hosts "$DOMAIN" || echo 'not resolving yet')"
echo "this server: $(curl -s https://ifconfig.me || true)"
curl -sf "http://$DOMAIN/v1/health" >/dev/null || { echo "http://$DOMAIN/v1/health 가 아직 응답하지 않습니다 (DNS 또는 방화벽 확인)"; exit 1; }

$SUDO certbot --nginx -d "$DOMAIN" --redirect
$SUDO nginx -t && $SUDO systemctl reload nginx
curl -s "https://$DOMAIN/v1/health"; echo
echo "자동 갱신 확인:"; $SUDO certbot renew --dry-run | tail -n 3
