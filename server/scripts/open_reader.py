"""Load the open-vocab imprint reader and spell one pill face.

Does not name a drug -- it only spells the stamp. Lookup happens in
product_infer, and the Fusion rule still requires two of three voters to agree
before any drug is named.

Orientation
-----------
`rotations=None` (the default) asks the CHECKPOINT, rather than hard-coding a
number that is right for one model and wrong for the other. The test is whether
the segment separator '|' is in its vocabulary: only 38_train_imprint_a3_clean.py
trains on `*_segments` over the full 360 degrees, so '|' present means a
360-degree checkpoint and 12 rotations are earned; '|' absent means Stage A and
the answer is 2.

  2   0 and 180 degrees only. What Stage A is entitled to. It trained
      near-upright, so its confidence barely varies with angle -- on the studio
      test its per-rotation mean log-probabilities sit within ~0.001 of each
      other, which means an argmax over 4 or 12 rotations is picking noise.
      Measured, not assumed: rotation TTA made Stage A's studio exact WORSE
      (-0.0435). That is the failure the consult prompt describes as "do not
      spin 90/270 hunting a catalog string -- that is how palBU became YHCNT".

  12  Full rotation search via imprint_rotate, scored by MEAN per-character
      log-probability. The condition the old docstring set -- "turn it on when
      an A-3-clean checkpoint has beaten Stage A on the studio test" -- was met
      on 12 Sep 2026 by runs/imprint_reader_stage_a3_clean (eval_a3_test.json,
      5,058 corrected TEXT faces):

          exact, greedy        0.9063   (Stage A: 0.7786)
          exact, rotation TTA  0.9223   (Stage A: -0.0435, i.e. it hurt)

      TTA flipping from harmful to helpful is not a separate result. On Stage A
      the answer was fixed by pill identity before any angle was tried, so the
      confidence surface was flat and the argmax was noise; a model that reads
      glyphs has a real optimum in angle.

Which checkpoint
----------------
CKPT defaults to the a3-clean reader. It replaced Stage A in Fusion on the
strength of one measurement above all the accuracy numbers: **blank faces left
silent went from 0.208 to 0.9990**. Stage A wrote a string on 79% of faces that
have nothing stamped on them, because it was reciting what it had memorised for
that pill rather than reading the surface. A reader that recalls pill identity
is not an independent third vote in the 2-of-3 rule -- it is a second copy of
the classifier's opinion, and two voters can be wrong together. The front/back
exact gap closing from 0.436 to 0.041 says the same thing from the other side.

The old Stage A checkpoint still loads: pass its path explicitly, as the
"24 Stage A" tab does. Rotations will drop to 2 for it automatically.

Either way the kind / legibility gate runs first, then a lexicon snap. The gate
is the thing that stops a blank Tylenol face from printing HT: greedy decode
always emits *some* Stage A homework string, so silence has to be a decision,
not an absence.
"""

from __future__ import annotations

import importlib.util
import json
import os
import sys
from pathlib import Path

import cv2
import numpy as np
import torch

ROOT = Path(__file__).resolve().parents[2]
SCRIPTS = Path(__file__).resolve().parent

RUNS = ROOT / "runs"
CKPT_A3 = RUNS / "imprint_reader_stage_a3_clean" / "best.pt"   # reads
CKPT_STAGE_A = RUNS / "imprint_reader_stage_a" / "best.pt"     # recites
CKPT_STAGE_A2 = RUNS / "stage_a2_finetune" / "best.pt"

CKPT = CKPT_A3
META = CKPT_A3.with_name("vocab.json")

# Kept so nothing that imports the old name breaks. It is the FLOOR, not the
# default -- _rotations_for() raises it to 12 on a 360-degree checkpoint.
DEFAULT_ROTATIONS = 2
FULL_ROTATIONS = 12


def _rotations_for(meta: dict) -> int:
    """Ask the checkpoint how much orientation search it has earned.

    '|' in the vocabulary means the model was trained on `*_segments`, which
    only 38_train_imprint_a3_clean.py does, and that trainer is the one that
    sweeps the full 360 degrees. Deriving it beats a constant: load Stage A by
    path and it drops back to 2 on its own, with no flag to remember.
    """
    return FULL_ROTATIONS if "|" in (meta.get("chars") or []) else DEFAULT_ROTATIONS


def available() -> bool:
    return CKPT.is_file() and META.is_file()


class OpenReader:
    def __init__(self, ckpt: Path | str | None = None, device: str | None = None,
                 rotations: int | None = None, use_lexicon: bool = True):
        sys.path.insert(0, str(SCRIPTS))
        spec = importlib.util.spec_from_file_location(
            "tr23", SCRIPTS / "23_train_imprint_reader.py")
        tr = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(tr)
        self.tr = tr
        path = Path(ckpt or CKPT)
        meta_path = path.with_name("vocab.json")
        if not meta_path.is_file():
            meta_path = META
        meta = json.loads(meta_path.read_text(encoding="utf-8"))
        self.img = int(meta.get("img", 448))
        self.maxlen = int(meta.get("maxlen", 26))
        self.vocab = tr.Vocab(meta["chars"])
        self.target = meta.get("target", "text")
        self.rotations = int(_rotations_for(meta) if rotations is None else rotations)
        self.use_lexicon = bool(use_lexicon)
        if device is None:
            # ProductModel does not forward its device here, and this reader is
            # 12 x 448px forward passes -- the most expensive part of a request.
            # serve.py exports PC_TORCH_DEVICE so it cannot silently run on CPU.
            device = os.environ.get("PC_TORCH_DEVICE") or "cpu"
            if device.startswith("cuda") and not torch.cuda.is_available():
                device = "cpu"
        self.device = torch.device(device)
        self.model = tr.ImprintReader(
            self.vocab.size, self.img, self.maxlen,
            d=int(meta.get("dim", 256)),
            enc_layers=int(meta.get("enc_layers", 2)),
            dec_layers=int(meta.get("dec_layers", 3)),
            width=float(meta.get("width", 1.0)),
            stride=int(meta.get("stride", 8)),
        )
        state = torch.load(path, map_location="cpu", weights_only=False)
        self.model.load_state_dict(state["model"])
        self.model.to(self.device).eval()

        import imprint_gt as GT
        import imprint_rotate as ROT
        from imprint_lex import EXTRA_GLYPHS

        self.GT, self.ROT = GT, ROT
        # Catalog from the CORRECTED ground truth in the checkpoint's own
        # spelling. imprint_lex.load_stage_a_lexicon() reads the raw corpus and
        # therefore still offers KS / BT for K-000147, which the audit found to
        # be wrong. EXTRA_GLYPHS stays: it keeps a real "15" from being snapped
        # to "GR", and keeps the strings the app has actually been seen to emit
        # inside the catalog so the snap leaves them alone instead of repairing
        # them into something confident and wrong.
        gt = GT.load_ground_truth(GT.thirty_codes())
        lex: list[str] = []
        for (_c, _f), t in sorted(gt.items()):
            if t.is_text and t.scorable:
                s = GT.target_of(t, self.target if self.target in GT.TARGET_MODES
                                 else "text")
                if s and s not in lex:
                    lex.append(s)
        for s in EXTRA_GLYPHS:
            s = (s or "").strip().upper()
            if s and s not in lex:
                lex.append(s)
        self.lexicon = lex
        self.pipe_in_vocab = GT.SEG in self.vocab.chars
        if self.rotations > 2 and not self.pipe_in_vocab:
            print("WARNING OpenReader: rotations>2 on a checkpoint whose vocabulary "
                  "has no '|', i.e. one that was not trained over 360 degrees. "
                  "Rotation TTA measurably HURT Stage A on the studio test. "
                  "Use rotations=2 unless this is an A-3-clean checkpoint.")
        self.last_view = None
        self.last_rotation = None

    # ---------------------------------------------------------------- gating
    def _gate(self, x: torch.Tensor) -> tuple[str, float, float, float]:
        """kind / p_text / p_blankish / legibility for one already-batched crop.

        Greedy decode always emits a Stage A homework string (KS, MMHIT, BAYER,
        TYLENOL) even on a blank face. The kind and legibility heads were
        trained to say so; argmax-TEXT plus a bonus for non-empty text is what
        made a blank Fastal-like face print BAYER / MMHIT.
        """
        mem = self.model.encode(x)
        pooled = mem.mean(1)
        kind_p = torch.softmax(self.model.kind(pooled)[0], dim=-1)
        kinds = self.tr.KINDS
        kind = kinds[int(kind_p.argmax())]
        p_text = float(kind_p[kinds.index("TEXT")])
        p_blankish = float(
            kind_p[kinds.index("BLANK")]
            + kind_p[kinds.index("SCORE_ONLY")]
            + kind_p[kinds.index("LOGO")]
        )
        legib = float(self.model.legib(pooled)[0].clamp(0, 1))
        return kind, p_text, p_blankish, legib

    def _batch(self, im: np.ndarray) -> torch.Tensor:
        im = np.ascontiguousarray(im)
        return (torch.from_numpy(im).permute(2, 0, 1).contiguous()
                .unsqueeze(0).to(self.device))

    def _read_one(self, im: np.ndarray):
        """One orientation: gate, then decode, then snap."""
        x = self._batch(im)
        kind, p_text, p_blankish, legib = self._gate(x)
        texts, conf = self.tr.greedy_decode(self.model, x, self.vocab, self.maxlen)
        raw, raw_c = texts[0] or "", float(conf[0])
        text_ok = (kind == "TEXT" and p_text >= 0.55
                   and p_text > p_blankish and legib >= 0.22)
        if not text_ok:
            if kind == "TEXT":
                kind = "BLANK"
            return "", raw_c, kind, p_blankish
        out = raw
        if self.use_lexicon:
            from imprint_lex import snap_to_lexicon
            out, _, _ = snap_to_lexicon(raw, self.lexicon)
        return out, raw_c, "TEXT", p_text + 0.15 * raw_c

    # ------------------------------------------------------------------ read
    @torch.no_grad()
    def read(self, crop_rgb: np.ndarray) -> tuple[str, float, str]:
        """Spell the deskewed face. Returns (text, confidence, kind).

        rotations<=2 keeps the historical 0/180 behaviour and picks by the gate
        score, exactly as Fusion has been running. rotations>2 hands the choice
        to imprint_rotate: it decodes every angle, scores by mean per-character
        log-probability, and only then applies the gate and the snap -- so the
        two steps stay separable and each is measurable on its own.
        """
        im = np.ascontiguousarray(crop_rgb)
        if im.shape[0] != self.img or im.shape[1] != self.img:
            im = cv2.resize(im, (self.img, self.img), interpolation=cv2.INTER_AREA)

        if self.rotations > 2:
            return self._read_tta(im)

        best = ("", 0.0, "BLANK", -1.0, im, 0.0)
        for k in (0, 2):                        # 0 and 180 degrees, lossless
            rot = np.ascontiguousarray(np.rot90(im, k)) if k else im
            t, c, kind, score = self._read_one(rot)
            if score > best[3]:
                best = (t, c, kind, score, rot, 180.0 * (k // 2))
        self.last_view, self.last_rotation = best[4], best[5]
        return best[0], best[1], best[2]

    def _read_tta(self, im: np.ndarray) -> tuple[str, float, str]:
        dec = self.ROT.torch_decoder(self.model, self.vocab, self.maxlen,
                                     self.tr, batch=8)
        res = self.ROT.decode_rotations(dec, im, rotations=self.rotations)[0]
        view = self.ROT.rotate_image(im, res.angle)
        self.last_view, self.last_rotation = view, res.angle
        self.last_rotation_table = res.table
        self.last_rotation_margin = res.margin
        # gate the WINNING orientation, not an arbitrary one: the kind head is
        # as orientation-dependent as the decoder is
        kind, p_text, p_blankish, legib = self._gate(self._batch(view))
        conf = float(np.exp(res.score))
        if not (kind == "TEXT" and p_text >= 0.55
                and p_text > p_blankish and legib >= 0.22):
            return "", conf, ("BLANK" if kind == "TEXT" else kind)
        out = res.text
        if self.use_lexicon:
            from imprint_lex import snap_to_lexicon
            out, _, _ = snap_to_lexicon(res.text, self.lexicon)
        return out, conf, "TEXT"
