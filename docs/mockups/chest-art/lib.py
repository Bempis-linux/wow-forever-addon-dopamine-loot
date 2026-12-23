# shared pieces for the chest renders: materials, planks, straps, coins, camera, layers
import bpy, math, random, os, sys
from mathutils import Vector, Matrix
D = bpy.data
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene
    import addon_utils
    try: addon_utils.enable('cycles')
    except Exception: pass
    s.render.engine = 'CYCLES'; s.cycles.device = 'CPU'; s.cycles.samples = 48; s.cycles.use_denoising = True; s.render.film_transparent = True; s.render.threads_mode = 'AUTO'
    s.view_settings.view_transform = 'Standard'; s.render.image_settings.file_format = 'PNG'; s.render.image_settings.color_mode = 'RGBA'; s.cycles.max_bounces = 6; s.render.use_persistent_data = True
    w = D.worlds.new('w'); s.world = w; w.use_nodes = True; return s
def world(c, k):
    bg = [n for n in bpy.context.scene.world.node_tree.nodes if n.type == 'BACKGROUND'][0]; bg.inputs[0].default_value = (*c, 1); bg.inputs[1].default_value = k
class N:   # tiny node helper
    def __init__(s, m): s.t = m.node_tree; s.b = [n for n in s.t.nodes if n.type == 'BSDF_PRINCIPLED'][0]
    def new(s, k, ins={}, **at):
        n = s.t.nodes.new(k)
        for a, v in at.items(): setattr(n, a, v)
        for i, v in ins.items(): s.put(n, i, v)
        return n
    def put(s, n, i, v):
        so = n.inputs[i]
        if hasattr(v, 'is_output'): s.t.links.new(v, so)
        elif hasattr(v, 'outputs'): s.t.links.new(v.outputs[0], so)
        else: so.default_value = v
    def math(s, op, a, b=0, clamp=False): n = s.new('ShaderNodeMath', {0: a, 1: b}, operation=op); n.use_clamp = clamp; return n
    def ramp(s, f, stops):
        n = s.new('ShaderNodeValToRGB', {0: f}); e = n.color_ramp.elements
        while len(e) < len(stops): e.new(.5)
        for x, (p, c) in zip(e, stops): x.position = p; x.color = (*c, 1) if len(c) == 3 else c
        return n
    def edges(s, r): # 1 on worn outer edges
        bv = s.new('ShaderNodeBevel', {0: r}, samples=3); g = s.new('ShaderNodeNewGeometry'); d = s.new('ShaderNodeVectorMath', {0: bv.outputs[0], 1: g.outputs['Normal']}, operation='DOT_PRODUCT')
        return s.math('SUBTRACT', 1, d.outputs[1])
def hexc(h): h = h.lstrip('#'); return tuple(((int(h[i:i+2], 16) / 255 + .055) / 1.055) ** 2.4 if int(h[i:i+2], 16) > 10 else int(h[i:i+2], 16) / 255 / 12.92 for i in (0, 2, 4))
def mat(name): m = D.materials.new(name); m.use_nodes = True; return m, N(m)
def mixcol(n, f, a, b, mode='MIX'):
    x = n.new('ShaderNodeMix', data_type='RGBA', blend_type=mode); cs = [i for i in x.inputs if i.type == 'RGBA']; n.t.links.new(f.outputs[0], x.inputs[0]) if hasattr(f, 'outputs') else setattr(x.inputs[0], 'default_value', f)
    for so, v in zip(cs, (a, b)):
        if hasattr(v, 'outputs'): n.t.links.new(v.outputs[0], so)
        elif hasattr(v, 'is_output'): n.t.links.new(v, so)
        else: so.default_value = (*v, 1)
    class O: outputs = [o for o in x.outputs if o.type == 'RGBA']
    return O
def wood(name, dark, mid, lite, axis=0, wear='#d9a368', scale=1):
    m, n = mat(name); tc = n.new('ShaderNodeTexCoord'); oi = n.new('ShaderNodeObjectInfo'); st = [9, 9, 9]; st[axis] = .9
    off = n.new('ShaderNodeVectorMath', {0: tc.outputs['Object'], 1: n.new('ShaderNodeCombineXYZ', {0: n.math('MULTIPLY', oi.outputs['Random'], 31), 1: n.math('MULTIPLY', oi.outputs['Random'], 17), 2: 0})}, operation='ADD')
    mp = n.new('ShaderNodeMapping', {0: off, 3: tuple(v * scale for v in st)}); g = n.new('ShaderNodeTexNoise', {'Vector': mp, 'Scale': 1.6, 'Detail': 5, 'Roughness': .55, 'Distortion': 1.1})
    big = n.new('ShaderNodeTexNoise', {'Vector': off, 'Scale': 3.2 * scale, 'Detail': 2}); f = n.math('ADD', n.math('MULTIPLY', g.outputs[0], .8), n.math('MULTIPLY', big.outputs[0], .22)); f = n.math('ADD', f, n.math('MULTIPLY', n.math('SUBTRACT', oi.outputs['Random'], .5), .14))
    col = n.ramp(f, [(.34, hexc(dark)), (.5, hexc(mid)), (.66, hexc(lite))]); ed = n.ramp(n.math('MULTIPLY', n.edges(.018), n.math('ADD', g.outputs[0], .35)), [(.05, (0, 0, 0)), (.24, (1, 1, 1))]); col = mixcol(n, ed, col, hexc(wear)); ao = n.new('ShaderNodeAmbientOcclusion', {'Distance': .09}); ar = n.ramp(ao.outputs['AO'], [(.25, (.16, .1, .08)), (.85, (1, 1, 1))]); col = mixcol(n, 1.0, col, ar, 'MULTIPLY')
    n.put(n.b, 'Base Color', col); n.put(n.b, 'Roughness', .62); bp = n.new('ShaderNodeBump', {'Height': g.outputs[0], 'Strength': .28, 'Distance': .012}); n.put(n.b, 'Normal', bp); return m
def metal(name, base='#8b8b8f', dark='#5a5a60', wear='#ffffff', rough=.4):
    m, n = mat(name); tc = n.new('ShaderNodeTexCoord'); g = n.new('ShaderNodeTexNoise', {'Vector': tc.outputs['Object'], 'Scale': 14, 'Detail': 3}); v = n.new('ShaderNodeTexVoronoi', {'Vector': tc.outputs['Object'], 'Scale': 26}, feature='SMOOTH_F1'); col = n.ramp(g.outputs[0], [(.3, hexc(dark)), (.62, hexc(base))])
    ed = n.ramp(n.edges(.014), [(.05, (0, 0, 0)), (.24, (1, 1, 1))]); col = mixcol(n, ed, col, hexc(wear)); ao = n.new('ShaderNodeAmbientOcclusion', {'Distance': .06}); ar = n.ramp(ao.outputs['AO'], [(.3, (.2, .2, .22)), (.85, (1, 1, 1))]); col = mixcol(n, 1.0, col, ar, 'MULTIPLY')
    n.put(n.b, 'Base Color', col); n.put(n.b, 'Metallic', .72); n.put(n.b, 'Roughness', rough); n.put(n.b, 'Normal', n.new('ShaderNodeBump', {'Height': v.outputs[0], 'Strength': .22, 'Distance': .012})); return m
def gold(name='gold'):
    m, n = mat(name); ed = n.ramp(n.edges(.012), [(.04, (0, 0, 0)), (.25, (1, 1, 1))]); oi = n.new('ShaderNodeObjectInfo'); col = n.ramp(oi.outputs['Random'], [(0, hexc('#c98a22')), (1, hexc('#f0bd4a'))]); n.put(n.b, 'Base Color', mixcol(n, ed, col, hexc('#ffedb0'))); n.put(n.b, 'Metallic', .8); n.put(n.b, 'Roughness', .3); return m
def velvet(name, c, sheen):
    m, n = mat(name); lw = n.new('ShaderNodeLayerWeight', {0: .35}); tc = n.new('ShaderNodeTexCoord'); g = n.new('ShaderNodeTexNoise', {'Vector': tc.outputs['Object'], 'Scale': 3, 'Detail': 1}); f = n.math('ADD', n.math('MULTIPLY', lw.outputs[1], 1.0), n.math('MULTIPLY', n.math('SUBTRACT', g.outputs[0], .3), .11)); ao = n.new('ShaderNodeAmbientOcclusion', {'Distance': .16}); ar = n.ramp(ao.outputs['AO'], [(.2, (.18, .18, .2)), (.9, (1, 1, 1))])
    n.put(n.b, 'Base Color', mixcol(n, 1.0, n.ramp(f, [(.05, hexc(c)), (.75, hexc(sheen))]), ar, 'MULTIPLY')); n.put(n.b, 'Roughness', .95); n.put(n.b, 'Specular IOR Level', .1); return m
def flat(name, c, rough=.8): m, n = mat(name); n.put(n.b, 'Base Color', (*hexc(c), 1)); n.put(n.b, 'Roughness', rough); return m
def link(o, parent=None): bpy.context.scene.collection.objects.link(o); o.parent = parent; return o
def mesh(name, v, f, m, parent=None, bevel=0, seg=3, smooth=True):
    me = D.meshes.new(name); me.from_pydata(v, [], f); me.validate(); me.update(); o = link(D.objects.new(name, me), parent); me.materials.append(m)
    import bmesh; b = bmesh.new(); b.from_mesh(me); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(me); b.free()
    if bevel: k = o.modifiers.new('b', 'BEVEL'); k.width = bevel; k.segments = seg; k.limit_method = 'ANGLE'; k.angle_limit = .5; k.harden_normals = False
    if smooth:
        for p in me.polygons: p.use_smooth = True
        k = o.modifiers.new('w', 'WEIGHTED_NORMAL'); k.keep_sharp = True
    return o
def box(name, c, s, m, parent=None, bevel=.012, top=None, rot=None):   # top = (sx, sy) scale of the upper face
    x, y, z = [q / 2 for q in s]; t = top or (1, 1); v = [(-x, -y, -z), (x, -y, -z), (x, y, -z), (-x, y, -z), (-x * t[0], -y * t[1], z), (x * t[0], -y * t[1], z), (x * t[0], y * t[1], z), (-x * t[0], y * t[1], z)]; o = mesh(name, v, [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], m, parent, bevel); o.location = c
    if rot: o.rotation_euler = rot
    return o
def rivet(c, r, m, parent, n=(0, -1, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, radius=r); o = bpy.context.object; o.data.materials.append(m); o.parent = parent; o.location = c; o.rotation_euler = Vector(n).to_track_quat('Z', 'Y').to_euler(); o.scale = (1, 1, .6)
    for p in o.data.polygons: p.use_smooth = True
    return o
def coinmesh(m, r=.5, t=.085, face=True):
    if 'coin' in D.meshes: return D.meshes['coin']
    S = 40; prof = [(0, t * .32), (r * .74, t * .32), (r * .78, t * .5), (r * .95, t * .5), (r, t * .32), (r, -t * .32), (r * .95, -t * .5), (r * .78, -t * .5), (r * .74, -t * .32), (0, -t * .32)]; v = []; f = []
    for i in range(S):
        a = i / S * math.tau
        for (q, z) in prof: v.append((q * math.cos(a), q * math.sin(a), z))
    P = len(prof)
    for i in range(S):
        for j in range(P - 1): a, b = i * P + j, ((i + 1) % S) * P + j; f.append((a, b, b + 1, a + 1))
    me = D.meshes.new('coin'); me.from_pydata(v, [], f); me.validate(clean_customdata=True); me.materials.append(m)
    import bmesh; b = bmesh.new(); b.from_mesh(me); bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-5); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(me); b.free(); me.name = 'coin'; return me
def light(kind, loc, energy, color, size=1, target=(0, 0, 0)):
    l = D.lights.new('l', kind); l.energy = energy; l.color = color
    if kind == 'AREA': l.size = size
    elif kind == 'POINT': l.shadow_soft_size = size
    o = link(D.objects.new('l', l)); o.location = loc; o.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler(); return o
def camera(loc, target, w, h, scale=None, lens=None):
    s = bpy.context.scene; c = D.cameras.new('c'); o = link(D.objects.new('c', c)); o.location = loc; o.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler(); s.camera = o; s.render.resolution_x = w; s.render.resolution_y = h; s.render.resolution_percentage = 100
    if scale: c.type = 'ORTHO'; c.ortho_scale = scale
    else: c.lens = lens
    return o
def shoot(path): bpy.context.scene.render.filepath = path; bpy.ops.render.render(write_still=True)
def layers(objs, only):   # draw only these; the rest cut them out
    for o in objs: o.is_holdout = o not in only
