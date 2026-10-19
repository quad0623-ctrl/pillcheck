# PillCheck — Play Store 그래픽 (HTML 목업)

에뮬레이터 없이 **브라우저에서 PNG로 저장**하는용입니다. FWA/에디토리얼 톤 + 앱 Clinical 팔레트(`#1F4D4A`, `#F4F1EA`) 유지.

## 파일

| 파일 | 용도 |
|------|------|
| `play-store-graphics.html` | 한국어 — 기능 그래픽 + 스크린 8장 |
| **`play-store-graphics-en.html`** | **English (en-US) — Play 업로드용** |
| **`png-en/`** | **English PNG (Play에 바로 업로드)** |
| `png-ko/` | 한국어 PNG |
| `export-store-png.cjs` | HTML → PNG 재생성 (`node export-store-png.cjs`, puppeteer 필요) |
| `../play-store-screens-copy.md` | 헤드라인·카피 (Don't 준수) |

### Play Console에 올릴 파일 (English · `png-en/`)

| Play 항목 | 파일 |
|-----------|------|
| 앱 아이콘 512 | `app-icon-512.png` |
| 그래픽 1024×500 | `feature-graphic-1024x500.png` |
| 휴대전화 스크린샷 | `screenshot-01.png` … `screenshot-08.png` |

## PNG 저장 방법 (Windows)

1. Chrome/Edge로 `play-store-graphics.html` 열기 (로컬 `file://` OK).
2. **기능 그래픽**: `#feature-1024x500` 블록만 보이게 스크롤 → Win+Shift+S 또는 [GoFullPage](https://gofullpage.com) 대신 **개발자 도구**:
   - F12 → 요소 선택 → `#feature-1024x500` 우클릭 → **Capture node screenshot** (Chrome).
3. **스크린샷 8장**: `#slide-1` … `#slide-8` 각각 동일하게 **Capture node screenshot**.
4. Play Console 업로드:
   - 기능 그래픽: **1024×500**
   - 폰: **1080×1920** (9:16) 권장

## 512 아이콘 (고해상도)

`node export-app-icons.cjs`로 스토어 512 아이콘과 런처 아이콘(Android legacy·adaptive, iOS, web)을 **같은 디자인으로 한 번에** 생성합니다. 아이콘을 바꾸면 반드시 둘 다 다시 생성하세요 — 설치 아이콘과 스토어 아이콘이 다르면 Play "혼동을 야기하는 주장" 정책으로 거부됩니다 (2026-10-16 거부 사례).

## 트렌드 재점검 요약 (2026 Play)

- ✅ 다크/라이트 슬라이드 교차 (스토어 피드 리듬)
- ✅ 대형 타이포 + 그레인·메시 그라데이션 (과한 3D·네온 없음 — 의료 신뢰)
- ✅ UI는 **목업** (실기와 90% 유사, Demo 배지·면책 바 포함)
- ❌ 99%·진단·복용 권유 문구 없음

## iOS (추후)

동일 PNG를 App Store Connect에 사용 가능 (6.7" 등 크롭만 확인).
