"""PillCheck identification API — 30-class Keras CNN (v1).

Run:
  pip install -r server/requirements.txt
  set PILLCHECK_RUNS_DIR=C:\\Users\\USER\\PillCheck_AI_Project\\runs
  uvicorn server.app.main:app --host 0.0.0.0 --port 8000
"""

from __future__ import annotations

import io
import os
import sys
from pathlib import Path

import numpy as np
from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SCRIPTS = ROOT / "server" / "scripts"
sys.path.insert(0, str(SCRIPTS))

from keras_cnn import KerasCNN  # noqa: E402

runs_override = os.environ.get("PILLCHECK_RUNS_DIR")
if runs_override:
    os.chdir(ROOT)

app = FastAPI(title="PillCheck API", version="1.0.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

_cnn: KerasCNN | None = None


def _get_cnn() -> KerasCNN:
    global _cnn
    if _cnn is None:
        path = os.environ.get("PILLCHECK_CNN_PATH")
        _cnn = KerasCNN(path) if path else KerasCNN()
    return _cnn


@app.get("/health")
def health():
    cnn = _get_cnn()
    return {
        "ok": cnn.available,
        "error": cnn.error,
        "catalog_size": len(cnn.class_names) if cnn.available else 0,
    }


@app.post("/v1/identify")
async def identify(file: UploadFile = File(...)):
    cnn = _get_cnn()
    if not cnn.available:
        raise HTTPException(status_code=503, detail=cnn.error or "model unavailable")

    raw = await file.read()
    try:
        im = Image.open(io.BytesIO(raw)).convert("RGB")
    except Exception as exc:
        raise HTTPException(status_code=400, detail=f"invalid image: {exc}") from exc

    arr = np.asarray(im, np.uint8)
    guess = cnn.predict_crop(arr)
    if not guess.available:
        raise HTTPException(status_code=503, detail=guess.error)

    top3 = guess.top5[:3]
    candidates = [
        {
            "rank": i + 1,
            "k_code": code,
            "name": name,
            "score": round(conf, 4),
        }
        for i, (code, name, conf) in enumerate(top3)
    ]

    return {
        "model_version": guess.file or "keras_cnn",
        "catalog_size": len(cnn.class_names),
        "catalog_id": "aihub_30_v1",
        "demo": False,
        "detections": [
            {
                "pill_index": 0,
                "outside_catalog": not guess.confident,
                "candidates": candidates,
            }
        ],
    }
