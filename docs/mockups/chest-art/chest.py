from lib import *
def build(gold_level):
    random.seed(4); s = reset(); W, DP, H = 1.0, .62, .40; LR = .235   # lid rise
    wd = wood('wood', '#2f190d', '#7b4722', '#a86a35', 0); wv = wood('woodv', '#2a160c', '#6d3e1e', '#97602f', 2); mt = metal('metal'); gl = gold(); dk = flat('dark', '#1c0f08'); out = {}
    base = link(D.objects.new('base', None)); lid = link(D.objects.new('lid', None)); lid.location = (0, DP / 2, H)
    tp = .93   # the body narrows to its foot
    # walls: three planks each, on a sloping face
    PH = H / 3
    for i in range(3):
        z = (i + .5) * PH; k = lambda zz: tp + (1 - tp) * zz / H; w0, w1 = k(z - PH / 2), k(z + PH / 2); g = .006
        for sd in (-1, 1):
            j = random.uniform(-.004, .004); yb, yt = sd * DP / 2 * w0 + j, sd * DP / 2 * w1 + j; t = .05 * -sd; x0, x1 = W / 2 * w0, W / 2 * w1; z0, z1 = z - PH / 2 + g, z + PH / 2 - g
            mesh('pl', [(-x0, yb, z0), (x0, yb, z0), (x0, yb + t, z0), (-x0, yb + t, z0), (-x1, yt, z1), (x1, yt, z1), (x1, yt + t, z1), (-x1, yt + t, z1)], [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], wd, base, .012)
            xb, xt = sd * (W / 2 * w0 - .004), sd * (W / 2 * w1 - .004); y0, y1 = DP / 2 * w0 - .03, DP / 2 * w1 - .03; t = .05 * -sd
            mesh('pe', [(xb, -y0, z0), (xb, y0, z0), (xb + t, y0, z0), (xb + t, -y0, z0), (xt, -y1, z1), (xt, y1, z1), (xt + t, y1, z1), (xt + t, -y1, z1)], [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], wd, base, .012)
    box('floor', (0, 0, .03), (W * .9, DP * .9, .05), dk, base)
    # feet, base rail and top rail in metal
    def rail(z, h, k, t=.028):
        x, y = W / 2 * k + t * .6, DP / 2 * k + t * .6
        for sd in (-1, 1): box('rail', (0, sd * (y - t / 2), z), (x * 2, t, h), mt, base, .008); box('rail', (sd * (x - t / 2), 0, z), (t, y * 2 - .01, h), mt, base, .008)
    rail(.035, .062, tp + .012); rail(H - .026, .05, 1.0)
    for sx in (-1, 1):
        for sy in (-1, 1):   # corner straps, chunky
            v = []; 
            for (z, k) in ((0, tp), (H, 1)):
                X, Y = sx * (W / 2 * k + .02), sy * (DP / 2 * k + .02); a = .095
                v += [(X, Y, z), (X - sx * a, Y, z), (X - sx * a, Y - sy * .03, z), (X - sx * .03, Y - sy * .03, z), (X - sx * .03, Y - sy * a, z), (X, Y - sy * a, z)]
            f = [tuple(range(5, -1, -1)), tuple(range(6, 12))] + [(i, (i + 1) % 6, (i + 1) % 6 + 6, i + 6) for i in range(6)]; mesh('cor', v, f, mt, base, .008)
            for z in (.12, .29): k = tp + (1 - tp) * z / H; rivet((sx * (W / 2 * k - .03), sy * (DP / 2 * k + .021), z), .017, mt, base, (0, sy, 0)); rivet((sx * (W / 2 * k + .021), sy * (DP / 2 * k - .035), z), .017, mt, base, (sx, 0, 0))
    # lid: planks bent over a rise, straps over them, end caps
    n = 7; rx, yc = DP / 2, -DP / 2
    def arc(a, r=0): return (yc - math.cos(a) * (rx + r), .055 + math.sin(a) * (LR + r))
    for i in range(n):
        a0, a1 = math.pi * i / n + .012, math.pi * (i + 1) / n - .012; (ya, za), (yb, zb), (yc2, zc), (yd, zd) = arc(a0), arc(a1), arc(a1, -.045), arc(a0, -.045); x = W / 2 - .01
        mesh('lp', [(-x, ya, za), (x, ya, za), (x, yb, zb), (-x, yb, zb), (-x, yd, zd), (x, yd, zd), (x, yc2, zc), (-x, yc2, zc)], [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (3, 2, 6, 7), (0, 3, 7, 4), (1, 5, 6, 2)], wd, lid, .011)
    def strap(x, w, r0, r1, m, a0=0, a1=math.pi, seg=22):
        v = []; f = []
        for i in range(seg + 1):
            a = a0 + (a1 - a0) * i / seg
            for (dx, r) in ((-w / 2, r1), (w / 2, r1), (w / 2, r0), (-w / 2, r0)): y, z = arc(a, r); v.append((x + dx, y, z))
        for i in range(seg):
            for j in range(4): a, b = i * 4 + j, i * 4 + (j + 1) % 4; f.append((a, b, b + 4, a + 4))
        f += [(3, 2, 1, 0), tuple(seg * 4 + j for j in range(4))]; return mesh('st', v, f, m, lid, .007)
    for sx in (-1, 1):
        strap(sx * (W / 2 - .035), .1, -.03, .026, mt)
        for a in (.35, 1.0, math.pi / 2, 2.14, 2.79): y, z = arc(a, .026); rivet((sx * (W / 2 - .035), y, z), .017, mt, lid, (0, -math.cos(a), math.sin(a)))
        # end wall of the lid
        v = [(sx * (W / 2 - .03), *arc(math.pi * i / 18, -.012)) for i in range(19)]; v += [(sx * (W / 2 - .07), y, z) for (_, y, z) in v]; mesh('le', v, [tuple(range(19)), tuple(range(37, 18, -1))] + [(i, i + 1, i + 20, i + 19) for i in range(18)] + [(18, 0, 19, 37)], wv, lid, .004, smooth=False)
    y, x = DP / 2 + .02, W / 2 + .02
    for (c, sz) in (((0, yc - y + .014, .03), (x * 2, .03, .06)), ((0, yc + y - .014, .03), (x * 2, .03, .06)), ((-x + .014, yc, .03), (.03, y * 2 - .02, .06)), ((x - .014, yc, .03), (.03, y * 2 - .02, .06))): box('lr', c, sz, mt, lid, .009)
    # lock plate on the body, hasp on the lid
    v = [(-.1, 0), (.1, 0), (.1, -.1), (.055, -.175), (0, -.2), (-.055, -.175), (-.1, -.1)]; Y = -DP / 2 - .02; o = mesh('lock', [(a, Y - .034, H - .035 + b) for a, b in v] + [(a, Y + .02, H - .035 + b) for a, b in v], [tuple(range(7)), tuple(range(13, 6, -1))] + [(i, (i + 1) % 7, (i + 1) % 7 + 7, i + 7) for i in range(7)], mt, base, .012)
    bpy.ops.mesh.primitive_cylinder_add(radius=.021, depth=.012, location=(0, Y - .036, H - .115), rotation=(math.pi / 2, 0, 0)); o = bpy.context.object; o.data.materials.append(dk); o.parent = base; box('kh', (0, Y - .036, H - .15), (.018, .012, .05), dk, base, .002)
    box('hasp', (0, yc - DP / 2 - .036, .015), (.09, .036, .13), mt, lid, .014); rivet((0, yc - DP / 2 - .056, .045), .017, mt, lid)
    # ring handle on each end
    for sx in (-1, 1):
        bpy.ops.mesh.primitive_torus_add(major_radius=.062, minor_radius=.012, location=(sx * (W / 2 + .018), 0, .2), rotation=(0, math.pi / 2 + sx * .12, 0)); o = bpy.context.object; o.data.materials.append(mt); o.parent = base; [setattr(p, 'use_smooth', True) for p in o.data.polygons]
        box('hp', (sx * (W / 2 + .008), 0, .265), (.03, .06, .04), mt, base, .008)
    # the gold inside
    cm = coinmesh(gl); hz = lambda x, y: gold_level[0] + gold_level[1] * max(0, 1 - (x / .46) ** 2) * max(0, 1 - (y / .27) ** 2)
    if gold_level[2]:
        S = 14; v = []; f = []
        for i in range(S + 1):
            for j in range(S + 1): x, y = (i / S - .5) * .88, (j / S - .5) * .5; v.append((x, y, hz(x, y) - .03))
        f = [(i * (S + 1) + j, (i + 1) * (S + 1) + j, (i + 1) * (S + 1) + j + 1, i * (S + 1) + j + 1) for i in range(S) for j in range(S)]; mesh('heap', v, f, gl, base)
    for i in range(gold_level[2]):
        x, y = random.uniform(-.43, .43), random.uniform(-.235, .235); r = random.uniform(.105, .135); o = link(D.objects.new('c', cm), base); o.location = (x, y, hz(x, y) + random.uniform(-.018, .012)); o.scale = (r,) * 3; sx = -2 * x / .21 * gold_level[1]; o.rotation_euler = (random.gauss(0, .33) + y * gold_level[1] * -6, random.gauss(0, .3) + x * gold_level[1] * 3, random.uniform(0, 6))
    if gold_level[3]:   # a few things that aren't coins
        for (x, y, r, c) in ((-.2, -.1, .052, '#b3202c'), (.24, -.13, .044, '#1f7ed0'), (.05, .1, .05, '#1fa35a')):
            m = flat('gem' + c, c, .08); bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=r); o = bpy.context.object; o.data.materials.append(m); o.parent = base; o.location = (x, y, hz(x, y) + .035); o.rotation_euler = (.4, .7, .2)
        bpy.ops.mesh.primitive_torus_add(major_radius=.105, minor_radius=.02, location=(-.02, -.02, hz(0, 0) + .045), rotation=(1.0, .25, .3)); o = bpy.context.object; o.data.materials.append(gl); o.parent = base; [setattr(p, 'use_smooth', True) for p in o.data.polygons]
    box('back', (0, yc, .06), (.9, .02, .01), dk, lid)
    return s, base, lid, mt
OBJ = lambda: [o for o in bpy.context.scene.objects if o.type == 'MESH']
def rig(yaw=-24, elev=24, px=480, scale=1.62, look=(0, 0, .36)):
    a, e = math.radians(yaw), math.radians(elev); d = 6; loc = (look[0] + d * math.sin(a) * math.cos(e), look[1] - d * math.cos(a) * math.cos(e), look[2] + d * math.sin(e)); camera(loc, look, px, px, lens=36 * d / scale)
    return [light('AREA', (-2.2, -2.6, 3.4), 190, (1, .9, .76), 1.6), light('AREA', (2.8, .8, 1.8), 85, (.62, .76, 1), 1.4), light('AREA', (1.2, -3.4, .7), 26, (1, .86, .7), 2.5)]
