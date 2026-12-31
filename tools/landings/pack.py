"""Turns a baked landing (data.json + pg*.png) into game files: BLP texture pages and one Lua data file."""
import sys, json, base64, struct, os, zlib
import numpy as np, etcpak
from PIL import Image
src, dst = sys.argv[1], sys.argv[2]
D = json.load(open(src + '/data.json')); ID = D['id']; os.makedirs(dst, exist_ok=True)

def blp(path, comp, w, h, dxt5):
    head = b'BLP2' + struct.pack('<IBBBBII', 1, 2, 8 if dxt5 else 0, 7 if dxt5 else 0, 0, w, h)
    head += struct.pack('<16I', 1172, *[0] * 15) + struct.pack('<16I', len(comp), *[0] * 15) + b'\0' * 1024
    open(path, 'wb').write(head + comp)

def dilate(a):  # clear pixels take the colour beside them, so soft edges don't go dark
    rgb = a[..., :3].astype(np.uint16); m = (a[..., 3] > 2)
    for _ in range(3):
        s = np.zeros_like(rgb); n = np.zeros(m.shape, np.uint16)
        for ax, d in ((0, 1), (0, -1), (1, 1), (1, -1)):
            r = np.roll(m, d, ax); s += np.roll(rgb, d, ax) * r[..., None]; n += r
        new = ~m & (n > 0); rgb[new] = s[new] // n[new][:, None]; m = m | new
    out = a.copy(); out[..., :3] = rgb; return out

def pow2(v):
    p = 64
    while p < v: p *= 2
    return p

pages = []; total = 0
for i, (kind, used) in enumerate(D['pages']):
    h = pow2(used); a = np.array(Image.open(f'{src}/pg{i}.png').convert('RGBA').crop((0, 0, 2048, h))); five = kind in ('spr', 'over')
    if five: a = dilate(a)
    raw = np.ascontiguousarray(a).tobytes(); comp = (etcpak.compress_bc3 if five else etcpak.compress_bc1_dither if kind == 'solid' else etcpak.compress_bc1)(raw, 2048, h)
    blp(f'{dst}/{ID}{i + 1}.blp', comp, 2048, h, five); pages.append(h); total += len(comp)
    if len(sys.argv) > 3:  # what the game will see, for the comparison
        im = np.array(Image.frombytes('RGBA', (2048, h), comp, 'bcn', (3, 'DXT5') if five else (1, 'DXT1')))
        if not five: im[..., 3] = 255
        Image.fromarray(im).save(f'{src}/dec{i + 1}.png', compress_level=1)

n = len(pages) + 1  # (pages an earlier, bigger recording left)
while os.path.exists(f'{dst}/{ID}{n}.blp'): os.remove(f'{dst}/{ID}{n}.blp'); n += 1

ESC = {0: b'\\000', 1: b'\\001', 10: b'\\n', 13: b'\\r', 26: b'\\026', 34: b'\\"', 92: b'\\\\'}
TAB = [ESC.get(i, bytes([i])) for i in range(256)]
num = lambda v: ('%.3f' % v).rstrip('0').rstrip('.') if isinstance(v, float) else str(v)
flat = lambda L: '{' + ','.join(num(v) for v in L) + '}'
items = []; first = None
for f, it in enumerate(D['items']):
    if not it and first is None: continue
    if first is None: first = f + 1
    if not it:  # gone for a moment: a single frame is a hiccup of the recording, longer means out of sight
        it = list(items[-1]) if f + 1 < D['frames'] and D['items'][f + 1] and D['items'][f - 1] else items[-1][:6] + [0, 0] + items[-1][8:]
    items.append(it)
# everything big travels in one compressed string (zlib): number lists as text, one per line, then the raw bytes.
# Landing.lua unpacks it when the landing is about to play, so the ones that don't play take little memory
line = lambda L: ' '.join(num(v) for v in L).encode() + b'\n'
ops, cells = base64.b64decode(D['ops']), base64.b64decode(D['cells'])
regs = b''.join(struct.pack('>BHHHH', r[0] + 1, *r[1:]) for r in D['regs'])
body = line(D['off']) + line([v for p in D['pics'] for v in p]) + line(D['poff']) + line([float(v or 0) for it in items for v in it])
body += line([len(regs), len(ops), len(cells)]) + regs + ops + cells
data = zlib.compress(body, 9)
out = open(f'{dst}/{ID}.lua', 'wb'); w = lambda s: out.write(s.encode())
w(f'-- Made by tools/landings (don\'t edit): the landing {ID}, recorded from its locked mockup\nlocal _, ns = ...\nns.LANDINGS = ns.LANDINGS or {{}}\nns.LANDINGS.{ID} = {{\n')
w(f"frames={D['frames']},itemAt={first or 0},name={(D['ev'].get('fuse') or D['ev'].get('name') or [0])[0]},cell={D['cell']},pages={flat(pages)},nSprites={D['nS']},slots={{{flat(D['slots'][0])},{flat(D['slots'][1])}}},\ndata=")
out.write(b'"' + b''.join(TAB[c] for c in data) + b'"}\n'); out.close()
print(ID, 'textures MB %.1f' % (total / 1048576), 'lua KB', os.path.getsize(f'{dst}/{ID}.lua') // 1024, 'unpacked KB', len(body) // 1024)
