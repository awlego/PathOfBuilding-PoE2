"""Make TreeData/1_0/KnightAscendancy.png, the Knight's ascendancy background, from vaal.tools' screenshot.

Needs Pillow:  python Export/Predictions/make_knight_art.py knight-ascendancy-tree.webp TreeData/1_0/KnightAscendancy.png
The input is https://vaal.tools/images/release-1-0/knight-ascendancy-tree.webp (1220x1220, the round frame filling it).
The output is spec_1_0.KNIGHT["art_px"] square with the area outside the frame made transparent, which drops the
neighbouring tree that the screenshot also shows.
"""
import sys

from PIL import Image, ImageDraw, ImageFilter

SIZE = 1000  # spec_1_0.KNIGHT["art_px"]
src, dst = sys.argv[1], sys.argv[2]
im = Image.open(src).convert("RGBA")
assert im.size == (1220, 1220), im.size
im = im.resize((SIZE, SIZE), Image.LANCZOS)
mask = Image.new("L", (SIZE, SIZE), 0)
c, r = SIZE / 2, 600 * SIZE / 1220  # the frame's outer edge is ~600 px from the centre of the screenshot
ImageDraw.Draw(mask).ellipse((c - r, c - r, c + r, c + r), fill=255)
im.putalpha(mask.filter(ImageFilter.GaussianBlur(4)))
im.save(dst, optimize=True)
