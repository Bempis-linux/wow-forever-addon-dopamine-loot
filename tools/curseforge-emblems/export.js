// node export.js <out dir> <px> : each emblem as a transparent PNG at the size the page shows it
const { chromium } = require('playwright'), { EMBLEMS, svg } = require('./emblems.js'), [,, dir, px] = process.argv;
(async () => { const b = await chromium.launch(), g = await b.newPage({ viewport: { width: +px, height: +px } });
  for (const i of Object.keys(EMBLEMS)) { await g.setContent(`<body style="margin:0;line-height:0">${svg(i, px)}`); await g.screenshot({ path: `${dir}/${i}.png`, omitBackground: true }); } await b.close(); })();
