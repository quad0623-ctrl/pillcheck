# PillCheck — Play Store 준비 진행 정리 (2026-09-22)

이 문서는 **2026-09-22** 기준까지의 작업 결과·산출물·미완료 항목을 한곳에 모은 기록입니다.  
상세 체크리스트는 `play-store-submission.md`, 서버/API는 `server-overview.md`를 함께 보세요.

---

## 1. 앱 개요

| 항목 | 내용 |
|------|------|
| 앱명 | PillCheck |
| 패키지 | `kr.sianlab.pillcheck` |
| 스택 | Flutter 클라이언트 + FastAPI/Keras 추론 서버 |
| 공동 제작 표기 | **Team SD** (면책 바·설정·스토어 심사 메모용) |
| 프로덕션 API (Tailscale Funnel) | `https://desktop-uv0oi23.tail58aa66.ts.net` |
| 주요 엔드포인트 | `POST /v1/identify_crop` (필드 `image`), `GET /v1/health` |

### 앱 설정 (`--dart-define`)

프로덕션 AAB/APK 빌드 시 **반드시** Mock 끄기:

```powershell
cd C:\Users\USER\pillcheck
C:\src\flutter\bin\flutter.bat build appbundle --release `
  --dart-define=PILLCHECK_MOCK=false `
  --dart-define=PILLCHECK_API_URL=https://desktop-uv0oi23.tail58aa66.ts.net `
  --dart-define=PILLCHECK_PRIVACY_URL=https://sianlab.kr/pillcheck-policy.html
```

동일 옵션: `scripts/build-release-aab.ps1`

기본값 참고: `lib/config/api_config.dart` — Mock 기본 `true`, URL은 Tailscale 기본.

### 구현·문서 (저장소 내)

- API 클라이언트: `lib/services/pillcheck_api.dart`
- 앙상블 JSON 파싱: `lib/models/identify_models.dart` (+ `test/identify_models_test.dart`)
- Android `compileSdk` / `targetSdk` **36** (`android/app/build.gradle.kts`)
- README, `docs/server-overview.md`, `docs/play-store-submission.md` 갱신

---

## 2. 웹·정책 (sianlab.kr)

| URL | 용도 |
|-----|------|
| `https://sianlab.kr/pillcheck-policy.html` | Play 개인정보 처리방침 URL (`PILLCHECK_PRIVACY_URL`) |
| `https://sianlab.kr/pillcheck-data-deletion.html` | Play **데이터 삭제** URL |

로컬 사이트 소스: `C:\Users\USER\Downloads\sianlab-site`  
배포 시 Cloudflare Worker **`morning-cherry-f545`** 기준으로 반영·캐시 퍼지 필요 (다른 Worker에 올리면 URL 내용 불일치 가능).

---

## 3. Play Console 스토어 에셋 (영문 업로드용)

| 경로 | 설명 |
|------|------|
| `docs/store-assets/play-store-graphics-en.html` | EN 목업 (Puppeteer 소스) |
| `docs/store-assets/play-store-graphics.html` | KO 목업 |
| `docs/store-assets/export-store-png.cjs` | PNG 일괄 export |
| `docs/store-assets/png-en/` | **Play 업로드용** (icon 512, feature 1024×500, screenshot 01–08) |
| `docs/store-assets/png-ko/` | 한국어 스토어용 동일 구성 |

`png-en/` 대략 용량 (2026-09-22 export): icon ~104KB, feature ~416KB, 스크린샷 각 ~150–350KB.

스토어 카피: `docs/play-store-screens-copy.md`

---

## 4. Play Console 양식 (작성 완료·합의된 방향)

- **데이터 수집**: 예 · 전송 중 암호화 예 · 계정 없음 · 삭제 요청 가능 + 삭제 URL
- **사진 / 건강 정보**: 수집·앱 기능 목적, 제3자 공유 없음, 비일시적, 선택적
- **대상 연령**: 18+ (미성년 차단 옵션은 선택)
- **건강 기능**: Medical → **Medical reference and education** (의료기기 아님)
- **카테고리**: Medical
- **앱 액세스**: 제한 구역 없음 (테스트 로그인 불필요)
- **심사 메모**: Team SD 공동 개발, API 가동 필요, 30종 학습 범위·후보 선택형·면책 명시

---

## 5. Android 릴리스 서명 (로컬만, Git 제외)

- Keystore: `C:\Users\USER\Downloads\sign.jks`
- Alias: `sian`
- `android/key.properties` — Git 미포함 (`.gitignore`). 비밀번호는 **저장소에 기록하지 않음**.

---

## 6. AAB 빌드 이력 (이 PC, ~7GB RAM)

| 시도 | 결과 |
|------|------|
| Keystore 비밀번호 오기 | 수정 후 재시도 |
| Gradle daemon OOM (~26분) | `android/gradle.properties` — `-Xmx2048m`, metaspace 512m, `parallel=false`, `workers.max=2` |
| 2026-09-22 빌드 (~414s) | Gradle `bundleRelease` **완료** 후 Flutter 검증 실패 |

**마지막 오류 메시지:**

```text
Release app bundle failed to strip debug symbols from native libraries.
```

**원인 (flutter doctor):**

- Android SDK **Command-line Tools** 미설치 → `apkanalyzer` 없음 → strip 결과 검증 실패
- Android **license** 미동의

**조치 (사용자 PC):**

1. Android Studio → SDK Manager → SDK Tools → **Android SDK Command-line Tools (Latest)** (+ **NDK side-by-side** 권장)
2. `flutter doctor --android-licenses`
3. `flutter doctor`에서 Android toolchain 경고 제거 확인
4. 필요 시 `android`에서 `.\gradlew.bat --stop` 후 위 `build appbundle` 재실행

**성공 시 산출물:**  
`build\app\outputs\bundle\release\app-release.aab`

**주의:** `flutter build appbundle`만 실행하면 Mock 기본값으로 빌드될 수 있음 → 반드시 `PILLCHECK_MOCK=false` 및 API/정책 URL define.

---

## 7. 품질

- `flutter analyze` / `flutter test` — 앙상블·l10n 변경 후 통과 이력

---

## 8. 남은 작업 (제출 직전)

1. Command-line Tools + 라이선스 후 **프로덕션 AAB** 생성·실기기에서 Demo 배지 없음 확인
2. Play Console에 AAB + `png-en/` 업로드
3. `sianlab.kr` 정책·삭제 URL live 확인 (Worker `morning-cherry-f545`)
4. 심사 기간 Tailscale API `/v1/health` 가동
5. (선택) `docs/privacy-policy.html`과 사이트 정책·삭제 링크 동기화

---

## 9. 참고 링크·파일

- 진행 체크리스트: `docs/play-store-submission.md`
- 서버 운영: `docs/server-overview.md`
- 본 진행 스냅샷: `docs/play-store-progress-2026-09-22.md` (이 파일)
