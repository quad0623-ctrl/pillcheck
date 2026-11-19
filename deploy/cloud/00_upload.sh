#!/usr/bin/env bash
# Run on THIS PC (Git Bash). Uploads the two zips and this folder's scripts to the new server.
#   bash deploy/cloud/00_upload.sh <server-ip> [user]      user: ubuntu (Oracle, default) or root (Hetzner)
set -euo pipefail
IP="${1:?usage: bash 00_upload.sh <server-ip> [user]}"
USER_NAME="${2:-ubuntu}"
KEY="$HOME/.ssh/pillcheck_server"
HERE="$(cd "$(dirname "$0")" && pwd)"
DL="/c/Users/USER/Downloads"
SSH_OPTS=(-i "$KEY" -o StrictHostKeyChecking=accept-new -o ServerAliveInterval=30)

echo "== connect"
ssh "${SSH_OPTS[@]}" "$USER_NAME@$IP" 'uname -m; . /etc/os-release; echo "$PRETTY_NAME"; df -h ~ | tail -n 1; free -m | head -n 2'

echo "== scripts"
ssh "${SSH_OPTS[@]}" "$USER_NAME@$IP" 'mkdir -p ~/pillcheck-deploy'
scp "${SSH_OPTS[@]}" "$HERE"/*.sh "$HERE/SHA256SUMS.txt" "$USER_NAME@$IP:~/pillcheck-deploy/"

echo "== zips (263 MB + 3.9 GB; time depends on the upload speed here)"
scp "${SSH_OPTS[@]}" "$DL/pillcheck_server_v0.11.11_core.zip" "$DL/pillcheck_national_images_v0.11.8-001.zip" "$USER_NAME@$IP:~/"

echo "== verify on the server"
ssh "${SSH_OPTS[@]}" "$USER_NAME@$IP" 'cd ~ && sha256sum -c ~/pillcheck-deploy/SHA256SUMS.txt'
echo "next: ssh -i $KEY $USER_NAME@$IP  then  bash ~/pillcheck-deploy/01_setup.sh api.sianlab.kr"
