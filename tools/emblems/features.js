// The first settings page's icons, drawn by the mockup itself (its icon(kind)): node features.js <settings-pages-r3.html>
// <out folder>, then python3 page.py <out folder> <DopamineLoot> Features. 4 x 4 cells of 64 px, in the order of KINDS.
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const KINDS = ['sword', 'coin', 'pack', 'herb', 'hammer', 'medal', 'bag', 'star', 'level'];
(async () => { const [, , page, out] = process.argv; fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch(), p = await b.newPage(); await p.goto('file://' + path.resolve(page));
  const url = await p.evaluate(K => { const c = document.createElement('canvas'); c.width = c.height = 256; const g = c.getContext('2d'); g.imageSmoothingQuality = 'high';
    K.forEach((k, i) => g.drawImage(icon(k), i % 4 * 64, Math.floor(i / 4) * 64, 64, 64)); return c.toDataURL(); }, KINDS);
  fs.writeFileSync(path.join(out, 'emblems.png'), Buffer.from(url.split(',')[1], 'base64')); await b.close(); })();
