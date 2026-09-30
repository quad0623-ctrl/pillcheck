# PillCheck 앱 업데이트 회신 (1.2.4)

**일자:** 2026-09-30  
**앱 버전:** **1.2.4** (Android `versionCode` **9**)  
**패키지:** `kr.sianlab.pillcheck`  
**대응 서버 API:** **0.11** (개요 문서 `pillcheck-server-overview-ko.html`, 2026-09-29)  
**프로덕션 API 베이스:** `https://desktop-uv0oi23.tail58aa66.ts.net`

비밀 값(API 키, Tailscale, DUR 키 등)은 이 문서에 포함하지 않습니다.

---

## 카카오톡 / 메일에 붙여 넣을 요약

안녕하세요. 서버 API **0.11** 개요 기준으로 앱 **1.2.4 (빌드 9)** 를 반영했습니다.

**서버와 맞춘 동작**
- `source: national_list` → 화면에 **후보(unsure)** 로 표시, 숨기지 않음. 공식 사진과 비교 UI.
- `national.match: pair_exact` → 앞·뒤 각인 **한 쌍 일치** 안내.
- `identify_sides` → 해당 알약 결과 **교체**, 오버레이 `box`는 **앞면 좌표 유지**.
- `box` → 업로드 이미지 **픽셀** `[x1,y1,x2,y2]`. `image.width/height` 있으면 그 기준으로 매핑.
- 식별 HTTP 타임아웃 **65초** (큐 대기 고려).
- `POST /v1/feedback` → 사용자가 후보 선택 시만 (사진 없음).
- DUR `codes` → **JSON 배열** (`K-`, `N-`, 품목기준코드). 응답 `unknown_codes` → 앱에 “조회 없음” 표시.
- `POST /v1/dur/explain` → **앱에서 호출하지 않음**.

**스토어·문구 (변경 없음)**  
사진 AI 식별 **4,519종** 유지. 25,432 각인 검색은 “이름 찾기 후보”이며 사진 모델 확정이 아님.

**테스트 APK/AAB** (2026-09-30 빌드, prod API dart-define 적용)

| 파일 | 크기(약) |
|------|----------|
| `PillCheck-1.2.4+9-release.apk` | 52.9 MB |
| `PillCheck-1.2.4+9-release.aab` | 52.3 MB |

바탕 화면 및 `pillcheck\build\app\outputs\…` 에 동일 산출물 있음.

---

## 1.2.4 변경 내역 (앱)

| 영역 | 내용 |
|------|------|
| API 0.11 | 식별 65s / DUR 45s 타임아웃, `image` 크기로 box 스케일 |
| national_list | 배지·설명, 후보 선택(최대 8), `pair_exact` 힌트, 공식 사진(`drug.image_url`, `/v1/drug/{code}/image`) |
| identify_sides | 병합 시 `front_box` 유지, 스낵바 안내 |
| feedback | 후보 탭 시 `POST /v1/feedback` (실패해도 로컬 선택 유지) |
| DUR | `taboo_partners`, `unknown_codes` 배너, 코드 조회 fallback |
| 업로드 | 긴 변 3072px, JPEG 0.92, 가이드 프레임 **크롭 없이** 전체 이미지 전송 |
| UX (1.2.2~1.2.3 이어짐) | 분석 중 배너, 첫 저장 코치, 갤러리 힌트, DUR/선택 색·접근성, 오프라인 촬영 후 분석, 설정 데모 플로우 |
| 다국어 | ko / en / ja / zh / zh_Hans / zh_Hant |

---

## 앱 → 서버 호출 (변경·확인)

| 메서드 | 경로 | 비고 |
|--------|------|------|
| POST | `/v1/identify` | multipart, 65s |
| POST | `/v1/identify_sides` | 앞·뒤 각인 |
| POST | `/v1/dur/check` | body `{"codes":["K-…","N-…",…]}` 배열 필수 |
| POST | `/v1/feedback` | 후보 선택 시 |
| GET | `/v1/drug/{code}/image` | 공식 사진 (404 시 앱 문구만) |

---

## feedback 예시 (그대로 유지)

```json
{
  "chosen": "N-202001046",
  "status": "unsure",
  "candidates": [
    {"code": "N-202001046", "name_ko": "알피티딘정 20mg", "name_en": ""}
  ],
  "evidence": {
    "source": "national_list",
    "message_key": "tied",
    "imprint": "RPT20"
  }
}
```

---

## 서버에 계속 부탁드리는 항목

1. 판독기·OCR 불일치 시 **`confirmed` 금지** (10월 시연 전 가능하면).
2. **양면 각인 조합** 검색 (예: 125 + KK) — 앱은 `identify_sides` 준비됨.
3. 재등록 약 **공식 사진 404** (26종 등).
4. `source`: `catalogue` \| `national_list` only. 각인-only는 **unsure**, 후보 ≤ 8.
5. **`X-PillCheck-Key` 강제일 미정** — 통지 전 무헤더 허용 유지.

---

## 합의 체크리스트 (회신용)

```text
national_list 앱 표시: 예 (1.2.4)
imprint_candidates 별도 키: 불필요 (source로 충분)
box 픽셀 좌표: 예
pair_exact UI: 예
feedback: 예
DUR codes JSON 배열: 예
unknown_codes UI: 예
identify_sides + front box: 예
dur/explain 호출: 앱 없음
인증 강제: 앱 미적용 (서버도 날짜 전 무헤더 유지 요청)
```

---

## 상세 회신·LLM용 블록

동일 내용의 협의·LLM 붙여넣기 블록은  
`docs/partner-reply-app-2026-09-29-ko.md` 를 참고해 주세요.
