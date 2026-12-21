
// ---------- tenth level, high-impact round (2026-12-20): few big hits, effects across the whole screen, the frame stays
// put. Every bar hit: the contact frame holds (HS: white flash, the screen lit), then it breaks loose (burst, shockwave
// pump, the struck side lit end to end, the bars' fill steps up, the frame shoved away). Page 1: Light tide, Three beams,
// Wellspring bigger, Bank shot; page 2 (t10j.js): Chain eruption, Burst rays, Pulse cannon, Crossfire. ----------
const HS = .07, NRM = { t: [0, -1], b: [0, 1], l: [-1, 0], r: [1, 0], c: [0, 0] }, WA2 = '150,210,255', WA2W = '225,242,255';
const T12S = {
  'GI.hit': [(k = 0, w = 1) => { const n = SCALE[(3 + k * 2) % 12]; tone(50 - (k % 3) * 4, .8, .95, 'sine', 0, .65); tone(100, .22, .35, 'triangle'); noise(.09, .32 * Math.min(1.4, w), 320, .8); tone(n, 1.0, .06, 'triangle', .01); tone(n * 2, .7, .022, 'sine', .03); }, .16],
  'GI.swell': [(k = 0) => { tone(98 + 14 * k, .45, .07, 'sine', 0, 1.9); tone(196 + 28 * k, .4, .02, 'triangle', .05, 1.9); }, .04],
  'GI.gather': [() => { tone(65, .6, .35, 'sine', 0, 1.4); [392, 494, 587].forEach((f, q) => tone(f, .55, .02, 'sine', .08 * q, 1.3)); }, .06],
  'GI.charge': [(k = 0) => { tone(220 + 30 * k, .25, .035, 'sine', 0, 2.6); }, .02],
  'GI.drive': [(k = 0) => { tone(58, .14, .45); tone(SCALE[6 + k % 6], .12, .03, 'triangle'); }, .08],
  'GI.splash': [(k = 0, w = 1) => { tone(56 - (k % 3) * 3, .7, .9, 'sine', 0, .6); noise(.1, .22 * Math.min(1.4, w), 650, .6); [0, 1, 2].forEach(q => tone(SCALE[(2 + k * 2 + q * 2) % 13], .18, .05, 'sine', .03 + .05 * q, 1.5)); }, .15],
  'GI.rise': [() => { tone(52, 1.4, .35); tone(104, 1.2, .06, 'triangle'); }, .06],
  'GI.wboom': [() => { tone(40, 1.4, 1.0, 'sine', 0, .6); noise(.2, .3, 600, .6); [523, 659, 784, 1047, 1319].forEach((f, q) => tone(f, 1.6, .05, 'sine', .04 * q, 1.2)); }, .2],
  'GI.bounce': [(k = 0) => { tone(68 - (k % 4) * 3, .45, .75, 'sine', 0, .7); noise(.05, .22, 500, .9); tone(SCALE[5 + k % 8], .5, .05, 'triangle'); }, .13],
  'GI.erupt': [(k = 0, w = 1) => { tone(44 + (k % 3) * 3, .9, Math.min(1, .55 + .25 * w), 'sine', 0, .6); noise(.12, .26, 380, .7); tone(SCALE[2 + k], .7, .04, 'triangle', .02); }, .16],
  'GI.orb': [(k = 0) => { tone(92, .3, .6, 'sine', 0, .5); tone(SCALE[8 + k % 5], .25, .035, 'sine', 0, .5); }, .1],
  'GI.hum': [() => { tone(80, .45, .35, 'sine', 0, 1.6); tone(160, .4, .05, 'triangle', 0, 1.6); }, .05],
};

// ---------- the heavy hit on the bars ----------
function heavyHits(t, k, H, o = {}) { const R = barsR(), rgb = o.rgb || GOLD, sp = o.spark || GOLDW;
  H.forEach((h, i) => {
    at(k + '.hh' + i, h.t, () => { tsnd(o.snd || 'GI.hit', i, h.w); lp({ kind: 'flash', x: h.x, y: h.y, s: 170 * h.w, life: .3, rgb: '255,255,255', a: .95 }); });
    at(k + '.hx' + i, h.t + HS, () => { const [nx, ny] = NRM[h.side];
      for (let q = 0; q < Math.round(12 * h.w); q++) { let vx, vy; if (h.side === 'c') { const a = rnd(0, 6.283), v = rnd(160, 420); vx = Math.cos(a) * v; vy = Math.sin(a) * v * .6; } else { vx = nx * rnd(140, 420) + rnd(-180, 180) * (nx ? .5 : 1); vy = ny * rnd(140, 420) + rnd(-180, 180) * (ny ? .5 : 1); }
        lp({ x: h.x + rnd(-6, 6), y: h.y + rnd(-3, 3), vx, vy, g: o.g || 0, drag: o.g ? .6 : 2.4, life: rnd(.4, .7), s: rnd(2.4, 3.8), rgb: q % 3 ? sp : '255,255,255' }); }
      ringSparks(.7 + .4 * h.w); lp({ kind: 'flash', x: h.x, y: h.y, s: 110 * h.w, life: .45, rgb, a: .8 }); if (o.after) o.after(h, i); }); });
  // the contact frame: the whole screen lit while it holds, then a fast fall-off
  let wsh = 0, n = 0; H.forEach(h => { const a = t - h.t; if (a >= 0) { n++; if (a < .45) wsh = Math.max(wsh, (a < HS ? .1 : .1 * Math.exp(-(a - HS) * 10)) * Math.min(1.4, h.w)); } }); wash(o.washRgb || "255,236,200", wsh * (o.washK ?? 1));
  ctx.save(); ctx.globalCompositeOperation = 'lighter';
  // the struck side lights end to end
  H.forEach(h => { const a = t - h.t; if (a < 0 || a > .8) return; const f = a < HS ? 1 : Math.exp(-(a - HS) * 5);
    if (h.side === 'c') { ctx.strokeStyle = `rgba(255,255,255,${f})`; ctx.lineWidth = 2 + 3 * h.w * f; ctx.strokeRect(R[0] - 1, R[1] - 1, R[2] + 2, R[3] + 2); lglow(h.x, h.y, 60 * h.w, rgb, .6 * f); return; }
    const hz = h.side === 't' || h.side === 'b', L = hz ? R[2] * .55 : R[3] * 1.6, x0 = hz ? h.x - L : h.x, y0 = hz ? h.y : h.y - L, x1 = hz ? h.x + L : h.x, y1 = hz ? h.y : h.y + L, g = ctx.createLinearGradient(x0, y0, x1, y1);
    g.addColorStop(0, `rgba(${rgb},0)`); g.addColorStop(.5, `rgba(255,255,255,${f})`); g.addColorStop(1, `rgba(${rgb},0)`); ctx.strokeStyle = g; ctx.lineWidth = 3 + 4 * h.w * f; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); lglow(h.x, h.y, 30 * h.w, rgb, .7 * f); });
  // the bars keep what has landed: a fill that steps up with each hit and pulses on it
  const prog = n / H.length, last = H[H.length - 1].t; if (n && t < last + .3) { const pulse = H.reduce((s, h) => s + (t >= h.t ? Math.exp(-(t - h.t) * 6) : 0), 0);
    BARS.forEach(b => { ctx.fillStyle = `rgba(${rgb},${Math.min(.5, .1 + .25 * prog + .3 * pulse)})`; ctx.fillRect(PF.bx, b.y(), PF.bw, b.h()); for (let q = 0; q <= 6; q++) lglow(PF.bx + PF.bw * q / 6, b.y() + b.h() / 2, b.h() * (1.3 + prog), rgb, Math.min(.3, .1 + .2 * prog)); ctx.strokeStyle = `rgba(255,255,255,${Math.min(.95, .3 + .5 * prog + .4 * pulse)})`; ctx.lineWidth = 1.2; ctx.strokeRect(PF.bx - .5, b.y() - .5, PF.bw + 1, b.h() + 1); }); }
  ctx.save(); noPortrait(); H.forEach(h => ringPump(t, h.t + HS, .8 + .35 * h.w)); ctx.restore();
  ctx.restore(); }
// the frame: a hard shake on contact, then shoved away from the side that was hit
const heavyJolt = (t, H) => H.reduce(([x, y], h) => { const [nx, ny] = NRM[h.side], p = spring(t - h.t - HS, 24, 7) * 7 * h.w; return [x + shake(t - h.t, 2.2 * h.w, 60, 10) - nx * p, y - ny * p * .6]; }, [0, 0]);
const hitAtEdge = (src, t, w) => { const [x, y, side] = edgeHit(src[0], src[1]); return { t, w, x, y, side }; };
// a gold or water bolt flying from a to b (speeding up), with a streak behind it
function bolt(x0, y0, x1, y1, u, r, rgb = GOLD, core = '255,255,255', ease = eIn) { if (u < 0 || u >= 1) return; const e = ease(u), e0 = ease(Math.max(0, u - .2)), x = x0 + (x1 - x0) * e, y = y0 + (y1 - y0) * e;
  ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(x0 + (x1 - x0) * e0, y0 + (y1 - y0) * e0, x, y, r * 1.2, 1, rgb); lglow(x, y, r * 3, rgb, .7); lspark(x, y, r * .6, 1, core); ctx.restore(); }

// the 20 rises out of the bars on the release and flies to the sheet; the sheet; it flows back into the bars
function makeBig(key, name, desc, o) { const HK = 'bh' + key, get = () => S[HK] || (S[HK] = o.hits());
  return makeW(key, name, desc, { len: o.len, lvT: o.lvT, hpT: GR2 + .05,
    jolt(t) { if (!S[HK]) return [0, 0]; const [x, y] = heavyJolt(t, S[HK]), [ex, ey] = o.jolt ? o.jolt(t) : [0, 0]; return [x + ex + shake(t - GR2, 6, 55, 9), y + ey + shake(t - GR2, 4, 45, 9)]; },
    under(t, k) { const H = get(); vign(.4 * clamp(t / .4) * (1 - clamp((t - GR2 - .3) / .5))); if (o.under) o.under(t, k, H); },
    over(t, k) { const H = get(); if (o.fx) o.fx(t, k, H); heavyHits(t, k, H, o.hit || {}); (o.release || release2)(t, k);
      if (t >= GR2 && t < o.lvT) { const f1 = clamp((t - GR2) / (o.lvT - GR2)), e = eInOut(f1), [hx, hy] = o.lvTo, x = qb(e, BXC[0], (BXC[0] + hx) / 2, hx), y = qb(e, BXC[1], Math.min(BXC[1], hy) - 120, hy), sz = 24 + 70 * Math.sin(f1 * Math.PI) + (1 - f1) * 10;
        ctx.save(); ctx.translate(x, y); ctx.globalCompositeOperation = 'lighter'; lglow(0, -sz * .35, sz, GOLD, .4); ctx.globalCompositeOperation = 'source-over'; txt('20', 0, 0, `800 ${sz}px ${SERIF}`, '#ffd36a', 'center'); ctx.restore(); }
      o.sheet(t, k); flowBack(t, k, o.flowEnd); } }); }
const SHEET = { card: { len: 9.7, lvT: C2T.slot, lvTo: [C2.x + 46, C2.y + 56], sheet: drawCard2, flowEnd: C2T.out + 1.3 }, growth: { len: 9.4, lvT: G2T.pip, lvTo: [G2.x + 18 + 19 * 17 + 6, G2.y + 51], sheet: drawGrowth2, flowEnd: G2T.out + 1.4 } };

// =============== Light tide: three walls of light sweep the screen and crash into the frame ===============
const TIDE = [[.85, 1.0, 330, .5], [1.6, 1.35, 500, .48], [GR2, 2.3, VH, .42]];   // hit, weight, wall height, flight
function tideWall(t, k, i, T, w, hgt, fl) { const R = barsR(), Xh = R[0] + R[2], X0 = VW + 60, t0 = T - fl; if (t < t0 || t > T + HS + .55) return; at(k + '.ts' + i, t0, () => tsnd('GI.swell', i));
  let x, a = 1; if (t < T) x = X0 + (Xh - X0) * eIn(clamp((t - t0) / fl)); else if (t < T + HS) x = Xh; else { const u = clamp((t - T - HS) / .55); x = Xh - (Xh + 220) * eOut(u); a = 1 - u; }
  const bw = 150 + 130 * w, n = 40, gb = ctx.createLinearGradient(x, 0, x + bw, 0), gf = ctx.createLinearGradient(x - 40, 0, x, 0);
  gb.addColorStop(0, `rgba(255,232,180,${Math.min(.5, .3 * w) * a})`); gb.addColorStop(1, 'rgba(255,211,106,0)'); gf.addColorStop(0, 'rgba(255,211,106,0)'); gf.addColorStop(1, `rgba(255,236,200,${.35 * a})`);
  ctx.save(); ctx.globalCompositeOperation = 'lighter'; for (let s = 0; s < n; s++) { const y0 = Math.round(hgt * s / n), hh = Math.round(hgt * (s + 1) / n) - y0; ctx.globalAlpha = s < n * .6 ? 1 : Math.pow((n - s) / (n * .4), 1.5); ctx.fillStyle = gb; ctx.fillRect(x, y0, bw, hh); ctx.fillStyle = gf; ctx.fillRect(x - 40, y0, 40, hh); ctx.fillStyle = `rgba(255,255,255,${.85 * a})`; ctx.fillRect(x - 1 - w, y0, 2 + 2 * w, hh); } ctx.restore(); }
const OPT_TIDE = makeBig('B', 'B. Light tide → card', 'On the ding the far right edge of the screen brightens, and a wall of gold light sweeps right-to-left across the screen and crashes into your frame: the contact holds for a split second (a white flash, the whole screen lit), then it breaks loose: light sprays up and down along the wall, a shockwave pump rings off the bars, the struck end lights up, the frame is shoved left and the bars step up a third. A second, taller wave crashes harder. Then the light pulls back to the right edge and gathers there, humming; the third wave is full screen height and fast: the release (the bars blow full, double shockwave, ember finish), and the 20 rises out of your bars to the card: forged crest, numbers grinding up from 0 hot, fuse borders, the talent point, a shine; it flows back into your bars.', Object.assign({}, SHEET.card, {
  hits: () => { const R = barsR(); return TIDE.map(([T, w]) => ({ t: T, w, x: R[0] + R[2], y: R[1] + R[3] / 2, side: 'r' })); },
  hit: { after: (h) => { for (let q = 0; q < Math.round(10 * h.w); q++) lp({ x: h.x, y: h.y, vx: -rnd(60, 280), vy: (q % 2 ? 1 : -1) * rnd(150, 460), drag: 1.6, life: rnd(.4, .7), s: rnd(2.4, 3.6), rgb: GOLDW }); } },
  fx(t, k) { TIDE.forEach(([T, w, h, fl], i) => tideWall(t, k, i, T, w, h, fl));
    // the held breath: the light gathers on the right edge of the screen before the last wave
    if (t > 2.0 && t < GR2 - .4) { at(k + '.gt', 2.02, () => tsnd('GI.gather')); const u = clamp((t - 2.0) / .5), g = ctx.createLinearGradient(VW, 0, VW - 120, 0); g.addColorStop(0, `rgba(255,226,160,${.5 * u})`); g.addColorStop(1, 'rgba(255,211,106,0)'); ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = g; ctx.fillRect(VW - 120, 0, 120, VH); ctx.fillStyle = `rgba(255,255,255,${.6 * u})`; ctx.fillRect(VW - 3, 0, 3, VH); ctx.restore(); } } }));

// =============== Three beams: huge beams from the screen's edges drive into the frame ===============
const BEAM1 = () => [VW - 26, VH - 40], BEAM2 = () => [XB.x + XB.w / 2, XB.y - 6], BMT = [.65, 1.4, 2.55];
function beamLine(t, k, i, T, w, src, tgt, hold) { const ch = .25; if (t < T - ch || t > T + hold + .5) return; at(k + '.bc' + i, T - ch, () => tsnd('GI.charge', i));
  ctx.save(); ctx.globalCompositeOperation = 'lighter';
  if (t < T) { const u = (t - T + ch) / ch; lglow(src[0], src[1], 20 + 50 * u * w, GOLD, .7 * u); lspark(src[0], src[1], 3 + 3 * u, u, '255,255,255'); ctx.restore(); return; }
  at(k + '.bf' + i, T, () => lp({ kind: 'flash', x: src[0], y: src[1], s: 160 * w, life: .35, rgb: CL, a: .8 }));
  const a = t - T, f = a < hold ? 1 : Math.exp(-(a - hold) * 7), W = (12 + 10 * w) * f * (a < hold ? 1 + .12 * Math.sin(a * 70) : 1); ctx.lineCap = 'round';
  [[4, `rgba(255,190,90,${.07 * f})`], [2.6, `rgba(255,190,90,${.09 * f})`], [1.6, `rgba(255,200,110,${.14 * f})`], [1, `rgba(255,215,130,${.6 * f})`], [.35, `rgba(255,255,255,${.95 * f})`]].forEach(([m, c]) => { ctx.strokeStyle = c; ctx.lineWidth = W * m; ctx.beginPath(); ctx.moveTo(src[0], src[1]); ctx.lineTo(tgt[0], tgt[1]); ctx.stroke(); });
  lglow(src[0], src[1], 40 * w * f, GOLD, .6 * f); ctx.restore(); }
function edgeBeam(t, k, T, T1, tgt) { if (t < T - .5 || t > T1 + .5) return; ctx.save(); ctx.globalCompositeOperation = 'lighter';
  if (t < T) { const u = (t - T + .5) / .5, g = ctx.createLinearGradient(VW, 0, VW - 90, 0); g.addColorStop(0, `rgba(255,220,150,${.5 * u})`); g.addColorStop(1, 'rgba(255,211,106,0)'); ctx.fillStyle = g; ctx.fillRect(VW - 90, 0, 90, VH); ctx.restore(); return; }
  const a = t - T, f = t < T1 ? 1 : Math.exp(-(t - T1) * 7), fl = 1 + .1 * Math.sin(a * 60), g = ctx.createLinearGradient(VW, 0, tgt[0], 0); g.addColorStop(0, `rgba(255,200,110,${.12 * f})`); g.addColorStop(1, `rgba(255,236,200,${.55 * f})`);
  ctx.fillStyle = g; ctx.beginPath(); ctx.moveTo(VW + 10, 30); ctx.lineTo(VW + 10, 560); ctx.lineTo(tgt[0], tgt[1] + 26 * fl); ctx.lineTo(tgt[0], tgt[1] - 26 * fl); ctx.closePath(); ctx.fill();
  ctx.lineCap = 'round'; [[44, `rgba(255,205,120,${.35 * f})`], [16 * fl, `rgba(255,255,255,${.9 * f})`]].forEach(([w, c]) => { ctx.strokeStyle = c; ctx.lineWidth = w; ctx.beginPath(); ctx.moveTo(VW, 295); ctx.lineTo(tgt[0], tgt[1]); ctx.stroke(); });
  [.15, .3].forEach((d, q) => at(k + '.dr' + q, T + d, () => { tsnd('GI.drive', q); lp({ kind: 'flash', x: tgt[0], y: tgt[1], s: 120, life: .2, rgb: CL, a: .8 }); for (let m = 0; m < 8; m++) lp({ x: tgt[0], y: tgt[1], vx: rnd(-60, 200), vy: rnd(-260, 260), drag: 2.4, life: .35, s: 2.6, rgb: GOLDW }); }));
  ctx.restore(); }
const OPT_BEAMS = makeBig('C', 'C. Three beams → growth bars', 'On the ding a small glow gathers in the bottom-right corner of the screen. Beam one: a thick beam of light shoots from that corner across the whole screen into your bars in an instant: the contact holds for a split second with the screen lit, then it breaks loose (a burst, a shockwave pump, the struck edge lit, the frame shoved back, a big hit) and the bars are a third fuller. Beam two comes from the middle of the XP bar, thicker. A pause while the right edge of the screen glows; then beam three comes from the whole right edge at once, a wide wedge of light that holds for half a second driving into your bars (two pulses, the frame shuddering) until the release: the bars blow full, double shockwave, ember finish. The 20 rises out of your bars into the growth panel: bars charging up gold from 0, molten gain blocks, pulses back along the bars; it flows back into your bars.', Object.assign({}, SHEET.growth, {
  hits: () => { const R = barsR(), re = [R[0] + R[2], R[1] + R[3] / 2]; return [hitAtEdge(BEAM1(), BMT[0], 1.0), hitAtEdge(BEAM2(), BMT[1], 1.3), { t: BMT[2], w: 1.5, x: re[0], y: re[1], side: 'r' }, { t: GR2, w: 2.3, x: re[0], y: re[1], side: 'r' }]; },
  jolt: t => t >= BMT[2] && t < GR2 ? [Math.sin(t * 90) * 1.5, Math.cos(t * 77) * 1] : [0, 0],
  fx(t, k, H) { beamLine(t, k, 0, BMT[0], 1.0, BEAM1(), [H[0].x, H[0].y], .12); beamLine(t, k, 1, BMT[1], 1.3, BEAM2(), [H[1].x, H[1].y], .12); edgeBeam(t, k, BMT[2], GR2, [H[2].x, H[2].y]); } }));

// =============== Wellspring, bigger: the water rises along the whole bottom; jets climb to the frame ===============
const WS2TOP = 590, wsSurf = t => VH + 10 - (VH + 10 - WS2TOP) * eOut(clamp((t - .05) / .7)) * (1 - eIn(clamp((t - GR2 - .7) / 1.0)));
const WJ = [[900, 420, .7, 1.0], [600, 230, 1.25, 1.6]];   // x, crest, start, crest time: the two that fall short
const WJ3 = { x: 360, t: 2.2, fl: .55 }, WCOL = { t0: 2.62 };
function jetCol(x, base, top, w, a) { if (a <= 0 || base - top < 2) return; ctx.save(); ctx.globalCompositeOperation = 'lighter'; const g = ctx.createLinearGradient(0, top, 0, base); g.addColorStop(0, `rgba(${WA2W},${.85 * a})`); g.addColorStop(1, `rgba(${WA2},${.3 * a})`);
  ctx.fillStyle = g; ctx.beginPath(); ctx.moveTo(x - w * .35, top); ctx.lineTo(x + w * .35, top); ctx.lineTo(x + w * .6, base); ctx.lineTo(x - w * .6, base); ctx.closePath(); ctx.fill(); ctx.fillStyle = `rgba(255,255,255,${.6 * a})`; ctx.fillRect(x - 1.5, top, 3, base - top); lglow(x, top, w * 1.8, WA2, .7 * a); ctx.restore(); }
function releaseWater(t, k) { const R = barsR(); at(k + '.rel', GR2, () => { tsnd('GI.wboom'); lp({ kind: 'flash', x: BXC[0], y: BXC[1], s: 420, life: .5, rgb: WA2, a: .9 }); ringSparks(2.6);
    for (let q = 0; q < 70; q++) lp({ x: R[0] + rnd(0, R[2]), y: R[1] + R[3], vx: rnd(-420, 420), vy: -rnd(120, 520), g: 800, life: rnd(1.0, 1.6), s: rnd(2, 3.4), rgb: q % 3 ? WA2W : WA2 }); });
  const f = t >= GR2 ? Math.exp(-(t - GR2) * 4) : 0; ctx.save(); ctx.globalCompositeOperation = 'lighter'; if (f > .02) BARS.forEach(b => { ctx.fillStyle = `rgba(255,255,255,${.7 * f})`; ctx.fillRect(PF.bx, b.y(), PF.bw, b.h()); });
  const sh = t >= GR2 ? clamp(1 - (t - GR2 - .3) / 1.5) : 0; if (sh > 0) BARS.forEach(b => { for (let q = 0; q <= 6; q++) lglow(PF.bx + PF.bw * q / 6, b.y() + b.h() / 2, b.h() * 1.6, WA2, .18 * sh * (.7 + .3 * Math.sin(t * 6 + q))); ctx.strokeStyle = `rgba(${WA2W},${.8 * sh})`; ctx.lineWidth = 1.2; ctx.strokeRect(PF.bx - .5, b.y() - .5, PF.bw + 1, b.h() + 1); });
  ctx.restore(); wash(WA2, t >= GR2 ? .12 * Math.exp(-(t - GR2) * 6) : 0); }
const OPT_WELLB = makeBig('D', 'D. Wellspring, bigger → card', 'On the ding light-water wells up along the whole bottom of the screen, a glowing pool rising over the XP bar with a deep swell. A jet bursts up out of it on the right and crashes at its crest in a big splash, droplets raining back; a second, higher jet in the middle; then the third arcs all the way up and crashes into the bottom of your bars: the contact holds with the screen lit, then a heavy splash, a shockwave pump, the bars filling with water-light. A giant column rises straight up from the pool under your frame and slams into the bars: the release, a huge splash off the frame and droplets raining down the screen; the water drains away. The 20 rises out of your bars to the card (forged crest, numbers grinding up from 0, fuse borders, the talent point, a shine); it flows back into your bars.', Object.assign({}, SHEET.card, {
  hits: () => { const R = barsR(); return [{ t: WJ3.t, w: 1.4, x: R[0] + R[2] * .62, y: R[1] + R[3], side: 'b' }, { t: GR2, w: 2.3, x: R[0] + R[2] * .4, y: R[1] + R[3], side: 'b' }]; },
  hit: { rgb: WA2, spark: WA2W, g: 700, snd: 'GI.splash', washRgb: '200,230,255' }, release: releaseWater,
  under(t, k) { at(k + '.rise', .05, () => tsnd('GI.rise')); const y = wsSurf(t); if (y >= VH) return; ctx.save(); ctx.globalCompositeOperation = 'lighter';
    const g = ctx.createLinearGradient(0, y, 0, VH); g.addColorStop(0, `rgba(${WA2},.26)`); g.addColorStop(1, `rgba(${WA2},.07)`); ctx.fillStyle = g; ctx.fillRect(0, y, VW, VH - y);
    const gs = ctx.createLinearGradient(0, y - 16, 0, y); gs.addColorStop(0, `rgba(${WA2},0)`); gs.addColorStop(1, `rgba(${WA2},.3)`); ctx.fillStyle = gs; ctx.fillRect(0, y - 16, VW, 16); ctx.fillStyle = `rgba(${WA2W},.75)`; ctx.fillRect(0, y - 1, VW, 2);
    // ripples where the jets leave the water
    [[WJ[0][0], WJ[0][2]], [WJ[1][0], WJ[1][2]], [WJ3.x, WJ3.t - WJ3.fl], [barsR()[0] + barsR()[2] * .4, WCOL.t0]].forEach(([x, T]) => { for (let m = 0; m < 2; m++) { const a = t - T - m * .2; if (a < 0 || a > 1.2) continue; const u = a / 1.2; ctx.strokeStyle = `rgba(${WA2W},${.6 * (1 - u)})`; ctx.lineWidth = 1.4; ctx.beginPath(); ctx.ellipse(x, y, 20 + 150 * eOut(u), 4 + 14 * eOut(u), 0, 0, 7); ctx.stroke(); } });
    ctx.restore(); },
  fx(t, k, H) { const y = wsSurf(t), R = barsR();
    // the two that fall short: up, a crest splash, back down
    WJ.forEach(([x, top, t0, tc], i) => { if (t < t0 || t > tc + .6) return; at(k + '.jc' + i, tc, () => { tsnd('GI.splash', i, .9 + .3 * i); lp({ kind: 'flash', x, y: top, s: 180 + 60 * i, life: .4, rgb: WA2, a: .85 }); for (let q = 0; q < 30; q++) lp({ x: x + rnd(-8, 8), y: top, vx: rnd(-240, 240), vy: -rnd(40, 260), g: 800, life: rnd(.6, 1.0), s: rnd(1.8, 3), rgb: q % 3 ? WA2W : WA2 }); });
      const top2 = t < tc ? y - (y - top) * eOut((t - t0) / (tc - t0)) : top + (y - top) * eIn(clamp((t - tc) / .6)); jetCol(x, y, top2, 46 + 14 * i, t < tc + .3 ? 1 : 1 - (t - tc - .3) / .3); });
    // the third arcs up into the bottom of the bars
    { const h = H[0], u = (t - h.t + WJ3.fl) / WJ3.fl; if (u >= 0 && u < 1) { const xs = WJ3.x, ys = y, cx = h.x + (xs - h.x) * .1, cy = h.y + 90, e = u * u * .3 + u * .7, pt = s => [qb(s, xs, cx, h.x), qb(s, ys, cy, h.y)];
        ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.lineCap = "butt"; for (let m = 0; m < 30; m++) { const s0 = Math.max(0, e - .4 * (m + 1) / 30), s1 = Math.max(0, e - .4 * m / 30), [ax, ay] = pt(s0), [bx, by] = pt(s1); ctx.strokeStyle = `rgba(${m < 6 ? WA2W : WA2},${.5 * (1 - m / 30)})`; ctx.lineWidth = 26 * (1 - m / 32); ctx.beginPath(); ctx.moveTo(ax, ay); ctx.lineTo(bx, by); ctx.stroke(); }
        const [hx, hy] = pt(e); lglow(hx, hy, 60, WA2, .8); lspark(hx, hy, 9, 1, '255,255,255'); ctx.restore(); } }
    // the column under the frame
    { const x = H[1].x, t0 = WCOL.t0; if (t >= t0 && t < GR2 + .8) { at(k + '.col', t0, () => tsnd('GI.swell', 3)); const top = t < GR2 ? y - (y - H[1].y) * eIn((t - t0) / (GR2 - t0)) : H[1].y + (y - H[1].y) * eIn(clamp((t - GR2 - .1) / .7)); jetCol(x, y, top, 72, t < GR2 + .4 ? 1 : 1 - (t - GR2 - .4) / .4); } } } }));

// =============== Bank shot: one bolt ricochets off the screen's edges, then smashes into the frame ===============
const BANK = () => { const R = barsR(); return [[.05, [R[0] + R[2] * .7, R[1] + R[3]]], [.5, [760, VH - 30], 'b'], [.92, [VW - 6, 340], 'r'], [1.27, [840, 6], 't'], [1.56, [440, VH - 30], 'b'], [1.82, [VW - 6, 560], 'r'], [2.06, [1000, 6], 't'], [2.28, [VW - 6, 230], 'r'], [2.5, [700, VH - 30], 'b'], [GR2, [R[0] + R[2], R[1] + R[3] / 2]]]; };
function bankPos(t, W) { if (t <= W[0][0]) return W[0][1]; for (let i = 1; i < W.length; i++) if (t < W[i][0]) { const [t0, a] = W[i - 1], [t1, b] = W[i], u = (t - t0) / (t1 - t0), e = i === W.length - 1 ? eIn(u) : u; return [a[0] + (b[0] - a[0]) * e, a[1] + (b[1] - a[1]) * e]; } return W[W.length - 1][1]; }
const OPT_BANK = makeBig('E', 'E. Bank shot → growth bars', 'On the ding a bolt of light leaps off your bars toward the bottom-right of the screen and slams into the bottom edge: a flash spreading along the edge, a deep hit. It bounces to the right edge, then the top, the bottom again: each bounce faster and brighter, its trail longer, every bounce a hit you feel. Two more, almost too fast to follow; the last bounce sends it straight back across the screen, speeding up, into your bars: the contact holds with the screen lit, then it all breaks loose: the release (the bars blow full, double shockwave, ember finish). The 20 rises out of your bars into the growth panel (bars charging up gold from 0, molten gain blocks, pulses back along the bars); it flows back into your bars.', Object.assign({}, SHEET.growth, {
  hits: () => { const R = barsR(); return [{ t: GR2, w: 2.4, x: R[0] + R[2], y: R[1] + R[3] / 2, side: 'r' }]; },
  fx(t, k) { const W = S.bank || (S.bank = BANK());
    W.forEach(([T, p, side], i) => { if (!side) return; const n = i - 1, s = 1 + .15 * n; at(k + '.bb' + i, T, () => { tsnd('GI.bounce', n); lp({ kind: 'flash', x: p[0], y: p[1], s: 200 * s, life: .35, rgb: CL, a: .9 }); const [nx, ny] = NRM[side]; for (let q = 0; q < 14; q++) lp({ x: p[0], y: p[1], vx: -nx * rnd(120, 380) + rnd(-200, 200) * (nx ? .4 : 1), vy: -ny * rnd(120, 380) + rnd(-200, 200) * (ny ? .4 : 1), drag: 2.4, life: rnd(.35, .6), s: rnd(2.4, 3.4), rgb: q % 3 ? GOLDW : '255,255,255' }); });
      const a = t - T; if (a < 0 || a > .7) return; const f = Math.exp(-a * 5), hz = side !== 'r', L = 180 + 40 * n, x0 = hz ? p[0] - L : p[0], y0 = hz ? p[1] : p[1] - L, x1 = hz ? p[0] + L : p[0], y1 = hz ? p[1] : p[1] + L, g = ctx.createLinearGradient(x0, y0, x1, y1);
      g.addColorStop(0, 'rgba(255,211,106,0)'); g.addColorStop(.5, `rgba(255,255,255,${f})`); g.addColorStop(1, 'rgba(255,211,106,0)'); ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = g; ctx.lineWidth = 4 + 3 * s * f; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); lglow(p[0], p[1], 70 * s, GOLD, .6 * f); ctx.restore(); wash('255,236,200', .05 * s * Math.exp(-a * 12)); });
    if (t < W[0][0] || t >= GR2) return; const nb = W.filter(([T, , s]) => s && t >= T).length, r = 6 + 1.2 * nb; ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.lineCap = "butt";
    for (let m = 0; m < 12; m++) { const [ax, ay] = bankPos(t - .012 * (m + 1) * (1 + nb * .12), W), [bx, by] = bankPos(t - .012 * m * (1 + nb * .12), W); ctx.strokeStyle = `rgba(255,${220 - m * 6},${150 - m * 6},${.85 * (1 - m / 12)})`; ctx.lineWidth = r * 1.4 * (1 - m / 13); ctx.beginPath(); ctx.moveTo(ax, ay); ctx.lineTo(bx, by); ctx.stroke(); }
    const [x, y] = bankPos(t, W); lglow(x, y, r * 4, GOLD, .8); lspark(x, y, r * .7, 1, '255,255,255'); ctx.restore(); },
  jolt: t => [shake(t - .05, 2, 60, 12), 0] }));

const OPTS = { A: OPT_A, B: OPT_TIDE, C: OPT_BEAMS, D: OPT_WELLB, E: OPT_BANK };
const TPS = Object.assign({}, T6S, T10S, T11S, T12S);
