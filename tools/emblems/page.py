"""The emblem page as the game reads it (BLP, BC3, with smaller copies): python3 page.py <build.js's folder> <DopamineLoot>"""
import sys, struct, shutil
import numpy as np, etcpak
from PIL import Image
src, dst = sys.argv[1:3]; name = (sys.argv[3:] or ['Emblems'])[0]  # (Features: features.js's icons)
A = np.asarray(Image.open(src + '/emblems.png').convert('RGBA')).astype(np.float32); W = A.shape[0]
pre = A.copy(); pre[..., :3] *= pre[..., 3:] / 255
data, w = [], W
for m in range(int(W).bit_length()):  # down to one pixel (see tools/styles/pack.py)
    k = np.maximum(pre[..., 3:], 1) / 255; q = pre.copy(); q[..., :3] = (q[..., :3] / k).clip(0, 255); a = q.round().astype(np.uint8)
    for _ in range(3):  # clear pixels take the color beside them, so soft edges don't go dark
        on = a[..., 3] > 0; on |= a[..., :3].any(-1); s = np.zeros((w, w, 3), np.uint16); c = np.zeros((w, w), np.uint16)
        for ax, d in ((0, 1), (0, -1), (1, 1), (1, -1)): r = np.roll(on, d, ax); s += np.roll(a[..., :3], d, ax).astype(np.uint16) * r[..., None]; c += r
        new = ~on & (c > 0); a[new, :3] = s[new] // c[new][:, None]
    c = np.pad(a, ((0, -w % 4), (0, -w % 4), (0, 0)), mode='edge'); data.append(etcpak.compress_bc3(np.ascontiguousarray(c).tobytes(), c.shape[1], c.shape[0])); w //= 2
    if not w: break
    pre = (pre[0::2, 0::2] + pre[1::2, 0::2] + pre[0::2, 1::2] + pre[1::2, 1::2]) / 4
off, o = [], 1172
for d in data: off.append(o); o += len(d)
with open(f'{dst}/Media/{name}.blp', 'wb') as f:
    f.write(b'BLP2' + struct.pack('<IBBBBII', 1, 2, 8, 7, 1, W, W) + struct.pack('<16I', *off, *[0] * (16 - len(data))) + struct.pack('<16I', *map(len, data), *[0] * (16 - len(data))) + b'\0' * 1024 + b''.join(data))
Image.frombytes('RGBA', (W, W), data[0], 'bcn', (3, 'DXT5')).save(src + '/page.png')
if name == 'Emblems': shutil.copy(src + '/Emblems.lua', dst + '/Emblems.lua')
