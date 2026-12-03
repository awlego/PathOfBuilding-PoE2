"""Make a predicted ascendancy's background (TreeData/1_0/<art>) from a vaal.tools screenshot of its tree.

Needs Pillow:  python Export/Predictions/make_ascendancy_art.py KNIGHT knight-ascendancy-tree.webp TreeData/1_0/KnightAscendancy.png
The first argument names the spec_1_0 entry (KNIGHT, INFILTRATOR). The output is its "art_px" square, with the area
outside the round frame ("frame": centre x, centre y, radius, in screenshot px) made transparent, which drops the
neighbouring tree that the screenshot also shows.
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import spec_1_0  # noqa: E402

name, src, dst = sys.argv[1], sys.argv[2], sys.argv[3]
A = getattr(spec_1_0, name)
size, image_px = A["art_px"], A["image_px"]
im = Image.open(src).convert("RGBA")
assert im.size == (image_px, image_px), im.size
im = im.resize((size, size), Image.LANCZOS)
fx, fy, fr = (v * size / image_px for v in A["frame"])
mask = Image.new("L", (size, size), 0)
ImageDraw.Draw(mask).ellipse((fx - fr, fy - fr, fx + fr, fy + fr), fill=255)
im.putalpha(mask.filter(ImageFilter.GaussianBlur(4)))
im.save(dst, optimize=True)
