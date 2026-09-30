# PillCheck — 서버 개요

팀원·다른 AI 도구에 붙여넣기용 요약입니다.

## 서비스 개요

RTX 2060 Windows 데스크톱에서 구동되는 **알약 식별 서버**입니다. **Tailscale Funnel** 공용 URL로 FastAPI HTTP API를 제공합니다.

입력: 알약 한 개 이상이 담긴 **전체 사진**  
출력: 알약별 `confirmed` / `unsure` / `unknown`, 약품 정보, 선택 후보,
DUR 정보 등

**4모델 앙상블:** Detector v2 · CNN16 improved · A2 EfficientNetB0 · Imprint reader (PyTorch OCR)

| 항목 | URL |
|------|-----|
| Base | `https://desktop-uv0oi23.tail58aa66.ts.net/` |
| PWA (카메라 UI) | `/ui` |
| API 문서 | `/docs` |
| Health | `GET /v1/health` |

## 앱(Flutter)에서 쓰는 엔드포인트

**현재 앱(1.1.0+4):** `POST /v1/identify`

| 항목 | 값 |
|------|-----|
| Content-Type | `multipart/form-data` |
| 필드명 | `image` |
| 페이로드 | 앱에서 자르지 않은 전체 사진 |

추가 엔드포인트:

- `POST /v1/identify_sides`: 같은 알약의 앞·뒷면 비교
- `POST /v1/dur/check`: 확정 또는 사용자가 고른 코드의 DUR 확인
- `POST /v1/identify_crop`: 레거시·회귀용으로 유지

API 0.6 실측 JSON과 전체 규칙은 파트너 답변 문서를 기준으로 한다.

## Flutter 빌드 (실 API)

```powershell
cd C:\Users\USER\pillcheck
flutter run --dart-define=PILLCHECK_MOCK=false `
  --dart-define=PILLCHECK_API_URL=https://desktop-uv0oi23.tail58aa66.ts.net
```

릴리스 AAB도 동일 define + `PILLCHECK_PRIVACY_URL=...`.

## 한계 (솔직한 평가)

1. **실사 정확도** — 휴대폰 사진 테스트셋으로 별도 검증 필요.
2. **OCR 충돌** — 한 글자 OCR이 `imprint_conflict`를 일으키는 서버 수정 요청.
3. **인증 없음** — Funnel URL 누구나 POST. `partner-security-request-ko.md` 참고.

## 레거시 repo 서버

`pillcheck/server/` 의 단일 CNN `POST /v1/identify` + `GET /health` 는 **Elice/로컬 30종 데모**용. 프로덕션 앱은 **위 Tailscale 앙상블**을 사용합니다.

## Play 버전 주의

심사에 먼저 제출한 1.0.1은 `/v1/identify_crop` 구 응답 형식이다. 현재 개발
버전 1.1.0+4는 API 0.6을 적용했다. 실기 검증 후 새 versionCode로 배포한다.
