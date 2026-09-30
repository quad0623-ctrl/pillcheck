# PillCheck — MFDS imprint index

Date: 2026-09-28  
From: app side (Sian)  
App: 1.2.1

Hello. Thank you for the review of the MFDS pill-identification data. Please use this note as the contract for that work. No server change is needed before the data portal approves the download.

Please do not include API keys, tokens, or `PC_DUR_KEY` in the reply.

---

## Agreement

The photo catalog stays at 4,519 drugs. The MFDS imprint data is a separate lookup. We use it only when the photo model does not name a drug, or when the user corrects the imprint that was read.

About 24,702 products have identification data on the Korea Pharmaceutical Information Center board (2026-09-28). Please treat 24,702 as the working figure. The exact count is whatever the approved download contains. Please do not use 36,000.

One official studio photo per drug is not enough to train the classifier. Please use those photos only to test and improve the imprint reader. This dataset does not fix phone-photo problems such as glare, brightness, or blur.

---

## When to search

Search the MFDS imprint index only in these cases:

1. The photo model did not name a drug (`outside_catalog` or no confirmed drug).
2. The user corrected the imprint text.

If the photo model already named a drug inside the 4,519, leave that result as it is.

Normalize the imprint before matching: ignore letter case and spaces. A row matches when the normalized text equals the front imprint or the back imprint. Return at most 8 candidates. If more than 8 match, ask for a photo of the other side instead of sending a long list.

If nothing matches, keep the current behavior: send the imprint text and do not send a drug name.

One match is still not a confirmation. The same imprint can belong to more than one drug. Every imprint-only result stays `status: "unsure"`. Please do not send `confirmed` for these rows, and please do not send a score.

---

## What to store on the server

After approval, download the text once and keep it on the server:

- drug name
- item sequence (`item_seq`)
- shape
- color
- front imprint
- back imprint

Please keep the photos and the data-portal key on the server. Do not put them in the app.

A drug found only by imprint is marked “needs confirmation” in the app. The user chooses a candidate. The app calls DUR only after that choice. If DUR has no listed warning, the app must not say the drug is safe.

---

## Response to send

Please keep the existing `pills[]` keys on `POST /v1/identify` and `POST /v1/identify_sides`. Please also keep `POST /v1/identify_crop` for the app already in Play review.

When imprint candidates exist, send the pill like this:

```json
{
  "status": "unsure",
  "drug": null,
  "message_key": "imprint_candidates",
  "message_params": { "text": "DK" },
  "imprint": { "text": "DK" },
  "choices": ["197400040"],
  "candidates": [
    {
      "code": "197400040",
      "name_ko": "인데놀정 10mg",
      "name_en": "Indenol Tab. 10mg",
      "item_seq": "197400040",
      "shape": "원형",
      "color1": "하양"
    }
  ]
}
```

`code` is the value the app sends back to `POST /v1/dur/check` after the user chooses. For a drug already in the photo catalog, keep the existing code. For a drug found only by imprint, use `item_seq` as `code`. Please make `/v1/dur/check` accept both.

The app will show: “These drugs share this imprint. Please confirm.” The user then picks one. Please confirm this JSON before changing the server, and the app will follow it.

---

## Reply

Please send the reply in this form.

```text
dataset id:
exact row count after download, or "not downloaded yet":
text fields available:
images stored on server only: yes / no
imprint search only when unnamed or user-corrected: yes / no
max candidates: 8
single match stays unsure: yes / no
dur/check accepts item_seq and catalog code: yes / no / needs confirmation
server change before approval: none
questions:
```
