# PillCheck

Take one photo of your pills. PillCheck finds each pill, names it only when two or more sources agree, and explains DUR warnings in plain words.

| | |
|---|---|
| **Package** | `kr.sianlab.pillcheck` ([Google Play](https://play.google.com/store/apps/details?id=kr.sianlab.pillcheck)) |
| **App** | Flutter (`lib/`), Android · UI in ko / en / ja / zh |
| **Production API** | `https://api.sianlab.kr` (partner server, API 0.11.11) |
| **Identifiable by photo** | 4,519 drugs (AI Hub oral-drug images) |
| **Weights** | not in Git: `C:\Users\USER\PillCheck_AI_Project\runs\` or the Elice bucket |
| **Award** | AI Hub data best-practice case, NIA President's Award (technical results, ceremony 2026-12-14) |
| **Team** | 유시안 ([@quad0623-ctrl](https://github.com/quad0623-ctrl)) app & platform · Dagmawe ([@Dagim7](https://github.com/Dagim7)) AI engine & server |

## Architecture

```mermaid
flowchart LR
    subgraph phone["📱 Flutter app"]
        app["Capture or pick a photo"]
    end

    app -- "HTTPS · multipart image" --> dns["api.sianlab.kr<br/>Cloudflare DNS"]
    dns --> caddy

    subgraph oracle["Oracle Cloud Tokyo · partner VM (primary)"]
        caddy["Caddy<br/>Let's Encrypt"] --> api["FastAPI<br/>API 0.11.11"]
    end

    dns -. "switch DNS if Oracle is down" .-> cloudrun["Google Cloud Run<br/>us-central1 (standby)"]

    api --> models[("Detector · CNN16<br/>EfficientNet-B0 · imprint OCR")]
    api --> catalog[("MFDS pill catalog<br/>about 25,000 drugs")]
    api --> dur[["MFDS DUR API"]]
```

## How a pill gets a name

```mermaid
flowchart TD
    photo["📷 One photo, one or more pills"] --> detect["Detector (PillNet)<br/>finds and numbers each pill"]
    detect --> cnn["Photo classifiers<br/>CNN16 · EfficientNet-B0"]
    detect --> ocr["Imprint reader<br/>(OCR)"]
    ocr --> search["MFDS catalog search<br/>imprint · shape · colour"]
    cnn --> vote{"Do 2 or more<br/>sources agree?"}
    ocr --> vote
    search --> vote
    vote -- yes --> ok["✅ Confirmed"]
    vote -- no --> cand["Candidates to choose from<br/>or retake guidance"]
    ok --> durcheck["DUR check<br/>+ plain-language text"]
    cand -- "user picks one" --> durcheck
```

If the server cannot tell, the app never guesses a name. A DUR check with no result says "no registered warnings", never "safe".

## API calls from the app

```mermaid
sequenceDiagram
    autonumber
    participant A as App
    participant S as api.sianlab.kr

    A->>S: POST /v1/identify (field image, full photo)
    S-->>A: pills with boxes · confirmed / candidates / unknown
    opt Other side of the same pill
        A->>S: POST /v1/identify_sides
        S-->>A: updated result
    end
    A->>S: GET /v1/drug/{code}/image
    S-->>A: official MFDS photo
    A->>S: POST /v1/dur/check (up to 10 codes)
    S-->>A: DUR items and interactions
    A->>S: POST /v1/dur/explain (ko / en)
    S-->>A: plain-language texts
    opt Feedback on a result
        A->>S: POST /v1/feedback
    end
```

`GET /v1/health` reports server status. Every path can be overridden at build time (`PILLCHECK_IDENTIFY_PATH`, `PILLCHECK_IDENTIFY_SIDES_PATH`, `PILLCHECK_DUR_CHECK_PATH`, `PILLCHECK_DUR_EXPLAIN_PATH`, `PILLCHECK_FEEDBACK_PATH`, `PILLCHECK_HEALTH_PATH`, `PILLCHECK_IMAGE_FIELD`). See `lib/config/api_config.dart`.

## Run (Android)

```powershell
cd C:\Users\USER\pillcheck
flutter pub get
flutter run -d android
```

The default (`PILLCHECK_MOCK=false`) uses the production API. Set `--dart-define=PILLCHECK_MOCK=true` only for internal UI tests; the app then shows a **Demo** badge.

## Release AAB

1. Create `android/key.properties` from `android/key.properties.example`. The upload key (`sign.jks`) is never committed.
2. Build:

```powershell
.\scripts\build-release-aab.ps1
```

The script builds with `PILLCHECK_API_URL=https://api.sianlab.kr` and `PILLCHECK_PRIVACY_URL=https://sianlab.kr/pillcheck-policy`.

## Legacy demo server (30 classes)

`server/` holds the first single-CNN demo (30 drugs). Production uses the partner server above.

```powershell
pip install -r server\requirements.txt
$env:PILLCHECK_CNN_PATH="C:\Users\USER\PillCheck_AI_Project\runs\cnn16_improve\pill_classifier_16improve.keras"
uvicorn server.app.main:app --reload --port 8000
flutter run --dart-define=PILLCHECK_API_URL=http://10.0.2.2:8000
```

## Server deployment

| Folder | Status |
|---|---|
| Partner's Oracle VM (not in this repo) | **Primary** since 2026-11-13 |
| `deploy/cloudrun/` | **Standby.** Live 2026-10-30 to 11-13 |
| `deploy/cloud/` | Not used. Plan for our own Oracle VM; sign-up was blocked |

## Timeline

```mermaid
timeline
    title PillCheck 2026
    July : Topic chosen : Project plan submitted
    August : 30-drug pipeline : Split by shooting session : Detector + classifier
    September : 4,519 drugs trained on A100 x2 : Imprint OCR and MFDS catalog : First Play submission
    October : Live demo at project review : Google Play release and EXCO booth : Cloud Run server
    November : Workshop talk : Oracle Tokyo server : Plain-language DUR texts : Small phone-photo test
    December : Light UI v1.2.15 in preparation : AI Hub best-practice award
```

## Branches and releases

```mermaid
%%{init: {'gitGraph': {'mainBranchName': 'master'}}}%%
gitGraph
    commit id: "Play resubmit" tag: "v1.2.11"
    commit id: "cloud server" tag: "v1.2.14"
    branch release/1.2.15
    commit id: "light UI"
    commit id: "store text"
    checkout master
    merge release/1.2.15 tag: "v1.2.15"
```

Work on a branch, open a pull request, merge it, then tag the version that went to Play. Open work is tracked in [Issues](../../issues).

## Folder layout

```
C:\Users\USER\pillcheck\                  ← this repo
C:\Users\USER\PillCheck_AI_Project\runs\  ← .keras weights
```

---

PillCheck is for reference only and does not replace a doctor or pharmacist.
