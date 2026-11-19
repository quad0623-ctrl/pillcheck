#!/usr/bin/env bash
# Put the 식약처 DUR key (data.go.kr) into /opt/pillcheck/.env without showing it on screen,
# then restart the server. Run it yourself in an SSH window: the key never goes through chat or files.
#   bash 02_set_dur_key.sh
set -euo pipefail
ENV=/opt/pillcheck/.env
SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO=sudo

read -rsp "PC_DUR_KEY (data.go.kr 일반 인증키, 입력이 화면에 보이지 않음): " KEY; echo
[ -n "$KEY" ] || { echo "빈 값입니다. 다시 실행하세요."; exit 1; }

$SUDO sed -i '/^PC_DUR_KEY=/d' "$ENV"
printf 'PC_DUR_KEY="%s"\n' "$KEY" | $SUDO tee -a "$ENV" >/dev/null
unset KEY
$SUDO chown pillcheck:pillcheck "$ENV"
$SUDO chmod 600 "$ENV"
$SUDO systemctl restart pillcheck

printf "restarting"
for _ in $(seq 1 72); do
  curl -sf http://127.0.0.1:8000/v1/health >/dev/null && break
  printf "."; sleep 5
done; echo

# DUR check from HANDOVER §7-5: 클래리트로마이신 + 심바스타틴 -> 병용금기 1건
if curl -s http://127.0.0.1:8000/v1/health | grep -q '"dur_enabled": *true'; then
  out=$(curl -s -H "Content-Type: application/json" -d '{"codes":["K-007325","K-011570"]}' http://127.0.0.1:8000/v1/dur/check)
  echo "DUR 켜짐. 병용금기 조회 결과 앞부분:"; echo "$out" | head -c 400; echo
else
  echo "DUR이 꺼져 있습니다. 키가 비었거나 서버가 읽지 못했습니다. 다시 실행해 보세요."
fi
