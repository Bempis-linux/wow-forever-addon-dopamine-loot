
// ---------- tenth level, Gravity well polish (2026-12-20): three whole scenes, each a pull, real hits on the bars, a real
// stat panel (no text rows), the shockwave warp on the release and the sheet sucked back at the end ----------
const GWC = [PF.bx + PF.bw / 2, PF.hy + 16];   // the well: the bars' middle
const GR = 2.9;                                  // the release, in every scene
const T10S = {
  'G.open': [() => { tone(41, 1.2, .55, 'sine', 0, .8); tone(82, .8, .12, 'triangle', 0, .8); }, .09],
  'G.tick': [(k = 0) => { tone(SCALE[2 + k % 12], .08, .022, 'triangle'); tone(SCALE[2 + k % 12] * 2, .05, .006, 'sine'); }, .016],
  'G.hum': [(k = 0) => { tone([49, 55, 62, 73][k], 1.1, .26, 'sine'); tone([98, 110, 124, 147][k], .9, .05, 'triangle'); }, .07],
  'G.collapse': [() => { tone(70, .26, .35, 'sine', 0, .35); }, .05],
  'G.boom': [() => { tone(29, 2.2, 1); tone(58, 1.1, .6, 'triangle'); noise(.22, .55, 230, .7); [131, 196, 262, 330, 392, 523, 659].forEach((f, k) => tone(f, 2.3, .05, 'triangle', .015 * k)); tone(1047, 1.4, .02, 'sine', .08); }, .18],
  'G.endhit': [(k = 0) => { tone(60 - 4 * k, .35, .6); tone(120, .12, .22, 'triangle'); noise(.05, .25, 520, 1); }, .14],
  'G.embers': [() => { tone(55, .8, .45); [392, 494, 587, 784].forEach((f, k) => tone(f, 1.0, .05, 'triangle', .04 * k)); }, .1],
  'G.suck': [(k = 0) => { tone([1047, 880, 784, 659, 587, 523, 440, 392, 330, 294][k % 10], .12, .025, 'triangle', 0, .6); }, .02],
  'G.close': [() => { tone(46, .5, .7, 'sine', 0, .6); tone(92, .15, .2, 'triangle'); noise(.04, .15, 300, .9); }, .12],
  // B
  'GB.drain': [(k = 0) => { tone([392, 349, 330, 294, 262, 247, 220, 196][k % 8], .3, .03, 'triangle', 0, .8); }, .02],
  'GB.card': [() => { tone(70, .3, .45); noise(.05, .15, 700, 1.1); tone(523, .6, .05, 'triangle', .02); tone(784, .5, .03, 'triangle', .06); }, .1],
  'GB.slot': [() => { tone(62, .3, .6); tone(124, .1, .25, 'triangle'); noise(.03, .2, 900, 1.3); [392, 523, 659, 784].forEach((f, k) => tone(f, 1.2, .05, 'triangle', .02 + .03 * k)); }, .14],
  'GB.gauge': [(k = 0) => { tone(58, .3, .55); noise(.04, .18, 600, 1); tone([392, 440][k], .6, .06, 'triangle', .01); tone([784, 880][k], .4, .02, 'sine', .03); }, .12],
  'GB.tile': [(k = 0) => { tone(76, .2, .4); noise(.025, .12, 900, 1.3); tone(SCALE[5 + k], .5, .06, 'triangle', .01); }, .1],
  'GB.big': [() => { tone(48, .6, .75); noise(.05, .25, 600, 1); [523, 659, 784, 1047].forEach((f, k) => tone(f, 1.2, .05, 'triangle', .02 + .03 * k)); }, .15],
  'GB.medal': [() => { tone(42, .9, .85); tone(84, .25, .3, 'triangle'); noise(.06, .3, 480, .9); [262, 392, 523, 659, 784].forEach((f, k) => tone(f, 1.6, .055, 'triangle', .03 * k)); }, .16],
  // C
  'GY.yank': [(k = 0) => { tone(52 - 6 * k, .55 + .15 * k, .75 + .1 * k, 'sine', 0, .6); tone(104 - 12 * k, .14, .3, 'triangle', 0, .6); noise(.07, .3 + .08 * k, 260 - 30 * k, .8); for (let q = 0; q < 4 + 3 * k; q++) tone(SCALE[4 + (q * 3 + k) % 9], .06, .016, 'triangle', .04 + q * .022); }, .16],
  'GY.creak': [(k = 0) => { tone(88 + 12 * k, .6, .05, 'triangle', 0, 1.06); }, .03],
  'GY.pip': [() => { tone(66, .3, .6); noise(.035, .2, 800, 1.2); [523, 659, 784, 1047].forEach((f, k) => tone(f, 1.0, .05, 'triangle', .02 * k)); }, .14],
  'GY.block': [(k = 0) => { const b = k === BIGG; tone(b ? 44 : 58, b ? .7 : .35, b ? .85 : .6); tone(116, .14, .25, 'triangle'); noise(.05, .24, 480, 1); tone(SCALE[4 + k], .6, .07, 'triangle', .01); if (b) [523, 659, 784, 1047].forEach((f, q) => tone(f, 1.3, .05, 'triangle', .03 * q)); }, .15],
  'GY.fire': [(k = 0) => { tone(SCALE[8 + k % 6] * 1.5, .06, .02, 'triangle'); }, .012],
  'GY.tal': [() => { tone(44, .9, .85); noise(.06, .3, 420, .9); [392, 494, 587, 784, 988].forEach((f, k) => tone(f, 1.5, .055, 'triangle', .03 * k)); }, .16],
  // D
  'GM.strike': [(k = 0) => { tone(84 - 2 * (k % 6), .16, .4); noise(.03, .16, 1100, 1.6); tone(SCALE[6 + k % 8], .25, .03, 'triangle', .01); }, .09],
  'GM.fire': [(k = 0) => { tone(SCALE[9 + k % 5], .07, .02, 'triangle'); }, .012],
  'GM.hit': [(k = 0) => { tone(56, .35, .65); tone(112, .14, .25, 'triangle'); noise(.05, .28, 620, 1.1); }, .14],
  'GM.medal': [(k = 0) => { const b = k === BIGG; tone(b ? 50 : 72, b ? .5 : .22, b ? .7 : .4); const f = [392, 440, 494, 523, 587, 659, 784][k % 7]; tone(f, .9, .06, 'sine'); tone(f * 2.76, .5, .018, 'sine', .005); tone(f * 4.07, .3, .008, 'sine', .005); if (b) [659, 784, 1047].forEach((g, q) => tone(g, 1.2, .045, 'triangle', .03 + .03 * q)); }, .13],
  'GM.arc': [(k = 0) => { tone(60, .4, .5); tone([330, 294][k], .9, .05, 'triangle', .01); tone([659, 587][k], .7, .02, 'sine', .03); }, .11],
  'GM.tal': [() => { tone(42, .9, .9); noise(.06, .3, 420, .9); [392, 494, 587, 784, 988].forEach((f, k) => { tone(f, 1.6, .05, 'sine', .03 * k); tone(f * 2.76, .6, .012, 'sine', .03 * k); }); }, .16],
  'GM.level': [() => { tone(36, 1.2, .85); [262, 330, 392, 523, 659].forEach((f, k) => tone(f, 1.8, .05, 'triangle', .03 * k)); }, .15],
};

// ---------- shared pieces ----------
// the world bends: grab what is drawn so far (the game world) and redraw it in tiles, each tile sampling from further out
// (s > 0 pulls the picture toward the well). disp(r) -> s, r in page px from the well.
let GWCV = null;
function warpWorld(disp) { const T = ctx.getTransform(), cv = ctx.canvas, k = T.a; if (!GWCV) GWCV = document.createElement('canvas'); if (GWCV.width !== cv.width || GWCV.height !== cv.height) { GWCV.width = cv.width; GWCV.height = cv.height; }
  const g = GWCV.getContext('2d'); g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, cv.width, cv.height); g.drawImage(cv, 0, 0);
  const X0 = T.e, Y0 = T.f, W = VW * k, H = VH * T.d, Cx = X0 + GWC[0] * k, Cy = Y0 + GWC[1] * T.d, ts = Math.max(10, Math.round(22 * k));
  ctx.save(); ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.beginPath(); ctx.rect(X0, Y0, W, H); ctx.clip(); ctx.fillStyle = '#050407'; ctx.fillRect(X0, Y0, W, H);
  for (let y = Y0; y < Y0 + H; y += ts) for (let x = X0; x < X0 + W; x += ts) { const px = x + ts / 2, py = y + ts / 2, r = Math.hypot(px - Cx, py - Cy) / k, s = disp(r), sw = ts * (1 + s * .9);
    const sx = Cx + (px - Cx) * (1 + s) - sw / 2, sy = Cy + (py - Cy) * (1 + s) - sw / 2; if (sx + sw < 0 || sy + sw < 0 || sx > cv.width || sy > cv.height) continue; ctx.drawImage(GWCV, sx, sy, sw, sw, x, y, ts + 1, ts + 1); }
  ctx.restore(); }
// the release's shockwave: a ring that bends the picture as it passes
const shockS = (t, T, r) => { const u = (t - T) / .9; if (u < 0 || u > 1) return 0; const R = 40 + 1500 * eOut(u), d = (r - R) / 55; return -.09 * (1 - u) * Math.exp(-d * d) * (R / Math.max(r, 30)) * Math.sign(d || 1) * Math.min(1, Math.abs(d) * 3); };
// the well itself: a dark sphere with a thin bright ring, glints running round it
function wellDraw(t, r, heat = 0) { if (r <= .5) return; const [x, y] = GWC; ctx.save();
  ctx.globalCompositeOperation = 'lighter'; lglow(x, y, r * 3.2, GOLD, .18 + .3 * heat); ctx.globalCompositeOperation = 'source-over';
  const g = ctx.createRadialGradient(x, y, 0, x, y, r * 1.25); g.addColorStop(0, 'rgba(0,0,0,1)'); g.addColorStop(.78, 'rgba(0,0,0,.96)'); g.addColorStop(1, 'rgba(0,0,0,0)'); ctx.fillStyle = g; ctx.beginPath(); ctx.arc(x, y, r * 1.25, 0, 7); ctx.fill();
  ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(${GOLD},${.35 + .3 * heat})`; ctx.lineWidth = 5; ctx.beginPath(); ctx.arc(x, y, r * 1.02, 0, 7); ctx.stroke();
  ctx.strokeStyle = `rgba(255,244,215,${.75 + .25 * heat})`; ctx.lineWidth = 1.3; ctx.stroke();
  for (let q = 0; q < 3; q++) { const a = t * (3 + 4 * heat) + q * 2.094; lspark(x + Math.cos(a) * r * 1.02, y + Math.sin(a) * r * 1.02, 1.6 + heat, .9, GOLDW); }
  ctx.restore(); }
// the release itself: the well collapses (GR-.22..GR), then the boom
function releaseHit(t, k, R0) { at(k + '.col', GR - .22, () => tsnd('G.collapse'));
  at(k + '.boom', GR, () => { tsnd('G.boom'); lp({ kind: 'flash', x: GWC[0], y: GWC[1], s: 520, life: .6, rgb: CL, a: 1 }); ringSparks(2.8); burst(GWC[0], GWC[1], 50, 460, GOLDW, 20); });
  ringsAt(t, [[GR, 2.6], [GR + .14, 1.4]]); wash(GOLD, t >= GR ? .14 * Math.exp(-(t - GR) * 6) : 0); }
const wellR = (t, R, close) => t < GR - .22 ? R * eOut(clamp(t / .35)) : t < GR ? R * (1 - eIn(clamp((t - GR + .22) / .22))) : 0;
// sucked back at the end: piece n moves to the well from t0 (eIn), shrinking. Applies the transform about (ax, ay); false = gone
function suckXf(t, k, n, t0, ax, ay) { if (t < t0) return 1; const u = clamp((t - t0) / .3); if (u >= 1) return false; at(k + '.sk' + n, t0, () => tsnd('G.suck', n));
  const e = eIn(u), x = ax + (GWC[0] - ax) * e, y = ay + (GWC[1] - ay) * e; ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(ax + (GWC[0] - ax) * Math.max(0, e - .25), ay + (GWC[1] - ay) * Math.max(0, e - .25), x, y, 10, 1 - u * .5, GOLD); ctx.restore();
  ctx.save(); ctx.translate(x, y); ctx.scale(1 - .9 * e, 1 - .9 * e); ctx.translate(-ax, -ay); return Math.min(.999, 1 - e * .5); }
// the well reopens a little to swallow the sheet, then closes with a soft thump
function swallowWell(t, k, t0, t1) { if (t < t0 - .2 || t > t1 + .25) return; const r = t < t1 ? 9 * eOut(clamp((t - t0 + .2) / .25)) : 9 * (1 - eIn(clamp((t - t1) / .25))); wellDraw(t, r, .4);
  at(k + '.cl', t1 + .25, () => { tsnd('G.close'); lp({ kind: 'flash', x: GWC[0], y: GWC[1], s: 110, life: .3, rgb: CL, a: .7 }); BARS.forEach(b => lp({ kind: 'flash', x: GWC[0], y: b.y() + b.h() / 2, s: 70, life: .3, rgb: b.rgb, a: .5 })); }); }
// a medallion-like value tick: the number on a fixed clock
const cnt = (a, b, t0, t, d = .35) => cntTo(a, b, t0, t, d);
// a dark panel with the gold hairline, a soft top light and an inner line
function gPanel(x, y, w, h, a = 1) { panel(x, y, w, h, a, 9); ctx.save(); ctx.globalAlpha *= a; const g = ctx.createLinearGradient(0, y, 0, y + 60); g.addColorStop(0, 'rgba(255,211,106,.08)'); g.addColorStop(1, 'rgba(255,211,106,0)'); ctx.fillStyle = g; ctx.beginPath(); ctx.roundRect(x, y, w, h, 9); ctx.fill();
  ctx.strokeStyle = 'rgba(255,211,106,.1)'; ctx.lineWidth = 1; ctx.beginPath(); ctx.roundRect(x + 4, y + 4, w - 8, h - 8, 6); ctx.stroke(); ctx.restore(); }
// a gauge bar in the house style: track, fill, an optional bright gain segment
function gGauge(x, y, w, h, f0, f1, col, rgb, lit = 0, a = 1) { ctx.save(); ctx.globalAlpha *= a; ctx.fillStyle = '#000'; ctx.fillRect(x - 1, y - 1, w + 2, h + 2); ctx.fillStyle = '#121212'; ctx.fillRect(x, y, w, h);
  const g = ctx.createLinearGradient(0, y, 0, y + h); g.addColorStop(0, col[0]); g.addColorStop(1, col[1]); ctx.fillStyle = g; ctx.fillRect(x, y, w * f0, h);
  if (f1 > f0) { ctx.fillRect(x + w * f0, y, w * (f1 - f0), h); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = `rgba(255,255,255,${.25 + .55 * lit})`; ctx.fillRect(x + w * f0, y, w * (f1 - f0), h); lglow(x + w * f1, y + h / 2, 10 + 20 * lit, rgb, .5 * lit); }
  ctx.restore(); }

// =============== B. Space bends -> drained, slammed -> Character card ===============
const CB0 = { x: 316, y: 112, w: 430, h: 352 };   // the card
const CBT = { card: 3.02, slot: 3.75, hp: 3.32, mp: 3.5, tile: r => 3.95 + r * .2, tal: 5.15, out: 6.7 };
const CBTILE = r => [CB0.x + 18 + (r % 2) * 206, CB0.y + 158 + Math.floor(r / 2) * 50];
const gbPull = t => Math.pow(clamp((t - .3) / 2.3), 1.5);
function gbMotes() { const L = []; for (let q = 0; q < 90; q++) { const a = rnd(0, 6.28), r = rnd(260, 1100), u = q / 90; L.push({ a, r, ts: .4 + 1.5 * u * u, ta: .9 + 1.7 * Math.sqrt(u), coin: q % 4 === 0, sp: rnd(-.5, .5) }); } return L; }
const gbS = (t, r) => { const A = t < GR ? .62 * gbPull(t) : t < GR + .06 ? .62 * (1 - (t - GR) / .06) : 0; return A * 360 * 360 / (r * r + 360 * 360) + shockS(t, GR + .02, r); };
// a source-space point -> where the bent picture shows it
function gbFwd(t, sx, sy) { const dx = sx - GWC[0], dy = sy - GWC[1], r = Math.hypot(dx, dy) || 1; let q = r; for (let n = 0; n < 4; n++) q = r / (1 + gbS(t, q)); return [GWC[0] + dx / r * q, GWC[1] + dy / r * q]; }
function drawCard(t, k) { const C = CB0, T = CBT; if (t < T.card - .3) return;
  // thrown out of the well, then unfolding from the top down
  const fu = clamp((t - T.card + .3) / .3), open = eOut(clamp((t - T.card) / .32)), H = Math.max(14, C.h * open);
  if (t < T.card) { const e = eOut(fu), x = GWC[0] + (C.x + C.w / 2 - GWC[0]) * e, y = GWC[1] + (C.y + 7 - GWC[1]) * e - 60 * Math.sin(e * Math.PI); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(GWC[0] + (x - GWC[0]) * .7, GWC[1] + (y - GWC[1]) * .7, x, y, 12, 1, GOLD); ctx.restore(); ctx.save(); ctx.translate(x, y); ctx.scale(.3 + .7 * e, .3 + .7 * e); gPanel(-C.w / 2, -7, C.w, 14); ctx.restore(); return; }
  at(k + '.card', T.card, () => { tsnd('GB.card'); lp({ kind: 'flash', x: C.x + C.w / 2, y: C.y + 7, s: 200, life: .35, rgb: CL, a: .7 }); });
  let pa = suckXf(t, k, 9, T.out + 1.0, C.x + C.w / 2, C.y + C.h / 2); if (pa === false) return; ctx.save(); if (pa !== 1) ctx.globalAlpha = pa;
  gPanel(C.x, C.y, C.w, H); ctx.beginPath(); ctx.rect(C.x, C.y, C.w, H); ctx.clip();
  if (open < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = 'rgba(255,240,200,.8)'; ctx.fillRect(C.x + 6, C.y + H - 2, C.w - 12, 2); lglow(C.x + C.w / 2, C.y + H, 90, GOLD, .4); ctx.restore(); }
  // header: the crest (the 20 slots into it) and the title
  { const cx = C.x + 46, cy = C.y + 46, sl = t >= T.slot ? t - T.slot : -1, a = suckXf(t, k, 8, T.out + .85, cx + 100, cy); if (a !== false) { ctx.save(); ctx.translate(0, 0);
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(cx, cy, 44, GOLD, sl >= 0 ? .35 + .5 * Math.exp(-sl * 3) : .15); ctx.restore();
      ctx.fillStyle = 'rgba(16,12,6,.95)'; ctx.beginPath(); ctx.arc(cx, cy, 30, 0, 7); ctx.fill(); ctx.strokeStyle = 'rgba(255,211,106,.9)'; ctx.lineWidth = 2; ctx.stroke(); ctx.strokeStyle = 'rgba(255,211,106,.3)'; ctx.lineWidth = 1; ctx.beginPath(); ctx.arc(cx, cy, 25, 0, 7); ctx.stroke();
      for (let q = 0; q < 12; q++) { const an = q * .5236; ctx.fillStyle = 'rgba(255,211,106,.5)'; ctx.fillRect(cx + Math.cos(an) * 33 - 1, cy + Math.sin(an) * 33 - 1, 2, 2); }
      if (sl >= 0) { const s = 1 + .5 * Math.exp(-sl * 9); ctx.save(); ctx.translate(cx, cy + 10); ctx.scale(s, s); txt('20', 0, 0, `700 28px ${SERIF}`, '#ffd36a', 'center'); ctx.restore(); } else txt('19', cx, cy + 10, `700 24px ${SERIF}`, 'rgba(255,211,106,.35)', 'center');
      const tu = clamp((t - T.slot - .05) / .35); if (tu > 0) { ctx.save(); ctx.beginPath(); ctx.rect(cx + 44, cy - 40, 340 * eOut(tu), 70); ctx.clip(); txt('Level 20', cx + 48, cy + 4, `700 34px ${SERIF}`, '#ffd36a', 'left', 1, '2px'); txt('Hero  ·  a new tier of power', cx + 50, cy + 26, `500 13px ${F}`, '#a89f8c'); ctx.restore(); if (tu < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lspark(cx + 48 + 340 * eOut(tu), cy - 6, 4, 1, GOLDW); ctx.restore(); } }
      hair(C.x + 14, C.y + 90, C.w - 28, .6); ctx.restore(); if (a !== 1) ctx.restore(); } }
  // gauges: health and mana, the old part, then the gain segment slams in (the gain flies in from the bar end)
  [[0, T.hp, C.y + 112], [1, T.mp, C.y + 138]].forEach(([i, T0, y]) => { const a = suckXf(t, k, 6 + i, T.out + .6 + i * .08, C.x + C.w / 2, y); if (a === false) return; const max = i ? MP : HP, f0 = max[0] / max[1], lit = t >= T0 ? Math.exp(-(t - T0) * 2.5) : 0, f1 = t >= T0 ? 1 : f0;
    txt(i ? 'Mana' : 'Health', C.x + 18, y + 10, `600 14px ${F}`, '#efe4c8'); gGauge(C.x + 84, y, 230, 12, f0 * (t >= T0 ? 1 : eOut(clamp((t - T.card - .1) / .3))), f1, i ? ['#4a8cff', '#1a46b0'] : ['#36d24a', '#0f7a22'], GL[i][3], lit);
    txt(fmt(cnt(max[0], max[1], T0, t)), C.x + C.w - 18, y + 11, `700 15px ${F}`, '#fff', 'right'); if (t >= T0) { const s = 1 + .6 * Math.exp(-(t - T0) * 10); ctx.save(); ctx.translate(C.x + 322, y + 11); ctx.scale(s, s); txt(`+${GL[i][1]}`, 0, 0, `800 15px ${F}`, GL[i][2], 'left'); ctx.restore(); }
    at(k + '.ga' + i, T0, () => { tsnd('GB.gauge', i); lp({ kind: 'flash', x: C.x + 314, y: y + 6, s: 70, life: .3, rgb: GL[i][3], a: .7 }); burst(C.x + 314, y + 6, 10, 160, GL[i][3]); });
    if (a !== 1) ctx.restore(); });
  hair(C.x + 14, C.y + 150, C.w - 28, .35);
  // the stat tiles: they flip lit one by one, old -> new, the gain in a pill; the biggest gets a gold edge
  for (let r = 0; r < 5; r++) { const i = r + 2, [x, y] = CBTILE(r), T0 = T.tile(r), big = i === BIGG, w = 194, h = 42; const a = suckXf(t, k, r + 1, T.out + .1 + (4 - r) * .1, x + w / 2, y + h / 2); if (a === false) continue;
    const fl = clamp((t - T0 + .12) / .12), on = t >= T0, sc = on ? 1 : Math.max(.05, eOut(fl));
    ctx.save(); ctx.translate(x + w / 2, y + h / 2); ctx.scale(1, t < T0 - .12 ? 1 : sc); ctx.translate(-x - w / 2, -y - h / 2);
    ctx.fillStyle = on ? 'rgba(255,255,255,.045)' : 'rgba(255,255,255,.02)'; ctx.beginPath(); ctx.roundRect(x, y, w, h, 6); ctx.fill(); ctx.strokeStyle = big && on ? 'rgba(255,211,106,.85)' : on ? 'rgba(255,211,106,.28)' : 'rgba(255,255,255,.06)'; ctx.lineWidth = big && on ? 1.6 : 1; ctx.stroke();
    const [nm, d, , , v] = GL[i]; txt(nm, x + 12, y + 26, `600 15px ${F}`, on ? '#efe4c8' : '#6d665a');
    if (on) { const s = 1 + .5 * Math.exp(-(t - T0) * 10); txt(String(v - d), x + 112, y + 26, `600 13px ${F}`, '#8a826f', 'right'); txt('›', x + 120, y + 26, `700 14px ${F}`, '#8a826f', 'center'); ctx.save(); ctx.translate(x + 128, y + 27); ctx.scale(s, s); txt(String(v), 0, 0, `800 18px ${F}`, '#fff', 'left'); ctx.restore();
      const pw = 34; ctx.fillStyle = big ? 'rgba(255,211,106,.2)' : 'rgba(30,255,0,.13)'; ctx.beginPath(); ctx.roundRect(x + w - pw - 8, y + 11, pw, 20, 10); ctx.fill(); txt(`+${d}`, x + w - 8 - pw / 2, y + 26, `800 14px ${F}`, big ? '#ffe08a' : '#1eff00', 'center');
      const g = Math.exp(-(t - T0) * 4); if (g > .02 || big) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = `rgba(255,240,200,${.3 * g})`; ctx.beginPath(); ctx.roundRect(x, y, w, h, 6); ctx.fill(); if (big) lglow(x + w - 25, y + 21, 40, GOLD, .25 + .1 * Math.sin(t * 4)); ctx.restore(); } }
    else txt(String(v - GL[i][1]), x + 128, y + 27, `600 16px ${F}`, '#4d473e', 'left');
    ctx.restore(); if (a !== 1) ctx.restore();
    at(k + '.tl' + r, T0, () => { tsnd(big ? 'GB.big' : 'GB.tile', r); if (big) { lp({ kind: 'flash', x: x + w / 2, y: y + h / 2, s: 160, life: .35, rgb: '255,211,106', a: .7 }); burst(x + w - 25, y + 21, 18, 200); } }); }
  // footer: the talent medallion stamps in
  { const cx = C.x + C.w / 2 - 90, cy = C.y + 316, T0 = T.tal, a = suckXf(t, k, 0, T.out, cx + 90, cy); if (a !== false && t >= T0 - .14) { const u = clamp((t - T0 + .14) / .14), s = t < T0 ? 2.2 - 1.2 * eIn(u) : 1 + .12 * spring(t - T0, 30, 9);
      at(k + '.md', T0, () => { tsnd('GB.medal'); lp({ kind: 'flash', x: cx, y: cy, s: 220, life: .4, rgb: '255,211,106', a: .85 }); burst(cx, cy, 26, 260); });
      hair(C.x + 14, C.y + 280, C.w - 28, .35);
      ctx.save(); ctx.globalAlpha *= t < T0 ? u : 1; ctx.translate(cx, cy); ctx.scale(s, s); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, 0, 50, GOLD, .3 + (t >= T0 ? .5 * Math.exp(-(t - T0) * 2) : 0)); ctx.restore();
      const mg = ctx.createRadialGradient(-6, -8, 2, 0, 0, 22); mg.addColorStop(0, '#fff0b8'); mg.addColorStop(.5, '#e0a83a'); mg.addColorStop(1, '#7a5210'); ctx.fillStyle = mg; ctx.beginPath(); ctx.arc(0, 0, 21, 0, 7); ctx.fill(); ctx.strokeStyle = 'rgba(255,240,200,.9)'; ctx.lineWidth = 1.5; ctx.stroke();
      txt('+1', 0, 6, `800 17px ${F}`, '#2a1a04', 'center'); ctx.restore(); if (t >= T0) { txt('Talent point', cx + 34, cy + 6, `700 20px ${F}`, '#ffd36a'); txt('ready to spend', cx + 36, cy + 24, `500 12px ${F}`, '#a89f8c'); } }
    if (a !== false && a !== 1) ctx.restore(); }
  ctx.restore(); if (pa !== 1) ctx.restore(); }
const OPT_GBEND = makeW('B', 'B. Space bends', 'The world itself bends. On the ding a dark well opens between your bars, and the game world behind your UI starts to pinch toward it, like looking through a lens; faint bent lines of light trace the warp. Light and coins are dragged along those lines into the well, slowly, then faster, each arrival a tick. Your health and mana are drained into it too: the fill is sucked out of both bars from the ends toward the middle, streaming into the dark, the numbers counting down. At the deepest pinch everything holds in silence, then the well collapses and the world snaps flat with a boom; a shockwave ring bends the picture as it passes. The bars are slammed full from the middle out, overshooting past their ends, which take hard hits. A sealed card is thrown out of the well and unfolds beside your frame: a 20 flung out of the release slots into its crest as your badge pops; the health and mana gauges take their gains as they fly in from your bars; the stat tiles flip lit one by one (old > new, the gain in a pill, the biggest gold-edged); the talent point stamps in as a gold medallion. At the end the well reopens and swallows the card piece by piece, then closes with a soft thump.', {
  len: 8.4, lvT: CBT.slot, hpT: GR + .04,
  frame(t) { const f = t < GR ? 1 - eInOut(clamp((t - .5) / 2.0)) : 1; const dr = t < GR, hp = dr ? Math.round(HP[0] * f) : cntTo(HP[0], HP[1], GR, t, .3), mp = dr ? Math.round(MP[0] * f) : cntTo(MP[0], MP[1], GR, t, .3);
    return { hpFill: 0, mpFill: 0, hpLabel: `${fmt(hp)} / ${fmt(t < GR ? HP[0] : hp)}`, mpLabel: `${fmt(mp)} / ${fmt(t < GR ? MP[0] : mp)}` }; },
  jolt: t => [shake(t - GR, 7, 55, 9), shake(t - GR, 5, 45, 9) + 3 * spring(t - GR - .1, 30, 9)],
  under(t) { warpWorld(r => gbS(t, r)); const dk = t < GR ? gbPull(t) : Math.max(0, 1 - (t - GR) / .25); vign(.55 * dk);
    // bent lines: a grid in the picture's space, drawn where the bend shows it
    const la = (t < GR ? .1 + .3 * gbPull(t) : .4 * Math.max(0, 1 - (t - GR) / .12)) * clamp(t / .4); if (la > .01) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(255,211,106,${la * .5})`; ctx.lineWidth = 1;
      for (let gx = -40; gx <= VW + 40; gx += 110) { ctx.beginPath(); for (let gy = -40; gy <= VH + 40; gy += 20) { const [x, y] = gbFwd(t, gx, gy); gy === -40 ? ctx.moveTo(x, y) : ctx.lineTo(x, y); } ctx.stroke(); }
      for (let gy = -40; gy <= VH + 40; gy += 110) { ctx.beginPath(); for (let gx = -40; gx <= VW + 40; gx += 20) { const [x, y] = gbFwd(t, gx, gy); gx === -40 ? ctx.moveTo(x, y) : ctx.lineTo(x, y); } ctx.stroke(); }
      ctx.restore(); } },
  inner(t, k) { const BR = [[PF.hy, PF.hh, ['#36d24a', '#0f7a22'], GREEN], [PF.my, PF.mh, ['#4a8cff', '#1a46b0'], BLUE]];
    BR.forEach(([y, h, col, rgb], q) => { let hw; if (t < GR) hw = PF.bw / 2 * (1 - eInOut(clamp((t - .5) / 2.0))); else { const u = clamp((t - GR) / .1); hw = PF.bw / 2 * eOut(u) + Math.max(0, 16 * spring(t - GR - .1, 20, 6)); }
      if (hw > .5) { const g = ctx.createLinearGradient(0, y, 0, y + h); g.addColorStop(0, col[0]); g.addColorStop(1, col[1]); ctx.fillStyle = g; const x0 = GWC[0] - Math.min(hw, PF.bw / 2), x1 = GWC[0] + Math.min(hw, PF.bw / 2); ctx.fillRect(x0, y, x1 - x0, h);
        ctx.save(); ctx.globalCompositeOperation = 'lighter'; if (t < GR && t > .5) { [x0, x1].forEach(x => { lglow(x, y + h / 2, 10, rgb, .8); if (S.dt > 0 && Math.random() < .5) lp({ x, y: y + h / 2 + rnd(-3, 3), vx: (GWC[0] - x) * 3, vy: 0, drag: 0, life: Math.abs(GWC[0] - x) / Math.max(1, Math.abs(GWC[0] - x) * 3), s: 1.6, rgb }); }); }
        if (hw > PF.bw / 2) { const ov = hw - PF.bw / 2; ctx.fillStyle = `rgba(${rgb},.9)`; ctx.fillRect(PF.bx - ov, y + 1, ov, h - 2); ctx.fillRect(PF.bx + PF.bw, y + 1, ov, h - 2); ctx.fillStyle = 'rgba(255,255,255,.7)'; ctx.fillRect(PF.bx - ov, y + 1, ov, h - 2); ctx.fillRect(PF.bx + PF.bw, y + 1, ov, h - 2); }
        const lt = t >= GR ? Math.exp(-(t - GR) * 4) : 0; if (lt > .02) { ctx.fillStyle = `rgba(255,255,255,${.6 * lt})`; ctx.fillRect(x0, y, x1 - x0, h); } ctx.restore(); }
      [0, 1].forEach(e => at(k + '.eh' + q + e, GR + .1, () => { const x = e ? PF.bx + PF.bw + 4 : PF.bx - 4; if (q + e === 0) tsnd('G.endhit', 0); if (q === 1 && e === 1) tsnd('G.endhit', 1); lp({ kind: 'flash', x, y: y + h / 2, s: 60, life: .25, rgb: CL, a: .9 }); for (let m = 0; m < 10; m++) lp({ x, y: y + h / 2, vx: (e ? 1 : -1) * rnd(60, 260), vy: rnd(-140, 60), g: 400, drag: 2, life: rnd(.3, .5), s: 1.8, rgb: GOLDW }); })); });
    for (let m = 0; m < 6; m++) at(k + '.dn' + m, .7 + m * .32, () => tsnd('GB.drain', m)); },
  over(t, k) { if (!S['gb' + k]) S['gb' + k] = gbMotes(); const M = S['gb' + k];
    [.35, 1.0, 1.6, 2.15].forEach((h, q) => at(k + '.h' + q, h, () => tsnd('G.hum', q))); at(k + '.op', .05, () => tsnd('G.open'));
    let n = 0; ctx.save(); ctx.globalCompositeOperation = 'lighter';
    M.forEach((m, q) => { if (t >= m.ta) { n++; at(k + '.a' + q, m.ta, () => { if (q % 5 === 0) tsnd('G.tick', q / 5); }); return; } if (t >= GR) return; const fa = clamp(t / .4), u = t < m.ts ? 0 : clamp((t - m.ts) / (m.ta - m.ts)), e = eIn(u), r = m.r * (1 - e), an = m.a + m.sp * e * 1.4,
      [x, y] = gbFwd(t, GWC[0] + Math.cos(an) * r, GWC[1] + Math.sin(an) * r * .8); if (u > 0) { const e0 = eIn(Math.max(0, u - .12)), r0 = m.r * (1 - e0), an0 = m.a + m.sp * e0 * 1.4, [x0, y0] = gbFwd(t, GWC[0] + Math.cos(an0) * r0, GWC[1] + Math.sin(an0) * r0 * .8); lstreak(x0, y0, x, y, m.coin ? 6 : 4, fa, GOLD); }
      lspark(x, y, m.coin ? 3.2 : 1.7, fa * (u > 0 ? 1 : .6 + .4 * Math.sin(t * 5 + q)), m.coin ? GOLDW : '255,230,190'); });
    ctx.restore();
    const lastA = M.reduce((b, m) => t >= m.ta && m.ta > b ? m.ta : b, -9), fl = Math.exp(-(t - lastA) * 8);
    wellDraw(t, wellR(t, 9 + 12 * gbPull(t)), Math.min(1, gbPull(t) + fl * .5)); releaseHit(t, k);
    // the 20: flung out, hangs, slots into the card's crest
    if (t >= GR && t < CBT.slot) { const f1 = eOut(clamp((t - GR) / .35)), hx = 640, hy = 92; let x, y, sz;
      if (t < CBT.slot - .22) { x = qb(f1, GWC[0], 420, hx); y = qb(f1, GWC[1], -20, hy); sz = 20 + 70 * f1; } else { const u = eIn(clamp((t - CBT.slot + .22) / .22)); x = hx + (CB0.x + 46 - hx) * u; y = hy + (CB0.y + 56 - hy) * u; sz = 90 - 62 * u; }
      ctx.save(); ctx.translate(x, y); ctx.globalCompositeOperation = 'lighter'; lglow(0, -sz * .35, sz, GOLD, .35); ctx.globalCompositeOperation = 'source-over'; txt('20', 0, 0, `800 ${sz}px ${SERIF}`, '#ffd36a', 'center'); ctx.restore(); }
    at(k + '.sl', CBT.slot, () => { tsnd('GB.slot'); lp({ kind: 'flash', x: CB0.x + 46, y: CB0.y + 46, s: 160, life: .4, rgb: CL, a: .9 }); burst(CB0.x + 46, CB0.y + 46, 22, 240); });
    // +59 / +35 fly from the bars' ends into the card's gauges
    [[0, CBT.hp, PF.hy + 8, CB0.y + 118], [1, CBT.mp, PF.my + 6, CB0.y + 144]].forEach(([i, T0, y0, y1]) => { const u = clamp((t - T0 + .28) / .28); if (u <= 0 || u >= 1) return; const e = eInOut(u), x = PF.bx + PF.bw + 6 + (CB0.x + 316 - PF.bx - PF.bw - 6) * e, y = y0 + (y1 - y0) * e - 30 * Math.sin(u * Math.PI);
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(x - 40 * e, y, x, y, 8, 1, GL[i][3]); ctx.restore(); txt(`+${GL[i][1]}`, x, y + 5, `800 16px ${F}`, GL[i][2], 'center'); });
    drawCard(t, k); swallowWell(t, k, CBT.out, CBT.out + 1.3);
    // embers rise off the bars after the slam
    at(k + '.em', GR + .35, () => { tsnd('G.embers'); for (let q = 0; q < 46; q++) lp({ kind: 'ember', x: PF.bx + rnd(6, PF.bw - 6), y: PF.hy + rnd(-2, 4), vx: rnd(-25, 25), vy: -rnd(90, 170), drag: 1.8, life: rnd(.6, 1), s: rnd(2.6, 4.2), rgb: q % 3 ? GOLD : GOLDW }); }); } });

// =============== C. Three yanks -> pounds, squash and kick -> Growth bars ===============
const GYK = [.6, 1.4, 2.15], GYD = .18;   // the yanks (fixed speed)
const gyK = t => { let k = 0; GYK.forEach(y => { k += eInOut(clamp((t - y) / GYD)); }); return k / 3; };
const GYP = { x: 316, y: 104, w: 474, h: 352 }, GYT = { pip: 3.12, row: r => 3.45 + r * .24, tal: 5.25, out: 6.6 }, GYROW = r => GYP.y + 92 + r * 33;
const GYOLD = i => i === 0 ? 190 : i === 1 ? 172 : 70 + 1.6 * (GL[i][4] - GL[i][1]), GYADD = i => i < 2 ? 28 : 16 + 12 * GL[i][1];
function gyCoins() { const L = []; for (let q = 0; q < 70; q++) { let x, y; do { x = rnd(20, VW - 20); y = rnd(20, VH - 70); } while (Math.hypot(x - GWC[0], (y - GWC[1]) * 1.3) < 180 || (x > 300 && x < 800 && y > 90 && y < 470)); L.push({ x, y, coin: q % 2 === 0, ph: rnd(0, 6.28), sp: rnd(-.2, .2) }); } return L; }
function drawGrowth(t, k) { const P = GYP, T = GYT; if (t < GR + .05) return; const op = eOut(clamp((t - GR - .05) / .3));
  const pa = suckXf(t, k, 10, T.out + 1.1, P.x + P.w / 2, P.y + P.h / 2); if (pa === false) return; ctx.save(); if (pa !== 1) ctx.globalAlpha = pa;
  ctx.save(); ctx.translate(P.x, P.y); ctx.scale(1, op); gPanel(0, 0, P.w, P.h); ctx.restore(); if (op < 1) { ctx.restore(); if (pa !== 1) ctx.restore(); return; }
  // header: Level, twenty pips; the 20th slams in, the number pops
  { const a = suckXf(t, k, 9, T.out + .95, P.x + P.w / 2, P.y + 40); if (a !== false) { txt('LEVEL', P.x + 18, P.y + 32, `700 13px ${F}`, '#a89f8c', 'left', 1, '2px');
      for (let q = 0; q < 20; q++) { const x = P.x + 18 + q * 17, y = P.y + 44, on = q < 19 || t >= T.pip; ctx.fillStyle = on ? (q === 19 ? '#ffe08a' : 'rgba(255,211,106,.75)') : 'rgba(255,255,255,.07)'; ctx.fillRect(x, y, 13, 14); if (q === 19 && t >= T.pip) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(x + 6, y + 7, 26, GOLD, .3 + .6 * Math.exp(-(t - T.pip) * 3)); ctx.restore(); } }
      const s = t >= T.pip ? 1 + .6 * Math.exp(-(t - T.pip) * 9) : 1; ctx.save(); ctx.translate(P.x + P.w - 22, P.y + 62); ctx.scale(s, s); txt(t >= T.pip ? '20' : '19', 0, 0, `700 50px ${SERIF}`, t >= T.pip ? '#ffd36a' : 'rgba(255,211,106,.45)', 'right'); ctx.restore();
      hair(P.x + 14, P.y + 72, P.w - 28, .5); if (a !== 1) ctx.restore(); } }
  // the rows: label, track, the old fill, the gain block slammed onto its end, the value counting up at the end
  for (let r = 0; r < 8; r++) { const i = r, y = GYROW(r), T0 = r < 7 ? T.row(r) : T.tal, big = i === BIGG, tx = P.x + 112; const a = suckXf(t, k, r + 1, T.out + (7 - r) * .1, P.x + P.w / 2, y); if (a === false) continue;
    const ra = clamp((t - GR - .2 - r * .04) / .2); ctx.save(); ctx.globalAlpha *= ra;
    if (big && t >= T0) { const br = .65 + .35 * Math.sin((t - T0) * 4); hair(P.x + 12, y - 13, P.w - 24, .7 * br); hair(P.x + 12, y + 17, P.w - 24, .7 * br); }
    txt(r < 7 ? GL[i][0] : 'Talents', P.x + 18, y + 7, `600 15px ${F}`, r === 7 ? '#ffe9a8' : '#efe4c8');
    if (r < 7) { const old = GYOLD(i), add = GYADD(i), col = i === 0 ? ['#36d24a', '#0f7a22'] : i === 1 ? ['#4a8cff', '#1a46b0'] : ['#3fb83a', '#1d6a18'], rgb = i < 2 ? GL[i][3] : '30,255,0', on = t >= T0, lit = on ? Math.exp(-(t - T0) * 2.2) : 0;
      ctx.fillStyle = '#000'; ctx.fillRect(tx - 1, y - 6, 252, 14); ctx.fillStyle = '#121212'; ctx.fillRect(tx, y - 5, 250, 12); const g = ctx.createLinearGradient(0, y - 5, 0, y + 7); g.addColorStop(0, col[0]); g.addColorStop(1, col[1]); ctx.fillStyle = g; ctx.fillRect(tx, y - 5, old, 12);
      if (on) { const kick = 6 * spring(t - T0, 34, 10); ctx.fillStyle = big ? '#ffd36a' : col[0]; ctx.fillRect(tx + old, y - 5, add + kick, 12); ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = `rgba(255,255,255,${.2 + .6 * lit})`; ctx.fillRect(tx + old, y - 5, add + kick, 12); lglow(tx + old + add, y + 1, 18 + 26 * lit, big ? GOLD : rgb, .3 + .5 * lit); ctx.restore(); }
      const v = r < 2 ? cnt(i ? MP[0] : HP[0], i ? MP[1] : HP[1], T0, t) : cnt(GL[i][4] - GL[i][1], GL[i][4], T0, t, .2), s = on ? 1 + .45 * Math.exp(-(t - T0) * 10) : 1; ctx.save(); ctx.translate(tx + 260, y + 7); ctx.scale(s, s); txt(fmt(v), 0, 0, `700 16px ${F}`, '#fff', 'left'); ctx.restore();
      if (on) txt(`+${GL[i][1]}`, P.x + P.w - 18, y + 7, `800 16px ${F}`, big ? '#ffe08a' : GL[i][2], 'right');
      at(k + '.rw' + r, T0, () => { tsnd('GY.block', r); lp({ kind: 'flash', x: tx + old, y: y + 1, s: big ? 130 : 70, life: .3, rgb: big ? '255,211,106' : rgb, a: .8 }); for (let m = 0; m < (big ? 18 : 9); m++) lp({ x: tx + old, y: y + 1, vx: rnd(-220, 40), vy: rnd(-160, 120), g: 300, drag: 2, life: rnd(.3, .5), s: 1.8, rgb: big ? GOLDW : rgb }); }); }
    else { const on = t >= T0; ctx.fillStyle = 'rgba(255,255,255,.07)'; ctx.fillRect(tx, y - 7, 30, 16); if (on) { const s = 1 + .4 * spring(t - T0, 30, 9); ctx.save(); ctx.translate(tx + 15, y + 1); ctx.scale(s, s); ctx.fillStyle = '#ffd36a'; ctx.fillRect(-15, -8, 30, 16); ctx.restore(); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(tx + 15, y + 1, 50, GOLD, .25 + .5 * Math.exp(-(t - T0) * 2)); ctx.restore(); txt('+1 Talent point', P.x + P.w - 18, y + 7, `800 17px ${F}`, '#ffd36a', 'right'); }
      at(k + '.tl', T0, () => { tsnd('GY.tal'); lp({ kind: 'flash', x: tx + 15, y: y + 1, s: 180, life: .4, rgb: '255,211,106', a: .85 }); burst(tx + 15, y + 1, 24, 240); }); }
    ctx.restore(); if (a !== 1) ctx.restore(); }
  ctx.restore(); if (pa !== 1) ctx.restore();
  // the blocks in flight: fired out of the well, a fixed-speed arc onto their bar's end
  for (let r = -1; r < 8; r++) { const T0 = r < 0 ? T.pip : r < 7 ? T.row(r) : T.tal, d = .26; if (t < T0 - d || t >= T0) continue; at(k + '.fr' + r, T0 - d, () => tsnd('GY.fire', r + 1)); const u = (t - T0 + d) / d, e = eIn(u),
      tx2 = r < 0 ? P.x + 18 + 19 * 17 + 6 : r < 7 ? P.x + 112 + GYOLD(r) + GYADD(r) / 2 : P.x + 127, ty2 = r < 0 ? P.y + 51 : GYROW(r) + 1, x = qb(e, GWC[0], (GWC[0] + tx2) / 2, tx2), y = qb(e, GWC[1], Math.min(GWC[1], ty2) - 90, ty2), w = r < 0 ? 13 : r < 7 ? GYADD(r) : 30;
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; const e0 = eIn(Math.max(0, u - .2)); lstreak(qb(e0, GWC[0], (GWC[0] + tx2) / 2, tx2), qb(e0, GWC[1], Math.min(GWC[1], ty2) - 90, ty2), x, y, 10, 1, GOLD); ctx.fillStyle = r === BIGG || r < 0 || r === 7 ? 'rgba(255,225,140,.95)' : 'rgba(200,255,190,.9)'; ctx.fillRect(x - w / 2, y - 6, w, 12); lglow(x, y, 24, GOLD, .6); ctx.restore(); }
  at(k + '.pip', T.pip, () => { tsnd('GY.pip'); lp({ kind: 'flash', x: P.x + 18 + 19 * 17 + 6, y: P.y + 51, s: 140, life: .35, rgb: CL, a: .9 }); burst(P.x + 18 + 19 * 17 + 6, P.y + 51, 18, 220); }); }
const OPT_GYANK = makeW('C', 'C. Three yanks', 'Weight, in three pulls. On the ding a dark well opens between your bars and coins hang all over the screen. Then YANK: everything lurches a third of the way in at once, your frame squashes toward the well, and your bars take the blow: a flash along their length, a shockwave ring off them, embers spraying from their edges, the frame dipping under a deep thud. A beat; the coins settle, drifting. YANK, harder, the screen edges dim a step. YANK: everything is ripped in, the well swallows it with a rush of ticks. Silence. Then the release is the fourth and biggest hit: the frame kicks out past its size and springs back, the bars shoot full and overshoot, a double shockwave, a long ember finish. A panel opens beside your frame: twenty level pips, the twentieth fired out of the well and slammed into its slot as the big 20 pops and your badge pops. Then each gain is fired out of the well as a block and slammed onto the end of its own bar, which grows, its number counting up at the end (the biggest gain a gold block, landing hardest); the talent point slams into its own slot. At the end the panel is sucked back into the well row by row.', {
  len: 8.3, lvT: GYT.pip, hpT: GR + .05,
  xf(t) { const k = gyK(t), sq = t < GR ? 1 - .06 * k - (t > GYK[0] ? .015 * Math.sin(t * 60) * k : 0) : 1 + .1 * spring(t - GR, 26, 6), [cx, cy] = GWC; ctx.translate(cx, cy); ctx.scale(sq, 1 + (1 - sq) * .5); ctx.translate(-cx, -cy); },
  frame(t) { if (t < GR) return {}; const f = Math.min(1, eOut(clamp((t - GR) / .1))) + Math.max(0, .1 * spring(t - GR - .1, 22, 6)); return { hpFill: f, mpFill: f }; },
  jolt(t) { let y = 0; GYK.forEach((g, q) => { y += (5 + 3 * q) * spring(t - g - GYD, 30, 8); }); return [shake(t - GR, 6, 55, 9) + (t > GYK[0] && t < GR ? rnd(-1, 1) * gyK(t) * 2 : 0), y + shake(t - GR, 5, 45, 9)]; },
  under(t) { warpWorld(r => shockS(t, GR + .02, r)); const st = GYK.reduce((s, g) => s + (t >= g ? 1 : 0), 0); vign((t < GR ? .2 * st : .6 * Math.max(0, 1 - (t - GR) / .3))); },
  inner(t, k) { // the bars take each yank: a flash along them
    GYK.forEach((g, q) => { const a = t >= g + GYD * .6 ? Math.exp(-(t - g - GYD * .6) * 7) : 0; if (a > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = `rgba(255,240,200,${.55 * a})`; ctx.fillRect(PF.bx, PF.hy, PF.bw, PF.hh); ctx.fillRect(PF.bx, PF.my, PF.bw, PF.mh); ctx.restore(); } });
    if (t >= GR) { const ov = Math.max(0, 16 * spring(t - GR - .1, 22, 6)); if (ov > .5) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = 'rgba(255,255,255,.8)'; ctx.fillRect(PF.bx + PF.bw, PF.hy + 1, ov, PF.hh - 2); ctx.fillRect(PF.bx + PF.bw, PF.my + 1, ov, PF.mh - 2); ctx.restore(); }
      const lt = Math.exp(-(t - GR) * 4); ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = `rgba(255,255,255,${.6 * lt})`; ctx.fillRect(PF.bx, PF.hy, PF.bw, PF.hh); ctx.fillRect(PF.bx, PF.my, PF.bw, PF.mh); ctx.restore(); } },
  over(t, k) { if (!S['gy' + k]) S['gy' + k] = gyCoins(); const M = S['gy' + k], kk = gyK(t);
    at(k + '.op', .05, () => tsnd('G.open'));
    GYK.forEach((g, q) => { at(k + '.y' + q, g, () => { tsnd('GY.yank', q); }); at(k + '.p' + q, g + GYD * .6, () => { ringSparks(1 + .5 * q); for (let m = 0; m < 14 + 6 * q; m++) { const top = m % 2; lp({ kind: 'ember', x: PF.bx + rnd(4, PF.bw - 4), y: top ? PF.hy - 1 : PF.my + PF.mh + 1, vx: rnd(-40, 40), vy: (top ? -1 : 1) * rnd(60, 150), drag: 2, life: rnd(.4, .7), s: rnd(2, 3.4), rgb: m % 3 ? GOLD : GOLDW }); } });
      if (q < 2) at(k + '.c' + q, g + .5, () => tsnd('GY.creak', q)); });
    ringsAt(t, [[GYK[0] + GYD * .6, .8], [GYK[1] + GYD * .6, 1.1], [GYK[2] + GYD * .6, 1.4]]);
    // the coins: hang, lurch in on each yank (fixed speed), settle with a little overshoot
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    if (t < GYK[2] + GYD) M.forEach((m, q) => { const fa = clamp(t / .35), u = kk, prev = gyK(t - .03), x = m.x + (GWC[0] - m.x) * u + m.sp * (GWC[1] - m.y) * Math.sin(u * Math.PI), y = m.y + (GWC[1] - m.y) * u - m.sp * (GWC[0] - m.x) * Math.sin(u * Math.PI) * .3, bob = Math.sin(t * 2 + m.ph) * 3 * (1 - u);
      const px = m.x + (GWC[0] - m.x) * prev, py = m.y + (GWC[1] - m.y) * prev; if (u - prev > .002) lstreak(px, py, x, y + bob, m.coin ? 7 : 4, fa, GOLD);
      if (m.coin) { const sp = Math.cos(t * 5 + m.ph); ctx.save(); ctx.translate(x, y + bob); ctx.scale(Math.max(.15, Math.abs(sp)), 1); lglow(0, 0, 15, GOLD, .5 * fa); ctx.fillStyle = `rgba(255,220,130,${.9 * fa})`; ctx.beginPath(); ctx.arc(0, 0, 6, 0, 7); ctx.fill(); ctx.restore(); if (sp > .95) lspark(x, y + bob, 2, fa, CW); }
      else lspark(x, y + bob, 1.6, fa * (.6 + .4 * Math.sin(t * 6 + q)), '255,230,190'); });
    ctx.restore();
    for (let q = 0; q < 8; q++) at(k + '.sw' + q, GYK[2] + .04 + q * .02, () => tsnd('G.tick', q + 4));
    wellDraw(t, wellR(t, 10 + 10 * kk), kk); releaseHit(t, k);
    at(k + '.em', GR + .3, () => { tsnd('G.embers'); for (let q = 0; q < 60; q++) lp({ kind: 'ember', x: PF.bx + rnd(4, PF.bw - 4), y: PF.hy + rnd(-2, 4), vx: rnd(-25, 25), vy: -rnd(90, 190), drag: 1.6, life: rnd(.7, 1.2), s: rnd(2.6, 4.4), rgb: q % 3 ? GOLD : GOLDW }); });
    drawGrowth(t, k); swallowWell(t, k, GYT.out, GYT.out + 1.4); } });

// =============== D. Cleaned pull + infall strikes + ricochet gains -> Stat medallions ===============
const GMM = [0, 1, 2, 3, 4].map(n => [388 + n * 86, 272 - 6 * (n - 2) * (n - 2)]);   // Str..Spi
const GMT = { fire: i => 3.15 + i * .24, tal: 5.0, out: 6.6, lvl: 3.05 }, GMTAL = [560, 352], GMLV = [560, 104];
const GMHIT = [[150, PF.hy - 2], [236, PF.my + PF.mh + 2], [PF.x + PF.w, 44], [262, 34], [PF.x + PF.w, 88], [210, 34], [272, 98]];   // where each gain's piece strikes the frame
const GMORD = [0, 1, 2, 3, 4, 6, 5];
function gmCoins() { const L = []; let q = 0; for (let n = 0; L.length < 58 && n < 4000; n++) { const x = rnd(30, VW - 30), y = rnd(24, VH - 90); if (Math.hypot(x - GWC[0], (y - GWC[1]) * 1.4) < 230 || L.some(p => Math.hypot(p.x - x, p.y - y) < 95)) continue;
    const u = L.length / 58, strike = L.length % 4 === 1; L.push({ x, y, ts: .35 + .9 * u, ta: .95 + 1.6 * Math.sqrt(u), side: rnd(-.25, .25), strike, hx: PF.bx + rnd(14, PF.bw - 14), hy: L.length % 8 === 1 ? PF.hy - 1 : PF.my + PF.mh + 1, ph: rnd(0, 6.28), big: L.length % 5 === 0 }); } return L.sort((a, b) => a.ta - b.ta); }
function drawMedal(t, k, n, x, y, i, T0, R = 32) { if (t < T0) return; const a = suckXf(t, k, n, GMT.out + (6 - n) * .1, x, y); if (a === false) return; const big = i === BIGG, age = t - T0, s = 1 + .35 * spring(age, 30, 9) + .3 * Math.exp(-age * 12), rr = big ? R + 6 : R;
  ctx.save(); ctx.translate(x, y); ctx.scale(s, s); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, 0, rr * 1.8, big ? GOLD : '30,255,0', (big ? .3 + .08 * Math.sin(t * 4) : .12) + .5 * Math.exp(-age * 3)); ctx.restore();
  const g = ctx.createRadialGradient(-rr * .3, -rr * .35, 2, 0, 0, rr); g.addColorStop(0, '#2a2418'); g.addColorStop(1, '#0c0a07'); ctx.fillStyle = g; ctx.beginPath(); ctx.arc(0, 0, rr, 0, 7); ctx.fill();
  ctx.strokeStyle = big ? '#ffd36a' : 'rgba(255,211,106,.75)'; ctx.lineWidth = big ? 2.6 : 2; ctx.stroke(); ctx.strokeStyle = 'rgba(255,211,106,.25)'; ctx.lineWidth = 1; ctx.beginPath(); ctx.arc(0, 0, rr - 5, 0, 7); ctx.stroke();
  const lit = clamp((age - .1) / .25); ctx.strokeStyle = big ? `rgba(255,225,140,${lit})` : `rgba(30,255,0,${.85 * lit})`; ctx.lineWidth = 3; ctx.beginPath(); ctx.arc(0, 0, rr + 3, -Math.PI / 2, -Math.PI / 2 + 6.283 * eOut(lit)); ctx.stroke();
  txt(GL[i][0].slice(0, 3).toUpperCase(), 0, -rr * .38, `700 10px ${F}`, '#a89f8c', 'center', 1, '1.5px'); txt(String(cnt(GL[i][4] - GL[i][1], GL[i][4], T0 + .08, t, .2)), 0, rr * .32, `800 ${big ? 24 : 21}px ${F}`, '#fff', 'center');
  const pw = 30; ctx.fillStyle = big ? '#ffd36a' : '#1eff00'; ctx.globalAlpha *= lit; ctx.beginPath(); ctx.roundRect(-pw / 2, rr - 7, pw, 16, 8); ctx.fill(); txt(`+${GL[i][1]}`, 0, rr + 5, `800 12px ${F}`, '#0c0a07', 'center');
  ctx.restore(); if (a !== 1) ctx.restore(); }
// health and mana: two wide bows under the title
const GMARC = i => [560, i ? 1037 : 1015], GMA0 = -Math.PI / 2 - .22, GMA1 = -Math.PI / 2 + .22;
const gmArcEnd = i => [GMARC(i)[0] + Math.cos(GMA1) * 850, GMARC(i)[1] + Math.sin(GMA1) * 850];
function drawArc(t, k, n, i, T0) { if (t < GR + .1) return; const R = 850, [acx, acy] = GMARC(i), a = suckXf(t, k, n, GMT.out + .75 + i * .08, 560, acy - R); if (a === false) return; const a0 = GMA0, a1 = GMA1, fa = clamp((t - GR - .1) / .3), base = (i ? MP[0] / MP[1] : HP[0] / HP[1]), f = t < T0 ? base : 1, lit = t >= T0 ? Math.exp(-(t - T0) * 2.5) : 0, rgb = GL[i][3];
  const pt = an => [acx + Math.cos(an) * R, acy + Math.sin(an) * R], path = (s0, s1) => { ctx.beginPath(); for (let m = 0; m <= 40; m++) { const an = a0 + (a1 - a0) * (s0 + (s1 - s0) * m / 40), [x, y] = pt(an); m ? ctx.lineTo(x, y) : ctx.moveTo(x, y); } };
  ctx.save(); ctx.globalAlpha *= fa; ctx.lineCap = 'round'; path(0, 1); ctx.strokeStyle = '#000'; ctx.lineWidth = 9; ctx.stroke(); ctx.strokeStyle = '#141414'; ctx.lineWidth = 7; ctx.stroke();
  path(0, base * eOut(fa)); ctx.strokeStyle = i ? '#3a78e8' : '#2fb843'; ctx.lineWidth = 7; ctx.stroke();
  if (f > base) { path(base, f); ctx.strokeStyle = i ? '#7fb2ff' : '#6dff7d'; ctx.stroke(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(255,255,255,${.25 + .6 * lit})`; ctx.stroke(); const [ex, ey] = pt(a1); lglow(ex, ey, 14 + 30 * lit, rgb, .3 + .6 * lit); ctx.globalCompositeOperation = 'source-over'; }
  const [lx, ly] = pt(a1), [sx, sy] = pt(a0); txt(i ? 'Mana' : 'Health', sx - 12, sy + 5, `600 13px ${F}`, '#a89f8c', 'right');
  if (t >= T0) { const s = 1 + .5 * Math.exp(-(t - T0) * 10); ctx.save(); ctx.translate(lx + 14, ly + 6); ctx.scale(s, s); txt(`+${GL[i][1]}`, 0, 0, `800 17px ${F}`, GL[i][2], 'left'); ctx.restore(); txt(fmt(cnt(i ? MP[0] : HP[0], i ? MP[1] : HP[1], T0, t)), lx + 56, ly + 6, `700 15px ${F}`, '#fff', 'left'); }
  ctx.restore(); if (a !== 1) ctx.restore(); }
const OPT_GMEDAL = makeW('D', 'D. Stat medallions', 'The pull you liked, cleaned up, with every gain hitting your frame. On the ding a dark well opens between your bars and fewer, bigger coins appear all round, spinning and glinting, and drift in on clean curves, faster and faster, each arrival flaring the well’s ring. The heavier coins don’t go straight in: they strike the edges of your bars on the way, a hard white contact flash, sparks off the edge and a bright bulge running along the bar into the well, the bars heating up gold with every strike. Silence; the well collapses; the release fires all that heat out of the bars’ ends as ember jets with a shockwave, and LEVEL 20 rises beside the frame. Then seven heavy pieces are fired out one by one: each curves back and strikes your frame’s edge (a heavy hit, a shockwave ring, the frame kicking), then ricochets off to its place: health and mana fill two wide arcs around the frame to their new max; the five stats land as round medallions in a crescent, each with a clink, its value counting up inside and its gain lighting on the rim (the biggest gold, bigger, landing hardest). The talent point drops into the middle as a gold medallion. At the end the well swallows them all back.', {
  len: 8.3, lvT: GMT.lvl, hpT: GMT.fire(1) + .5,
  jolt(t) { let x = 0, y = 0; for (let n = 0; n < 7; n++) { const T = GMT.fire(n) + .26; x += shake(t - T, 4, 60, 12); y += 3 * spring(t - T, 30, 10); } return [x + shake(t - GR, 6, 55, 9), y + shake(t - GR, 4, 45, 9)]; },
  under(t) { warpWorld(r => shockS(t, GR + .02, r)); const p = clamp((t - .3) / 2.4); vign((t < GR ? .45 * p : .45 * Math.max(0, 1 - (t - GR) / .4))); },
  inner(t, k) { const C = S['gm' + k]; if (!C) return; let heat = 0; C.forEach(c => { if (c.strike && t >= c.ta) heat++; }); heat = t < GR ? Math.min(1, heat / 12) : Math.max(0, 1 - (t - GR) / .3);
    if (heat > .01) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const g = ctx.createLinearGradient(PF.bx, 0, PF.bx + PF.bw, 0); g.addColorStop(0, `rgba(255,170,60,${.15 * heat})`); g.addColorStop(.5, `rgba(255,220,140,${.5 * heat})`); g.addColorStop(1, `rgba(255,170,60,${.15 * heat})`); ctx.fillStyle = g; ctx.fillRect(PF.bx, PF.hy, PF.bw, PF.hh); ctx.fillRect(PF.bx, PF.my, PF.bw, PF.mh); ctx.restore(); }
    // a bulge runs along the bar from each strike into the well
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; C.forEach(c => { if (!c.strike) return; const u = (t - c.ta) / .32; if (u < 0 || u > 1) return; const x = c.hx + (GWC[0] - c.hx) * eIn(u), top = c.hy < PF.hy + 5, y = top ? PF.hy + PF.hh / 2 : PF.my + PF.mh / 2, h = top ? PF.hh : PF.mh; lglow(x, y, 16, top ? GREEN : BLUE, .9 * (1 - u * .4)); ctx.fillStyle = `rgba(255,255,255,${.75 * (1 - u)})`; ctx.fillRect(x - 3, (top ? PF.hy : PF.my) - 1, 6, h + 2); }); ctx.restore();
    // the bars fill as the health and mana pieces hit them
    [0, 1].forEach(i => { const T = GMT.fire(GMORD.indexOf(i)) + .26, a = t >= T ? Math.exp(-(t - T) * 5) : 0; if (a > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = `rgba(255,255,255,${.7 * a})`; ctx.fillRect(PF.bx, i ? PF.my : PF.hy, PF.bw, i ? PF.mh : PF.hh); ctx.restore(); } }); },
  frame(t) { const hT = GMT.fire(0) + .26, mT = GMT.fire(1) + .26, hp = cntTo(HP[0], HP[1], hT, t, .3), mp = cntTo(MP[0], MP[1], mT, t, .3); return { hp, hpMax: hp, mp, mpMax: mp }; },
  over(t, k) { if (!S['gm' + k]) S['gm' + k] = gmCoins(); const C = S['gm' + k]; at(k + '.op', .05, () => tsnd('G.open')); [.4, 1.05, 1.65, 2.2].forEach((h, q) => at(k + '.h' + q, h, () => tsnd('G.hum', q)));
    let last = -9; ctx.save(); ctx.globalCompositeOperation = 'lighter';
    C.forEach((c, q) => { const tx = c.strike ? c.hx : GWC[0], ty = c.strike ? c.hy : GWC[1]; if (t >= c.ta) { if (!c.strike) last = Math.max(last, c.ta);
        at(k + '.a' + q, c.ta, () => { if (c.strike) { tsnd('GM.strike', q); lp({ kind: 'flash', x: c.hx, y: c.hy, s: 55, life: .22, rgb: CL, a: 1 }); for (let m = 0; m < 9; m++) lp({ x: c.hx, y: c.hy, vx: rnd(-160, 160), vy: (c.hy < PF.hy + 5 ? -1 : 1) * rnd(60, 220), g: 500, drag: 2, life: rnd(.25, .45), s: 1.7, rgb: GOLDW }); } else if (q % 4 === 0) tsnd('G.tick', q / 4); }); return; }
      if (t >= GR) return; const fa = clamp((t - .05) / .35), u = t < c.ts ? 0 : clamp((t - c.ts) / (c.ta - c.ts)), e = eIn(u), mx = (c.x + tx) / 2 - (ty - c.y) * c.side, my = (c.y + ty) / 2 + (tx - c.x) * c.side, x = qb(e, c.x, mx, tx), y = qb(e, c.y, my, ty) + (u === 0 ? Math.sin(t * 1.6 + c.ph) * 4 : 0);
      if (u > 0) { const e0 = eIn(Math.max(0, u - .14)); lstreak(qb(e0, c.x, mx, tx), qb(e0, c.y, my, ty), x, y, c.big ? 9 : 6, fa, GOLD); }
      const sp = Math.cos(t * (4 + 6 * u) + c.ph), r0 = c.big || c.strike ? 5.5 : 4; ctx.save(); ctx.translate(x, y); ctx.scale(Math.max(.12, Math.abs(sp)), 1); lglow(0, 0, r0 * 2.6, GOLD, .45 * fa); ctx.fillStyle = `rgba(255,222,140,${fa})`; ctx.beginPath(); ctx.arc(0, 0, r0, 0, 7); ctx.fill(); ctx.strokeStyle = `rgba(255,248,220,${fa})`; ctx.lineWidth = 1; ctx.stroke(); ctx.restore(); if (sp > .96) lspark(x, y, 2.4, fa, CW); });
    ctx.restore();
    const lastA = Math.exp(-(t - last) * 8); wellDraw(t, wellR(t, 9 + 11 * clamp((t - .3) / 2.4)), Math.min(1, clamp((t - .3) / 2.4) + lastA * .5)); releaseHit(t, k);
    // the heat leaves through the bars' right ends as ember jets
    at(k + '.jet', GR + .05, () => { tsnd('G.embers'); [PF.hy + PF.hh / 2, PF.my + PF.mh / 2].forEach(y => { lp({ kind: 'flash', x: PF.bx + PF.bw + 2, y, s: 70, life: .3, rgb: CL, a: .9 }); for (let m = 0; m < 26; m++) lp({ kind: 'ember', x: PF.bx + PF.bw + 2, y, vx: rnd(200, 520), vy: rnd(-90, 50), drag: 2.4, life: rnd(.5, .9), s: rnd(2.4, 4), rgb: m % 3 ? GOLD : GOLDW }); }); });
    // LEVEL 20 rises beside the frame
    if (t >= GMT.lvl) { at(k + '.lv', GMT.lvl, () => tsnd('GM.level')); const age = t - GMT.lvl, u = eOut(clamp(age / .4)); const a = suckXf(t, k, 12, GMT.out + 1.0, GMLV[0], GMLV[1]); if (a !== false) { ctx.save(); ctx.globalAlpha *= u; ctx.translate(GMLV[0], GMLV[1] + 30 * (1 - u)); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, -18, 190, GOLD, .22 + .3 * Math.exp(-age * 2)); ctx.restore(); txt('LEVEL 20', 0, 0, `700 58px ${SERIF}`, '#ffd36a', 'center', 1, '5px'); hair(-170, 16, 340, .7); txt('a new tier of power', 0, 36, `500 15px ${F}`, '#a89f8c', 'center', 1, '1px'); ctx.restore(); if (a !== 1) ctx.restore(); } }
    // the arcs, the medallions, the talent medallion
    drawArc(t, k, 7, 0, GMT.fire(0) + .48); drawArc(t, k, 8, 1, GMT.fire(1) + .48);
    for (let r = 0; r < 5; r++) drawMedal(t, k, r, GMM[r][0], GMM[r][1], r + 2, GMT.fire(GMORD.indexOf(r + 2)) + .48);
    // the pieces: fired out, curve back to strike the frame's edge, ricochet to their place
    for (let n = 0; n < 7; n++) { const i = GMORD[n], T = GMT.fire(n), [hx, hy] = GMHIT[i], dest = i < 2 ? gmArcEnd(i) : GMM[i - 2], big = i === BIGG;
      if (t < T || t > T + .5) continue; at(k + '.f' + n, T, () => tsnd('GM.fire', n));
      const ap = [hx + (hx - GWC[0]) * .5 + (hy < GWC[1] ? 0 : 0), hy + (hy < GWC[1] ? -70 : 70)]; let x, y; const a1 = .14, a2 = .12, a3 = .22, age = t - T;
      if (age < a1) { const e = eOut(age / a1); x = GWC[0] + (ap[0] - GWC[0]) * e; y = GWC[1] + (ap[1] - GWC[1]) * e; } else if (age < a1 + a2) { const e = eIn((age - a1) / a2); x = ap[0] + (hx - ap[0]) * e; y = ap[1] + (hy - ap[1]) * e; } else { const e = eOut(clamp((age - a1 - a2) / a3)); x = hx + (dest[0] - hx) * e; y = hy + (dest[1] - hy) * e; }
      at(k + '.ht' + n, T + a1 + a2, () => { tsnd('GM.hit', n); lp({ kind: 'flash', x: hx, y: hy, s: big ? 150 : 90, life: .3, rgb: CL, a: 1 }); burst(hx, hy, big ? 22 : 12, big ? 320 : 220); });
      at(k + '.ld' + n, T + a1 + a2 + a3, () => { if (i < 2) tsnd('GM.arc', i); else tsnd('GM.medal', i); lp({ kind: 'flash', x: dest[0], y: dest[1], s: big ? 160 : 90, life: .35, rgb: big ? '255,211,106' : GL[i][3], a: .8 }); burst(dest[0], dest[1], big ? 20 : 10, 200, big ? GOLDW : GL[i][3]); });
      if (age < a1 + a2 + a3) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(x, y, big ? 26 : 18, big ? GOLD : GL[i][3], .8); lspark(x, y, big ? 5.5 : 4, 1, GOLDW); ctx.restore(); } }
    ringsAt(t, Array.from({ length: 7 }, (_, n) => [GMT.fire(n) + .26, GMORD[n] === BIGG ? 1.2 : .6]));
    // the talent medallion drops into the middle
    { const T = GMT.tal; if (t >= T - .3) { const a = suckXf(t, k, 6, GMT.out - .1, GMTAL[0], GMTAL[1]); if (a !== false) { const u = clamp((t - T + .3) / .3), y = t < T ? GMTAL[1] - 160 * (1 - eIn(u)) : GMTAL[1], s = t < T ? 1 : 1 + .2 * spring(t - T, 30, 9) + .3 * Math.exp(-(t - T) * 12);
        at(k + '.tl', T, () => { tsnd('GM.tal'); lp({ kind: 'flash', x: GMTAL[0], y: GMTAL[1], s: 200, life: .4, rgb: '255,211,106', a: .9 }); burst(GMTAL[0], GMTAL[1], 26, 260); });
        ctx.save(); ctx.translate(GMTAL[0], y); ctx.scale(s, s); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, 0, 70, GOLD, .3 + (t >= T ? .5 * Math.exp(-(t - T) * 2) : 0)); if (t < T) lstreak(0, -60, 0, 0, 14, 1, GOLD); ctx.restore();
        const mg = ctx.createRadialGradient(-7, -9, 2, 0, 0, 28); mg.addColorStop(0, '#fff0b8'); mg.addColorStop(.5, '#e0a83a'); mg.addColorStop(1, '#7a5210'); ctx.fillStyle = mg; ctx.beginPath(); ctx.arc(0, 0, 27, 0, 7); ctx.fill(); ctx.strokeStyle = 'rgba(255,240,200,.95)'; ctx.lineWidth = 2; ctx.stroke();
        txt('+1', 0, 3, `800 20px ${F}`, '#2a1a04', 'center'); txt('TALENT', 0, 16, `800 8px ${F}`, '#2a1a04', 'center', 1, '1px'); ctx.restore(); if (a !== 1) ctx.restore(); } } }
    swallowWell(t, k, GMT.out, GMT.out + 1.3); } });

const OPTS = { A: OPT_A, B: OPT_GBEND, C: OPT_GYANK, D: OPT_GMEDAL };
const TPS = Object.assign({}, T6S, T10S);
