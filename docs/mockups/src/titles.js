// ---------- tenth-level stat TITLE screens (pitch 2, 2026-12-18): mid-screen "Level 20" + the gains ----------
// every option is its own scene after the XP bar's blast (big moment M: chunks fade off); IT = the info starts
const TCX = VW / 2;
const TROWS = STATS.slice(0, 5).map(([n, , a, b]) => ({ n, a, b, g: b - a }));
const TBIG = 3;                         // Intellect +3: the biggest gain (lit hairlines)
const TGOLD = '#ffd36a', TGW = '255,225,140';
const HPG = HP[1] - HP[0], MPG = MP[1] - MP[0];
const tFade = (t, hold) => 1 - clamp((t - IT - hold) / .5);
function tBack(cx, cy, r, a) { if (a <= 0) return; const g = ctx.createRadialGradient(cx, cy, 0, cx, cy, r); g.addColorStop(0, `rgba(0,0,0,${.66 * a})`); g.addColorStop(.6, `rgba(0,0,0,${.4 * a})`); g.addColorStop(1, 'rgba(0,0,0,0)'); ctx.fillStyle = g; ctx.fillRect(cx - r, cy - r, r * 2, r * 2); }
// the locked lit hairlines (small sheet, round 7 D) beside one row, at any two x's
function sideLights(xL, xR, y, h, t, T0) { const v = clamp((t - T0) / .2); if (v <= 0) return; const br = .5 + .5 * Math.sin((t - T0) * Math.PI * 2 / 1.5 - Math.PI / 2);
  ctx.save(); ctx.fillStyle = `rgba(${TGW},${(.55 + .45 * br) * v})`; ctx.fillRect(xL - 2, y - h / 2, 4, h); ctx.fillRect(xR - 2, y - h / 2, 4, h);
  for (const [x, d] of [[xL, 1], [xR, -1]]) { const g = ctx.createLinearGradient(x, 0, x + d * 40, 0); g.addColorStop(0, `rgba(${TGW},${(.35 + .3 * br) * v})`); g.addColorStop(1, `rgba(${TGW},0)`); ctx.fillStyle = g; ctx.fillRect(Math.min(x, x + d * 40), y - h / 2, 40, h); }
  ctx.globalCompositeOperation = 'lighter'; lglow(xL, y, 28 + 10 * br, TGW, (.6 + .4 * br) * v); lglow(xR, y, 28 + 10 * br, TGW, (.6 + .4 * br) * v); ctx.restore(); }
// a gain slams in: 1.8x to 1 over .12 s
function slamTxt(s, x, y, t, T, font, col, align = 'right', k = 1.8) { const v = clamp((t - T) / .12); if (v <= 0) return; const sc = 1 + (k - 1) * (1 - eIn(v)); ctx.save(); ctx.translate(x, y); ctx.scale(sc, sc); txt(s, 0, 0, font, col, align, Math.min(1, .4 + v)); ctx.restore(); }
const joltAt = (t, T, a = 3) => t >= T && t < T + .1 ? a * Math.sin((t - T) * 90) * (1 - (t - T) / .1) : 0;
const hopArrow = (x, y, t, T) => { const v = clamp((t - T) / .15); if (v <= 0) return; ctx.save(); ctx.globalAlpha *= v; arrowUp(x, y - 3 * Math.sin(Math.PI * v), 6, GG); ctx.restore(); };
// typewriter timing: rows one after another, a name typed .028 s a letter, then .085 s a point, a beat after each
function typePlan(R0) { const rows = []; let c = R0; TROWS.forEach(r => { const nameT = c, s0 = c + r.n.length * .028 + .05, s1 = s0 + r.g * .085; rows.push({ nameT, s0, s1 }); c = s1 + .16; }); return { rows, talT: c + .12 }; }
// wave timing: every row's values count together; the gains slam one after another
const TT_NAMES = ['Health', 'Mana'];

// ---------- 1. Big typewriter: the small sheet's typewriter, scaled up mid-screen ----------
function titleType(t, key) { const u = t - IT, HOLD = 6.2; if (u < -.05) return; const out = tFade(t, HOLD); if (out <= 0) return; ctx.globalAlpha = out;
  const W = 560, x0 = TCX - W / 2, top = 112, cy = 290; tBack(TCX, cy, 460, clamp(u / .3));
  // the sheet itself: dark panel, gold hairline
  const pa = clamp(u / .18); ctx.save(); ctx.globalAlpha *= pa; ctx.fillStyle = 'rgba(10,10,14,.9)'; ctx.beginPath(); ctx.roundRect(x0, top, W, 404, 10); ctx.fill(); ctx.strokeStyle = 'rgba(255,211,106,.35)'; ctx.lineWidth = 1; ctx.stroke(); ctx.restore();
  // "Level 20" typed key by key, the 20 struck hard
  const TF = `700 60px ${BIG}`, title = 'Level 20', tx = TCX - tw(title, TF) / 2, ty = top + 70, K0 = IT + .15, KG = .075;
  const nk = clamp(Math.floor((t - K0) / KG) + 1, 0, title.length);
  for (let q = 0; q < title.length; q++) at(key + '.tk' + q, K0 + q * KG, () => { if (q >= 6) { tsnd('T7b.strike', q); tsnd('TT.big'); lp({ kind: 'flash', x: tx + tw(title.slice(0, q + 1), TF) - 15, y: ty - 22, s: 150, life: .4, rgb: '255,211,106', a: .7 }); } else if (title[q] !== ' ') tsnd('TT.key', q); });
  const lastK = K0 + 7 * KG, kick = t > lastK ? Math.exp(-(t - lastK) * 9) : 0;
  ctx.save(); ctx.translate(0, 3 * kick); txt(title.slice(0, nk), tx, ty, TF, TGOLD); ctx.restore();
  if (kick > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(TCX + 40, ty - 22, 160, '255,190,60', .45 * kick); ctx.restore(); }
  // the hairline under it types out with the carriage return
  const hl = eOut(clamp((t - lastK - .1) / .25)); ctx.fillStyle = `rgba(255,211,106,${.5 * hl})`; ctx.fillRect(TCX - 230 * hl, ty + 20, 460 * hl, 1);
  at(key + '.cr', lastK + .1, () => tsnd('T17.slide'));
  // health + mana: typed, counted in strikes of 6, the gains slam
  const HM0 = lastK + .35, hmY = ty + 62;
  [[HP, HPC, 'Health', x0 + 40], [MP, MPC, 'Mana', TCX + 30]].forEach(([V, C, nm, x], j) => { const T0 = HM0 + j * .12; if (t < T0) return;
    const nn = clamp(Math.floor((t - T0) / .028) + 1, 0, nm.length); txt(nm.slice(0, nn), x, hmY, `600 19px ${F}`, '#e2dac6');
    const c0 = T0 + nm.length * .028 + .05, cnt = V[0] + Math.round((V[1] - V[0]) * clamp((t - c0) / .55)); for (let p = 0; p < 6; p++) at(key + '.hm' + j + p, c0 + p * .11, () => tsnd('T7b.strike', p + j));
    if (t >= c0) txt(fmt(cnt), x + 150, hmY, `700 20px ${F}`, t < c0 + .55 ? '#fff' : C[1], 'right');
    slamTxt('+' + (V[1] - V[0]), x + 225, hmY + joltAt(t, c0 + .67), t, c0 + .55, `800 20px ${F}`, C[1]); at(key + '.hs' + j, c0 + .67, () => tsnd('T20.thud', j)); });
  ctx.fillStyle = `rgba(255,211,106,${.28 * clamp((t - HM0 - .7) / .2)})`; ctx.fillRect(x0 + 30, hmY + 18, W - 60, 1);
  // the stat rows, typed one after another
  const P = typePlan(HM0 + 1.05), rowY = i => hmY + 54 + i * 34, nX = x0 + 40, vX = x0 + W - 150, gX = x0 + W - 70; let cur = null;
  TROWS.forEach((r, i) => { const R = P.rows[i]; if (t < R.nameT) return; const y = rowY(i) + joltAt(t, R.s1 + .12);
    const nn = clamp(Math.floor((t - R.nameT) / .028) + 1, 0, r.n.length); for (let q = 0; q < r.n.length; q += 2) at(key + '.n' + i + q, R.nameT + q * .028, () => tsnd('TT.key', q + i));
    txt(r.n.slice(0, nn), nX, y, `600 20px ${F}`, '#e2dac6'); if (nn < r.n.length) cur = [nX + tw(r.n.slice(0, nn), `600 20px ${F}`) + 3, y];
    if (t >= R.s0) { const p = clamp(Math.floor((t - R.s0) / .085) + 1, 0, r.g), pop = t < R.s1 + .05 ? 1 + .3 * Math.exp(-((t - R.s0) % .085) * 30) : 1;
      for (let q = 1; q <= r.g; q++) at(key + '.p' + i + q, R.s0 + (q - 1) * .085, () => tsnd('T7b.strike', q + i));
      ctx.save(); ctx.translate(vX, y); ctx.scale(pop, pop); txt(String(r.a + p), 0, 0, `700 23px ${F}`, t < R.s1 + .05 ? '#fff' : GG, 'right'); ctx.restore();
      if (t < R.s1) cur = [vX + 6, y]; }
    slamTxt('+' + r.g, gX, y, t, R.s1, `800 22px ${F}`, GG); at(key + '.s' + i, R.s1 + .12, () => tsnd('T20.thud', i)); hopArrow(gX + 16, y - 4, t, R.s1 + .14);
    if (i === TBIG) sideLights(x0, x0 + W, y - 7, 30, t, P.rows[4].s1 + .1); });
  // the talent point: typed in gold, struck hard, with a chord
  const tT = P.talT, tY = rowY(5) + 14; if (t >= tT) { const s = '+1 Talent point', nn = clamp(Math.floor((t - tT) / .04) + 1, 0, s.length); ctx.fillStyle = `rgba(255,211,106,${.3 * clamp((t - tT) / .15)})`; ctx.fillRect(x0 + 30, tY - 30, W - 60, 1);
    for (let q = 0; q < s.length; q += 2) at(key + '.tl' + q, tT + q * .04, () => tsnd('TT.key', q));
    const done = tT + s.length * .04, k2 = t > done ? Math.exp(-(t - done) * 7) : 0; at(key + '.td', done, () => { tsnd('T7b.strike', 3); tsnd('T17.tal'); lp({ kind: 'flash', x: TCX, y: tY - 8, s: 120, life: .45, rgb: '255,211,106', a: .7 }); });
    txt(s.slice(0, nn), TCX - tw(s, `800 24px ${F}`) / 2, tY, `800 24px ${F}`, TGOLD); if (nn < s.length) cur = [TCX - tw(s, `800 24px ${F}`) / 2 + tw(s.slice(0, nn), `800 24px ${F}`) + 3, tY];
    if (k2 > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(TCX, tY - 8, 140, '255,190,60', .4 * k2); ctx.restore(); } }
  // the cursor block follows the typing (gone at the end)
  if (!cur && t < lastK) cur = [tx + tw(title.slice(0, nk), TF) + 4, ty]; if (cur && Math.floor(t * 8) % 2 === 0) { ctx.fillStyle = 'rgba(255,240,200,.85)'; ctx.fillRect(cur[0], cur[1] - 18, 9, 20); }
  ctx.globalAlpha = 1; }

// ---------- 2. Hairline columns: two tall gold light columns frame the title; every gain flares them at its row ----------
function titleCols(t, key) { const u = t - IT, HOLD = 4.6; if (u < -.05) return; const out = tFade(t, HOLD); if (out <= 0) return; ctx.globalAlpha = out;
  const xL = TCX - 250, xR = TCX + 250, cTop = 104, cBot = 520, cy = 300; tBack(TCX, cy, 440, clamp(u / .3));
  // the columns grow down from the top, a bright head leading
  const g = eOut(clamp(u / .4)), yb = cTop + (cBot - cTop) * g; at(key + '.ri', IT, () => tsnd('TT.rise'));
  const rows = [{ y: 238, gain: true, hm: true }].concat(TROWS.map((r, i) => ({ y: 286 + i * 36 }))), talY = 486;
  // flares: [y, time, width k, rgb]
  const S0 = IT + 1.05, GAP = .2, fl = [[rows[0].y - 7, S0, 1, '120,230,140']]; TROWS.forEach((r, i) => fl.push([rows[i + 1].y - 7, S0 + (i + 1) * GAP, i === TBIG ? 2.2 : 1, TGW]));
  const TT = S0 + 6 * GAP + .3;
  ctx.save(); ctx.globalCompositeOperation = 'lighter';
  for (const x of [xL, xR]) { const lg = ctx.createLinearGradient(0, cTop, 0, yb); lg.addColorStop(0, `rgba(${TGW},0)`); lg.addColorStop(.15, `rgba(${TGW},.55)`); lg.addColorStop(1, `rgba(${TGW},.9)`); ctx.fillStyle = lg; ctx.fillRect(x - 1.5, cTop, 3, yb - cTop);
    const sg = ctx.createLinearGradient(x - 14, 0, x + 14, 0); sg.addColorStop(0, `rgba(${TGW},0)`); sg.addColorStop(.5, `rgba(${TGW},.14)`); sg.addColorStop(1, `rgba(${TGW},0)`); ctx.fillStyle = sg; ctx.fillRect(x - 14, cTop + 20, 28, yb - cTop - 20);
    if (g < 1) lglow(x, yb, 40, TGW, .9 * (1 - g * .5)); }
  // the light runs inward along the title line and meets in the middle: the title lights
  const TY = 180, mT = IT + .42, mv = (t - mT) / .22;
  if (mv > 0 && mv < 1.4) { const e = eIn(clamp(mv)), a = mv < 1 ? 1 : 1 - (mv - 1) / .4; lstreak(xL, TY - 20, xL + (TCX - xL) * e, TY - 20, 10, a, TGW); lstreak(xR, TY - 20, xR - (xR - TCX) * e, TY - 20, 10, a, TGW); }
  at(key + '.mt', mT + .22, () => { tsnd('TT.big'); lp({ kind: 'flash', x: TCX, y: TY - 22, s: 300, life: .5, rgb: '255,211,106', a: .8 }); for (let q = 0; q < 24; q++) { const a = rnd(0, 6.283); lp({ x: TCX + rnd(-150, 150), y: TY - 22, vx: Math.cos(a) * rnd(120, 360), vy: Math.sin(a) * rnd(60, 200), drag: 1.8, life: rnd(.5, .9), s: rnd(3, 4.5), rgb: q % 2 ? TGW : '255,250,230' }); } });
  // flares
  fl.forEach(([y, T, k, rgb], j) => { at(key + '.fl' + j, T, () => tsnd('TT.flare', j + (k > 1 ? 2 : 0))); const v = t - T; if (v < 0) return;
    const keep = k > 1 && T < TT ? .55 + .45 * (.5 + .5 * Math.sin(v * Math.PI * 2 / 1.5)) : 0, a = Math.max(Math.exp(-v * 4), keep * clamp(v / .3)); if (a < .02) return; const h = 26 * k;
    for (const [x, d] of [[xL, 1], [xR, -1]]) { ctx.fillStyle = `rgba(${rgb},${.95 * a})`; ctx.fillRect(x - 2.5 * k, y - h / 2, 5 * k, h); lglow(x, y, 34 * k, rgb, .9 * a);
      const L = (60 + 30 * k) * (v < .25 ? eOut(v / .25) : 1), ig = ctx.createLinearGradient(x, 0, x + d * L, 0); ig.addColorStop(0, `rgba(${rgb},${.5 * a})`); ig.addColorStop(1, `rgba(${rgb},0)`); ctx.fillStyle = ig; ctx.fillRect(Math.min(x, x + d * L), y - h / 2, L, h); } });
  // the talent point: light runs down both whole columns and they burn gold for a beat
  const tv = t - TT; if (tv > 0) { const k2 = Math.exp(-tv * 2.6), yh = cTop + (cBot - cTop) * eOut(clamp(tv / .35)); for (const x of [xL, xR]) { lstreak(x, cTop, x, yh, 14, k2, '255,211,106'); lglow(x, yh, 50, '255,211,106', k2); lglow(x, talY - 8, 70, '255,211,106', .8 * k2); } }
  ctx.restore();
  // the title
  if (t >= mT + .2) { const v = clamp((t - mT - .2) / .18), gl = Math.exp(-(t - mT - .2) * 2.2); ctx.save(); ctx.translate(TCX, TY); ctx.scale(1.12 - .12 * eOut(v), 1.12 - .12 * eOut(v));
    if (gl > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, -22, 220, '255,190,60', .38 * gl); ctx.restore(); } txt('Level 20', 0, 0, `700 68px ${BIG}`, TGOLD, 'center', v); ctx.restore(); }
  // the rows rise in, values count, gains slam as their flares fire
  const nX = xL + 44, vX = xR - 104, gX = xR - 40, R0 = IT + .7;
  const hmA = clamp((t - R0) / .2); if (hmA > 0) { const y = rows[0].y + 6 * (1 - eOut(hmA)); ctx.save(); ctx.globalAlpha *= hmA;
    txt('Health', nX, y, `600 19px ${F}`, '#e2dac6'); slamTxt('+' + HPG, nX + 140, y, t, S0 - .12, `800 20px ${F}`, HPC[1], 'right'); txt('Mana', TCX + 24, y, `600 19px ${F}`, '#e2dac6'); slamTxt('+' + MPG, gX, y, t, S0 - .12, `800 20px ${F}`, MPC[1], 'right');
    ctx.fillStyle = 'rgba(255,211,106,.25)'; ctx.fillRect(nX - 10, y + 16, gX - nX + 20, 1); ctx.restore(); }
  TROWS.forEach((r, i) => { const rv = clamp((t - R0 - .08 * (i + 1)) / .2); if (rv <= 0) return; const T = fl[i + 1][1], y = rows[i + 1].y + 6 * (1 - eOut(rv)) + joltAt(t, T); ctx.save(); ctx.globalAlpha *= rv;
    txt(r.n, nX, y, `600 20px ${F}`, '#e2dac6'); const c = cntTo(r.a, r.b, T - .3, t, .3); txt(String(c), vX, y, `700 23px ${F}`, t < T ? '#fff' : GG, 'right');
    slamTxt('+' + r.g, gX, y, t, T - .12, `800 22px ${F}`, GG); hopArrow(gX + 16, y - 4, t, T + .02); ctx.restore(); });
  if (tv > -.12) slamTxt('+1 Talent point', TCX, talY, t, TT - .12, `800 25px ${F}`, TGOLD, 'center', 1.6); at(key + '.tt', TT, () => tsnd('TT.full'));
  ctx.globalAlpha = 1; }

// ---------- 3. Snap cascade: everything snaps in (letters, then rows as a wave), then the gains slam one after another ----------
function titleSnap(t, key) { const u = t - IT, HOLD = 4.4; if (u < -.05) return; const out = tFade(t, HOLD); if (out <= 0) return; ctx.globalAlpha = out;
  const cy = 300; tBack(TCX, cy, 440, clamp(u / .25));
  const TF = `700 70px ${BIG}`, title = 'Level 20', TY = 182, tx0 = TCX - tw(title, TF) / 2, L0 = IT + .05, LG = .055; let kick = 0;
  for (let q = 0; q < title.length; q++) { if (title[q] === ' ') continue; const T = L0 + q * LG, v = clamp((t - T) / .13); const big = q >= 6;
    at(key + '.l' + q, T + .1, () => { tsnd(big ? 'T20.thud' : 'TT.snap', big ? 4 : q); if (q === 7) { tsnd('TT.big'); lp({ kind: 'flash', x: TCX, y: TY - 24, s: 300, life: .45, rgb: '255,211,106', a: .75 }); } });
    if (v <= 0) continue; const xq = tx0 + tw(title.slice(0, q), TF), dx = -44 * (1 - eBack(v)); txt(title[q], xq + dx, TY, TF, TGOLD, 'left', Math.min(1, v * 2.5)); }
  const lastL = L0 + 7 * LG + .1; if (t > lastL) { kick = Math.exp(-(t - lastL) * 3); if (kick > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(TCX, TY - 24, 220, '255,190,60', .35 * kick); ctx.restore(); } }
  const hv = eBack(clamp((t - lastL) / .16)); ctx.fillStyle = 'rgba(255,211,106,.5)'; if (t > lastL) ctx.fillRect(TCX - 220 * hv, TY + 22, 440 * hv, 1);
  // the rows snap in as one fast wave, ticks climbing the scale
  const W0 = lastL + .14, nX = TCX - 210, vX = TCX + 120, gX = TCX + 200, rowY = i => 286 + i * 36, hmY = 238;
  const snap = (i, y, draw) => { const T = W0 + i * .05, v = clamp((t - T) / .12); at(key + '.w' + i, T + .06, () => tsnd('TT.snap', i + 8)); if (v <= 0) return; ctx.save(); ctx.globalAlpha *= Math.min(1, v * 2.5); ctx.translate(-34 * (1 - eBack(v)), 0); draw(y); ctx.restore(); };
  // then the gains slam one after another, each swapping its value to the new one (green), rising pitch
  const G0 = W0 + 7 * .05 + .25, GG2 = .15, slamT = j => G0 + j * GG2;
  snap(0, hmY, y => { y += joltAt(t, slamT(0) + .12); txt('Health', nX, y, `600 19px ${F}`, '#e2dac6'); txt(fmt(t < slamT(0) + .12 ? HP[0] : HP[1]), nX + 130, y, `700 20px ${F}`, t < slamT(0) + .12 ? '#fff' : HPC[1], 'right');
    txt('Mana', TCX + 20, y, `600 19px ${F}`, '#e2dac6'); txt(fmt(t < slamT(0) + .12 ? MP[0] : MP[1]), TCX + 135, y, `700 20px ${F}`, t < slamT(0) + .12 ? '#fff' : MPC[1], 'right');
    slamTxt('+' + HPG, nX + 190, y, t, slamT(0), `800 20px ${F}`, HPC[1]); slamTxt('+' + MPG, gX, y, t, slamT(0), `800 20px ${F}`, MPC[1]); ctx.fillStyle = 'rgba(255,211,106,.25)'; ctx.fillRect(nX - 10, y + 16, gX - nX + 20, 1); });
  TROWS.forEach((r, i) => snap(i + 1, rowY(i), y => { const T = slamT(i + 1); y += joltAt(t, T + .12); const done = t >= T + .12, pop = done ? 1 + .35 * Math.exp(-(t - T - .12) * 14) : 1;
    txt(r.n, nX, y, `600 20px ${F}`, '#e2dac6'); ctx.save(); ctx.translate(vX, y); ctx.scale(pop, pop); txt(String(done ? r.b : r.a), 0, 0, `700 23px ${F}`, done ? GG : '#fff', 'right'); ctx.restore();
    slamTxt('+' + r.g, gX, y, t, T, `800 22px ${F}`, GG); hopArrow(gX + 16, y - 4, t, T + .14); if (i === TBIG) sideLights(nX - 26, gX + 34, y - 7, 30, t, slamT(5) + .2); }));
  for (let j = 0; j < 6; j++) at(key + '.g' + j, slamT(j) + .12, () => { tsnd('T20.thud', j); if (j > 0) lp({ kind: 'flash', x: vX - 10, y: rowY(j - 1) - 8, s: 60, life: .3, rgb: GGR, a: .7 }); });
  // the talent point snaps in last, bigger, in gold, with the chord
  const tT = slamT(6) + .1; snap(6, 486, y => { if (t < tT) return; slamTxt('+1 Talent point', TCX, y, t, tT, `800 25px ${F}`, TGOLD, 'center', 1.7); ctx.fillStyle = `rgba(255,211,106,${.3 * clamp((t - tT) / .2)})`; ctx.fillRect(nX - 10, y - 30, gX - nX + 20, 1); });
  at(key + '.tl', tT + .12, () => { tsnd('T17.tal'); lp({ kind: 'flash', x: TCX, y: 478, s: 130, life: .45, rgb: '255,211,106', a: .7 }); });
  ctx.globalAlpha = 1; }

// ---------- 4. Sheet drops from the 20: the title's underline becomes the glowing edge that pulls the sheet down ----------
function titleDrop(t, key) { const u = t - IT, HOLD = 5.8; if (u < -.05) return; const out = 1 - clamp((t - IT - HOLD - .45) / .3); if (out <= 0) return; ctx.globalAlpha = out;
  const TY = 176, W = 500, x0 = TCX - W / 2, top = TY + 22; tBack(TCX, 300, 450, clamp(u / .3));
  // the title rises in
  const tv = clamp(u / .25), gl = Math.exp(-Math.max(0, u - .2) * 2.2); at(key + '.ti', IT + .2, () => tsnd('TT.big'));
  ctx.save(); ctx.translate(TCX, TY + 16 * (1 - eOut(tv))); if (gl > .02 && u > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, -22, 220, '255,190,60', .35 * gl * tv); ctx.restore(); } txt('Level 20', 0, 0, `700 68px ${BIG}`, TGOLD, 'center', tv); ctx.restore();
  // the underline draws out from the middle
  const U0 = IT + .3, uw = eOut(clamp((t - U0) / .2)), CLOSE = IT + HOLD, cl = clamp((t - CLOSE) / .3), uw2 = uw * (1 - eIn(clamp((t - CLOSE - .3) / .15)));
  at(key + '.ul', U0, () => tsnd('T18.glint'));
  // the sheet drops: height grows with the edge leading, then a spring bump; one more row for the talent
  const D0 = IT + .55, H0 = 300, tT0 = D0 + .45 + .3 + .55 + 0, P = typePlan(D0 + 1.3), TAL = P.talT, Hx = 44;
  at(key + '.dg', D0, () => tsnd('T17.grow')); at(key + '.dl', D0 + .3, () => tsnd('T17.thunk'));
  const dv = clamp((t - D0) / .3), bump = t > D0 + .3 ? 8 * Math.exp(-(t - D0 - .3) * 9) * Math.sin((t - D0 - .3) * 40) : 0;
  const tv2 = clamp((t - TAL) / .2), tb = t > TAL + .2 ? 5 * Math.exp(-(t - TAL - .2) * 10) * Math.sin((t - TAL - .2) * 40) : 0; at(key + '.tg', TAL, () => tsnd('T18.grow2'));
  let H = (H0 * eOut(dv) + bump + Hx * eOut(tv2) + tb) * (1 - eIn(cl));
  if (t >= D0 && H > 1) { ctx.save(); ctx.fillStyle = 'rgba(10,10,14,.92)'; ctx.beginPath(); ctx.roundRect(x0, top, W, H, [0, 0, 10, 10]); ctx.fill(); ctx.strokeStyle = 'rgba(255,211,106,.32)'; ctx.lineWidth = 1; ctx.stroke(); ctx.restore(); }
  // the underline = the sheet's top edge; while moving, the bottom edge glows and leads
  ctx.fillStyle = 'rgba(255,211,106,.85)'; ctx.fillRect(TCX - W / 2 * uw2, top - 1, W * uw2, 2); if (uw > 0 && uw < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(TCX - W / 2 * uw, top, 30, TGW, .8); lglow(TCX + W / 2 * uw, top, 30, TGW, .8); ctx.restore(); }
  const moving = (t >= D0 && t < D0 + .5) || (t >= TAL && t < TAL + .4) || (t >= CLOSE && t < CLOSE + .35); if (moving && H > 2) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = 'rgba(255,225,140,.9)'; ctx.fillRect(x0 + 6, top + H - 1, W - 12, 2); for (let q = 0; q < 6; q++) lglow(x0 + W * (q + .5) / 6, top + H, 34, TGW, .5); ctx.restore(); }
  if (t < D0 + .3 || cl > 0) { ctx.globalAlpha = 1; return; }
  ctx.save(); ctx.beginPath(); ctx.rect(x0, top, W, H); ctx.clip();
  // health + mana gauges at the top (the locked filling gauges, scaled)
  const R0 = D0 + .45, gy = top + 34; [[HP, HPC, 'Health', x0 + 30], [MP, MPC, 'Mana', TCX + 15]].forEach(([V, C, nm, x]) => { const gw = W / 2 - 45, f = (V[0] + (V[1] - V[0]) * eOut(clamp((t - R0) / .55))) / V[1];
    txt(nm, x, gy, `600 18px ${F}`, '#e2dac6'); txt('+' + (cntTo(V[0], V[1], R0, t, .55) - V[0]), x + gw, gy, `800 19px ${F}`, C[1], 'right');
    ctx.fillStyle = '#101010'; ctx.fillRect(x, gy + 9, gw, 7); ctx.fillStyle = `rgb(${C[0]})`; ctx.fillRect(x, gy + 9, gw * f, 7); if (t < R0 + .6) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = 'rgba(255,255,255,.9)'; ctx.fillRect(x + gw * f - 1, gy + 8, 2, 9); lglow(x + gw * f, gy + 12, 16, C[0], .8); ctx.restore(); } });
  at(key + '.hm', R0 + .55, () => tsnd('T19.hm')); ctx.fillStyle = 'rgba(255,211,106,.28)'; ctx.fillRect(x0 + 20, gy + 28, W - 40, 1);
  // rows snap in, count in typewriter strikes, the gains slam
  const rowY = i => gy + 66 + i * 34, nX = x0 + 34, vX = x0 + W - 130, gX = x0 + W - 52;
  TROWS.forEach((r, i) => { const sT = R0 + .1 + i * .06, sv = clamp((t - sT) / .12); at(key + '.sn' + i, sT, () => tsnd('T20.tick', i)); if (sv <= 0) return; const R = P.rows[i], y = rowY(i) + joltAt(t, R.s1 + .12);
    ctx.save(); ctx.globalAlpha *= Math.min(1, sv * 2.5); ctx.translate(-30 * (1 - eBack(sv)), 0);
    txt(r.n, nX, y, `600 19px ${F}`, '#e2dac6'); const p = t < R.s0 ? 0 : clamp(Math.floor((t - R.s0) / .085) + 1, 0, r.g); for (let q = 1; q <= r.g; q++) at(key + '.p' + i + q, R.s0 + (q - 1) * .085, () => tsnd('T7b.strike', q + i));
    const pop = t >= R.s0 && t < R.s1 + .05 ? 1 + .3 * Math.exp(-((t - R.s0) % .085) * 30) : 1; ctx.save(); ctx.translate(vX, y); ctx.scale(pop, pop); txt(String(r.a + p), 0, 0, `700 22px ${F}`, t < R.s1 + .05 ? '#fff' : GG, 'right'); ctx.restore();
    slamTxt('+' + r.g, gX, y, t, R.s1, `800 21px ${F}`, GG); at(key + '.s' + i, R.s1 + .12, () => tsnd('T20.thud', i)); hopArrow(gX + 15, y - 4, t, R.s1 + .14); ctx.restore(); });
  // the talent row drops in once the sheet has grown for it (the small sheet's way)
  if (t >= TAL + .2) { const v = clamp((t - TAL - .2) / .14), y = rowY(5) + 16 - 20 * (1 - eIn(v)), sq = v >= 1 ? 1 - .12 * Math.exp(-(t - TAL - .34) * 12) : 1; at(key + '.ts', TAL + .34, () => { tsnd('T17.stamp'); lp({ kind: 'flash', x: TCX, y: y - 8, s: 110, life: .4, rgb: '255,211,106', a: .7 }); });
    ctx.fillStyle = 'rgba(255,211,106,.3)'; ctx.fillRect(x0 + 20, rowY(5) - 16, W - 40, 1); ctx.save(); ctx.translate(TCX, y); ctx.scale(1 + (1 - sq) * .6, sq); txt('+1 Talent point', 0, 0, `800 23px ${F}`, TGOLD, 'center', v); ctx.restore(); }
  // the finish: a slanted shine down the numbers
  const sh = (t - TAL - .7) / .35; if (sh > 0 && sh < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const y = top + 40 + (H - 60) * sh; lstreak(vX - 60, y + 14, gX + 30, y - 14, 4, 1 - sh, TGW); ctx.restore(); } at(key + '.gl', TAL + .7, () => tsnd('T18.glint'));
  ctx.restore();
  sideLights(x0, x0 + W, rowY(TBIG) - 7, 30, t, P.rows[4].s1 + .1);
  ctx.globalAlpha = 1; }

// ---------- 5. Edge gauges: health fills up the left screen edge, mana up the right; every point strikes their fronts ----------
function titleEdge(t, key) { const u = t - IT, HOLD = 5.4; if (u < -.05) return; const out = tFade(t, HOLD); if (out <= 0) return; ctx.globalAlpha = out;
  const GL = 40, GR = VW - 40 - 14, GW = 14, gTop = 150, gBot = 610, gH = gBot - gTop; tBack(TCX, 300, 430, clamp(u / .3));
  // the tracks grow up from the bottom
  const tg = eOut(clamp(u / .35)); at(key + '.tr', IT, () => tsnd('TT.rise'));
  const P = typePlan(IT + 1.0), pts = []; P.rows.forEach((R, i) => { for (let q = 0; q < TROWS[i].g; q++) pts.push(R.s0 + q * .085); }); const NP = pts.length, FULL = pts[NP - 1];
  const done = pts.filter(p => t >= p).length, fr = done / NP, last = done ? pts[done - 1] : -9, kick = t - last < .12 ? 1 - (t - last) / .12 : 0;
  const fill = Math.min(1, fr + (done < NP && done > 0 ? .5 / NP * (1 - kick) : 0));
  [[GL, HPC, 'Health', HPG], [GR, MPC, 'Mana', MPG]].forEach(([x, C, nm, gain]) => { const h = gH * tg; ctx.fillStyle = '#000'; ctx.fillRect(x - 2, gBot - h - 2, GW + 4, h + 4); ctx.fillStyle = '#101010'; ctx.fillRect(x, gBot - h, GW, h);
    ctx.strokeStyle = 'rgba(255,211,106,.35)'; ctx.lineWidth = 1; ctx.strokeRect(x - 2.5, gBot - h - 2.5, GW + 5, h + 5);
    const fh = gH * fill * tg, g = ctx.createLinearGradient(x, 0, x + GW, 0); g.addColorStop(0, `rgb(${C[0]})`); g.addColorStop(1, `rgba(${C[0]},.6)`); ctx.fillStyle = g; ctx.fillRect(x, gBot - fh, GW, fh);
    for (let q = 1; q < 10; q++) { ctx.fillStyle = 'rgba(0,0,0,.55)'; ctx.fillRect(x, gBot - gH * q / 10, GW, 1); }
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; if (done > 0 && t < FULL + .2) { ctx.fillStyle = `rgba(255,255,255,${.6 + .4 * kick})`; ctx.fillRect(x - 3, gBot - fh - 1.5, GW + 6, 3); lglow(x + GW / 2, gBot - fh, 26 + 30 * kick, C[0], .6 + .4 * kick); }
    const fv = t - FULL - .05; if (fv > 0) { const k = Math.exp(-fv * 2.2), yy = gBot - gH * eOut(clamp(fv / .3)); lstreak(x + GW / 2, gBot, x + GW / 2, yy, 18, k, C[0]); lglow(x + GW / 2, gTop, 70, C[0], k); }
    ctx.restore();
    const lx = x === GL ? x : x + GW, al = x === GL ? 'left' : 'right'; txt(nm, lx, gBot + 26, `600 17px ${F}`, '#e2dac6', al, tg); txt('+' + Math.round(gain * fill), lx, gTop - 12, `800 20px ${F}`, C[1], al, clamp((t - P.rows[0].s0) / .2)); });
  pts.forEach((p, j) => at(key + '.k' + j, p, () => { tsnd('T7b.strike', j); tsnd('TT.edge', j); const fh = gH * (j + 1) / NP; for (const x of [GL + GW / 2, GR + GW / 2]) for (let q = 0; q < 3; q++) lp({ x: x + rnd(-6, 6), y: gBot - fh, vx: (x < TCX ? 1 : -1) * rnd(40, 140), vy: -rnd(40, 160), g: 500, life: rnd(.25, .45), s: rnd(2, 3), rgb: x < TCX ? HPC[0] : MPC[0] }); }));
  at(key + '.full', FULL + .05, () => tsnd('TT.full'));
  // the title and the rows in the middle
  const TY = 178, v = clamp((u - .25) / .2), gl = Math.exp(-Math.max(0, u - .45) * 2.2); at(key + '.ti', IT + .45, () => tsnd('TT.big'));
  ctx.save(); ctx.translate(TCX, TY - 14 * (1 - eOut(v))); if (u > .3) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, -22, 220, '255,190,60', .35 * gl); ctx.restore(); } txt('Level 20', 0, 0, `700 68px ${BIG}`, TGOLD, 'center', v); ctx.restore();
  ctx.fillStyle = `rgba(255,211,106,${.45 * clamp((u - .5) / .2)})`; ctx.fillRect(TCX - 200, TY + 22, 400, 1);
  const nX = TCX - 190, vX = TCX + 110, gX = TCX + 190, rowY = i => 252 + i * 36;
  TROWS.forEach((r, i) => { const R = P.rows[i], rv = clamp((t - (IT + .7 + i * .06)) / .2); if (rv <= 0) return; const y = rowY(i) + 6 * (1 - eOut(rv)) + joltAt(t, R.s1 + .12); ctx.save(); ctx.globalAlpha *= rv;
    txt(r.n, nX, y, `600 20px ${F}`, t >= R.s0 - .1 && t < R.s1 + .1 ? '#fff' : '#e2dac6'); const p = t < R.s0 ? 0 : clamp(Math.floor((t - R.s0) / .085) + 1, 0, r.g); const pop = t >= R.s0 && t < R.s1 + .05 ? 1 + .3 * Math.exp(-((t - R.s0) % .085) * 30) : 1;
    ctx.save(); ctx.translate(vX, y); ctx.scale(pop, pop); txt(String(r.a + p), 0, 0, `700 23px ${F}`, t < R.s1 + .05 ? '#fff' : GG, 'right'); ctx.restore();
    slamTxt('+' + r.g, gX, y, t, R.s1, `800 22px ${F}`, GG); at(key + '.s' + i, R.s1 + .12, () => tsnd('T20.thud', i)); hopArrow(gX + 16, y - 4, t, R.s1 + .14); ctx.restore();
    if (i === TBIG) sideLights(nX - 26, gX + 34, y - 7, 30, t, FULL + .1); });
  const tT = P.talT + .1; if (t >= tT - .12) { slamTxt('+1 Talent point', TCX, rowY(5) + 22, t, tT - .12, `800 25px ${F}`, TGOLD, 'center', 1.7); ctx.fillStyle = `rgba(255,211,106,${.3 * clamp((t - tT) / .2)})`; ctx.fillRect(nX - 10, rowY(5) - 8, gX - nX + 20, 1); }
  at(key + '.tl', tT, () => { tsnd('T17.tal'); lp({ kind: 'flash', x: TCX, y: rowY(5) + 14, s: 130, life: .45, rgb: '255,211,106', a: .7 }); });
  ctx.globalAlpha = 1; }

const TTS = {
  'TT.big': [() => { tone(55, .55, .5); tone(110, .3, .22, 'triangle'); [392, 494, 587, 784].forEach((f, k) => tone(f, .9, .065, 'triangle', .02 + k * .035)); }, .12],
  'TT.key': [(i = 0) => { tone([640, 700, 600, 760][i % 4], .025, .025, 'triangle'); tone(140, .035, .07); }, .018],
  'TT.snap': [(i = 0) => { const f = PENT[i % 8] * (i >= 8 ? 2 : 1.5); tone(f, .07, .045, 'triangle'); tone(130, .04, .08); }, .025],
  'TT.flare': [(i = 0) => { const f = PENT[(i + 2) % 8] * 2; tone(f, .6, .06, 'sine'); tone(f * 1.5, .45, .025, 'sine', .02); tone(98, .14, .1); }, .05],
  'TT.rise': [() => { tone(196, .45, .05, 'triangle', 0, 2); tone(98, .45, .05, 'sine', 0, 2); }, .035],
  'TT.edge': [(i = 0) => { tone(PENT[i % 8] * 2, .12, .03, 'sine'); }, .018],
  'TT.full': [() => { [523, 659, 784, 1047].forEach((f, k) => tone(f, 1.1, .05, 'sine', k * .05)); tone(65, .5, .3); tone(131, .4, .12, 'triangle'); }, .1],
};
const TDESC0 = 'Plays after the XP bar\u2019s heartbeat blast (big moment M: the chunks fade off). Tick \u201cSkip to the title\u201d to start right at the title. ';
const OPTS = {
  T: makeX('T', 'T. Big typewriter', TDESC0 + 'A dark sheet opens mid-screen and everything is typed into it like the small stat sheet, only big: \u201cLevel 20\u201d key by key with a cursor, the 20 struck hard with a chord; the carriage return draws the hairline; Health and Mana typed and counted in strikes, their gains slam; then each stat\u2019s name is typed, its value counts up in typewriter strikes (white while counting, green when done), its gain slams in with a thud and an arrow hop; the biggest gain gets the lit gold hairlines on the sheet\u2019s sides; the talent point is typed last in gold with a chord.', { chunks: chunksFade, title: titleType, hold: 6.2, len: 11.2 }),
  H: makeX('H', 'H. Hairline columns', TDESC0 + 'Two tall gold light columns grow down either side of the middle; light runs inward from both along the title line and meets in the centre, lighting \u201cLevel 20\u201d. The rows rise in; then each gain slams in one after another and, as it does, both columns flare at that row\u2019s height (a hot spot and light reaching inward), each a note higher. The biggest gain flares them widest and keeps them breathing there. The talent point: light runs down both whole columns and they burn gold for a beat, with a chord.', { chunks: chunksFade, title: titleCols, hold: 4.6, len: 9.6 }),
  S: makeX('S', 'S. Snap cascade', TDESC0 + 'Everything snaps in like the small sheet\u2019s rows: the letters of \u201cLevel 20\u201d snap in one by one from the left with an overshoot and a tick each, the 20 last with a thud and a chord; the hairline snaps out; the rows snap in as one fast wave, ticks climbing the scale, showing the old values. Then the gains slam in one after another, each swapping its value to the new one in green with a thud a step higher, the biggest getting the lit hairlines; the talent point snaps in last in gold.', { chunks: chunksFade, title: titleSnap, hold: 4.4, len: 9.4 }),
  D: makeX('D', 'D. Sheet drops from the 20', TDESC0 + '\u201cLevel 20\u201d rises in, its gold underline draws out from the middle, then the underline becomes the sheet\u2019s top edge and a glowing bottom edge pulls a dark sheet down out of it (with a spring bump), the small sheet\u2019s opening at title size: Health and Mana gauges fill, rows snap in, values count in typewriter strikes, gains slam, the biggest gets the lit hairlines; the sheet grows one more row and the talent point drops in gold; a shine runs down the numbers. At the end the sheet folds back up into the underline and it shrinks away.', { chunks: chunksFade, title: titleDrop, hold: 6.3, len: 11.2 }),
  E: makeX('E', 'E. Edge gauges', TDESC0 + 'Two thin tall gauges grow up the left and right edges of the screen, Health (green) and Mana (blue). \u201cLevel 20\u201d drops in mid-screen with the stat rows under it; the stats count one point at a time in typewriter strikes, and every point strikes both gauges\u2019 fronts a step higher (a white front, a flash, sparks, a rising note), their gains counting at the top. On the last point both gauges are full: light runs up them with a chord. Gains slam per row, the biggest gets the lit hairlines, the talent point slams in last in gold.', { chunks: chunksFade, title: titleEdge, hold: 5.4, len: 10.4 }),
  R: makeX('R', 'R. Current title (for comparison)', TDESC0 + 'The title from the XP-heart page (M): \u201cLevel 20\u201d slams in, the gain lines drop in under it.', { chunks: chunksFade, title: titleMid }),
};
