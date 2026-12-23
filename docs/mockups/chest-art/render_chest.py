import sys; which = sys.argv[-1]
from chest import *
cfg = dict(burst=((.17, .06, 80, 0), [0, 5, 11, 20, 32, 45, 58, 70, 81, 91, 100, 107, 113]), hoard=((.31, .2, 190, 1), [0, 14, 32, 52, 70, 86, 99, 108, 114]))[which]
s, base, lid, mt = build(cfg[0]); L = rig(px=440, scale=1.72, look=(0, .06, .47)); s.cycles.samples = 18; os.makedirs(which, exist_ok=True)
inner = [light('POINT', (x, .02, .42 if which == 'burst' else .56), 5, (1, 1, 1), .09) for x in (-.24, .06, .27)]
objs = OBJ(); M = [o for o in objs if o.data.materials and o.data.materials[0] == mt]; W = [o for o in objs if o not in M]
for i, a in enumerate(cfg[1]):
    lid.rotation_euler = (-math.radians(a), 0, 0)
    for l in inner: l.hide_render = True
    for l in L: l.hide_render = False
    world((.55, .6, .75), .3)
    layers(objs, W); shoot(f'/tmp/art/{which}/w{i:02d}.png'); layers(objs, M); shoot(f'/tmp/art/{which}/m{i:02d}.png')
    for l in inner: l.hide_render = False
    for l in L: l.hide_render = True
    world((0, 0, 0), 0); layers(objs, objs); shoot(f'/tmp/art/{which}/l{i:02d}.png')
