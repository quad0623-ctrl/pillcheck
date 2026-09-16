#!/usr/bin/env python3
"""Load last.pt and name a pill + read its imprint.

Inference policy:
  1. EXIF-normalize. Detect. Deskew to the major axis.
  2. Drug head on that crop only — no 90/180 voting on the name.
  3. Hard shape + color veto on the detector box / crop, not the softmax.
  4. Read letters first (RapidOCR for ink). Then Stage A reader for deboss.
  5. A blank / side / score face is NOT "unknown drug". Ask to flip it.
  6. "Outside the catalog" is an ACCUMULATED score, not a veto. Real letters
     that match nothing (palBU) are one term in it; so are an unmatched
     reader string, two unconfident classifiers, and a missing detector box.
     Nothing short of that ends inference early — a partial ink read used to,
     and threw away a correct 77% answer on 훼스탈플러스.
  7. Junk OCR (I, O, 11) is treated as unread, not as a 31st drug.
  8. Name a drug on weighted agreement across 16-improve, EfficientNet A2,
     ink OCR and the imprint reader. The confirm threshold equals the two
     weakest sources agreeing, so no single source can ever confirm alone
     (Stage A saying HT on a blank Tylenol is still not a name) while the
     weights decide which pair wins when two pairs disagree.
  9. Both CNNs still run when the detector misses. Kind=BLANK does not
     hide real letters. Color veto applies to studio crops.
"""

from __future__ import annotations

import csv
import json
import math
import sys
from collections import defaultdict
from dataclasses import dataclass, field
from pathlib import Path

import cv2
import numpy as np
import torch
from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parents[2]
SCRIPTS = Path(__file__).resolve().parent
sys.path.insert(0, str(SCRIPTS))

import importlib.util

spec = importlib.util.spec_from_file_location("prod", SCRIPTS / "26_train_product.py")
prod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(prod)

import pillcheck_crop as pc

# NOT pc.MARGIN. The torch product/imprint model in 26_train_product.py was
# trained on 1.22 crops, so serving it 1.30 would be the very geometry
# mismatch that cost the 16-improved classifier 15 points. The margin stays
# 1.22 here; only the window arithmetic is now shared, so the two margins are
# a deliberate difference in one place rather than two copies of a formula.
MARGIN = 1.22
KINDS = ["TEXT", "LOGO", "SCORE_ONLY", "BLANK"]
# After deskew: try to *read*, not to rename. Extra angles exist because
# a user will not hold the tablet "the right way up".
# 0° = deskewed view. 180° = inverted text on the same crop.
# Do NOT keep spinning (90/45/…) until the predicted drug's catalog
# string appears — that is how palBU became "confirmed" YHCNT.


@dataclass
class Prediction:
    code: str
    name_ko: str
    name_en: str
    drug_conf: float
    imprint: str
    imprint_conf: float
    kind: str
    top5: list[tuple[str, str, float]]
    box: tuple[int, int, int, int]
    crop_rgb: np.ndarray
    imprint_agrees: bool = False
    imprint_unknown: bool = False
    raw_imprint: str = ""
    outside_set: bool = False
    observed_color: str = ""
    warning: str = ""
    notes: list[str] = field(default_factory=list)
    bbox_aspect: float = 1.0
    imprint_source: str = ""
    face: str = ""
    unconfirmed: bool = False
    cnn_code: str = ""
    cnn_name: str = ""
    cnn_conf: float = 0.0
    cnn_dissent: bool = False
    cnn_error: str = ""
    cnn_file: str = ""
    cnn2_code: str = ""
    cnn2_name: str = ""
    cnn2_conf: float = 0.0
    cnn2_file: str = ""
    votes: list[tuple[str, str, str, float]] = field(default_factory=list)
    detector_found: bool = False


def crop_from_box(im: np.ndarray, box, size: int) -> np.ndarray:
    return cv2.resize(_square_from_box(im, box), (size, size), interpolation=cv2.INTER_AREA)


def _square_from_box(im: np.ndarray, box) -> np.ndarray:
    """Square 1.22-margin window, sliced out of an HWC numpy frame.

    The window comes from pillcheck_crop.square_window -- the same arithmetic
    pill_pipeline and the training scripts use -- at this model's own margin.
    Verified over the 35855 boxes in docs/pill_bboxes.csv: identical to the
    formula this replaced to within 1 px, and now exactly square, which the
    old rounding was not on about half of them.
    """
    H, W = im.shape[:2]
    left, top, right, bottom = pc.square_window(box, int(W), int(H), "xywh", MARGIN)
    crop = im[top:bottom, left:right]
    return crop if crop.size else im


def _masks(gray: np.ndarray) -> list[np.ndarray]:
    blur = cv2.GaussianBlur(gray, (7, 7), 0)
    out = []
    edges = cv2.Canny(blur, 35, 110)
    k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (7, 7))
    out.append(cv2.morphologyEx(edges, cv2.MORPH_CLOSE, k, iterations=2))
    out.append(cv2.dilate(edges, k, iterations=2))
    adapt = cv2.adaptiveThreshold(
        blur, 255, cv2.ADAPTIVE_THRESH_GAUSSIAN_C, cv2.THRESH_BINARY, 41, 3)
    out.append(adapt)
    out.append(255 - adapt)
    _, otsu = cv2.threshold(blur, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)
    out.append(otsu)
    out.append(255 - otsu)
    return out


def _score_contour(c, H: int, W: int) -> tuple[float, tuple[int, int, int, int]] | None:
    area = float(cv2.contourArea(c))
    frac = area / float(W * H)
    # Phone close-ups often fill more than 62% of the frame. The old cap
    # rejected the tablet and the UI then drew a full-frame box on the
    # pixel edge, so it looked like there was no detector box at all.
    if frac < 0.004 or frac > 0.90:
        return None
    x, y, w, h = cv2.boundingRect(c)
    if w < 12 or h < 12:
        return None
    ar = max(w, h) / max(min(w, h), 1)
    if ar > 5.5:
        return None
    hull = cv2.contourArea(cv2.convexHull(c))
    solidity = area / hull if hull > 1 else 0.0
    if solidity < 0.60:
        return None
    extent = area / float(w * h)
    peri = cv2.arcLength(c, True)
    circ = (4.0 * math.pi * area / (peri * peri)) if peri > 1 else 0.0
    borders = int(x <= 2) + int(y <= 2) + int(x + w >= W - 3) + int(y + h >= H - 3)
    if borders >= 3:
        return None
    size = math.exp(-((math.log(max(frac, 1e-6)) - math.log(0.08)) ** 2) / 1.35)
    oblong = 0.25 if 1.25 <= ar <= 3.2 else 0.0
    score = (
        2.2 * solidity + 1.1 * extent + 0.9 * circ + 1.8 * size + oblong - 0.55 * borders
    )
    return score, (int(x), int(y), int(w), int(h))


def _lab_fg_mask(im: np.ndarray) -> np.ndarray:
    """Foreground vs border colour. Catches a white tablet on dark fabric
    when Canny/Otsu drown in cloth texture."""
    H, W = im.shape[:2]
    lab = cv2.cvtColor(im, cv2.COLOR_RGB2LAB)
    bw, bh = max(4, H // 14), max(4, W // 14)
    border = np.concatenate([
        lab[:bw, :, :].reshape(-1, 3),
        lab[-bw:, :, :].reshape(-1, 3),
        lab[:, :bh, :].reshape(-1, 3),
        lab[:, -bh:, :].reshape(-1, 3),
    ], axis=0)
    bg = np.median(border, axis=0).astype(np.float32)
    dist = np.linalg.norm(lab.astype(np.float32) - bg, axis=2)
    L = lab[:, :, 0].astype(np.float32)
    bg_l = float(bg[0])
    if float(np.median(np.abs(L - bg_l))) >= 12:
        if float(np.median(L)) >= bg_l:
            gap = max(14.0, 0.32 * float(L.max() - bg_l))
            mask = (L - bg_l > gap).astype(np.uint8) * 255
        else:
            gap = max(14.0, 0.32 * float(bg_l - L.min()))
            mask = (bg_l - L > gap).astype(np.uint8) * 255
    else:
        thr = max(16.0, float(np.percentile(dist, 72)))
        mask = (dist >= thr).astype(np.uint8) * 255
    k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9))
    mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, k, iterations=2)
    return cv2.morphologyEx(mask, cv2.MORPH_OPEN, k, iterations=1)


def _best_contour(im: np.ndarray):
    H, W = im.shape[:2]
    gray = cv2.cvtColor(im, cv2.COLOR_RGB2GRAY) if im.ndim == 3 else im
    best_score = -1e9
    best_c = None
    best_box = (0, 0, W, H)
    masks = _masks(gray)
    if im.ndim == 3:
        masks.append(_lab_fg_mask(im))
    for mask in masks:
        cnts, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
        for c in cnts:
            scored = _score_contour(c, H, W)
            if scored is None:
                continue
            score, box = scored
            if score > best_score:
                best_score = score
                best_c = c
                best_box = box
    return best_c, best_box, best_c is not None


def find_pill(im: np.ndarray) -> tuple[tuple[int, int, int, int], bool]:
    """Return (x, y, w, h) and whether a compact tablet was found."""
    _c, box, found = _best_contour(im)
    return box, found


def _major_axis_angle(contour) -> float:
    """Degrees of the long side from +x. Never snap to the minor axis."""
    (_cx, _cy), (rw, rh), ang = cv2.minAreaRect(contour)
    if rw < rh:
        ang += 90.0
    return float(ang)


def _rotate(im: np.ndarray, angle_deg: float) -> np.ndarray:
    """Positive angle = CCW, matching cv2.getRotationMatrix2D."""
    if abs(angle_deg) < 0.5:
        return im
    H, W = im.shape[:2]
    M = cv2.getRotationMatrix2D((W / 2.0, H / 2.0), angle_deg, 1.0)
    return cv2.warpAffine(
        im, M, (W, H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE,
    )


def deskew_long_axis(crop: np.ndarray) -> np.ndarray:
    """Rotate a square crop so the tablet's major axis is horizontal.

    minAreaRect width/height can swap, which used to rotate a landscape
    500-face 90° onto its end. Stage A then hallucinated TYLENOL.
    """
    c, box, found = _best_contour(crop)
    if not found or c is None:
        return crop
    ar = max(box[2], box[3]) / max(min(box[2], box[3]), 1)
    if ar < 1.25:
        return crop
    out = _rotate(crop, -_major_axis_angle(c))
    _c2, box2, ok = _best_contour(out)
    if ok and box2[3] > box2[2] * 1.12:
        out = np.rot90(out, -1)
    return np.ascontiguousarray(out)


def _norm_imprint(text: str) -> str:
    return "".join(ch for ch in (text or "").upper() if ch.isalnum())


def _mm_aspect(row: dict) -> float:
    try:
        lo, sh = float(row.get("long_mm") or 0), float(row.get("short_mm") or 0)
        if sh > 0 and lo > 0:
            return max(lo, sh) / min(lo, sh)
    except ValueError:
        pass
    shape = row.get("shape") or ""
    if shape in ("원형", "삼각형"):
        return 1.0
    if shape == "타원형":
        return 1.5
    if shape == "장방형":
        return 2.0
    return 1.0


def shape_compatible(catalog_aspect: float, bbox_aspect: float) -> bool:
    """Hard veto. Uses detector AABB aspect, never the square network tensor."""
    if catalog_aspect <= 1.15 and bbox_aspect >= 1.45:
        return False
    if catalog_aspect >= 1.70 and bbox_aspect <= 1.20:
        return False
    return True


_COLOR_MAP = {
    "하양": "white", "흰색": "white", "백색": "white",
    "노랑": "yellow", "황색": "yellow", "미황": "yellow",
    "빨강": "red", "적색": "red", "홍색": "red",
    "분홍": "pink", "연두": "green", "초록": "green", "녹색": "green",
    "청록": "cyan", "갈색": "brown", "주황": "orange",
    "투명": "clear", "무색": "clear",
}


def observe_color(crop: np.ndarray) -> str:
    """Cheap center-of-pill color. Enough to stop a yellow softgel matching 빨강."""
    H, W = crop.shape[:2]
    yy, xx = np.ogrid[:H, :W]
    r = 0.30 * min(H, W)
    mask = (yy - H / 2.0) ** 2 + (xx - W / 2.0) ** 2 <= r * r
    if int(mask.sum()) < 20:
        return "other"
    hsv = cv2.cvtColor(crop, cv2.COLOR_RGB2HSV)
    lab = cv2.cvtColor(crop, cv2.COLOR_RGB2LAB)
    h = hsv[..., 0][mask].astype(np.float32)
    s = hsv[..., 1][mask].astype(np.float32)
    v = hsv[..., 2][mask].astype(np.float32)
    b = lab[..., 2][mask].astype(np.float32)
    med_h, med_s, med_v, med_b = np.median(h), np.median(s), np.median(v), np.median(b)
    if med_s < 38 and med_v > 145:
        return "white"
    if med_b >= 148 and 10 <= med_h <= 42:
        return "yellow"
    if med_s >= 40 and (med_h <= 12 or med_h >= 165):
        return "red"
    if med_s >= 40 and 40 <= med_h <= 90:
        return "green"
    if med_s >= 35 and 150 <= med_h <= 175:
        return "pink"
    return "other"


def _catalog_colors(row_or_tokens) -> set[str]:
    if isinstance(row_or_tokens, set):
        return row_or_tokens
    out = set()
    for raw in (row_or_tokens or "").replace(",", " ").split():
        for ko, en in _COLOR_MAP.items():
            if ko in raw:
                out.add(en)
    return out


def color_compatible(catalog: set[str], observed: str) -> bool:
    useful = catalog - {"clear"}
    if not useful or observed == "other":
        return True
    if observed == "white":
        return "white" in useful or useful <= {"white"}
    return observed in useful


class ProductModel:
    def __init__(self, ckpt: Path | str | None = None, *,
                 cnn_path: Path | str | None = None,
                 cnn2_path: Path | str | None = "off",
                 reader: str = "stage_a",
                 use_ocr: bool = True,
                 device: str | None = "cpu"):
        ckpt = Path(ckpt or ROOT / "runs" / "product" / "last.pt")
        self.cnn_enabled = cnn_path != "off"
        self.cnn_path = (None if cnn_path in (None, "", "off") else Path(cnn_path))
        self.cnn2_enabled = cnn2_path not in (None, "", "off")
        self.cnn2_path = Path(cnn2_path) if self.cnn2_enabled else None
        self.reader_mode = reader
        self.use_ocr = bool(use_ocr)
        meta = json.loads((ckpt.parent / "vocab.json").read_text(encoding="utf-8"))
        codes = json.loads((ckpt.parent / "codes.json").read_text(encoding="utf-8"))
        self.img = int(meta.get("img", 160))
        self.maxlen = int(meta.get("maxlen", 16))
        self.codes = codes
        self.vocab = prod.tr.Vocab(meta["chars"])
        if device in (None, "auto"):
            device = "cuda" if torch.cuda.is_available() else "cpu"
        self.device = torch.device(device)
        self.model = prod.ProductNet(
            len(codes), self.vocab.size, self.img, self.maxlen,
            d=int(meta.get("dim", 192)), width=float(meta.get("width", 0.85)),
        )
        state = torch.load(ckpt, map_location="cpu", weights_only=False)
        self.model.load_state_dict(state["model"])
        self.model.to(self.device).eval()

        self.names: dict[str, tuple[str, str]] = {}
        csv_path = ROOT / "docs" / "Drug_names.csv"
        if csv_path.is_file():
            with csv_path.open(encoding="utf-8-sig") as f:
                for r in csv.DictReader(f):
                    if r.get("K-code"):
                        self.names[r["K-code"]] = (
                            r.get("Drug_name") or r["K-code"],
                            r.get("Drug_name_en") or "",
                        )

        self.imprint_to_codes: dict[str, list[str]] = defaultdict(list)
        self.code_imprints: dict[str, set[str]] = defaultdict(set)
        self.catalog_aspect: dict[str, float] = {}
        self.catalog_colors: dict[str, set[str]] = {}
        self.code_kind_has_text: dict[str, bool] = {}
        corpus_path = ROOT / "docs" / "imprint_corpus.csv"
        if corpus_path.is_file():
            with corpus_path.open(encoding="utf-8-sig") as f:
                for r in csv.DictReader(f):
                    code = r.get("code") or ""
                    if code not in self.codes:
                        continue
                    self.catalog_aspect[code] = _mm_aspect(r)
                    self.catalog_colors[code] = _catalog_colors(
                        f"{r.get('color1') or ''} {r.get('color2') or ''}")
                    texts = set()
                    for key in ("front_text", "back_text"):
                        t = _norm_imprint(r.get(key) or "")
                        if t:
                            texts.add(t)
                            if code not in self.imprint_to_codes[t]:
                                self.imprint_to_codes[t].append(code)
                    self.code_imprints[code] = texts
                    kinds = {r.get("front_kind"), r.get("back_kind")}
                    self.code_kind_has_text[code] = "TEXT" in kinds
        self._cnn = None
        self._cnn_tried = False
        self._cnn2 = None
        self._cnn2_tried = False
        self._reader = None
        self._reader_tried = False
        self._pipe16 = None

    def _cnn16_training_crop(self, im_rgb: np.ndarray) -> np.ndarray:
        """Same crop 16-improve saw in training: detector box + margin 1.30 → 320."""
        from PIL import Image as PILImage
        from pill_pipeline import PillPipeline, crop_from_box
        if self._pipe16 is None:
            # v2 first. Same test split, straight upgrade: mean IoU 0.9512,
            # and 0.9999 of 8,064 images clear IoU 0.5. PillPipeline reads the
            # input size off the graph and picks the letterbox serving path
            # itself, so nothing else here changes. Falls back to v1 so a
            # checkout without runs/detector_v2 still runs.
            det = next(
                (p for p in (
                    ROOT / "runs" / "detector_v2" / "pill_detector_v2.keras",
                    ROOT / "runs" / "pill_detector.keras",
                    ROOT / "pill_detector.keras",
                ) if p.is_file()),
                None,
            )
            if det is None or self.cnn_path is None or not self.cnn_path.is_file():
                return im_rgb
            self._pipe16 = PillPipeline(
                det, self.cnn_path, class_names=self.codes,
            )
        pil = PILImage.fromarray(np.ascontiguousarray(im_rgb)).convert("RGB")
        box = self._pipe16.detect(pil)
        return np.asarray(crop_from_box(pil, box, self._pipe16.clf_size).convert("RGB"))

    def _load_cnn(self, enabled: bool, path: Path | None, tried_attr: str, store_attr: str):
        existing = getattr(self, store_attr, None)
        if existing is not None and getattr(existing, "available", False):
            return existing
        if not enabled:
            off = type("Off", (), {
                "available": False, "error": "CNN off for this stack",
                "predict_crop": lambda _c: type("G", (), {
                    "available": False, "error": "CNN off for this stack",
                    "code": "", "name": "", "confidence": 0.0,
                    "confident": False, "file": "",
                })(),
            })()
            setattr(self, store_attr, off)
            return off
        from keras_cnn import load_cnn
        if path is not None and not path.is_file():
            raise FileNotFoundError(path)
        clf = load_cnn(path)
        if not clf.available:
            raise RuntimeError(clf.error or f"CNN failed to load: {path}")
        setattr(self, store_attr, clf)
        setattr(self, tried_attr, True)
        return clf

    def _cnn_guess(self, crop_rgb: np.ndarray):
        clf = self._load_cnn(self.cnn_enabled, self.cnn_path, "_cnn_tried", "_cnn")
        return clf.predict_crop(crop_rgb)

    def _cnn2_guess(self, crop_rgb: np.ndarray):
        clf = self._load_cnn(self.cnn2_enabled, self.cnn2_path, "_cnn2_tried", "_cnn2")
        return clf.predict_crop(crop_rgb)

    # Which checkpoint each reader_mode means. "stage_a3" is the a3-clean
    # reader and the one Fusion votes with; the older two stay loadable so the
    # app can still show what they do side by side.
    READER_CKPTS = {"stage_a": "CKPT_STAGE_A",
                    "stage_a2": "CKPT_STAGE_A2",
                    "stage_a3": "CKPT_A3"}

    def _open_reader(self):
        if self._reader_tried:
            return self._reader
        self._reader_tried = True
        if self.reader_mode not in self.READER_CKPTS:
            self._reader = None
            return None
        try:
            import open_reader as OR
            ckpt = getattr(OR, self.READER_CKPTS[self.reader_mode])
            # rotations is left to OpenReader: it reads the checkpoint's own
            # vocabulary and gives 12 only to a 360-degree model.
            if Path(ckpt).is_file():
                self._reader = OR.OpenReader(ckpt)
        except Exception:
            self._reader = None
        return self._reader

    def _relief_read(self, crop_rgb: np.ndarray) -> tuple[str, float, str, str]:
        """Spell the deskewed face. Do not pick the spelling that hits the catalog.

        OpenReader already tries 0°/180°. Scoring a catalog hit here is how
        paIBU became TYLENOL / YHCNT.
        """
        if self.reader_mode == "off":
            return "", 0.0, "", ""
        reader = self._open_reader()
        if reader is not None:
            text, conf, kind = reader.read(crop_rgb)
            return text, conf, kind, self.reader_mode
        text, conf = self._read_only(crop_rgb)
        return text, conf, "TEXT", "closed_decoder"

    def _relief_training_crop(self, im_rgb: np.ndarray, box) -> np.ndarray:
        """Same crop the imprint reader saw in training: box + pc.MARGIN (1.30).

        The relief reader is NOT the 1.22 product model. It trains on
        data/dataset_cropped, which 13_build_cropped_dataset.py and
        34_build_cropped_320.py both build at pc.MARGIN = 1.30, mixed with
        PillForge faces rendered to the same framing. Serving it the 1.22
        window meant for the torch product head renders the tablet ~6.6%
        larger than in training -- the identical geometry mismatch that cost
        the 16-improved classifier 15 points, on the one path nobody checked
        because `_cnn16_training_crop` had already fixed the classifier's.

        Falls back to the caller's view when the frame is already a tight crop
        and there is no wider frame left to re-cut from.
        """
        H, W = im_rgb.shape[:2]
        left, top, right, bottom = pc.square_window(
            box, int(W), int(H), "xywh", pc.MARGIN)
        cut = im_rgb[top:bottom, left:right]
        return cut if cut.size else im_rgb

    def _catalog_hit(self, text: str) -> tuple[str | None, float]:
        from imprint_ocr import match_catalog
        return match_catalog(text, self.imprint_to_codes)

    def _codes_for(self, imprint: str) -> list[str]:
        return self.imprint_to_codes.get(_norm_imprint(imprint), [])

    def _pack_pred(self, code: str, drug_conf: float, imprint: str,
                   imprint_conf: float, kind: str,
                   top5: list[tuple[str, str, float]],
                   crop_rgb: np.ndarray) -> Prediction:
        ko, en = self.names.get(code, (code, ""))
        agrees = bool(imprint) and _norm_imprint(imprint) in self.code_imprints.get(code, set())
        return Prediction(
            code=code, name_ko=ko, name_en=en, drug_conf=drug_conf,
            imprint=imprint, imprint_conf=imprint_conf, kind=kind,
            top5=top5, box=(0, 0, crop_rgb.shape[1], crop_rgb.shape[0]),
            crop_rgb=crop_rgb, imprint_agrees=agrees,
        )

    def _resize(self, crop: np.ndarray) -> np.ndarray:
        if crop.shape[0] == self.img and crop.shape[1] == self.img:
            return crop
        return cv2.resize(crop, (self.img, self.img), interpolation=cv2.INTER_AREA)

    @torch.no_grad()
    def _forward(self, crop_rgb: np.ndarray):
        crop_rgb = self._resize(np.ascontiguousarray(crop_rgb))
        x = torch.from_numpy(np.ascontiguousarray(crop_rgb)).permute(2, 0, 1).contiguous().unsqueeze(0).to(self.device)
        tin = torch.zeros(1, self.maxlen - 1, dtype=torch.long, device=self.device)
        tin[0, 0] = 1
        drug, _, kind_l = self.model(x, tin)
        prob = drug.softmax(-1)[0]
        kind = KINDS[int(kind_l[0].argmax())]
        imprint, iconf = prod.tr.greedy_decode(
            self.model.reader, x, self.vocab, self.maxlen)
        order = torch.argsort(prob, descending=True)[:5].cpu().tolist()
        top5 = []
        for i in order:
            code = self.codes[i]
            ko, _en = self.names.get(code, (code, ""))
            top5.append((code, ko, float(prob[i])))
        return crop_rgb, float(prob[order[0]]), kind, imprint[0], float(iconf[0]), top5

    @torch.no_grad()
    def _read_only(self, crop_rgb: np.ndarray) -> tuple[str, float]:
        crop_rgb = self._resize(np.ascontiguousarray(crop_rgb))
        x = torch.from_numpy(np.ascontiguousarray(crop_rgb)).permute(2, 0, 1).contiguous().unsqueeze(0).to(self.device)
        imprint, iconf = prod.tr.greedy_decode(
            self.model.reader, x, self.vocab, self.maxlen)
        return imprint[0], float(iconf[0])

    def _veto_code(self, top5, bbox_aspect: float | None, observed: str | None):
        if bbox_aspect is None and not observed:
            code, _name, p = top5[0]
            return code, p, False
        for code, _name, p in top5:
            if bbox_aspect is not None:
                if not shape_compatible(self.catalog_aspect.get(code, 1.0), bbox_aspect):
                    continue
            if observed:
                if not color_compatible(self.catalog_colors.get(code, set()), observed):
                    continue
            return code, p, code != top5[0][0]
        code, _name, p = top5[0]
        return code, p, False

    def _confirm_imprint(self, crop: np.ndarray, code: str, bbox_aspect: float | None):
        """Confirm only on deskewed 0° or 180°. Never hunt other angles.

        The decoder can only emit ~35 trained strings. On a 31st stamp
        (palBU) it will still spit out YHCNT / BNBN / …. Spinning the
        crop until that string matches the already-picked drug is a lie.
        """
        meta = self.code_imprints.get(code, set())
        raw, raw_c = self._read_only(crop)
        if not meta:
            return "", raw_c, False, True, raw
        if _norm_imprint(raw) in meta:
            return raw, raw_c, True, False, raw
        flipped, fc = self._read_only(_rotate(crop, 180.0))
        if _norm_imprint(flipped) in meta:
            return flipped, fc, True, False, raw
        return raw, raw_c, False, True, raw

    @torch.no_grad()
    def predict_crop(self, crop_rgb: np.ndarray) -> Prediction:
        """Single-view predict. Used by studio eval. No rotation voting."""
        crop, conf, kind, imprint, iconf, top5 = self._forward(crop_rgb)
        code = top5[0][0]
        return self._pack_pred(code, conf, imprint, iconf, kind, top5, crop)

    def predict_image(self, im_rgb: np.ndarray, already_cropped: bool = False) -> Prediction:
        H, W = im_rgb.shape[:2]
        tight = already_cropped and min(H, W) <= 320
        warning = ""
        notes: list[str] = []
        bbox_aspect: float | None = None

        found = True
        if tight:
            box = (0, 0, W, H)
            raw = im_rgb
            crop = self._resize(raw)
        else:
            box, found = find_pill(im_rgb)
            if not found:
                box = (0, 0, W, H)
                warning = (
                    "Could not isolate a tablet. The name below is guessing "
                    "from the whole frame — do not trust a high percentage."
                )
                bbox_aspect = None
            else:
                bbox_aspect = max(box[2], box[3]) / max(min(box[2], box[3]), 1.0)
            raw = _square_from_box(im_rgb, box)
            crop = self._resize(deskew_long_axis(raw))

        from imprint_ocr import (
            is_junk_ocr, match_catalog, read_imprint,
        )

        _c, drug_conf, kind, _im0, _ic0, top5 = self._forward(crop)
        hi = deskew_long_axis(raw) if not tight else raw
        observed = observe_color(hi if hi.size else crop)
        if self.use_ocr:
            ocr = read_imprint(hi)
        else:
            ocr = type("O", (), {"text": "", "conf": 0.0})()
        matched, match_s = match_catalog(ocr.text, self.imprint_to_codes)

        view = hi if hi.size else crop
        cnn_in = view
        if self.cnn_path is not None and "16improve" in self.cnn_path.name:
            cnn_in = self._cnn16_training_crop(im_rgb)
        cnn = self._cnn_guess(cnn_in)
        cnn2 = self._cnn2_guess(view)
        # The relief reader trains at pc.MARGIN (1.30), not this module's 1.22.
        relief_in = view if tight else deskew_long_axis(
            self._relief_training_crop(im_rgb, box))
        if not getattr(relief_in, "size", 0):
            relief_in = view
        text, rconf, rkind, rsrc = self._relief_read(relief_in)
        if rkind:
            kind = rkind
        matched_r, match_r = match_catalog(text, self.imprint_to_codes)

        if ocr.text and is_junk_ocr(ocr.text):
            notes.append(f"Ignored OCR junk `{ocr.text}` (not a real stamp).")

        votes: list[tuple[str, str, str, float]] = []
        if cnn.available and cnn.confident:
            if color_compatible(self.catalog_colors.get(cnn.code, set()), observed):
                votes.append((cnn.file or "CNN-1", cnn.code, cnn.name, cnn.confidence))
            else:
                notes.append(
                    f"Ignored {cnn.file or 'CNN'} {cnn.name} — color "
                    f"{observed} does not fit the catalog."
                )
        if cnn2.available and cnn2.confident:
            if color_compatible(self.catalog_colors.get(cnn2.code, set()), observed):
                votes.append((cnn2.file or "CNN-2", cnn2.code, cnn2.name, cnn2.confidence))
            else:
                notes.append(
                    f"Ignored {cnn2.file or 'A2'} {cnn2.name} — color "
                    f"{observed} does not fit the catalog."
                )
        # OCR and the reader are INDEPENDENT voters.
        #
        # They used to share an if/elif chain, so the moment OCR returned
        # anything non-junk the reader could not vote at all — even when OCR's
        # string matched nothing. On the 훼스탈플러스 photo that silently threw
        # away the only two sources that had seen the stamp.
        ocr_real = bool(ocr.text) and not is_junk_ocr(ocr.text)
        if ocr_real and matched:
            ko_m, _ = self.names.get(matched, (matched, ""))
            votes.append(("OCR", matched, ko_m, float(ocr.conf)))
        elif ocr_real:
            notes.append(f"OCR read `{ocr.text}` — no catalog stamp matches it.")

        reader_real = bool(text) and not is_junk_ocr(text)
        if reader_real and matched_r and rkind == "TEXT":
            ko_m, _ = self.names.get(matched_r, (matched_r, ""))
            votes.append(("Stage A", matched_r, ko_m, rconf))
        elif reader_real and rkind != "TEXT":
            notes.append(
                f"Stage A spelled `{text}` but kind={rkind} — "
                "not a vote (blank / logo / score faces do not name a drug)."
            )
        elif reader_real:
            notes.append(f"Stage A spelled `{text}` — no catalog stamp matches it.")

        # --- weighted evidence, instead of counting heads ------------------
        #
        # Each source contributes its weight to every K-code it names. A code
        # is confirmed at CONFIRM_AT, which is set to exactly the two weakest
        # sources agreeing: no single source can ever confirm on its own (the
        # rule that exists because a reader once named a drug from letters that
        # were not on the tablet), and any two still can. What the weights buy
        # is the tie-break — when two different pairs name two different drugs,
        # the more reliable pair wins instead of an arbitrary Counter order.
        #
        # HONESTY ABOUT THESE NUMBERS: only two rest on a measurement.
        # 16-improve is 0.9922 on matched crops and the a3-clean reader is
        # 0.9223 exact / 0.9365 drug top-1 on 5,058 faces. A2 has never been
        # evaluated and RapidOCR has no measured recall here, so their weights
        # are placed by argument, not by data, and are deliberately the two
        # smallest. Measure A2, then revisit — and once every source has a
        # measured reliability, scale each weight by that source's confidence
        # rather than using it flat.
        WEIGHTS = {"cnn16": 0.32, "reader": 0.30, "ocr": 0.22, "cnn2": 0.18}
        CONFIRM_AT = WEIGHTS["ocr"] + WEIGHTS["cnn2"]      # 0.40, the weakest pair

        def _weight_of(source: str) -> float:
            if source == "OCR":
                return WEIGHTS["ocr"]
            if source == "Stage A":
                return WEIGHTS["reader"]
            if "16improve" in source:
                return WEIGHTS["cnn16"]
            return WEIGHTS["cnn2"]

        scores: dict[str, float] = defaultdict(float)
        backers: dict[str, list[str]] = defaultdict(list)
        for src, vcode, _vname, _vconf in votes:
            scores[vcode] += _weight_of(src)
            backers[vcode].append(src)

        ranked = sorted(scores.items(), key=lambda kv: -kv[1])
        best_code = ranked[0][0] if ranked else ""
        best_score = ranked[0][1] if ranked else 0.0
        tied = len(ranked) > 1 and abs(ranked[1][1] - best_score) < 1e-9
        majority = [best_code] if (
            best_code and not tied and best_score >= CONFIRM_AT - 1e-9
        ) else []

        # --- out-of-catalog as a SCORE, never as a veto --------------------
        #
        # This used to be an early return: a real-looking OCR string that
        # matched nothing ended inference before a single vote was counted.
        # A genuine 31st drug makes several sources disagree at once, so it is
        # the accumulation that should decide, and only when nothing was
        # confirmed.
        ood = 0.0
        ood_why: list[str] = []
        if ocr_real and not matched:
            ood += 0.35
            ood_why.append(f"OCR `{ocr.text}` matches no catalog stamp")
        if reader_real and rkind == "TEXT" and not matched_r:
            ood += 0.25
            ood_why.append(f"reader `{text}` matches no catalog stamp")
        if not (cnn.available and cnn.confident) and not (
                cnn2.available and cnn2.confident):
            ood += 0.25
            ood_why.append("neither classifier is confident")
        if not found:
            ood += 0.15
            ood_why.append("no tablet isolated")
        OOD_AT = 0.60

        if votes:
            notes.append(
                "Votes: " + ", ".join(
                    f"{s}→{c} ({_weight_of(s):.2f})" for s, c, _n, _cf in votes)
                + (f"  |  {best_code} {best_score:.2f} >= {CONFIRM_AT:.2f}"
                   if majority else
                   f"  |  best {best_score:.2f} < {CONFIRM_AT:.2f}, not confirmed")
            )

        source = ""
        face = "stamped"
        unconfirmed = False
        agrees = False
        unknown = False
        outside = False
        imprint, iconf, raw_read = "", 0.0, ocr.text or text or ""
        code, drug_conf = top5[0][0], top5[0][2]

        # Agreement is decided FIRST. The catalog question is only asked of a
        # photo that nothing could confirm.
        if majority:
            code = majority[0]
            drug_conf = max(cf for s, c, _n, cf in votes if c == code)
            ko, _en = self.names.get(code, (code, ""))
            top5 = [(code, ko, drug_conf)] + [t for t in top5 if t[0] != code]
            agrees, unconfirmed = True, False
            if matched == code:
                source, imprint, iconf = "ocr", ocr.text, ocr.conf
            elif matched_r == code:
                source, imprint, iconf = rsrc or "stage_a", text, rconf
            notes.append(
                f"Confirmed: {' + '.join(backers[code])} name {ko} "
                f"(evidence {best_score:.2f} of {CONFIRM_AT:.2f} needed)."
            )
        elif ood >= OOD_AT:
            source = "ocr" if ocr_real else (rsrc or "stage_a" if reader_real else "")
            imprint = ocr.text if ocr_real else (text if reader_real else "")
            iconf = ocr.conf if ocr_real else (rconf if reader_real else 0.0)
            raw_read = imprint or raw_read
            outside = True
            notes.append(
                f"Probably not one of the 30 (evidence {ood:.2f} of "
                f"{OOD_AT:.2f}): " + "; ".join(ood_why) + "."
            )
        else:
            unconfirmed = True
            if cnn.available and cnn.confident:
                code, drug_conf = cnn.code, float(cnn.confidence)
            elif cnn2.available and cnn2.confident:
                code, drug_conf = cnn2.code, float(cnn2.confidence)
            ko, _en = self.names.get(code, (code, ""))
            top5 = [(code, ko, drug_conf)] + [t for t in top5 if t[0] != code]
            logo_only = not self.code_kind_has_text.get(code, True)
            blankish = rkind in ("BLANK", "SCORE_ONLY") and (
                not text or is_junk_ocr(text))
            if text and not is_junk_ocr(text):
                source = rsrc or "stage_a"
                imprint, iconf, raw_read = text, rconf, text
                notes.append(
                    f"Reader said `{text}` — not enough agreement to name a drug."
                )
            elif rkind == "LOGO" and logo_only:
                face = "logo"
                notes.append(f"Logo-only face. Unconfirmed guess {ko}.")
            elif blankish:
                face = "blank"
                notes.append(
                    f"This looks like a blank, side, or score-line face. "
                    f"Guess {ko}. Flip to the stamped face."
                )
            else:
                face = "unreadable"
                notes.append(f"No majority. Guess {ko} — unconfirmed.")

        pred = self._pack_pred(code, drug_conf, imprint, iconf, kind, top5,
                               hi if hi.size else crop)
        pred.box = box
        pred.imprint_unknown = unknown and not ocr.text
        pred.imprint_agrees = agrees
        pred.raw_imprint = raw_read
        pred.observed_color = observed
        pred.outside_set = outside
        pred.imprint_source = source
        pred.notes = notes
        pred.bbox_aspect = bbox_aspect or 1.0
        pred.crop_rgb = hi if hi.size else crop
        pred.face = face
        pred.unconfirmed = unconfirmed
        pred.cnn_code = getattr(cnn, "code", "") or ""
        pred.cnn_name = getattr(cnn, "name", "") or ""
        pred.cnn_conf = float(getattr(cnn, "confidence", 0.0) or 0.0)
        pred.cnn_dissent = bool(
            cnn.available and cnn.code and cnn.code != code and not outside)
        pred.cnn_error = getattr(cnn, "error", "") or ""
        pred.cnn_file = getattr(cnn, "file", "") or ""
        pred.cnn2_code = getattr(cnn2, "code", "") or ""
        pred.cnn2_name = getattr(cnn2, "name", "") or ""
        pred.cnn2_conf = float(getattr(cnn2, "confidence", 0.0) or 0.0)
        pred.cnn2_file = getattr(cnn2, "file", "") or ""
        pred.votes = votes
        pred.detector_found = bool(tight or found)
        pred.cnn_dissent = bool(
            any(c != code for _s, c, _n, _cf in votes) and not outside)
        if warning:
            pred.warning = warning
            if pred.unconfirmed:
                pred.warning += " Unconfirmed — need two methods to agree."
        elif pred.outside_set and ocr.text:
            pred.warning = (
                f"Read `{ocr.text}`. That is not one of the 30 trained stamps."
            )
        elif pred.face == "blank":
            pred.warning = (
                f"Likely {pred.name_ko}. Show the face with the letters."
            )
        elif pred.unconfirmed:
            pred.warning = (
                f"No majority. Guess is {pred.name_ko} — unconfirmed."
            )
        return pred


def pil_to_rgb(im: Image.Image) -> np.ndarray:
    return np.asarray(ImageOps.exif_transpose(im).convert("RGB"))
