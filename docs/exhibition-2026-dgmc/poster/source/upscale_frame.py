"""Upscale the D5 template frame: smooth gradients via Lanczos, crisp flat-colour
text/logo edges via sub-pixel coverage estimation + smoothstep re-thresholding."""
import sys
import numpy as np
import cv2
from PIL import Image, ImageFilter

SCALE_W, SCALE_H = int(sys.argv[1]), int(sys.argv[2])   # target full size
src = np.asarray(Image.open('frame.png').convert('RGB')).astype(np.float32)
H, W = src.shape[:2]
sx, sy = SCALE_W / W, SCALE_H / H

base = np.asarray(Image.fromarray(src.astype(np.uint8)).resize((SCALE_W, SCALE_H), Image.LANCZOS)).astype(np.float32)

def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)

def crisp_region(x0, y0, x1, y1, inks, bg_ksize=21, width=0.16):
    """Rebuild flat-colour ink inside [x0,y0,x1,y1) (original px)."""
    reg = src[y0:y1, x0:x1]
    inks_a = np.array(inks, np.float32)
    dmin = np.min(np.stack([np.linalg.norm(reg - c, axis=2) for c in inks_a], -1), -1)
    # clearly-background pixels -> normalised-convolution background estimate
    m = (dmin > 0.6 * np.min([np.linalg.norm(np.median(reg.reshape(-1,3),0) - c) for c in inks_a])).astype(np.float32)
    m = cv2.erode(m, np.ones((3, 3), np.uint8), 1)
    sig = 10
    num = cv2.GaussianBlur(reg * m[..., None], (0, 0), sig)
    den = cv2.GaussianBlur(m, (0, 0), sig)[..., None]
    bg = num / np.maximum(den, 1e-3)
    ow, oh = round((x1 - x0) * sx), round((y1 - y0) * sy)
    bg_up = cv2.resize(bg, (ow, oh), interpolation=cv2.INTER_CUBIC)
    out = bg_up.copy()
    for c in inks_a:
        v = c - bg
        a = np.clip(np.sum((reg - bg) * v, axis=2) / np.maximum(np.sum(v * v, axis=2), 1e-3), 0, 1)
        # suppress coverage where the pixel is closer to another ink
        if len(inks_a) > 1:
            d_this = np.linalg.norm(reg - c, axis=2)
            d_other = np.min(np.stack([np.linalg.norm(reg - o, axis=2) for o in inks_a if not np.array_equal(o, c)], -1), -1)
            a = a * (d_this <= d_other + 25)
        a_up = cv2.resize(a.astype(np.float32), (ow, oh), interpolation=cv2.INTER_CUBIC)
        a_up = smoothstep(0.5 - width, 0.5 + width, a_up)[..., None]
        out = out * (1 - a_up) + c * a_up
    X0, Y0 = round(x0 * sx), round(y0 * sy)
    base[Y0:Y0 + oh, X0:X0 + ow] = out

def bbox_of_ink(x0, y0, x1, y1, thr=40):
    reg = src[y0:y1, x0:x1]
    med = cv2.medianBlur(reg.astype(np.uint8), 31).astype(np.float32)
    m = np.linalg.norm(reg - med, axis=2) > thr
    ys, xs = np.where(m)
    return x0 + xs.min(), y0 + ys.min(), x0 + xs.max() + 1, y0 + ys.max() + 1

def sample_ink(x0, y0, x1, y1, ref):
    reg = src[y0:y1, x0:x1].reshape(-1, 3)
    d = np.linalg.norm(reg - np.array(ref, np.float32), axis=1)
    sel = reg[d < 60]
    return tuple(np.median(sel, axis=0)) if len(sel) else ref

# --- header text ---
hx0, hy0, hx1, hy1 = bbox_of_ink(150, 30, 990, 150)
pad = 6
orange = sample_ink(hx0, hy0, hx1, hy1, (232, 105, 30))
navy_h = sample_ink(hx0, hy0, hx1, hy1, (25, 55, 140))
crisp_region(hx0 - pad, hy0 - pad, hx1 + pad, hy1 + pad, [orange, navy_h])
print('header bbox', (hx0, hy0, hx1, hy1), 'inks', orange, navy_h)

# --- footer: wordmark text (crisp) + emblem (lanczos + gentle unsharp) ---
fx0, fy0, fx1, fy1 = bbox_of_ink(300, 1880, 840, 1975)
navy_f = sample_ink(fx0, fy0, fx1, fy1, (25, 55, 140))
# emblem = leftmost cluster; find gap between emblem and text
reg = src[fy0:fy1, fx0:fx1]
med = cv2.medianBlur(reg.astype(np.uint8), 31).astype(np.float32)
colink = (np.linalg.norm(reg - med, axis=2) > 40).any(axis=0)
gap = None
run = 0
for i, c in enumerate(colink):
    run = run + 1 if not c else 0
    if run >= 4 and i > 10:
        gap = i - run + 1; break
tx0 = fx0 + (gap + 4 if gap else 50)
crisp_region(tx0 - pad, fy0 - pad, fx1 + pad, fy1 + pad, [navy_f], width=0.2)
print('footer bbox', (fx0, fy0, fx1, fy1), 'text starts', tx0, 'ink', navy_f)

# emblem: unsharp on the Lanczos result
ex0, ey0, ex1, ey1 = [round(v) for v in ((fx0 - pad) * sx, (fy0 - pad) * sy, (tx0 - 2) * sx, (fy1 + pad) * sy)]
emb = Image.fromarray(np.clip(base[ey0:ey1, ex0:ex1], 0, 255).astype(np.uint8))
emb = emb.filter(ImageFilter.UnsharpMask(radius=4, percent=120, threshold=2))
base[ey0:ey1, ex0:ex1] = np.asarray(emb).astype(np.float32)

out = Image.fromarray(np.clip(base, 0, 255).astype(np.uint8))
out.save('frame_up.png')
print('saved', out.size)
