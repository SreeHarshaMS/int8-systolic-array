#!/usr/bin/env python3
"""xwd2png.py in.xwd out.png [crop_w crop_h] -- convert an Xvfb frame-buffer
XWD dump (24/32-bit TrueColor) to PNG (numpy + matplotlib only)."""
import struct, sys
import numpy as np
import matplotlib.image as mpimg

src, dst = sys.argv[1], sys.argv[2]
d = open(src, "rb").read()
h = struct.unpack(">25I", d[:100])
hsize, ver, fmt, depth, w, ht = h[0:6]
byte_order, bpp, bpl = h[7], h[11], h[12]
ncolors = h[19]
off = hsize + ncolors * 12
px = np.frombuffer(d, dtype=np.uint8, count=bpl * ht, offset=off).reshape(ht, bpl)
px = px[:, : w * (bpp // 8)].reshape(ht, w, bpp // 8)
if byte_order == 0:          # LSBFirst: B G R X
    rgb = px[:, :, [2, 1, 0]]
else:                        # MSBFirst: X R G B
    rgb = px[:, :, [1, 2, 3]]
if len(sys.argv) > 4:
    rgb = rgb[: int(sys.argv[4]), : int(sys.argv[3])]
mpimg.imsave(dst, np.ascontiguousarray(rgb))
print(f"{src}: {w}x{ht} {bpp}bpp -> {dst}")
