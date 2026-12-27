"""Turns a baked landing (data.json + pg*.png) into game files: BLP texture pages and one Lua data file."""
import sys, json, base64, struct, os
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

ESC = {0: b'\\000', 10: b'\\n', 13: b'\\r', 26: b'\\026', 34: b'\\"', 92: b'\\\\'}
TAB = [ESC.get(i, bytes([i])) for i in range(256)]
lua = lambda b64: b'"' + b''.join(TAB[c] for c in base64.b64decode(b64)) + b'"'
num = lambda v: ('%.3f' % v).rstrip('0').rstrip('.') if isinstance(v, float) else str(v)
flat = lambda L: '{' + ','.join(num(v) for v in L) + '}'
items = []; first = None
for f, it in enumerate(D['items']):
    if it:
        if first is None: first = f + 1
        items.append(it)
gap = [f for f in range(first - 1, D['frames']) if not D['items'][f]] if first else []
assert not gap, 'the item goes away and comes back: %s' % gap[:5]
out = open(f'{dst}/{ID}.lua', 'wb'); w = lambda s: out.write(s.encode())
w(f'-- Made by tools/landings (don\'t edit): the landing {ID}, recorded from its locked mockup\nlocal _, ns = ...\nns.LANDINGS = ns.LANDINGS or {{}}\nns.LANDINGS.{ID} = {{\n')
w(f"frames={D['frames']},itemAt={first or 0},name={(D['ev'].get('fuse') or D['ev'].get('name') or [0])[0]},cell={D['cell']},pages={flat(pages)},nSprites={D['nS']},\n")
w('sprites=' + flat([v if k else v + 1 for r in D['regs'] for k, v in enumerate(r)]) + ',\n')
w('off=' + flat(D['off']) + ',\npics=' + flat([v for p in D['pics'] for v in p]) + ',\npicOff=' + flat(D['poff']) + ',\n')
w('items=' + flat([float(v or 0) for it in items for v in it]) + ',\nops=')
out.write(lua(D['ops'])); w(',\ncells='); out.write(lua(D['cells'])); w('}\n'); out.close()
print(ID, 'textures MB %.1f' % (total / 1048576), 'lua KB', os.path.getsize(f'{dst}/{ID}.lua') // 1024)
