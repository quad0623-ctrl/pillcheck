# PillCheck

- **Package:** `kr.sianlab.pillcheck`
- **App:** Flutter (`lib/`)
- **Server:** Python scripts (`server/scripts/`) — weights **not** in Git
- **Local models:** `C:\Users\USER\PillCheck_AI_Project\runs\` (or Elice bucket)

## Run (Windows desktop — camera 없음)

```powershell
cd C:\Users\USER\pillcheck
flutter pub get
flutter run -d windows
```

## Run (Android phone / emulator)

```powershell
cd C:\Users\USER\pillcheck
flutter pub get
flutter devices
flutter run -d android
```

## Release AAB (Play Console)

```powershell
flutter build appbundle --release
```

Output: `build\app\outputs\bundle\release\app-release.aab`

> Play Store 업로드 전 **upload keystore** 설정 필요 (현재 debug 서명).

## API (later)

```powershell
flutter run --dart-define=PILLCHECK_API_URL=https://your-server --dart-define=PILLCHECK_MOCK=false
```

## Android toolchain (flutter doctor 경고)

Android Studio → SDK Manager → **Android SDK Command-line Tools** 설치 후:

```powershell
flutter doctor --android-licenses
```

## Folder layout

```
C:\Users\USER\pillcheck\     ← this app
D:\PillCheck_AI_Project\
  code\scripts\              ← product_infer.py 등
  runs\                      ← .keras / .pt
  docs\                      ← Drug_names.csv
```
