# PillCheck 1.2.5 (빌드 10) — UX

**일자:** 2026-09-30 · **API:** 0.11.x 호환 (앱 로직 변경 없음)

## 변경 요약

- **촬영:** 한 줄 코치 (1~4알, 플래시 끄기, 흰 알약·어두운 배경)
- **분석 대기:** 3단계 진행 문구 + 진행 막대 (알약 찾기 → 각인 → 이름)
- **결과:** 상태 칩·약 이름 상단, **내 사진 crop | 공식 사진** 나란히 비교
- **온보딩:** 4,519종·후보 최대 8·참고용 문구, 촬영 팁 5번째 항목
- **6개 언어** 동일 반영

## 검수

- `flutter test` 11 passed
- `flutter analyze` — info 2 (tool 스크립트만)
- Release APK/AAB, prod `PILLCHECK_API_URL` dart-define

## 산출물

- `PillCheck-1.2.5+10-release.apk`
- `PillCheck-1.2.5+10-release.aab`
