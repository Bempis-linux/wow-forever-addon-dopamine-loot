// ---------- tenth level, super-dopamine round (2026-12-19): each option a whole, loud version built on 2b's hits ----------
// hooks added by buildt10s.sh: o.pre(RL) draws before the frame (extra game UI), o.warp(RL) remaps the locked moment's time
// (S.lt is warped while the option draws; RL = real time), o.noSheet hides the locked sheet (the option draws its own gains)
const addJ = (a, b) => [a[0] + b[0], a[1] + b[1]];
const SCALE = [262, 294, 330, 392, 440, 523, 587, 659, 784, 880, 1047, 1175, 1319, 1568, 1760];
const WHOLE = [0, 0, VW, VH], SERIF = '"Times New Roman", serif', GAINC = '#a6ff96', TALC = '#ffd36a';
const DONE0 = FX.gatherZ.R0 + .15 + 11 * .085;
const gainOf = i => STATS[i][3] - STATS[i][2], GNAME = i => i < 5 ? STATS[i][0] : 'Talent point', TOPG = 3;
const BT = (s, x, y, px, col, align = 'left', a = 1, ls) => txt(s, x, y, `800 ${px}px ${F}`, col, align, a, ls);
const popS = v => v < 0 ? 1 : 1 + .45 * Math.exp(-v * 14);
const burst = (x, y, n, sp, rgb = GOLDW, up = 0) => { for (let q = 0; q < n; q++) { const a = rnd(0, 6.28); lp({ x, y, vx: Math.cos(a) * rnd(sp * .5, sp), vy: Math.sin(a) * rnd(sp * .5, sp) - up, drag: 3, life: rnd(.3, .5), s: 2.6, rgb }); } };
const ringsAt = (t, list) => { ctx.save(); ctx.globalCompositeOperation = 'lighter'; noPortrait(); list.forEach(([p, big]) => ringPump(t, p, big)); ctx.restore(); };
const edgeTo = (sx, sy) => { const R = barsR(), cx = R[0] + R[2] / 2, cy = R[1] + R[3] / 2, dx = sx - cx, dy = sy - cy, k = Math.min(R[2] / 2 / (Math.abs(dx) || 1e-6), R[3] / 2 / (Math.abs(dy) || 1e-6)); return [cx + dx * k, cy + dy * k]; };
const wash = (rgb, a) => { if (a <= .005) return; ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = `rgba(${rgb},${a})`; ctx.fillRect(-VW, -VH, VW * 3, VH * 3); ctx.restore(); };
const fadeRow = (x, y, w, h, a) => { const g = ctx.createLinearGradient(x, 0, x + w, 0); g.addColorStop(0, `rgba(8,8,12,${.72 * a})`); g.addColorStop(.7, `rgba(8,8,12,${.5 * a})`); g.addColorStop(1, 'rgba(8,8,12,0)'); ctx.fillStyle = g; ctx.fillRect(x, y, w, h); };
const hair = (x, y, w, a, rgb = GOLD) => { const g = ctx.createLinearGradient(x, 0, x + w, 0); g.addColorStop(0, `rgba(${rgb},0)`); g.addColorStop(.2, `rgba(${rgb},${a})`); g.addColorStop(.8, `rgba(${rgb},${a})`); g.addColorStop(1, `rgba(${rgb},0)`); ctx.fillStyle = g; ctx.fillRect(x, y - .75, w, 1.5); };

const T3S = {
  'OV.crackle': [() => { tone(70, 1.0, .3, 'triangle', 0, 3.2); tone(140, 1.0, .08, 'sine', 0, 3.2); [0, .2, .36, .5, .61, .7, .77, .83, .88, .92].forEach((d, k) => { tone(SCALE[k + 2], .07, .03 + .004 * k, 'triangle', d); noise(.02, .05 + .015 * k, 1400, 1.4, d); }); }, .12],
  'OV.erupt': [() => { tone(34, 1.5, .95); tone(68, .8, .5, 'triangle'); noise(.14, .45, 300, .8); [131, 196, 262, 392, 523, 659, 784].forEach((f, k) => tone(f, 1.9, .055, 'triangle', .02 * k)); }, .17],
  'OV.wave': [(k = 0) => { tone(46 - 4 * k, .55 + .2 * k, .55 + .15 * k); tone(92, .2, .25, 'triangle'); noise(.06, .22 + .06 * k, 450, 1); [[392, 494], [392, 494, 587], [392, 494, 587, 784]][k].forEach((f, q) => tone(f, .8 + .3 * k, .05, 'triangle', .02 * q)); }, .15],
  'OV.tick': [(i = 0) => { tone(SCALE[i % 15] * 1.5, .1, .02, 'triangle'); }, .015],
  'OV.row': [(i = 0) => { const b = i === TOPG || i === 5; tone(b ? 52 : 64, b ? .5 : .3, b ? .7 : .5); tone(128, .12, .2, 'triangle'); noise(.035, .2, 600, 1); tone(SCALE[6 + i], .55, .07, 'triangle', .01); if (b) tone(SCALE[10 + (i === 5 ? 2 : 0)], .9, .05, 'triangle', .04); }, .13],
  'HS.cut': [() => { tone(46, .14, .95); noise(.05, .5, 700, 1); }, .17],
  'HS.boom': [() => { tone(30, 1.9, 1); tone(60, 1.0, .55, 'triangle'); noise(.16, .5, 260, .7); [131, 165, 196, 262, 330, 392, 523].forEach((f, k) => tone(f, 2.3, .055, 'triangle', .015 * k)); tone(1047, 1.3, .025, 'sine', .06); }, .18],
  'HS.stick': [(i = 0) => { tone(84 - 4 * i, .25, .4); noise(.03, .14, 650, 1); tone(SCALE[5 + i], .45, .06, 'triangle', .01); }, .1],
  'HS.pull': [(i = 0) => { tone(SCALE[11 - i], .12, .03, 'triangle'); }, .02],
  'DR.tom': [(k = 0) => { const f = 66 + k * 5; tone(f, .24, .5, 'sine', 0, .82); tone(f * 2, .08, .12, 'triangle'); noise(.03, .12, 650, 1.2); }, .1],
  'DR.row': [(i = 0) => { const b = i === 5; tone(b ? 44 : 58, b ? .8 : .32, b ? .9 : .55, 'sine', 0, .85); noise(.04, .2, 500, 1); tone(SCALE[5 + i], b ? 1.4 : .5, .07, 'triangle', .01); if (b) [392, 523, 659, 784].forEach((f, q) => tone(f, 1.6, .05, 'triangle', .03 * q)); }, .14],
  'CB.hop': [(k = 0) => { tone(SCALE[Math.min(14, k)] * 1.5, .09, .03, 'triangle'); tone(SCALE[Math.min(14, k)] * 3, .05, .008, 'sine'); }, .02],
  'CB.slam': [(i = 0) => { const b = i === 5; tone(b ? 42 : 58, b ? .8 : .4, b ? .85 : .6); tone(116, .15, .25, 'triangle'); noise(.045, .24, 500, 1); tone(SCALE[4 + i], .6, .08, 'triangle', .01); if (b) [523, 659, 784, 1047].forEach((f, q) => tone(f, 1.4, .05, 'triangle', .03 * q)); }, .15],
  'FV.ignite': [() => { tone(62, .7, .55); noise(.06, .25, 450, 1); [262, 330, 392, 523, 659, 784].forEach((f, k) => tone(f, 1.0, .055, 'triangle', .05 * k)); }, .14],
  'FV.pop': [(k = 0) => { tone([1319, 1175, 1568, 1319, 1760][k % 5], .16, .035, 'triangle'); tone(80, .15, .3); }, .06],
  'FV.hit': [(k = 0) => { tone(58, .3, .5); noise(.035, .16, 600, 1); tone(SCALE[5 + k], .5, .075, 'triangle', .01); tone(SCALE[9 + k], .4, .03, 'sine', .04); }, .12],
  'FV.out': [() => { [784, 659, 523, 392].forEach((f, k) => tone(f, .55, .04, 'triangle', k * .1)); }, .05],
  'FF.stab': [(k = 0) => { const ch = [[262, 330, 392], [294, 370, 440], [330, 415, 494], [392, 494, 587], [440, 554, 659]][k]; tone(55, .3, .55); noise(.03, .16, 520, 1); ch.forEach(f => { tone(f, .24, .045, 'sawtooth'); tone(f * 2, .2, .02, 'triangle'); }); }, .13],
  'FF.chord': [() => { tone(40, 1.7, .9); noise(.1, .35, 350, .8); [131, 262, 392, 523, 659, 784].forEach((f, k) => { tone(f, 2.6, .035, 'sawtooth', .01 * k); tone(f, 2.9, .05, 'triangle', .01 * k); }); }, .16],
  'UN.slam': [(i = 0) => { tone(50, .45, .7); tone(100, .18, .3, 'triangle'); noise(.06, .3, 350, .9); tone([392, 494, 587][i % 3], .6, .07, 'triangle', .02); }, .15],
  'UN.big': [() => { tone(38, 1.0, .9); noise(.1, .4, 300, .8); [262, 392, 523, 659, 784].forEach((f, k) => tone(f, 1.6, .06, 'triangle', .03 * k)); }, .17],
};

// ---------- tenth level, Overload round (2026-12-19): page 1 = three Overload build-ups (each into the Grand sheet),
// page 2 = four tenth-level stat screens (each after the Coin storm). Built on t10s.js lines 1-40 (helpers + T3S). ----------
const T4S = {
  'GS.open': [() => { tone(70, .35, .5); tone(140, .15, .15, 'triangle'); [392, 523, 659].forEach((f, k) => tone(f, .7, .045, 'triangle', .03 * k)); }, .12],
  'GS.grow': [() => { tone(98, .3, .16, 'triangle', 0, 1.3); tone(49, .28, .22); }, .05],
  'GS.snap': [(i = 0) => { tone([523, 587, 659, 698, 784][i % 5], .05, .035, 'triangle'); tone(110, .05, .14); }, .02],
  'GS.hm': [() => { [523, 659, 784].forEach((f, k) => tone(f, .8, .045, 'sine', k * .05)); }, .04],
  'GS.strike': [(p = 0) => { tone(110, .07, .34); tone([620, 660, 700][p % 3], .035, .05, 'triangle'); noise(.02, .08, 900, 1.2); }, .05],
  'GS.slam': [(i = 0) => { const b = i === TOPG; tone(b ? 48 : 60, b ? .45 : .3, b ? .75 : .55); tone(120, .12, .22, 'triangle'); noise(.035, .18, 550, 1); tone(SCALE[5 + i], .5, .06, 'triangle', .01); if (b) tone(SCALE[9], .8, .045, 'triangle', .04); }, .12],
  'GS.tal': [() => { tone(44, .6, .8); tone(140, .22, .25, 'triangle'); noise(.05, .22, 450, 1); [392, 494, 587, 784].forEach((f, k) => tone(f, 1.1, .07, 'triangle', .02 + k * .03)); }, .15],
  'GS.close': [() => { tone(85, .14, .3); tone(170, .08, .1, 'triangle'); }, .06],
  'GS.coin': [(p = 0) => { tone(82, .12, .36); tone([1175, 1319, 1568, 1397][p % 4], .12, .028, 'triangle'); noise(.02, .1, 900, 1.1); }, .06],
  'GS.cross': [(i = 0) => { tone(150, .07, .16, 'triangle', 0, .75); tone(75, .06, .16); }, .04],
  'GS.fill': [(i = 0) => { tone([392, 440, 494, 523, 587][i % 5], .2, .04, 'triangle'); tone(98, .08, .1); }, .03],
  'OF.surge': [(k = 0) => { tone(60 + 8 * k, .35, .45 + .08 * k); tone(120 + 16 * k, .3, .1, 'triangle'); noise(.05, .15 + .04 * k, 500, 1); tone(SCALE[4 + 2 * k], .35, .045, 'triangle', .01); }, .12],
  'OF.snap': [() => { tone(92, .12, .55, 'sine', 0, .5); tone(46, .16, .45); }, .12],
  'CR.whum': [(k = 0) => { const d = .55 - .08 * k; noise(d, .1 + .03 * k, 240 + 60 * k, .7); tone(55 + 10 * k, d, .12 + .04 * k, 'sine', 0, 1.12); }, .08],
  'CR.hit': [(k = 0) => { tone(50 - 3 * k, .4 + .1 * k, .55 + .1 * k); tone(100, .15, .25, 'triangle'); noise(.05, .2 + .05 * k, 450, 1); [[392, 494], [392, 494, 587], [392, 494, 587, 784], [392, 494, 587, 784, 988]][k].forEach((f, q) => tone(f, .7 + .2 * k, .045, 'triangle', .02 * q)); }, .15],
};

// ---- shared build pieces ----
// the bars go white-hot (c 0..1): a white rim, gold glows along both edges, a light fill, sparks spitting off the rim
function ovHeat(c) { if (c <= .01) return; const R = barsR();
  ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(255,246,220,${Math.min(1, c * 1.1)})`; ctx.lineWidth = 1.5 + 2.5 * c; ctx.strokeRect(R[0] - 1, R[1] - 1, R[2] + 2, R[3] + 2);
  for (let i = 0; i <= 8; i++) { lglow(R[0] + R[2] * i / 8, R[1], 10 + 14 * c, GOLD, .35 * c); lglow(R[0] + R[2] * i / 8, R[1] + R[3], 10 + 14 * c, GOLD, .35 * c); }
  ctx.fillStyle = `rgba(255,236,190,${.3 * c})`; ctx.fillRect(R[0], R[1], R[2], R[3]); ctx.restore();
  if (S.dt > 0 && Math.random() < c * 1.6 * (S.dt * 60)) { const [x, y] = rimPt(R, rnd(0, 2 * (R[2] + R[3]))), a = rnd(0, 6.28); lp({ x, y, vx: Math.cos(a) * rnd(80, 220), vy: Math.sin(a) * rnd(60, 160) - 40, drag: 3, life: rnd(.2, .35), s: 2.2, rgb: GOLDW }); } }
const crackOf = (t, a, b) => t < a ? 0 : t < b ? Math.pow((t - a) / (b - a), 1.5) : Math.exp(-(t - b) * 8);
// the eruption: the biggest flash and hit, a gold wash, a huge ring, embers
function erupt(t, key, T) { const R = barsR(), cx = R[0] + R[2] / 2, cy = R[1] + R[3] / 2;
  at(key + '.oe', T, () => { tsnd('OV.erupt'); lp({ kind: 'flash', x: cx, y: cy, s: 460, life: .55, rgb: CL, a: .95 }); ringSparks(2.8); burst(cx, cy, 70, 460, GOLDW, 40); for (let q = 0; q < 40; q++) lp({ kind: 'ember', x: cx + rnd(-90, 90), y: cy + rnd(-20, 20), vx: rnd(-160, 160), vy: -rnd(60, 220), drag: 1.6, life: rnd(.7, 1.1), s: rnd(3, 4.6), rgb: q % 3 ? GOLD : GOLDW }); });
  wash(GOLD, t >= T ? .4 * Math.exp(-(t - T) * 4.5) : 0); ringsAt(t, [[T, 2.6]]); }
const eruptJolt = (t, T) => [shake(t - T, 7, 55, 9), shake(t - T, 5, 45, 9)];
// three waves of coins from every screen edge into the bars' edges (B / E-H)
const SE = DONE0 + .15, SX = DONE0 + 1.05, SW3 = [0, 1, 2].map(k => SX + .4 + k * .62), SN = [40, 70, 110], ST0 = SW3[2] + .42;
function stormCoins() { const L = []; SW3.forEach((pt, w) => { for (let q = 0; q < SN[w]; q++) { const side = q % 4, sx = side === 0 ? rnd(0, VW) : side === 1 ? VW + 30 : side === 2 ? rnd(0, VW) : -30, sy = side === 0 ? -30 : side === 2 ? VH + 30 : rnd(0, VH), [tx, ty] = edgeTo(sx, sy), ta = pt - rnd(0, .32), dur = Math.hypot(tx - sx, ty - sy) / 1900 + .1; L.push({ sx, sy, tx, ty, ta, ts: ta - dur, w }); } }); return L; }
function storm(t, key, waves = true) { const R = barsR(), cx = R[0] + R[2] / 2, cy = R[1] + R[3] / 2;
  at(key + '.oc', SE, () => tsnd('OV.crackle')); erupt(t, key, SX); if (!waves) return;
  if (!S['cw' + key]) S['cw' + key] = stormCoins(); const C = S['cw' + key];
  SW3.forEach((p, k) => at(key + '.ow' + k, p, () => { tsnd('OV.wave', k); ringSparks(1.2 + .6 * k); lp({ kind: 'flash', x: cx, y: cy, s: 140 + 60 * k, life: .35, rgb: CL, a: .8 }); }));
  SW3.forEach((p, k) => wash(GOLD, t >= p ? (.05 + .04 * k) * Math.exp(-(t - p) * 7) : 0));
  ctx.save(); ctx.globalCompositeOperation = 'lighter';
  C.forEach((c, n) => { if (t < c.ts || t > c.ta + .05) { if (t >= c.ta) at(key + '.oa' + n, c.ta, () => { if (n % 3 === 0) lp({ kind: 'flash', x: c.tx, y: c.ty, s: 18, life: .18, rgb: CL, a: .8 }); if (n % 7 === 0) tsnd('OV.tick', (n / 7) % 15); }); return; }
    const u = clamp((t - c.ts) / (c.ta - c.ts)), e = eIn(u), e0 = eIn(Math.max(0, u - .25)), x = c.sx + (c.tx - c.sx) * e, y = c.sy + (c.ty - c.sy) * e; lstreak(c.sx + (c.tx - c.sx) * e0, c.sy + (c.ty - c.sy) * e0, x, y, 6 + c.w, .9, GOLD); lspark(x, y, 3 + .5 * c.w, 1, GOLDW); });
  ctx.restore(); ringsAt(t, SW3.map((p, k) => [p, 1.1 + .5 * k])); }
function stormJolt(t, waves = true) { let x = 0, y = 0; const c = t > SE && t < SX ? Math.pow((t - SE) / (SX - SE), 1.5) : 0; x += rnd(-3.5, 3.5) * c; y += rnd(-2.5, 2.5) * c;
  const [ex, ey] = eruptJolt(t, SX); x += ex; y += ey; if (waves) SW3.forEach((p, k) => { x += shake(t - p, 2 + 1.2 * k); y += Math.max(0, shake(t - p, 3 + 1.5 * k, 50, 13)); }); return [x, y]; }

// ---- the tenth-level stat screen: one panel mid-screen, a "Level 20" header, health/mana gauges, five stat rows, the
// talent row; the rows differ per mode: 'grand' (the locked sheet's recipe at double size), 'gauge', 'feed', 'compare' ----
const GX = VW / 2 - 280, GW = 560, GTOP = 96, GHH = 66, GRH = 44, GBY = GTOP + GHH, GR0 = GBY + 70, GBH = 70 + GRH * 5 + 16, GTALH = 70;
const gRow = i => GR0 + i * GRH;
function gsched(T0, mode) { const gap = mode === 'feed' ? .17 : .11, st = [], en = []; let c = T0 + 1.25;
  for (let i = 0; i < 5; i++) { st.push(c); const n = gainOf(i); en.push(mode === 'compare' ? c + .14 : c + (n - 1) * gap); c = en[i] + (mode === 'compare' ? .3 : .24); }
  return { gap, st, en, TT: en[4] + .5 }; }
const gLen = (T0, mode) => gsched(T0, mode).TT + 2.6;
// where a row's value sits (right aligned) and its +N
const GVX = GX + GW - 110, GNX = GX + GW - 26;
function gsheet(t, key, T0, mode, TC) { const G = gsched(T0, mode), { st, en, gap, TT } = G;
  if (t < T0 - .01 || t > TC + .6) return;
  // header: a bar that opens from its center with glowing ends, then the body grows down from it
  const hu = clamp((t - T0) / .22), hc = clamp((t - TC - .3) / .2), hw = GW * (t < TC + .3 ? eOut(hu) : 1 - eIn(hc));
  at(key + '.go', T0, () => { tsnd('GS.open'); lp({ kind: 'flash', x: VW / 2, y: GTOP + GHH / 2, s: 160, life: .35, rgb: CL, a: .8 }); });
  const bu = clamp((t - T0 - .24) / .34), bump = t >= T0 + .58 ? 10 * Math.exp(-(t - T0 - .58) * 16) * Math.sin((t - T0 - .58) * 40) : 0,
    tg = clamp((t - (TT - .22)) / .2), tbump = t >= TT - .02 ? 6 * Math.exp(-(t - TT + .02) * 16) * Math.sin((t - TT + .02) * 40) : 0, full = GBH + GTALH * eOut(tg) + (tg > 0 ? tbump : 0),
    cu = clamp((t - TC) / .3), bh = t < TC ? (t < T0 + .58 ? full * eOut(bu) : full + bump) : full * (1 - eIn(cu));
  at(key + '.gg', T0 + .24, () => tsnd('GS.grow')); at(key + '.g2', TT - .22, () => tsnd('T18.grow2')); at(key + '.gc', TC + .3, () => tsnd('GS.close'));
  if (hw < 2) return;
  ctx.save();
  // the body
  if (bh > .5) { ctx.fillStyle = 'rgba(10,10,14,.94)'; ctx.beginPath(); ctx.roundRect(GX, GBY - 8, GW, bh + 8, [0, 0, 12, 12]); ctx.fill();
    ctx.strokeStyle = 'rgba(255,211,106,.35)'; ctx.lineWidth = 1; ctx.beginPath(); ctx.moveTo(GX + .5, GBY); ctx.lineTo(GX + .5, GBY + bh - 12); ctx.arcTo(GX + .5, GBY + bh - .5, GX + 12, GBY + bh - .5, 12); ctx.lineTo(GX + GW - 12, GBY + bh - .5); ctx.arcTo(GX + GW - .5, GBY + bh - .5, GX + GW - .5, GBY + bh - 12, 12); ctx.lineTo(GX + GW - .5, GBY); ctx.stroke();
    ctx.save(); ctx.beginPath(); ctx.rect(GX, GBY, GW, bh); ctx.clip(); gbody(t, key, T0, mode, G, TC); ctx.restore();
    const ga = t < TC ? Math.max(1 - clamp((t - T0 - .58) / .25), 1 - clamp((t - TT - .05) / .25) - (t < TT - .22 ? 1 : 0)) : 1 - clamp((t - TC - .25) / .1);
    if (ga > 0) { ctx.fillStyle = `rgba(255,211,106,${ga})`; ctx.fillRect(GX + 2, GBY + bh - 3, GW - 4, 3); ctx.save(); ctx.globalCompositeOperation = 'lighter'; const g = ctx.createLinearGradient(0, GBY + bh - 16, 0, GBY + bh + 3); g.addColorStop(0, 'rgba(255,211,106,0)'); g.addColorStop(1, `rgba(255,211,106,${.4 * ga})`); ctx.fillStyle = g; ctx.fillRect(GX + 2, GBY + bh - 16, GW - 4, 19); ctx.restore(); } }
  // the header bar
  const hx = VW / 2 - hw / 2; ctx.fillStyle = 'rgba(10,10,14,.96)'; ctx.beginPath(); ctx.roundRect(hx, GTOP, hw, GHH, bh > 4 ? [12, 12, 0, 0] : 12); ctx.fill(); ctx.strokeStyle = 'rgba(255,211,106,.45)'; ctx.lineWidth = 1; ctx.stroke();
  ctx.save(); ctx.beginPath(); ctx.rect(hx, GTOP, hw, GHH); ctx.clip();
  const ta = clamp((t - T0 - .1) / .2), pop = t >= T0 + .1 ? 1 + .25 * Math.exp(-(t - T0 - .1) * 10) : 1;
  ctx.save(); ctx.translate(VW / 2, GTOP + 46); ctx.scale(pop, pop); txt('Level 20', 0, 0, `700 40px ${SERIF}`, '#ffd36a', 'center', ta, '1px'); ctx.restore();
  hair(GX + 30, GTOP + GHH - 1, GW - 60, .5 * ta); ctx.restore();
  if (hu < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; [hx, hx + hw].forEach(ex => { lglow(ex, GTOP + GHH / 2, 40, GOLD, .9 * (1 - hu)); ctx.fillStyle = `rgba(255,240,200,${1 - hu})`; ctx.fillRect(ex - 1.5, GTOP, 3, GHH); }); ctx.restore(); }
  ctx.restore();
  // the biggest gain: the sheet's side borders light gold beside its row (lit hairlines), breathing
  const lit = t >= en[4] + .1 && t < TC ? clamp((t - en[4] - .1) / .2) : 0;
  if (lit > 0 && bh > gRow(TOPG) - GBY + GRH) { const br = .5 + .5 * Math.sin((t - en[4]) * Math.PI * 2 / 1.5 - 1.57), ry = gRow(TOPG) + 4;
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    [[GX, 1], [GX + GW, -1]].forEach(([bx, d]) => { ctx.fillStyle = `rgba(255,225,140,${lit * (.55 + .45 * br)})`; ctx.fillRect(bx - 3, ry, 6, GRH - 8);
      const g = ctx.createLinearGradient(bx, 0, bx + d * 70, 0); g.addColorStop(0, `rgba(255,211,106,${lit * (.35 + .3 * br)})`); g.addColorStop(1, 'rgba(255,211,106,0)'); ctx.fillStyle = g; ctx.fillRect(Math.min(bx, bx + d * 70), ry, 70, GRH - 8);
      lglow(bx, ry + (GRH - 8) / 2, 52 + 20 * br, GOLD, lit * (.6 + .4 * br)); });
    ctx.restore(); } }

function gbody(t, key, T0, mode, G, TC) { const { st, en, gap, TT } = G, x = GX, w = GW, y0 = GBY;
  // health and mana gained: two gauges filling from the old max's share to full as the gains count
  const g0 = T0 + .62, hp = cntTo(0, HP[1] - HP[0], g0, t, .6), mp = cntTo(0, MP[1] - MP[0], g0, t, .6), gf = clamp((t - g0) / .6);
  at(key + '.hm', g0 + .6, () => tsnd('GS.hm'));
  [[0, 'Health', hp, HP, '54,210,74', '#36d24a'], [1, 'Mana', mp, MP, '74,140,255', '#7fb2ff']].forEach(([k, nm, v, M, rgb, col]) => { const gx = x + 30 + k * (w / 2 - 10), gw = w / 2 - 50, sh = M[0] / M[1], f = sh + (1 - sh) * eOut(gf);
    txt(nm, gx, y0 + 30, `600 18px ${F}`, '#e2dac6'); txt(t >= g0 ? `+${v}` : '+0', gx + gw, y0 + 30, `800 20px ${F}`, t >= g0 ? col : '#6b665c', 'right');
    ctx.fillStyle = 'rgba(255,255,255,.08)'; ctx.fillRect(gx, y0 + 40, gw, 8); ctx.fillStyle = col; ctx.fillRect(gx, y0 + 40, gw * f, 8);
    if (gf > 0 && gf < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = '#fff'; ctx.fillRect(gx + gw * f - 2, y0 + 38, 2, 12); lglow(gx + gw * f, y0 + 44, 18, rgb, .8); ctx.restore(); }
    const fin = t - g0 - .6; if (fin > 0 && fin < .6) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(gx + gw / 2, y0 + 44, gw / 2, rgb, .4 * (1 - fin / .6)); ctx.restore(); } });
  hair(x + 20, y0 + 62, w - 40, .3);
  // one gold highlight steps down to the row being counted ('grand', 'feed')
  if (mode === 'grand' || mode === 'feed') { let cur = -1; for (let i = 0; i < 5; i++) if (t >= st[i] - .04) cur = i; const ha = cur < 0 ? 0 : 1 - clamp((t - en[4] - .15) / .25);
    if (ha > 0) { const s = st[cur] - .04, from = gRow(Math.max(0, cur - 1)), hy = from + (gRow(cur) - from) * eOut(clamp((t - s) / .09)), g = ctx.createLinearGradient(x + 6, 0, x + w - 6, 0);
      g.addColorStop(0, `rgba(255,211,106,${.24 * ha})`); g.addColorStop(1, 'rgba(255,211,106,0)'); ctx.fillStyle = g; ctx.fillRect(x + 6, hy + 2, w - 12, GRH - 4); ctx.fillStyle = `rgba(255,211,106,${.85 * ha})`; ctx.fillRect(x + 6, hy + 2, 3, GRH - 4); } }
  for (let i = 0; i < 5; i++) gstat(t, key, T0, mode, G, i);
  // the talent point: the sheet grows one more row, a gold-edged row drops, squashes and stamps in
  const ty = GR0 + 5 * GRH + 18; hair(x + 20, ty - 8, w - 40, .3);
  if (t >= TT - .14) { ctx.save(); ctx.beginPath(); ctx.rect(x, ty - 6, w, 200); ctx.clip(); at(key + '.gt', TT, () => { tsnd('GS.tal'); lp({ kind: 'flash', x: VW / 2, y: ty + 22, s: 200, life: .4, rgb: '255,211,106', a: .75 }); burst(VW / 2, ty + 22, 30, 300); });
    const age = t - TT, u = clamp((t - (TT - .14)) / .14), dy = -26 * (1 - eIn(u)) + (age >= 0 && age < .12 ? 3 * Math.sin(age * 80) * (1 - age / .12) : 0), sq = age >= 0 && age < .16 ? 1 - .16 * Math.sin(age / .16 * Math.PI) : 1, gl = age >= 0 ? Math.exp(-age * 2.5) : 0;
    ctx.save(); ctx.translate(VW / 2, ty + 44 + dy); ctx.scale(1 + (1 - sq) * .4, sq); ctx.translate(-VW / 2, -(ty + 44));
    ctx.fillStyle = 'rgba(255,211,106,.13)'; ctx.beginPath(); ctx.roundRect(x + 14, ty, w - 28, 44, 7); ctx.fill(); ctx.strokeStyle = `rgba(255,211,106,${.5 + .5 * gl})`; ctx.lineWidth = 1.5 + 1.5 * gl; ctx.stroke();
    if (gl > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(VW / 2, ty + 22, 160, '255,211,106', .3 * gl); ctx.restore(); }
    txt('+1 Talent point', VW / 2, ty + 31, `800 26px ${F}`, '#ffd36a', 'center'); ctx.restore(); ctx.restore(); } }

const ROWSNAP = (T0, i) => T0 + .64 + i * .07;
function gstat(t, key, T0, mode, G, i) { const { st, en, gap } = G, [, , o, n] = STATS[i], ry = gRow(i), s0 = st[i], s1 = en[i], N = n - o, big = i === TOPG, x = GX, w = GW;
  const k = t < s0 - .001 ? 0 : Math.min(N, Math.floor((t - s0) / gap + 1e-6) + 1), since = k > 0 ? t - (s0 + (k - 1) * gap) : -1, done = mode === 'compare' ? t >= s1 : k >= N && t >= s1, live = t >= s0 - .04 && !done;
  // the row comes in: snaps in from the left (grand, feed, compare) or its gauge fills to the old value (gauge)
  const snT = ROWSNAP(T0, i), su = clamp((t - snT) / .14); at(key + '.sn' + i, snT, () => tsnd(mode === 'gauge' ? 'GS.fill' : 'GS.snap', i));
  if (t < snT) return;
  // the +N slam: 1.8x to 1 over 0.12 s, a thud and a row jolt
  const sl = t - s1, slS = sl >= 0 ? 1 + .8 * (1 - eIn(clamp(sl / .12))) : 0; if (mode !== 'compare') at(key + '.sl' + i, s1 + .12, () => { tsnd('GS.slam', i); lp({ kind: 'flash', x: GNX - 20, y: ry + 22, s: big ? 110 : 70, life: .3, rgb: '30,255,0', a: .5 }); burst(GNX - 20, ry + 22, big ? 18 : 8, big ? 220 : 150, '160,255,140'); });
  const jolt = sl >= .12 && sl < .26 ? 5 * Math.sin((sl - .12) * 70) * (1 - (sl - .12) / .14) : 0;
  ctx.save(); ctx.translate(mode === 'gauge' ? 0 : -60 * (1 - eBack(su)), jolt); ctx.globalAlpha *= mode === 'gauge' ? 1 : clamp(su / .4);
  if (done && sl < .3) { const u = sl / .3, bx = x + 6 + (w - 12) * eOut(u), g = ctx.createLinearGradient(bx - 90, 0, bx, 0); g.addColorStop(0, 'rgba(30,255,0,0)'); g.addColorStop(1, `rgba(30,255,0,${.35 * (1 - u * .6)})`); ctx.fillStyle = g; ctx.fillRect(Math.max(x + 6, bx - 90), ry + 2, Math.min(90, bx - x - 6), GRH - 4); }
  const nameY = mode === 'gauge' ? ry + 22 : ry + 30;
  txt(STAT_NAMES[i], x + 30, nameY, `600 ${mode === 'gauge' ? 19 : 22}px ${F}`, live ? '#fff3c8' : '#e2dac6');
  if (mode === 'compare') { comparePart(t, key, i, ry, s0, s1, o, n, big); ctx.restore(); return; }
  if (mode === 'gauge') gaugePart(t, key, T0, i, ry, s0, s1, o, n, k, since, done);
  if (mode === 'feed') feedPart(t, key, i, ry, s0, gap, N);
  else for (let p = 1; p <= N; p++) at(key + '.tk' + i + '.' + p, s0 + (p - 1) * gap, () => { tsnd('GS.strike', p + i); lp({ kind: 'flash', x: GVX - 16, y: (mode === 'gauge' ? ry + 16 : ry + 22), s: 40, life: .2, rgb: CL, a: .7 }); });
  const v = o + k, pop = since >= 0 && since < .12 ? 1 + .32 * (1 - since / .12) : 1, vy = mode === 'gauge' ? ry + 23 : ry + 31;
  ctx.save(); ctx.translate(GVX, vy); ctx.scale(pop, pop); txt(String(v), 0, 0, `700 ${mode === 'gauge' ? 22 : 26}px ${F}`, done ? '#1eff00' : live ? '#fff6d0' : '#fff', 'right'); ctx.restore();
  if (done) { const a = clamp(sl / .15), hop = sl > .15 && sl < .35 ? -4 * Math.sin((sl - .15) / .2 * Math.PI) : 0; ctx.save(); ctx.globalAlpha *= a; arrowUp(GVX + 18, vy - 8 + hop, 9, '#1eff00'); ctx.restore();
    ctx.save(); ctx.translate(GNX, vy); ctx.scale(slS, slS); txt('+' + N, 0, 0, `800 ${big ? 26 : 23}px ${F}`, big ? '#5dff3a' : '#1eff00', 'right', Math.min(1, .4 + sl / .12)); ctx.restore(); }
  ctx.restore(); }

// gauge: every stat a wide gauge (0..80); it fills to the old value as the row comes in, then each point extends it with a white
// front, the gained part bright green
const GGX = GX + 30, GGW = GW - 60, GSC = 80;
function gaugePart(t, key, T0, i, ry, s0, s1, o, n, k, since, done) { const snT = ROWSNAP(T0, i), fu = eOut(clamp((t - snT) / .32)), gy = ry + 31, px = GGW / GSC;
  ctx.fillStyle = 'rgba(255,255,255,.07)'; ctx.fillRect(GGX, gy, GGW, 9);
  const ow = o * px * fu; ctx.fillStyle = 'rgba(255,196,80,.85)'; ctx.fillRect(GGX, gy, ow, 9);
  if (fu < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = '#fff'; ctx.fillRect(GGX + ow - 2, gy - 2, 2, 13); lglow(GGX + ow, gy + 4, 20, GOLD, .8); ctx.restore(); }
  if (k > 0) { const gk = since < .1 ? (k - 1) + eOut(since / .1) : k, gw = gk * px, gx = GGX + o * px;
    ctx.fillStyle = done ? '#1eff00' : '#bfffb0'; ctx.fillRect(gx, gy, gw, 9);
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; if (!done || t - s1 < .3) { ctx.fillStyle = '#fff'; ctx.fillRect(gx + gw - 2, gy - 3, 3, 15); lglow(gx + gw, gy + 4, 30, '120,255,100', .9); }
    lglow(gx + gw / 2, gy + 4, 26 + gw, '30,255,0', done ? .35 + .25 * Math.exp(-(t - s1) * 3) : .5); ctx.restore(); } }

// feed: each point is a bundle of coins flying in from a screen edge; it hits the value and strikes it up by one
const FEED = (() => { const L = []; for (let i = 0; i < 5; i++) for (let p = 0; p < gainOf(i); p++) { const side = (i * 3 + p) % 3, sx = side === 0 ? VW + 40 : side === 1 ? rnd(VW * .55, VW) : rnd(VW * .3, VW * .9), sy = side === 0 ? rnd(120, 600) : side === 1 ? -40 : VH + 40;
  const cs = []; for (let q = 0; q < 7; q++) cs.push({ ox: rnd(-60, 60), oy: rnd(-60, 60), d: rnd(0, .09), w: q === 0 ? 1 : 0 }); L.push({ i, p, sx, sy, cs }); } return L; })();
function feedPart(t, key, i, ry, s0, gap, N) { const tx = GVX - 16, ty = ry + 22;
  FEED.filter(f => f.i === i).forEach(f => { const ta = s0 + f.p * gap;
    at(key + '.fd' + i + '.' + f.p, ta, () => { tsnd('GS.coin', f.p + i); lp({ kind: 'flash', x: tx, y: ty, s: 70, life: .22, rgb: CL, a: .9 }); burst(tx, ty, 14, 240); });
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    f.cs.forEach(c => { const a1 = ta - c.d * .4, dur = .42, u = (t - (a1 - dur)) / dur; if (u < 0 || u > 1) return; const e = eIn(u), e0 = eIn(Math.max(0, u - .22)), sx = f.sx + c.ox, sy = f.sy + c.oy, X = sx + (tx - sx) * e, Y = sy + (ty - sy) * e;
      lstreak(sx + (tx - sx) * e0, sy + (ty - sy) * e0, X, Y, c.w ? 12 : 6, .95, GOLD); lspark(X, Y, c.w ? 6 : 3.2, 1, GOLDW); });
    ctx.restore(); });
  const last = s0 + (N - 1) * gap, rec = t - s0; if (rec > -.02 && t < last + .2) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(tx, ty, 50, GOLD, .35); ctx.restore(); } }

// compare: the old value, struck through by a gold line, then the new value slams in beside it (old -> new, +N)
const COX = GX + GW - 230;
function comparePart(t, key, i, ry, s0, s1, o, n, big) { const vy = ry + 31, cu = clamp((t - s0) / .1), sl = t - s1, live = t >= s0 - .04 && t < s1 + .2;
  at(key + '.cx' + i, s0, () => tsnd('GS.cross', i));
  at(key + '.cs' + i, s1 + .1, () => { tsnd('GS.slam', i); lp({ kind: 'flash', x: GVX + 30, y: ry + 22, s: big ? 120 : 80, life: .3, rgb: '30,255,0', a: .5 }); burst(GVX + 30, ry + 22, big ? 18 : 9, big ? 220 : 150, '160,255,140'); });
  const ow = txt(String(o), COX, vy, `700 26px ${F}`, t >= s0 ? '#8a8478' : '#fff', 'left');
  if (cu > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = 'rgba(255,211,106,.95)'; ctx.fillRect(COX - 4, vy - 9, (ow + 8) * eOut(cu), 3); if (cu < 1) lglow(COX - 4 + (ow + 8) * cu, vy - 8, 16, GOLD, .9); ctx.restore(); }
  if (sl >= -.02) { const a = clamp((sl + .02) / .08); ctx.save(); ctx.globalAlpha *= a; ctx.strokeStyle = '#ffd36a'; ctx.lineWidth = 2.5; ctx.beginPath(); ctx.moveTo(COX + ow + 16, vy - 9); ctx.lineTo(COX + ow + 44, vy - 9); ctx.stroke(); ctx.fillStyle = '#ffd36a'; ctx.beginPath(); ctx.moveTo(COX + ow + 52, vy - 9); ctx.lineTo(COX + ow + 42, vy - 15); ctx.lineTo(COX + ow + 42, vy - 3); ctx.closePath(); ctx.fill(); ctx.restore();
    const ss = sl >= 0 ? 1 + 1.0 * (1 - eIn(clamp(sl / .12))) : 2, jy = sl >= .12 && sl < .26 ? 3 * Math.sin((sl - .12) * 70) * (1 - (sl - .12) / .14) : 0;
    ctx.save(); ctx.translate(GVX + 46, vy + jy); ctx.scale(ss, ss); txt(String(n), 0, 0, `800 ${big ? 30 : 27}px ${F}`, '#1eff00', 'right', Math.min(1, .3 + sl / .1)); ctx.restore();
    if (sl > .12) txt('+' + (n - o), GNX, vy, `800 ${big ? 24 : 21}px ${F}`, big ? '#5dff3a' : '#1eff00', 'right', clamp((sl - .12) / .15)); } }

// ---- B. Coin storm ----
function makeO(key, name, desc, o) { const L = o.len; return makeX(key, name, desc, { len: L, view: WHOLE, noSheet: true, mute: o.mute, jolt: o.jolt, inner: o.inner,
  post(t, P, k) { if (o.build) o.build(t, k); gsheet(t, k, o.T0, o.mode || 'grand', L - 1.0); } }); }
const OPT_STORM = makeO('B', 'B. Coin storm', 'Shown on the whole game screen. The locked coins and pumps play, but the charge doesn’t stop at full: the bars go white-hot and crackle, sparks spit off them and the frame shakes harder. It erupts (the biggest flash and hit, a gold wash, a huge ring), then three waves of coins pour in from every screen edge (40, then 70, then 110) and strike the bars, each ending in a heavier pump and a bigger chord. Then the Grand sheet opens mid-screen (the same on every option of this page, so you compare the build-ups).', {
  len: gLen(ST0, 'grand'), T0: ST0, jolt: t => stormJolt(t), inner: t => ovHeat(crackOf(t, SE, SX)), build: (t, k) => storm(t, k) });

// ---- C. Overflow: the bars keep filling past full, a white-hot overflow grows out of the frame in four surges, snaps back, erupts ----
const OFS = [0, 1, 2, 3].map(k => DONE0 + .2 + k * .3), OFL = [70, 150, 250, 380], OFB = OFS[3] + .45, OFE = OFB + .26, OT0 = OFE + .5;
function ofLen(t) { if (t < OFS[0]) return 0; if (t >= OFB) return OFL[3] * (1 - eIn(clamp((t - OFB) / .1))); let k = 0; while (k < 3 && t >= OFS[k + 1]) k++;
  const from = k ? OFL[k - 1] : 0, u = (t - OFS[k]) / .14, e = u < 1 ? eOut(u) : 1 + .06 * Math.exp(-(u - 1) * 3) * Math.sin((u - 1) * 9);
  return (from + (OFL[k] - from) * Math.min(1.06, e)) + Math.sin(t * 61) * 2 + Math.sin(t * 37) * 2; }
const OPT_FLOW = makeO('C', 'C. Overflow', 'Shown on the whole game screen. The locked coins and pumps play, then the bars keep filling past full: a white-hot overflow pushes out past the frame’s right edge in four surges, each longer than the last, with a deeper hit and a harder shake, sparks streaming off its tip. You can see how far it overloads. At its longest it snaps back into the frame, a beat of silence, and the frame erupts (the biggest flash and hit, a gold wash, a huge ring). A streak of light shoots from the frame to open the Grand sheet.', {
  len: gLen(OT0, 'grand'), T0: OT0,
  jolt(t) { let x = 0, y = 0; OFS.forEach((s, k) => { x += shake(t - s, 2 + 1.5 * k); y += shake(t - s, 1.5 + k, 50, 12); }); const c = t > OFS[0] && t < OFB ? (t - OFS[0]) / (OFB - OFS[0]) : 0; x += rnd(-2.5, 2.5) * c; y += rnd(-1.5, 1.5) * c; const [ex, ey] = eruptJolt(t, OFE); return [x + ex, y + ey]; },
  inner(t) { const L = ofLen(t), c = t > OFS[0] && t < OFB + .1 ? Math.min(1, .4 + (t - OFS[0]) / (OFB - OFS[0])) : 0; ovHeat(c * .8 + crackOf(t, OFB + .1, OFE) * .5);
    if (L < 1) return; const R = barsR(), x0 = R[0] + R[2], fl = .85 + .15 * Math.sin(t * 47);
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    [[PF.hy, PF.hh, '54,210,74'], [PF.my, PF.mh, '74,140,255']].forEach(([y, h, rgb]) => { const g = ctx.createLinearGradient(x0, 0, x0 + L, 0); g.addColorStop(0, `rgba(255,250,235,${fl})`); g.addColorStop(.75, `rgba(255,236,190,${.9 * fl})`); g.addColorStop(1, 'rgba(255,211,106,.6)'); ctx.fillStyle = g; ctx.fillRect(x0, y, L, h);
      for (let q = 0; q < L; q += 24) lglow(x0 + q, y + h / 2, 16 + h, GOLD, .25); lglow(x0 + L, y + h / 2, 26 + h, GOLDW, .9); ctx.fillStyle = '#fff'; ctx.fillRect(x0 + L - 3, y - 2, 3, h + 4);
      if (S.dt > 0 && Math.random() < .9 * S.dt * 60) lp({ x: x0 + L, y: y + rnd(0, h), vx: rnd(60, 260), vy: rnd(-120, 120), drag: 3, life: rnd(.2, .4), s: 2.4, rgb: GOLDW }); });
    ctx.restore(); },
  build(t, k) { at(k + '.of0', OFS[0] - .1, () => tsnd('OV.crackle')); OFS.forEach((s, q) => at(k + '.of' + q, s, () => tsnd('OF.surge', q))); at(k + '.ofb', OFB, () => { tsnd('OF.snap'); const R = barsR(); lp({ kind: 'flash', x: R[0] + R[2], y: R[1] + R[3] / 2, s: 120, life: .2, rgb: CL, a: .8 }); });
    erupt(t, k, OFE);
    const u = (t - (OT0 - .18)) / .2, R = barsR(); if (u > 0 && u < 1.6) { const e = eIn(clamp(u)), sx = R[0] + R[2], sy = R[1] + R[3] / 2, ex = VW / 2, ey = GTOP + GHH / 2, hx = sx + (ex - sx) * e, hy = sy + (ey - sy) * e, tl = Math.max(0, e - .4), a = u < 1 ? 1 : 1 - (u - 1) / .6;
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(sx + (ex - sx) * tl, sy + (ey - sy) * tl, hx, hy, 16, a, GOLD); if (u < 1) lspark(hx, hy, 7, 1, GOLDW); ctx.restore(); } } });

// ---- D. Collapsing rings: four rings close in from the screen edges onto the bars, faster each time, coins riding them ----
const CRS = [0, 1, 2, 3].map(k => DONE0 + .05 + [0, .5, .92, 1.26][k]), CRD = [.85, .7, .56, .44], CRH = CRS.map((s, k) => s + CRD[k]), CRE = CRH[3] + .3, CT0 = CRE + .5;
function crRing(t, k) { const u = (t - CRS[k]) / CRD[k]; if (u < 0 || u >= 1) return; const R = barsR(), cx = R[0] + R[2] / 2, cy = R[1] + R[3] / 2, r0 = 1300, r1 = R[2] / 2 + 6, e = u * u, r = r0 + (r1 - r0) * e, a = Math.min(1, u * 4), Y = R[3] / 2 + 6 + (r - r1) * .55;
  ctx.save(); ctx.globalCompositeOperation = 'lighter';
  for (const [lw, al, col] of [[18 + 6 * k, .12, GOLD], [6 + 2 * k, .45, GOLD], [2, .95, GOLDW]]) { ctx.strokeStyle = `rgba(${col},${al * a})`; ctx.lineWidth = lw; ctx.beginPath(); ctx.ellipse(cx, cy, r, Y, 0, 0, 7); ctx.stroke(); }
  const n = 14 + 8 * k; for (let q = 0; q < n; q++) { const th = q / n * 6.283 + t * (.6 + .4 * k) * (k % 2 ? -1 : 1); lspark(cx + Math.cos(th) * r, cy + Math.sin(th) * Y, 3.2 + .4 * k, a, GOLDW); }
  ctx.restore(); }
const OPT_RINGS = makeO('D', 'D. Collapsing rings', 'Shown on the whole game screen. The locked coins and pumps play, then rings of gold light close in from the edges of the screen onto your bars, coins riding around each one: four of them, each faster and brighter than the last, each with a low rising whum as it closes. Every ring that lands is a heavy pump with a chord, and the bars get hotter with each. The last one collapses into the frame, a beat of silence, then the eruption (the biggest flash and hit, a gold wash, a huge ring) and the Grand sheet opens.', {
  len: gLen(CT0, 'grand'), T0: CT0,
  jolt(t) { let x = 0, y = 0; CRH.forEach((h, k) => { x += shake(t - h, 2 + 1.5 * k); y += Math.max(0, shake(t - h, 3 + 1.6 * k, 50, 13)); }); const c = t > CRH[3] && t < CRE ? (t - CRH[3]) / (CRE - CRH[3]) : 0; x += rnd(-2, 2) * c; const [ex, ey] = eruptJolt(t, CRE); return [x + ex, y + ey]; },
  inner(t) { let h = 0; CRH.forEach((p, k) => { if (t >= p) h = (k + 1) / 4; }); ovHeat(t < CRE ? h * .9 : crackOf(t, CRE - .01, CRE)); },
  build(t, k) { const R = barsR(), cx = R[0] + R[2] / 2, cy = R[1] + R[3] / 2;
    CRS.forEach((s, q) => { at(k + '.cw' + q, s, () => tsnd('CR.whum', q)); at(k + '.ch' + q, CRH[q], () => { tsnd('CR.hit', q); ringSparks(1 + .5 * q); lp({ kind: 'flash', x: cx, y: cy, s: 140 + 50 * q, life: .3, rgb: CL, a: .85 }); burst(cx, cy, 16 + 8 * q, 260 + 40 * q); }); });
    CRH.forEach((p, q) => wash(GOLD, t >= p ? (.04 + .03 * q) * Math.exp(-(t - p) * 7) : 0));
    for (let q = 0; q < 4; q++) crRing(t, q); ringsAt(t, CRH.map((p, q) => [p, 1 + .45 * q])); erupt(t, k, CRE); } });

// ---- page 2: the stat screens, each after the Coin storm ----
const OPT_GRAND = makeO('E', 'E. Grand sheet', 'The Coin storm plays, then the stat screen: the locked sheet’s whole recipe at double size, mid-screen. A “Level 20” header opens from its center with glowing ends and a chord, the sheet grows down from it with a glowing gold edge and a spring bump. Health and mana gauges fill to full with their gains and a soft chime; the five stats snap in from the left with a tick each; a gold highlight steps down the rows and every point is a typewriter strike that pops the number; each finished gain slams in (+N, 1.8x to 1), a thud and a row jolt, the value turning green. The biggest gain lights the sheet’s side borders gold, breathing, until it closes. Last, the sheet grows one more row and “+1 Talent point” drops, squashes and stamps in with a deep chord.', {
  len: gLen(ST0, 'grand'), T0: ST0, mode: 'grand', jolt: t => stormJolt(t), inner: t => ovHeat(crackOf(t, SE, SX)), build: (t, k) => storm(t, k) });
const OPT_GAUGE = makeO('F', 'F. Gauge sheet', 'The Coin storm plays, then the stat screen, with the Grand sheet’s header, health/mana gauges and talent row. Every stat is a wide gold gauge: as the rows come in, each gauge fills to its old value in a cascade with a note each. Then each stat’s gain extends its gauge point by point, a white-hot front and a green glow on the gained part, a strike and a pop of the number each point; the +N slams in with a thud when it finishes.', {
  len: gLen(ST0, 'gauge'), T0: ST0, mode: 'gauge', jolt: t => stormJolt(t), inner: t => ovHeat(crackOf(t, SE, SX)), build: (t, k) => storm(t, k) });
const FT0 = SX + .45;
const OPT_FEED = makeO('G', 'G. Coin-fed rows', 'The charge-up and eruption play, but the coins don’t go to the bars: the Grand sheet opens right after the eruption, and the coins feed it. Every point is a bundle of coins flying in from a screen edge, led by one big coin; it hits its stat’s value with a flash, a burst of sparks and a coin hit, and strikes the number up by one. When a stat’s coins run out, its +N slams in with a thud. The talent point stamps in last.', {
  len: gLen(FT0, 'feed'), T0: FT0, mode: 'feed', jolt: t => stormJolt(t, false), inner: t => ovHeat(crackOf(t, SE, SX)), build: (t, k) => storm(t, k, false) });
const OPT_CMP = makeO('H', 'H. Before and after', 'The Coin storm plays, then the stat screen, with the Grand sheet’s header, gauges and talent row. Every row shows its old value. Row by row, a gold line strikes through the old value with a scratch, an arrow appears, and the new value slams in beside it in green (2x to 1) with a thud and a jolt, then the +N fades in. Reads like the game’s own tooltip compare, big.', {
  len: gLen(ST0, 'compare'), T0: ST0, mode: 'compare', jolt: t => stormJolt(t), inner: t => ovHeat(crackOf(t, SE, SX)), build: (t, k) => storm(t, k) });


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
const TPAGE = 'A,B,C,D,E,F'.split(','); for (const k of Object.keys(OPTS)) if (!TPAGE.includes(k)) delete OPTS[k];
