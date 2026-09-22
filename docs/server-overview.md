# PillCheck — 서버 개요

팀원·다른 AI 도구에 붙여넣기용 요약입니다.

## 서비스 개요

RTX 2060 Windows 데스크톱에서 구동되는 **알약 식별 서버**입니다. **Tailscale Funnel** 공용 URL로 FastAPI HTTP API를 제공합니다.

입력: 알약 **1개**가 타이트하게 크롭된 사진  
출력: 약물 코드, 국문명, 영문명, 모양, 색상, 식약처(MFDS) `item_seq` 등

**4모델 앙상블:** Detector v2 · CNN16 improved · A2 EfficientNetB0 · Imprint reader (PyTorch OCR)

| 항목 | URL |
|------|-----|
| Base | `https://desktop-uv0oi23.tail58aa66.ts.net/` |
| PWA (카메라 UI) | `/ui` |
| API 문서 | `/docs` |
| Health | `GET /v1/health` |

## 앱(Flutter)에서 쓰는 엔드포인트

**권장:** `POST /v1/identify_crop`

| 항목 | 값 |
|------|-----|
| Content-Type | `multipart/form-data` |
| 필드명 | `image` |
| 페이로드 | 알약 1개 **타이트 크롭** JPEG (정사각형, 알약이 프레임 **70%+**) |

`POST /v1/identify`(디텍터 선행)는 디텍터 신뢰도 낮아 **앱에서는 사용하지 않음**.

### 응답 예시

```json
{
  "detections": [
    {"code": "K-004378", "score": 0.886},
    {"code": "K-019553", "score": 0.013}
  ],
  "agreement": "imprint_led",
  "imprint_text": "TYLENOL",
  "imprint_confirms": true,
  "drug": {
    "code": "K-004378",
    "name_ko": "타이레놀정500mg",
    "name_en": "Tylenol Tab. 500mg",
    "item_seq": "199303108",
    "shape": "장방형",
    "color1": "하양"
  },
  "timings_ms": {"classify": 280, "imprint": 620, "total": 900}
}
```

### agreement → UI 색 (앱)

| agreement | 의미 | UI |
|-----------|------|-----|
| `imprint_led`, `unanimous`, `classifiers_agree` | 강 | 녹색 계열 |
| `one_classifier_agrees` | 부분 | 황색(amber) |
| `split` | 분열 | 적색 |

## Flutter 빌드 (실 API)

```powershell
cd C:\Users\USER\pillcheck
flutter run --dart-define=PILLCHECK_MOCK=false `
  --dart-define=PILLCHECK_API_URL=https://desktop-uv0oi23.tail58aa66.ts.net
```

릴리스 AAB도 동일 define + `PILLCHECK_PRIVACY_URL=...`.

## 한계 (솔직한 평가)

1. **Detector** — 신뢰도 낮음. 앱은 **크롭 업로드(`identify_crop`)** 로 우회.
2. **Classifier** — AI Hub val 99% vs 실제 스마트폰 타이레놀 ~28%. 증강·실사 혼합 학습 필요.
3. **Imprint** — TYLENOL 등 각인 일반화 양호.
4. **인증 없음** — Funnel URL 누구나 POST. Funnel 재설정 시 공개 차단.

## 레거시 repo 서버

`pillcheck/server/` 의 단일 CNN `POST /v1/identify` + `GET /health` 는 **Elice/로컬 30종 데모**용. 프로덕션 앱은 **위 Tailscale 앙상블**을 사용합니다.
