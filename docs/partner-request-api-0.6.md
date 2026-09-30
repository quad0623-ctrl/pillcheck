# 파트너에게 보내는 방법

카카오톡에는 **아래 「사람에게 보내는 말」**만 보냅니다.  
파트너는 서버 PC에서 LLM을 열고 `C:\pillserver`와 `HANDOVER_KO.md`를 첨부한 뒤, **「LLM에 붙여 넣을 글」** 전체를 넣습니다. 나온 답장을 그대로 앱 쪽에 전달하면 됩니다.

코드 수정, Flutter 변경, API 키 출력은 하지 않습니다.

---

## 사람에게 보내는 말

인수인계 확인했습니다. 코드를 고칠 필요는 없습니다.

서버 PC에서 쓰는 LLM(Cursor 등)에 `C:\pillserver` 폴더와 `HANDOVER_KO.md`를 연 다음, 제가 보낸 「LLM에 붙여 넣을 글」을 통째로 입력해 주세요. 답장을 그대로 저에게 전달해 주시면 됩니다.

심사 중인 앱은 `POST /v1/identify_crop`만 호출합니다. 그 경로는 새 앱이 나가기 전까지 유지해 주세요.

---

## LLM에 붙여 넣을 글

```
당신은 PillCheck 서버(C:\pillserver, API 0.6)를 읽고, 앱 개발자에게 돌려줄 답장만 작성합니다. 코드를 수정하지 마세요. 파일을 삭제하지 마세요. 환경변수 PC_DUR_KEY, API 키, 토큰 값은 출력하지 마세요. 문서에만 있고 코드·CSV에 없는 숫자는 만들지 마세요.

읽을 위치:
- C:\pillserver\server\main.py
- C:\pillserver\server\vote.py
- C:\pillserver\server\dur.py
- C:\pillserver\server\config.py
- C:\pillserver\data\imprint_corpus.csv
- HANDOVER_KO.md
- 공개 파일에 없는 약품 목록이 있으면 그 파일 경로도 찾으세요 (파일명에 missing, unpublished, 494, outside 등이 있을 수 있음).

답장은 한국어 마크다운으로, 아래 제목 순서를 지키세요.

# 1. identify_crop 유지
main.py에서 POST /v1/identify_crop 라우트가 있는지 적으세요. 함수 이름과 한 줄 설명을 인용하세요. 없으면 "없음"이라고만 적으세요. 앱 요청: 새 앱이 POST /v1/identify 로 전환되기 전까지 이 라우트를 삭제하지 말 것. 삭제 예정이면 그 계획만 적으세요.

# 2. 응답 JSON 5개
가능하면 서버를 호출하지 말고, main.py가 실제로 반환하는 키만 사용해 JSON을 작성하세요. 각 JSON 위에 "코드 기준 견본" 또는 "실측 응답" 중 하나를 쓰세요. 실측은 이 PC에서 방금 API를 호출해 받은 경우만 해당합니다. 사진 파일은 첨부하지 마세요.

필요한 다섯 가지:
1. POST /v1/identify — status confirmed, drug 객체가 있는 알약 1개
2. POST /v1/identify — status unsure, choices 배열에 K-코드가 2개 이상
3. POST /v1/identify — status unknown, drug는 null. 약품명이 응답의 표시용 필드에 있으면 안 됩니다.
4. POST /v1/identify 알약 2개 이상 + 그 코드들로 POST /v1/dur/check 를 호출했을 때의 interactions 가 1개 이상인 응답. 코드에 그런 예시가 없으면 "저장소에 병용금기 예시 없음"이라고 적고, dur.py의 응답 키만 나열하세요.
5. POST /v1/identify_sides — message_key가 sides_differ 인 응답. 라우트 이름과 form 필드 이름(front, back, front_box)이 코드와 같은지 확인하세요. 다르면 코드 기준으로 고치세요.

각 JSON은 한 덩어리의 유효한 JSON이어야 합니다. score는 cosine이며 확률이 아닙니다. debug 객체는 넣지 마세요.

# 3. 약품 수 하나
imprint_corpus.csv의 데이터 행 수를 세세요. 헤더는 빼세요. 분류 모델 클래스 수가 config.py 또는 모델 로딩 코드에 있으면 그 숫자를 적고 파일 경로를 적으세요. HANDOVER의 4,519 / 4,523 / 4,527 중 코드·CSV와 다른 것이 있으면 "문서 오류"로 표시하세요.

앱 스토어에 쓸 문장은 다음 한 줄만 제안하세요.
"식별 범위: 공개된 AI Hub 경구약제 N종. 목록에 없는 약은 이름을 표시하지 않습니다."
N은 CSV 또는 분류 클래스 중, 앱이 '맞출 수 있는 약품'으로 정할 숫자 하나입니다. 왜 그 숫자인지 두 문장으로 설명하세요.

# 4. 공개되지 않은 494종
K-045325부터 K-060812까지, 또는 저장소에 있는 미공개 코드 목록 파일을 찾으세요. 있으면 경로, 코드 개수, 처음 5개와 마지막 5개만 적으세요. 전체 목록은 data\unpublished_codes.txt 로 저장할 수 있는지 여부만 말하고, 이 답장에는 494개를 전부 붙이지 마세요. 파일이 없으면 "목록 파일 없음"이라고 적으세요. 코드를 지어내지 마세요.

# 5. DUR
dur.py가 호출하는 식약처 서비스 이름을 적으세요. 데이터셋 15059486(품목)과 15056780(성분) 중 코드에 연결된 것만 적으세요. PC_DUR_KEY가 환경변수로 읽히는지만 적고 값은 적지 마세요. listed:false 의 의미를 코드 주석 또는 분기 기준으로 한 문장으로 적으세요.

# 6. 공개 URL
인증 미들웨어가 있는지 main.py에서 확인하세요. 없으면 "인증 없음"이라고 적으세요. tailscale funnel 은 사람이 끌 일인지, 코드로 끄는 일이 아닌지 한 문장으로 적으세요.

# 7. 앱이 지키면 되는 규칙
코드 기준으로 다섯 줄만:
- unknown 일 때 표시하면 안 되는 필드
- choices 를 보여줄 조건
- DUR을 호출하면 되는 status
- 앱이 사진을 자르면 안 되는 이유 (crop 함수 이름)
- score 를 퍼센트로 쓰면 안 되는 이유
```
