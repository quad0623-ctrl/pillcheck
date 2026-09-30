# PillCheck — Nox(파트너) / 실기(개발자) 병행 테스트 요청

**앱 버전:** 1.0.2+3 (API 0.6 클라이언트)  
**서버:** `https://desktop-uv0oi23.tail58aa66.ts.net`  
**작성:** 앱 개발 (Sian Lab / Team SD)

---

## 1. 이번에 바뀐 점 (꼭 확인)

| 항목 | 이전 심사 빌드 | **지금 테스트 APK** |
|------|----------------|---------------------|
| 식별 API | `POST /v1/identify_crop` (크롭 1알) | **`POST /v1/identify` (사진 전체)** |
| 응답 | `detections`, `agreement` … | **`pills[]`, `status`, `choices`** |
| DUR | 없음 | **`POST /v1/dur/check`** (식별 후 비동기, 약 4초/첫 호출) |

서버는 **0.6 JSON** 그대로 두시면 됩니다. **`identify_crop` 삭제하지 마세요** (다른 클라이언트·회귀용).

---

## 2. 파트너(Nox)에서 해 주실 것

### 2.1 서버·네트워크

1. **Tailscale Funnel**이 테스트 기간 동안 켜져 있는지 (`tailscale funnel --bg 8000` 등).
2. Nox 브라우저 또는 PC에서 아래 확인 후 결과만 알려 주세요.
   - `GET https://desktop-uv0oi23.tail58aa66.ts.net/v1/health` → `ok` / `dur_enabled` 등
   - (선택) `GET .../docs` 열림 여부
3. **DUR 키(`PC_DUR_KEY`)** 유효 — `/v1/dur/check`가 `enabled: true`로 응답하는지.
4. 첫 DUR 호출 **30초 타임아웃** 안에 응답 가능한지 (앱 타임아웃 30초).

### 2.2 Nox에서 앱 테스트 방법

- APK는 개발자가 실기용으로 빌드합니다. **파트너 PC에는 동일 빌드를 USB/공유 폴더로 받아 Nox에 설치**하거나, 파트너가 원하시면 **같은 commit에서 `flutter build apk --release --dart-define=PILLCHECK_MOCK=false`** 로 동일 바이너리를 맞춰 주세요.
- Nox: **카메라/저장소 권한** 허용, 가상 카메라 또는 갤러리로 **실제 알약 사진**(여러 알약 한 장 권장) 사용.
- **`/ui`** 참고 UI와 **앱 결과**를 같은 사진으로 비교해 주시면 좋습니다.

### 2.3 테스트 시나리오 (체크리스트)

- [ ] 알약 **1개** — `status: confirmed` 또는 `unsure` / `unknown`
- [ ] 알약 **2개 이상** 한 장 — `n_pills` ≥ 2, 알약별 카드
- [ ] `unknown` — **약 이름이 UI에 안 나오는지**
- [ ] `unsure` + `choices` — 후보 탭 후 DUR 갱신
- [ ] DUR: `listed: false` 문구(「안전」 표현 없음), `interactions` 있을 때 상단 배너
- [ ] (가능하면) 심바+클래리 등 **병용금기 예시** 사진 또는 코드 조합

### 2.4 서버 수정 허용 요청 (아직 미적용이면)

아래는 **API 경로·0.6 JSON 형식 변경 없이** 가능하다고 하셨습니다. **테스트 기간 중 적용해도 됩니다.**

1. **OCR 한 글자**가 `imprint_conflict: true` / 잘못된 경고를 유발하는 버그 수정  
2. **`identify_crop` 내부** 정확도 (동일 crop 3중 카운트 등) — 앱은 `/v1/identify` 사용 중이나 PWA·회귀용  
3. 미공개 목록 **K-020004** 반영 (500행) — 아직이면

적용하셨으면 **날짜·한 줄 요약**만 회신 부탁드립니다.

---

## 3. 개발자(실기) 쪽

- 동일 APK로 **LTE/Wi‑Fi** 각각 `POST /v1/identify` 동작 확인.
- Play **1.0.1 심사 빌드**는 구 JSON이라 서버 0.6만 있으면 실패할 수 있음 → **1.0.2 APK**로 검증.

---

## 4. 회신 형식 (짧게)

```
health: OK / FAIL (메시지)
dur_enabled: true/false
Nox identify 1장: confirmed|unsure|unknown, n_pills=
/ui vs 앱: 일치|불일치 (사진 설명)
서버 패치: 적용함|보류 (항목 번호)
이슈:
```

---

## 5. LLM에 붙여 넣기 (파트너 PC용)

```
C:\pillserver 와 Tailscale Funnel 상태를 확인만 하세요. 코드는 마음대로 바꾸지 마세요.
요청: pillcheck-partner-nox-test-request-ko.md §2~§4 체크리스트를 수행하고 §4 형식으로 답장을 작성하세요.
앱은 POST /v1/identify 와 POST /v1/dur/check 를 씁니다. 키·토큰은 출력하지 마세요.
```
