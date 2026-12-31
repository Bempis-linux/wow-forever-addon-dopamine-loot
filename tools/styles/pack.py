"""Packs the popup styles' pieces into the game's texture pages: python3 pack.py <folder of bake.js> <DopamineLoot/PopupStyles>
One page per style (BC3 with smaller copies for small screens) and Pieces.lua, which says where each piece is."""
import sys, json, struct, os
import numpy as np, etcpak
from PIL import Image
src, dst = sys.argv[1:3]; os.makedirs(dst, exist_ok=True)
PAD = 8
def dilate(a, n):  # clear pixels take the colour beside them, so soft edges don't go dark
    rgb = a[..., :3].astype(np.uint16); m = a[..., 3] > 2
    for _ in range(n):
        s = np.zeros_like(rgb); c = np.zeros(m.shape, np.uint16)
        for ax, d in ((0, 1), (0, -1), (1, 1), (1, -1)):
            r = np.roll(m, d, ax); s += np.roll(rgb, d, ax) * r[..., None]; c += r
        new = ~m & (c > 0); rgb[new] = s[new] // c[new][:, None]; m = m | new
    out = a.copy(); out[..., :3] = rgb; return out
def pow2(v):
    p = 64
    while p < v: p *= 2
    return p
def shelf(L, W):
    x = y = r = 0; at = []
    for w, h in L:
        if x + w > W: x, y, r = 0, y + r, 0
        at.append((x, y)); x += w; r = max(r, h)
    return at, y + r
P = json.load(open(src + '/pieces.json')); lua = ['-- Made by tools/styles/pack.py: the pieces the popup styles are drawn with. Each: page, left, right, top, bottom (shares of', '-- the page), width, height, where its own origin sits (mockup pixels), its corner when it stretches, the room round it', 'local _, ns = ...', 'ns.PIECES = {']
total = 0
for g in dict.fromkeys(p['page'] for p in P):
    L = [p for p in P if p['page'] == g]; im = {p['name']: Image.open(f"{src}/{p['name']}.png").convert('RGBA') for p in L}
    L.sort(key=lambda p: -im[p['name']].height); best = None
    al = 32 if g == 'Kit' else 8  # these are drawn very small: a cell of 32 keeps its neighbours out of the small copies
    for W in (64, 128, 256, 512, 1024, 2048):  # the smallest page that takes them all
        sz = [(-(-(im[p['name']].width + PAD * 2) // al) * al, -(-(im[p['name']].height + PAD * 2) // al) * al) for p in L]
        if max(w for w, _ in sz) > W: continue
        at, h = shelf(sz, W); H = pow2(h)
        if H <= 2048 and (best is None or W * H < best[0] * best[1]): best = (W, H, at)
    W, H, at = best; A = np.zeros((H, W, 4), np.uint8)
    for p, (x, y) in zip(L, at):
        a = np.asarray(im[p['name']]); h, w = a.shape[:2]
        a = np.pad(a, ((PAD, PAD), (PAD, PAD), (0, 0)), mode='edge')  # (stretched strips and cut cloth keep their edge)
        A[y:y + h + PAD * 2, x:x + w + PAD * 2] = a; x += PAD; y += PAD
        lua.append('  %s = { "%s", %.6g, %.6g, %.6g, %.6g, %g, %g, %g, %g, %g, %g },' % (p['name'], g, x / W, (x + w) / W, y / H, (y + h) / H, p['w'], p['h'], *p['o'], p['n'], p['p']))
    A = dilate(A, 6); data = []; pre = A.astype(np.float32); pre[..., :3] *= pre[..., 3:] / 255
    lv = A; w, h = W, H
    while True:  # all the way down to one pixel: the game draws a copy the file lacks as solid black (thin lines, 2026-12-31)
        c = np.pad(lv, ((0, -h % 4), (0, -w % 4), (0, 0)), mode='edge')
        data.append(etcpak.compress_bc3(np.ascontiguousarray(c).tobytes(), c.shape[1], c.shape[0]))
        if w == h == 1: break
        if w == 1: pre = np.repeat(pre, 2, 1); w = 2
        if h == 1: pre = np.repeat(pre, 2, 0); h = 2
        pre = (pre[0::2, 0::2] + pre[1::2, 0::2] + pre[0::2, 1::2] + pre[1::2, 1::2]) / 4; w //= 2; h //= 2
        q = pre.copy(); k = np.maximum(q[..., 3:], 1) / 255; q[..., :3] = (q[..., :3] / k).clip(0, 255); lv = dilate(q.round().astype(np.uint8), 2)
    off, o = [], 1172
    for d in data: off.append(o); o += len(d)
    pad = [0] * (16 - len(data))
    with open(f'{dst}/{g}.blp', 'wb') as f:
        f.write(b'BLP2' + struct.pack('<IBBBBII', 1, 2, 8, 7, 1, W, H) + struct.pack('<16I', *off, *pad) + struct.pack('<16I', *map(len, data), *pad) + b'\0' * 1024 + b''.join(data))
    Image.frombytes('RGBA', (W, H), data[0], 'bcn', (3, 'DXT5')).save(f'{src}/page-{g}.png'); total += o; print(g, W, H, len(L))
lua.append('}'); open(dst + '/Pieces.lua', 'w').write('\n'.join(lua) + '\n'); print('total KB', total // 1024)
