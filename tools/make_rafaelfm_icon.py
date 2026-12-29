#!/usr/bin/env python3
"""Build RafaelFM's app icon assets from crates/rf-app/assets/rafaelfm-original.png.

The original is the 1200x1200 supplied artwork (yellow folder outline, cyan floppy/save
symbol, orange accent on white). We remove only the white outside the artwork, centre
the mark on a transparent 1200x1200 canvas, and derive every platform asset from it:

  rafaelfm-source.png     transparent, centred working master
  rustyfiles.png        256x256 Linux/README icon
  rustyfiles.ico        Windows multi-size icon (used by the app and helpers)
  rustyfiles.svg        vector wrapper around the PNG (in-app small logo)
  rustyfiles-small.svg  same mark for the compact token in the UI
  rafaelfm.svg            copy for packaging scripts
  rafaelfm.icns           macOS 26 icon (dark rounded tile with the mark)

Usage: python3 tools/make_rafaelfm_icon.py
Needs Pillow and NumPy (build-time only; the generated files are committed).
"""
from __future__ import annotations

import base64
import io
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "crates" / "rf-app" / "assets"
ORIGINAL = ASSETS / "rafaelfm-original.png"
SOURCE = ASSETS / "rafaelfm-source.png"

# Sizes match upstream's Windows icon list.
ICO_SIZES = [16, 20, 24, 32, 40, 48, 64, 128, 256]
CANVAS = 1200


def make_master() -> Image.Image:
    """Remove the outer white background and centre the artwork on a transparent square."""
    raw = Image.open(ORIGINAL).convert("RGBA")
    a = np.array(raw)
    h, w = a.shape[:2]
    white = (a[:, :, 0] > 245) & (a[:, :, 1] > 245) & (a[:, :, 2] > 245)
    # Flood-fill from every border pixel so white enclosed by the folder stays opaque.
    outside = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()
    for x in range(w):
        for y in (0, h - 1):
            if white[y, x] and not outside[y, x]:
                outside[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if white[y, x] and not outside[y, x]:
                outside[y, x] = True
                q.append((y, x))
    while q:
        y, x = q.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = y + dy, x + dx
            if 0 <= ny < h and 0 <= nx < w and not outside[ny, nx] and white[ny, nx]:
                outside[ny, nx] = True
                q.append((ny, nx))
    a[outside, 3] = 0

    ys, xs = np.where(a[:, :, 3] > 0)
    x0, x1 = int(xs.min()), int(xs.max()) + 1
    y0, y1 = int(ys.min()), int(ys.max()) + 1
    mark = Image.fromarray(a, "RGBA").crop((x0, y0, x1, y1))
    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    canvas.alpha_composite(mark, ((CANVAS - mark.width) // 2, (CANVAS - mark.height) // 2))
    canvas.save(SOURCE, optimize=True)
    return canvas


def make_svg(icon: Image.Image) -> str:
    """An SVG wrapper around the high-resolution PNG."""
    buf = io.BytesIO()
    icon.save(buf, format="PNG", optimize=True)
    b64 = base64.b64encode(buf.getvalue()).decode("ascii")
    return (
        "<!-- RafaelFM app icon (from the supplied folder artwork). -->\n"
        '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" '
        'viewBox="0 0 1200 1200">\n'
        f'  <image x="0" y="0" width="1200" height="1200" xlink:href="data:image/png;base64,{b64}"/>\n'
        "</svg>\n"
    )


def make_mac_tile(icon: Image.Image) -> Image.Image:
    """A 1024px macOS icon: dark rounded tile with the RafaelFM mark centred on it."""
    # Render the tile at 4x and downsample for clean rounded corners.
    S = 4
    N = 1024 * S
    y = np.linspace(0.0, 1.0, N, dtype=np.float32)
    top = np.array([0x2A, 0x2A, 0x2E], dtype=np.float32)
    bottom = np.array([0x05, 0x05, 0x06], dtype=np.float32)
    grad = (top[None, :] * (1 - y[:, None]) + bottom[None, :] * y[:, None]).astype(np.uint8)
    rgb = np.repeat(grad[:, None, :], N, axis=1)
    canvas = Image.fromarray(rgb, "RGB").convert("RGBA")
    mask = Image.new("L", (N, N), 0)
    d = ImageDraw.Draw(mask)
    body = (100 * S, 100 * S, 100 * S + 824 * S, 100 * S + 824 * S)
    d.rounded_rectangle(body, radius=185 * S, fill=255)
    canvas.putalpha(mask)
    edge = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    ed = ImageDraw.Draw(edge)
    ed.rounded_rectangle(body, radius=185 * S, outline=(255, 255, 255, 26), width=2 * S)
    canvas = Image.alpha_composite(canvas, edge)

    side = int(824 * S * 0.92)
    mark = icon.resize((side, side), Image.Resampling.LANCZOS)
    off = (N - side) // 2
    canvas.alpha_composite(mark, (off, off))
    return canvas.resize((1024, 1024), Image.Resampling.LANCZOS)


def main() -> None:
    icon = make_master()
    images = [icon.resize((s, s), Image.Resampling.LANCZOS) for s in ICO_SIZES]
    images[-1].save(ASSETS / "rustyfiles.png")
    images[-1].save(
        ASSETS / "rustyfiles.ico",
        sizes=[(s, s) for s in ICO_SIZES],
        append_images=images[:-1],
        bitmap_format="bmp",
    )
    svg = make_svg(icon)
    for name in ("rustyfiles.svg", "rustyfiles-small.svg", "rafaelfm.svg"):
        (ASSETS / name).write_text(svg, encoding="utf-8")
    make_mac_tile(icon).save(ASSETS / "rafaelfm.icns", format="ICNS")
    print("wrote", ASSETS / "rustyfiles.ico")
    print("wrote", ASSETS / "rafaelfm.icns")


if __name__ == "__main__":
    main()
