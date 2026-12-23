# packs the renders into sprite sheets and writes them as data for the page
import glob, io, base64, json, os
from PIL import Image
A = {}; tot = 0
def uri(im, q=86):
    global tot; b = io.BytesIO(); im.save(b, 'WEBP', quality=q, method=5, alpha_quality=92); tot += len(b.getvalue()); return 'data:image/webp;base64,' + base64.b64encode(b.getvalue()).decode()
def sheet(fs, box, cols, k=1.0):
    ims = [Image.open(f).convert('RGBA').crop(box) for f in fs]; w, h = [round(v * k) for v in ims[0].size]; S = Image.new('RGBA', (w * cols, h * -(-len(ims) // cols)))
    for i, m in enumerate(ims): S.paste(m.resize((w, h), Image.LANCZOS) if k != 1 else m, ((i % cols) * w, (i // cols) * h))
    return S, w, h
for n in ('burst', 'hoard'):
    f = sorted(glob.glob(f'/tmp/art/{n}/l*.png'))
    if not f: continue
    N = len(f); L = lambda c: [f'/tmp/art/{n}/{c}{i:02d}.png' for i in range(N)]; bx = [999, 999, 0, 0]
    for g in L('w') + L('m'): b = Image.open(g).getbbox(); bx = [min(bx[0], b[0]), min(bx[1], b[1]), max(bx[2], b[2]), max(bx[3], b[3])]
    bx = (bx[0] - 2, bx[1] - 2, bx[2] + 2, bx[3] + 2); W, w, h = sheet(L('w'), bx, 5); M, _, _ = sheet(L('m'), bx, 5); G, _, _ = sheet(L('l'), bx, 5, .5); g = G.convert('RGB'); 
    A[n] = dict(n=N, cols=5, w=w, h=h, ox=228 - bx[0], oy=394 - bx[1], wood=uri(W), metal=uri(M), light=uri(g, 80))
C = {}
for k in ('gain', 'loss'):
    f = sorted(glob.glob(f'/tmp/art/coin/{k}*.png'))
    if f: S, w, h = sheet(f, (0, 0, 150, 150), 6); C[k] = uri(S, 88); A['coin'] = dict(C, w=w, h=h, cols=6)
if os.path.exists('/tmp/art/case/meta.json'):
    A['case'] = {k: dict(m=v, w=uri(Image.open(f'/tmp/art/case/{k}_w.png')), v=uri(Image.open(f'/tmp/art/case/{k}_v.png'), 84)) for k, v in json.load(open('/tmp/art/case/meta.json')).items() if os.path.exists(f'/tmp/art/case/{k}_v.png')}
open('/tmp/h/chestart.js', 'w').write('// rendered from our own 3D models (tools: art/*.py); wood, metal, velvet and light are separate layers, so each rarity is only a tint\nconst CART = ' + json.dumps(A) + ';\n'); print(tot // 1024, 'KB', list(A))
