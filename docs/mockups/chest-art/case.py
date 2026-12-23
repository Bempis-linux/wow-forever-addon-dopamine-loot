# the velvet case seen from above, and its drawer. Sizes in hundredths of a popup pixel
import sys
from lib import *
def rr(w, h, r, n=7):
    p = []
    for (cx, cy, a0) in ((w / 2 - r, h / 2 - r, 0), (-w / 2 + r, h / 2 - r, 90), (-w / 2 + r, -h / 2 + r, 180), (w / 2 - r, -h / 2 + r, 270)):
        for i in range(n + 1): a = math.radians(a0 + 90 * i / n); p.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return p
def ring(name, w, h, r, prof, m, parent=None, bevel=0, fill=None):   # prof: (inset, z) steps, outside to inside
    v = []; f = []; n = 0
    for (q, z) in prof: P = rr(w - 2 * q, h - 2 * q, max(.012, r - q)); n = len(P); v += [(x, y, z) for x, y in P]
    for k in range(len(prof) - 1):
        for i in range(n): f.append((k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i))
    if fill: f.append(tuple((len(prof) - 1) * n + i for i in range(n)))
    return mesh(name, v, f, m, parent, bevel)
def pillow(w, h, z, up, m, parent=None, tuft=0):
    A = 34 if not tuft else 90; B = max(12, int(A * h / w)); v = []; f = []; nx = max(2, round(w / .3)); ny = max(2, round(h / .3))
    for j in range(B + 1):
        for i in range(A + 1): x, y = i / A * 2 - 1, j / B * 2 - 1; k = (1 - abs(x) ** 5) * (1 - abs(y) ** (5 * h / w if h > w else 5)); v.append((x * w / 2, y * h / 2, z + up * max(0, k) ** .7 + (up * tuft * (abs(math.sin(math.pi * ((x * nx + y * ny) / 2))) ** .55 * abs(math.sin(math.pi * ((x * nx - y * ny) / 2))) ** .55 - .6) * min(1, k * 1.6) if tuft else .004 * math.sin(x * 5 + y * 7) * k)))
    f = [(j * (A + 1) + i, j * (A + 1) + i + 1, (j + 1) * (A + 1) + i + 1, (j + 1) * (A + 1) + i) for j in range(B) for i in range(A)]; return mesh('pil', v, f, m, parent)
TILT = 24
def cam(cx, cy, w, h):   # orthographic, leaning back a little so front walls show; 1 unit = 100 popup px, 3 px of picture per popup px
    a = math.radians(TILT); d = 8; camera((cx, cy - d * math.sin(a), d * math.cos(a)), (cx, cy, 0), int(w * 300), int(h * 300), scale=max(w, h))
def lights(): return [light('AREA', (-2.4, 2.0, 3.6), 210, (1, .93, .82), 1.3), light('AREA', (2.6, -1.6, 2.4), 45, (.7, .8, 1), 2)]
def mats(): return dict(w=wood('case', '#241007', '#643016', '#a05a2c', 1, '#c98a55', .9), wx=wood('casex', '#241007', '#643016', '#a05a2c', 0, '#c98a55', .9), v=velvet('velvet', '#3c3c3c', '#c9c9c9'), g=metal('brass', '#b98a3e', '#8a6126', '#ffe6a6', .32))
def corner(w, h, z0, z1, m, parent, a=.17, t=.016):
    for sx in (-1, 1):
        for sy in (-1, 1):
            X, Y = sx * (w / 2 + t), sy * (h / 2 + t); r = .05; pts = [(X - sx * a, Y), (X - sx * r, Y), (X - sx * r * .3, Y - sy * r * .3), (X, Y - sy * r), (X, Y - sy * a), (X - sx * .075, Y - sy * a * .86), (X - sx * .075, Y - sy * .09), (X - sx * .09, Y - sy * .075), (X - sx * a * .86, Y - sy * .075)]; n = len(pts); mesh('cc', [(x, y, z0) for x, y in pts] + [(x, y, z1) for x, y in pts], [tuple(range(n)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)], m, parent, .008); rivet((X - sx * .045, Y - sy * .045, z1), .016, m, parent, (0, 0, 1))
def case(w, h):
    s = reset(); m = mats(); s.cycles.samples = 28; Z = .3
    ring('body', w, h, .05, [(0, 0), (0, Z), (.012, Z + .012), (.062, Z + .012), (.074, Z)], m['w'], None, .006); ring('lipv', w - .14, h - .14, .035, [(0, Z + .004), (.014, Z + .012), (.03, Z - .004), (.05, .09)], m['v']); pillow(w - .23, h - .23, .05, .11, m['v'])
    corner(w, h, Z - .13, Z + .022, m['g'], None)
    # the lid, lying open to the left on its hinges
    lid = link(D.objects.new('lid', None)); lid.location = (-w / 2 - .01, 0, Z); lid.rotation_euler = (0, math.radians(-112), 0); b = ring('lidb', w, h, .05, [(0, 0), (0, .1), (.02, .12)], m['w'], lid, .006, True); r = ring('lidr', w, h, .05, [(0, 0), (.012, -.012), (.055, -.012), (.066, 0)], m['w'], lid); p = pillow(w - .13, h - .13, -.004, -.07, m['v'], lid, 1.0)
    for o in (b, r, p): o.location = (w / 2, 0, 0)
    for y in (-h * .3, h * .3): bpy.ops.mesh.primitive_cylinder_add(radius=.026, depth=.15, location=(-w / 2 - .012, y, Z + .008), rotation=(math.pi / 2, 0, 0)); o = bpy.context.object; o.data.materials.append(m['g'])
    # the drawer's front in the right wall
    box('slot', (w / 2 - .004, 0, .13), (.03, min(h - .4, 1.1), .17), m['w'], None, .008); rivet((w / 2 + .012, 0, .14), .036, m['g'], None, (1, 0, 0))
    lights(); return s, m
def drawer(w, h):
    s = reset(); m = mats(); s.cycles.samples = 28; Z = .15
    ring('tray', w, h, .02, [(0, 0), (0, Z), (.006, Z + .006), (.034, Z + .006), (.04, Z)], m['wx'], None, .004); ring('lipv', w - .08, h - .08, .015, [(0, Z), (.006, Z), (.03, .035)], m['v']); pillow(w - .13, h - .13, .03, .02, m['v'])
    box('front', (w / 2 + .02, 0, .085), (.055, h + .07, .2), m['w'], None, .014); bpy.ops.mesh.primitive_torus_add(major_radius=.06, minor_radius=.015, location=(w / 2 + .09, 0, .08), rotation=(0, .35, 0)); o = bpy.context.object; o.data.materials.append(m['g']); [setattr(p, 'use_smooth', True) for p in o.data.polygons]; box('pl', (w / 2 + .05, 0, .09), (.02, .16, .1), m['g'], None, .01)
    lights(); return s, m
def both(m, name):
    objs = [o for o in bpy.context.scene.objects if o.type == 'MESH']; V = [o for o in objs if o.data.materials and o.data.materials[0] == m['v']]; world((.6, .66, .8), .32)
    layers(objs, [o for o in objs if o not in V]); shoot(f'/tmp/art/case/{name}_w.png'); layers(objs, V); shoot(f'/tmp/art/case/{name}_v.png')
CASES = {}
for k, dims in dict(sw=[(56, 100), (64, 130), (84, 176), (92, 197)], ic=[(74, 82), (78, 84), (90, 90), (100, 100)], sh=[(74, 82), (90, 86), (116, 116), (128, 130)]).items():
    for q, (a, b) in zip((2, 3, 4, 5), dims): CASES[k + str(q)] = ((a + 24) / 100, (b + 4) / 91 + .22)
if __name__ == '__main__':
    import json; os.makedirs('/tmp/art/case', exist_ok=True); meta = {}; only = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else None
    for n, (w, h) in CASES.items():
        if only and n not in only: continue
        L, R = w / 2 + .375 * w + .2, w / 2 + .1; T, B = .457 * h + (.3 + .93 * w) * .407 + .1, .457 * h + .1; s, m = case(w, h); W, H = L + R, T + B; cam((R - L) / 2, (T - B) / 2 / .9135, W, H); both(m, n); meta[n] = [round(x * 100, 2) for x in (L, T, W, H, w, h)]
    for r in (2, 3, 4, 5):
        if only and 'd%d' % r not in only: continue
        w, h = 1.5, (21.5 * r + 9) / 91.35 + .1; L, R, T, B = w / 2 + .05, w / 2 + .22, .457 * h + .16, .457 * h + .12; s, m = drawer(w, h); cam((R - L) / 2, (T - B) / 2 / .9135, L + R, T + B); both(m, 'd%d' % r); meta['d%d' % r] = [round(x * 100, 2) for x in (L, T, L + R, T + B, w, h)]
    for n, (w, h, Z) in dict(st=(2.36, .46, .12), sl=(2.14, .60, .08)).items():   # the folded strip and the tray under it
        if only and n not in only: continue
        s = reset(); m = mats(); s.cycles.samples = 28; ring('tray', w, h, .045, [(0, 0), (0, Z), (.01, Z + .01), (.036, Z + .01), (.046, Z)], m['wx'], None, .005); ring('lipv', w - .09, h - .09, .02, [(0, Z), (.006, Z), (.03, .03)], m['v']); pillow(w - .14, h - .14, .025, .02, m['v'])
        if n == 'st': corner(w, h, .02, Z + .018, m['g'], None, .11, .008)
        lights(); L, R, T, B = w / 2 + .06, w / 2 + .06, .457 * h + .12, .457 * h + .08; cam(0, (T - B) / 2 / .9135, L + R, T + B); both(m, n); meta[n] = [round(x * 100, 2) for x in (L, T, L + R, T + B, w, h)]
    if not only: json.dump(meta, open('/tmp/art/case/meta.json', 'w'))
