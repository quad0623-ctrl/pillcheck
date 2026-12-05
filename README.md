# PillCheck

**Photograph your pills. PillCheck finds each one, tells you what it is when the evidence is strong enough, and warns you about combinations that should not be taken together.**

[Google Play](https://play.google.com/store/apps/details?id=kr.sianlab.pillcheck) · [Architecture](docs/ARCHITECTURE.md) · [Open issues](../../issues)

> 🏆 **NIA AI Hub data best-practice case (우수사례), technical results**: President's Award of the National Information Society Agency. Ceremony and talk on 14 December 2026 at COEX, Seoul.

## Why we built it

Loose pills lose their names. The box is gone, the pharmacy bag is mixed up, and searching by shape and colour gives you a hundred look-alikes. We wanted a photo to be enough, and we wanted the app to say "I'm not sure" when it is not sure.

## What it does

- Finds one or several pills in a single photo
- Names a pill from the photo, or shows candidates for you to pick from
- Asks for the other side when one side is not enough
- Checks Korea's official DUR data (MFDS) for interactions, with a plain-language explanation
- Works in Korean, English, Japanese and Chinese

**One rule matters more than the rest:** the app does not guess. A wrong name is worse than no name. And when DUR returns nothing, we say "no registered warnings", never "safe".

## Where we stand

| | |
|---|---|
| Drugs identifiable by photo | 4,519 (AI Hub oral-drug images) |
| App | 1.2.14 on `master`, 1.2.15 in preparation |
| Server | API 0.11.11, CPU only, Oracle Cloud Tokyo, with a Cloud Run standby ([overview](docs/server-overview.md)) |
| Speed (13 Nov) | about 8 s for one pill, about 46 s for a photo of four |
| Small phone test | 39 photos (45 pills, 13 drugs), re-judged under rotation and brightness changes: 56% of 803 judgments gave the right answer, and none was wrongly marked "confirmed" |

We also photographed 18 over-the-counter pills ourselves: 245 photos to teach with, and about 90 taken separately and kept only for testing.

That phone test is small, and phones are still our weakest ground. Soft gel capsules, tilted or lowercase imprints, and pills the detector misses are what we are working on next. See the [issues](../../issues).

## How it works, in one picture

```mermaid
flowchart LR
    A["📱 App<br/>one photo"] --> B["Find the pills<br/>PillNet"]
    B --> C["Look at each pill<br/>CNN16 · EfficientNet-B0"]
    B --> D["Read the imprint<br/>imprint reader · OCR"]
    C --> E{"Do independent<br/>clues agree?"}
    D --> E
    E -- yes --> F["✅ Confirmed"]
    E -- "not enough" --> G["Candidates<br/>or retake"]
    F --> H["DUR check"]
    G -- "you pick" --> H
```

The full picture, including our synthetic data work with PillForge and Blender, is in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## How we trained it

Not only on photos. Besides AI Hub images and official MFDS pill photos, we trained the imprint readers on **synthetic pills drawn by PillForge**, our own renderer, using letters, shapes, colours and sizes from AI Hub labels and the MFDS list. See [training data and PillForge](docs/SYNTHETIC_DATA.md).

## The project so far

| 2026 | |
|---|---|
| August | 30 drugs; found and fixed a data leak; detector + classifier |
| Early September | First PillForge reader; EfficientNet-B0 and CNN improvements |
| Late September | 4,519 drugs, our own OCR, MFDS national list, DUR warnings |
| October | Safety rules, our own phone photos, Google Play release, exhibition |
| November | Move to Oracle Cloud Tokyo, faster CPU server |
| December | New web page, AI Hub best-practice award |

## Run the app (Android)

```powershell
flutter pub get
flutter run -d android
```

The app talks to the production API by default. Use `--dart-define=PILLCHECK_MOCK=true` only for UI tests; it shows a **Demo** badge. API paths can be overridden at build time, see `lib/config/api_config.dart`.

## Build a release

1. Create `android/key.properties` from `android/key.properties.example`. The upload key is never committed.
2. Run:

```powershell
.\scripts\build-release-aab.ps1
```

The script sets `PILLCHECK_API_URL=https://api.sianlab.kr` and `PILLCHECK_PRIVACY_URL=https://sianlab.kr/pillcheck-policy`.

## Built with

| Part | Open-source tools |
|---|---|
| App | Flutter |
| Training | Python, PyTorch, torchvision (ImageNet weights for EfficientNet-B0), OpenCV, NumPy, Pillow |
| Server | FastAPI, Uvicorn, ONNX Runtime, Caddy |
| 3D experiments | Blender |

## Repository map

| Path | What is in it |
|---|---|
| `lib/` | Flutter app |
| `test/`, `tool/` | Tests and screenshot tooling |
| `docs/` | Architecture, training data, store material, partner notes |
| `deploy/cloudrun/` | Standby server (was live 30 Oct to 13 Nov) |
| `deploy/cloud/` | Unused earlier deployment plan |
| `server/` | First 30-drug demo server, kept for history. Production does not use it |

## How we work

Branch, pull request, merge, then tag the version that went to Google Play. Open work lives in [Issues](../../issues). Details: [CONTRIBUTING.md](CONTRIBUTING.md).

## Team

- **유시안** ([@quad0623-ctrl](https://github.com/quad0623-ctrl)): app and platform
- **Dagmawe** ([@Dagim7](https://github.com/Dagim7)): AI engine and server

## Data

Built with pill images from [AI Hub](https://www.aihub.or.kr) (NIA) and public drug and DUR information from the Ministry of Food and Drug Safety (MFDS).

---

*PillCheck is for reference only. It does not replace a doctor or pharmacist.*
