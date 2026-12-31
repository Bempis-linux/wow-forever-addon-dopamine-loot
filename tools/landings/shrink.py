"""Makes landings zip smaller without changing what they draw or when: python3 shrink.py <Landings folder> <id>...
1. The square cells of the pictures are put in a new order: the same place on screen, frame after frame, side by side.
2. squeeze.cpp picks, for each 4 x 4 block, one that zip has just seen when it looks the same: no value moves more than
   CAP of 255, in smooth places 2 or 3. What the player draws larger than it is stored (soft glows) stays exactly as it is.
3. The Lua data's compressed string is packed as tight as zlib allows (zopfli).
Run it once on freshly packed files (pack.py): every run moves the colors a little further. Needs g++, numpy, zopfli."""
import sys, os, re, math, struct, subprocess, tempfile, zlib
from concurrent.futures import ThreadPoolExecutor
import numpy as np, zopfli.zlib
WEIGHT, CAP = '30', '10'
ESC = {0: b'\\000', 10: b'\\n', 13: b'\\r', 26: b'\\026', 34: b'\\"', 92: b'\\\\'}
TAB = [ESC.get(i, bytes([i])) for i in range(256)]
UN = {b'n': b'\n', b'r': b'\r', b'"': b'"', b'\\': b'\\'}
unesc = lambda s: re.sub(rb'\\(\d{3}|.)', lambda m: bytes([int(m[1])]) if m[1].isdigit() else UN[m[1]], s, flags=re.S)
HEAD, ROW = 1172, 64  # a page is 2048 px wide: 64 cells of 32 px, each 8 x 8 blocks

def largest(ops, regs):  # how many mockup px one stored px of each sprite covers when it is drawn at its largest
    big = [0.] * len(regs); wh = [((r[5] << 8 | r[6]), (r[7] << 8 | r[8])) for r in regs.tolist()]; i = 0
    while i < len(ops):
        n = ops[i] << 8 | ops[i + 1]; i += 2
        for _ in range(n):
            if ops[i] == 255: i += 5; continue
            r = ops[i + 2] << 8 | ops[i + 3]
            if r < len(big):
                a, b, c, d = [(ops[k] << 8 | ops[k + 1]) - 32768 for k in range(i + 8, i + 16, 2)]
                big[r] = max(big[r], math.hypot(a, b) / 16 / wh[r][0], math.hypot(c, d) / 16 / wh[r][1])
            i += 20
    return big

def shrink(dir, id, tool, tmp):
    src = open(f'{dir}/{id}.lua', 'rb').read(); a = src.index(b'data="') + 6; b = src.rindex(b'"}')
    body = zlib.decompress(unesc(src[a:b])); L = body.split(b'\n', 5)
    pics, poff, (nr, no, nc) = [float(v) for v in L[1].split()], [int(v) for v in L[2].split()], [int(v) for v in L[4].split()]
    regs, cells = np.frombuffer(L[5][:nr], np.uint8).reshape(-1, 9), np.frombuffer(L[5][nr + no:], np.uint8).reshape(-1, 6).copy()
    assert len(cells) * 6 == nc; per = len(pics) // max(1, len(poff) - 1); use = {}
    for i in range(len(poff) - 1):
        unit, gx, gy = pics[i * per:i * per + 3]
        for e in cells[poff[i] // 6:poff[i + 1] // 6]:
            use.setdefault((int(e[0]), int(e[1]) << 8 | int(e[2])), (int(e[5]), round((int(e[4]) + gy) * unit), round((int(e[3]) + gx) * unit), i))
    own = sorted({p for p, _ in use}); assert not {int(r[0]) - 1 for r in regs} & set(own), id + ': a page holds both cells and whole pictures'
    pages = {}; n = 1
    while os.path.exists(f'{dir}/{id}{n}.blp'):
        d = open(f'{dir}/{id}{n}.blp', 'rb').read(); w, h = struct.unpack('<II', d[12:20]); assert w == 2048
        pages[n - 1] = (d[:HEAD], np.frombuffer(d[HEAD:], np.uint8).reshape(h // 4, 512, 16 if d[9] == 8 else 8)); n += 1
    at = lambda a, n: a[n // ROW * 8:n // ROW * 8 + 8, n % ROW * 8:n % ROW * 8 + 8]
    moved = {}
    # by kind: with alpha / without. The slots stay the ones in use, only what is in them changes
    for size in (8, 16):
        slots = sorted(q for q in use if pages[q[0]][1].shape[2] == size); new = {p: np.zeros_like(pages[p][1]) for p, _ in slots}
        for s, q in zip(slots, sorted(slots, key=lambda q: use[q])): at(new[s[0]], s[1])[:] = at(pages[q[0]][1], q[1]); moved[q] = s
        for p, v in new.items(): pages[p] = (pages[p][0], v)
    for e in cells: p, k = moved[int(e[0]), int(e[1]) << 8 | int(e[2])]; e[:3] = p, k >> 8, k & 255
    # how careful to be, block by block: soft cells are stored small and drawn larger, and so are the glow sprites
    care = {p: np.full(v.shape[:2], 2, np.uint8) for p, (_, v) in pages.items()}
    for q, u in use.items():
        if u[0]: at(care[moved[q][0]], moved[q][1])[:] = 1
    for r, big in enumerate(largest(L[5][nr:nr + no], regs)):
        if big > 1.6: _, xh, xl, yh, yl, wh, wl, hh, hl = regs[r].tolist(); x, y, w, h = xh << 8 | xl, yh << 8 | yl, wh << 8 | wl, hh << 8 | hl; care[int(regs[r][0]) - 1][max(0, y - 4) // 4:(y + h + 7) // 4, max(0, x - 4) // 4:(x + w + 7) // 4] = 0
    for p, v in care.items(): open(f'{tmp}/{id}{p + 1}.mask', 'wb').write(v.tobytes())
    body = b'\n'.join(L[:5]) + b'\n' + L[5][:nr + no] + cells.tobytes()
    for p, (head, v) in pages.items(): open(f'{tmp}/{id}{p + 1}.blp', 'wb').write(head + v.tobytes())
    return id, src[:a], body, src[b:], len(pages)

if __name__ == '__main__':
    dir, ids = sys.argv[1], sys.argv[2:]; here = os.path.dirname(os.path.abspath(__file__))
    with tempfile.TemporaryDirectory() as tmp, ThreadPoolExecutor(os.cpu_count()) as T:
        tool = tmp + '/squeeze'; subprocess.run(['g++', '-O3', '-march=native', '-ffast-math', '-w', here + '/squeeze.cpp', '-o', tool], check=True)
        done = [shrink(dir, id, tool, tmp) for id in ids]
        todo = sorted(((id, n) for id, _, _, _, k in done for n in range(1, k + 1)), key=lambda q: -os.path.getsize(f'{tmp}/{q[0]}{q[1]}.blp'))
        def one(q):
            f = f'{q[0]}{q[1]}.blp'
            return subprocess.run([tool, f'{tmp}/{f}', f'{dir}/{f}', WEIGHT, CAP, f'{tmp}/{f[:-4]}.mask'], check=True, capture_output=True, text=True).stdout.strip().split('/')[-1]
        for l in T.map(one, todo): print(l, flush=True)
        def lua(q):
            id, head, body, tail, _ = q; z = zopfli.zlib.compress(body, numiterations=1); assert zlib.decompress(z) == body
            open(f'{dir}/{id}.lua', 'wb').write(head + b''.join(TAB[c] for c in z) + tail)
        list(T.map(lua, done))
