
// ---------- Ricochet & Crossfire round, page 2: Crossfire (uses the t10k.js kit) ----------
const GUN = { R: () => [VW + 10, rnd(40, 430)], L: () => [-10, rnd(150, 470)], T: () => [rnd(330, 900), -10], B: () => [rnd(160, 900), VH + 10] }, GSIDE = { R: 'r', L: 'l', T: 't', B: 'b' };
// shots: {t (hit), s (screen side), w, cannon}; each gets a gun spot, a spot on the bars, a muzzle flash and a hit
function shotsPlan(sch) { return sch.map((h, i) => { const src = h.src || GUN[h.s](), [tx, ty, side] = edgeHit(src[0], src[1]), fl = h.cannon ? .32 : h.w >= 1 ? .26 : .2; return Object.assign({}, h, { i, src, tx, ty, side, fl }); }); }
function shotImps(SH) { const I = []; SH.forEach(h => { const mx = clamp(h.src[0], 2, VW - 2), my = clamp(h.src[1], 2, VH - 2);
    I.push(mkImp(h.t - h.fl, mx, my, GSIDE[h.s], h.cannon ? 1.6 : .3 + .35 * h.w, { bar: false, inv: true, col: '255,214,160', sh: h.cannon ? 2 : .12 * h.w, snd: h.cannon ? ['IK.cannon'] : ['IK.shot', h.i, h.w] }));
    if (!h.cannon) I.push(mkImp(h.t, h.tx, h.ty, h.side, h.w, { col: '255,236,214', sh: h.w >= 1 ? 3 * h.w : .5, snd: h.w >= 1 ? ['IK.heavy', h.i] : null })); }); return I; }
function tracer(x0, y0, x1, y1, u, w, col = TRC) { if (u < 0 || u >= 1) return; const x = x0 + (x1 - x0) * u, y = y0 + (y1 - y0) * u, b = Math.max(0, u - .3 - .1 * w), xt = x0 + (x1 - x0) * b, yt = y0 + (y1 - y0) * b;
  ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.lineCap = 'round'; ctx.strokeStyle = `rgba(${col},.75)`; ctx.lineWidth = 3 + 3 * w; ctx.beginPath(); ctx.moveTo(xt, yt); ctx.lineTo(x, y); ctx.stroke(); ctx.strokeStyle = 'rgba(255,250,235,.95)'; ctx.lineWidth = 1 + 1.2 * w; ctx.stroke(); lglow(x, y, 10 + 9 * w, col, .8); ctx.restore(); }
const drawShots = (t, SH) => SH.forEach(h => tracer(h.src[0], h.src[1], h.cannon ? BXC[0] : h.tx, h.cannon ? BXC[1] : h.ty, (t - h.t + h.fl) / h.fl, h.cannon ? 3.4 : h.w));
// the gun lines: a glow along each screen edge that has guns, flaring with every shot; gone once knocked out
function gunEdges(t, SH, sides, until = 99) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; sides.forEach(s => { const die = typeof until === 'object' ? until[s] ?? 99 : until; if (t > die + .3) return; const fade = t > die ? 1 - (t - die) / .3 : 1, p = SH.reduce((a, h) => a + (h.s === s && t >= h.t - h.fl ? Math.exp(-(t - h.t + h.fl) * 9) : 0), 0), al = Math.min(.8, (.14 + .35 * p) * clamp(t / .3)) * fade, D = 60;
    const g = s === 'L' ? ctx.createLinearGradient(0, 0, D, 0) : s === 'R' ? ctx.createLinearGradient(VW, 0, VW - D, 0) : s === 'T' ? ctx.createLinearGradient(0, 0, 0, D) : ctx.createLinearGradient(0, VH, 0, VH - D); g.addColorStop(0, `rgba(255,150,80,${al})`); g.addColorStop(1, 'rgba(255,150,80,0)'); ctx.fillStyle = g;
    if (s === 'L') ctx.fillRect(0, 0, D, VH); else if (s === 'R') ctx.fillRect(VW - D, 0, D, VH); else if (s === 'T') ctx.fillRect(0, 0, VW, D); else ctx.fillRect(0, VH - D, VW, D); }); ctx.restore(); }
// the bars heat with every hit: gold, orange, white
function barsHeat(h, a = 1) { if (h <= .01 || a <= .01) return; const c = h < .5 ? [255, 211 - 140 * h, 106 - 100 * h] : [255, 141 + 228 * (h - .5), 56 + 398 * (h - .5)].map(v => Math.min(255, v)); ctx.save(); ctx.globalCompositeOperation = 'lighter';
  BARS.forEach(b => { ctx.fillStyle = `rgba(${c.map(Math.round).join(',')},${(.12 + .45 * h) * a})`; ctx.fillRect(PF.bx, b.y(), PF.bw, b.h()); for (let q = 0; q <= 6; q++) lglow(PF.bx + PF.bw * q / 6, b.y() + b.h() / 2, b.h() * (1 + 1.2 * h), c.map(Math.round).join(','), .25 * h * a); }); ctx.restore(); }
const heatAt = (t, SH) => { const n = SH.filter(h => !h.cannon).length; return n ? SH.filter(h => !h.cannon && t >= h.t).length / n : 0; };
// smoke-light drifting off the frame and the guns after the firing stops
function smoke(t, P) { ctx.save(); P.forEach(([T, x, y, vx, vy, r]) => { const a = t - T; if (a < 0 || a > 2.4) return; const u = a / 2.4, rr = r * (1 + 1.6 * u), g = ctx.createRadialGradient(x + vx * a, y + vy * a, 0, x + vx * a, y + vy * a, rr); g.addColorStop(0, `rgba(205,200,195,${.16 * (1 - u)})`); g.addColorStop(1, 'rgba(205,200,195,0)'); ctx.fillStyle = g; ctx.fillRect(x + vx * a - rr, y + vy * a - rr, rr * 2, rr * 2); }); ctx.restore(); }
const smokeAt = (T, pts, n = 14) => { const P = []; for (let q = 0; q < n; q++) { const [x, y] = pts[q % pts.length]; P.push([T + rnd(0, .4), x + rnd(-30, 30), y + rnd(-10, 10), rnd(-20, 30), -rnd(10, 35), rnd(30, 60)]); } return P; };
const vibe = (t, SH, amp = 1.6) => { const n = SH.filter(h => !h.cannon && h.w < 1 && t >= h.t && t < h.t + .12).length; return n ? [Math.sin(t * 95) * amp * Math.min(2, n), Math.cos(t * 83) * amp * .6 * Math.min(2, n)] : [0, 0]; };
const blowouts = (T0, pts) => pts.map(([x, y, s], q) => mkImp(T0 + q * .05, x, y, s, 1.3, { bar: false, inv: true, all: true, col: '255,200,140', sh: 2, snd: ['IK.blowout', q] }));

// =============== B. Barrage ===============
const XB1 = { REL: 4.0 };
function schBarrage() { const L = []; [[.45, 'R'], [.95, 'L'], [1.4, 'R']].forEach(([t, s]) => L.push({ t, s, w: 1.1 })); [[1.75, 'L'], [2.05, 'R'], [2.3, 'L']].forEach(([t0, s]) => { for (let q = 0; q < 3; q++) L.push({ t: t0 + q * .07, s, w: .7 }); });
  for (let tt = 2.5, q = 0; tt < 3.4; tt += .03, q++) L.push({ t: tt, s: "R", w: .45 }, { t: tt + .015, s: "L", w: .45 }); L.push({ t: XB1.REL, s: 'R', w: 2.4, cannon: 1 }, { t: XB1.REL, s: 'L', w: 2.4, cannon: 1 }); return L; }
const OPT_BAR = makeIK('B', 'B. Barrage → card', 'On the ding the left and right edges of the screen glow like gun lines. Single heavy shots come in slowly, one side then the other: a muzzle flash at the edge, a tracer across the screen, a hit on your bars (white spikes, a shock racing through the fill, the frame shoved the other way, a deep hit). Then volleys of three, faster. Then heavy gunfire: solid streams of tracers from both sides, impacts piling on your bars, the bars heating gold to orange to white, the frame vibrating non-stop. It stops: half a second of silence, the bars glowing white-hot. Both sides fire one cannon blast: they land together, impact frames, the frame crushed and springing back, echo shockwaves, smoke drifting off. The last shots put the stat card together: tracers from the gun lines hit each slot of a card beside your frame, each stat landing with a shot.', {
  sheet: 'card', SA: XB1.REL, slams: [[XB1.REL, 1.25]],
  plan(tg) { const SH = shotsPlan(schBarrage()), G = tg.map((g, i) => ({ ...g, src: GUN[i % 2 ? 'L' : 'R']() }));
    return { SH, G, tg, I: [...shotImps(SH), mkImp(XB1.REL, BXC[0], BXC[1], 'c', 3, { big: true, sh: 12 }), ...landImps(tg)], smoke: smokeAt(XB1.REL + .2, [[BXC[0], BXC[1]], [40, 300], [VW - 40, 240]]) }; },
  dark: t => t >= 3.4 && t < XB1.REL ? .2 : 0, jolt: (t, p) => vibe(t, p.SH), shake: (t, p) => vibe(t, p.SH, 1.2),
  under(t, k, p) { gunEdges(t, p.SH, ['L', 'R'], XB1.REL + .2); },
  build(t, k, p) { drawShots(t, p.SH); barsHeat(heatAt(t, p.SH), t < XB1.REL ? 1 : 0); smoke(t, p.smoke); p.G.forEach(g => tracer(g.src[0], g.src[1], g.x, g.y, (t - g.t + .22) / .22, 1)); } });

// =============== C. Overheat ===============
const XO = { REL: 3.25 };
function schOverheat() { const L = [{ t: .45, s: 'R', w: 1.0 }, { t: .9, s: 'L', w: 1.0 }]; [[1.3, 'R'], [1.55, 'L'], [1.8, 'R']].forEach(([t0, s]) => { L.push({ t: t0, s, w: .6 }, { t: t0 + .08, s, w: .6 }); }); for (let tt = 2.0, q = 0; tt < 3.05; tt += .032, q++) L.push({ t: tt, s: "R", w: .4 }, { t: tt + .016, s: "L", w: .4 }); return L; }
const OPT_OH = makeIK('C', 'C. Overheat → growth bars', 'On the ding shots come in slowly from both screen edges, each one a hit on your bars. The gunfire builds to a roar, and every hit heats your bars: gold, orange, white-hot, heat rising off them, the frame vibrating. The bars overload: a blast out of your frame (impact frames, the frame squashed, echo shockwaves) and when the shockwave reaches the screen edges it knocks the guns out, flash after flash down both edges, the gun lines going dark. Silence while the heat in your bars cools. The growth panel forges out of that heat: hot blocks pour out of your bars onto each stat bar, glowing white and cooling to gold.', {
  sheet: 'growth', SA: XO.REL, slams: [[XO.REL, 1.25]], flights: true,
  plan(tg) { const SH = shotsPlan(schOverheat()), out = []; for (let q = 0; q < 5; q++) { out.push([4, 150 + q * 80, 'l']); out.push([VW - 4, 60 + q * 85, 'r']); }
    return { SH, I: [...shotImps(SH), mkImp(XO.REL, BXC[0], BXC[1], 'c', 3, { big: true, sh: 12 }), ...blowouts(XO.REL + .45, out)] }; },
  jolt: (t, p) => vibe(t, p.SH, 2), shake: (t, p) => vibe(t, p.SH, 1.4),
  under(t, k, p) { gunEdges(t, p.SH, ['L', 'R'], XO.REL + .45); },
  build(t, k, p) { drawShots(t, p.SH); const h = t < XO.REL ? heatAt(t, p.SH) : Math.max(0, 1 - (t - XO.REL) / 1.6); barsHeat(h);
    // heat rising off the bars
    if (h > .2) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; for (let q = 0; q < 8; q++) { const u = (t * .9 + q / 8) % 1, x = PF.bx + PF.bw * (q + .5) / 8 + Math.sin(q * 3.1) * 6; lglow(x, BTOP - 4 - 46 * u, 10 + 10 * u, h > .6 ? '255,230,200' : '255,160,80', .22 * h * (1 - u)); } ctx.restore(); } } });

// =============== D. Four-side drumline ===============
const XD = { REL: 3.6 };
function schDrum() { const L = []; let tt = .4, q = 0; const cyc = ['L', 'T', 'R', 'B'];
  while (tt < 3.2) { const iv = tt < 1.4 ? .45 : tt < 2.2 ? .3 : tt < 2.8 ? .15 : .075, s = tt < 1.4 ? (q % 2 ? 'R' : 'L') : cyc[q % 4], w = iv >= .45 ? 1.0 : iv >= .3 ? .9 : iv >= .15 ? .6 : .4; L.push({ t: tt, s, w }); tt += iv; q++; }
  ['L', 'T', 'R', 'B'].forEach(s => L.push({ t: XD.REL, s, w: 2.4, cannon: 1 })); return L; }
const OPT_DRUM = makeIK('D', 'D. Four-side drumline → card', 'On the ding the left and right edges trade single heavy shots on a beat, each a hit on your bars that knocks the frame the other way. Then the top edge joins, then the bottom: shots from four sides in a building rhythm, the frame knocked in every direction. The beat doubles, and doubles again: heavy gunfire from all four sides, the frame jittering. One beat of silence. All four sides fire together: a crushing slam, impact frames, echo shockwaves. Then each side fires again, round and round: every shot flies past your frame and pins one stat onto a card beside it.', {
  sheet: 'card', SA: XD.REL, slams: [[XD.REL, 1.25]],
  plan(tg) { const SH = shotsPlan(schDrum()), G = tg.map((g, i) => ({ ...g, s: ['L', 'T', 'R', 'B'][i % 4] })).map(g => ({ ...g, src: GUN[g.s]() }));
    return { SH, G, tg, I: [...shotImps(SH), mkImp(XD.REL, BXC[0], BXC[1], 'c', 3, { big: true, sh: 12 }), ...G.map((g, i) => mkImp(g.t - .22, clamp(g.src[0], 2, VW - 2), clamp(g.src[1], 2, VH - 2), GSIDE[g.s], .7, { bar: false, inv: true, col: '255,214,160', sh: .3, snd: ['IK.shot', i, 1] })), ...landImps(tg)], smoke: smokeAt(XD.REL + .2, [[BXC[0], BXC[1]]], 8) }; },
  dark: t => t >= 3.2 && t < XD.REL ? .2 : 0, jolt: (t, p) => vibe(t, p.SH, 1.8), shake: (t, p) => vibe(t, p.SH, 1.2),
  under(t, k, p) { gunEdges(t, p.SH, ['L', 'R', 'T', 'B'], 99); },
  build(t, k, p) { drawShots(t, p.SH); barsHeat(heatAt(t, p.SH) * .8, t < XD.REL ? 1 : 0); smoke(t, p.smoke); p.G.forEach(g => tracer(g.src[0], g.src[1], g.x, g.y, (t - g.t + .22) / .22, 1)); } });

// =============== E. Return fire ===============
const XRF = { REL: 2.9, SA: 3.4 };
function schReturn() { const L = [{ t: .45, s: 'R', w: 1.0 }, { t: .9, s: 'L', w: 1.0 }, { t: 1.3, s: 'R', w: 1.0 }]; [[1.6, 'L'], [1.85, 'R'], [2.05, 'L']].forEach(([t0, s]) => { for (let q = 0; q < 3; q++) L.push({ t: t0 + q * .07, s, w: .65 }); }); for (let tt = 2.2, q = 0; tt < 2.75; tt += .032, q++) L.push({ t: tt, s: "R", w: .4 }, { t: tt + .016, s: "L", w: .4 }); return L; }
const OPT_RET = makeIK('E', 'E. Return fire → growth bars', 'On the ding shots come in from both screen edges, slow at first, then volleys, then heavy gunfire, your frame taking a pounding and the bars charging hotter with every hit. Then your nameplate fires back: a huge counter-blast out of the frame (impact frames, echo shockwaves), and a volley of its own white shots flies out to every gun along the edges, knocking them out one by one in flashes. The counter-volley comes back down as your stats: shots arc up out of your frame and fall onto the growth panel, each one landing a row.', {
  sheet: 'growth', SA: XRF.SA, slams: [[XRF.REL, 1.25]],
  plan(tg) { const SH = shotsPlan(schReturn()), guns = []; for (let q = 0; q < 4; q++) { guns.push([4, 160 + q * 100, 'l', 'L']); guns.push([VW - 4, 60 + q * 110, 'r', 'R']); }
    const C = guns.map((g, q) => ({ t: XRF.REL + .35 + q * .07, x: g[0], y: g[1], s: g[3] })), die = { L: Math.max(...C.filter(c => c.s === 'L').map(c => c.t)), R: Math.max(...C.filter(c => c.s === 'R').map(c => c.t)) };
    return { SH, C, die, tg, I: [...shotImps(SH), mkImp(XRF.REL, BXC[0], BXC[1], 'c', 3, { big: true, sh: 12 }), ...C.map((c, q) => mkImp(c.t, c.x, c.y, c.s === 'L' ? 'l' : 'r', 1.3, { bar: false, inv: true, all: true, col: '255,250,235', sh: 2, snd: ['IK.blowout', q] })), ...landImps(tg)] }; },
  jolt: (t, p) => vibe(t, p.SH, 2), shake: (t, p) => vibe(t, p.SH, 1.2),
  under(t, k, p) { gunEdges(t, p.SH, ['L', 'R'], p.die); },
  build(t, k, p) { drawShots(t, p.SH); barsHeat(heatAt(t, p.SH), t < XRF.REL ? 1 : Math.max(0, 1 - (t - XRF.REL) / .8));
    p.C.forEach(c => tracer(BXC[0], BXC[1], c.x, c.y, (t - c.t + .2) / .2, 1.4, '200,235,255'));
    // the counter-volley comes back down onto the panel
    p.tg.forEach(g => { const d = .45, u = (t - g.t + d) / d; if (u < 0 || u >= 1) return; const cx = (BXC[0] + g.x) / 2, cy = Math.min(BXC[1], g.y) - 230, e = eIn(u), e0 = eIn(Math.max(0, u - .2)), pt = s => [qb(s, BXC[0], cx, g.x), qb(s, BXC[1], cy, g.y)];
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.lineCap = 'round'; ctx.strokeStyle = 'rgba(200,235,255,.7)'; ctx.lineWidth = 4; ctx.beginPath(); for (let m = 0; m <= 8; m++) { const [x, y] = pt(e0 + (e - e0) * m / 8); m ? ctx.lineTo(x, y) : ctx.moveTo(x, y); } ctx.stroke(); ctx.strokeStyle = 'rgba(255,255,255,.95)'; ctx.lineWidth = 1.6; ctx.stroke(); const [hx, hy] = pt(e); lglow(hx, hy, 16, '200,235,255', .8); ctx.restore(); }); } });

const OPTS = { A: OPT_A, B: OPT_BAR, C: OPT_OH, D: OPT_DRUM, E: OPT_RET };
const TPS = Object.assign({}, T6S, T10S, T11S, T12S, T13S);
