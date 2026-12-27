// Cuts the artwork of the locked popup styles into pieces: node bake.js <the styles page .html> <out folder>
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
(async () => { const [, , page, out] = process.argv; fs.mkdirSync(out, { recursive: true }); const b = await chromium.launch(), p = await b.newPage(); p.on('pageerror', e => console.log('page error', e.message)); await p.goto('file://' + path.resolve(page)); await p.waitForTimeout(500);
  const L = await p.evaluate('(()=>{' + fs.readFileSync(path.join(__dirname, 'pieces.js'), 'utf8') + ';return pieces()})()');
  for (const o of L) { fs.writeFileSync(path.join(out, o.name + '.png'), Buffer.from(o.src.split(',')[1], 'base64')); delete o.src; }
  fs.writeFileSync(path.join(out, 'pieces.json'), JSON.stringify(L)); console.log(L.length, 'pieces'); await b.close(); })();
