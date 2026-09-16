"""30-way Keras CNN used as a cross-check, never as the imprint reader.

Fails soft when TensorFlow is missing. Force CPU so this cannot steal the
4 GB that the PyTorch product model needs.
"""

from __future__ import annotations

import csv
import json
import os
from dataclasses import dataclass, field
from pathlib import Path

# Native Windows TF has no GPU. Hide CUDA before TF starts so it cannot
# fight PyTorch for the 4 GB card or crash set_visible_devices later.
os.environ.setdefault("CUDA_VISIBLE_DEVICES", "-1")
os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "2")

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
CLF_CANDIDATES = [
    ROOT / "runs" / "cnn16_improve" / "pill_classifier_16improve.keras",
    ROOT / "runs" / "pill_classifier.keras",
    ROOT / "pill_classifier.keras",
    ROOT / "code" / "scripts" / "pillcheck_cnn_v2.keras",
    ROOT / "code" / "scripts" / "best_cnn_model.keras",
]
CODES_JSON = ROOT / "runs" / "product" / "codes.json"
DRUG_CSV = ROOT / "docs" / "Drug_names.csv"
LOW_CONF = 0.60


@dataclass
class CnnGuess:
    code: str = ""
    name: str = ""
    confidence: float = 0.0
    top5: list[tuple[str, str, float]] = field(default_factory=list)
    available: bool = False
    confident: bool = False
    error: str = ""
    file: str = ""
    prep: str = ""


# Filename → how the training script fed pixels. Streamlit must match.
# raw255 = graph already has Rescaling / EfficientNet stem. Do not /255 or std.
# std    = no baked scale; 16_train_pipeline.standardize / image_std.
# fixed  = (x - 127.5) / 127.5.
#
# 16-improve moved from "std" to "fixed" on 12 Sep 2026. The earlier A/B here
# -- "std 67.97%, raw 43.75%, /255 54.49%" on 512 TF-resized 224 crops -- did
# not include `fixed` as an option, so it never tested the preprocessing the
# model was actually trained with. 13_16CNN_개선실험.ipynb tries to import
# `standardize` from `PROJECT/code/16_train_pipeline.py`, but the file lives in
# `code/scripts/`; on Elice that import silently failed and training fell back
# to its own local `(x - 127.5) / 127.5`. 35_train_cnn16_v2.py records the cost
# of the mismatch as 83.33% vs 48.33% on 60 images, and a re-measurement on 50
# margin-1.30 test crops through PillPipeline gave 74% vs 42% -- same crops,
# same weights, only the standardizer differing. Both numbers are small
# samples; both point the same way by ~32 points.
PREP_BY_FILE = {
    "pill_classifier_16improve.keras": "fixed",
    "pill_classifier.keras": "std",
    "best_a2_finetune.keras": "raw255",
    "best_a1_frozen.keras": "raw255",
    "best_baseline_cnn.keras": "raw255",
}


def _standardize(arr: np.ndarray) -> np.ndarray:
    return (arr - arr.mean()) / max(float(arr.std()), 1e-6)


def _fixed_scale(arr: np.ndarray) -> np.ndarray:
    """What 13_16CNN_개선실험.ipynb actually trained 16-improve with."""
    return (arr - 127.5) / 127.5


def _has_baked_rescale(model) -> bool:
    layers = list(model.layers[:8])
    for layer in list(model.layers[:4]):
        if layer.__class__.__name__ == "Functional":
            layers.extend(layer.layers[:8])
    return any(layer.__class__.__name__ == "Rescaling" for layer in layers)


def _prep_for(path: Path, model) -> str:
    """Never scale again if the saved graph already does.

    07_CNN_2.ipynb bakes Rescaling(1/255). A1/A2 wrap EfficientNetB0
    (stem Rescaling + Normalization) and name the input `image_255`.
    16 / 16-improve have no Rescaling; they were trained with
    per-image standardize on input `image_std`.
    """
    if _has_baked_rescale(model):
        return "raw255"
    named = PREP_BY_FILE.get(path.name)
    if named:
        return named
    name = getattr(model.layers[0], "name", "") or ""
    if "255" in name:
        return "raw255"
    if "std" in name:
        return "std"
    return "std"


def _class_names(n_out: int) -> list[str]:
    if CODES_JSON.is_file():
        codes = json.loads(CODES_JSON.read_text(encoding="utf-8"))
        if len(codes) == n_out:
            return codes
    train = ROOT / "data" / "dataset_cropped" / "train"
    if train.is_dir():
        folders = sorted(p.name for p in train.iterdir() if p.is_dir())
        if len(folders) == n_out:
            return folders
    raise ValueError(f"cannot map {n_out} CNN outputs to K-codes")


def _names_map() -> dict[str, str]:
    out = {}
    if DRUG_CSV.is_file():
        with DRUG_CSV.open(encoding="utf-8-sig") as f:
            for r in csv.DictReader(f):
                if r.get("K-code"):
                    out[r["K-code"]] = r.get("Drug_name") or r["K-code"]
    return out


class KerasCNN:
    def __init__(self, path: Path | str | None = None):
        self.available = False
        self.error = ""
        self.clf = None
        self.path = ""
        self.clf_size = (224, 224)
        self.prep = "std"
        self.class_names: list[str] = []
        self.names: dict[str, str] = {}
        try:
            import keras  # noqa: WPS433
        except Exception as exc:
            self.error = f"TensorFlow/Keras not in this interpreter ({type(exc).__name__}: {exc})"
            return
        src = Path(path) if path else next((p for p in CLF_CANDIDATES if p.is_file()), None)
        if src is None:
            self.error = "no pill_classifier.keras on disk"
            return
        if not src.is_file():
            self.error = f"missing weights: {src}"
            return
        try:
            self.clf = keras.models.load_model(src, compile=False)
            shape = self.clf.input_shape
            if isinstance(shape, list):
                shape = shape[0]
            self.path = str(src)
            self.clf_size = (int(shape[1]), int(shape[2]))
            n_out = self.clf.output_shape
            if isinstance(n_out, list):
                n_out = n_out[0]
            self.class_names = _class_names(int(n_out[-1]))
            self.names = _names_map()
            self.prep = _prep_for(src, self.clf)
            self.available = True
        except Exception as exc:
            self.error = f"failed to load {src.name}: {exc}"

    def predict_crop(self, crop_rgb: np.ndarray) -> CnnGuess:
        if not self.available or self.clf is None:
            return CnnGuess(error=self.error)
        im = Image.fromarray(np.ascontiguousarray(crop_rgb)).convert("RGB")
        im = im.resize(self.clf_size, Image.BILINEAR)
        arr = np.asarray(im, np.float32)
        if self.prep == "std":
            arr = _standardize(arr)
        elif self.prep == "fixed":
            arr = _fixed_scale(arr)
        arr = arr[None]
        probs = self.clf.predict(arr, verbose=0)[0]
        order = probs.argsort()[::-1][:5]
        top5 = []
        for i in order:
            code = self.class_names[i]
            top5.append((code, self.names.get(code, code), float(probs[i])))
        code, name, conf = top5[0]
        return CnnGuess(
            code=code, name=name, confidence=conf, top5=top5,
            available=True, confident=conf >= LOW_CONF,
            file=Path(self.path).name if self.path else "",
            prep=self.prep,
        )


def load_cnn(path: Path | str | None = None) -> KerasCNN:
    return KerasCNN(path)
