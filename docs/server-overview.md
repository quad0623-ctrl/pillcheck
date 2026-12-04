# 서버 개요 (2026-12-04)

| | |
|---|---|
| 앱이 부르는 주소 | `https://api.sianlab.kr` |
| 운영 서버 | Oracle Cloud 도쿄 (Arm, CPU), 2026-11-13부터 |
| 예비 서버 | Google Cloud Run (us-central1), DNS를 바꿔 전환 |
| API 버전 | 0.11.11 |
| 앱 대기 시간 | 사진 150초, DUR 60초, 쉬운 설명·피드백 15초 |

## API

| 호출 | 용도 |
|---|---|
| `POST /v1/identify` | 사진 1장 (알약 1개 이상) |
| `POST /v1/identify_sides` | 알약 1개의 앞·뒷면 |
| `GET /v1/drug/{code}/image` | 공식 약 사진 |
| `POST /v1/dur/check` | DUR 병용금기·주의사항 |
| `POST /v1/dur/explain` | 쉬운 설명 (ko / en) |
| `POST /v1/feedback` | 사용자가 고른 약 |
| `GET /v1/health` | 서버 상태 |

## 보관

- 사진은 저장하지 않습니다.
- 접속 기록 3개월, 판독 기록·피드백 3년. 매일 날짜 기준으로 삭제합니다.

## 쉬운 설명

AI로 미리 써 둔 파일에서 보여 줍니다. 사용 중에는 AI를 호출하지 않습니다. 약사 검수 전입니다.

구조는 [ARCHITECTURE.md](ARCHITECTURE.md)를 보세요.
