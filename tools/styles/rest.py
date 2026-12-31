"""What stays on screen after each landing: python3 rest.py <picture of all of them>. Run from tools/landings (needs out/<id>/dec*.png)."""
import subprocess, json, sys, glob, os, re, functools
import numpy as np
from PIL import Image, ImageDraw
A = '../../DopamineLoot'; W, H = 640, 480; OX, OY = 320, 240   # mockup pixels round the spot
@functools.lru_cache(8)
def page(i, n):
    if n == 'Lines': return Image.open(A + '/Media/Lines.tga').convert('RGBA')
    return Image.open(f'out/{i}/dec{n[len(i):]}.png').convert('RGBA')
tiles = []
for f in sorted(glob.glob(A + '/Landings/*.lua')):
    i = os.path.basename(f)[:-4]; s = open(f, 'rb').read(); name = int((re.search(rb'name=(\d+)', s) or [0, 0])[1]); at = int(re.search(rb'itemAt=(\d+)', s)[1])
    t = (name or at + 15) / 60; S = json.loads(subprocess.run(['lua5.1', 'sim.lua', A, i] + [str(round(t + d, 2)) for d in (1, 2.5, 4)], capture_output=True).stdout)
    over = np.zeros((H, W)); lit = np.zeros((H, W)); pic = None
    for m in S:
        base = Image.new('RGBA', (W, H)); add = np.zeros((H, W, 3))
        for q in m['q']:
            im = page(i, q[0]); iw, ih = im.size; box = (q[3] * iw, q[5] * ih, q[4] * iw, q[6] * ih); w, h = box[2] - box[0], box[3] - box[1]
            (x0, y0), (x1, y1), (x2, y2) = [(q[k] + OX, OY - q[k + 1]) for k in (7, 9, 11)]
            xs = [x0, x1, x2, x1 + x2 - x0]; ys = [y0, y1, y2, y1 + y2 - y0]
            X0, Y0, X1, Y1 = int(max(0, min(xs))), int(max(0, min(ys))), int(min(W, max(xs) + 1)), int(min(H, max(ys) + 1))
            if X1 <= X0 or Y1 <= Y0: continue
            M = np.array([[(x1 - x0) / w, (x2 - x0) / h], [(y1 - y0) / w, (y2 - y0) / h]]); d = np.linalg.det(M)
            if abs(d) < 1e-6: continue
            V = np.linalg.inv(M); o = V @ np.array([X0 - x0, Y0 - y0])
            part = im.transform((X1 - X0, Y1 - Y0), Image.AFFINE, (V[0, 0], V[0, 1], box[0] + o[0], V[1, 0], V[1, 1], box[1] + o[1]), Image.BILINEAR)
            # (nothing from beside the picture on its page)
            a = np.asarray(part).astype(float) / 255; yy, xx = np.mgrid[0:Y1 - Y0, 0:X1 - X0]; u = V[0, 0] * xx + V[0, 1] * yy + o[0]; v = V[1, 0] * xx + V[1, 1] * yy + o[1]; a = a * ((u > -.5) & (u < w + .5) & (v > -.5) & (v < h + .5))[..., None]
            a = a * np.array(q[15:19])
            if q[1]: add[Y0:Y1, X0:X1] += a[..., :3] * a[..., 3:]
            else:
                base.alpha_composite(Image.fromarray((a.clip(0, 1) * 255).astype('uint8'), 'RGBA'), (X0, Y0)); add[Y0:Y1, X0:X1] *= 1 - a[..., 3:]
        b = np.asarray(base).astype(float) / 255; over = np.maximum(over, b[..., 3]); lit = np.maximum(lit, add.max(2))
        pic = np.clip(b[..., :3] * b[..., 3:] + np.array([.2, .23, .26]) * (1 - b[..., 3:]) + add, 0, 1)
    it = S[-1]['item']; g = OY - it[1] + it[2] / 2 if it else OY + 60
    cov = np.maximum(over, lit * .8); mid = cov[:, OX - 110:OX + 110]; rows = np.where((mid > .3).mean(1) > .06)[0]; bottom = rows.max() if len(rows) else g
    right = np.where((cov[int(g) - 95:int(g) + 5, :] > .3).mean(0) > .15)[0]; side = right.max() - OX if len(right) else 0; left = OX - right.min() if len(right) else 0
    print(i, 'below', round(bottom - g), 'right', side, 'left', left)
    p = Image.fromarray((pic * 255).astype('uint8')).crop((100, 60, 540, 440)); d = ImageDraw.Draw(p); d.text((4, 4), f'{i} {bottom - g:.0f} r{side}', fill='yellow'); d.line((0, g - 60, 440, g - 60), fill='#fff'); d.line((0, bottom - 60, 440, bottom - 60), fill='#f00'); tiles.append(p.resize((330, 285)))
C = 7; sheet = Image.new('RGB', (330 * C, 285 * -(-len(tiles) // C)))
for k, p in enumerate(tiles): sheet.paste(p, (k % C * 330, k // C * 285))
sheet.save(sys.argv[1])
