// The What's new case's sounds from the mockup's own code: node tools/styles/casesounds.js <the What's new page .html>. Needs ffmpeg.
const { chromium } = require('playwright'), { execFileSync } = require('child_process'), path = require('path');
const OUT = path.join(__dirname, '../../DopamineLoot/PopupStyles/case-');
const PEAK = { latch: -13, open: -11, shut: -12, home: -14, pick: -17, use: -12, back: -15 }; // dB: small ones are heard often
(async () => { const b = await chromium.launch(), p = await b.newPage(); await p.goto('file://' + path.resolve(process.argv[2])); await p.waitForTimeout(300);
  const R = await p.evaluate(async () => { FROZEN = true; const S = { latch: () => { knock(330, .7); knock(495, .35); }, open: () => { thud(120, .28); bell(SCALE[1], 1.1, .03, .05); }, shut: () => { thud(150, .32); knock(300, .4); }, home: () => bell(SCALE[3], .8, .035), pick: () => knock(470, .35),
      use: () => { knock(520, .6); bell(SCALE[2], 1, .035, .04); bell(SCALE[4], 1.1, .03, .13); }, back: () => knock(390, .6) }, out = {}; let sd = 77; Math.random = () => { sd = (Math.imul(sd, 1664525) + 1013904223) >>> 0; return sd / 4294967296; };
    for (const n in S) { const oc = new OfflineAudioContext(1, 44100 * 2, 44100); CUR = { a: oc, dest: oc.destination, gain: 1 }; try { S[n](); } finally { CUR = null; } out[n] = Array.from((await oc.startRendering()).getChannelData(0)); } return out; }); await b.close();
  for (const n in R) { let a = R[n], e = a.length - 1; while (e > 0 && Math.abs(a[e]) < 3e-5) e--; a = a.slice(0, e + 400); const g = 10 ** (PEAK[n] / 20) / Math.max(...a.map(Math.abs)), B = Buffer.alloc(a.length * 4); a.forEach((v, i) => B.writeFloatLE(v * g, i * 4));
    execFileSync('ffmpeg', ['-loglevel', 'error', '-y', '-f', 'f32le', '-ar', '44100', '-ac', '1', '-i', '-', '-map_metadata', '-1', '-c:a', 'libvorbis', '-q:a', '4', OUT + n + '.ogg'], { input: B }); console.log(n, (a.length / 44100).toFixed(2)); } })();
