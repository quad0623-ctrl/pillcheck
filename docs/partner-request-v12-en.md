# PillCheck collaboration request (app 1.2.0)

Hello, and thank you again for preparing the server and the handover notes so carefully. Your API 0.6 reply made it possible to update the app to the new response format.

I understand you are continuing your studies through Elice, so there is no need to edit the server by hand. Please open this document in the LLM on the server PC and send me its reply as it is. If anything is uncertain, it is perfectly fine for the reply to say "needs confirmation."

---

## Message to send first

Hello. I have updated the app to version 1.2 so that it matches the server API. Could you please give the attached document to the LLM on the server PC?

Please open the `C:\pillserver` folder in Cursor or a similar tool, then paste the entire text in the final box of the document. You do not need to revise the LLM's reply; sending it to me as it is would be very helpful.

If possible, please make a Git commit or a folder backup before any changes. Please do not include real API keys or the DUR key in chat or in the reply.

The attached APK, `PillCheck-1.2.0+5-release.apk`, is for Nox testing. Please try it when convenient. If that is difficult, a server check alone is more than enough.

---

## Address used by the app

`https://desktop-uv0oi23.tail58aa66.ts.net`

| App feature | Server route |
|-------------|--------------|
| Full-photo identification | `POST /v1/identify` |
| Other side of the same pill | `POST /v1/identify_sides` |
| Medicine safety information | `POST /v1/dur/check` |
| Server status | `GET /v1/health` |

The app already depends on the current `pills[]` response, so please keep the existing key names and structure.

## Requests

### Please keep these available during testing

1. Could you leave Tailscale Funnel enabled while phone and Nox testing continues?
2. Could you check that `/v1/health` opens and that DUR is enabled?
3. The earlier app already submitted to the Play Store still calls `POST /v1/identify_crop`. Please keep that route until the new app is released.

### Fixes you previously offered

Please keep the routes and response format, and apply only these changes if you are comfortable doing so.

1. Stop a single-character OCR result from incorrectly setting `imprint_conflict`.
2. Stop `identify_crop` from counting the same crop three times.
3. Add `K-020004` to the unpublished-drug list so that it has 500 rows.

The date and a short summary are enough. If any item should wait, please simply mark it as "deferred."

### Security to plan before the public release

Anyone who knows the address can currently call the server repeatedly. Please do not block the app yet. If you can share a target date for the items below, I will update the app to match.

- The header name the app should send. The app's default is `X-PillCheck-Key`.
- A starting limit of about 10 identification requests and 30 DUR requests per minute.
- Accept only JPEG, PNG, and WebP, with a maximum file size.
- Hide the API docs and detailed errors on the public address.
- Keep original photos and secret keys out of logs.

Please do not write the actual key in this document or in a messenger. If it must be shared, please use a separate secure channel.

## Reply format

Please send the LLM's reply in this format without editing it.

```text
health: OK / FAIL
dur_enabled: true / false
identify_crop kept: yes / no
server changes: applied items or deferred
auth header name:
rate limit:
upload limit:
planned date:
app changes needed:
items needing confirmation:
```

---

## Text to paste into the LLM on the server PC

```text
You are helping a PillCheck partner who is learning through Elice and is not a server specialist. Read C:\pillserver, explain every change in plain English, and do only the requested work.

Before editing:
- Create a Git commit or a folder backup when possible.
- First explain which files will change and why, in short English.
- Never print API keys, tokens, or the PC_DUR_KEY value.
- Do not refactor the architecture, delete files, or replace dependencies.

Contract to preserve:
- Keep the existing JSON keys and pills[] structure for POST /v1/identify, POST /v1/identify_sides, and POST /v1/dur/check.
- Do not delete POST /v1/identify_crop. The app already submitted to the Play Store still uses it.
- score is a cosine value. Do not convert it into a probability.

Allowed changes:
1. Fix single-character OCR results incorrectly setting imprint_conflict.
2. Fix identify_crop counting the same crop three times, without changing its route or response format.
3. Add K-020004 to the unpublished-drug list if the file exists, and report the final row count. If the file does not exist, say "list file not found."

Checks:
- Check GET /v1/health and whether DUR is enabled.
- Explain in one sentence whether Tailscale Funnel is controlled by code or switched on and off by a person.
- Do not enforce authentication now. Only propose a future header name, rate limit, upload limit, and planned date.

Finish with only this reply format:

health:
dur_enabled:
identify_crop kept:
server changes:
auth header name:
rate limit:
upload limit:
planned date:
app changes needed:
items needing confirmation:
files changed:
three concepts the learner should study next:
```
