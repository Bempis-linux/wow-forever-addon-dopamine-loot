// The first settings page's icons, drawn by the mockup itself (its icon(kind)): node features.js <settings-pages-r3.html>
// <out folder> <folder of the baked clothes rail>, then python3 page.py <out folder> <DopamineLoot> Features. 4 x 4 cells of 64 px, in the order of KINDS.
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const KINDS = ['sword', 'coin', 'pack', 'herb', 'hammer', 'medal', 'bag', 'star', 'level', 'looks'];
(async () => { const [, , page, out, rail] = process.argv; fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch(), p = await b.newPage(); await p.goto('file://' + path.resolve(page));
  const url = await p.evaluate(async ([K, L]) => { // New appearances: the clothes rail's own hanger on a rose tile
    const [hook, arms] = await Promise.all(L.map(async s => { const i = new Image(); i.src = s; await i.decode(); return i; }));
    HUE.looks = ['#6e3553', '#1d0b15']; GL.looks = g => { g.translate(32, 27); g.scale(.5, .5); g.drawImage(hook, -16.8, -24, 33.6, 42); g.drawImage(arms, -55, 0, 110, 60); };
    const c = document.createElement('canvas'); c.width = c.height = 256; const g = c.getContext('2d'); g.imageSmoothingQuality = 'high';
    K.forEach((k, i) => g.drawImage(icon(k), i % 4 * 64, Math.floor(i / 4) * 64, 64, 64)); return c.toDataURL(); }, [KINDS, ['railHook1', 'railArms'].map(n => 'data:image/png;base64,' + fs.readFileSync(path.join(rail, n + '.png'), 'base64'))]);
  fs.writeFileSync(path.join(out, 'emblems.png'), Buffer.from(url.split(',')[1], 'base64')); await b.close(); })();
