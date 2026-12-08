"""Make a predicted ascendancy's background (TreeData/1_0/<art>) from a screenshot of its tree.

Needs Pillow:  python Export/Predictions/make_ascendancy_art.py KNIGHT knight-ascendancy-tree.webp TreeData/1_0/KnightAscendancy.png
The first argument names the spec_1_0 entry (KNIGHT, INFILTRATOR, ASSASSIN). The output is its "art_px" square, with the
area outside the round frame ("frame": centre x, centre y, radius, in screenshot px) made transparent, which drops the
neighbouring tree that the screenshot also shows.

An entry with "screenshots" (the official 1.0 patch notes' pair of 3840x2160 images, each with its own cyan callouts)
takes the folder holding both files instead of one image, and also needs numpy, scipy and opencv:
    python Export/Predictions/make_ascendancy_art.py ASSASSIN path/to/post683 TreeData/1_0/AssassinAscendancy.png
The second image is the first moved by "shift". Pixels under a callout line, a highlight ring or a callout box in one
image come from the other; pixels covered in both are inpainted. The "image_px" square centred on "centre" (first
image's px) is cut out, which is the image the spec's node px refer to.
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

sys.dont_write_bytecode = True  # keep src/Export free of __pycache__
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import spec_1_0  # noqa: E402


def merge_screenshots(A, folder):
    import cv2
    import numpy as np
    from scipy import ndimage

    shots = A["screenshots"]
    first, second = (cv2.imread(os.path.join(folder, f)) for f in shots["files"])
    assert first is not None and second is not None, "both screenshots must be in %s" % folder

    def callouts(img):
        b, g, r = (img[:, :, i].astype(int) for i in range(3))
        # the callouts are pure (0, 234, 255), with a darker cyan glow a few pixels wide
        cyan = cv2.dilate(((r < 60) & (g > 190) & (b > 215)).astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
        # keep the long lines, rings and box borders; small cyan spots are node icons
        lab, n = ndimage.label(cyan)
        sizes = ndimage.sum(cyan, lab, range(1, n + 1))
        cyan = np.isin(lab, 1 + np.flatnonzero(sizes > 600))
        # a ring or a box border also covers what it encloses (a highlighted node, a tooltip)
        filled = ndimage.binary_fill_holes(cyan)
        return cv2.dilate(filled.astype(np.uint8), np.ones((17, 17), np.uint8)) > 0

    dx, dy = shots["shift"]
    cx, cy = shots["centre"]
    half = A["image_px"] // 2
    y0, y1, x0, x1 = cy - half, cy + half, cx - half, cx + half
    out = first[y0:y1, x0:x1].copy()
    bad1 = callouts(first)[y0:y1, x0:x1]
    other = second[y0 + dy:y1 + dy, x0 + dx:x1 + dx]
    bad2 = callouts(second)[y0 + dy:y1 + dy, x0 + dx:x1 + dx]
    swap = bad1 & ~bad2
    out[swap] = other[swap]
    both = (bad1 & bad2).astype(np.uint8)
    if both.any():
        out = cv2.inpaint(out, both * 255, 5, cv2.INPAINT_TELEA)
    return Image.fromarray(cv2.cvtColor(out, cv2.COLOR_BGR2RGB))


name, src, dst = sys.argv[1], sys.argv[2], sys.argv[3]
A = getattr(spec_1_0, name)
size, image_px = A["art_px"], A["image_px"]
if A.get("screenshots"):
    im = merge_screenshots(A, src).convert("RGBA")
else:
    im = Image.open(src).convert("RGBA")
assert im.size == (image_px, image_px), im.size
im = im.resize((size, size), Image.LANCZOS)
fx, fy, fr = (v * size / image_px for v in A["frame"])
mask = Image.new("L", (size, size), 0)
ImageDraw.Draw(mask).ellipse((fx - fr, fy - fr, fx + fr, fy + fr), fill=255)
im.putalpha(mask.filter(ImageFilter.GaussianBlur(4)))
im.save(dst, optimize=True)
