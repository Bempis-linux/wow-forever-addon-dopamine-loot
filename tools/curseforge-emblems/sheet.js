// node sheet.js out.png : every emblem big and small, on dark and on light
const { chromium } = require('playwright'), { EMBLEMS, svg } = require('./emblems.js');
const row = bg => `<div style="background:${bg};display:flex;padding:10px">` + Object.keys(EMBLEMS).map(i => `<span style="width:190px">${svg(i, 130)}<br>${svg(i, 48)} ${svg(i, 32)}</span>`).join('') + '</div>';
(async () => { const b = await chromium.launch(), g = await b.newPage({ viewport: { width: 1160, height: 420 } }); await g.setContent('<body style="margin:0">' + row('#1b1b1f') + row('#fff')); await g.screenshot({ path: process.argv[2] }); await b.close(); })();
