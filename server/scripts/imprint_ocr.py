"""Open reading of whatever is on the face, then catalog lookup.

The product decoder can only emit ~35 trained strings. That is a lookup
pretending to be a reader. This module runs RapidOCR on a high-res crop
so printed stamps like palBU come out as letters. Debossed (inkless)
stamps may still fail; the caller then falls back to the closed decoder
and must not present that fallback as a reading unless it matches catalog.
"""

from __future__ import annotations

import difflib
import re
from dataclasses import dataclass

import cv2
import numpy as np

_ENGINE = None


def _norm(text: str) -> str:
    return re.sub(r"[^A-Za-z0-9가-힣]", "", text or "").upper()


def _confusable(text: str) -> str:
    t = _norm(text)
    return t.replace("0", "O").replace("1", "I").replace("|", "I")


def _engine():
    global _ENGINE
    if _ENGINE is None:
        from rapidocr_onnxruntime import RapidOCR
        _ENGINE = RapidOCR()
    return _ENGINE


def _prepare(crop_rgb: np.ndarray, min_side: int = 420) -> np.ndarray:
    im = crop_rgb
    h, w = im.shape[:2]
    scale = max(min_side / max(min(h, w), 1), 1.0)
    if scale > 1.05:
        im = cv2.resize(im, (int(w * scale), int(h * scale)), interpolation=cv2.INTER_CUBIC)
    lab = cv2.cvtColor(im, cv2.COLOR_RGB2LAB)
    lab[..., 0] = cv2.createCLAHE(clipLimit=2.0, tileGridSize=(8, 8)).apply(lab[..., 0])
    return cv2.cvtColor(lab, cv2.COLOR_LAB2RGB)


def _read_view(im: np.ndarray) -> tuple[str, float]:
    try:
        out, _elapse = _engine()(im)
    except Exception:
        return "", 0.0
    if not out:
        return "", 0.0
    parts, confs = [], []
    for row in out:
        if len(row) < 3:
            continue
        text, conf = str(row[1]), float(row[2])
        if conf < 0.25 or not _norm(text):
            continue
        parts.append(text.strip())
        confs.append(conf)
    if not parts:
        return "", 0.0
    return "".join(parts), float(sum(confs) / len(confs))


@dataclass
class OcrRead:
    text: str
    conf: float
    source: str = "ocr"


def read_imprint(crop_rgb: np.ndarray) -> OcrRead:
    """Read letters on a crop. Tries 0/90/180/270 — 500 sideways is still 500."""
    pre = _prepare(crop_rgb)
    cand = []
    for k in range(4):
        im = np.ascontiguousarray(np.rot90(pre, k)) if k else pre
        cand.append(_read_view(im))
    cand.sort(key=lambda x: (len(_norm(x[0])), x[1]), reverse=True)
    text, conf = cand[0]
    return OcrRead(text=text, conf=conf, source="ocr" if text else "")


_JUNK = set("I1LO0")


def is_junk_ocr(text: str) -> bool:
    """Wood grain, glare, and 1-2 confusable sticks are not a reading."""
    n = _norm(text)
    if len(n) <= 1:
        return True
    if len(n) <= 2 and set(n) <= _JUNK:
        return True
    return False


def is_real_ood(text: str, imprint_to_codes: dict[str, list[str]]) -> bool:
    """A real stamp that matches nothing in the 30.

    NOTE FOR CALLERS: this is *evidence*, not a verdict. It used to end
    inference on its own, and that cost a correct answer: on 훼스탈플러스정
    (K-007024, catalog stamp `훼스탈PLUS`) RapidOCR returned only the Latin
    half, `PLUS`. That was "real but unmatched", so the app declared the pill
    outside the catalog and returned — while the A2 classifier was holding the
    right answer at 77%. Weigh this against the other sources; never let it
    veto them.
    """
    if is_junk_ocr(text):
        return False
    matched, _ = match_catalog(text, imprint_to_codes)
    return matched is None and len(_norm(text)) >= 3


_HANGUL = "가-힣"


def _tokens(key: str) -> list[str]:
    """Split a stamp into script runs: 훼스탈PLUS -> ['훼스탈', 'PLUS'].

    Real stamps mix Hangul, Latin and digits, and OCR usually returns only the
    run it could read. The catalog stores stamps with the separator already
    stripped (`front_text`), so the runs are recovered here rather than needing
    a second column.
    """
    return [t for t in re.findall(f"[{_HANGUL}]+|[A-Z]+|[0-9]+", key) if t]


def _levenshtein(a: str, b: str) -> int:
    if a == b:
        return 0
    if not a or not b:
        return len(a) or len(b)
    prev = list(range(len(b) + 1))
    for i, ca in enumerate(a, 1):
        cur = [i]
        for j, cb in enumerate(b, 1):
            cur.append(min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (ca != cb)))
        prev = cur
    return prev[-1]


# Guards on the partial rules. Both sides have to be long enough and the
# overlap has to be a real fraction of the reading, or short stamps leak: the
# catalog contains BT, DC, GR, CR, TS, KS, YH, SI, YI and 24, and without the
# COVER floor any long misread that happens to contain "BT" names that drug.
# Measured on 4,000 random strings per length, old matcher vs unguarded vs now:
#   len 3   old 0.00%   loose 4.45%   guarded 0.95%
#   len 4   old 0.00%   loose 2.27%   guarded 0.18%
#   len 6   old 0.00%   loose 4.58%   guarded 0.00%
#   len 8   old 0.00%   loose 6.83%   guarded 0.00%
# The residual at length 3 is the one-edit rule reaching 3-character stamps
# (BR4, AA3, G80, CTS), which is the case it exists for; a match is one
# weighted vote now, not a verdict, so ~1% on random noise is affordable.
# `PLUS` -> K-007024 still fires at 0.97. Re-run
# `python imprint_ocr.py --selftest-match` after touching any number here.
_MIN_Q = {"token": 3, "affix": 3, "substr": 4, "fuzzy": 3}
_MIN_KEY_PARTIAL = 4      # a partial rule may not name a stamp shorter than this
_MIN_COVER = 0.5          # shorter / longer, for the two strings being compared


def _cover(a: str, b: str) -> float:
    return min(len(a), len(b)) / max(len(a), len(b), 1)


def _score_key(n: str, f: str, key: str) -> float:
    """Best score for one reading against one catalog stamp. 0.0 = no rule fired."""
    if n == key or f == key:
        return 1.00

    toks = _tokens(key)
    best = 0.0

    for q in (n, f):
        if not q:
            continue

        # exact whole token: `PLUS` against 훼스탈|PLUS
        if len(q) >= _MIN_Q["token"] and q in toks:
            best = max(best, 0.97)

        partial_ok = (
            len(key) >= _MIN_KEY_PARTIAL and _cover(q, key) >= _MIN_COVER
        )

        # the reading is one end of the stamp, or the stamp is one end of it
        if partial_ok and len(q) >= _MIN_Q["affix"] and (
            key.startswith(q) or key.endswith(q)
            or q.startswith(key) or q.endswith(key)
        ):
            best = max(best, 0.94 - 0.01 * min(abs(len(key) - len(q)), 6))

        # contained anywhere
        if partial_ok and len(q) >= _MIN_Q["substr"] and (q in key or key in q):
            best = max(best, 0.90 - 0.01 * min(abs(len(key) - len(q)), 6))

        # one character wrong inside a single token
        if len(q) >= _MIN_Q["fuzzy"]:
            for t in toks:
                if (len(t) >= _MIN_Q["fuzzy"] and abs(len(t) - len(q)) <= 1
                        and _levenshtein(q, t) <= 1):
                    best = max(best, 0.91)

        # whole-string similarity, the original rule, kept as the floor
        s = difflib.SequenceMatcher(None, q, key).ratio()
        if s >= 0.86 and abs(len(q) - len(key)) <= 2:
            best = max(best, s)

    return best


def match_catalog(text: str, imprint_to_codes: dict[str, list[str]]) -> tuple[str | None, float]:
    """Return (code, score) if the reading identifies one of the 30 drugs.

    Hierarchical, strongest rule first: exact stamp, exact segment token,
    prefix/suffix, substring, one-edit token, then whole-string similarity.
    A partial reading is a real reading — `PLUS` is the back half of
    `훼스탈PLUS` and should name that drug, which plain SequenceMatcher could
    not do (ratio 0.727 against a 0.86 threshold, length gap 3 against a limit
    of 2).

    The catalog is 30 drugs, so a loose rule is affordable — but only while it
    stays unambiguous. When two different K-codes tie at the top score the
    reading does not identify anything and this returns None with that score,
    so the caller can still use it as weak evidence.
    """
    n = _norm(text)
    f = _confusable(text)
    if len(n) < 2:
        return None, 0.0

    best, winners = 0.0, []
    for key, codes in imprint_to_codes.items():
        uniq = list(dict.fromkeys(codes))
        if len(uniq) != 1:          # stamp shared by two drugs: never decisive
            continue
        s = _score_key(n, f, key)
        if s <= 0.0:
            continue
        if s > best + 1e-9:
            best, winners = s, [uniq[0]]
        elif abs(s - best) <= 1e-9 and uniq[0] not in winners:
            winners.append(uniq[0])

    if len(winners) == 1:
        return winners[0], best
    return None, best


# ------------------------------------------------------------------ selftest
def _load_catalog() -> dict[str, list[str]]:
    import csv as _csv
    import json as _json
    from collections import defaultdict
    from pathlib import Path
    root = Path(__file__).resolve().parents[2]
    codes = set(_json.loads((root / "runs" / "product" / "codes.json")
                            .read_text(encoding="utf-8")))
    out: dict[str, list[str]] = defaultdict(list)
    with (root / "docs" / "imprint_corpus.csv").open(encoding="utf-8-sig") as f:
        for r in _csv.DictReader(f):
            code = r.get("code") or ""
            if code not in codes:
                continue
            for key in ("front_text", "back_text"):
                t = _norm(r.get(key) or "")
                if t and code not in out[t]:
                    out[t].append(code)
    return out


def selftest_match() -> None:
    """Precision and recall of match_catalog against the real 30-drug catalog.

    Two things must hold. Every full stamp still names its own drug, and a
    random string almost never names any drug -- the partial rules are only
    affordable because the catalog is small, and this is what proves they did
    not become a wildcard.
    """
    import random
    import string

    cat = _load_catalog()

    missed = []
    for stamp, codes in sorted(cat.items()):
        got, _score = match_catalog(stamp, cat)
        want = codes[0] if len(set(codes)) == 1 else None
        if got != want:
            missed.append((stamp, got, want))
    print(f"full stamps: {len(cat) - len(missed)}/{len(cat)} resolve to their own code")
    for stamp, got, want in missed:
        print(f"  MISS {stamp!r} -> {got} (want {want})")

    known = [("PLUS", "K-007024"), ("훼스탈", "K-007024"),
             ("훼스탈PLUS", "K-007024"), ("paIBU", None), ("IBUPROFEN", None)]
    for text, want in known:
        got, score = match_catalog(text, cat)
        flag = "ok " if got == want else "BAD"
        print(f"  {flag} {text!r:14s} -> {got} ({score:.2f}), want {want}")
        if got != want:
            missed.append((text, got, want))

    random.seed(7)
    alphabet = string.ascii_uppercase + string.digits
    worst = 0.0
    for length in (2, 3, 4, 5, 6, 8, 10):
        n = 4000
        hits = sum(
            match_catalog("".join(random.choice(alphabet) for _ in range(length)),
                          cat)[0] is not None
            for _ in range(n)
        )
        rate = hits / n
        worst = max(worst, rate)
        print(f"  random len {length:>2}: {rate:.2%} spuriously named a drug")

    if missed:
        raise SystemExit(f"FAIL: {len(missed)} matching regressions")
    if worst > 0.02:
        raise SystemExit(f"FAIL: spurious-match rate {worst:.2%} exceeds 2%")
    print("match selftest OK")


if __name__ == "__main__":
    import sys as _sys
    if "--selftest-match" in _sys.argv:
        selftest_match()
    else:
        print(__doc__)
