// Cuts the artwork of the locked popup styles into pieces: node bake.js <the styles page .html> <out folder> [pieces.js or case.js]
// case.js (the What's new window, from its own page) adds to what is in the folder: run it second, then pack.py.
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
(async () => { const [, , page, out, cut = 'pieces.js'] = process.argv; fs.mkdirSync(out, { recursive: true }); const b = await chromium.launch(), p = await b.newPage(); p.on('pageerror', e => console.log('page error', e.message)); await p.goto('file://' + path.resolve(page)); await p.waitForTimeout(500);
  const L = await p.evaluate('(()=>{' + fs.readFileSync(path.join(__dirname, cut), 'utf8') + ';return pieces()})()');
  for (const o of L) { fs.writeFileSync(path.join(out, o.name + '.png'), Buffer.from(o.src.split(',')[1], 'base64')); delete o.src; }
  const list = path.join(out, 'pieces.json'), pages = new Set(L.map(o => o.page)), old = cut === 'pieces.js' ? [] : JSON.parse(fs.readFileSync(list)).filter(o => !pages.has(o.page));
  fs.writeFileSync(list, JSON.stringify([...old, ...L])); console.log(L.length, 'pieces'); await b.close(); })();
