# PillCheck architecture

This page explains how a photo becomes an answer.

## Models

| Role | Model |
|---|---|
| Find pills | PillNet detector |
| Recognise appearance | CNN16 and EfficientNet-B0, 4,519 drugs |
| Read the imprint | Our imprint reader, which reads each pill several times at different crops and rotations |
| Second reading | OCR with an attention decoder, checked by a CTC reader |

## System

```mermaid
flowchart LR
    app["📱 Flutter app"] -- HTTPS --> caddy["Caddy<br/>api.sianlab.kr"]
    subgraph oracle["Oracle Cloud Tokyo (CPU)"]
        caddy --> api["FastAPI server"]
        api --> engine["Recognition engine"]
        api --> catalog[("Drug catalogue")]
    end
    api --> dur[["MFDS DUR API"]]
    caddy -. "standby, by DNS switch" .- run["Google Cloud Run"]
```

- Photos are identified one at a time, in arrival order.
- Photos are not stored. Access logs are kept for 3 months; reading records and feedback for 3 years.
- The plain-language DUR texts are written in advance with AI and served from a file. No AI service is called while you use the app. They have not yet been reviewed by a pharmacist.

## From photo to answer

```mermaid
flowchart TD
    p["Photo"] --> d["1. PillNet<br/>find and number each pill"]
    d --> a["2a. Appearance<br/>CNN16 · EfficientNet-B0"]
    d --> i["2b. Imprint<br/>imprint reader · OCR"]
    d --> l["2c. Looks<br/>shape and colour"]
    a --> v["3. Vote"]
    i --> v
    l --> v
    v --> g["4. Safety checks<br/>does anything contradict the name?"]
    g --> c["✅ confirmed"]
    g --> u["🟡 unsure: candidates"]
    g --> n["❔ unknown: retake or other side"]
```

**Why several sources?** Each fails differently. An appearance model can be confident about a look-alike. A text reader can complete a word it only half saw. A name is confirmed only when independent sources support it, and later checks can only make the answer more cautious.

**Beyond the photo set.** Imprints are also searched in the MFDS national catalogue. A drug found by text alone is offered as a suggestion, not confirmed.

## API

| Call | Use |
|---|---|
| `POST /v1/identify` | One photo, one or more pills |
| `POST /v1/identify_sides` | Front and back of one pill |
| `GET /v1/drug/{code}/image` | Official drug photo |
| `POST /v1/dur/check` | Interactions and warnings |
| `POST /v1/dur/explain` | Plain-language text (ko / en) |
| `POST /v1/feedback` | User correction |
| `GET /v1/health` | Server status |

## Our shipping rule

A change to how answers are made goes live only if, on every test set, it adds **no new wrong "confirmed"** and loses **no correct "confirmed"**. One release was rolled back the same day it failed this on a real medicine. Many experiments that looked good never shipped.

## Synthetic data

Details, sample images and numbers: [SYNTHETIC_DATA.md](SYNTHETIC_DATA.md).

### The problem

The training photos show one physical tablet per drug. A model can learn that tablet's scratches and speckles as if they were the drug.

### PillForge: our pill renderer

PillForge draws pills from scratch. A pressed imprint has no ink; you see it only because of light and shadow on the grooves. So PillForge builds the surface as a height map and then lights it: shaded walls, darker grooves, glossy highlights. Then it varies everything else (text, font, depth, shape, size, colour, wear, lamp direction, tilt, blur, camera noise).

The same text lands on thousands of different tablets, so the letters are what the reader has to learn. PillForge renders are part of the training data for our imprint readers.

### Blender: photoreal soft gels

Soft gels were our hardest case: glossy, see-through, printed on a curved shell. We tried rendering them properly in Blender (Cycles, real-world lighting, a glass shell with tinted fill, print wrapped on one side, phone-like blur and noise), about 6,400 scenes in an overnight run.

The renders looked convincing. The results did not follow:

- Reading of our real soft-gel test photos did not improve.
- The reader started to "see" text on blank faces slightly more often.
- The detector found more gels but also more things that were not pills.

So we shipped none of it. Looking real to us was not the same as helping the model, and the next step for gels is more real photos.

## Our own photos

We photographed 18 over-the-counter pills ourselves, on white paper and dark cloth. One set (245 photos) lets real photos of those pills add a vote. A second set (about 90 photos, other places and light) is kept only as an exam. The gains on the exam set were modest, and soft gels mostly come out as "possible, right drug first" rather than "confirmed".

## What is next

- Fewer missed pills on phone photos
- Better reading of tilted and lowercase imprints
- Soft gels
- Faster answers on CPU
- A larger two-sided phone test

Progress is tracked in [Issues](../../../issues).
