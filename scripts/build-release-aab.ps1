# PillCheck release AAB — cloud server (api.sianlab.kr)
# Requires: android/key.properties + C:\Users\USER\Downloads\sign.jks

Set-Location (Split-Path -Parent $PSScriptRoot)

flutter pub get
flutter build appbundle --release `
  --dart-define=PILLCHECK_MOCK=false `
  --dart-define=PILLCHECK_API_URL=https://api.sianlab.kr `
  --dart-define=PILLCHECK_PRIVACY_URL=https://sianlab.kr/pillcheck-policy

Write-Host ""
Write-Host "AAB:" (Resolve-Path "build\app\outputs\bundle\release\app-release.aab").Path
