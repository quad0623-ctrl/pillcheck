# PillCheck 앱 회신 — 서버 0.11 (2026-09-29)

**작성:** 앱 측 (Sian / PillCheck)  
**대상:** 서버 개요 `pillcheck-server-overview-ko.html`, API **0.11**  
**앱:** **1.2.4+9** (`kr.sianlab.pillcheck`)  
**베이스:** `https://desktop-uv0oi23.tail58aa66.ts.net`

비밀 값(API 키, Tailscale 토큰, `PC_DUR_KEY`)은 이 문서에 없습니다.

파트너께서는 이 문서 **맨 아래 LLM 상자**를 `C:\pillserver`에서 연 LLM에 붙여 넣으셔도 됩니다. 답장은 고치지 않고 그대로 보내 주세요.

---

## 카카오톡에 먼저 보내실 문장

안녕하세요. 서버 **0.11** 개요 확인했습니다. 앱 **1.2.4**에서 반영했습니다.

- 각인 검색(`national_list`) 결과는 **숨기지 않고**, “확정이 아닌 후보”로 보여 줍니다.
- 식약처 공식 사진은 `drug.image_url` 또는 `GET /v1/drug/{code}/image`로 비교합니다.
- 후보를 고르면 `POST /v1/feedback`을 보냅니다. 사진은 보내지 않습니다.
- `box`는 **픽셀 좌표**로 이미 그리고 있습니다. 0~1로 나누지 않습니다.
- 반대쪽 촬영 후 그 알약 칸의 결과를 교체합니다. 화면 박스는 **앞면 사진의 box**를 유지합니다.
- DUR 코드는 **`N-품목기준코드`**만 사용합니다. 숫자만인 품목기준코드는 필요 없습니다.
- `message_key: imprint_candidates`는 필수로 하지 않습니다. `source: "national_list"`를 계약으로 고정해 주세요.
- 인증(`X-PillCheck-Key`) 강제 날짜는 **아직 정하지 않습니다.** 무헤더 요청은 계속 허용해 주세요.
- 식별 대기 **65초**, DUR **`unknown_codes`**·**`pair_exact`** UI 반영 (0.11).

**보내실 빌드:** `PillCheck-1.2.4+9-release.apk` / `.aab` (앱 1.2.4, versionCode 9).  
**업데이트 내역 전문:** `docs/partner-app-update-1.2.4-ko.md`

---

## 앱이 합의한 내용

| 서버 질문 | 앱 결정 |
|-----------|---------|
| 1.2.2에서 `national_list`를 숨길까 | **아니오.** 1.2.3부터 배지·설명·후보 선택·공식 사진으로 표시 |
| `imprint_candidates` JSON | **기존 `pills[]` + `source: "national_list"`로 합의.** 새 `message_key`는 필수 아님 |
| 품목기준코드만 DUR | **불필요.** 코드는 `N-<품목기준코드>` |
| 인증 전환일 | **미정.** 헤더 이름 `X-PillCheck-Key`는 합의. 강제 전 날짜 통지. 그 전까지 무헤더 유지 |
| `box` | **픽셀 `[x1,y1,x2,y2]`**, 업로드한 이미지 기준. 앱은 그 이미지 크기로 나눔 |
| 반대쪽 촬영 | 결과를 그 알약에 **교체**. 오버레이용 box는 앞면 좌표 유지 |
| 스토어 문구 | **사진 식별 4,519종 유지.** 25,432는 “각인으로 찾은 후보”이며 사진 모델 확정이 아님 |

사진 업로드는 긴 변 **3072px**, JPEG 품질 0.92로 맞췄습니다 (참고 UI와 동일 상한).

---

## 서버에 이어서 부탁하는 일

스키마·경로 삭제는 하지 말아 주세요. 아래는 **추가·수정**입니다.

1. **판독기와 OCR이 서로 다른 약을 읽으면 `confirmed`를 내지 않기** (회신에 수정 예정으로 적힌 항목). 10월 시연 전에 가능하면 적용.
2. **양면 각인 조합 검색** (예: `KK` + `125`). 지금 약 3,700종이 양면을 맞게 읽어도 이름을 못 찾는 상태. 앱은 이미 `identify_sides`로 그 결과를 반영합니다.
3. **재등록 약 공식 사진 404** (타이레놀 500 등 26종). 앱은 404면 “공식 사진을 불러오지 못했습니다”만 보여 줍니다.
4. `source` 값은 `catalogue` | `national_list`만 사용해 주세요. `drug.catalogue`는 `aihub` | `national`.
5. 각인으로만 찾은 약은 계속 **`status: "unsure"`**, `confirmed` 금지, 후보 **최대 8**.
6. 보안(rate limit, 15MB, JPEG/PNG/WebP, `/docs` 숨김)은 **예정대로 두되, 적용일 통지 전에는 무인증 유지.**

`POST /v1/dur/explain`은 앱이 **호출하지 않습니다.**

---

## 앱 1.2.4 (API 0.11) 추가 반영

- 식별 요청 타임아웃 **65초** (큐 대기 포함).
- 응답 `image.width` / `image.height`가 있으면 **box** 좌표를 그 크기 기준으로 매핑.
- `national.match: pair_exact`이면 “앞·뒤 각인 한 쌍 일치” 안내 + 공식 사진 비교.
- DUR 응답 **`unknown_codes`**가 있으면 “조회 결과 없음” 배너 (안전 의미 아님).
- DUR 요청 **`codes`는 JSON 배열** (`K-`, `N-`, 품목기준코드 혼용 가능).

---

## 앱 1.2.4가 보내는 feedback

사용자가 후보를 탭할 때만 호출합니다. 실패해도 화면의 선택은 유지됩니다.

`POST /v1/feedback`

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

사진은 포함하지 않습니다.

---

## 회신 체크리스트 (짧게)

```text
national_list 유지: 예
imprint_candidates 키 추가: 아니오 (source로 충분)
DUR 코드: N- 만
confirmed 금지(판독기·OCR 불일치): 적용 / 예정
양면 각인 검색: 적용 / 예정
공식 사진 404 26종: 수정 / 예정
인증 강제: 하지 않음 (날짜 통지 전)
앱에서 더 바꿀 점:
```

---

## 서버 PC LLM에 통째로 붙여 넣을 문장

```text
당신은 PillCheck 서버(C:\pillserver) 조력자입니다. 사용자는 서버 전문가가 아닐 수 있습니다. 한국어로 짧게 답하세요.

절대 출력하지 말 것: API 키, Tailscale 토큰, PC_DUR_KEY.
하지 말 것: 라우트 삭제, pills[] 키 삭제, identify_crop 삭제, score를 확률로 바꾸기, 인증을 지금 강제하기.

앱 1.2.4 합의 (2026-09-29, API 0.11):
- national_list 결과는 앱이 표시한다. 끄지 말 것. 항상 status unsure, confirmed 금지, 후보 최대 8.
- message_key imprint_candidates 는 추가하지 말 것. source 는 catalogue 또는 national_list 만.
- drug.catalogue 는 aihub 또는 national. 코드는 N-<품목기준코드>. DUR은 이 형식만 받으면 된다. 숫자만인 item_seq는 앱이 보내지 않는다.
- box 는 업로드 이미지의 픽셀 [x1,y1,x2,y2].
- POST /v1/feedback 은 위 JSON(chosen, status, candidates, evidence)을 받는다. 사진은 없다.
- GET /v1/drug/{code}/image 와 drug.image_url 을 유지한다.

지금 할 일(가능하면):
1) 판독기와 OCR이 다른 약을 가리키면 confirmed 를 만들지 말 것.
2) 양면 각인 조합 검색(예: KK + 125).
3) 재등록 약 공식 사진 404 수정.
4) 인증·rate limit·업로드 제한은 적용일만 적고, 오늘은 무헤더를 막지 말 것.

마지막 출력은 아래만:

national_list 유지:
imprint_candidates 키 추가:
DUR 코드:
confirmed 금지(판독기·OCR 불일치):
양면 각인 검색:
공식 사진 404:
인증 강제:
변경한 파일:
앱에서 더 바꿀 점:
```
