
// ---------- tenth level, siphon round (2026-12-20): no well, no spinning coins, no bent space. Two siphons (Breath in,
// Siphon from the screen) x hits built on the locked every-level edge strikes (bigger recipe, heavy strikes, a crescendo)
// -> the two sheets polished (Character card with heat counts, Growth bars in gold). Uses t10g.js's pieces. ----------
const GR2 = 3.0, BXC = [PF.bx + PF.bw / 2, BYC];
const T11S = {
  'GBr.blow': [() => { tone(66, .55, .65, 'sine', 0, 1.3); tone(132, .16, .22, 'triangle'); [523, 659, 784, 1047, 1319].forEach((f, k) => tone(f, .7, .028, 'triangle', .012 * k)); }, .13],
  'GBr.hang': [() => { tone(55, 1.1, .22); tone(110, 1.0, .03, 'triangle'); tone(1319, 1.0, .008, 'sine'); }, .03],
  'GS.edge': [() => { tone(62, .9, .45); [392, 494, 587, 784].forEach((f, k) => tone(f, 1.3, .03, 'triangle', .06 * k)); }, .08],
  'GH.hit': [(k = 0) => { tone(50 - (k % 3) * 3, .5, .9, 'sine', 0, .7); tone(100, .18, .32, 'triangle'); noise(.06, .3, 420, .9); tone(SCALE[3 + k % 9], .45, .05, 'triangle', .01); tone(SCALE[7 + k % 7], .3, .02, 'sine', .02); }, .16],
  'GC.tick': [(k = 0) => { tone(SCALE[Math.min(14, Math.floor(k / 3))] * 1.5, .12, .03, 'triangle'); tone(90, .04, .05); }, .022],
  'GC.slam': [(k = 0) => { tone(40 - 4 * k, .8 + .2 * k, .95, 'sine', 0, .7); tone(80, .25, .4, 'triangle'); noise(.08, .4, 380, .8); [392, 494, 587].slice(0, k + 1).forEach((f, q) => tone(f, .9, .05, 'triangle', .02 * q)); }, .17],
  'GN.grind': [(k = 0) => { tone(SCALE[k % 15], .05, .012, 'triangle'); }, .008],
  'GN.clink': [(k = 0) => { tone(72, .15, .3); const f = [784, 880, 988, 1047, 1175, 1319, 1397][k % 7]; tone(f, .35, .04, 'triangle'); tone(f * 2.76, .2, .01, 'sine'); }, .07],
  'GN.crest': [() => { tone(48, .8, .75); noise(.05, .2, 700, 1.2); [262, 392, 523, 659, 784].forEach((f, k) => tone(f, 1.5, .05, 'triangle', .04 * k)); }, .15],
  'GN.fuse': [(k = 0) => { tone(500 + 40 * k, .22, .012, 'sine', 0, 1.6); }, .008],
  'GN.drop': [() => { tone(60, .35, .6); tone(120, .1, .2, 'triangle'); noise(.05, .2, 500, 1); }, .12],
  'GN.shine': [() => { [784, 988, 1175, 1568].forEach((f, k) => tone(f, .9, .018, 'sine', .06 * k)); }, .02],
  'GG.fill': [(k = 0) => { tone(196 + 22 * k, .3, .018, 'triangle', 0, 1.9); }, .012],
  'GG.molten': [(k = 0) => { const b = k === BIGG; tone(b ? 44 : 56, b ? .7 : .4, b ? .85 : .6); tone(112, .14, .25, 'triangle'); noise(.05, .24, 400, .9); tone([392, 440, 494, 523, 587, 659, 784][k % 7], .7, .06, 'triangle', .01); tone([784, 880, 988, 1047, 1175, 1319, 1568][k % 7], .5, .02, 'sine', .04); if (b) [523, 659, 784, 1047].forEach((f, q) => tone(f, 1.3, .05, 'triangle', .03 * q)); }, .15],
  'G.back': [(k = 0) => { tone([1047, 880, 784, 659, 587, 523, 440, 392, 330, 294][k % 10], .14, .022, 'triangle'); }, .02],
};

// ---------- hits on the bars: the locked every-level edge strike, scaled by weight ----------
// strike: { x, y (where it flies from), tx, ty, side, ta (hit time), fl (flight), w (1 = the every-level coin) }
function hitAt(k, s, i, o = {}) { at(k + '.hit' + i, s.ta, () => { const w = s.w; S['eh' + k] = S['eh' + k] || []; S['eh' + k].push({ x: s.tx, y: s.ty, side: s.side, t: s.ta, w });
  lp({ kind: 'flash', x: s.tx, y: s.ty, s: 26 * Math.sqrt(w) * (w > 1.5 ? 1.6 : 1), life: .2 + .05 * w, rgb: CL, a: .9 }); const [nx, ny] = { t: [0, -1], b: [0, 1], l: [-1, 0], r: [1, 0] }[s.side];
  for (let q = 0; q < Math.round(4 * w); q++) lp({ x: s.tx, y: s.ty, vx: nx * rnd(60, 140) * (w > 1.5 ? 1.6 : 1) + rnd(-70, 70) * (nx ? .4 : 1), vy: ny * rnd(60, 140) * (w > 1.5 ? 1.6 : 1) + rnd(-70, 70) * (ny ? .4 : 1), drag: 3, life: .3 + .05 * w, s: 2.4, rgb: GOLDW });
  if (o.snd) o.snd(i, s); else if (i % 3 === 0) tsnd('S.tink', i / 3); }); }
function strikeFly(t, s) { const u = (t - (s.ta - s.fl)) / s.fl; if (u < 0 || u >= 1) return; const e = eIn(u), e0 = eIn(Math.max(0, u - .15)), x = s.x + (s.tx - s.x) * e, y = s.y + (s.ty - s.y) * e;
  lstreak(s.x + (s.tx - s.x) * e0, s.y + (s.ty - s.y) * e0, x, y, 7 * Math.sqrt(s.w), .9, GOLD); lspark(x, y, 3 * Math.sqrt(s.w), 1, GOLDW); if (s.w > 1.5) lglow(x, y, 22 * Math.sqrt(s.w), GOLD, .5); }
// the lit piece of edge each hit leaves, and the bars swelling with what has arrived (the every-level recipe)
function edgeLights(t, k, prog, until) { (S['eh' + k] || []).forEach(h => { const a = 1 - (t - h.t) / (.35 + .1 * h.w); if (a <= 0) return; const hz = h.side === 't' || h.side === 'b', L = (hz ? 24 : 12) * (h.w > 1.5 ? 1.8 : 1);
    const x0 = hz ? h.x - L : h.x, y0 = hz ? h.y : h.y - L, x1 = hz ? h.x + L : h.x, y1 = hz ? h.y : h.y + L, g = ctx.createLinearGradient(x0, y0, x1, y1); g.addColorStop(0, `rgba(${GOLDW},0)`); g.addColorStop(.5, `rgba(255,255,255,${.95 * a})`); g.addColorStop(1, `rgba(${GOLDW},0)`);
    ctx.strokeStyle = g; ctx.lineWidth = h.w > 1.5 ? 6 : 4; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); for (let q = -1; q <= 1; q++) lglow(hz ? h.x + q * L * .5 : h.x, hz ? h.y : h.y + q * L * .5, 8 * (h.w > 1.5 ? 1.6 : 1), GOLD, .45 * a); });
  const I = t < until ? .12 + .45 * prog : 0; if (I > .01) BARS.forEach(b => { ctx.fillStyle = `rgba(${GOLD},${Math.min(.3, .4 * I)})`; ctx.fillRect(PF.bx, b.y(), PF.bw, b.h()); for (let q = 0; q <= 6; q++) lglow(PF.bx + PF.bw * q / 6, b.y() + b.h() / 2, b.h() * (1.2 + .9 * prog), GOLD, Math.min(.24, .26 * I)); ctx.strokeStyle = `rgba(${GOLDW},${Math.min(.95, .75 * I)})`; ctx.lineWidth = 1; ctx.strokeRect(PF.bx - .5, b.y() - .5, PF.bw + 1, b.h() + 1); }); }
const strikeJolt = (t, L, pumps) => { let x = pumps.reduce((a, [p, big]) => a + shake(t - p, 1.2 + 2.6 * big), 0), y = 0; L.forEach(s => { x += shake(t - s.ta, .3 * s.w, 80, 26); if (s.w > 1.5) { const [nx, ny] = { t: [0, -1], b: [0, 1], l: [-1, 0], r: [1, 0] }[s.side]; x -= nx * 4 * spring(t - s.ta, 30, 10); y -= ny * 4 * spring(t - s.ta, 30, 10); } }); return [x, y]; };
// the release (every scene): the bars flash full, a double shockwave, the boom, the ember finish
function release2(t, k) { at(k + '.rel', GR2, () => { tsnd('G.boom'); lp({ kind: 'flash', x: BXC[0], y: BXC[1], s: 420, life: .5, rgb: CL, a: .9 }); ringSparks(2.6); burst(BXC[0], BXC[1], 40, 380, GOLDW, 20); });
  const f = t >= GR2 ? Math.exp(-(t - GR2) * 4) : 0; if (f > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; BARS.forEach(b => { ctx.fillStyle = `rgba(255,255,255,${.7 * f})`; ctx.fillRect(PF.bx, b.y(), PF.bw, b.h()); }); ctx.restore(); }
  wash(GOLD, t >= GR2 ? .12 * Math.exp(-(t - GR2) * 6) : 0); ctx.save(); ctx.globalCompositeOperation = 'lighter'; emberFinish(t, GR2 + .25, k); ctx.restore(); }
// a source point's no-crossing target: the spot of the bars' outline facing it (rays from the bars' middle never cross)
function strikeTo(x, y, ta, fl, w = 1) { const [tx, ty, side] = edgeHit(x, y); return { x, y, tx, ty, side, ta, fl, w }; }

// ---------- siphon 1: Breath in. The bars blow out a cloud of sparks along rays, it hangs, then it is pulled back in ----------
function breathCloud(n) { const L = []; for (let i = 0; i < n; i++) { const a = rnd(0, 6.283), r = Math.sqrt(rnd(.25, 1)), hx = BXC[0] + Math.cos(a) * (150 + 230 * r), hy = BXC[1] + Math.sin(a) * (Math.sin(a) < 0 ? 30 + 30 * r : 70 + 190 * r), [ex, ey, side] = edgeHit(hx, hy); L.push({ a, hx, hy, ex, ey, side, d: Math.hypot(hx - BXC[0], (hy - BXC[1]) * 2.2), ph: rnd(0, 6.28), tw: rnd(.3, .9) }); } return L; }
// where a cloud spark is before its pull: blown out (0.05-0.5) along its ray, then hanging, drifting a little
function breathPos(t, c) { const u = eOut(clamp((t - .05) / .45)); return [c.ex + (c.hx - c.ex) * u + Math.sin(t * 1.3 + c.ph) * 3 * u, c.ey + (c.hy - c.ey) * u + Math.cos(t * 1.1 + c.ph) * 3 * u]; }
function breathOut(t, k) { at(k + '.blow', .05, () => { tsnd('GBr.blow'); lp({ kind: 'flash', x: BXC[0], y: BXC[1], s: 200, life: .35, rgb: CL, a: .9 }); ringSparks(1.2); }); at(k + '.hang', .55, () => tsnd('GBr.hang'));
  const f = t >= .05 ? Math.exp(-(t - .05) * 5) : 0; if (f > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; BARS.forEach(b => { ctx.fillStyle = `rgba(255,240,200,${.7 * f})`; ctx.fillRect(PF.bx, b.y(), PF.bw, b.h()); }); ctx.restore(); }
  ctx.save(); noPortrait(); ctx.globalCompositeOperation = 'lighter'; ringPump(t, .05, .9); ctx.restore(); }
function drawHang(t, c, until) { if (t >= until || t < .05) return; const [x, y] = breathPos(t, c), u = clamp((t - .05) / .45), a = u < 1 ? 1 : .55 + .45 * Math.sin(t * 4 + c.ph * 3);
  if (u < 1) { const [px, py] = breathPos(t - .04, c); lstreak(px, py, x, y, 4, 1, GOLD); } lglow(x, y, 7 + 4 * c.tw, GOLD, .3 * a); lspark(x, y, 1.9 + 1.4 * c.tw, a, "255,232,190"); }

// ---------- siphon 2: from the screen. Light peels off the screen edges in streams that end as strikes on the bars ----------
function edgePt(q, n) { const R = [6, 6, VW - 12, VH - 82]; return rimPt(R, 2 * (R[2] + R[3]) * (q + .5) / n); }
function screenStreams(n) { const S2 = []; for (let q = 0; q < n; q++) { const [x, y] = edgePt(q, n); if (x > PF.x - 10 && x < PF.x + PF.w + 30 && y < 60) continue; S2.push([x, y]); } return S2; }
function edgeGlow(t, drain) { const a = clamp(t / .3) * (1 - drain); if (a <= .01) return; ctx.save(); ctx.globalCompositeOperation = 'lighter';
  [[0, 0, VW, 26, 0, 1], [0, VH - 66, VW, 26, 0, -1], [0, 0, 26, VH - 40, 1, 0], [VW - 26, 0, 26, VH - 40, -1, 0]].forEach(([x, y, w, h, dx, dy]) => { const g = ctx.createLinearGradient(dx > 0 ? x : dx < 0 ? x + w : 0, dy > 0 ? y : dy < 0 ? y + h : 0, dx > 0 ? x + w : dx < 0 ? x : 0, dy > 0 ? y + h : dy < 0 ? y : 0); g.addColorStop(0, `rgba(255,205,110,${.4 * a})`); g.addColorStop(1, 'rgba(255,205,110,0)'); ctx.fillStyle = g; ctx.fillRect(x, y, w, h); });
  ctx.restore(); }
function streamThreads(t, L, ST) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ST.forEach((src, q) => { const mine = L.filter(s => s.src === q); if (!mine.length) return; const t0 = Math.min(...mine.map(s => s.ta - s.fl)), t1 = Math.max(...mine.map(s => s.ta)); const a = clamp((t - t0 + .15) / .15) * (1 - clamp((t - t1) / .25)); if (a <= 0) return;
    const [tx, ty] = edgeHit(src[0], src[1]); ctx.strokeStyle = `rgba(255,211,106,${.18 * a})`; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(src[0], src[1]); ctx.lineTo(tx, ty); ctx.stroke(); ctx.strokeStyle = `rgba(255,236,190,${.35 * a})`; ctx.lineWidth = 1; ctx.stroke(); lglow(src[0], src[1], 18, GOLD, .5 * a); }); ctx.restore(); }

// ---------- the Character card, polished: heat counts from 0, burned-in borders, a forged crest, weight and a shine ----------
const C2 = { x: 316, y: 112, w: 430, h: 316 }, C2T = { drop: GR2 + .12, slot: GR2 + .7, hp: GR2 + .95, mp: GR2 + 1.15, tile: r => GR2 + 1.45 + r * .34, tal: GR2 + 3.75, shine: GR2 + 4.25, out: GR2 + 4.75 };
const forgeCol = h => { const st = [[0, [70, 66, 62]], [.35, [210, 60, 24]], [.65, [255, 150, 50]], [1, [255, 250, 235]]]; h = clamp(h); let k = 0; while (k < 2 && h > st[k + 1][0]) k++; const [h0, a] = st[k], [h1, b] = st[k + 1], u = (h - h0) / (h1 - h0); return a.map((q, j) => Math.round(q + (b[j] - q) * u)); };
// a number that counts up from 0, grinding: hot orange while it climbs (shaking, spitting embers), a clink, then it cools to white
function heatNum(t, k, id, T0, d, v1, x, y, px, align = 'left', o = {}) { if (t < T0) return 0; const u = clamp((t - T0) / d), v = Math.round(v1 * (1 - Math.pow(1 - u, 2.4))), land = T0 + d, h = t < land ? 1 : Math.exp(-(t - land) * 3.5);
  for (let q = 0; q < Math.floor(d / .09); q++) if (q % 2 === 0) at(k + '.gr' + id + q, T0 + q * .09, () => tsnd('GN.grind', q + (o.n || 0)));
  at(k + '.hn' + id, land, () => { tsnd('GN.clink', o.n || 0); lp({ kind: 'flash', x: x + (align === 'right' ? -10 : align === 'center' ? 0 : 10), y: y - px * .35, s: 40, life: .25, rgb: '255,200,120', a: .8 }); });
  const s = fmt(v), font = `800 ${px}px ${F}`, w = tw(s, font), cx = align === 'right' ? x - w / 2 : align === 'center' ? x : x + w / 2, jx = t < land ? rnd(-.8, .8) : 0, jy = t < land ? rnd(-.8, .8) : 0, sc = t >= land ? 1 + .35 * Math.exp(-(t - land) * 12) : 1;
  const c = forgeCol(.65 + .35 * (1 - h)), col = h > .02 ? `rgb(${c.map((q, j) => Math.round(q + ((o.final || [255, 255, 255])[j] - q) * (1 - h))).join(',')})` : `rgb(${(o.final || [255, 255, 255]).join(',')})`;
  if (h > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(cx, y - px * .35, w * .8 + 8, '255,130,40', .45 * h); ctx.restore(); if (t < land && S.dt > 0 && Math.random() < .45) lp({ kind: 'ember', x: cx + rnd(-w / 2, w / 2), y: y - px * .8, vx: rnd(-20, 20), vy: -rnd(40, 90), drag: 2, life: rnd(.3, .5), s: rnd(1.4, 2.4), rgb: '255,150,60' }); }
  ctx.save(); ctx.translate(cx + jx, y + jy); ctx.scale(sc, sc); txt(s, 0, 0, font, col, 'center'); ctx.restore(); return w; }
// a tile's border burns in like a fuse: a spark runs round the outline, a hot line behind it that cools to the hairline
function fuseBorder(t, k, id, x, y, w, h, T0, d, base) { const L = 2 * (w + h), u = clamp((t - T0) / d); if (t < T0) { ctx.strokeStyle = 'rgba(255,255,255,.05)'; ctx.lineWidth = 1; ctx.beginPath(); ctx.roundRect(x, y, w, h, 6); ctx.stroke(); return; }
  at(k + '.fz' + id, T0, () => tsnd('GN.fuse', id)); const cool = t >= T0 + d ? clamp((t - T0 - d) / .6) : 0;
  ctx.save(); ctx.beginPath(); for (let m = 0; m <= 48; m++) { const [px, py] = rimPt([x, y, w, h], L * u * m / 48); m ? ctx.lineTo(px, py) : ctx.moveTo(px, py); }
  const c = forgeCol(.7 * (1 - cool)); ctx.strokeStyle = cool >= 1 ? base : `rgba(${c.map((q, j) => Math.round(q + ([255, 211, 106][j] - q) * cool)).join(',')},${.95 - .5 * cool})`; ctx.lineWidth = 1.6 - .5 * cool; ctx.stroke();
  if (cool >= 1) { ctx.strokeStyle = base; ctx.lineWidth = 1; ctx.beginPath(); ctx.roundRect(x, y, w, h, 6); ctx.stroke(); }
  if (u < 1) { const [px, py] = rimPt([x, y, w, h], L * u); ctx.globalCompositeOperation = 'lighter'; lspark(px, py, 3, 1, '255,190,110'); if (S.dt > 0 && Math.random() < .6) lp({ x: px, y: py, vx: rnd(-50, 50), vy: rnd(-60, 10), g: 200, drag: 2, life: .25, s: 1.4, rgb: '255,170,80' }); }
  ctx.restore(); }
function drawCard2(t, k) { const C = C2, T = C2T; if (t < T.drop - .25) return;
  // it drops in with weight: falls, lands with a small bounce and a puff of light along its bottom edge
  const du = clamp((t - T.drop + .25) / .25), dy = t < T.drop ? -60 * (1 - eIn(du)) : 5 * spring(t - T.drop, 26, 8), da = t < T.drop ? du : 1;
  at(k + '.drop', T.drop, () => { tsnd('GN.drop'); for (let q = 0; q < 24; q++) lp({ x: C.x + rnd(10, C.w - 10), y: C.y + C.h, vx: rnd(-60, 60), vy: -rnd(10, 60), drag: 3, life: rnd(.3, .5), s: 1.8, rgb: GOLDW }); lp({ kind: 'flash', x: C.x + C.w / 2, y: C.y + C.h, s: 180, life: .3, rgb: CL, a: .5 }); });
  const pa = suckXf(t, k, 9, T.out + 1.0, C.x + C.w / 2, C.y + C.h / 2); if (pa === false) return; ctx.save(); ctx.globalAlpha *= (pa !== 1 ? pa : 1) * da; ctx.translate(0, dy);
  gPanel(C.x, C.y, C.w, C.h);
  // the crest: cold iron until the 20 slots in, then it heats white and cools to gold, spitting sparks
  { const cx = C.x + 46, cy = C.y + 46, sl = t - T.slot, a = suckXf(t, k, 8, T.out + .85, cx + 100, cy); if (a !== false) { const heat = sl < 0 ? 0 : sl < .3 ? sl / .3 : 1, cool = sl < .3 ? 0 : clamp((sl - .3) / 1.1), fc = forgeCol(heat), col = `rgb(${fc.map((q, j) => Math.round(q + ([255, 211, 106][j] - q) * cool)).join(',')})`;
      if (sl >= 0 && sl < 1.2 && S.dt > 0 && Math.random() < .5 * (1 - cool)) { const an = rnd(0, 6.28); lp({ x: cx + Math.cos(an) * 31, y: cy + Math.sin(an) * 31, vx: Math.cos(an) * rnd(60, 160), vy: Math.sin(an) * rnd(60, 160) - 40, g: 300, drag: 1.5, life: rnd(.25, .45), s: 1.6, rgb: '255,170,80' }); }
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(cx, cy, 50, sl >= 0 ? '255,170,70' : GOLD, sl >= 0 ? .2 + .6 * (1 - cool) * heat + .15 * Math.max(0, Math.sin(sl * 3)) * cool : .06); ctx.restore();
      ctx.fillStyle = 'rgba(16,12,6,.95)'; ctx.beginPath(); ctx.arc(cx, cy, 30, 0, 7); ctx.fill(); ctx.strokeStyle = col; ctx.lineWidth = 2.4; ctx.stroke(); ctx.globalAlpha *= .45; ctx.lineWidth = 1; ctx.beginPath(); ctx.arc(cx, cy, 25, 0, 7); ctx.stroke(); ctx.globalAlpha /= .45;
      for (let q = 0; q < 12; q++) { const an = q * .5236; ctx.fillStyle = col; ctx.fillRect(cx + Math.cos(an) * 34 - 1, cy + Math.sin(an) * 34 - 1, 2, 2); }
      if (sl >= 0) { const s = 1 + .5 * Math.exp(-sl * 9); ctx.save(); ctx.translate(cx, cy + 10); ctx.scale(s, s); txt('20', 0, 0, `700 28px ${SERIF}`, cool < 1 ? col : '#ffd36a', 'center'); ctx.restore(); } else txt('19', cx, cy + 10, `700 24px ${SERIF}`, 'rgba(160,150,140,.35)', 'center');
      const tu = clamp((sl - .05) / .35); if (tu > 0) { ctx.save(); ctx.beginPath(); ctx.rect(cx + 44, cy - 40, 340 * eOut(tu), 70); ctx.clip(); txt('Level 20', cx + 48, cy + 4, `700 34px ${SERIF}`, '#ffd36a', 'left', 1, '2px'); txt('Hero  ·  a new tier of power', cx + 50, cy + 26, `500 13px ${F}`, '#a89f8c'); ctx.restore(); }
      hair(C.x + 14, C.y + 90, C.w - 28, .6); if (a !== 1) ctx.restore(); } }
  // gauges: the bar heats in, the number grinds up from 0, the gain arrives from your bars
  [[0, T.hp, C.y + 112], [1, T.mp, C.y + 138]].forEach(([i, T0, y]) => { const a = suckXf(t, k, 6 + i, T.out + .6 + i * .08, C.x + C.w / 2, y); if (a === false) return; const max = i ? MP : HP, fu = eOut(clamp((t - T0 + .05) / .55)), lit = t >= T0 + .6 ? Math.exp(-(t - T0 - .6) * 2.5) : 0;
    txt(i ? 'Mana' : 'Health', C.x + 18, y + 10, `600 14px ${F}`, '#efe4c8'); gGauge(C.x + 84, y, 230, 12, max[0] / max[1] * fu, t >= T0 + .6 ? 1 : max[0] / max[1] * fu, i ? ['#4a8cff', '#1a46b0'] : ['#36d24a', '#0f7a22'], GL[i][3], lit);
    if (fu > 0 && fu < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lspark(C.x + 84 + 230 * max[0] / max[1] * fu, y + 6, 3, 1, '255,200,120'); ctx.restore(); }
    heatNum(t, k, 'g' + i, T0, .6, max[1], C.x + C.w - 18, y + 11, 15, 'right', { n: i });
    if (t >= T0 + .6) { const s = 1 + .6 * Math.exp(-(t - T0 - .6) * 10); ctx.save(); ctx.translate(C.x + 322, y + 11); ctx.scale(s, s); txt(`+${GL[i][1]}`, 0, 0, `800 15px ${F}`, GL[i][2], 'left'); ctx.restore(); }
    if (a !== 1) ctx.restore(); });
  hair(C.x + 14, C.y + 150, C.w - 28, .35);
  // tiles: the border burns in, the new value grinds up from 0, then the gain pill; the biggest gets the gold edge
  for (let r = 0; r < 5; r++) { const i = r + 2, [x, y] = CBTILE(r), T0 = T.tile(r), big = i === BIGG, w = 194, h = 42, cT = T0 + .24, land = cT + .5; const a = suckXf(t, k, r + 1, T.out + .1 + (4 - r) * .1, x + w / 2, y + h / 2); if (a === false) continue;
    if (t >= cT) { ctx.fillStyle = 'rgba(255,255,255,.04)'; ctx.beginPath(); ctx.roundRect(x, y, w, h, 6); ctx.fill(); }
    fuseBorder(t, k, r, x, y, w, h, T0, .24, big && t >= land ? 'rgba(255,211,106,.9)' : 'rgba(255,211,106,.3)'); if (big && t >= land) { ctx.strokeStyle = 'rgba(255,211,106,.9)'; ctx.lineWidth = 1.6; ctx.beginPath(); ctx.roundRect(x, y, w, h, 6); ctx.stroke(); }
    const [nm, d, , , v] = GL[i]; txt(nm, x + 12, y + 26, `600 15px ${F}`, t >= T0 ? '#efe4c8' : '#5d574c');
    if (t >= cT) { txt(String(v - d), x + 112, y + 26, `600 13px ${F}`, '#8a826f', 'right'); txt('›', x + 120, y + 26, `700 14px ${F}`, '#8a826f', 'center'); }
    heatNum(t, k, 't' + r, cT, .5, v, x + 128, y + 27, 18, 'left', { n: r + 2 });
    if (t >= land) { const pw = 34, ps = 1 + .5 * Math.exp(-(t - land) * 10); ctx.save(); ctx.translate(x + w - 8 - pw / 2, y + 21); ctx.scale(ps, ps); ctx.fillStyle = big ? 'rgba(255,211,106,.22)' : 'rgba(30,255,0,.13)'; ctx.beginPath(); ctx.roundRect(-pw / 2, -10, pw, 20, 10); ctx.fill(); txt(`+${d}`, 0, 5, `800 14px ${F}`, big ? '#ffe08a' : '#1eff00', 'center'); ctx.restore();
      if (big) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(x + w - 25, y + 21, 40, GOLD, .25 + .1 * Math.sin(t * 4) + .5 * Math.exp(-(t - land) * 3)); ctx.restore(); } }
    if (big) at(k + '.bg', land, () => { tsnd('GB.big'); lp({ kind: 'flash', x: x + w / 2, y: y + h / 2, s: 170, life: .35, rgb: '255,211,106', a: .7 }); burst(x + w - 25, y + 21, 18, 200); });
    if (a !== 1) ctx.restore(); }
  // the talent medallion stamps in (heated, cools to gold)
  { const cx = C.x + 254, cy = C.y + 279, T0 = T.tal, a = suckXf(t, k, 0, T.out, cx + 70, cy); if (a !== false && t >= T0 - .14) { const u = clamp((t - T0 + .14) / .14), s = t < T0 ? 2.2 - 1.2 * eIn(u) : 1 + .12 * spring(t - T0, 30, 9), heat = t < T0 ? 1 : Math.exp(-(t - T0) * 2.2);
      at(k + '.md', T0, () => { tsnd('GB.medal'); lp({ kind: 'flash', x: cx, y: cy, s: 220, life: .4, rgb: '255,211,106', a: .85 }); burst(cx, cy, 26, 260); });
      ctx.save(); ctx.globalAlpha *= t < T0 ? u : 1; ctx.translate(cx, cy); ctx.scale(s, s); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, 0, 50, heat > .3 ? '255,150,60' : GOLD, .3 + .5 * heat); ctx.restore();
      const hc = forgeCol(.65 + .35 * heat), mg = ctx.createRadialGradient(-6, -8, 2, 0, 0, 22); mg.addColorStop(0, heat > .05 ? `rgb(${hc.join(',')})` : '#fff0b8'); mg.addColorStop(.5, '#e0a83a'); mg.addColorStop(1, '#7a5210'); ctx.fillStyle = mg; ctx.beginPath(); ctx.arc(0, 0, 21, 0, 7); ctx.fill(); ctx.strokeStyle = 'rgba(255,240,200,.9)'; ctx.lineWidth = 1.5; ctx.stroke();
      txt('+1', 0, 6, `800 17px ${F}`, '#2a1a04', 'center'); ctx.restore(); if (t >= T0) { txt('Talent point', cx + 34, cy + 6, `700 20px ${F}`, '#ffd36a'); txt('ready to spend', cx + 36, cy + 24, `500 12px ${F}`, '#a89f8c'); } }
    if (a !== false && a !== 1) ctx.restore(); }
  // one slow glint across the card when everything has counted
  { const u = (t - T.shine) / .9; if (u > 0 && u < 1) { at(k + '.sh', T.shine, () => tsnd('GN.shine')); ctx.save(); ctx.beginPath(); ctx.roundRect(C.x, C.y, C.w, C.h, 9); ctx.clip(); ctx.globalCompositeOperation = 'lighter'; const x = C.x - 200 + (C.w + 400) * eInOut(u), g = ctx.createLinearGradient(x - 70, C.y, x + 70, C.y + 60); g.addColorStop(0, 'rgba(255,240,200,0)'); g.addColorStop(.5, 'rgba(255,240,200,.16)'); g.addColorStop(1, 'rgba(255,240,200,0)'); ctx.fillStyle = g; ctx.fillRect(C.x, C.y, C.w, C.h); ctx.restore(); } }
  ctx.restore(); if (pa !== 1) ctx.restore(); }

// ---------- the Growth bars, polished: gold stat bars, charged fills, molten gain blocks, a pulse back along the bar ----------
const G2 = GYP, G2T = { open: GR2 + .1, pip: GR2 + .45, fill: r => GR2 + .45 + r * .09, blk: r => GR2 + 1.1 + r * .3, tal: GR2 + 3.2, out: GR2 + 4.5 };
const G2COL = i => i === 0 ? ['#36d24a', '#0f7a22', '54,210,74'] : i === 1 ? ['#4a8cff', '#1a46b0', '74,140,255'] : ['#ffd84a', '#a87a0a', '255,216,74'];
const G2OLD = i => i === 0 ? 190 : i === 1 ? 172 : 70 + 1.6 * (GL[i][4] - GL[i][1]), G2ADD = i => i < 2 ? 28 : 16 + 12 * GL[i][1];
function drawGrowth2(t, k) { const P = G2, T = G2T; if (t < T.open) return; const op = eOut(clamp((t - T.open) / .3)), bigT = T.blk(BIGG), PJ = [shake(t - bigT, 4, 60, 12), 3 * spring(t - bigT, 30, 9)];
  const pa = suckXf(t, k, 10, T.out + 1.1, P.x + P.w / 2, P.y + P.h / 2); if (pa === false) return; ctx.save(); if (pa !== 1) ctx.globalAlpha = pa; ctx.translate(PJ[0], PJ[1]);
  ctx.save(); ctx.translate(P.x, P.y); ctx.scale(1, op); gPanel(0, 0, P.w, P.h); ctx.restore(); if (op < 1) { ctx.restore(); if (pa !== 1) ctx.restore(); return; }
  { const a = suckXf(t, k, 9, T.out + .95, P.x + P.w / 2, P.y + 40); if (a !== false) { txt('LEVEL', P.x + 18, P.y + 32, `700 13px ${F}`, '#a89f8c', 'left', 1, '2px');
      for (let q = 0; q < 20; q++) { const x = P.x + 18 + q * 17, y = P.y + 44, lt = t >= T.open + .1 + q * .012, on = q < 19 ? lt : t >= T.pip; ctx.fillStyle = on ? (q === 19 ? '#ffe08a' : 'rgba(255,211,106,.8)') : 'rgba(255,255,255,.07)'; ctx.fillRect(x, y, 13, 14); if (q === 19 && t >= T.pip) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(x + 6, y + 7, 26, GOLD, .3 + .6 * Math.exp(-(t - T.pip) * 3)); ctx.restore(); } }
      const s = t >= T.pip ? 1 + .6 * Math.exp(-(t - T.pip) * 9) : 1; ctx.save(); ctx.translate(P.x + P.w - 22, P.y + 62); ctx.scale(s, s); txt(t >= T.pip ? '20' : '19', 0, 0, `700 50px ${SERIF}`, t >= T.pip ? '#ffd36a' : 'rgba(255,211,106,.45)', 'right'); ctx.restore();
      hair(P.x + 14, P.y + 72, P.w - 28, .5); if (a !== 1) ctx.restore(); } }
  for (let r = 0; r < 8; r++) { const i = r, y = GYROW(r), Tf = T.fill(r), T0 = r < 7 ? T.blk(r) : T.tal, big = i === BIGG, tx = P.x + 112; const a = suckXf(t, k, r + 1, T.out + (7 - r) * .1, P.x + P.w / 2, y); if (a === false) continue;
    const shiv = [r - 1, r + 1].reduce((s, n) => s + (n >= 0 && n < 7 ? shake(t - T.blk(n), 1.2, 70, 16) : 0), 0); ctx.save(); ctx.translate(0, shiv);
    if (big && t >= T0) { const br = .65 + .35 * Math.sin((t - T0) * 4); hair(P.x + 12, y - 13, P.w - 24, .7 * br); hair(P.x + 12, y + 17, P.w - 24, .7 * br); }
    txt(r < 7 ? GL[i][0] : 'Talents', P.x + 18, y + 7, `600 15px ${F}`, r === 7 ? '#ffe9a8' : '#efe4c8');
    if (r < 7) { const [c0, c1, rgb] = G2COL(i), old = G2OLD(i), add = G2ADD(i), fu = clamp((t - Tf) / .35), fe = 1 - Math.pow(1 - fu, 2.2), on = t >= T0;
      at(k + '.cf' + r, Tf, () => tsnd('GG.fill', r));
      ctx.fillStyle = '#000'; ctx.fillRect(tx - 1, y - 6, 252, 14); ctx.fillStyle = '#121212'; ctx.fillRect(tx, y - 5, 250, 12);
      const g = ctx.createLinearGradient(0, y - 5, 0, y + 7); g.addColorStop(0, c0); g.addColorStop(1, c1); ctx.fillStyle = g; ctx.fillRect(tx, y - 5, old * fe, 12);
      // the charged front: white-hot, spitting sparks while it runs
      if (fu > 0 && fu < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const fx = tx + old * fe; ctx.fillStyle = 'rgba(255,255,255,.9)'; ctx.fillRect(fx - 3, y - 6, 3, 14); lglow(fx, y + 1, 16, rgb, .8); if (S.dt > 0 && Math.random() < .7) lp({ x: fx, y: y + rnd(-4, 6), vx: rnd(-40, 80), vy: rnd(-120, -20), g: 400, drag: 1.5, life: rnd(.2, .35), s: 1.5, rgb: GOLDW }); ctx.restore(); }
      // the molten gain: a hot block lands on the end, glows white-orange, cools down to the bar's colour, embers rising off it
      if (on) { const age = t - T0, kick = 6 * spring(age, 34, 10), heat = Math.exp(-age * 1.3), hc = forgeCol(.6 + .4 * heat), cc = c0.match(/\w\w/g).map(h => Math.round(parseInt(h, 16) * .6 + 255 * .4));
        ctx.fillStyle = `rgb(${hc.map((q, j) => Math.round(q * heat + cc[j] * (1 - heat))).join(',')})`; ctx.fillRect(tx + old, y - 5, add + kick, 12);
        ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(tx + old + add / 2, y + 1, add * .6 + 14, '255,150,60', .5 * heat); if (S.dt > 0 && Math.random() < 1.6 * heat * S.dt * 30) lp({ kind: 'ember', x: tx + old + rnd(0, add), y: y - 5, vx: rnd(-10, 10), vy: -rnd(30, 70), drag: 1.8, life: rnd(.4, .7), s: rnd(1.6, 2.6), rgb: '255,150,60' });
          // the pulse back along the bar to its label
          const pu = age / .3; if (pu < 1) { const px = tx + old + add - (old + add) * eOut(pu); ctx.fillStyle = `rgba(255,255,255,${.8 * (1 - pu)})`; ctx.fillRect(px - 4, y - 5, 8, 12); lglow(px, y + 1, 14, rgb, .8 * (1 - pu)); } ctx.restore();
        txt(`+${GL[i][1]}`, P.x + P.w - 18, y + 7, `800 16px ${F}`, big ? '#ffe08a' : i < 2 ? GL[i][2] : '#ffe066', 'right'); }
      at(k + '.bl' + r, T0, () => { tsnd('GG.molten', r); lp({ kind: 'flash', x: tx + old, y: y + 1, s: big ? 140 : 80, life: .3, rgb: '255,180,90', a: .85 }); for (let m = 0; m < (big ? 20 : 10); m++) lp({ x: tx + old + add / 2, y: y - 4, vx: rnd(-120, 120), vy: -rnd(60, 200), g: 600, drag: 1, life: rnd(.3, .5), s: 1.8, rgb: '255,190,100' }); });
      const v = r < 2 ? (t < T0 ? cnt(0, i ? MP[0] : HP[0], Tf, t, .35) : cnt(i ? MP[0] : HP[0], i ? MP[1] : HP[1], T0, t)) : (t < T0 ? cnt(0, GL[i][4] - GL[i][1], Tf, t, .35) : cnt(GL[i][4] - GL[i][1], GL[i][4], T0, t, .2)), s = t >= T0 ? 1 + .45 * Math.exp(-(t - T0) * 10) : 1;
      if (t >= Tf) { ctx.save(); ctx.translate(tx + 260, y + 7); ctx.scale(s, s); txt(fmt(v), 0, 0, `700 16px ${F}`, t >= T0 && t < T0 + .5 ? '#ffe9c0' : '#fff', 'left'); ctx.restore(); } }
    else { const on = t >= T0; ctx.fillStyle = 'rgba(255,255,255,.07)'; ctx.fillRect(tx, y - 7, 30, 16); if (on) { const s = 1 + .4 * spring(t - T0, 30, 9), heat = Math.exp(-(t - T0) * 1.5), hc = forgeCol(.6 + .4 * heat); ctx.save(); ctx.translate(tx + 15, y + 1); ctx.scale(s, s); ctx.fillStyle = heat > .05 ? `rgb(${hc.map((q, j) => Math.round(q * heat + [255, 211, 106][j] * (1 - heat))).join(',')})` : '#ffd36a'; ctx.fillRect(-15, -8, 30, 16); ctx.restore(); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(tx + 15, y + 1, 50, GOLD, .25 + .5 * heat); ctx.restore(); txt('+1 Talent point', P.x + P.w - 18, y + 7, `800 17px ${F}`, '#ffd36a', 'right'); }
      at(k + '.tl', T0, () => { tsnd('GY.tal'); lp({ kind: 'flash', x: tx + 15, y: y + 1, s: 180, life: .4, rgb: '255,211,106', a: .85 }); burst(tx + 15, y + 1, 24, 240); }); }
    ctx.restore(); if (a !== 1) ctx.restore(); }
  ctx.restore(); if (pa !== 1) ctx.restore();
  // blocks in flight: fired out of your bars, a fixed-speed arc onto their bar's end
  for (let r = 0; r < 8; r++) { if (typeof NOFLY !== "undefined" && NOFLY) break; const T0 = r < 0 ? T.pip : r < 7 ? T.blk(r) : T.tal, d = .26; if (t < T0 - d || t >= T0) continue; at(k + '.fr' + r, T0 - d, () => tsnd('GY.fire', r + 1)); const u = (t - T0 + d) / d, e = eIn(u),
      tx2 = r < 0 ? P.x + 18 + 19 * 17 + 6 : r < 7 ? P.x + 112 + G2OLD(r) + G2ADD(r) / 2 : P.x + 127, ty2 = r < 0 ? P.y + 51 : GYROW(r) + 1, sx = PF.bx + PF.bw, sy = BYC, x = qb(e, sx, (sx + tx2) / 2, tx2), y = qb(e, sy, Math.min(sy, ty2) - 70, ty2), w = r < 0 ? 13 : r < 7 ? G2ADD(r) : 30;
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; const e0 = eIn(Math.max(0, u - .2)); lstreak(qb(e0, sx, (sx + tx2) / 2, tx2), qb(e0, sy, Math.min(sy, ty2) - 70, ty2), x, y, 10, 1, '255,170,80'); ctx.fillStyle = 'rgba(255,225,170,.95)'; ctx.fillRect(x - w / 2, y - 6, w, 12); lglow(x, y, 26, '255,160,70', .7); ctx.restore(); }
  at(k + '.pip', T.pip, () => { tsnd('GY.pip'); lp({ kind: 'flash', x: P.x + 18 + 19 * 17 + 6, y: P.y + 51, s: 140, life: .35, rgb: CL, a: .9 }); burst(P.x + 18 + 19 * 17 + 6, P.y + 51, 18, 220); }); }
// the sheet flows back into your bars at the end (no well): the bars flash as the last piece arrives
function flowBack(t, k, tEnd) { at(k + '.fb', tEnd, () => { tsnd('G.close'); lp({ kind: 'flash', x: BXC[0], y: BXC[1], s: 120, life: .3, rgb: CL, a: .7 }); }); const f = t >= tEnd ? Math.exp(-(t - tEnd) * 4) : 0; if (f > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; BARS.forEach(b => { ctx.fillStyle = `rgba(255,240,200,${.5 * f})`; ctx.fillRect(PF.bx, b.y(), PF.bw, b.h()); }); ctx.restore(); } }

// ---------- the four scenes ----------
const BRP = [[1.5, .7], [2.1, .95], [2.6, 1.2], [GR2, 1.8], [GR2 + .13, 1.4]];   // the every-level pumps, tenth-level size
function makeSiphon(key, name, desc, o) { const plan = () => { const P = o.plan(); P.L.sort((a, b) => a.ta - b.ta); return P; };
  return makeW(key, name, desc, { len: o.len, lvT: o.lvT, hpT: GR2 + .05,
    jolt(t) { const P = S['sp' + key]; if (!P) return [0, 0]; const [x, y] = strikeJolt(t, P.L, P.pumps); return [x + shake(t - GR2, 6, 55, 9) + (o.breath ? 3 * spring(t - .05, 30, 9) : 0), y + shake(t - GR2, 4, 45, 9)]; },
    under(t) { const P = S['sp' + key]; if (o.screen && P) { const arr = P.L.filter(s => t >= s.ta).length / P.L.length; edgeGlow(t, arr); } vign(.35 * clamp(t / .4) * (1 - clamp((t - GR2) / .4))); },
    over(t, k) { if (!S['sp' + key]) S['sp' + key] = plan(); const P = S['sp' + key], L = P.L, arr = L.filter(s => t >= s.ta).length;
      if (o.breath) breathOut(t, k); if (o.screen) { at(k + '.edge', .02, () => tsnd('GS.edge')); streamThreads(t, L, P.ST); }
      P.pumps.slice(0, -2).forEach(([p, big], q) => at(k + '.pm' + q, p, () => { tsnd('R.pump', big < .9 ? 0 : big < 1.3 ? 1 : 2); ringSparks(big); }));
      ctx.save(); ctx.globalCompositeOperation = 'lighter';
      if (P.cloud) P.cloud.forEach(c => drawHang(t, c, c.until));
      L.forEach(s => strikeFly(t, s)); L.forEach((s, i) => hitAt(k, s, i, o.hitSnd ? { snd: o.hitSnd } : {}));
      edgeLights(t, k, arr / L.length, GR2 + .2);
      ctx.save(); noPortrait(); P.pumps.forEach(([p, big]) => ringPump(t, p, big)); L.forEach(s => { if (s.w > 1.5) ringPump(t, s.ta, .5 + .1 * s.w); }); ctx.restore();
      ctx.restore();
      if (o.extra) o.extra(t, k, P);
      release2(t, k);
      // the 20 rises out of the bars on the release and flies to the sheet's level
      if (t >= GR2 && t < o.lvT) { const f1 = clamp((t - GR2) / (o.lvT - GR2)), e = eInOut(f1), [hx, hy] = o.lvTo, x = qb(e, BXC[0], (BXC[0] + hx) / 2, hx), y = qb(e, BXC[1], Math.min(BXC[1], hy) - 120, hy), sz = 24 + 70 * Math.sin(f1 * Math.PI) + (1 - f1) * 10;
        ctx.save(); ctx.translate(x, y); ctx.globalCompositeOperation = 'lighter'; lglow(0, -sz * .35, sz, GOLD, .4); ctx.globalCompositeOperation = 'source-over'; txt('20', 0, 0, `800 ${sz}px ${SERIF}`, '#ffd36a', 'center'); ctx.restore(); }
      o.sheet(t, k); flowBack(t, k, o.flowEnd); } }); }
const breathPlan = (n, heavy) => () => { const cloud = breathCloud(heavy ? 150 : n), L = [];
  if (!heavy) { cloud.sort((a, b) => b.d - a.d); cloud.forEach((c, i) => { const ta = 1.35 + 1.5 * Math.sqrt(i / (n - 1)), fl = .55 - .2 * i / n; c.until = ta - fl; const [x, y] = breathPos(ta - fl, c), s = strikeTo(x, y, ta, fl, 1); s.tx = c.ex; s.ty = c.ey; s.side = c.side; L.push(s); }); return { L, cloud, pumps: BRP }; }
  // heavy: the cloud gathers into ten clumps by direction, each one a heavy strike on a steady beat
  const N = 10; cloud.sort((a, b) => a.a - b.a); const groups = Array.from({ length: N }, (_, j) => cloud.slice(Math.floor(j * cloud.length / N), Math.floor((j + 1) * cloud.length / N))), order = [0, 5, 2, 7, 4, 9, 1, 6, 3, 8];
  order.forEach((j, q) => { const g = groups[j], ta = 1.25 + q * .17, fl = .42, cx = g.reduce((s, c) => s + c.hx, 0) / g.length, cy = g.reduce((s, c) => s + c.hy, 0) / g.length, s = strikeTo(cx, cy, ta, fl, 2.6); g.forEach(c => { c.until = ta - fl; c.grp = s; }); L.push(s); });
  return { L, cloud, pumps: [[GR2, 1.8], [GR2 + .13, 1.4]] }; };
// the heavy clumps carry their sparks: draw the group's sparks converging behind the bolt
function heavyTrails(t, k, P) { if (!P.cloud) return; ctx.save(); ctx.globalCompositeOperation = 'lighter'; P.cloud.forEach(c => { const s = c.grp; if (!s) return; const u = (t - (s.ta - s.fl)) / s.fl; if (u < 0 || u >= 1) return; const [x0, y0] = breathPos(s.ta - s.fl, c), e = eIn(u), x = x0 + (s.tx - x0) * e, y = y0 + (s.ty - y0) * e; lspark(x, y, 1.6, 1, '255,232,190'); }); ctx.restore(); }
const screenPlan = (mode) => () => { const ST = screenStreams(18), L = [];
  if (mode === 'recipe') { for (let i = 0; i < 80; i++) { const src = (i * 7) % ST.length, ta = .9 + 1.9 * Math.pow(i / 79, .8), s = strikeTo(ST[src][0], ST[src][1], ta, .7, 1); s.src = src; L.push(s); } return { L, ST, pumps: BRP }; }
  let tt = .8, gap = .24, i = 0; while (tt < 2.32) { const src = (i * 7) % ST.length, s = strikeTo(ST[src][0], ST[src][1], tt, .65, 1); s.src = src; L.push(s); tt += gap; gap = Math.max(.018, gap * .87); i++; }
  [[2.55, 3], [2.77, 11], [GR2, 15]].forEach(([ta, src]) => { const q = src % ST.length, s = strikeTo(ST[q][0], ST[q][1], ta, .42, 3); s.src = q; s.slam = 1; L.push(s); });
  return { L, ST, pumps: [[GR2, 1.8], [GR2 + .13, 1.4]] }; };
const OPT_SB = makeSiphon('B', 'B. Breath in + every-level hits → card', 'On the ding your bars flash and blow out a cloud of gold sparks in every direction; it slows and hangs around your frame, glinting, in near silence. Then the pull starts like gravity, the outer sparks first: they fly back in along the way they left, faster and faster, and strike the edges of your bars exactly like the every-level moment (a flash, a lit piece of edge, sparks bouncing back, a tink), but eighty of them, with four shockwave pumps on the way, the bars swelling gold. The release: the bars flash full, a double shockwave, the ember finish. The 20 rises out of the bars and flies to a card that drops in with weight beside your frame: its crest heats from cold iron to white and cools to gold as the 20 lands; every number grinds up from 0, hot orange and spitting embers, landing with a clink and cooling to white; each stat tile’s border burns in like a fuse before its number climbs; the talent medallion stamps in hot. A slow glint crosses the card, and at the end it flows back into your bars.', {
  len: 9.7, breath: 1, plan: breathPlan(80), lvT: C2T.slot, lvTo: [C2.x + 46, C2.y + 56], sheet: drawCard2, flowEnd: C2T.out + 1.3 });
const OPT_SC = makeSiphon('C', 'C. Breath in + heavy strikes → growth bars', 'On the ding your bars blow out a big cloud of sparks that hangs around your frame. Then it is pulled back in as ten heavy clumps on a steady beat: each clump gathers its part of the cloud and strikes the bars’ edge as one big bolt, with a big flash, sparks bouncing far, a shockwave ring off the bars, the frame kicked away from the hit and a deep layered hit. The release: a double shockwave and the ember finish. A panel opens with twenty level pips; the 20 rises out of the bars into the last pip. Every bar charges up from empty with a white-hot front spitting sparks, its number counting up; then each gain is fired out of your bars as a hot block that lands on the bar’s end like molten gold: it glows white-orange, embers rising off it, and cools to the bar’s colour while a pulse runs back along the bar and the rows next to it shiver (the biggest gain jolts the whole panel). Stats are gold now, health and mana keep their colours. At the end the panel flows back into your bars.', {
  len: 9.4, breath: 1, plan: breathPlan(0, 1), lvT: G2T.pip, lvTo: [G2.x + 18 + 19 * 17 + 6, G2.y + 51], sheet: drawGrowth2, flowEnd: G2T.out + 1.4, extra: heavyTrails, hitSnd: (i, s) => tsnd('GH.hit', i) });
const OPT_SD = makeSiphon('D', 'D. Siphon from the screen + crescendo → card', 'On the ding the edges of the screen glow gold, and thin streams of light peel off them toward your frame. Their pieces strike the edges of your bars like the every-level coins, a few spaced hits at first, then faster and faster like a drumroll until it is a solid flood, the tinks climbing in pitch, the bars glowing hotter and the screen edges draining dark. It stops dead; then three heavy bolts slam in on a beat (big flash, shockwave, the frame kicked, a deep hit each), the third the release with the double shockwave and the ember finish. The 20 rises out of the bars and flies to the card that drops in beside your frame: the forged crest heats and cools, every number grinds up from 0 hot and spitting embers, tile borders burn in like fuses, the talent medallion stamps in, a slow glint, and at the end it flows back into your bars.', {
  len: 9.7, screen: 1, plan: screenPlan('crescendo'), lvT: C2T.slot, lvTo: [C2.x + 46, C2.y + 56], sheet: drawCard2, flowEnd: C2T.out + 1.3, hitSnd: (i, s) => s.slam ? tsnd('GC.slam', [2.55, 2.77, GR2].indexOf(s.ta)) : tsnd('GC.tick', i) });
const OPT_SE = makeSiphon('E', 'E. Siphon from the screen + every-level hits → growth bars', 'On the ding the screen edges glow gold and eighty pieces of light stream in from them toward your frame along straight threads, striking the edges of your bars exactly like the every-level moment, but more of them, with four shockwave pumps on the way, the edges draining dark as the bars swell gold. The release: the double shockwave and the ember finish. The growth panel opens, the 20 rises out of the bars into the last level pip, every bar charges up from empty with a white-hot front, and each gain lands on its bar’s end as a molten gold block that cools while a pulse runs back along the bar. At the end the panel flows back into your bars.', {
  len: 9.4, screen: 1, plan: screenPlan('recipe'), lvT: G2T.pip, lvTo: [G2.x + 18 + 19 * 17 + 6, G2.y + 51], sheet: drawGrowth2, flowEnd: G2T.out + 1.4 });

const OPTS = { A: OPT_A, B: OPT_SB, C: OPT_SC, D: OPT_SD, E: OPT_SE };
const TPS = Object.assign({}, T6S, T10S, T11S);
