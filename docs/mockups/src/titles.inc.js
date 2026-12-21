// ---------- tenth-level CINEMATIC stat screens (2026-12-18): own looks, nothing from the small stat sheet ----------
// every option plays after big moment M (the XP bar's chunks fade off); IT = the stats start
const TCX = VW / 2;
const TROWS = STATS.slice(0, 5).map(([n, , a, b]) => ({ n, a, b, g: b - a }));
const TBIG = 3;                          // Intellect +3: the biggest gain
const TGOLD = '#ffd36a';
const HPG = HP[1] - HP[0], MPG = MP[1] - MP[0];
const CINE = [{ w: 'Health', g: HPG, col: HPC[1], rgb: HPC[0] }, { w: 'Mana', g: MPG, col: MPC[1], rgb: '127,178,255' }]
  .concat(TROWS.map((r, i) => ({ w: r.n, g: r.g, col: GG, rgb: GGR, big: i === TBIG })), [{ w: 'Talent point', g: 1, col: TGOLD, rgb: '255,211,106', tal: true }]);
const tFade = (t, hold) => 1 - clamp((t - IT - hold) / .6);
const h2r = h => { const n = parseInt(h.slice(1), 16); return [n >> 16, (n >> 8) & 255, n & 255]; };
const mixC = (a, b, k) => { const A = h2r(a), B = h2r(b); k = clamp(k); return `rgb(${A.map((v, i) => Math.round(v + (B[i] - v) * k)).join(',')})`; };
function fullBack(a, col = '4,4,7') { if (a <= 0) return; ctx.fillStyle = `rgba(${col},${a})`; ctx.fillRect(-VW, -VH, VW * 3, VH * 3); }
// an anamorphic film flare: a thin horizontal line of light, brightest in the middle
function anamorph(x, y, w, a, rgb = '255,225,150') { if (a <= 0) return; ctx.save(); ctx.globalCompositeOperation = 'lighter';
  for (const [h, aa] of [[22, .14], [7, .35], [2, 1]]) { const g = ctx.createLinearGradient(x - w / 2, 0, x + w / 2, 0); g.addColorStop(0, `rgba(${rgb},0)`); g.addColorStop(.5, `rgba(${rgb},${aa * a})`); g.addColorStop(1, `rgba(${rgb},0)`); ctx.fillStyle = g; ctx.fillRect(x - w / 2, y - h / 2, w, h); }
  ctx.restore(); }
// segments [[text, colour], ...] laid out in one centred line; returns the left x of each
function segLayout(segs, font) { const full = segs.map(s => s[0]).join(''), x0 = TCX - tw(full, font) / 2; let acc = ''; return segs.map(s => { const x = x0 + tw(acc, font); acc += s[0]; return x; }); }
// points inside a line of text (for the embers), relative to its centre and baseline
const PTS = {};
function textPts(k, s, font, step, max) { if (PTS[k]) return PTS[k]; const c = document.createElement('canvas'); c.width = 1100; c.height = 220; const g = c.getContext('2d'); g.font = font; g.textAlign = 'center'; g.fillStyle = '#fff'; g.fillText(s, 550, 150);
  const d = g.getImageData(0, 0, 1100, 220).data; let out = []; for (let y = 0; y < 220; y += step) for (let x = 0; x < 1100; x += step) if (d[(y * 1100 + x) * 4 + 3] > 140) out.push([x - 550, y - 150]);
  while (out.length > max) out.splice(Math.floor(Math.random() * out.length), 1); return PTS[k] = out; }

// ---------- 1. Montage cuts ----------
function titleMontage(t, key) { const u = t - IT, HOLD = 6.1; if (u < -.05) return; const out = tFade(t, HOLD); if (out <= 0) return; ctx.globalAlpha = out;
  fullBack(.93 * clamp(u / .2));
  const C0 = IT + .35; let c = C0; const cuts = CINE.map(it => { const d = it.tal ? .8 : it.big ? .6 : .34, r = [c, c + d]; c += d; return r; }), F0 = c;
  CINE.forEach((it, i) => { const [s, e] = cuts[i]; at(key + '.c' + i, s, () => tsnd('MC.cut', i + (it.big ? 2 : 0))); if (t < s || t >= e) return;
    const v = (t - s) / (e - s), sc = 1 + .08 * v, sh = 6 * Math.exp(-(t - s) * 22) * Math.sin((t - s) * 80);
    ctx.save(); ctx.translate(TCX + sh + 14 * (v - .5) * (i % 2 ? -1 : 1), 370 + sh * .6); ctx.scale(sc, sc);
    if (it.big || it.tal) anamorph(0, -50, 1100, it.tal ? 1 : .8, it.tal ? '255,211,106' : '255,235,190');
    txt(it.w.toUpperCase(), 0, -150, `600 30px ${F}`, it.tal ? TGOLD : '#e9dfc8', 'center', 1, '16px');
    txt('+' + it.g, 0, 60, `700 ${it.tal ? 230 : 200}px ${BIG}`, it.col, 'center'); ctx.restore();
    const fl = .28 * Math.exp(-(t - s) * 28); if (fl > .01) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; fullBack(fl, '255,250,235'); ctx.restore(); } });
  // pull back: the credits
  at(key + '.fin', F0, () => tsnd('MC.final'));
  if (t >= F0) { const fv = clamp((t - F0) / .5), sc = 1.12 - .12 * eOut(fv), fl = Math.exp(-(t - F0) * 1.6);
    ctx.save(); ctx.translate(TCX, 0); ctx.scale(sc, sc); ctx.translate(-TCX, 0);
    anamorph(TCX, 192, 820 * eOut(fv), .9 * fl + .25); txt('Level 20', TCX, 216, `700 86px ${BIG}`, TGOLD, 'center', fv);
    CINE.forEach((it, i) => { const a = clamp((t - F0 - .3 - i * .06) / .3), y = 292 + i * 38; txt(it.w.toUpperCase(), TCX - 22, y, `600 20px ${F}`, it.tal ? TGOLD : '#cfc6b0', 'right', a, '4px'); txt('+' + it.g, TCX + 22, y + 2, `700 31px ${BIG}`, it.col, 'left', a); });
    ctx.restore(); }
  const lb = 86 * eOut(clamp(u / .3)); ctx.fillStyle = '#000'; ctx.fillRect(-VW, -VH, VW * 3, VH + lb); ctx.fillRect(-VW, VH - lb, VW * 3, VH);
  ctx.globalAlpha = 1; }

// ---------- 2. Ember script ----------
function esLines() { return [
  { segs: [['Level 20', TGOLD]], font: `700 88px ${BIG}`, y: 222, step: 4, max: 340 },
  { segs: [['+' + HPG + ' Health', HPC[1]], ['      ', null], ['+' + MPG + ' Mana', MPC[1]]], font: `700 32px ${F}`, y: 300, step: 3, max: 240 },
  { segs: [['+2 Strength', GG], ['     ', null], ['+1 Agility', GG], ['     ', null], ['+2 Stamina', GG]], font: `700 30px ${F}`, y: 352, step: 3, max: 280 },
  { segs: [['+3 Intellect', GG], ['     ', null], ['+2 Spirit', GG]], font: `700 30px ${F}`, y: 404, step: 3, max: 200 },
  { segs: [['+1 Talent point', TGOLD]], font: `800 36px ${F}`, y: 466, step: 3, max: 220 }]; }
function titleEmber(t, key) { const u = t - IT, HOLD = 5.8; if (u < -.05) return; const out = tFade(t, HOLD); if (out <= 0) return; ctx.globalAlpha = out;
  fullBack(.72 * clamp(u / .4), '6,3,2');
  at(key + '.ei', IT - .05, () => { S.es = esLines().map((L, j) => { const G = IT + .1 + j * .62, full = L.segs.map(s => s[0]).join('');
    const pts = textPts('es' + j, full, L.font, L.step, L.max).map(([dx, dy]) => { const left = Math.random() < (dx < 0 ? .75 : .25), sx = left ? rnd(-60, 200) : VW - rnd(-60, 200), sy = VH + rnd(0, 60), tx = TCX + dx, ty = L.y + dy;
      return { sx, sy, tx, ty, cx: (sx + tx) / 2 + rnd(-140, 140), cy: Math.min(sy, ty) - rnd(60, 260), st: G + rnd(0, .32), du: rnd(.5, .78), ph: rnd(0, 6) }; });
    return Object.assign(L, { G, pts, catchT: G + 1.12, xs: segLayout(L.segs, L.font) }); }); });
  if (!S.es) { ctx.globalAlpha = 1; return; }
  S.es.forEach((L, j) => { at(key + '.eg' + j, L.G, () => tsnd('ES.gather', j));
    at(key + '.ec' + j, L.catchT, () => { tsnd('ES.catch', j); const w = tw(L.segs.map(s => s[0]).join(''), L.font); for (let q = 0; q < 8; q++) lp({ kind: 'flash', x: TCX - w / 2 + w * (q + .5) / 8, y: L.y - 12, s: 70, life: .45, rgb: '255,140,50', a: .7 });
      for (let q = 0; q < 22; q++) lp({ kind: 'ember', x: TCX + rnd(-w / 2, w / 2), y: L.y - rnd(0, 30), vx: rnd(-20, 20), vy: -rnd(30, 110), drag: 1.2, life: rnd(.6, 1.2), s: rnd(2, 3.2), rgb: '255,150,60' }); });
    // the embers fly in on curves and hold the shape until the line catches
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; const fadeA = 1 - clamp((t - L.catchT) / .3);
    if (fadeA > 0) L.pts.forEach((p, q) => { if (t < p.st) return; const k = clamp((t - p.st) / p.du), e = eInOut(k), B = k2 => { const a = 1 - k2; return [a * a * p.sx + 2 * a * k2 * p.cx + k2 * k2 * p.tx, a * a * p.sy + 2 * a * k2 * p.cy + k2 * k2 * p.ty]; };
      const [x, y] = B(e), fl = .7 + .3 * Math.sin(t * 17 + p.ph), a = fadeA * fl;
      if (k < 1) { const [px, py] = B(Math.max(0, e - .07)); ctx.strokeStyle = `rgba(255,120,40,${.55 * a})`; ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(px, py); ctx.lineTo(x, y); ctx.stroke(); }
      ctx.fillStyle = `rgba(255,${k < 1 ? 150 : 190},${k < 1 ? 60 : 110},${a})`; ctx.fillRect(x - 1.4, y - 1.4, 2.8, 2.8); if (q % 7 === 0) lglow(x, y, 12, '255,130,40', .45 * a); });
    ctx.restore();
    // caught: the line burns coal-orange, flickers, then cools to its colours
    if (t >= L.catchT - .05) { const a = clamp((t - L.catchT + .05) / .15), h = 1 - clamp((t - L.catchT - .25) / 1.4), fl = 1 - .12 * h * (.5 + .5 * Math.sin(t * 23 + j));
      if (h > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const w = tw(L.segs.map(s => s[0]).join(''), L.font); for (let q = 0; q < 5; q++) lglow(TCX - w / 2 + w * (q + .5) / 5, L.y - 10, j ? 60 : 110, '255,110,30', .28 * h); ctx.restore(); }
      L.segs.forEach((s, q) => { if (!s[1]) return; ctx.save(); ctx.globalAlpha *= fl; txt(s[0], L.xs[q], L.y, L.font, mixC(s[1], '#ff8a3a', h), 'left', a); ctx.restore(); });
      if (S.dt > 0 && h > .3 && Math.random() < .25) { const w = tw(L.segs.map(s => s[0]).join(''), L.font); lp({ kind: 'ember', x: TCX + rnd(-w / 2, w / 2), y: L.y - rnd(0, 25), vx: rnd(-8, 8), vy: -rnd(20, 60), drag: 1, life: rnd(.5, .9), s: rnd(1.8, 2.6), rgb: '255,140,50' }); } } });
  ctx.globalAlpha = 1; }

// ---------- 3. Dawn sweep ----------
function titleDawn(t, key) { const u = t - IT, HOLD = 5.4; if (u < -.05) return; const out = tFade(t, HOLD); if (out <= 0) return; ctx.globalAlpha = out;
  const HZ = 488, bg = clamp(u / .35), p = eInOut(clamp((u - .45) / 2.6)), yf = HZ - 380 * p;
  at(key + '.do', IT, () => tsnd('DW.open'));
  ctx.save(); ctx.globalAlpha *= bg * .97;
  const sky = ctx.createLinearGradient(0, -40, 0, HZ); sky.addColorStop(0, mixC('#05070f', '#1f2c58', p)); sky.addColorStop(.62, mixC('#090d1c', '#6a4c82', p)); sky.addColorStop(1, mixC('#0e1428', '#f2a26c', p)); ctx.fillStyle = sky; ctx.fillRect(-VW, -VH, VW * 3, VH + HZ);
  ctx.restore();
  // the sun: round 1's tight ball of warm light, rising out of the horizon
  const sunY = HZ + 34 - 46 * eOut(clamp((u - .45) / 2.9));
  ctx.save(); ctx.beginPath(); ctx.rect(-VW, -VH, VW * 3, VH + HZ); ctx.clip(); ctx.globalCompositeOperation = 'lighter';
  lglow(TCX, sunY, 300, '255,160,80', (.12 + .3 * p) * bg); lglow(TCX, sunY, 90, '255,215,150', .9 * bg);
  const sg = ctx.createRadialGradient(TCX, sunY, 0, TCX, sunY, 26); sg.addColorStop(0, 'rgba(255,252,235,1)'); sg.addColorStop(.7, 'rgba(255,220,150,.95)'); sg.addColorStop(1, 'rgba(255,190,110,0)'); ctx.fillStyle = sg; ctx.beginPath(); ctx.arc(TCX, sunY, 26, 0, 7); ctx.fill(); ctx.restore();
  // the ground and the horizon line
  ctx.save(); ctx.globalAlpha *= bg * .97; const gr = ctx.createLinearGradient(0, HZ, 0, VH); gr.addColorStop(0, mixC('#06070c', '#2a1d22', p)); gr.addColorStop(1, '#020203'); ctx.fillStyle = gr; ctx.fillRect(-VW, HZ, VW * 3, VH * 2); ctx.restore();
  ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.translate(TCX, HZ + 6); ctx.scale(1, .18); lglow(0, 0, 420, '255,170,90', .4 * p * bg); ctx.restore();
  const hv = eOut(clamp(u / .45)), hc = p < .5 ? '150,180,235' : '255,205,150'; anamorph(TCX, HZ, 1400 * hv, .7 * bg, hc);
  // the lines, lit from the bottom up as the light climbs; Level 20 last
  const lines = [{ segs: [['+1 Talent point', TGOLD]], font: `800 32px ${F}`, y: 434 }, { segs: [['+2 Strength', GG], ['    ', null], ['+1 Agility', GG], ['    ', null], ['+2 Stamina', GG], ['    ', null], ['+3 Intellect', GG], ['    ', null], ['+2 Spirit', GG]], font: `700 24px ${F}`, y: 386 },
    { segs: [['+' + HPG + ' Health', HPC[1]], ['      ', null], ['+' + MPG + ' Mana', MPC[1]]], font: `700 28px ${F}`, y: 340 }, { segs: [['Level 20', TGOLD]], font: `700 104px ${BIG}`, y: 268 }];
  S.dw ||= {};
  lines.forEach((L, j) => { const Lt = clamp((L.y + 10 - yf) / 55); if (Lt > .5 && S.dw[j] == null) { S.dw[j] = t; tsnd(j === 3 ? 'DW.sun' : 'DW.lit', j); if (j === 3) lp({ kind: 'flash', x: TCX, y: L.y - 34, s: 380, life: .8, rgb: '255,190,110', a: .5 }); }
    const w8 = S.dw[j] == null ? 0 : clamp((t - S.dw[j] - .35) / .8), xs = segLayout(L.segs, L.font), wd = tw(L.segs.map(s => s[0]).join(''), L.font);
    if (Lt > 0 && Lt < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; for (let q = 0; q < 4; q++) lglow(TCX - wd / 2 + wd * (q + .5) / 4, L.y, j === 3 ? 90 : 50, '255,180,100', .5 * Math.sin(Math.PI * Lt)); ctx.restore(); }
    L.segs.forEach((s, q) => { if (!s[1]) return; const col = Lt < 1 ? mixC('#1b2136', '#ffd08a', Lt) : mixC('#ffd08a', s[1], w8); txt(s[0], xs[q], L.y, L.font, col, 'left', bg); }); });
  ctx.globalAlpha = 1; }

// ---------- 4. Heartbeat reveal ----------
const HBT = (() => { let c = IT + .25; const r = [c]; [.52, .48, .44, .41, .38, .35, .32].forEach(d => { c += d; r.push(c); }); return r; })();
function titleHeart(t, key) { const u = t - IT, HOLD = 5.0; if (u < -.05) return; const out = tFade(t, HOLD); if (out <= 0) return; ctx.globalAlpha = out;
  const C = [TCX, 262]; let lift = 0; HBT.forEach(b => { if (t > b) lift += .22 * Math.exp(-(t - b) * 6); });
  fullBack(Math.max(0, .7 * clamp(u / .3) - lift), '8,3,6');
  const pos = [[0, 0], null].concat([150, 120, 90, 60, 30].map(a => [300 * Math.cos(a * Math.PI / 180), 178 * Math.sin(a * Math.PI / 180)]), [[0, 248]]);
  const RC = '255,175,165';
  HBT.forEach((b, k) => { const big = k === 5, last = k === 7; at(key + '.lb' + k, b, () => tsnd('HB.lub', k)); at(key + '.db' + k, b + .17, () => tsnd('HB.dub', k)); at(key + '.nt' + k, b + .08, () => tsnd(last ? 'HB.end' : 'HB.note', k));
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    for (const [d, R, w, a0] of [[0, last ? 760 : 520, big || last ? 5 : 3, .75], [.17, last ? 520 : 340, 2, .4]].concat(big ? [[.08, 600, 3, .5]] : [])) { const v = (t - b - d) / .75; if (v <= 0 || v >= 1) continue; const rx = 30 + R * eOut(v), a = a0 * Math.pow(1 - v, 1.5);
      ctx.strokeStyle = `rgba(${last ? '255,211,106' : RC},${a * .3})`; ctx.lineWidth = w * 4; ctx.beginPath(); ctx.ellipse(C[0], C[1], rx, rx * .56, 0, 0, 7); ctx.stroke();
      ctx.strokeStyle = `rgba(255,240,235,${a})`; ctx.lineWidth = w; ctx.beginPath(); ctx.ellipse(C[0], C[1], rx, rx * .56, 0, 0, 7); ctx.stroke(); }
    ctx.restore(); });
  // the items: each revealed on its beat, then throbbing gently with every later beat
  const throbAfter = k0 => { let s = 0; HBT.forEach((b, k) => { if (k > k0 && t > b) s += .06 * Math.exp(-(t - b) * 10); }); return s; };
  const item = (k, x, y, draw) => { const R = HBT[k] + .08, v = clamp((t - R) / .28); if (v <= 0) return; at(key + '.fl' + k, R, () => lp({ kind: 'flash', x, y: y - 14, s: k ? 110 : 260, life: .45, rgb: k === 7 ? '255,211,106' : RC, a: .6 }));
    const sc = 1 + .4 * (1 - eOut(v)) + throbAfter(k); ctx.save(); ctx.translate(x, y); ctx.scale(sc, sc); ctx.globalAlpha *= Math.min(1, v * 3); draw(); ctx.restore(); };
  const stat = (it, glow) => () => { if (glow) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, -14, 60, it.rgb, .35); ctx.restore(); } txt('+' + it.g, 0, 0, `700 ${it.tal ? 44 : 38}px ${F}`, it.col, 'center'); txt(it.w.toUpperCase(), 0, 24, `600 13px ${F}`, it.tal ? TGOLD : '#d8cfba', 'center', 1, '3px'); };
  item(0, C[0], C[1] + 24, () => txt('Level 20', 0, 0, `700 86px ${BIG}`, TGOLD, 'center'));
  item(1, C[0] - 300, C[1] - 46, stat(CINE[0])); item(1, C[0] + 300, C[1] - 46, stat(CINE[1]));
  TROWS.forEach((r, i) => item(i + 2, C[0] + pos[i + 2][0], C[1] + pos[i + 2][1] + 50, stat(CINE[i + 2], i === TBIG)));
  item(7, C[0], C[1] + 318, stat(CINE[7], true));
  ctx.globalAlpha = 1; }

// ---------- 5. Depth fly-through ----------
function titleDepth(t, key) { const u = t - IT, HOLD = 4.9; if (u < -.05) return; const out = tFade(t, HOLD); if (out <= 0) return; ctx.globalAlpha = out;
  fullBack(.88 * clamp(u / .25), '3,3,6'); const C = [TCX, 318];
  const items = [{ segs: [['Level 20', TGOLD]], font: `700 86px ${BIG}`, P: [0, -112] }, { segs: [['Health ', '#e2dac6'], ['+' + HPG, HPC[1]]], font: `700 30px ${F}`, P: [-280, -24] }, { segs: [['Mana ', '#e2dac6'], ['+' + MPG, MPC[1]]], font: `700 30px ${F}`, P: [280, -24] }]
    .concat(TROWS.map((r, i) => ({ segs: [[r.n + ' ', '#e2dac6'], ['+' + r.g, GG]], font: `700 31px ${F}`, P: [[-420, -210, 0, 210, 420][i], 66], big: i === TBIG })), [{ segs: [['+1 Talent point', TGOLD]], font: `800 34px ${F}`, P: [0, 150] }]);
  const T0 = i => IT + .25 + i * .28, PH1 = .45, PH2 = .3, lastLand = T0(items.length - 1) + PH1 + PH2;
  const zAt = s => s < PH1 ? 14 * Math.pow(.42 / 14, (s / PH1) ** 2) : .42 + .58 * eOut(clamp((s - PH1) / PH2));
  // a corridor of thin gold frames rushing past while things fly
  const win = clamp((t - IT - .1) / .3) * (1 - clamp((t - lastLand + .2) / .5));
  if (win > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; for (let q = 0; q < 7; q++) { const ph = (t * .9 + q / 7) % 1, z = .5 + 11.5 * (1 - ph) ** 2, a = .32 * win * clamp(ph * 3) * clamp((z - .5) / .8); if (a < .01) continue;
      ctx.strokeStyle = `rgba(255,211,106,${a})`; ctx.lineWidth = 1.5; ctx.strokeRect(C[0] - 560 / z, C[1] - 300 / z, 1120 / z, 600 / z); } ctx.restore(); }
  const drawAt = (it, z, a) => { const x = C[0] + it.P[0] / z, y = C[1] + it.P[1] / z, xs = segLayout(it.segs, it.font).map(v => v - TCX); ctx.save(); ctx.translate(x, y); ctx.scale(1 / z, 1 / z); it.segs.forEach((s, q) => txt(s[0], xs[q], 0, it.font, s[1], 'left', a)); ctx.restore(); };
  items.forEach((it, i) => { const s = t - T0(i); at(key + '.ps' + i, T0(i) + PH1 * .85, () => tsnd('DF.pass', i)); at(key + '.ld' + i, T0(i) + PH1 + PH2 * .55, () => { tsnd('DF.land', i); lp({ kind: 'flash', x: C[0] + it.P[0], y: C[1] + it.P[1] - 10, s: i ? 90 : 240, life: .4, rgb: i === items.length - 1 ? '255,211,106' : '255,240,210', a: .55 }); });
    if (s < 0) return; const z = zAt(s), a = s < PH1 ? clamp(s / PH1 * 4) : 1;
    if (s < PH1 + .15) for (const [d, aa] of [[.05, .3], [.1, .14]]) if (s - d > 0) drawAt(it, zAt(s - d), a * aa);
    if (z < .9) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(C[0] + it.P[0] / z, C[1] + it.P[1] / z - 12 / z, 120 / z, '255,225,170', .35 * (1 - z) / .58); ctx.restore(); }
    drawAt(it, z, a);
    if (it.big && t > lastLand) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const br = .5 + .5 * Math.sin((t - lastLand) * 4.2); lglow(C[0] + it.P[0], C[1] + it.P[1] - 9, 70, GGR, .2 + .2 * br); ctx.restore(); } });
  ctx.globalAlpha = 1; }

// ---------- 6. Kinetic type ----------
function titleKinetic(t, key) { const u = t - IT, HOLD = 5.6; if (u < -.05) return; const out = tFade(t, HOLD); if (out <= 0) return; ctx.globalAlpha = out;
  fullBack(.88 * clamp(u / .2), '5,5,8');
  // the LEVEL 20 lockup
  const f1 = `900 68px ${F}`, f2 = `700 150px ${BIG}`, wL = tw('LEVEL', f1), w20 = tw('20', f2), tot = wL + 20 + w20, xL = TCX - tot / 2, BY = 222, L0 = IT + .1;
  const lv = clamp((t - L0) / .24); at(key + '.l1', L0 + .18, () => tsnd('KT.lock', 0)); if (lv > 0) txt('LEVEL', xL - 900 * (1 - eBack(lv)), BY - 6, f1, '#efe6d0', 'left');
  const dv = (t - L0 - .2) / .2, land = L0 + .4; at(key + '.l2', land, () => { tsnd('KT.drop'); lp({ kind: 'flash', x: xL + wL + 20 + w20 / 2, y: BY - 50, s: 220, life: .4, rgb: '255,211,106', a: .6 }); });
  const shake = t > land ? 7 * Math.exp(-(t - land) * 16) * Math.sin((t - land) * 70) : 0; ctx.save(); ctx.translate(0, shake);
  if (dv > 0) { const y = dv < 1 ? BY - 260 * (1 - eIn(dv)) : BY - 12 * Math.exp(-(t - land) * 14) * Math.abs(Math.sin((t - land) * 26)); txt('20', xL + wL + 20, y, f2, TGOLD, 'left'); }
  const sv = eOut(clamp((t - L0 - .45) / .3)); ctx.fillStyle = TGOLD; ctx.fillRect(xL, BY + 18, tot * sv, 6);
  // the grid the words lock into
  const colX = [TCX - 326, TCX + 50], rowY = r => 300 + r * 48, slot = i => [colX[i % 2], rowY(Math.floor(i / 2))];
  const fW = s => `900 ${s}px ${F}`, fG = s => `800 ${s}px ${F}`;
  CINE.slice(0, 7).forEach((it, i) => { const t0 = IT + .78 + i * .42, s = t - t0; if (s < 0) return; const dir = i % 2 ? -1 : 1, W = it.w.toUpperCase(), G = '+' + it.g;
    const wb = tw(W, fW(92)), wg = tw(G, fG(118)), bx = TCX - (wb + 30 + wg) / 2, by = 612, [sx, sy] = slot(i), sW = 26, sG = 30, wgS = tw(G, fG(sG));
    at(key + '.w' + i, t0, () => tsnd('KT.slide', i)); at(key + '.d' + i, t0 + .3, () => tsnd('KT.drop')); at(key + '.k' + i, t0 + .66, () => tsnd('KT.lock', i + 1));
    if (s < .42) { const k = clamp(s / .22); txt(W, bx + dir * 1000 * (1 - eBack(k)), by, fW(92), '#efe6d0', 'left');
      ctx.fillStyle = TGOLD; ctx.fillRect(bx, by + 16, wb * eOut(clamp((s - .08) / .16)), 7);
      const kd = clamp((s - .12) / .18); if (kd > 0) { const y = kd < 1 ? by - 300 * (1 - eIn(kd)) : by - 10 * Math.exp(-(s - .3) * 18) * Math.abs(Math.sin((s - .3) * 30)); txt(G, bx + wb + 30, y, fG(118), it.col, 'left'); } }
    else if (s < .66) { const m = eInOut((s - .42) / .24), sz = 92 + (sW - 92) * m, gz = 118 + (sG - 118) * m;
      txt(W, lerp(bx, sx, m), lerp(by, sy, m), fW(sz), '#efe6d0', 'left'); txt(G, lerp(bx + wb + 30, sx + 270 - wgS, m), lerp(by, sy + 1, m), fG(gz), it.col, 'left');
      ctx.fillStyle = `rgba(255,211,106,${1 - m})`; ctx.fillRect(lerp(bx, sx, m), lerp(by + 16, sy + 6, m), wb * (1 - m * .8), 7 * (1 - m) + 1); }
    else { const k = Math.exp(-(s - .66) * 12); ctx.fillStyle = TGOLD; ctx.fillRect(sx - 14, sy - 19, 4, 22); txt(W, sx, sy, fW(sW), '#efe6d0', 'left'); txt(G, sx + 270, sy + 1, fG(sG), it.col, 'right');
      if (k > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(sx + 130, sy - 8, 110, it.big ? '255,211,106' : '255,240,210', .3 * k); ctx.restore(); }
      if (it.big) { const br = .5 + .5 * Math.sin((s - .66) * 4.2); ctx.fillStyle = `rgba(255,211,106,${.5 + .5 * br})`; ctx.fillRect(sx - 14, sy - 19, 4, 22); ctx.fillRect(sx + 278, sy - 19, 4, 22); } } });
  // the talent point: a gold slab slides in under the grid and locks
  const tT = IT + .78 + 7 * .42, tv = clamp((t - tT) / .26); at(key + '.t1', tT + .2, () => { tsnd('KT.lock', 9); tsnd('KT.end'); lp({ kind: 'flash', x: TCX, y: 510, s: 260, life: .5, rgb: '255,211,106', a: .6 }); });
  if (tv > 0) { const x = TCX - 290 - 1000 * (1 - eBack(tv)); ctx.fillStyle = TGOLD; ctx.fillRect(x, 490, 580, 44); txt('+1 TALENT POINT', x + 290, 521, `900 27px ${F}`, '#1a1208', 'center', 1, '3px'); }
  ctx.restore(); ctx.globalAlpha = 1; }

const CNS = {
  'MC.cut': [(i = 0) => { tone(52, .45, .5); tone(104, .22, .2, 'triangle'); tone([262, 294, 330, 392, 440, 523, 587, 659][i % 8], .55, .06, 'triangle'); noise(.05, .1, 260, .8); }, .12],
  'MC.final': [() => { tone(44, 1, .55); [262, 392, 523, 659].forEach((f, k) => tone(f, 1.5, .05, 'sine', k * .03)); }, .12],
  'ES.gather': [(j = 0) => { tone(PENT[j % 8] * 2, .6, .02, 'sine', 0, 1.5); }, .015],
  'ES.catch': [(j = 0) => { tone(90, .35, .32, 'triangle'); tone(PENT[(j + 2) % 8] * 2, .9, .05, 'sine', .02); tone(PENT[(j + 2) % 8] * 3, .6, .02, 'sine', .05); }, .09],
  'DW.open': [() => { tone(131, 1.4, .05, 'sine', 0, 1.5); tone(196, 1.2, .03, 'sine', .1, 1.5); }, .03],
  'DW.lit': [(j = 0) => { const f = PENT[(j + 3) % 8] * 2; tone(f, 1.1, .05, 'sine'); tone(f * 2, .6, .015, 'sine', .01); }, .04],
  'DW.sun': [() => { [392, 494, 587, 784].forEach((f, k) => tone(f, 1.7, .05, 'sine', k * .04)); tone(98, 1.2, .15, 'triangle'); }, .1],
  'HB.lub': [(k = 0) => { tone(52 + k * 1.5, .2, .6); tone(104, .12, .22, 'triangle'); }, .12],
  'HB.dub': [() => { tone(46, .16, .42); }, .08],
  'HB.note': [(k = 0) => { tone(PENT[k % 8] * 2, .5, .05, 'sine'); }, .035],
  'HB.end': [() => { [523, 659, 784, 1047].forEach((f, k) => tone(f, 1.3, .05, 'sine', k * .05)); tone(65, .6, .3); }, .1],
  'DF.pass': [(i = 0) => { tone(PENT[i % 8], .35, .08, 'triangle', 0, 1.25); tone(PENT[i % 8] * 2, .25, .03, 'sine', 0, 1.25); }, .06],
  'DF.land': [(i = 0) => { tone(70, .18, .35); tone(PENT[(i + 3) % 8] * 2, .3, .04, 'triangle'); }, .08],
  'KT.slide': [(i = 0) => { tone(PENT[i % 8] * 1.5, .08, .05, 'triangle', 0, 1.3); }, .03],
  'KT.drop': [() => { tone(60, .25, .55); tone(120, .12, .2, 'triangle'); noise(.04, .12, 300, .9); }, .12],
  'KT.lock': [(i = 0) => { tone([880, 988, 1047, 1175][i % 4], .06, .03, 'triangle'); tone(140, .05, .12); }, .03],
  'KT.end': [() => { [392, 523, 659, 784].forEach((f, k) => tone(f, 1.2, .05, 'triangle', k * .03)); tone(65, .5, .3); }, .1],
};
const TDESC0 = 'Plays after the XP bar\u2019s heartbeat blast (big moment M: the chunks fade off). \u201cSkip to the title\u201d starts right at the stats. ';
const OPTS = {
  A: makeX('A', 'A. Montage cuts', TDESC0 + 'The screen goes black and letterbox bars close in. Then hard cuts like a film trailer: one gain per cut filling the screen (HEALTH +59, MANA +35, each stat), a deep hit and a slight push-in on each, a flash on the cut; the biggest gain and the talent point hold longer with a film flare. The last cut pulls back to \u201cLevel 20\u201d over a credits layout of everything you gained.', { chunks: chunksFade, title: titleMontage, hold: 6.1, len: 11.4 }),
  B: makeX('B', 'B. Ember script', TDESC0 + 'Embers drift in from the bottom corners of the screen on curving paths and gather into the shape of each line in turn: \u201cLevel 20\u201d first, then Health and Mana, the stats, the talent point. When a line is complete it catches: it burns coal-orange and flickers, sheds a few embers, and slowly cools to its colours (gold, green, blue).', { chunks: chunksFade, title: titleEmber, hold: 5.8, len: 11.2 }),
  C: makeX('C', 'C. Dawn sweep', TDESC0 + 'Night falls over the screen with a horizon line across it; the gains and \u201cLevel 20\u201d stand dark above it. The dawn\u2019s tight ball of warm light rises out of the horizon and the sky warms; the light climbs and lights each line as it passes, bottom up (talent point, stats, Health and Mana), each warm gold first then its own colour, with a soft bell; \u201cLevel 20\u201d is lit last with a chord.', { chunks: chunksFade, title: titleDawn, hold: 5.4, len: 10.8 }),
  D: makeX('D', 'D. Heartbeat reveal', TDESC0 + 'The heart keeps beating after the blast, faster each time. On each lub-dub a ring of light goes out from the middle and reveals the next thing where it passes: \u201cLevel 20\u201d, then Health and Mana either side, then the stats in an arc below; everything already shown throbs gently with every beat. The biggest gain gets a double ring; the last, fastest beat sends a gold ring out and reveals the talent point.', { chunks: chunksFade, title: titleHeart, hold: 5.0, len: 10.4 }),
  E: makeX('E', 'E. Depth fly-through', TDESC0 + 'The screen goes dark and you fly forward through a corridor of thin gold frames. Each line rushes out of the distance toward you, huge as it passes, then settles into its place around \u201cLevel 20\u201d with a soft knock: Level 20 first, Health and Mana either side, the stats in a row, the talent point last. The biggest gain keeps a soft green glow.', { chunks: chunksFade, title: titleDepth, hold: 4.9, len: 10.2 }),
  F: makeX('F', 'F. Kinetic type', TDESC0 + 'Trailer-style motion graphics: \u201cLEVEL\u201d slides in and locks, a huge gold \u201c20\u201d drops onto it with a heavy knock and a gold bar wipes under them. Then each gain in turn: its word slides across the bottom of the screen in giant bold type with a gold underline, the number drops next to it with weight, and the pair shrinks and locks into a tight two-column block under the title. Last, a gold \u201c+1 TALENT POINT\u201d slab slides in and locks.', { chunks: chunksFade, title: titleKinetic, hold: 5.6, len: 11 }),
};
const TPAGE = 'E,F'.split(','); for (const k of Object.keys(OPTS)) if (!TPAGE.includes(k)) delete OPTS[k];
