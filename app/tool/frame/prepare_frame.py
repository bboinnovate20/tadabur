"""Prepares the generated tazhib frame for the mushaf page view.

    uv run --no-project --with pillow python -I tool/frame/prepare_frame.py <in.png>

The frame image (original, generated with Figma AI on 24 Nov 2026) has a plain
white opening and cream paper outside the border. Both become transparent, so
only the ornament shows and the reading area keeps the reader's own background.
Writes assets/quran/frame_tazhib.webp and prints the opening as fractions of
the image (left, top, right, bottom) for `MushafFrame.opening`.
"""

import sys
from collections import deque

from PIL import Image

src = Image.open(sys.argv[1]).convert("RGBA")
w, h = src.size
px = src.load()


def whiteish(p, t=238):
    return p[0] >= t and p[1] >= t and p[2] >= t


# The opening: walk out from the centre along the middle row and column.
cx, cy = w // 2, h // 2
left = cx
while left > 0 and whiteish(px[left - 1, cy]):
    left -= 1
right = cx
while right < w - 1 and whiteish(px[right + 1, cy]):
    right += 1
top = cy
while top > 0 and whiteish(px[cx, top - 1]):
    top -= 1
bottom = cy
while bottom < h - 1 and whiteish(px[cx, bottom + 1]):
    bottom += 1
for y in range(top, bottom + 1):
    for x in range(left, right + 1):
        px[x, y] = (255, 255, 255, 0)

# The paper outside the border: flood fill from the corners over cream pixels.
paper = px[2, 2]


def creamy(p):
    return all(abs(p[i] - paper[i]) <= 22 for i in range(3)) and p[3] > 0


seen = bytearray(w * h)
queue = deque([(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)])
while queue:
    x, y = queue.popleft()
    if x < 0 or y < 0 or x >= w or y >= h or seen[y * w + x]:
        continue
    seen[y * w + x] = 1
    if not creamy(px[x, y]):
        continue
    px[x, y] = (0, 0, 0, 0)
    queue.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))

out = "assets/quran/frame_tazhib.webp"
src.save(out, quality=86, method=6)
print(f"opening px: {left},{top} - {right},{bottom} of {w}x{h}")
print(f"opening fractions: {left / w:.4f}, {top / h:.4f}, {(right + 1) / w:.4f}, {(bottom + 1) / h:.4f}")
