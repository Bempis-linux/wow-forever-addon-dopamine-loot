import base64,glob,os
o="const ARTSRC = {\n"
for f in sorted(glob.glob('art_*.webp')): o+="  %s: 'data:image/webp;base64,%s',\n"%(os.path.basename(f)[4:-5],base64.b64encode(open(f,'rb').read()).decode())
o+="};\nconst ARTREADY = Promise.all(Object.entries(ARTSRC).map(([k, s]) => new Promise(r => { const i = new Image(); i.onload = () => { const c = document.createElement('canvas'); c.width = i.width; c.height = i.height; c.getContext('2d').drawImage(i, 0, 0); ART[k] = c; r(); }; i.onerror = r; i.src = s; }))).then(() => { softRim(ART.crust); softRim(ART.crustL); });\n"
open('artdata.js','w').write(o)
