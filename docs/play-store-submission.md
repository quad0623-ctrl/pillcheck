# PillCheck — Play Console 심사 준비 체크리스트

## 앱 기능 (심사관이 보는 것)

- [ ] 온보딩 3장 + 면책 동의
- [ ] 촬영 또는 갤러리 → **분석하기** → 식별됨 / 선택 필요 / 식별 불가 → 필요 시 뒷면 촬영 → DUR 참고 → **참고 기록 저장** → 기록 탭
- [ ] 설정 → 개인정보 처리방침 (앱 내 전문 또는 HTTPS URL)
- [ ] Demo 배지: **내부 테스트**는 Mock 가능 · **프로덕션**은 실 API 권장

## 빌드 (릴리스 AAB)

1. **업로드 키** — 기존 키 사용 (Master): `C:\Users\USER\Downloads\sign.jks`  
   Alias 확인:

```powershell
keytool -list -keystore "C:\Users\USER\Downloads\sign.jks"
```

2. `android\key.properties.example` → `android\key.properties` 복사 후 비밀번호·alias 입력 (Git 제외). 예:

```properties
storeFile=C:/Users/USER/Downloads/sign.jks
keyAlias=여기에_list_출력_alias
storePassword=...
keyPassword=...
```

   새 키가 필요할 때만:

```powershell
keytool -genkey -v -keystore android\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

3. **프로덕션 API** (API 0.6, 식별 가능 4,519종):

```powershell
cd C:\Users\USER\pillcheck
flutter build appbundle --release `
  --dart-define=PILLCHECK_MOCK=false `
  --dart-define=PILLCHECK_API_URL=https://YOUR-GPU-SERVER `
  --dart-define=PILLCHECK_PRIVACY_URL=https://YOUR-SITE/privacy-policy.html
```

4. 업로드: `build\app\outputs\bundle\release\app-release.aab`  
   **2026-09-23 빌드됨** (47.6MB, `PILLCHECK_MOCK=false`).  
   스토어 그래픽: `docs\store-assets\png-en\` (아이콘 512, feature 1024×500, screenshot 01–08).

## GPU 서버 (30종)

```powershell
cd C:\Users\USER\pillcheck
pip install -r server\requirements.txt
$env:PILLCHECK_CNN_PATH="C:\Users\USER\PillCheck_AI_Project\runs\cnn16_improve\pill_classifier_16improve.keras"
uvicorn server.app.main:app --host 0.0.0.0 --port 8000
```

`GET /health` → `ok: true` 확인 후 앱 연결.

## Play Console 양식

| 항목 | 권장 답 |
|------|---------|
| **앱 유형** | 의료 / 건강 (Medical) |
| **의료기기 여부** | 아니오 — 참고용 식별 도구 |
| **데이터 수집** | 사진(분석 시 서버 전송), 기기 로컬 기록, 계정 없음 |
| **데이터 안전성** | 사진·건강 관련 “수집하지만 판매 안 함”, 암호화(HTTPS), 사용자 삭제 요청 이메일 |
| **콘텐츠 등급** | 설문如実 (의료 참고, 공포 없음) |
| **개인정보 처리방침 URL** | `docs/privacy-policy.html` 호스팅 또는 `--dart-define=PILLCHECK_PRIVACY_URL` |
| **심사 메모** | 테스트 계정 불필요. 공개 AI Hub 경구약 4,519종 참고 식별. 목록 밖은 이름 미표시. 의료기기 아님. API: `POST /v1/identify` |
| **공동 제작** | 앱 하단·설정에 © Team SD 표기. 심사 메모에 co-developed by Team SD 명시 (아래 참고) |

### 공동 개발 (Team SD) — Play에 알리는 방법

Google Play에는 「1인 개발 / 팀 개발」 전용 체크는 없습니다. 아래 조합이 일반적입니다.

1. **스토어에 보이는 개발자 이름** — Play Console → **설정 → 개발자 계정** (개인 이름 vs **조직/팀명**). 팀명을 쓰려면 조직 계정·D-U-N-S 등 요건 확인.
2. **콘솔 권한** — **사용자 및 권한**에 친구 Google 계정을 **관리자/개발자**로 초대 (같이 배포·심사 대응).
3. **심사 메모 (Review notes)** — 제출 시 자유 입력란에 아래를 그대로 붙여 넣기 (2026-09-23 프로덕션 AAB 기준):

   `PillCheck is co-developed by Team SD (not a solo project). Copyright © Team SD is shown in the in-app footer and Settings. This is not a medical device: it suggests identification candidates within the trained catalog and does not diagnose, prescribe, or instruct dosing. No account and no test login. Camera is used only when the user takes a photo. The release build talks to the live API (not demo/mock). Please keep the identification server available during review.`

4. **앱 내** — 하단 면책 바 + 설정 하단 `© 2026 Team SD` / 공동 제작 문구 (구현됨).

법적 **게시 주체**(문의 이메일·개인정보 “운영자”)는 콘솔·정책 URL과 **한 사람/한 팀**으로 맞추는 것이 좋습니다. 저작권 표기(Team SD)와 Play **개발자 표시명**(Sian Lab 등)이 다를 수는 있습니다.

## 스토어 문구 · 그래픽

런처 이름·패키지는 **PillCheck** / `kr.sianlab.pillcheck` 유지. Play 스토어 제목만:

- 한국어: `PillCheck - 알약 참고`
- 영어: `PillCheck - Pill Reference`

`docs/play-store-screens-copy.md` 참고. **진단·99%·신뢰도 %·복용 권유** 문구 금지. 화면은 「한 장에 여러 알약 / 식별됨·선택 필요·식별 불가 / 참고 기록」으로 맞춘다.

스크린·기능 그래픽 (목업): **`docs/store-assets/play-store-graphics.html`** — Syne/DM Sans 에디토리얼 + Clinical `#1F4D4A`, 라이트/다크 교차 8슬라이드.

## 버전별 서버 계약

- **Play에 먼저 올린 1.0.1**은 `POST /v1/identify_crop` 구 응답을 기대한다. 서버가 0.6 JSON만 주면 그 빌드는 결과가 비어 보일 수 있다.
- **현재 개발 버전 1.2**는 `POST /v1/identify`(사진 전체), `POST /v1/identify_sides`, `POST /v1/dur/check`를 사용한다.
- 파트너 서버는 새 앱이 스토어에 나가기 전까지 `identify_crop` 경로를 삭제하지 않는다.

## 1.2에서 반영된 항목

- 갤러리 선택, 빈 결과 재촬영 안내, 서버 오류·재시도
- 식별됨 / 선택 필요 / 식별 불가, 같은 알약 뒷면 촬영
- 참고 기록 저장 요약, 저장 후 기록 탭 이동, 상세·삭제·전체 삭제
- 결과 화면 배너 광고 없음. 구독·복용 알림은 다음 릴리스

## 다음 릴리스

- TestFlight (Mac 또는 Mac 빌더 + Apple Developer)
- 수익화는 식별 횟수 제한과 구독. 결과 화면 배너 광고는 넣지 않음
- 서버 인증·rate limit은 `docs/partner-security-request-ko.md`

## iOS (추후)

동일 Flutter 코드 · 카메라 Usage Description · App Store 건강 고지 별도.
