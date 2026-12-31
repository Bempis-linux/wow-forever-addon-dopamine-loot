"""The shared line strips (seven widths, soft edges) and a white square: Media/Lines.tga"""
import sys, struct
import numpy as np
LW = [1, 2, 3.5, 6, 10, 18, 32]; W, H = 16, 256; a = np.zeros((H, W, 4), np.uint8); a[..., :3] = 255; y = 2; R = []
for w in LW:
    n = round((w + 2) * 3) if w < 10 else round(w + 2)
    if w >= 10: n *= 2
    d = (np.arange(n) + .5) / n * (w + 2); e = np.minimum(d, w + 2 - d); v = np.clip(e - .5, 0, 1) * 255
    a[y:y + n, :, 3] = v.round()[:, None]; R.append((y, n)); y += n + 3
a[y:y + 8, :, 3] = 255; R.append((y + 2, 4)); print(R, y + 8)
assert y + 8 <= H
open(sys.argv[1], 'wb').write(struct.pack('<BBBHHBHHHHBB', 0, 0, 2, 0, 0, 0, 0, 0, W, H, 32, 0x28) + a[..., [2, 1, 0, 3]].tobytes())
