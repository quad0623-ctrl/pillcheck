#!/usr/bin/env bash
# HANDOVER_KO_v0.11.11 §7 checklist, plus the seconds per photo that decide the server size.
#   bash check.sh                          (on the server, against 127.0.0.1)
#   bash check.sh https://api.sianlab.kr   (public address; also checks that /docs is hidden)
#   From the PC (Cloud Run): PC_APP=<unpacked core zip>/pillcheck PC_PY=python bash check.sh <url>
set -uo pipefail
B="${1:-http://127.0.0.1:8000}"
APP="${PC_APP:-/opt/pillcheck}"
PY="${PC_PY:-$APP/venv/bin/python}"; command -v "$PY" >/dev/null || PY=python3
OUT="${TMPDIR:-/tmp}/eval.json"
export PYTHONIOENCODING=utf-8   # Windows console (cp949) cannot print eval.py's table
fail=0
ok()  { echo "  OK   $1"; }
bad() { echo "  FAIL $1"; fail=1; }

echo "== 1) health: api_version 0.11.11, models loaded, device cpu"
h=$(curl -s --max-time 300 "$B/v1/health"); echo "  $h" | head -c 400; echo   # Cloud Run: waits for a cold start
echo "$h" | grep -q '0.11.11' && ok "api_version 0.11.11" || bad "api_version"

echo "== 2) eval set: TOTALS must be exactly the HANDOVER numbers"
out=$("$PY" "$APP/eval/eval.py" --base "$B" --manifest "$APP/eval/manifest.json" --out "$OUT" 2>&1)
echo "$out" | tail -n 6
"$PY" -c 'import json,sys; t=json.load(open(sys.argv[1], encoding="utf-8"))["totals"]; sys.exit(0 if t=={"no name":2,"correct":7,"possible":2,"unscored":1,"missed":1,"WRONG":1} else 1)' "$OUT" && ok "TOTALS match" || bad "TOTALS differ from HANDOVER §7"

echo "== 3) one photo: 훼스탈플러스정 confirmed"
# relative path: curl on Windows (Git Bash) does not translate /c/... inside -F
r=$(cd "$APP/eval" && curl -s -w '\n%{time_total}' -F "image=@images/phone_wood_festal.jpg" "$B/v1/identify")
echo "$r" | head -n 1 | grep -q 'confirmed' && ok "confirmed ($(echo "$r" | tail -n 1)s)" || bad "not confirmed"

echo "== 4) official photo: 200 image/jpeg"
c=$(curl -s -o /dev/null -w "%{http_code} %{content_type}" "$B/v1/drug/K-004378/image")
[[ "$c" == "200 image/jpeg"* ]] && ok "$c" || bad "$c"

echo "== 5) DUR: enabled, 클래리트로마이신 + 심바스타틴 병용금기"
echo "$h" | grep -q '"dur_enabled": *true' && ok "DUR enabled" || bad "DUR off (run 02_set_dur_key.sh)"
d=$(curl -s -H "Content-Type: application/json" -d '{"codes":["K-007325","K-011570"]}' "$B/v1/dur/check")
n=$(echo "$d" | "$PY" -c 'import json,sys; print(len(json.load(sys.stdin).get("interactions", [])))' 2>/dev/null || echo 0)
[ "$n" -ge 1 ] && ok "병용금기 $n건" || bad "no interaction found"

echo "== 6) web pages"
for p in /ui /ui/en; do c=$(curl -s -o /dev/null -w "%{http_code}" "$B$p"); [ "$c" = 200 ] && ok "$p 200" || bad "$p $c"; done
if [[ "$B" == https://* ]]; then
  c=$(curl -s -o /dev/null -w "%{http_code}" "$B/docs"); [ "$c" = 404 ] && ok "/docs hidden (404)" || bad "/docs $c (should be 404)"
fi

echo
echo "== decision (서버이전-실행계획-ko.md 6단계): keep this server if mean <= 45 s and max <= 120 s"
echo "$out" | grep "time per photo" || true
[ $fail -eq 0 ] && echo "ALL CHECKS PASSED" || echo "SOME CHECKS FAILED"
exit $fail
