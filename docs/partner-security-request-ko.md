# PillCheck 서버 공개 운영 보안 요청

앱 1.1.0은 다음 공개 API를 사용합니다.

- `POST /v1/identify`
- `POST /v1/identify_sides`
- `POST /v1/dur/check`
- `GET /v1/health`

현재 인수인계 답변 기준으로 인증 미들웨어가 없고 CORS가 `*`입니다. Tailscale
Funnel URL을 알면 제3자가 GPU 식별 및 DUR API를 반복 호출할 수 있습니다.

## 파트너에게 요청

1. 앱별 API 키 또는 짧은 수명의 서명 토큰을 검토해 주세요.
2. IP/API 키 기준 rate limit을 추가해 주세요.
   - 식별: 분당 10회 수준에서 시작
   - DUR: 분당 30회 수준에서 시작
3. 이미지 업로드 최대 크기와 허용 MIME(`image/jpeg`, `image/png`,
   `image/webp`)을 서버에서 제한해 주세요.
4. `/docs`와 상세 오류·`debug`는 공개 Funnel에서 숨겨 주세요.
5. CORS는 모바일 네이티브 앱 보호 수단이 아니지만, 웹 `/ui`에서 필요한
   origin만 허용해 주세요.
6. 로그에 사진 원본, API 키, DUR 키가 남지 않는지 확인해 주세요.
7. 인증 적용 전에는 앱을 막지 않도록 기존 무인증 API를 유지하고, 새 인증
   헤더 이름과 전환 날짜를 먼저 알려 주세요.

## 회신 요청

```text
인증 방식:
앱 헤더 이름:
rate limit:
업로드 제한:
공개 /docs 처리:
전환 예정일:
앱에서 바꿔야 할 점:
```

키·토큰 실제 값은 문서나 채팅에 적지 말고 별도 안전한 채널로 전달해 주세요.
