#!/usr/bin/env python3
"""Canonical pill crop geometry. THE one definition -- import it, never re-derive it.

Why this module exists
----------------------
Three mutually incompatible crop geometries had accumulated in this repo, and
because each lived next to the code that used it, nothing ever compared them:

    13_build_cropped_dataset.py   side = max(w,h) * 1.30   SQUARE  -> 224
    16_train_pipeline.py          side = max(w,h) * 1.30   SQUARE  -> 224
    pill_pipeline.crop_from_box   side = max(w,h) * 1.30   SQUARE  -> model size
    product_infer.crop_from_box   side = max(w,h) * 1.22   SQUARE  -> model size
    13_16CNN_개선실험.ipynb        x -= bw*0.15; y -= bh*0.15       -> 320

That last one is the important one. It grows width and height *independently*
and then resizes the resulting non-square window to a square 320x320, so the
pill's aspect ratio is stretched by bh/bw. A 229x357 box (a real row from
docs/pill_bboxes.csv) becomes a 1.56:1 window squashed into a 1:1 image -- the
pill is rendered 56% wider, relative to its height, than it really is.

The "16-improved" classifier was trained entirely on those stretched crops, and
then served square 1.30 crops by the app. Shape is most of what separates these
30 drugs, so feeding it a differently-stretched pill is close to feeding it a
different drug. That is the geometry mismatch this module removes: dataset
building, training, and inference now all call the same function, so the two
can no longer drift apart.

The geometry
------------
Square window centred on the bbox, side = max(w, h) * 1.30 ("30% boundary"),
clamped to lie fully inside the frame, resized to 320x320.

Square, not padded-to-square: the window is *shrunk* to fit rather than filled
with black, matching the behaviour 13_build_cropped_dataset.py already had.
Aspect ratio is preserved exactly, because a square window resized to a square
output cannot stretch anything.

Box formats
-----------
Every producer of boxes in this project uses a different convention, so the
format is named explicitly rather than guessed:

    "xywh"    docs/pill_bboxes.csv, AI Hub COCO annotations
    "xyxy"    docs/det_boxes.csv
    "cxcywh"  the detector's own 4 sigmoid outputs

Normalized (0..1) and absolute-pixel inputs are both accepted and are told
apart by magnitude, the same <= 1.5 test the notebook used.

Two implementations, one geometry
---------------------------------
`square_window` is scalar Python and is what PIL-based dataset building and
inference use. `tf_square_crop` is the tf.data graph version, needed for
cropping on the fly during training without materializing 36k files. They are
separate code, so `python pillcheck_crop.py --selftest` asserts they agree to
within a pixel on random boxes. Run it after touching either one.
"""

from __future__ import annotations

from typing import Sequence

MARGIN = 1.30
OUT_SIZE = 320
FORMATS = ("xywh", "xyxy", "cxcywh")

Box = Sequence[float]


# --------------------------------------------------------------- box parsing
def to_xyxy_pixels(box: Box, img_w: int, img_h: int,
                   fmt: str = "xywh") -> tuple[float, float, float, float]:
    """Any supported box convention -> absolute-pixel (x1, y1, x2, y2).

    Normalized boxes are detected by magnitude: no coordinate of a real
    976x1280 pixel box is <= 1.5, and no coordinate of a normalized box
    exceeds it, so the test is unambiguous for this dataset.
    """
    if fmt not in FORMATS:
        raise ValueError(f"fmt must be one of {FORMATS}, got {fmt!r}")
    a, b, c, d = (float(v) for v in box)

    if max(abs(a), abs(b), abs(c), abs(d)) <= 1.5:
        a, c = a * img_w, c * img_w
        b, d = b * img_h, d * img_h

    if fmt == "xywh":
        return a, b, a + c, b + d
    if fmt == "xyxy":
        return a, b, c, d
    return a - c / 2.0, b - d / 2.0, a + c / 2.0, b + d / 2.0


# ------------------------------------------------------------ the geometry
def square_window(box: Box, img_w: int, img_h: int, fmt: str = "xywh",
                  margin: float = MARGIN) -> tuple[int, int, int, int]:
    """-> integer (left, top, right, bottom) of the square crop window.

    The side is capped at the shorter image edge and the origin is clamped, so
    the window is always fully inside the frame. Both clamps preserve
    squareness; only the amount of context around the pill gives way.
    """
    x1, y1, x2, y2 = to_xyxy_pixels(box, img_w, img_h, fmt)
    w, h = max(x2 - x1, 1.0), max(y2 - y1, 1.0)
    cx, cy = x1 + w / 2.0, y1 + h / 2.0

    side = min(max(w, h) * margin, float(img_w), float(img_h))
    left = min(max(cx - side / 2.0, 0.0), img_w - side)
    top = min(max(cy - side / 2.0, 0.0), img_h - side)

    l, t = int(round(left)), int(round(top))
    return l, t, l + int(round(side)), t + int(round(side))


def crop_from_box(im, box: Box, fmt: str = "xywh", size: int | tuple[int, int] = OUT_SIZE,
                  margin: float = MARGIN):
    """PIL Image -> square crop resized to `size`. The inference path.

    `size` accepts an int or a (h, w) pair so callers can pass a model's own
    `input_shape[1:3]` straight through and stay honest about what the model
    actually wants.
    """
    from PIL import Image

    box_px = square_window(box, im.width, im.height, fmt, margin)
    out = (size, size) if isinstance(size, int) else (int(size[1]), int(size[0]))
    return im.crop(box_px).resize(out, Image.BILINEAR)


def crop_file(src, box: Box, fmt: str = "xywh", size: int = OUT_SIZE,
              margin: float = MARGIN):
    """Open a path, crop, return the PIL Image. The dataset-building path."""
    from PIL import Image

    with Image.open(src) as im:
        return crop_from_box(im.convert("RGB"), box, fmt, size, margin)


# -------------------------------------------------------- tf.data version
def tf_square_crop(img, box: Box, img_w: int, img_h: int,
                   size: int = OUT_SIZE, margin: float = MARGIN):
    """Same window as `square_window`, computed with tf ops on a float image.

    Used to crop on the fly in tf.data, which is how training avoids needing a
    second materialized copy of the dataset on disk. `box` is normalized
    xyxy -- that is what the CSV readers hand the training pipelines.

    crop_and_resize wants normalized [y1, x1, y2, x2] and does bilinear
    sampling, matching PIL's BILINEAR resize closely enough that a model
    trained here and served through `crop_from_box` sees the same framing.

    A window flush against the right or bottom frame edge produces a black
    final row or column that the PIL path never produces. That is real, and a
    black edge in a training crop that inference cannot reproduce is precisely
    the drift this module exists to prevent. The mechanism is NOT that
    `(left + side) / fw` exceeds 1.0 -- it cannot, because `left` is clamped to
    exactly `fw - side` and the sum rounds back to exactly `fw`. It is one
    level down, inside `crop_and_resize`'s own sampling arithmetic:

        in_x[last] = x1*(W-1) + (S-1) * ((x2-x1)*(W-1)/(S-1))

    which for x2 == 1.0 overshoots `W - 1` by ~6e-5 in float32. The ceil then
    indexes off the end and TF substitutes `extrapolation_value` (0). A
    `clip_by_value(win, 0, 1)` cannot reach this, since the window is already
    within [0, 1]; the fix is to hold the far edge a fraction of a pixel inside
    the image so the accumulated product stays under `W - 1`.

    Measured on docs/pill_bboxes.csv the defect fires for 0 of 35855
    ground-truth boxes -- none of their windows reach a frame edge -- so today
    only detector-predicted boxes and frame-filling phone photos reach it.
    Those are exactly the two cases this function is meant to survive.
    """
    import tensorflow as tf

    fw, fh = float(img_w), float(img_h)
    x1, y1, x2, y2 = (tf.cast(box[i], tf.float32) for i in range(4))
    x1, x2 = x1 * fw, x2 * fw
    y1, y2 = y1 * fh, y2 * fh

    w = tf.maximum(x2 - x1, 1.0)
    h = tf.maximum(y2 - y1, 1.0)
    cx, cy = x1 + w / 2.0, y1 + h / 2.0

    side = tf.minimum(tf.maximum(w, h) * margin, min(fw, fh))
    left = tf.minimum(tf.maximum(cx - side / 2.0, 0.0), fw - side)
    top = tf.minimum(tf.maximum(cy - side / 2.0, 0.0), fh - side)

    # Hold the far edge just inside the image. An eighth of a pixel is orders
    # of magnitude larger than the ~6e-5-pixel float32 overshoot it cancels and
    # far below the 1.5 px agreement tolerance the selftest holds against the
    # PIL path, so it removes the black edge without moving the framing.
    eps_x = 0.125 / fw
    eps_y = 0.125 / fh
    win = tf.stack([top / fh, left / fw,
                    (top + side) / fh - eps_y, (left + side) / fw - eps_x])
    win = tf.clip_by_value(win, 0.0, 1.0)
    return tf.image.crop_and_resize(img[None], win[None], [0], [size, size])[0]


# ------------------------------------------------------------ legacy shapes
def stretched_window_legacy(box: Box, img_w: int, img_h: int,
                            fmt: str = "xywh", margin: float = 0.15):
    """The notebook's aspect-distorting window. Kept ONLY to measure the bug.

    This reproduces `crop_one` from 13_16CNN_개선실험.ipynb exactly so the cost
    of the geometry mismatch can be quantified against the model that was
    trained on it. Do not use it to build or serve anything.
    """
    x1, y1, x2, y2 = to_xyxy_pixels(box, img_w, img_h, fmt)
    bw, bh = x2 - x1, y2 - y1
    x1 = max(0.0, x1 - bw * margin)
    y1 = max(0.0, y1 - bh * margin)
    x2 = min(float(img_w), x2 + bw * margin)
    y2 = min(float(img_h), y2 + bh * margin)
    return int(x1), int(y1), int(max(x1 + 1, x2)), int(max(y1 + 1, y2))


def stretch_ratio(box: Box, img_w: int, img_h: int, fmt: str = "xywh") -> float:
    """How much the legacy window distorts this box, as a width:height factor.

    1.0 means no distortion. 1.56 means the pill is rendered 56% wider relative
    to its height than it is in reality.
    """
    l, t, r, b = stretched_window_legacy(box, img_w, img_h, fmt)
    return (r - l) / max(b - t, 1)


# ------------------------------------------------------------------ selftest
def tf_sampled_window(box_xyxy_norm: Box, img_w: int, img_h: int,
                      margin: float = MARGIN) -> tuple[float, float, float]:
    """Recover the window `tf_square_crop` ACTUALLY samples, by measurement.

    The point of the selftest is to catch `tf_square_crop` drifting from
    `square_window`, and recomputing the tf window in scalar Python would test
    nothing -- the previous version of this selftest did exactly that and so
    could never have failed. Instead this feeds tf_square_crop an image whose
    red and green channels are linear ramps in x and y, then reads the sampled
    coordinates back out of the returned crop.

    `crop_and_resize` maps output index to source pixel linearly, so two
    INTERIOR samples determine the whole window. The corner samples are
    deliberately not used: at the frame edge the corner's bilinear neighbour
    can index one pixel off the image and TF then substitutes its
    extrapolation value, which would make this measurement report a window the
    op did not actually use. Columns 1 and S-2 are always safely inside.

    Returns (left, top, side) in source pixels.
    """
    import numpy as np
    import tensorflow as tf

    size = 64
    xs = np.linspace(0.0, 1.0, img_w, dtype=np.float32)[None, :]
    ys = np.linspace(0.0, 1.0, img_h, dtype=np.float32)[:, None]
    ramp = np.stack([np.repeat(xs, img_h, 0), np.repeat(ys, img_w, 1),
                     np.zeros((img_h, img_w), np.float32)], axis=-1)

    out = np.asarray(tf_square_crop(tf.constant(ramp), box_xyxy_norm,
                                    img_w, img_h, size=size, margin=margin))

    def _edges(vals, extent):
        """Two interior samples -> the window's first and last sample position."""
        lo, hi = float(vals[0]) * (extent - 1), float(vals[1]) * (extent - 1)
        slope = (hi - lo) / (size - 3)          # samples 1 and size-2
        first = lo - slope                       # extrapolate back to sample 0
        last = hi + slope                        # forward to sample size-1
        # sample 0 sits at x1*(extent-1); undo that to get source pixels
        return first * extent / (extent - 1), last * extent / (extent - 1)

    left, right = _edges((out[1, 1, 0], out[1, size - 2, 0]), img_w)
    top, bottom = _edges((out[1, 1, 1], out[size - 2, 1, 1]), img_h)
    return left, top, ((right - left) + (bottom - top)) / 2.0


def _check_properties(boxes, img_w: int, img_h: int, label: str) -> dict:
    """Measure squareness / margin / containment / no-stretch over many boxes.

    Returns the measured extremes rather than just asserting, so the numbers can
    be printed and compared against runs/detector_v2/*.json.
    """
    worst_square = 0
    worst_margin = 0.0
    worst_stretch = 0.0
    outside = 0
    clamped = 0
    n_margin_checked = 0

    for box in boxes:
        l, t, r, b = square_window(box, img_w, img_h, "xywh")
        w_out, h_out = r - l, b - t

        # 1. the window is square
        worst_square = max(worst_square, abs(w_out - h_out))

        # 2. it lies fully inside the frame
        if l < 0 or t < 0 or r > img_w or b > img_h:
            outside += 1

        # 3. the margin is MARGIN, except where the frame clamps the side
        x1, y1, x2, y2 = to_xyxy_pixels(box, img_w, img_h, "xywh")
        long_edge = max(max(x2 - x1, 1.0), max(y2 - y1, 1.0))
        if long_edge * MARGIN <= min(img_w, img_h):
            n_margin_checked += 1
            worst_margin = max(worst_margin, abs(w_out / long_edge - MARGIN))
        else:
            clamped += 1

        # 4. no stretch: x and y are scaled by the same factor into the output.
        #    A square window resized to a square output cannot stretch, so this
        #    is exactly 0 by construction -- measured anyway, because that is
        #    the property the whole module exists to guarantee.
        sx = OUT_SIZE / max(w_out, 1)
        sy = OUT_SIZE / max(h_out, 1)
        worst_stretch = max(worst_stretch, abs(sx / sy - 1.0))

    print(f"  {label}: n={len(boxes)}")
    print(f"    max |width-height| of window      {worst_square} px "
          f"({'SQUARE' if worst_square == 0 else 'NOT SQUARE'})")
    print(f"    windows not fully inside frame    {outside} "
          f"({'OK' if outside == 0 else 'FAIL'})")
    print(f"    max |side/max(w,h) - 1.30|        {worst_margin:.6f} "
          f"over {n_margin_checked} unclamped boxes ({clamped} clamped by frame)")
    print(f"    max aspect distortion (0 = none)  {worst_stretch:.9f}")
    assert worst_square == 0, "window is not square"
    assert outside == 0, "window escapes the frame"
    assert worst_margin < 0.01, f"margin is not {MARGIN}"
    assert worst_stretch == 0.0, "canonical crop stretched a box"
    return {"n": len(boxes), "max_square_err_px": worst_square,
            "windows_outside_frame": outside,
            "max_margin_err": worst_margin,
            "max_aspect_distortion": worst_stretch,
            "clamped_by_frame": clamped}


def _check_formats(img_w: int, img_h: int) -> float:
    """Every box convention, normalized and in pixels, must give one window."""
    import random

    random.seed(1)
    worst = 0
    for _ in range(400):
        w = random.uniform(20, 700)
        h = random.uniform(20, 900)
        x = random.uniform(0, img_w - w)
        y = random.uniform(0, img_h - h)
        x1, y1, x2, y2 = x, y, x + w, y + h
        cx, cy = x + w / 2.0, y + h / 2.0

        variants = {
            "xywh px": ((x, y, w, h), "xywh"),
            "xywh norm": ((x / img_w, y / img_h, w / img_w, h / img_h), "xywh"),
            "xyxy px": ((x1, y1, x2, y2), "xyxy"),
            "xyxy norm": ((x1 / img_w, y1 / img_h, x2 / img_w, y2 / img_h), "xyxy"),
            "cxcywh px": ((cx, cy, w, h), "cxcywh"),
            "cxcywh norm": ((cx / img_w, cy / img_h, w / img_w, h / img_h), "cxcywh"),
        }
        wins = {k: square_window(b, img_w, img_h, f) for k, (b, f) in variants.items()}
        ref = wins["xywh px"]
        for k, v in wins.items():
            d = max(abs(p - q) for p, q in zip(ref, v))
            if d > worst:
                worst = d
            assert d <= 1, f"{k} disagrees with xywh px: {v} vs {ref}"
    return worst


def _selftest(csv_path=None) -> int:
    """Prove the geometry by measurement: tf==PIL, square, 1.30, no stretch."""
    import csv as _csv
    import random
    from pathlib import Path

    import numpy as np
    from PIL import Image

    W, H = 976, 1280
    print(f"pillcheck_crop selftest -- MARGIN={MARGIN} OUT_SIZE={OUT_SIZE} "
          f"frame {W}x{H}")

    # --- 1. the tf.data path samples the same window as the scalar path ------
    # Measured out of tf_square_crop's own output, not recomputed alongside it.
    print("\n[1] tf.data vs PIL window, measured from sampled pixels")
    random.seed(0)
    worst_l = worst_t = worst_s = 0.0
    for _ in range(40):
        w = random.uniform(20, 900)
        h = random.uniform(20, 1200)
        x = random.uniform(0, W - w)
        y = random.uniform(0, H - h)
        box_norm = (x / W, y / H, (x + w) / W, (y + h) / H)
        pl, pt, pr, pb = square_window(box_norm, W, H, "xyxy")
        tl, tt, ts = tf_sampled_window(box_norm, W, H)
        worst_l = max(worst_l, abs(tl - pl))
        worst_t = max(worst_t, abs(tt - pt))
        worst_s = max(worst_s, abs(ts - (pr - pl)))
    print(f"    worst left disagreement  {worst_l:.3f} px")
    print(f"    worst top  disagreement  {worst_t:.3f} px")
    print(f"    worst side disagreement  {worst_s:.3f} px")
    assert max(worst_l, worst_t, worst_s) <= 1.5, "tf and PIL windows disagree"
    print("    OK: the two implementations sample the same window")

    # --- 2. box conventions all round-trip ----------------------------------
    print("\n[2] box conventions (xywh / xyxy / cxcywh, normalized and pixel)")
    worst_fmt = _check_formats(W, H)
    print(f"    worst disagreement across all 6 spellings: {worst_fmt} px  OK")

    # --- 3. the four geometric properties, on random and on real boxes ------
    print("\n[3] geometric properties")
    random.seed(2)
    rnd = [(random.uniform(0, W - 40), random.uniform(0, H - 40),
            random.uniform(20, 900), random.uniform(20, 1200)) for _ in range(2000)]
    rnd = [(x, y, min(w, W - x), min(h, H - y)) for x, y, w, h in rnd]
    _check_properties(rnd, W, H, "2000 random boxes")

    real = []
    csv_path = Path(csv_path) if csv_path else (
        Path(__file__).resolve().parents[2] / "docs" / "pill_bboxes.csv")
    if csv_path.exists():
        with csv_path.open(encoding="utf-8-sig", newline="") as f:
            for r in _csv.DictReader(f):
                real.append(tuple(float(r[k]) for k in ("x", "y", "w", "h")))
        _check_properties(real, W, H, f"all {len(real)} boxes in {csv_path.name}")
    else:
        print(f"  ({csv_path} not found; skipping the real-box pass)")

    # --- 4. output really is square, and the legacy window really is not ----
    print("\n[4] canonical vs legacy, on the first pill_bboxes.csv row")
    row0 = (324.0, 371.0, 229.0, 357.0)
    im = Image.new("RGB", (W, H), "black")
    out = crop_from_box(im, row0, "xywh", OUT_SIZE)
    assert out.size == (OUT_SIZE, OUT_SIZE), out.size
    l, t, r, b = square_window(row0, W, H, "xywh")
    print(f"    canonical window ({l},{t})-({r},{b})  {r - l}x{b - t}px  "
          f"square={r - l == b - t}  out={out.size}")
    lg = stretched_window_legacy(row0, W, H, "xywh")
    ratio = stretch_ratio(row0, W, H)
    print(f"    legacy window    ({lg[0]},{lg[1]})-({lg[2]},{lg[3]})  "
          f"{lg[2] - lg[0]}x{lg[3] - lg[1]}px  "
          f"w:h={ratio:.3f} -> distortion {max(ratio, 1 / ratio):.3f}")

    if real:
        rr = np.array([stretch_ratio(b, W, H, "xywh") for b in real])
        dd = np.maximum(rr, 1.0 / rr)
        print(f"\n[5] legacy distortion over all {len(real)} real boxes "
              f"(compare runs/detector_v2/legacy_distortion_all_boxes.json)")
        print(f"    median {np.median(dd):.4f}  mean {dd.mean():.4f}  "
              f"max {dd.max():.4f}")
        print(f"    frac >5% {float((dd > 1.05).mean()):.4f}  "
              f">10% {float((dd > 1.10).mean()):.4f}  "
              f">25% {float((dd > 1.25).mean()):.4f}  "
              f">50% {float((dd > 1.50).mean()):.4f}")
        print("    canonical distortion over the same boxes: 0.0000 by "
              "construction, measured as 0 in [3]")

    print("\nselftest OK -- square, margin 1.30, no stretch, tf == PIL")
    return 0


if __name__ == "__main__":
    import argparse

    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--selftest", action="store_true",
                    help="prove by measurement that the PIL and tf.data paths "
                         "agree and that the window is square, 1.30 and "
                         "distortion-free")
    ap.add_argument("--boxes", default=None,
                    help="pill_bboxes.csv to verify against (default: "
                         "docs/pill_bboxes.csv next to the project root)")
    a = ap.parse_args()
    raise SystemExit(_selftest(a.boxes) if a.selftest else
                     print(__doc__.strip()) or 0)
