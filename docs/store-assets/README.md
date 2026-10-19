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
3. **스크린샷 8장**: HTML 목업(`#slide-*`)은 더 이상 쓰지 않습니다. 실제 앱 화면을 캡처해 `captures/<ko|en>/01–08.png`에 두고 `node compose-screenshots.cjs`로 `png-*/screenshot-*.png`를 만듭니다 (S24+ 프레임 + Android 상태바/제스처 바). 캡처는 Flutter 웹 빌드를 384×786dp @3.75(S24+ 앱 영역)로 열고 실제 서버·실제 알약 사진(`Desktop/pc5k_inference_kit`)으로 진행했습니다. 목업이나 iPhone 프레임은 Play "혼동을 야기하는 주장" 정책 위반 사유가 됩니다 (2026-10-16 거부 사례).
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
