from lib import *
s = reset(); os.makedirs('/tmp/art/coin', exist_ok=True)
def make(kind):
    s = reset(); s.cycles.samples = 24; g = gold('g') if kind == 'gain' else metal('c', '#c0603f', '#96432a', '#ffc3a2', .32); fld = metal('f', *(('#6b4513', '#4a2d0a', '#d9a648') if kind == 'gain' else ('#5e2616', '#411709', '#d07a58')), .5); r = link(D.objects.new('r', None)); o = link(D.objects.new('coin', coinmesh(g, 1.0, .19)), r)
    for z in (1,): bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=.755, depth=.02, location=(0, 0, z * .062)); k = bpy.context.object; k.data.materials.append(fld); k.parent = r
    # beads round the rim, and a crown of points on the back
    for i in range(28): a = i / 28 * math.tau; [rivet((.865 * math.cos(a), .865 * math.sin(a), z * .095), .034, g, r, (0, 0, z)) for z in (-1, 1)]
    pts = []; 
    for i in range(10): a = i / 10 * math.tau + math.pi / 2; q = .5 if i % 2 == 0 else .21; pts.append((q * math.cos(a), q * math.sin(a)))
    n = 10; mesh('star', [(x, y, -.055) for x, y in pts] + [(x * .82, y * .82, -.115) for x, y in pts], [tuple(range(n, 2 * n))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)], g, r, .01)
    camera((0, 0, 8), (0, 0, 0), 150, 150, scale=2.24); light('AREA', (-2.4, 2.6, 3.4), 330, (1, .93, .8), 2); light('AREA', (3, -2, 2.5), 90, (.75, .84, 1), 2); light('AREA', (0, 5, .6), 160, (1, .9, .7), 2); world((.7, .72, .8), .45)
    for i in range(24): r.rotation_euler = (math.tau * i / 24, 0, 0); r.rotation_mode = 'XYZ'; shoot(f'/tmp/art/coin/{kind}{i:02d}.png')
make('gain'); make('loss')
