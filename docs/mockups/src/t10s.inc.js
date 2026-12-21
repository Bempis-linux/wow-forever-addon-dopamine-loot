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

// ---- B. Overload: the charge goes past full, the frame erupts, three waves of coins from every screen edge, a double-size sheet ----
const OVC = DONE0 + .15, OVE = DONE0 + 1.05, OVW = [0, 1, 2].map(k => OVE + .4 + k * .62), OVN = [40, 70, 110];
const OVR = i => OVW[2] + .55 + i * .26 + (i === 5 ? .14 : 0), OVY = i => 190 + i * 58 + (i === 5 ? 6 : 0);
function ovCoins() { const L = []; OVW.forEach((pt, w) => { for (let q = 0; q < OVN[w]; q++) { const side = q % 4, sx = side === 0 ? rnd(0, VW) : side === 1 ? VW + 30 : side === 2 ? rnd(0, VW) : -30, sy = side === 0 ? -30 : side === 2 ? VH + 30 : rnd(0, VH), [tx, ty] = edgeTo(sx, sy), ta = pt - rnd(0, .32), dur = Math.hypot(tx - sx, ty - sy) / 1900 + .1; L.push({ sx, sy, tx, ty, ta, ts: ta - dur, w, q }); } }); return L; }
const OPT_OVLD = makeX('B', 'B. Overload', 'Shown on the whole game screen. The locked coins and pumps play, but the charge doesn’t stop at full: the frame keeps charging, its bars’ edges go white-hot, sparks spit off them and the frame shakes harder and harder over a rising crackle. Then it erupts: the biggest flash and hit so far, a gold wash over the screen, a huge ring. Three waves of coins pour in from every edge of the screen (40, then 70, then 110) and strike the bars, each wave ending in a heavier pump and a bigger chord. Then the gains come in at double size: each stat slams in from the right as a big row with its new value and a green +N, one hit each, the biggest gain (Intellect +3) larger with gold hairlines, and the talent point last in gold.', {
  len: 9.4, view: WHOLE, noSheet: true,
  jolt(t) { let x = 0, y = 0; if (t > OVC && t < OVE) { const c = Math.pow((t - OVC) / (OVE - OVC), 1.5); x += rnd(-3.5, 3.5) * c; y += rnd(-2.5, 2.5) * c; }
    x += shake(t - OVE, 7, 55, 9); y += shake(t - OVE, 5, 45, 9); OVW.forEach((p, k) => { x += shake(t - p, 2 + 1.2 * k); y += Math.max(0, shake(t - p, 3 + 1.5 * k, 50, 13)); }); return [x, y]; },
  inner(t) { if (t < OVC || t > OVE + .5) return; const c = t < OVE ? Math.pow((t - OVC) / (OVE - OVC), 1.5) : Math.exp(-(t - OVE) * 8), R = barsR();
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(255,246,220,${Math.min(1, c * 1.1)})`; ctx.lineWidth = 1.5 + 2.5 * c; ctx.strokeRect(R[0] - 1, R[1] - 1, R[2] + 2, R[3] + 2);
    for (let i = 0; i <= 8; i++) { lglow(R[0] + R[2] * i / 8, R[1], 10 + 14 * c, GOLD, .35 * c); lglow(R[0] + R[2] * i / 8, R[1] + R[3], 10 + 14 * c, GOLD, .35 * c); }
    ctx.fillStyle = `rgba(255,236,190,${.3 * c})`; ctx.fillRect(R[0], R[1], R[2], R[3]); ctx.restore();
    if (t < OVE && S.dt > 0 && Math.random() < c * 1.6 * (S.dt * 60)) { const [x, y] = rimPt(R, rnd(0, 2 * (R[2] + R[3]))), a = rnd(0, 6.28); lp({ x, y, vx: Math.cos(a) * rnd(80, 220), vy: Math.sin(a) * rnd(60, 160) - 40, drag: 3, life: rnd(.2, .35), s: 2.2, rgb: GOLDW }); } },
  post(t, P, key) { if (!S.ov) S.ov = ovCoins(); const R = barsR(), cx = R[0] + R[2] / 2, cy = R[1] + R[3] / 2;
    at(key + '.oc', OVC, () => tsnd('OV.crackle'));
    at(key + '.oe', OVE, () => { tsnd('OV.erupt'); lp({ kind: 'flash', x: cx, y: cy, s: 460, life: .55, rgb: CL, a: .95 }); ringSparks(2.8); burst(cx, cy, 70, 460, GOLDW, 40); for (let q = 0; q < 40; q++) lp({ kind: 'ember', x: cx + rnd(-90, 90), y: cy + rnd(-20, 20), vx: rnd(-160, 160), vy: -rnd(60, 220), drag: 1.6, life: rnd(.7, 1.1), s: rnd(3, 4.6), rgb: q % 3 ? GOLD : GOLDW }); });
    OVW.forEach((p, k) => at(key + '.ow' + k, p, () => { tsnd('OV.wave', k); ringSparks(1.2 + .6 * k); lp({ kind: 'flash', x: cx, y: cy, s: 140 + 60 * k, life: .35, rgb: CL, a: .8 }); }));
    wash(GOLD, t >= OVE ? .4 * Math.exp(-(t - OVE) * 4.5) : 0); OVW.forEach((p, k) => wash(GOLD, t >= p ? (.05 + .04 * k) * Math.exp(-(t - p) * 7) : 0));
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    S.ov.forEach((c, n) => { if (t < c.ts || t > c.ta + .05) { if (t >= c.ta) at(key + '.oa' + n, c.ta, () => { if (n % 3 === 0) lp({ kind: 'flash', x: c.tx, y: c.ty, s: 18, life: .18, rgb: CL, a: .8 }); if (n % 7 === 0) tsnd('OV.tick', (n / 7) % 15); }); return; }
      const u = clamp((t - c.ts) / (c.ta - c.ts)), e = eIn(u), e0 = eIn(Math.max(0, u - .25)), x = c.sx + (c.tx - c.sx) * e, y = c.sy + (c.ty - c.sy) * e; lstreak(c.sx + (c.tx - c.sx) * e0, c.sy + (c.ty - c.sy) * e0, x, y, 6 + c.w, .9, GOLD); lspark(x, y, 3 + .5 * c.w, 1, GOLDW); });
    ctx.restore(); ringsAt(t, [[OVE, 2.6], ...OVW.map((p, k) => [p, 1.1 + .5 * k])]);
    // the double-size gains
    const out = 1 - clamp((t - 8.5) / .6);
    for (let i = 0; i < 6; i++) { const T = OVR(i), v = t - T, y = OVY(i), big = i === TOPG, tal = i === 5, fs = big || tal ? 46 : 36; if (v < -.16 || out <= 0) continue;
      at(key + '.or' + i, T, () => { tsnd('OV.row', i); lp({ kind: 'flash', x: 440, y: y - 10, s: big || tal ? 150 : 90, life: .3, rgb: CL, a: .85 }); burst(440, y - 10, big || tal ? 26 : 12, big || tal ? 260 : 170); });
      const dx = v < 0 ? (1 - eIn(1 + v / .16)) * 760 : 0, s = popS(v), hot = v >= 0 ? Math.exp(-v * 4) : 1;
      ctx.save(); ctx.globalAlpha = out; fadeRow(40, y - fs + 2, 640, fs + 16, 1);
      if (big || tal) { hair(40, y - fs + 2, 600, .8 * out + .2 * hot); hair(40, y + 18, 600, .8 * out + .2 * hot); }
      if (dx > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(440 + dx + 300, y - 10, 440 + dx, y - 10, 22, .9, GOLD); ctx.restore(); }
      ctx.translate(dx, 0); BT(GNAME(i), 60, y, tal ? 34 : 30, tal ? TALC : '#efe2c2', 'left', 1);
      ctx.save(); ctx.translate(420, y - 12); ctx.scale(s, s); if (!tal) BT(String(STATS[i][3]), -6, 12, fs, hot > .05 ? mixc([255, 255, 255], [255, 246, 220], 1 - hot) : '#fff6dc', 'right'); BT(`+${gainOf(i)}`, 26, 12, fs, tal ? TALC : GAINC, 'left'); ctx.restore();
      ctx.restore(); } } });

// ---- C. Hit-stop: the last pump lands on a freeze-frame, colors drained; it snaps back gold and the gains blast out ----
const HSF = DONE0, HSD = .32, HSS = HSF + HSD, HSO = 6.5;
const HSP = (() => { const L = []; for (let i = 0; i < 6; i++) { const a = (-168 + i * 31) * Math.PI / 180; L.push([700 + 480 * Math.cos(a), 560 + 330 * Math.sin(a)]); } return L; })();
const OPT_STOP = makeX('C', 'C. Hit-stop', 'Shown on the whole game screen. The locked coins and pumps play. On the last, biggest pump the whole game freezes for a third of a second: everything stops mid-motion (sparks, the ring, the frame’s kick), the colors drain to grey, a hard cut of a hit and then nothing. Then it snaps back in gold with the biggest hit sound in the addon: a gold wash over the screen, a huge ring and sparks, and the gains blast out of the frame: six big labels (+2 Strength … +1 Talent) fly out and stick in an arc across the screen, each with its own thud, the biggest gain larger. They hold, then get pulled back into the frame one by one with little notes.', {
  len: 7.4, view: WHOLE, noSheet: true, mute: { 'P.roar': 1 },
  warp: RL => RL < HSF ? RL : RL < HSS ? HSF : RL - HSD,
  jolt(t) { return [shake(t - HSF - .001, 6, 50, 10), Math.max(0, shake(t - HSF - .001, 7, 40, 9))]; },
  post(t, P, key, RL) { const R = barsR(), cx = R[0] + R[2] / 2, cy = R[1] + R[3] / 2;
    if (RL >= HSF && RL < HSS) { if (!S.fired[key + '.cut']) { S.fired[key + '.cut'] = true; tsnd('HS.cut'); }
      for (const p of LP) if (p.delay <= 0) { p.age -= S.dt; p.x -= p.vx * S.dt; p.y -= p.vy * S.dt; }
      ctx.save(); ctx.globalCompositeOperation = 'saturation'; ctx.fillStyle = '#808080'; ctx.fillRect(-VW, -VH, VW * 3, VH * 3); ctx.restore();
      ctx.fillStyle = 'rgba(0,0,0,.28)'; ctx.fillRect(-VW, -VH, VW * 3, VH * 3); ctx.strokeStyle = 'rgba(255,255,255,.95)'; ctx.lineWidth = 3; ctx.strokeRect(R[0] - 3, R[1] - 3, R[2] + 6, R[3] + 6); return; }
    if (RL >= HSS && !S.fired[key + '.boom']) { S.fired[key + '.boom'] = true; tsnd('HS.boom'); lp({ kind: 'flash', x: cx, y: cy, s: 520, life: .6, rgb: CL, a: 1 }); ringSparks(3); burst(cx, cy, 80, 480, GOLDW, 30); }
    const sv = RL - HSS; wash(GOLD, sv >= 0 ? .5 * Math.exp(-sv * 4) : 0);
    if (sv >= 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const v = sv / .8; if (v < 1) { ctx.strokeStyle = `rgba(${GOLDW},${(1 - v) * .9})`; ctx.lineWidth = 10 * (1 - v) + 2; ctx.beginPath(); ctx.ellipse(cx, cy, 30 + 900 * eOut(v), 12 + 420 * eOut(v), 0, 0, 7); ctx.stroke(); } ctx.restore(); }
    // the gains: blast out (each .06 s apart), stick, hold, pulled back one by one
    for (let i = 0; i < 6; i++) { const T0 = HSF + .02 + i * .06, tl = T0 + .34, tb = HSO + i * .11, tbe = tb + .26, [px, py] = HSP[i], big = i === TOPG, tal = i === 5, fs = big || tal ? 40 : 32;
      if (t < T0 || t > tbe) continue; const lab = `+${gainOf(i)} ${i === 5 ? 'Talent' : STATS[i][0]}`;
      at(key + '.hs' + i, tl, () => { tsnd('HS.stick', i); lp({ kind: 'flash', x: px, y: py - 10, s: big || tal ? 120 : 80, life: .3, rgb: CL, a: .8 }); burst(px, py - 10, 10, 160); });
      at(key + '.hp' + i, tbe, () => { tsnd('HS.pull', i); lp({ kind: 'flash', x: cx, y: cy, s: 40, life: .2, rgb: CL, a: .7 }); });
      let x, y, sc, a = 1; if (t < tl) { const u = eOut((t - T0) / (tl - T0)); x = cx + (px - cx) * u; y = cy + (py - cy) * u; sc = .4 + .6 * u; const u0 = eOut(Math.max(0, (t - T0) / (tl - T0) - .25)); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(cx + (px - cx) * u0, cy + (py - cy) * u0, x, y, 14, 1, GOLD); ctx.restore(); }
      else if (t < tb) { x = px; y = py; sc = popS(t - tl); } else { const u = eIn((t - tb) / (tbe - tb)); x = px + (cx - px) * u; y = py + (cy - py) * u; sc = 1 - .7 * u; a = 1 - .5 * u; ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(px + (cx - px) * Math.max(0, u - .3), py + (cy - py) * Math.max(0, u - .3), x, y, 10, .8, GOLD); ctx.restore(); }
      ctx.save(); ctx.translate(x, y); ctx.scale(sc, sc); ctx.globalCompositeOperation = 'lighter'; lglow(0, -10, fs * 1.4, GOLD, .22 * a); ctx.globalCompositeOperation = 'source-over';
      BT(`+${gainOf(i)}`, 0, 4, fs + 10, tal ? TALC : GAINC, 'center', a); BT(i === 5 ? 'Talent point' : `${STATS[i][0]} ${STATS[i][3]}`, 0, 30, 21, tal ? TALC : '#f4ead0', 'center', a); ctx.restore(); } } });

// ---- D. UI drum roll: every game frame on screen takes a gold hit in a run toward the player frame, then 2b at full force ----
const DRO = 1.5, BTN = i => VW / 2 - 6 * 37 + i * 37;
const DRU = (() => { const L = [], tm = [0, .09, .17, .24, .3]; for (let b = 0; b < 5; b++) L.push({ k: 'bag', i: b, t: .0 + tm[b] }); L.push({ k: 'map', t: .44 }); for (let b = 11; b >= 0; b--) L.push({ k: 'btn', i: b, t: .56 + (11 - b) * .046 }); L.push({ k: 'chat', t: 1.18 }); L.push({ k: 'tgt', t: 1.33 }); return L; })();
const DRP = [0, .1, .18, .25, .31, .36, .4, .43, .46].map(d => DRO + d), DRG = i => DRO + DONE0 + .3 + i * .17 + (i === 5 ? .2 : 0), DRY = i => 160 + i * 46 + (i === 5 ? 6 : 0);
function drUI(RL) { const hitOf = (k, i) => { const h = DRU.find(d => d.k === k && (d.i === undefined || d.i === i)); return h ? RL - h.t : -1; },
    lit = (v) => v < 0 ? 0 : RL < DRO + BLOW ? .35 + .65 * Math.exp(-v * 6) : Math.max(.35 * Math.exp(-(RL - DRO - BLOW) * 3), 0) + (RL - DRO - BLOW < .1 ? .65 : 0),
    jy = v => v < 0 ? 0 : Math.max(0, shake(v, 4, 45, 14)), rim = (x, y, w, h, L, r = 4) => { if (L <= .01) return; ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(${GOLDW},${Math.min(1, L)})`; ctx.lineWidth = 2; ctx.beginPath(); ctx.roundRect(x - 2, y - 2, w + 4, h + 4, r); ctx.stroke(); lglow(x + w / 2, y + h / 2, Math.max(w, h) * .8, GOLD, .25 * L); ctx.restore(); };
  // minimap, chat, bags, target frame (the action bar is the page's own)
  let v = hitOf('map'); const my = 96 + jy(v); ctx.fillStyle = '#1d2a1a'; ctx.beginPath(); ctx.arc(1190, my, 66, 0, 7); ctx.fill(); ctx.fillStyle = '#2e4426'; ctx.beginPath(); ctx.arc(1170, my + 14, 30, 0, 7); ctx.fill(); ctx.strokeStyle = '#a08850'; ctx.lineWidth = 4; ctx.beginPath(); ctx.arc(1190, my, 66, 0, 7); ctx.stroke();
  const ml = lit(v); if (ml > .01) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(${GOLDW},${Math.min(1, ml)})`; ctx.lineWidth = 3; ctx.beginPath(); ctx.arc(1190, my, 70, 0, 7); ctx.stroke(); lglow(1190, my, 90, GOLD, .25 * ml); ctx.restore(); }
  v = hitOf('chat'); const cy = 500 + jy(v); ctx.fillStyle = 'rgba(0,0,0,.38)'; ctx.fillRect(16, cy, 400, 140); for (let q = 0; q < 6; q++) { ctx.fillStyle = q % 3 === 1 ? 'rgba(120,200,120,.35)' : 'rgba(220,220,220,.22)'; ctx.fillRect(26, cy + 14 + q * 20, 140 + ((q * 97) % 200), 7); } rim(16, cy, 400, 140, lit(v), 2);
  for (let b = 0; b < 5; b++) { v = hitOf('bag', b); const x = 1240 - b * 40, y = 674 + jy(v); ctx.fillStyle = 'rgba(30,24,16,.95)'; ctx.fillRect(x, y, 34, 34); ctx.strokeStyle = '#6a5a3e'; ctx.strokeRect(x + .5, y + .5, 33, 33); rim(x, y, 34, 34, lit(v), 3); }
  v = hitOf('tgt'); const ty = 34 + jy(v); ctx.fillStyle = 'rgba(10,10,14,.9)'; ctx.beginPath(); ctx.roundRect(330, ty, 220, 58, 8); ctx.fill(); ctx.strokeStyle = 'rgba(255,211,106,.35)'; ctx.stroke(); txt('Target', 344, ty + 20, '600 13px system-ui', '#ffd100'); ctx.fillStyle = '#000'; ctx.fillRect(343, ty + 28, 194, 14); ctx.fillStyle = '#c8302a'; ctx.fillRect(344, ty + 29, 192, 12); rim(330, ty, 220, 58, lit(v), 8);
  for (let b = 0; b < 12; b++) { v = hitOf('btn', b); const L = lit(v); if (L > .01) { const x = BTN(b), y = VH - 30 - jy(v) * .5; rim(x, y, 34, 26, L, 3); if (v >= 0 && v < .3) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = `rgba(255,236,190,${.45 * Math.exp(-v * 8)})`; ctx.fillRect(x, y, 34, 26); ctx.restore(); } } }
  if (RL >= DRO && RL < DRO + BLOW + .5) { const L = RL < DRO + BLOW ? .3 + .5 * ((RL - DRO) / BLOW) : Math.exp(-(RL - DRO - BLOW) * 5); rim(PF.x + 30, PF.y + 8, PF.w - 30, PF.h - 14, L, 8); } }
const OPT_DRUM = makeX('D', 'D. UI drum roll', 'Shown on the whole game screen. On the ding the drum roll starts at the far corner and runs toward you: the bag buttons are struck one by one, then the minimap, then all twelve action buttons right to left, the chat box, the target frame, each with a gold rim, a little kick and a tom hit, faster and higher as it goes, every struck frame staying lit. The roll lands on your frame as a fast flurry, every lit frame flashes at once, and the locked 2b plays at full force. Then the gains drum in: big rows drop under your frame one after another at drum-roll speed, a tom each, and the talent point lands last on the biggest hit and a chord.', {
  len: 7.8, view: WHOLE, noSheet: true, mute: { 'O.charge': 1 },
  warp: RL => RL - DRO,
  pre(RL) { drUI(RL); DRU.forEach((d, n) => at('D.du' + n, d.t, () => { tsnd('DR.tom', n); lp({ kind: 'flash', x: d.k === 'map' ? 1190 : d.k === 'chat' ? 216 : d.k === 'tgt' ? 440 : d.k === 'bag' ? 1257 - d.i * 40 : BTN(d.i) + 17, y: d.k === 'map' ? 96 : d.k === 'chat' ? 570 : d.k === 'tgt' ? 63 : d.k === 'bag' ? 691 : VH - 17, s: 46, life: .25, rgb: CL, a: .8 }); }));
    DRP.forEach((p, k) => at('D.dp' + k, p, () => tsnd('DR.tom', 20 + k * 2))); },
  jolt(t) { let y = 0; DRP.forEach(p => { y += Math.max(0, shake(t + DRO - p, 1.4, 50, 16)); }); return [0, y]; },
  post(t, P, key, RL) { const out = 1 - clamp((RL - 6.9) / .6);
    for (let i = 0; i < 6; i++) { const T = DRG(i), v = RL - T, y = DRY(i), tal = i === 5, big = i === TOPG, fs = tal || big ? 36 : 30; if (v < -.14 || out <= 0) continue;
      at(key + '.dg' + i, T - DRO, () => { tsnd('DR.row', i); lp({ kind: 'flash', x: 300, y: y - 10, s: tal || big ? 130 : 80, life: .28, rgb: CL, a: .85 }); burst(300, y - 10, tal ? 26 : 10, tal ? 260 : 150); });
      const dy = v < 0 ? -(1 - eIn(1 + v / .14)) * 60 : 0, a = (v < 0 ? clamp(1 + v / .14) : 1) * out, s = popS(v);
      ctx.save(); ctx.globalAlpha = a; ctx.translate(0, dy); fadeRow(28, y - fs + 4, 520, fs + 12, 1); if (tal || big) { hair(28, y - fs + 4, 480, .85); hair(28, y + 16, 480, .85); }
      BT(GNAME(i), 44, y, tal ? 28 : 24, tal ? TALC : '#efe2c2'); ctx.translate(300, y - 10); ctx.scale(s, s); if (!tal) BT(String(STATS[i][3]), -6, 10, fs, '#fff6dc', 'right'); BT(`+${gainOf(i)}`, 22, 10, fs, tal ? TALC : GAINC); ctx.restore(); }
    if (RL >= DRO + BLOW && RL < DRO + BLOW + .2) wash(GOLD, .22 * (1 - (RL - DRO - BLOW) / .2)); } });

// ---- E. Chain bolts: each gain a gold bolt that chains along the action buttons, then slams into its row ----
const CBX = 410, CBW = 460, CBY = 336, CBR = i => CBY + 84 + i * 36, CBT = i => DONE0 + .75 + i * .5;
const CBS = [[0, 1, 7], [11, -1, 5], [2, 1, 7], [9, -1, 9], [4, 1, 7], [0, 1, 12]];
function cbPath(i) { const [s, d, n] = CBS[i], pts = [[PF.bx + PF.bw * .7, BBOT + 2]], tm = [CBT(i)]; let tt = CBT(i) + .16;
  for (let h = 0; h < n; h++) { pts.push([BTN(s + d * h) + 17, VH - 30]); tm.push(tt); tt += .045; } tt += .1; pts.push([CBX + CBW - 52, CBR(i) - 10]); tm.push(tt); return { pts, tm, first: s, d, n }; }
const CBP = [0, 1, 2, 3, 4, 5].map(cbPath);
const OPT_CHAIN = makeX('E', 'E. Chain bolts', 'Shown on the whole game screen. The locked coins and pumps play, then a big stat sheet rises above your action bar with every stat at its old value. One by one each gain leaves your frame as a gold bolt: it drops to the action bar and chains along the buttons, lighting each button it touches with a rising note (a bigger gain makes a longer chain), then jumps up and slams into its row: a deep hit, the number jumps to its new value, the green +N stamps in. The talent point goes last and chains across all twelve buttons before it lands on the biggest hit and a chord.', {
  len: 8.6, view: WHOLE, noSheet: true,
  post(t, P, key) { const PA = DONE0 + .25, pa = eOut(clamp((t - PA) / .35)), out = 1 - clamp((t - 7.9) / .6), A = pa * out; if (A <= 0) return;
    // the sheet
    ctx.save(); ctx.globalAlpha = A; ctx.translate(0, (1 - pa) * 30); ctx.fillStyle = 'rgba(10,10,14,.88)'; ctx.beginPath(); ctx.roundRect(CBX, CBY, CBW, 6 * 36 + 90, 10); ctx.fill(); ctx.strokeStyle = 'rgba(255,211,106,.55)'; ctx.lineWidth = 1; ctx.stroke();
    txt('Level 20', CBX + CBW / 2, CBY + 46, `600 38px ${SERIF}`, '#ffd36a', 'center', 1, '2px');
    for (let i = 0; i < 6; i++) { const y = CBR(i), Tl = CBP[i].tm[CBP[i].tm.length - 1], v = t - Tl, done = v >= 0, tal = i === 5;
      if (i % 2) { ctx.fillStyle = 'rgba(255,255,255,.035)'; ctx.fillRect(CBX + 8, y - 25, CBW - 16, 34); }
      BT(GNAME(i), CBX + 24, y, 25, tal ? TALC : '#e8dcc0', 'left', 1); ctx.save(); ctx.translate(CBX + CBW - 110, y - 9); ctx.scale(popS(v), popS(v)); if (!tal) BT(String(done ? STATS[i][3] : STATS[i][2]), 0, 9, 28, done && v < .3 ? '#ffffff' : '#f4ead0', 'right'); else if (!done) BT('0', 0, 9, 28, '#f4ead0', 'right'); else BT('1', 0, 9, 28, '#ffffff', 'right'); ctx.restore();
      if (done) { ctx.save(); ctx.translate(CBX + CBW - 52, y - 9); ctx.scale(popS(v) * 1.1, popS(v) * 1.1); BT(`+${gainOf(i)}`, 0, 10, 30, tal ? TALC : GAINC, 'center'); ctx.restore(); if (v < .5) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; hair(CBX + 10, y + 8, CBW - 20, .9 * (1 - v / .5)); ctx.restore(); } } }
    ctx.restore();
    // the bolts
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    CBP.forEach((c, i) => { const { pts, tm } = c, tal = i === 5;
      for (let s = 1; s < pts.length; s++) { const t0 = tm[s - 1], t1 = tm[s]; if (t < t0) break; const [x0, y0] = pts[s - 1], [x1, y1] = pts[s];
        if (t < t1) { const u = (t - t0) / (t1 - t0); lstreak(x0, y0, x0 + (x1 - x0) * u, y0 + (y1 - y0) * u, tal ? 16 : 12, 1, GOLD); lspark(x0 + (x1 - x0) * u, y0 + (y1 - y0) * u, tal ? 7 : 5.5, 1, GOLDW); }
        else { const f = Math.exp(-(t - t1) * 7); if (f > .03) lstreak(x0, y0, x1, y1, (tal ? 8 : 6) * f, .8 * f, GOLD); }
        if (s < pts.length - 1) { const v = t - t1; at(key + '.ch' + i + '_' + s, t1, () => { tsnd('CB.hop', s - 1 + i); lp({ kind: 'flash', x: x1, y: y1 + 13, s: 34, life: .22, rgb: CL, a: .8 }); });
          if (v >= 0 && v < .6) { const L = Math.exp(-v * 5); ctx.fillStyle = `rgba(255,236,190,${.4 * L})`; ctx.fillRect(x1 - 17, VH - 30, 34, 26); ctx.strokeStyle = `rgba(${GOLDW},${L})`; ctx.lineWidth = 2; ctx.strokeRect(x1 - 18, VH - 31, 36, 28); } } }
      const Tl = tm[tm.length - 1], [lx, ly] = pts[pts.length - 1];
      at(key + '.cl' + i, tm[0], () => lp({ kind: 'flash', x: pts[0][0], y: pts[0][1], s: 40, life: .2, rgb: CL, a: .8 }));
      at(key + '.cs' + i, Tl, () => { tsnd('CB.slam', i); lp({ kind: 'flash', x: lx, y: ly, s: tal ? 170 : 80, life: .32, rgb: CL, a: .9 }); burst(lx, ly, tal ? 30 : 12, tal ? 260 : 160); }); });
    ctx.restore(); } });

// ---- F. Gold fever: after the ding, a fever window: kills pop gold and hit the XP bar harder, a timer burns down ----
const FV0 = DONE0 + 1.1, FVL = 5.6, FVK = [.8, 1.9, 2.8, 3.6, 4.5].map(d => FV0 + d), FVM = [[880, 430], [760, 350], [470, 420], [930, 360], [560, 330]];
const XB = { x: 260, y: VH - 44, w: 760, h: 11 };
const OPT_FEVER = makeX('F', 'F. Gold fever', 'Shown on the whole game screen. The locked moment plays with its sheet. Then a gold spark drops from your frame into the XP bar and lights it: the bar’s border turns gold and a gold fever timer appears above it, burning down from right to left with embers at its front (about 20 seconds in game; sped up here). Until it runs out, every kill pays out in gold: the enemy’s nameplate drains, coins pop where it died, a gold orb flies into the XP bar and hits it harder than a normal kill, with a bigger glow and a note that climbs with each kill, and the XP it adds stays gold. When the timer runs out, a soft falling chime, the border and the gold XP turn back to purple.', {
  len: 10.4, view: WHOLE, close: DONE0 + 1.8,
  post(t, P, key) { const fv = t - FV0, end = FV0 + FVL, on = t >= FV0 && t < end + .6, offA = t < end ? 1 : 1 - clamp((t - end) / .6), SRC = [PF.bx + PF.bw / 2, BBOT];
    // the ignite spark: frame -> XP bar
    const ti = FV0 - .45; if (t >= ti && t < FV0) { const u = eIn((t - ti) / .45), u0 = eIn(Math.max(0, (t - ti) / .45 - .25)), tx = XB.x + 40, ty = XB.y; ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(SRC[0] + (tx - SRC[0]) * u0, SRC[1] + (ty - SRC[1]) * u0, SRC[0] + (tx - SRC[0]) * u, SRC[1] + (ty - SRC[1]) * u, 12, 1, GOLD); lspark(SRC[0] + (tx - SRC[0]) * u, SRC[1] + (ty - SRC[1]) * u, 6, 1, GOLDW); ctx.restore(); }
    at(key + '.fi', FV0, () => { tsnd('FV.ignite'); lp({ kind: 'flash', x: XB.x + 40, y: XB.y + 5, s: 160, life: .4, rgb: CL, a: .9 }); burst(XB.x + 40, XB.y + 5, 24, 220, GOLDW, 40); });
    at(key + '.fo', end, () => tsnd('FV.out'));
    if (t < FV0) return;
    // XP added by fever kills (gold while it lasts, then purple)
    let fill = .03; const gx = [];
    FVK.forEach((T, k) => { if (t >= T + .42) { gx.push([fill, .035]); fill += .035; } });
    gx.forEach(([f0, w]) => { const x = XB.x + XB.w * f0, ww = XB.w * w, g = ctx.createLinearGradient(0, XB.y, 0, XB.y + XB.h); g.addColorStop(0, mixc([255, 224, 138], [176, 112, 240], 1 - offA)); g.addColorStop(1, mixc([200, 138, 32], [90, 34, 160], 1 - offA)); ctx.fillStyle = g; ctx.fillRect(x, XB.y, ww, XB.h); });
    ctx.fillStyle = '#0a0a0a'; for (let i = 1; i < 20; i++) ctx.fillRect(XB.x + XB.w * i / 20 - .5, XB.y, 1, XB.h);
    if (on) { const fl = Math.exp(-fv * 5); ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(${GOLDW},${(.75 + .15 * Math.sin(t * 6)) * offA + fl * .25})`; ctx.lineWidth = 3; ctx.strokeRect(XB.x - 2.5, XB.y - 2.5, XB.w + 5, XB.h + 5); for (let q = 0; q <= 10; q++) lglow(XB.x + XB.w * q / 10, XB.y + XB.h / 2, 16 + 30 * fl, GOLD, (.12 + .3 * fl) * offA); ctx.restore();
      // the timer
      const r = 1 - clamp(fv / FVL), tw = XB.w * r, ty = XB.y - 9; if (r > 0) { const g = ctx.createLinearGradient(XB.x, 0, XB.x + tw, 0); g.addColorStop(0, 'rgba(200,138,32,.9)'); g.addColorStop(1, 'rgba(255,236,170,1)'); ctx.fillStyle = 'rgba(0,0,0,.6)'; ctx.fillRect(XB.x - 1, ty - 3, XB.w + 2, 8); ctx.fillStyle = g; ctx.fillRect(XB.x, ty - 2, tw, 6);
        ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(XB.x + tw, ty + 2, 14, GOLD, .8); lspark(XB.x + tw, ty + 2, 3, 1, GOLDW); ctx.restore();
        if (S.dt > 0 && Math.random() < .5 * S.dt * 60) lp({ kind: 'ember', x: XB.x + tw + rnd(-3, 3), y: ty, vx: rnd(-20, 10), vy: -rnd(30, 70), drag: 1.4, life: rnd(.4, .7), s: rnd(2, 3), rgb: GOLD }); } }
    // kills
    let f = .03; FVK.forEach((T, k) => { const [mx, my] = FVM[k], np = t - (T - 1.0), tx = XB.x + XB.w * (f + .035), tyy = XB.y + 5; f += .035;
      if (np >= 0 && t < T) { const hp = 1 - clamp(np / .95); ctx.fillStyle = '#000'; ctx.fillRect(mx - 41, my - 37, 82, 11); ctx.fillStyle = '#c8302a'; ctx.fillRect(mx - 40, my - 36, 80 * hp, 9); }
      at(key + '.fk' + k, T, () => { tsnd('FV.pop', k); lp({ kind: 'flash', x: mx, y: my - 30, s: 120, life: .35, rgb: CL, a: .95 }); for (let q = 0; q < 24; q++) lp({ x: mx, y: my - 30, vx: rnd(-130, 130), vy: -rnd(120, 260), g: 520, drag: 1, life: rnd(.5, .75), s: 3.4, rgb: q % 2 ? GOLD : GOLDW }); });
      at(key + '.fh' + k, T + .42, () => { tsnd('FV.hit', k); lp({ kind: 'flash', x: tx, y: tyy, s: 140 + 16 * k, life: .36, rgb: CL, a: .95 }); burst(tx, tyy, 20, 220, GOLDW, 70); });
      if (t >= T && t < T + .42) { const u = eInOut((t - T) / .42), q = v => { const a = (1 - v) * (1 - v), b = 2 * (1 - v) * v, c = v * v, cx = (mx + tx) / 2, cy = Math.min(my, tyy) - 120; return [a * mx + b * cx + c * tx, a * (my - 30) + b * cy + c * tyy]; }, [x, y] = q(u), [px, py] = q(Math.max(0, u - .2));
        ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(px, py, x, y, 15, 1, GOLD); lglow(x, y, 32, GOLD, .75); lspark(x, y, 7, 1, GOLDW); ctx.restore(); } }); } });

// ---- G. Fanfare riff: rising stabs, each a flash at the screen edges that lands one gain; a held chord on the talent point ----
const FFO = [0, .13, .26, .52, .65, .95], FF0 = DONE0 + .35, FFT = i => FF0 + FFO[i], FFY = i => 52 + i * 46 + (i === 5 ? 8 : 0);
const OPT_FANF = makeX('G', 'G. Fanfare riff', 'Led by sound (turn it on), shown on the whole game screen. The locked coins and pumps play, then a short fanfare: three fast brass stabs, a beat, two more, and a big held chord, da-da-da, da-da, DAAA. Each stab flashes gold up both edges of the screen and slams one gain in from the right as a big row beside your frame (+2 Strength, +1 Agility …), each flash brighter than the last. On the held chord the talent point lands in gold, all four screen edges flare, every row lights with gold hairlines, a big ring goes out from the bars, and the chord rings out while the rows hold.', {
  len: 7.6, view: WHOLE, noSheet: true, mute: { 'P.roar': 1 },
  jolt(t) { let x = 0, y = 0; FFO.forEach((d, i) => { const b = i === 5 ? 3 : 1; x += shake(t - FFT(i), 1.2 * b); y += Math.max(0, shake(t - FFT(i), 1.6 * b, 50, 14)); }); return [x, y]; },
  post(t, P, key) { const out = 1 - clamp((t - 7.0) / .6), last = FFT(5);
    // edge flashes
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    FFO.forEach((d, i) => { const v = t - FFT(i); if (v < 0 || v > .8) return; const a = [.3, .36, .42, .5, .58, .6][i] * Math.exp(-v * (i === 5 ? 3 : 7)), W = i === 5 ? 170 : 140;
      [[0, W], [VW, VW - W]].forEach(([x0, x1]) => { const g = ctx.createLinearGradient(x0, 0, x1, 0); g.addColorStop(0, `rgba(${GOLD},${a})`); g.addColorStop(1, `rgba(${GOLD},0)`); ctx.fillStyle = g; ctx.fillRect(Math.min(x0, x1), 0, W, VH); });
      if (i === 5) [[0, W * .7], [VH, VH - W * .7]].forEach(([y0, y1]) => { const g = ctx.createLinearGradient(0, y0, 0, y1); g.addColorStop(0, `rgba(${GOLD},${a})`); g.addColorStop(1, `rgba(${GOLD},0)`); ctx.fillStyle = g; ctx.fillRect(0, Math.min(y0, y1), VW, W * .7); }); });
    ctx.restore();
    FFO.forEach((d, i) => at(key + '.ff' + i, FFT(i), () => { if (i < 5) tsnd('FF.stab', i); else { tsnd('FF.chord'); ringSparks(2.4); const R = barsR(); lp({ kind: 'flash', x: R[0] + R[2] / 2, y: R[1] + R[3] / 2, s: 260, life: .5, rgb: CL, a: .7 }); } lp({ kind: 'flash', x: 480, y: FFY(i) - 12, s: i === 5 ? 150 : 90, life: .3, rgb: CL, a: .85 }); burst(480, FFY(i) - 12, i === 5 ? 28 : 12, i === 5 ? 260 : 170); }));
    ringsAt(t, [[last, 2.2]]); const lit = t >= last ? Math.exp(-(t - last) * 1.2) : 0;
    for (let i = 0; i < 6; i++) { const T = FFT(i), v = t - T, y = FFY(i), tal = i === 5, big = i === TOPG, fs = tal || big ? 36 : 30; if (v < -.12 || out <= 0) continue;
      const dx = v < 0 ? (1 - eIn(1 + v / .12)) * 820 : 0; ctx.save(); ctx.globalAlpha = out;
      if (dx > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(330 + dx + 320, y - 12, 330 + dx, y - 12, 20, .9, GOLD); ctx.restore(); }
      ctx.translate(dx, 0); fadeRow(320, y - fs + 4, 480, fs + 12, 1); if (big || tal || lit > .05) { hair(320, y - fs + 4, 440, Math.max(big || tal ? .8 : 0, .9 * lit)); hair(320, y + 16, 440, Math.max(big || tal ? .8 : 0, .9 * lit)); }
      BT(GNAME(i), 336, y, tal ? 28 : 24, tal ? TALC : '#efe2c2'); ctx.translate(600, y - 10); const s = popS(v); ctx.scale(s, s); if (!tal) BT(String(STATS[i][3]), -6, 10, fs, '#fff6dc', 'right'); BT(`+${gainOf(i)}`, 22, 10, fs, tal ? TALC : GAINC); ctx.restore(); } } });

// ---- H. Unlocks slam in: what the level unlocks drops in as icons above the action bar ----
const UNL = [{ n: 'Fireball', s: 'Rank 4', c: ['#ffb060', '#a03810'], g: 'o' }, { n: 'Frost Armor', s: 'Rank 2', c: ['#a8e0ff', '#2a6aa8'], g: 'd' }, { n: 'Arcane Intellect', s: 'Rank 2', c: ['#e0a8ff', '#6a2aa8'], g: 't' }, { n: 'Talent point', s: 'spend it now', c: ['#ffe9a0', '#a87a10'], g: 'p', big: 1 }];
const UN0 = DONE0 + 1.0, UNT = k => UN0 + .25 + k * .4 + (k === 3 ? .2 : 0), UNX = k => VW / 2 + (k - 1.5) * 200, UNY = 490;
function unIcon(u, x, y, sz, sq) { ctx.save(); ctx.translate(x, y); ctx.scale(1 + (1 - sq) * .6, sq); const h = sz / 2, g = ctx.createLinearGradient(0, -h, 0, h); g.addColorStop(0, u.c[0]); g.addColorStop(1, u.c[1]); ctx.fillStyle = '#000'; ctx.fillRect(-h - 3, -h - 3, sz + 6, sz + 6); ctx.fillStyle = g; ctx.fillRect(-h, -h, sz, sz);
  ctx.fillStyle = 'rgba(255,255,255,.85)'; ctx.beginPath(); const r = sz * .22; if (u.g === 'o') ctx.arc(0, 0, r, 0, 7); else if (u.g === 'd') { ctx.moveTo(0, -r * 1.3); ctx.lineTo(r, 0); ctx.lineTo(0, r * 1.3); ctx.lineTo(-r, 0); } else if (u.g === 't') { ctx.moveTo(0, -r * 1.2); ctx.lineTo(r * 1.1, r * .9); ctx.lineTo(-r * 1.1, r * .9); } else { ctx.rect(-r * .28, -r * 1.2, r * .56, r * 2.4); ctx.rect(-r * 1.2, -r * .28, r * 2.4, r * .56); } ctx.fill();
  ctx.strokeStyle = u.big ? '#ffd36a' : '#a08850'; ctx.lineWidth = u.big ? 3 : 2; ctx.strokeRect(-h - 1.5, -h - 1.5, sz + 3, sz + 3); ctx.restore(); }
const OPT_UNLOCK = makeX('H', 'H. Unlocks slam in', 'Shown on the whole game screen. The locked moment plays with its sheet. Then “New at level 20” fades up above your action bar and what the level actually unlocks drops in from the top of the screen, one heavy icon at a time: the new spell ranks waiting at your trainer (Fireball Rank 4, Frost Armor Rank 2, Arcane Intellect Rank 2) and last, bigger, the talent point. Each slams down onto the row: it squashes on impact with a deep hit, a flat ring of dust and sparks, then its name settles under it. At 40 and 60 the mount would join the row. They hold, then fade. (Needs a check of what the game tells us about trainer spells.)', {
  len: 7.8, view: WHOLE, close: DONE0 + 1.9,
  post(t, P, key) { const out = 1 - clamp((t - 7.0) / .6), ha = eOut(clamp((t - UN0) / .4)) * out; if (ha <= 0) return;
    txt('New at level 20', VW / 2, UNY - 92, `600 34px ${SERIF}`, '#ffd36a', 'center', ha, '2px'); ctx.save(); ctx.globalAlpha = ha; hair(VW / 2 - 380, UNY - 80, 760, .7); ctx.restore();
    UNL.forEach((u, k) => { const T = UNT(k), x = UNX(k), sz = u.big ? 104 : 80, td = T - .24; if (t < td) return; let y, sq = 1;
      if (t < T) { y = -60 + (UNY + 60) * eIn((t - td) / .24); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(x, y - 140, x, y - sz / 2, u.big ? 24 : 16, .8 * out, GOLD); ctx.restore(); }
      else { const v = t - T; y = UNY; sq = 1 - .28 * Math.exp(-v * 16) * Math.cos(v * 30); }
      at(key + '.us' + k, T, () => { tsnd(u.big ? 'UN.big' : 'UN.slam', k); lp({ kind: 'flash', x, y: UNY, s: u.big ? 200 : 110, life: .35, rgb: CL, a: .9 }); for (let q = 0; q < (u.big ? 30 : 14); q++) lp({ x: x + rnd(-sz / 2, sz / 2), y: UNY + sz / 2, vx: rnd(-220, 220), vy: -rnd(20, 120), drag: 3, life: rnd(.3, .5), s: 2.4, rgb: GOLDW }); if (u.big) ringSparks(1.6); });
      const v = t - T; if (v >= 0 && v < .6) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const e = eOut(v / .6); ctx.strokeStyle = `rgba(${GOLDW},${(1 - v / .6) * .9 * out})`; ctx.lineWidth = 3; ctx.beginPath(); ctx.ellipse(x, UNY + sz / 2 + 2, sz * .6 + 90 * e * (u.big ? 1.5 : 1), 6 + 14 * e, 0, 0, 7); ctx.stroke(); ctx.restore(); }
      ctx.save(); ctx.globalAlpha = out; if (u.big && v >= 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(x, UNY, 70, GOLD, .35 + .3 * Math.sin(t * 4)); ctx.restore(); } unIcon(u, x, y, sz, sq); ctx.restore();
      if (v >= 0) { const la = eOut(clamp((v - .08) / .25)) * out; BT(u.n, x, UNY + sz / 2 + 30, u.big ? 24 : 20, u.big ? TALC : '#efe2c2', 'center', la); txt(u.s, x, UNY + sz / 2 + 52, `600 16px ${F}`, '#bfb398', 'center', la); } }); } });

const OPTS = { A: OPT_A, B: OPT_OVLD, C: OPT_STOP, D: OPT_DRUM, E: OPT_CHAIN, F: OPT_FEVER, G: OPT_FANF, H: OPT_UNLOCK };
const TPAGE = 'A,B,C,D,E'.split(','); for (const k of Object.keys(OPTS)) if (!TPAGE.includes(k)) delete OPTS[k];
