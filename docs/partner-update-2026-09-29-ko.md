# PillCheck 파트너 공유 — 앱 1.2.2 업데이트·요구사항·체크리스트

**작성:** 앱 측 (Sian / PillCheck)  
**날짜:** 2026-09-29  
**앱 버전:** 1.2.2+7 (`kr.sianlab.pillcheck`)  
**프로덕션 API 베이스:** `https://desktop-uv0oi23.tail58aa66.ts.net`

파트너께서는 이 문서 **전체** 또는 **맨 아래 회색 상자(LLM용)** 를 서버 PC의 LLM(Cursor 등, `C:\pillserver` 폴더)에 붙여 넣으신 뒤, LLM이 작성한 **체크리스트 답장을 그대로** 앱 측으로 보내 주시면 됩니다.

**주의:** API 키, Tailscale 토큰, `PC_DUR_KEY` 등 **비밀 값은 문서·카카오톡·LLM 답장에 적지 마세요.** 필요하면 별도 안전한 방법으로만 전달해 주세요.

---

## 카카오톡에 먼저 보내실 문장

안녕하세요. PillCheck 앱 **1.2.2**를 서버 API에 맞춰 업데이트했습니다. 첨부(또는 아래 링크) **`partner-update-2026-09-29-ko.md`** 를 서버 PC LLM에 넣어 주시면, 맨 아래 형식으로 답장을 만들 수 있습니다. 답장은 **고치지 않으셔도 되니 그대로** 보내 주세요.

10월 시연·스토어 업데이트 전까지 **Tailscale Funnel 유지**와 Play 구버전용 **`POST /v1/identify_crop` 유지** 부탁드립니다. 테스트 APK는 `PillCheck-1.2.2+7-release.apk` 입니다(어려우시면 **서버 health·샘플 JSON 확인만**도 괜찮습니다).

---

## 1. 앱이 사용 중인 API (변경 없음)

| 앱 기능 | HTTP | 비고 |
|--------|------|------|
| 사진 전체 식별 | `POST /v1/identify` | multipart 필드 **`image`**, **크롭 없이 전체 사진** |
| 같은 알약 반대쪽 | `POST /v1/identify_sides` | `front`, `back`, **`front_box`** (콤마 구분 box 좌표) |
| 의약품 안전(DUR) | `POST /v1/dur/check` | JSON `{ "codes": ["...", ...] }`, 앱은 최대 **10개** |
| 서버 상태 | `GET /v1/health` | `ok: true` 또는 `status: "ok"` 이면 앱이 **온라인**으로 판단 |
| (구버전 Play 앱) | `POST /v1/identify_crop` | **신규 1.2.x 스토어 전까지 삭제 금지** |

앱은 **`POST /v1/dur/explain`(LLM 설명)** 을 **호출하지 않습니다.** 서버에 `llm_enabled: false` 여도 문제 없습니다.

---

## 2. 앱 1.2.2에서 새로/강화된 동작 (서버 스키마 변경 불필요)

- **UI 언어 5종:** 한국어, English, 日本語, 简体中文, 繁體中文. 약품명은 UI가 ko면 `name_ko`, 그 외는 `name_en` 우선.
- **결과 화면:** `pills[].box` 가 4개 좌표 `[x1,y1,x2,y2]` 이면 사진 위 **탐지 박스** 표시. 없으면 오버레이만 생략.
- **DUR:** API `warnings[].type` 은 **한국어 문자열 유지** (앱이 UI 언어로 제목·본문 매핑). `type` 키 이름·값 형식 **바꾸지 말 것**.
- **오프라인:** health 실패 시 촬영 탭 **분석 버튼 비활성** + 한 줄 안내.
- **분석 중:** 촬영 탭 풀폭 “서버에서 분석 중…” 표시.
- **참고 기록:** 결과 저장 → 기록 탭·상세. 첫 저장 시 1회 안내(코치마크).
- **스토어·온보딩 문구:** 사진 식별 기준 **4,519종** (앱 상수 `4519`. 서버 메타와 다르면 **health/문서에 실제 수치** 알려 주세요).

가이드 프레임(촬영 UI)은 **사용자 안내용**이며, 서버로 보내는 이미지는 **프레임으로 자르지 않습니다.**

---

## 3. API 계약 — 유지 필수

1. `POST /v1/identify`, `POST /v1/identify_sides`, `POST /v1/dur/check` 의 **`pills[]` / DUR JSON 키·구조**를 임의 변경·삭제하지 마세요.
2. `POST /v1/identify_crop` 라우트를 **삭제하지 마세요** (Play에 먼저 제출된 구버전).
3. `score` 는 **cosine 등 기존 의미 유지** — 확률(%)로 바꾸지 마세요. 앱은 %로 표시하지 않습니다.
4. `status: "unknown"` / `outside_catalog` 등 — **목록 밖·불확실 시 약품명을 응답에 노출하지 않는** 기존 규칙 유지.
5. `pills[].box` — 정규화 좌표 4값 유지 권장 (반대쪽 촬영·박스 UI).

---

## 4. 파트너 요청 사항 (우선순위)

### A. 시연·스토어 전 운영 (필수)

- Tailscale Funnel: 테스트·**10월 시연** 기간 **가동** (끄는 방법·담당 한 줄 공유).
- `GET /v1/health` 정상, DUR **`dur_enabled: true`** (또는 동등 필드).
- 샘플 확인(비밀 없이 키 구조만):
  - `identify` — `confirmed` 1건
  - `identify` — `unsure`, `choices` 2개 이상 1건
  - `identify` — `unknown`, **약품명 미노출** 1건
  - `identify` — `pills[].box` 4좌표 포함 여부
  - `identify_sides` — `message_key: sides_differ` 등, 필드명 **`front` / `back` / `front_box`** 코드와 일치
  - `dur/check` — 코드 2개 이상 시 **interaction 1건 이상** (없으면 “저장소에 예시 없음” 명시)
- `identify_crop` 존재 확인. 삭제 예정이면 **일정만** 알려 주세요.

### B. 품질·데이터 (경로·응답 형식 유지한 채)

- 한 글자 OCR로 **`imprint_conflict` 오탐** 완화.
- `identify_crop` **동일 crop 3중 집계** 문제 수정.
- 미공개 목록 **K-020004** 반영 및 최종 행 수 (불가 시 “보류”).
- Health/메타: **API 버전(예: 0.9)**, photo catalog **4,519**, `llm_enabled` 등 **앱·문서와 일치** 여부.

### C. MFDS 각인 인덱스 (데이터 포털 승인 **후**)

상세 계약: `docs/partner-request-imprint-index-en.md` (영문, 내용 동일).

요약:

- 사진 카탈로그 **4,519 유지**. 각인 DB는 **별도 lookup** (working figure **약 24,702**, **36,000 사용 금지**).
- 각인 검색: **사진 모델이 이름을 못 줄 때** 또는 **사용자 각인 수정 시만**. 이미 4,519 안에서 확정된 결과는 덮어쓰지 않음.
- 정규화(대소문자·공백 무시), 후보 **최대 8**, 단일 매치도 **`status: "unsure"`**, **`confirmed` / score 금지**.
- 각인-only 후보 JSON 예시 (`message_key: "imprint_candidates"`) — **서버 변경 전 앱 측과 JSON 합의**.
- 사용자 선택 후 DUR: catalog **`K-` 코드**와 각인-only **`item_seq` as code** — **`/v1/dur/check` 모두 수용**.
- **앱 1.2.2는 `imprint_candidates` UI 미연동** — JSON 확정 후 다음 앱 버전에서 반영.

### D. 보안 전환 (당장 앱 차단 금지 — **일정·헤더명 먼저**)

앱은 빌드 시 선택 헤더 **`X-PillCheck-Key`** (`PILLCHECK_API_KEY` 비어 있으면 현재처럼 무헤더).

- 헤더 이름 확정, rate limit (식별 **~10/min**, DUR **~30/min** 제안), JPEG/PNG/WebP·용량 제한.
- 공개 Funnel에서 **`/docs`·상세 debug** 숨김.
- 로그에 **원본 사진·비밀키** 미저장.
- **무인증 API 유지 기간** + **인증 강제 시작일** 통지 → 앱은 dart-define으로 키 주입.

참고: `docs/partner-security-request-ko.md`

---

## 5. 파트너 회신 체크리스트 (이 형식으로 답장)

LLM 또는 파트너가 아래를 **채워서** 보내 주세요.

```text
[운영]
health: OK / FAIL
dur_enabled: true / false
api_version: (예 0.9)
photo_catalog_count: (4519와 일치 여부)
llm_enabled / dur_explain: (앱은 미사용)
identify_crop 유지: 예 / 아니오 / 삭제 예정일
funnel 운영: (수동 ON/OFF / 스크립트 등 한 줄)

[기능 샘플 — 비밀 값 없음]
identify confirmed 1건: OK / FAIL
identify unsure(choices 2+) 1건: OK / FAIL
identify unknown(약품명 미노출) 1건: OK / FAIL
identify pills[].box 4좌표: 예 / 아니오
identify_sides front/back/front_box: 일치 / 불일치 (불일치 시 코드 기준 필드명)
dur/check interactions 예시: 있음 / 없음(사유)

[품질·데이터]
imprint_conflict OCR 수정: 적용 / 보류 / 해당 없음
identify_crop 3중 집계 수정: 적용 / 보류 / 해당 없음
K-020004·목록 행 수: (숫자 또는 보류)

[각인 인덱스]
데이터 다운로드: 완료 / 대기 / 해당 없음
imprint_candidates JSON: 합의 / 수정 필요 / 미착수
dur/check item_seq 수용: 예 / 아니오 / 확인 필요

[보안 전환]
인증 헤더 이름:
rate limit:
업로드 제한(MIME·크기):
/docs 공개 처리:
적용 예정일:
앱에서 바꿔야 할 점:

[기타]
서버에서 앱에 요청하는 API 변경:
확인이 더 필요한 부분:
변경한 파일(경로만, 비밀 없음):
사용자(학습자)가 다음에 공부하면 좋은 개념 3가지:
```

---

## 6. 서버 PC LLM에 통째로 붙여 넣을 문장

```text
당신은 PillCheck 서버(C:\pillserver) 학습·점검을 돕는 조력자입니다. 사용자는 엘리스 등에서 학습 중이며 서버 전문가가 아닐 수 있습니다. 한국어로 쉽게 설명하세요.

작업 전:
- 가능하면 Git 커밋 또는 C:\pillserver 폴더 백업을 먼저 하세요.
- 바꿀 파일과 이유를 짧은 한국어로 먼저 설명하세요.
- API 키, Tailscale 토큰, PC_DUR_KEY 값은 절대 출력하지 마세요.
- 요청되지 않은 JSON 스키마 변경, 라우트 삭제, 의존성 교체는 하지 마세요.
- identify / identify_sides / dur/check / identify_crop 의 응답 형식을 깨는 수정은 하지 마세요.

앱 1.2.2(kr.sianlab.pillcheck) 계약:
- POST /v1/identify — multipart 필드 image, 전체 사진(앱은 가이드 프레임으로 크롭하지 않음)
- POST /v1/identify_sides — front, back, front_box
- POST /v1/dur/check — JSON {"codes":[...]} 최대 10개
- GET /v1/health — ok 또는 status ok
- POST /v1/identify_crop — Play 구버전용, 삭제 금지(신규 1.2.x 스토어 전)
- pills[] 키·구조 유지. score는 확률(%)로 바꾸지 않음.
- pills[].box [x1,y1,x2,y2] 유지 권장.
- warnings[].type 한국어 유지(앱이 UI 다국어 매핑).
- POST /v1/dur/explain(LLM) — 앱 미사용.

해야 할 일(코드 수정은 B·보안은 “제안만” unless user explicitly asks to implement):
A) 운영 점검: health, dur_enabled, api_version, photo catalog 4519 일치, identify_crop 존재, funnel 설명 한 줄.
B) 샘플: identify confirmed / unsure / unknown / box / identify_sides 필드명 / dur interaction — 실제 응답 키 구조만 요약(약품명·키 값은 가려도 됨).
C) 품질(선택): imprint_conflict OCR, identify_crop 3중 집계, K-020004·행 수 — 적용 여부만 보고.
D) 각인 인덱스: docs/partner-request-imprint-index-en.md 요약 준수 여부, imprint_candidates JSON 합의 상태, dur/check item_seq — 승인 전이면 “대기”.
E) 보안: X-PillCheck-Key, rate limit, 업로드 MIME/크기, /docs 숨김, 전환일 — 당장 인증 강제로 구버전·무키 앱을 막지 말 것.

마지막 출력은 아래 [파트너 회신 체크리스트]와 동일한 항목을 모두 채운 한 덩어리 텍스트만 작성하세요. “health:” 부터 시작하세요. 코드 블록 안에 넣어도 됩니다.

[파트너 회신 체크리스트]
(문서 partner-update-2026-09-29-ko.md 섹션 5와 동일 — health, dur_enabled, api_version, photo_catalog_count, llm_enabled, identify_crop, funnel, identify 샘플들, identify_sides, dur/check, imprint_conflict, identify_crop 3중, K-020004, 각인 인덱스, 보안, 기타, 변경 파일, 공부 개념 3가지)
```

---

## 7. 관련 문서 (앱 repo `docs/`)

| 파일 | 용도 |
|------|------|
| `partner-update-2026-09-29-ko.md` | **본 문서** |
| `partner-request-v12-ko.md` | 1.2.0 초기 협업·LLM 블록 |
| `partner-request-imprint-index-en.md` | MFDS 각인 인덱스 계약 |
| `partner-security-request-ko.md` | 공개 Funnel 보안 |
| `partner-nox-test-request-ko.md` | Nox·실기기 테스트 |
| `server-overview.md` | 엔드포인트 요약 |

---

## 8. 앱 측 연락·빌드

- 지원 이메일(앱 설정): `quad0623@gmail.com`
- 프로덕션 빌드 API URL: `--dart-define=PILLCHECK_API_URL=https://desktop-uv0oi23.tail58aa66.ts.net`
- 선택: `--dart-define=PILLCHECK_API_KEY=...` (서버 인증 전환 시)

감사합니다.
