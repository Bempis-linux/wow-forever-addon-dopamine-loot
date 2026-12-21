
// ---------- tenth level, coin variations round (2026-12-20): the Overload build with new coin moves; each option keeps
// the locked every-level sheet (the stat screen is its own round). Built on t10s.js lines 1-40 + t10o.js (minus its OPTS). ----------
const T5S = {
  'GP.tick': [(k = 0) => { tone([523, 587, 659, 784, 880][k % 5], .08, .022, 'triangle'); tone(90, .05, .08); }, .015],
  'GP.hang': [() => { tone(98, .9, .12, 'sine', 0, .9); }, .03],
  'EB.ign': [(k = 0) => { tone(52 - 3 * k, .4 + .15 * k, .5 + .12 * k); noise(.12 + .06 * k, .25 + .06 * k, 380, .9); for (let q = 0; q < 5 + 3 * k; q++) noise(.015, .05, 900 + 150 * (q % 3), 1.4, .03 + q * .035); }, .15],
  'BS.hit': [() => { tone(30, 2.0, 1); tone(60, 1.0, .6, 'triangle'); noise(.18, .55, 260, .7); [131, 196, 262, 330, 392, 523, 659, 784].forEach((f, k) => tone(f, 2.2, .055, 'triangle', .012 * k)); }, .18],
  'RS.swell': [() => { tone(55, 2.3, .3, 'sine', 0, 1.6); noise(2.3, .08, 260, .7); }, .06],
};
const OGOLD = '255,150,50', OGW = '255,210,150';

// ---- C. Gravity pull: the eruption throws coins all over the screen; they hang, then the frame pulls them back, faster and faster ----
const GPN = 130, GPH = SX + .55, GPP = GPH + .55, GPL = 1.5, GPF = .42;
function gpCoins() { const R = barsR(), cx = R[0] + R[2] / 2, cy = R[1] + R[3] / 2, L = [];
  for (let q = 0; q < GPN; q++) { const ex = rnd(40, VW - 40), ey = rnd(40, VH - 70), [tx, ty] = edgeTo(ex, ey), u = q / GPN, tp = GPP + GPL * Math.sqrt(u), side = rnd(-1, 1) * 160;
    L.push({ cx, cy, ex, ey, tx, ty, tp, ta: tp + GPF + .1 * (1 - u), side, ph: rnd(0, 6.28), d: rnd(0, .08) }); } return L.sort((a, b) => a.ta - b.ta); }
const GPE = GPP + GPL + GPF + .02;
const OPT_PULL = makeX('C', 'C. Gravity pull', 'Shown on the whole game screen, the locked sheet as it is. The bars go white-hot and crackle, then the frame erupts and throws its coins all over the screen, where they hang and wobble for a moment under a low hum. Then the frame pulls them back: a few at first, then faster and faster, each coin curving in and landing with a tick, until the last ones rush in together and the frame takes one big pump.', {
  len: GPE + 1.9, view: WHOLE,
  jolt(t) { const [x, y] = stormJolt(t, false); return [x + shake(t - GPE, 5, 50, 10), y + Math.max(0, shake(t - GPE, 6, 45, 11))]; },
  inner(t) { ovHeat(Math.max(crackOf(t, SE, SX), t > GPP && t < GPE ? .3 + .7 * (t - GPP) / (GPE - GPP) : 0, t >= GPE ? Math.exp(-(t - GPE) * 5) : 0)); },
  post(t, P, k) { storm(t, k, false); if (!S['gp' + k]) S['gp' + k] = gpCoins(); const C = S['gp' + k], R = barsR(), cx = R[0] + R[2] / 2, cy = R[1] + R[3] / 2;
    at(k + '.gh', GPH, () => tsnd('GP.hang'));
    let n = 0; C.forEach((c, q) => { if (t >= c.ta) at(k + '.ga' + q, c.ta, () => { if (q % 4 === 0) { tsnd('GP.tick', n++); } if (q % 3 === 0) lp({ kind: 'flash', x: c.tx, y: c.ty, s: 20, life: .16, rgb: CL, a: .8 }); }); });
    at(k + '.gE', GPE, () => { tsnd('OV.wave', 2); ringSparks(2.4); lp({ kind: 'flash', x: cx, y: cy, s: 300, life: .45, rgb: CL, a: .95 }); burst(cx, cy, 50, 380, GOLDW, 30); });
    wash(GOLD, t >= GPE ? .22 * Math.exp(-(t - GPE) * 5) : 0); ringsAt(t, [[GPE, 2.2]]);
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    C.forEach(c => { if (t < SX || t > c.ta) return; let x, y, tr = null;
      if (t < GPH) { const u = clamp((t - SX - c.d) / (GPH - SX - c.d)), e = eOut(u), e0 = eOut(Math.max(0, u - .2)); x = c.cx + (c.ex - c.cx) * e; y = c.cy + (c.ey - c.cy) * e; tr = [c.cx + (c.ex - c.cx) * e0, c.cy + (c.ey - c.cy) * e0]; }
      else if (t < c.ta - GPF) { const w = t - GPH; x = c.ex + Math.sin(w * 5 + c.ph) * 3; y = c.ey + Math.cos(w * 4 + c.ph) * 3 + Math.sin(w * 1.5) * 2; }
      else { const u = clamp((t - (c.ta - GPF)) / GPF), e = eIn(u), bez = (s, a, m, b) => (1 - s) * (1 - s) * a + 2 * (1 - s) * s * m + s * s * b, dx = c.tx - c.ex, dy = c.ty - c.ey, L = Math.hypot(dx, dy) || 1, mx = (c.ex + c.tx) / 2 - dy / L * c.side, my = (c.ey + c.ty) / 2 + dx / L * c.side, e0 = eIn(Math.max(0, u - .18));
        x = bez(e, c.ex, mx, c.tx); y = bez(e, c.ey, my, c.ty); tr = [bez(e0, c.ex, mx, c.tx), bez(e0, c.ey, my, c.ty)]; }
      if (tr) lstreak(tr[0], tr[1], x, y, 7, .9, GOLD); const tw = .75 + .25 * Math.sin(t * 9 + c.ph * 3); lspark(x, y, 3.6, tw, GOLDW); });
    ctx.restore(); } });

// ---- D. Ember burst: the coin waves ignite in the bars; each throws a hot ember spray, the last one a big explosion that cools ----
function emberSpray(cx, cy, n, sp, life) { for (let q = 0; q < n; q++) { const a = rnd(0, 6.28), v = rnd(sp * .3, sp), hot = q % 3 !== 0;
  lp({ kind: 'ember', x: cx + rnd(-60, 60), y: cy + rnd(-12, 12), vx: Math.cos(a) * v, vy: Math.sin(a) * v * .8 - rnd(20, 90), g: -20, drag: 1.4, life: rnd(life * .6, life), s: rnd(3, 6), rgb: hot ? OGOLD : GOLD });
  if (q % 2 === 0) lp({ x: cx + rnd(-40, 40), y: cy, vx: Math.cos(a) * v * 1.4, vy: Math.sin(a) * v, drag: 3, life: rnd(.25, .45), s: 2.4, rgb: OGW }); } }
const OPT_EMBR = makeX('D', 'D. Ember burst', 'Shown on the whole game screen, the locked sheet as it is. The bars go white-hot and crackle and the frame erupts, then three waves of coins stream in from every screen edge. Each wave ignites in the bars: the gold flares orange and bursts out as a spray of hot embers with a crackling hit, each spray bigger than the last. The third is one big ember explosion across the top of the screen; the embers drift, slow down and cool from orange to gold as they fade.', {
  len: SW3[2] + 2.6, view: WHOLE,
  jolt: t => stormJolt(t),
  inner(t) { ovHeat(crackOf(t, SE, SX)); let h = 0; SW3.forEach((p, k) => { if (t >= p) h = Math.max(h, (.5 + .25 * k) * Math.exp(-(t - p) * (3 - k))); });
    if (h > .01) { const R = barsR(); ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = `rgba(${OGOLD},${.45 * h})`; ctx.fillRect(R[0], R[1], R[2], R[3]); lglow(R[0] + R[2] / 2, R[1] + R[3] / 2, 120, OGOLD, .5 * h); ctx.restore(); } },
  post(t, P, k) { const R = barsR(), cx = R[0] + R[2] / 2, cy = R[1] + R[3] / 2; storm(t, k);
    SW3.forEach((p, q) => at(k + '.eb' + q, p, () => { tsnd('EB.ign', q); emberSpray(cx, cy, [50, 90, 240][q], [260, 400, 900][q], [.8, 1.0, 2.3][q]); lp({ kind: 'flash', x: cx, y: cy, s: 160 + 90 * q, life: .4, rgb: OGOLD, a: .85 }); }));
    SW3.forEach((p, q) => wash(OGOLD, t >= p ? (.04 + .05 * q) * Math.exp(-(t - p) * 5) : 0)); } });

// ---- E. Blow out, snap back: the eruption blows every coin to the screen edges; they stop dead, then all snap back at once ----
const BSN = 160, BSO = .26, BSB = SX + .95, BSI = .24, BSH = BSB + BSI;
function bsCoins() { const R = barsR(), cx = R[0] + R[2] / 2, cy = R[1] + R[3] / 2, L = [];
  const PW = VW - 44, PH = VH - 44, PL = 2 * (PW + PH); for (let q = 0; q < BSN; q++) { const [px, py] = rimPt([22, 22, PW, PH], PL * (q + rnd(0, .6)) / BSN), ex = px + (cx - px) * rnd(0, .08), ey = py + (cy - py) * rnd(0, .08), [tx, ty] = edgeTo(ex, ey);
    L.push({ cx, cy, ex, ey, tx, ty, ph: rnd(0, 6.28) }); } return L; }
const OPT_SNAP = makeX('E', 'E. Blow out, snap back', 'Shown on the whole game screen, the locked sheet as it is. The bars go white-hot and crackle, then the frame erupts and the blast throws every coin out to the edges of the screen in a flash, a gold ring of coins all the way round. They stop dead there and hang in silence for a beat. Then they all snap back into the bars at the same moment: one massive hit, the biggest in the addon, every coin landing on the same frame.', {
  len: BSH + 2.0, view: WHOLE,
  jolt(t) { const [x, y] = stormJolt(t, false); return [x + shake(t - BSH, 9, 55, 9), y + Math.max(0, shake(t - BSH, 8, 45, 9))]; },
  inner(t) { ovHeat(Math.max(crackOf(t, SE, SX), t >= BSH ? Math.exp(-(t - BSH) * 3) : 0)); },
  post(t, P, k) { storm(t, k, false); if (!S['bs' + k]) S['bs' + k] = bsCoins(); const C = S['bs' + k], R = barsR(), cx = R[0] + R[2] / 2, cy = R[1] + R[3] / 2;
    at(k + '.bH', BSH, () => { tsnd('BS.hit'); ringSparks(3); lp({ kind: 'flash', x: cx, y: cy, s: 520, life: .6, rgb: CL, a: 1 }); burst(cx, cy, 90, 520, GOLDW, 40); for (let q = 0; q < 50; q++) lp({ kind: 'ember', x: cx + rnd(-90, 90), y: cy + rnd(-20, 20), vx: rnd(-200, 200), vy: -rnd(60, 260), drag: 1.6, life: rnd(.8, 1.3), s: rnd(3, 5), rgb: q % 3 ? GOLD : GOLDW }); });
    wash(GOLD, t >= BSH ? .28 * Math.exp(-(t - BSH) * 4) : 0); ringsAt(t, [[BSH, 3]]);
    if (t < SX || t > BSH + .02) return;
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    C.forEach(c => { let x, y, tr = null;
      if (t < SX + BSO) { const u = clamp((t - SX) / BSO), e = eOut(u), e0 = eOut(Math.max(0, u - .3)); x = c.cx + (c.ex - c.cx) * e; y = c.cy + (c.ey - c.cy) * e; tr = [c.cx + (c.ex - c.cx) * e0, c.cy + (c.ey - c.cy) * e0]; }
      else if (t < BSB) { const v = t - SX - BSO, kick = v < .08 ? 4 * (1 - v / .08) : 0; x = c.ex + (c.ex - c.cx) / 400 * kick; y = c.ey + (c.ey - c.cy) / 400 * kick; }
      else { const u = clamp((t - BSB) / BSI), e = eIn(u), e0 = eIn(Math.max(0, u - .35)); x = c.ex + (c.tx - c.ex) * e; y = c.ey + (c.ty - c.ey) * e; tr = [c.ex + (c.tx - c.ex) * e0, c.ey + (c.ty - c.ey) * e0]; }
      if (tr) lstreak(tr[0], tr[1], x, y, 9, 1, GOLD); lspark(x, y, 4.2, t >= SX + BSO && t < BSB ? .7 + .3 * Math.sin(t * 14 + c.ph) : 1, GOLDW); });
    ctx.restore(); } });

// ---- F. Ribbon streams: four rivers of coins pour in from the screen corners, thicker and faster, then cut off at once ----
const RS0 = DONE0 + .2, RSL = 2.3, RSC = RS0 + RSL, RSE = RSC + .12;
function rsCoins() { const L = [], C4 = [[VW * .55, -30], [VW + 30, -30], [VW + 30, VH + 30], [-30, VH + 30]];
  C4.forEach(([sx, sy], s) => { let tt = RS0; while (tt < RSC) { const u = (tt - RS0) / RSL, rate = 25 + 260 * u * u; const [tx, ty] = edgeTo(sx, sy), dur = .75 - .4 * u, bend = (s % 2 ? 1 : -1) * 120;
    L.push({ sx: sx + rnd(-90, 90), sy: sy + rnd(-90, 90), tx: tx + rnd(-10, 10), ty: ty + rnd(-3, 3), ta: tt + dur, ts: tt, bend, w: u }); tt += 1 / rate; } }); return L; }
const OPT_RIBB = makeX('F', 'F. Ribbon streams', 'Shown on the whole game screen, the locked sheet as it is. Instead of separate waves, four continuous rivers of coins pour in from the corners of the screen, curving into the bars. They start as a trickle and grow thicker and faster under a rising swell and quickening ticks, the bars glowing hotter, until the bars overflow. Then all four streams cut off at once and the frame erupts (the biggest flash and hit, a gold wash, a huge ring).', {
  len: RSE + 2.0, view: WHOLE,
  jolt(t) { const c = t > RS0 && t < RSE ? Math.pow((t - RS0) / (RSE - RS0), 2) : 0, [ex, ey] = eruptJolt(t, RSE); return [rnd(-3, 3) * c + ex, rnd(-2, 2) * c + ey]; },
  inner(t) { ovHeat(t < RSE ? clamp((t - RS0) / RSL) : crackOf(t, RSE - .01, RSE)); },
  post(t, P, k) { if (!S['rs' + k]) S['rs' + k] = rsCoins(); const C = S['rs' + k];
    at(k + '.rsw', RS0, () => tsnd('RS.swell')); erupt(t, k, RSE);
    let n = 0; for (let q = 0; q < 14; q++) { const tt = RS0 + RSL * Math.sqrt(q / 14); at(k + '.rt' + q, tt, () => tsnd('GP.tick', q)); }
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    C.forEach(c => { if (t < c.ts || t > c.ta) return; const u = (t - c.ts) / (c.ta - c.ts), e = eIn(u * .6 + u * u * .4), e0 = Math.max(0, e - .12), bz = (s, a, b, o) => a + (b - a) * s + o * Math.sin(s * Math.PI),
      dx = c.tx - c.sx, dy = c.ty - c.sy, L = Math.hypot(dx, dy) || 1, ox = -dy / L * c.bend, oy = dx / L * c.bend, x = bz(e, c.sx, c.tx, ox), y = bz(e, c.sy, c.ty, oy);
      lstreak(bz(e0, c.sx, c.tx, ox), bz(e0, c.sy, c.ty, oy), x, y, 6 + 4 * c.w, .85, GOLD); lspark(x, y, 3 + 1.6 * c.w, 1, GOLDW); });
    ctx.restore(); } });

const OPT_STORMS = makeX('B', 'B. Coin storm (last round)', 'The one you liked, for comparison, now with the locked sheet: the bars go white-hot and crackle, the frame erupts, then three waves of coins (40, 70, 110) pour in from every screen edge, each ending in a heavier pump.', { len: SW3[2] + 2.2, view: WHOLE, jolt: t => stormJolt(t), inner: t => ovHeat(crackOf(t, SE, SX)), post: (t, P, k) => storm(t, k) });
const OPTS = { A: OPT_A, B: OPT_STORMS, C: OPT_PULL, D: OPT_EMBR, E: OPT_SNAP, F: OPT_RIBB };
