// The locked emblems (emblems.js, 32 x 32 shapes) onto one texture page: node build.js <out folder>, then
// python3 page.py <out folder> <DopamineLoot>. 8 x 8 cells of 64 px, an emblem 60 px in the middle of each.
const { chromium } = require('playwright'), fs = require('fs'), path = require('path'), { THEMES, emblem } = require('./emblems.js');
(async () => { const out = process.argv[2], ids = [...THEMES.flatMap(t => [t[0], ...t[3].map(l => l[0])]), 'shuffle']; fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 512, height: 512 } });
  await p.setContent('<body style="margin:0;background:none">' + ids.map((id, i) => `<div style="position:absolute;left:${i % 8 * 64 + 2}px;top:${Math.floor(i / 8) * 64 + 2}px">${emblem(id, 60).replace(/id="([^"]+)"/g, `id="$1-${i}"`).replace(/url\(#([^)]+)\)/g, `url(#$1-${i})`)}</div>`).join(''));
  await p.screenshot({ path: path.join(out, 'emblems.png'), omitBackground: true }); await b.close();
  fs.writeFileSync(path.join(out, 'Emblems.lua'), `-- Made by tools/emblems/build.js: where each emblem of the landings and themes sits on Media/Emblems.blp (8 cells across)\nlocal _, ns = ...\nns.EMBLEMS = { ${ids.map((id, i) => `${id} = ${i}`).join(', ')} }\n`); console.log(ids.length); })();
