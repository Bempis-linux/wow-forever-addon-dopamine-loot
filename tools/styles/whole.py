"""A landing at rest with a style round it, as the game puts them together (the item is a plain sword or card):
python3 whole.py out.jpg <seconds open> style:landing:rarity[:card] ...   Run from tools/landings, after shot.js has run once (it writes the letter widths)."""
import subprocess, json, sys, re, functools
import numpy as np
from PIL import Image, ImageDraw, ImageFont
A = '../../DopamineLoot'; Z = 1.3; W, H = 620, 560; OX, OY = 310, 230
NAME = {2: "Trapper's Shortsword", 3: 'Edge of the Quiet Vale', 4: 'Duskforged Greatsword', 5: 'Emberheart, Oath of Ash'}; COL = {2: (60, 220, 60), 3: (80, 150, 255), 4: (170, 90, 240), 5: (255, 140, 40)}
@functools.lru_cache(40)
def page(i, n):
    if n == 'Lines': return Image.open(A + '/Media/Lines.tga').convert('RGBA')
    return Image.open(f'/tmp/st/page-{n}.png' if i == '' else f'out/{i}/dec{n[len(i):]}.png').convert('RGBA')
def blit(P, im, tc, c, add, p, clip=None): # p: upper left, upper right, lower left
    iw, ih = im.size; l, r, t, b = tc[0] * iw, tc[1] * iw, tc[2] * ih, tc[3] * ih; p = [(x * Z + OX * Z, y * Z + OY * Z) for x, y in p]
    (x0, y0), (x1, y1), (x2, y2) = p; xs = [x0, x1, x2, x1 + x2 - x0]; ys = [y0, y1, y2, y1 + y2 - y0]; h, w = P.shape[:2]
    X0, Y0, X1, Y1 = int(max(0, min(xs))), int(max(0, min(ys))), int(min(w, max(xs) + 1)), int(min(h, max(ys) + 1))
    if clip: X0, Y0, X1, Y1 = max(X0, int((clip[0] + OX) * Z)), max(Y0, int((clip[1] + OY) * Z)), min(X1, int((clip[0] + clip[2] + OX) * Z)), min(Y1, int((clip[1] + clip[3] + OY) * Z))
    M = np.array([[x1 - x0, x2 - x0], [y1 - y0, y2 - y0]])
    if X1 <= X0 or Y1 <= Y0 or abs(np.linalg.det(M)) < 1e-6: return
    V = np.linalg.inv(M); yy, xx = np.mgrid[Y0:Y1, X0:X1]; dx, dy = xx + .5 - x0, yy + .5 - y0; u, v = V[0, 0] * dx + V[0, 1] * dy, V[1, 0] * dx + V[1, 1] * dy
    F = np.array([[(r - l), 0], [0, (b - t)]]) @ V; o = np.array([l, t]) + F @ np.array([X0 + .5 - x0, Y0 + .5 - y0])
    part = im.transform((X1 - X0, Y1 - Y0), Image.AFFINE, (F[0, 0], F[0, 1], o[0], F[1, 0], F[1, 1], o[1]), Image.BILINEAR)
    a = np.asarray(part).astype(float) / 255 * np.array(c) * ((u >= 0) & (u <= 1) & (v >= 0) & (v <= 1))[..., None]; S = P[Y0:Y1, X0:X1]
    if add: S += a[..., :3] * a[..., 3:]; np.minimum(S, 1, out=S)
    else: S[:] = S * (1 - a[..., 3:]) + a[..., :3] * a[..., 3:]
out, op, specs = sys.argv[1], float(sys.argv[2]), [s.split(':') for s in sys.argv[3:]]; L = []; cases = []
OVER = re.findall(r'(\w+) = true', re.search(r'LANDING_OVER = \{(.*?)\}', open(A + '/PopupStyles/Shared.lua').read())[1])
scale = {'story': 1.12}
for s in specs:
    i, q = s[1], int(s[2]); d = open(f'{A}/Landings/{i}.lua', 'rb').read(); name = int((re.search(rb'name=(\d+)', d) or [0, 0])[1]); at = int(re.search(rb'itemAt=(\d+)', d)[1])
    r = json.loads(subprocess.run(['lua5.1', 'sim.lua', A, i, str(round((name or at + 15) / 60 + 3, 2))], capture_output=True).stdout)[0]; L.append(r); k = scale.get(s[0], 1); x, y, h = r['item'][0] * k, -r['item'][1] * k, r['item'][2] * k; card = len(s) > 3; h2 = h * .6 if card else h
    st = '{8.3,"DPS",49.6,head=true},{14,"Strength",19},{11,"Stamina",25},{-6,"Agility",13}'
    cases.append(f'{{style="{s[0]}",o={{q={q},id="{i}",foot={y + h / 2},tall={h2},half={h2 / 2 if card else h * .13},h={h},slim={str(not card).lower()},wide=false,model={str(not card).lower()}}},n=3,open={op},shut=0,g={{name="{NAME[q]}",type="Two-Hand Sword",num=57.9,numS="57.9",unit="dps",dir=1,stats={{{st}}}}}}}')
src = open('/tmp/shot-cases.lua').read(); open('/tmp/whole-cases.lua', 'w').write('local c={' + ',\n'.join(cases) + '}\n' + src[src.index('return {cases'):])
D = json.loads(subprocess.run(['lua5.1', 'tools/styles/shot.lua', '/tmp/whole-cases.lua'], cwd='../..', capture_output=True, text=True).stdout); tiles = []
for s, r, S in zip(specs, L, D):
    i, q = s[1], int(s[2]); P = np.ones((int(H * Z), int(W * Z), 3)) * np.array([.2, .23, .26]); k = scale.get(s[0], 1)
    dx = S.pop()['dx']
    def land(front):
        for o in r['q']:
            if o[2] == front: blit(P, page(i, o[0]), o[3:7], o[15:19], o[1], [(o[j] * k + dx, -o[j + 1] * k) for j in (7, 9, 11)])
    def style(front):
        for o in S:
            if o['front'] != front: continue
            if 's' not in o: p = o['p']; blit(P, page('', o['file']), o['tc'], o['c'], o['add'], [(p[0], p[1]), (p[2], p[3]), (p[4], p[5])], o['clip']); continue
            im = Image.fromarray((P * 255).astype('uint8')); f = ImageFont.truetype('/usr/share/fonts/opentype/inter/Inter-Medium.otf' if o['font'] == 'F' else 'LiberationSerif-Regular.ttf', max(4, o['px'] * Z)); t = Image.new('L', im.size); xy = ((o['x'] + OX) * Z, (o['y'] + OY) * Z); an = {'LEFT': 'lm', 'RIGHT': 'rm', 'CENTER': 'mm'}[o['at']]
            if o['line']: ImageDraw.Draw(t).text(xy, o['s'], 255, f, an, stroke_width=1); im.paste((0, 0, 0), mask=t.point(lambda v: int(v * o['c'][3]))); t = Image.new('L', im.size)
            ImageDraw.Draw(t).text(xy, o['s'], 255, f, an); im.paste(tuple(int(c * 255) for c in o['c'][:3]), mask=t.point(lambda v: int(v * o['c'][3]))); P[:] = np.asarray(im).astype(float) / 255
    if q >= 4 and i not in OVER: land(0); style(False)
    else: style(False); land(0)
    x, y, h = r['item'][0] * k + dx, -r['item'][1] * k, r['item'][2] * k; im = Image.fromarray((P * 255).astype('uint8')); d = ImageDraw.Draw(im); X, B, T = (x + OX) * Z, (y + h / 2 + OY) * Z, (y - h / 2 + OY) * Z; w = h * .03 * Z
    if len(s) > 3: d.rectangle((X - h * .3 * Z, B - h * .6 * Z, X + h * .3 * Z, B), (60, 50, 40), COL[q], 3)
    else: d.polygon([(X - w, T + (B - T) * .3), (X + w, T + (B - T) * .3), (X + w, B - 3 * w), (X, B), (X - w, B - 3 * w)], (215, 220, 230)); d.rectangle((X - h * .13 * Z, T + (B - T) * .26, X + h * .13 * Z, T + (B - T) * .3), COL[q]); d.rectangle((X - w * .6, T, X + w * .6, T + (B - T) * .26), (90, 60, 40))
    P[:] = np.asarray(im).astype(float) / 255; land(1); style(True); im = Image.fromarray((P * 255).astype('uint8')); ImageDraw.Draw(im).text((6, 6), ' '.join(s), 'yellow'); tiles.append(im)
C = 4; w, h = tiles[0].size; sh = Image.new('RGB', (w * C, h * -(-len(tiles) // C)))
for n, t in enumerate(tiles): sh.paste(t, (n % C * w, n // C * h))
sh.thumbnail((2400, 9999)); sh.save(out, quality=90)
