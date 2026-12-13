"""Packs the rendered guide frames into the app's animated WebP.

    uv run --no-project --with pillow python -I tool/guide3d/pack.py <frames_dir>

Writes assets/onboarding/guide_walk.webp: 24 fps, plays once (the app holds
the last frame), scaled to 630 x 490 (3x for a 210 pt tall view), lossy with
alpha. Run from app/.
"""

import sys
from pathlib import Path

from PIL import Image

src = Path(sys.argv[1])
out = Path("assets/onboarding/guide_walk.webp")
frames = [
    Image.open(p).convert("RGBA").resize((630, 490), Image.LANCZOS)
    for p in sorted(src.glob("frame_*.png"))
]
frames[0].save(
    out,
    save_all=True,
    append_images=frames[1:],
    duration=round(1000 / 24),
    loop=1,
    quality=82,
    method=6,
    lossless=False,
)
print(f"{len(frames)} frames -> {out} ({out.stat().st_size // 1024} KB)")
