"""Draw a stand-in capture photo for the flow screenshots."""
import math
import struct
import zlib
from pathlib import Path

W, H = 900, 1200


def pixel(x, y):
    bg = (214, 214, 216)
    cx, cy, r = 450, 560, 210
    dx, dy = x - cx, y - cy
    dist = math.hypot(dx, dy)
    if dist > r:
        return bg
    # Soft edge and a slight shadow on the lower right.
    shade = max(0.0, (dx * 0.35 + dy * 0.75) / r)
    light = 248 - int(18 * shade)
    if dist > r - 3:
        t = (r - dist) / 3
        return tuple(int(bg[i] * (1 - t) + light * t) for i in range(3))
    # Letters D and K, dark gray, centered.
    if _ink(x, y):
        return (40, 58, 78)
    return (light, light, light)


def _ink(x, y):
    lx = x - 340
    ly = y - 490
    if not (0 <= lx < 220 and 0 <= ly < 140):
        return False

    def box(x0, y0, x1, y1):
        return x0 <= lx < x1 and y0 <= ly < y1

    def near_line(x0, y0, x1, y1, thickness):
        vx, vy = x1 - x0, y1 - y0
        length = math.hypot(vx, vy) or 1
        px, py = lx - x0, ly - y0
        t = max(0, min(1, (px * vx + py * vy) / (length * length)))
        dist = math.hypot(px - t * vx, py - t * vy)
        return dist <= thickness

    # D
    if box(12, 18, 34, 122):
        return True
    if near_line(24, 28, 78, 28, 9) or near_line(24, 112, 78, 112, 9):
        return True
    if near_line(70, 28, 92, 70, 9) or near_line(92, 70, 70, 112, 9):
        return True
    # K
    if box(118, 18, 140, 122):
        return True
    if near_line(130, 70, 196, 22, 8) or near_line(130, 70, 196, 118, 8):
        return True
    return False


def write_png(path):
    raw = bytearray()
    for y in range(H):
        raw.append(0)
        for x in range(W):
            raw.extend(pixel(x, y))
    comp = zlib.compress(bytes(raw), 9)

    def chunk(tag, data):
        return (
            struct.pack(">I", len(data))
            + tag
            + data
            + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        )

    ihdr = struct.pack(">IIBBBBB", W, H, 8, 2, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", comp) + chunk(b"IEND", b"")
    Path(path).write_bytes(png)


if __name__ == "__main__":
    out = Path(__file__).with_name("flow_sample_photo.png")
    write_png(out)
    print(out, out.stat().st_size)
