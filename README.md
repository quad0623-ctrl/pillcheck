# PillCheck



- **Package:** `kr.sianlab.pillcheck`

- **App:** Flutter (`lib/`)

- **Production server:** partner FastAPI API 0.6 (`POST /v1/identify`)
- **Legacy demo server:** 30-class Keras (`server/app/main.py`)

- **Weights:** not in Git — `C:\Users\USER\PillCheck_AI_Project\runs\` or Elice bucket



## Play Store prep



See **`docs/play-store-submission.md`** · privacy HTML: **`docs/privacy-policy.html`** (host on HTTPS for Console URL)



## Run (Android)



```powershell

cd C:\Users\USER\pillcheck

flutter pub get

flutter run -d android

```



## Release AAB



1. Create `android/key.properties` from `android/key.properties.example`  
   Upload key: `C:/Users/USER/Downloads/sign.jks` (see `keytool -list` for alias)

2. Build:



```powershell

flutter build appbundle --release `

  --dart-define=PILLCHECK_MOCK=false `

  --dart-define=PILLCHECK_API_URL=https://YOUR-SERVER `

  --dart-define=PILLCHECK_PRIVACY_URL=https://YOUR-SITE/privacy-policy.html

```



## API server (local)



```powershell

pip install -r server\requirements.txt

$env:PILLCHECK_CNN_PATH="C:\Users\USER\PillCheck_AI_Project\runs\cnn16_improve\pill_classifier_16improve.keras"

cd C:\Users\USER\pillcheck

uvicorn server.app.main:app --reload --port 8000

```



App (emulator → host PC):



```powershell

flutter run --dart-define=PILLCHECK_MOCK=false --dart-define=PILLCHECK_API_URL=http://10.0.2.2:8000

```



## Production API (cloud server)

See **`docs/server-overview.md`**. Default base URL when mock is off:

`https://api.sianlab.kr` → `POST /v1/identify` (field `image`, full photo). Server setup: `deploy/cloud/README-ko.md`.

The app also uses:

- `POST /v1/identify_sides` for the same pill's other side
- `POST /v1/dur/check` after a confirmed or user-selected result
- `GET /v1/health` for service status

```powershell
flutter run --dart-define=PILLCHECK_MOCK=false
```

Optional overrides: `PILLCHECK_IDENTIFY_PATH`,
`PILLCHECK_IDENTIFY_SIDES_PATH`, `PILLCHECK_DUR_CHECK_PATH`,
`PILLCHECK_HEALTH_PATH`, `PILLCHECK_IMAGE_FIELD`.

## Demo / Mock (internal test only)

Default `PILLCHECK_MOCK=false` uses the production API. Set
`--dart-define=PILLCHECK_MOCK=true` only for internal UI testing; the app then
shows a **Demo** badge.



## Folder layout



```

C:\Users\USER\pillcheck\          ← this repo

C:\Users\USER\PillCheck_AI_Project\runs\  ← .keras weights

```


