
// ---------- page 1: Loom of light, Gravity well, Magnet sweep, War drum cadence ----------
const PLK = [196, 220, 262, 294, 330, 392, 440, 523, 587, 659, 784];
const T7S = {
  'LM.pluck': [(k = 0) => { const f = PLK[k % PLK.length]; tone(f, .7, .08, 'triangle'); tone(f * 2, .3, .022, 'sine'); tone(f / 2, .3, .05, 'sine'); noise(.012, .05, f * 2.5, 2); }, .05],
  'LM.thrum': [() => { tone(55, 1.5, .75); tone(110, 1.1, .25, 'triangle', 0, .99); tone(165, 1.0, .07, 'sine'); noise(.06, .2, 300, .8); [196, 262, 330, 392].forEach((f, k) => tone(f, 1.3, .035, 'triangle', .015 * k)); }, .15],
  'LM.knot': [(i = 0) => { tone(70, .2, .5); tone([392, 440, 494, 523, 587][i % 5], .6, .07, 'triangle'); tone([392, 440, 494, 523, 587][i % 5] * 2, .25, .015, 'sine'); noise(.02, .08, 700, 1.2); }, .11],
  'LM.hum': [() => { tone(220, 1.8, .03, 'sine'); tone(330, 1.6, .015, 'sine', .05); }, .02],
  'LM.tal': [() => { tone(44, .9, .85); tone(88, .45, .3, 'triangle'); [262, 330, 392, 523, 659].forEach((f, k) => tone(f, 1.6, .06, 'triangle', .02 * k)); }, .16],
  'LM.rel': [(k = 0) => { tone([523, 440, 392, 330, 294, 262][k % 6], .35, .04, 'triangle'); }, .03],
  'GW.hum': [(k = 0) => { tone([55, 62, 70, 78][k], 1.0, .24, 'sine'); tone([110, 124, 140, 156][k], .9, .05, 'triangle'); noise(.9, .05, 180 + 40 * k, .7); }, .07],
  'GW.tick': [(k = 0) => { tone([523, 587, 659, 784, 880][k % 5], .07, .02, 'triangle'); tone(90, .05, .07); }, .015],
  'GW.boom': [() => { tone(30, 2.0, 1); tone(60, 1.0, .6, 'triangle'); noise(.2, .5, 240, .7); [131, 196, 262, 392, 523, 659].forEach((f, k) => tone(f, 2.0, .05, 'triangle', .015 * k)); }, .18],
  'GW.row': [(k = 0) => { tone(64, .25, .5); tone(128, .1, .2, 'triangle'); noise(.03, .15, 600, 1); tone([392, 440, 494, 523, 587, 659][k % 6], .45, .055, 'triangle', .01); }, .11],
  'GW.big': [() => { tone(46, .6, .8); tone(92, .2, .3, 'triangle'); noise(.05, .25, 500, 1); [523, 659, 784].forEach((f, k) => tone(f, .9, .05, 'triangle', .02 + .03 * k)); }, .15],
  'GW.tal': [() => { tone(42, .9, .85); noise(.08, .3, 400, .9); [262, 392, 494, 587, 784].forEach((f, k) => tone(f, 1.5, .06, 'triangle', .03 * k)); }, .16],
  'GW.back': [(k = 0) => { tone([784, 659, 587, 523, 440, 392, 330, 294][k % 8], .12, .025, 'triangle'); }, .015],
  'MS.latch': [() => { tone(70, .35, .55); tone(140, .14, .22, 'triangle'); noise(.04, .15, 500, 1); }, .11],
  'MS.tick': [(k = 0) => { tone(SCALE[2 + k % 11], .08, .022, 'triangle'); tone(100, .05, .06); }, .015],
  'MS.crash': [() => { tone(34, 1.7, 1); tone(68, .7, .5, 'triangle'); noise(.2, .55, 300, .7); for (let q = 0; q < 14; q++) noise(.02, .07, 1000 + 120 * (q % 4), 1.3, .03 + q * .035); }, .18],
  'MS.glyph': [() => { tone(65, .5, .45); [392, 494, 587, 784].forEach((f, k) => tone(f, 1.3, .055, 'triangle', .025 * k)); }, .12],
  'MS.row': [(k = 0) => { tone(58, .3, .6); tone(116, .12, .22, 'triangle'); noise(.04, .2, 550, 1); for (let q = 0; q < 3; q++) noise(.015, .05, 1100 + 150 * q, 1.4, .03 + q * .04); tone([392, 440, 494, 523, 587, 659, 784][k % 7], .4, .045, 'triangle', .01); }, .13],
  'MS.big': [() => { tone(44, .7, .85); noise(.07, .3, 450, .9); [523, 659, 784].forEach((f, k) => tone(f, 1.0, .05, 'triangle', .02 + .03 * k)); }, .16],
  'MS.tal': [() => { tone(80, .14, .3); tone(659, .7, .05, 'triangle', .01); tone(988, .5, .025, 'triangle', .06); }, .08],
  'MS.wipe': [() => { tone(98, .5, .2); noise(.3, .05, 300, .7); }, .05],
  'WD.drum': [(k = 0) => { tone(58 - 2 * k, .55, .85, 'sine', 0, .55); tone(116, .12, .25, 'triangle', 0, .6); noise(.09, .35, 170, .8); noise(.03, .12, 800, 1); }, .15],
  'WD.roll': [(k = 0) => { tone(72, .18, .35 + .02 * k, 'sine', 0, .6); noise(.04, .12, 220, .9); }, .08],
  'WD.final': [() => { tone(38, 1.6, 1, 'sine', 0, .5); tone(76, .6, .5, 'triangle', 0, .6); noise(.2, .55, 160, .7); [131, 196, 262, 392, 523].forEach((f, k) => tone(f, 1.8, .055, 'triangle', .015 * k)); }, .18],
  'WD.echo': [() => { tone(50, .7, .65, 'sine', 0, .55); noise(.06, .2, 200, .8); [392, 494, 587, 784].forEach((f, k) => tone(f, 1.2, .05, 'triangle', .025 * k)); }, .14],
  'WD.tap': [(k = 0) => { tone(88 - 3 * k, .14, .22, 'sine', 0, .7); }, .04],
};

// =============== B. Loom of light ===============
const LM = { x: 700, y: 104, w: 480, h: 400 }; LM.r = LM.x + LM.w; LM.b = LM.y + LM.h;
const LMT = { title: 1.45, taut: 2.0, hm: 2.25, row: r => 2.65 + r * .42, tal: 4.85, out: 6.2 }, LMROW = r => LM.y + 150 + r * 42;
// a straight run: from (x0,y0) to (x1,y1) starting at t0 over d s -> [head x, head y, progress]
const lrun = (t, t0, d, x0, y0, x1, y1) => { const u = clamp((t - t0) / d), e = eInOut(u); return [x0 + (x1 - x0) * e, y0 + (y1 - y0) * e, u]; };
// the loom's threads: [x0, y0, x1, y1, t0, d, kind]; laid by a shuttle spark, pinned with a pluck
const LMTH = (() => { const L = [], C = [PF.x + PF.w, LM.y];
  L.push([C[0], C[1], VW, LM.y, .1, .34, 'top']);
  L.push([LM.x, LM.y, LM.x, LM.b, .27, .18, 'b'], [LM.x, LM.b, LM.r, LM.b, .45, .22, 'b'], [LM.r, LM.b, LM.r, LM.y, .67, .18, 'b']);
  for (let i = 1; i < 10; i++) L.push([LM.x + i * LM.w / 10, LM.y, LM.x + i * LM.w / 10, LM.b, .88 + i * .05, .14, 'warp']);
  return L; })();
const OPT_LOOM = makeW('B', 'B. Loom of light', 'A whole scene made of threads of light. On the ding a shuttle spark runs out of the frame’s corner to the right edge of the screen, laying a taut gold thread, and pins it with a warm pluck. A second shuttle drops from it and traces a big frame on the right of the screen, and warp threads drop down across it one by one, each a plucked note, a knot of light at every crossing. A shuttle weaves “Level 20” across the top in a thick thread; then the whole loom snaps taut: a deep thrum, a jolt, light racing along every thread, and your level badge pops. Health and mana are woven as a green and a blue thread. Each stat row is woven by the shuttle racing across, its name and value appearing behind it, and its gain is a knot that loops and cinches tight with a pluck and a thud; the biggest gain is a doubled, glowing thread that hums. Last, a gold thread drops from the top of the screen and ties the big talent knot. Then the pins let go: rows flow back into your bars, threads whip away, and nothing is left.', {
  len: 7.7, lvT: LMT.taut, hpT: LMT.hm,
  jolt: t => [0, 3 * spring(t - LMT.taut, 30, 8)],
  over(t, k) { const T = LMT, tj = 4 * spring(t - T.taut, 28, 7), out = t >= T.out ? clamp((t - T.out) / 1.2) : 0;
    ctx.save(); ctx.translate(0, tj);
    // the cloth behind the weave
    const cl = clamp((t - 1.25) / .4) * (1 - clamp((t - T.out - .7) / .4)); if (cl > 0) { ctx.fillStyle = `rgba(8,8,12,${.62 * cl})`; ctx.fillRect(LM.x, LM.y, LM.w, LM.h); ctx.fillStyle = `rgba(255,211,106,${.035 * cl})`; for (let y = LM.y + 4; y < LM.b; y += 6) ctx.fillRect(LM.x, y, LM.w, 1); }
    // threads (they let go in reverse order on the way out)
    const tb = t >= T.taut ? Math.exp(-(t - T.taut) * 3) : 0;
    LMTH.forEach((th, n) => { const [x0, y0, x1, y1, t0, d, kd] = th; if (t < t0) return; const [hx, hy, u] = lrun(t, t0, d, x0, y0, x1, y1);
      at(k + '.pl' + n, t0 + d, () => { tsnd('LM.pluck', n); lp({ kind: 'glint', x: x1, y: y1, s: 9, life: .45 }); });
      const rel = t >= T.out ? clamp((t - T.out - .25 - (LMTH.length - 1 - n) * .04) / .3) : 0; if (rel >= 1) return; if (rel > 0) at(k + '.rl' + n, T.out + .25 + (LMTH.length - 1 - n) * .04, () => n % 3 === 0 && tsnd('LM.rel', n / 3));
      const sx = x0 + (hx - x0) * eIn(rel), sy = y0 + (hy - y0) * eIn(rel);   // the far end stays, the near end runs to it
      thr(sx, sy, hx, hy, (1 - rel * .5) * (kd === 'warp' ? 1 - .65 * clamp((t - T.taut - .3) / .4) : 1), kd === 'b' || kd === 'top' ? 1.8 + 2 * tb : 1.1 + 1.5 * tb);
      if (kd === 'b') thr(sx + 3, sy + 3, hx + 3, hy + 3, .5 * (1 - rel), 1);
      if (u < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lspark(hx, hy, 4.5, 1, GOLDW); ctx.restore(); }
      if (kd === 'warp' && u >= 1 && t < T.out) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; [LM.y, LM.b].forEach(y => lspark(x0, y, 1.6 + 1.5 * tb, .7, GOLDW)); ctx.restore(); }
      // the taut pulse: a bead of light runs along each thread
      if (tb > .05 && t - T.taut < .5) { const pu = clamp((t - T.taut) / .45); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lspark(x0 + (x1 - x0) * pu, y0 + (y1 - y0) * pu, 4, 1 - pu, GOLDW); ctx.restore(); } });
    at(k + '.th', T.taut, () => { tsnd('LM.thrum'); lp({ kind: 'flash', x: LM.x + LM.w / 2, y: LM.y + 60, s: 300, life: .45, rgb: CL, a: .6 }); });
    // the title: a shuttle runs a thick thread under it and the letters appear behind the shuttle
    { const [hx, , u] = lrun(t, T.title, .45, LM.x + 24, LM.y + 70, LM.r - 24, LM.y + 70), ta = 1 - out; if (t >= T.title && ta > 0) { ctx.save(); ctx.beginPath(); ctx.rect(LM.x, LM.y, hx - LM.x, 80); ctx.clip(); ctx.globalAlpha = ta;
        const ps = bmp(t - T.taut, .12, 8); ctx.translate(LM.x + LM.w / 2, LM.y + 56); ctx.scale(ps, ps); txt('LEVEL 20', 0, 0, `700 42px ${SERIF}`, '#ffd36a', 'center', 1, '3px'); ctx.restore();
        thr(LM.x + 24, LM.y + 70, hx, LM.y + 70, ta, 3.2 + 2 * tb); if (u < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lspark(hx, LM.y + 70, 5, 1, GOLDW); ctx.restore(); } at(k + '.ti', T.title + .45, () => tsnd('LM.pluck', 9)); } }
    // health and mana: two colored threads, gauges
    [[0, LM.x + 24, LM.x + LM.w / 2 - 12], [1, LM.x + LM.w / 2 + 12, LM.r - 24]].forEach(([i, a0, a1], q) => { const t0 = T.hm + q * .22; if (t < t0) return; const [hx, , u] = lrun(t, t0, .24, a0, 0, a1, 0), al = 1 - clamp((t - T.out - .1) / .3);
      at(k + '.hm' + q, t0 + .24, () => { tsnd('LM.knot', q); lp({ kind: 'glint', x: a1, y: LM.y + 112, s: 10, life: .4 }); });
      thr(a0, LM.y + 112, hx, LM.y + 112, al, 3, GL[i][3]); if (u < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lspark(hx, LM.y + 112, 4, 1, GL[i][3]); ctx.restore(); }
      ctx.save(); ctx.beginPath(); ctx.rect(a0 - 4, LM.y + 80, hx - a0 + 8, 30); ctx.clip(); gainRow(a0, LM.y + 102, i, { sz: 18, a: al, noVal: true }); ctx.restore(); });
    // the stat rows: woven by the shuttle, the gain a knot cinched at the end
    for (let r = 0; r < 5; r++) { const i = r + 2, t0 = T.row(r), y = LMROW(r), big = i === BIGG; if (t < t0) continue; const [hx, , u] = lrun(t, t0, .26, LM.x + 24, 0, LM.r - 24, 0), kt = t0 + .3, al = 1 - clamp((t - T.out - .05 * (4 - r)) / .25), dk = t >= kt ? 5 * spring(t - kt - .12, 40, 12) : 0;
      ctx.save(); ctx.globalAlpha = al; ctx.translate(0, dk);
      if (u > 0) { ctx.save(); ctx.beginPath(); ctx.rect(LM.x, y - 30, hx - LM.x + 10, 46); ctx.clip(); ctx.fillStyle = "rgba(8,8,12,.7)"; ctx.fillRect(LM.x + 6, y - 24, LM.w - 12, 38); ctx.restore(); }
      thr(LM.x + 24, y + 9, hx, y + 9, big ? 1 : .55, big ? 2.4 : 1, big ? '255,225,140' : '255,211,106'); if (big) thr(LM.x + 24, y + 13, hx, y + 13, .7, 1.4);
      if (u < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lspark(hx, y + 9, 4.5, 1, GOLDW); ctx.restore(); }
      ctx.save(); ctx.beginPath(); ctx.rect(LM.x, y - 30, hx - LM.x, 44); ctx.clip(); txt(GL[i][0], LM.x + 30, y, `600 21px ${F}`, '#efe4c8'); txt(String(GL[i][4]), LM.r - 120, y, `700 22px ${F}`, t >= kt ? '#1eff00' : '#fff', 'right'); ctx.restore();
      if (t >= kt - .14) { const ku = clamp((t - (kt - .14)) / .14), kr = 22 - 15 * eIn(ku), kx = LM.r - 56, ky = y - 7; at(k + '.kn' + r, kt, () => { tsnd('LM.knot', r + 2); lp({ kind: 'glint', x: kx + 14, y: ky - 6, s: big ? 16 : 11, life: .5 }); lp({ kind: 'flash', x: kx, y: ky, s: big ? 90 : 55, life: .3, rgb: '30,255,0', a: .45 }); if (big) tsnd('LM.hum'); });
        ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(255,225,150,${.9 * (1 - ku * .3) * (1 - clamp((t - kt) / .25))})`; ctx.lineWidth = 1.6 + ku; ctx.beginPath(); ctx.ellipse(kx, ky, kr, kr * .62, 0, 0, 7); ctx.stroke(); ctx.restore();
        if (t >= kt) { const s = 1 + .7 * Math.exp(-(t - kt) * 14); ctx.save(); ctx.translate(LM.r - 28, y); ctx.scale(s, s); txt(`+${GL[i][1]}`, 0, 0, `800 ${big ? 26 : 23}px ${F}`, big ? '#5dff3a' : '#1eff00', 'right'); ctx.restore(); } }
      if (big && t > kt) { const br = .6 + .4 * Math.sin((t - kt) * 4); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(LM.x + 24, y + 11, 22, GOLD, .5 * br); lglow(LM.r - 24, y + 11, 22, GOLD, .5 * br); ctx.restore(); }
      ctx.restore();
      // on the way out each row's light flows back into the bars
      const ft = T.out + .05 * (4 - r); if (t >= ft && t < ft + .5) { const fu = clamp((t - ft) / .4), [bx, by] = BARC(), e = eIn(fu), px = LM.x + 60 + (bx - LM.x - 60) * e, py = y + (by - y) * e; ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(LM.x + 60 + (bx - LM.x - 60) * Math.max(0, e - .2), y + (by - y) * Math.max(0, e - .2), px, py, 8, 1 - fu * .5, GOLD); ctx.restore(); at(k + '.fb' + r, ft + .4, () => lp({ kind: 'flash', x: bx, y: by, s: 40, life: .25, rgb: CL, a: .6 })); } }
    // the talent knot: a gold thread drops from the top of the screen and ties the big knot
    if (t >= T.tal) { const x = LM.x + LM.w / 2, [, hy, u] = lrun(t, T.tal, .32, x, 0, x, LM.b - 46), kt = T.tal + .4, al = 1 - clamp((t - T.out) / .3);
      ctx.save(); ctx.globalAlpha = al; thr(x, 0, x, hy, 1, 2.2, '255,225,140'); if (u < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lspark(x, hy, 6, 1, GOLDW); ctx.restore(); }
      if (t >= kt - .16) { const ku = clamp((t - (kt - .16)) / .16), kr = 44 - 30 * eIn(ku); ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = 'rgba(255,225,150,.95)'; ctx.lineWidth = 2.4; ctx.beginPath(); ctx.ellipse(x, LM.b - 34, kr * 1.6, kr * .6, 0, 0, 7); ctx.stroke(); ctx.restore(); }
      at(k + '.tk', kt, () => { tsnd('LM.tal'); lp({ kind: 'flash', x, y: LM.b - 34, s: 220, life: .45, rgb: '255,211,106', a: .8 }); burst(x, LM.b - 34, 28, 260); lp({ kind: 'glint', x: x + 30, y: LM.b - 50, s: 18, life: .6 }); });
      if (t >= kt) { const s = 1 + .6 * Math.exp(-(t - kt) * 12); ctx.save(); ctx.translate(x, LM.b - 26); ctx.scale(s, s); txt('+1 Talent point', 0, 0, `800 26px ${F}`, '#ffd36a', 'center'); ctx.restore(); const g = Math.exp(-(t - kt) * 2); if (g > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(x, LM.b - 34, 150, GOLD, .3 * g); ctx.restore(); } }
      ctx.restore(); }
    ctx.restore(); } });

// =============== C. Gravity well ===============
const GWT = { lens: .1, pull0: .5, pullL: 1.85, peak: 2.72, rel: 3.0, slot: 3.95, rows: k => 3.2 + k * .15, tal: 4.45, back: 6.0, close: 6.9 };
const GWX = 340, GWY = r => 128 + r * 40;   // the column of gains right of the frame (Health..Spirit, talent under them)
const GWORD = [0, 1, 2, 3, 4, 6, 5];       // throw order: the biggest gain last
function gwMotes() { const [cx, cy] = BARC(), L = []; let q = 0; while (L.length < 180) { q++; const ex = rnd(30, VW - 30), ey = rnd(30, VH - 70); if (Math.hypot(ex - cx, (ey - cy) * 1.4) < 200) continue;
    const u = L.length / 180, ts = GWT.pull0 + GWT.pullL * Math.sqrt(u), d = .6 - .32 * u; L.push({ ex, ey, cx: cx + rnd(-70, 70), cy: cy + rnd(-12, 12), ts, ta: ts + d, side: rnd(.25, .6) * (Math.random() < .5 ? -1 : 1), coin: L.length % 5 === 0, ph: rnd(0, 6.28) }); }
  return L.sort((a, b) => a.ta - b.ta); }
const gwProg = t => clamp((t - GWT.pull0) / (GWT.peak - GWT.pull0));
const OPT_WELL = makeW('C', 'C. Gravity well', 'A whole scene about one pull. On the ding your bars dim and a dark lens forms over them, ringed in gold, and your level number 19 is the first thing drawn in. Then the frame pulls the light out of the whole screen: the edges darken inward, and motes and coins everywhere start drifting toward the frame on curving paths, slowly at first, then faster and faster, each arrival ticking, the ring flaring with every ten, under a low hum that steps up. When everything is in, the screen is at its darkest, the well shrinks to a point, and there is a quarter second of silence. Then it lets go: a deep boom and chord, the light snaps back, your bars flash full with the health and mana gains, and a huge 20 is flung out beside the frame, hangs, and slots back into your level badge with a click. The gains are thrown out of the well on arcs and catch in a column beside the frame, each with a thud and a springy catch; the biggest gain is thrown hardest and lands last with gold hairlines; the talent point is thrown high and drops in with a chord. At the end the well opens again and pulls every row back in, one by one.', {
  len: 7.4, lvT: GWT.slot, hpT: GWT.rel + .05,
  frame: t => ({ lvHide: t >= .25 && t < GWT.slot }),
  jolt: t => [shake(t - GWT.rel, 7, 55, 9) + (t > GWT.pull0 && t < GWT.peak ? rnd(-1.5, 1.5) * gwProg(t) : 0), shake(t - GWT.rel, 5, 45, 9)],
  under(t) { const p = gwProg(t), dk = t < GWT.rel ? p : Math.max(0, 1 - (t - GWT.rel) / .3); vign(.75 * dk); ctx.fillStyle = `rgba(0,0,0,${.3 * dk})`; ctx.fillRect(-VW, -VH, VW * 3, VH * 3); },
  inner(t, k) { const [cx, cy] = BARC(), open = t < GWT.peak ? eOut(clamp((t - GWT.lens) / .35)) : t < GWT.rel ? 1 - eIn(clamp((t - GWT.peak) / .22)) * .92 : 0,
      reo = t >= GWT.back - .15 ? (t < GWT.close ? eOut(clamp((t - GWT.back + .15) / .2)) * .55 : .55 * (1 - clamp((t - GWT.close) / .2))) : 0, o = Math.max(open, reo); if (o <= .01) return;
    let n = 0; if (S['gw' + k]) for (const m of S['gw' + k]) if (t >= m.ta) n++; const fl = n ? Math.exp(-((t - (S['gw' + k][n - 1] || {}).ta) || 9) * 6) : 0, rim = .5 + .5 * Math.max(fl * ((n % 10) < 2 ? 1 : .4), reo > 0 ? .3 : 0);
    ctx.save(); const g = ctx.createRadialGradient(cx, cy, 0, cx, cy, 96 * o); g.addColorStop(0, 'rgba(0,0,0,.95)'); g.addColorStop(.75, 'rgba(6,4,10,.85)'); g.addColorStop(1, 'rgba(6,4,10,0)'); ctx.fillStyle = g; ctx.beginPath(); ctx.ellipse(cx, cy, 100 * o, 30 * o, 0, 0, 7); ctx.fill();
    ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(255,211,106,${.85 * rim})`; ctx.lineWidth = 2; ctx.beginPath(); ctx.ellipse(cx, cy, 96 * o, 28 * o, 0, 0, 7); ctx.stroke();
    ctx.strokeStyle = `rgba(255,236,190,${.25 * rim})`; ctx.lineWidth = 7; ctx.stroke(); for (let q = 0; q < 6; q++) { const a = t * 2.4 + q * 1.047; lspark(cx + Math.cos(a) * 96 * o, cy + Math.sin(a) * 28 * o, 2, .7 * rim, GOLDW); }
    ctx.restore();
    // the release fills the bars: green and blue light
    const rf = t >= GWT.rel ? Math.exp(-(t - GWT.rel - .05) * 3) : 0; if (rf > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = `rgba(54,210,74,${.6 * rf})`; ctx.fillRect(PF.bx, PF.hy, PF.bw, PF.hh); ctx.fillStyle = `rgba(74,140,255,${.6 * rf})`; ctx.fillRect(PF.bx, PF.my, PF.bw, PF.mh); ctx.restore(); } },
  over(t, k) { if (!S['gw' + k]) S['gw' + k] = gwMotes(); const M = S['gw' + k], [cx, cy] = BARC(), fa = clamp(t / .4);
    // the 19, pulled in first
    if (t >= .25 && t < .75) { const u = eIn(clamp((t - .25) / .5)), x = PF.lvx - 9 + (cx - PF.lvx + 9) * u, y = PF.lvy + 5 + (cy - PF.lvy - 5) * u, s = 1.4 * (1 - u) + .2; ctx.save(); ctx.translate(x, y); ctx.scale(s, s); ctx.rotate(u * 2); txt('19', 0, 0, `800 15px ${F}`, '#ffd100', 'center', 1 - u * .6); ctx.restore(); }
    [.5, 1.15, 1.75, 2.2].forEach((h, q) => at(k + '.hm' + q, h, () => tsnd('GW.hum', q)));
    let n = 0; M.forEach((m, q) => { if (t >= m.ta) { n++; at(k + '.ar' + q, m.ta, () => { if (q % 6 === 0) tsnd('GW.tick', q / 6); if (q % 10 === 9) lp({ kind: 'flash', x: cx, y: cy, s: 70, life: .2, rgb: CL, a: .6 }); }); } });
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    M.forEach(m => { if (t >= m.ta || t >= GWT.rel) return; let x, y, tr = null, a = fa;
      if (t < m.ts) { x = m.ex + Math.sin(t * 1.3 + m.ph) * 4; y = m.ey + Math.cos(t * 1.1 + m.ph) * 4; a *= .55 + .45 * Math.sin(t * 5 + m.ph * 3); }
      else { const u = clamp((t - m.ts) / (m.ta - m.ts)), e = eIn(u), dx = m.cx - m.ex, dy = m.cy - m.ey, L = Math.hypot(dx, dy) || 1, mx = (m.ex + m.cx) / 2 - dy * m.side, my = (m.ey + m.cy) / 2 + dx * m.side, bz = (s, p0, p1, p2) => (1 - s) * (1 - s) * p0 + 2 * (1 - s) * s * p1 + s * s * p2, e0 = eIn(Math.max(0, u - .2));
        x = bz(e, m.ex, mx, m.cx); y = bz(e, m.ey, my, m.cy); tr = [bz(e0, m.ex, mx, m.cx), bz(e0, m.ey, my, m.cy)]; }
      if (tr) lstreak(tr[0], tr[1], x, y, m.coin ? 8 : 5, a, GOLD); lspark(x, y, m.coin ? 3.6 : 1.8, a, m.coin ? GOLDW : '255,230,190'); });
    ctx.restore();
    at(k + '.rel', GWT.rel, () => { tsnd('GW.boom'); lp({ kind: 'flash', x: cx, y: cy, s: 460, life: .55, rgb: CL, a: .95 }); ringSparks(2.6); burst(cx, cy, 60, 420, GOLDW, 20); });
    wash(GOLD, t >= GWT.rel ? .25 * Math.exp(-(t - GWT.rel) * 5) : 0); ringsAt(t, [[GWT.rel, 2.6]]);
    // the 20: flung out, hangs, slots into the badge
    if (t >= GWT.rel && t < GWT.slot) { const f1 = clamp((t - GWT.rel) / .35), e1 = eOut(f1), hx = 760, hy = 170, bz = (s, p0, p1, p2) => (1 - s) * (1 - s) * p0 + 2 * (1 - s) * s * p1 + s * s * p2;
      let x, y, sz, rot = 0; if (t < GWT.slot - .24) { x = bz(e1, cx, 560, hx); y = bz(e1, cy, 10, hy); sz = 20 + 76 * e1; rot = (1 - e1) * -.6 + .03 * Math.sin((t - GWT.rel) * 6); }
      else { const u = eIn(clamp((t - GWT.slot + .24) / .24)); x = hx + (PF.lvx - 9 - hx) * u; y = hy + (PF.lvy + 5 - hy) * u; sz = 96 - 81 * u; }
      ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.globalCompositeOperation = 'lighter'; lglow(0, -sz * .35, sz * 1.1, GOLD, .35); ctx.globalCompositeOperation = 'source-over'; txt('20', 0, 0, `800 ${sz}px ${SERIF}`, '#ffd36a', 'center'); ctx.restore(); }
    // the column of gains: thrown out of the well, caught with a spring; pulled back at the end
    const rowsA = [];
    GWORD.forEach((i, kk) => { const T = GWT.rows(kk), y = GWY(i), big = i === BIGG; if (t < T - .32) return; const bk = GWT.back + (6 - kk) * .1, ba = t >= bk ? clamp((t - bk) / .22) : 0; if (ba >= 1) return;
      at(k + '.rw' + i, T, () => { tsnd(big ? 'GW.big' : 'GW.row', kk); lp({ kind: 'flash', x: GWX + 40, y: y - 8, s: big ? 130 : 70, life: .3, rgb: GL[i][3], a: .5 }); burst(GWX + 10, y - 8, big ? 20 : 8, big ? 260 : 150, GL[i][3]); });
      if (ba > 0) at(k + '.bk' + i, bk, () => tsnd('GW.back', kk));
      let x = GWX, yy = y, s = 1, a = 1; if (t < T) { const u = clamp((t - T + .32) / .32), e = eOut(u), bz = (q, p0, p1, p2) => (1 - q) * (1 - q) * p0 + 2 * (1 - q) * q * p1 + q * q * p2; x = bz(e, cx, GWX + (big ? 260 : 160), GWX); yy = bz(e, cy, y - (big ? 120 : 60), y); s = .3 + .7 * e; ctx.save(); ctx.globalCompositeOperation = 'lighter'; lspark(x + 20, yy - 8, 6, 1, GL[i][3]); ctx.restore(); }
      else { x += 16 * spring(t - T, 30, 9); }
      if (ba > 0) { const e = eIn(ba); x = x + (cx - x) * e; yy = yy + (cy - yy) * e; s = 1 - .8 * e; a = 1 - e * .5; }
      ctx.save(); ctx.globalAlpha = a; if (t >= T && ba === 0) fadeRow(GWX - 14, y - 26, 330, 36, 1); ctx.translate(x, yy); ctx.scale(s, s); gainRow(0, 0, i, { sz: 22 }); ctx.restore();
      if (big && t >= T + .1 && ba === 0) { const br = .65 + .35 * Math.sin((t - T) * 4); hair(GWX - 14, y - 26, 330, .8 * br); hair(GWX - 14, y + 10, 330, .8 * br); } });
    // the talent point: thrown high, drops into its row
    { const T = GWT.tal + .5, y = GWY(7) + 8, bk = GWT.back - .1, ba = t >= bk ? clamp((t - bk) / .22) : 0;
      if (t >= GWT.tal && ba < 1) { at(k + '.tl', T, () => { tsnd('GW.tal'); lp({ kind: 'flash', x: GWX + 90, y: y - 10, s: 200, life: .4, rgb: '255,211,106', a: .8 }); burst(GWX + 90, y - 10, 26, 280); }); if (ba > 0) at(k + '.bkt', bk, () => tsnd('GW.back', 0));
        let x = GWX, yy = y, s = 1; if (t < T) { const u = clamp((t - GWT.tal) / .5), up = u < .5 ? eOut(u * 2) : 1 - eIn((u - .5) * 2); x = cx + (GWX - cx) * u; yy = cy + (y - cy) * u - 150 * Math.sin(u * Math.PI); s = .4 + .6 * u; ctx.save(); ctx.globalCompositeOperation = 'lighter'; lspark(x + 40, yy - 8, 7, 1, '255,225,140'); ctx.restore(); }
        else { const sq2 = sqz(t - T, .16, .2); ctx.translate(0, 0); s = 1; yy = y; ctx.save(); ctx.translate(GWX + 90, y); ctx.scale(1 + (1 - sq2) * .5, sq2); ctx.translate(-(GWX + 90), -y); }
        if (ba > 0) { const e = eIn(ba); x = x + (cx - x) * e; yy = yy + (cy - yy) * e; s = 1 - .8 * e; }
        ctx.save(); ctx.translate(x, yy); ctx.scale(s, s); if (t >= T) { const g = Math.exp(-(t - T) * 2.5); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(90, -8, 120, GOLD, .3 * g); ctx.restore(); } txt('+1 Talent point', 0, 0, `800 25px ${F}`, '#ffd36a', 'left'); ctx.restore();
        if (t >= T) ctx.restore(); } }
    at(k + '.cl', GWT.close, () => { lp({ kind: 'flash', x: cx, y: cy, s: 80, life: .25, rgb: CL, a: .6 }); }); } });

// =============== D. Magnet sweep ===============
const MST = { lock: .5, s0: .6, sL: 1.6, hit: 2.2, glyph: 2.85, rows: r => 3.15 + r * .17, tal: 4.65, wipe: 5.95 }, MSRX = 330, MSRY = r => 296 + r * 33;
const msX = t => t < MST.s0 ? VW - 10 : t < MST.hit ? VW - 10 - (VW - 10 - 300) * Math.pow((t - MST.s0) / MST.sL, 2.2) : 300;
const msTc = x => { const f = (VW - 10 - x) / (VW - 10 - 300); return MST.s0 + MST.sL * Math.pow(clamp(f), 1 / 2.2); };
function msDust() { const L = []; while (L.length < 240) { const x = rnd(320, VW - 20), y = rnd(20, VH - 60); if (x < 330 && y < 120) continue; L.push({ x, y, tc: msTc(x), ty: 64 + rnd(-34, 34), coin: L.length % 5 === 0, ph: rnd(0, 6.28) }); } return L; }
let MSG = null; function msGlyph() { if (MSG) return MSG; const c = document.createElement('canvas'); c.width = 360; c.height = 200; const g = c.getContext('2d'); g.fillStyle = '#fff'; g.font = `800 170px ${SERIF}`; g.textAlign = 'center'; g.fillText('20', 180, 165);
  const d = g.getImageData(0, 0, 360, 200).data, P = []; for (let y = 0; y < 200; y += 9) for (let x = 0; x < 360; x += 9) if (d[(y * 360 + x) * 4 + 3] > 140) P.push([x - 180 + 520, y - 100 + 150]); return MSG = P; }
const OPT_SWEEP = makeW('D', 'D. Magnet sweep', 'A whole scene about one sweep. On the ding fine gold dust fades in all over the screen and a line of light locks on at the right edge with a deep latch. The line sweeps right to left across the screen, faster and faster, snatching every grain and coin it passes, so a crest of light builds up along it and slides toward your frame’s height; the catches tick up a scale, sparks stream off behind it, the XP bar lights where it crosses. The crest crashes into your frame: a huge hit, the frame kicks, the bars flash, and the coins splash out and lock together into a big 20 beside the frame, glinting, as your level badge pops. Then the 20 breaks: its coins rain down into rows one after another like a breaking wave, each row sliding in with a heavy coin hit (the biggest gain heaviest), and a last coin rolls along under them into the talent row with a chime. At the end a softer return sweep wipes the rows away as light.', {
  len: 7.1, lvT: MST.glyph, hpT: MST.hit + .05,
  jolt: t => [-9 * spring(t - MST.hit, 32, 8) + shake(t - MST.hit, 3, 50, 10), shake(t - MST.hit, 4, 45, 10)],
  inner(t) { const f = t >= MST.hit ? Math.exp(-(t - MST.hit) * 4) : 0; if (f > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = `rgba(255,255,255,${.6 * f})`; ctx.fillRect(PF.bx, PF.hy, PF.bw, PF.hh); ctx.fillRect(PF.bx, PF.my, PF.bw, PF.mh); ctx.restore(); } },
  over(t, k) { if (!S['ms' + k]) S['ms' + k] = msDust(); const D = S['ms' + k], G = msGlyph(), lx = msX(t);
    at(k + '.lk', MST.lock, () => { tsnd('MS.latch'); lp({ kind: 'flash', x: VW - 10, y: VH / 2, s: 160, life: .3, rgb: CL, a: .7 }); });
    let caught = 0; D.forEach((d, q) => { if (t >= d.tc) { caught++; if (q % 12 === 0) at(k + '.tk' + q, d.tc, () => tsnd('MS.tick', caught / 12)); } }); const fr = caught / D.length;
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    // the dust: twinkles in place, then rides the line, sliding toward the frame's height
    if (t < MST.hit) D.forEach(d => { const fa = clamp(t / .4); if (t < d.tc) lspark(d.x, d.y, d.coin ? 2.6 : 1.3, fa * (.5 + .5 * Math.sin(t * 6 + d.ph)), d.coin ? GOLDW : '255,230,190');
      else { const u = eOut(clamp((t - d.tc) / .7)), y = d.y + (d.ty - d.y) * u; lspark(lx + 4 + Math.sin(d.ph * 9) * 5 * (1 - u), y, d.coin ? 3.4 : 2, 1, GOLDW); } });
    // the line
    if (t >= MST.lock && t < MST.hit + .05) { const a = clamp((t - MST.lock) / .1), w = 2 + 6 * fr, g = ctx.createLinearGradient(lx - 30, 0, lx + 10, 0); g.addColorStop(0, 'rgba(255,211,106,0)'); g.addColorStop(1, `rgba(255,211,106,${.25 * a})`); ctx.fillStyle = g; ctx.fillRect(lx - 30, 0, 40, VH);
      ctx.fillStyle = `rgba(255,240,200,${.9 * a})`; ctx.fillRect(lx - w / 2, 0, w, VH); lglow(lx, 64, 50 + 120 * fr, GOLD, .5 * a * (.4 + fr));
      if (lx > XB.x && lx < XB.x + XB.w) lglow(lx, XB.y + 5, 34, GOLD, .9 * a); lglow(lx + 6, 64, 30 + 90 * fr, GOLDW, .7 * fr); lglow(lx + 6, 64, 12 + 30 * fr, CW, .8 * fr);
      if (S.dt > 0) for (let q = 0; q < 1 + 4 * fr; q++) if (Math.random() < .7) lp({ x: lx + 3, y: rnd(0, VH), vx: rnd(150, 520), vy: rnd(-40, 40), drag: 3, life: rnd(.2, .45), s: 1.6, rgb: GOLDW }); }
    ctx.restore();
    at(k + '.hit', MST.hit, () => { tsnd('MS.crash'); lp({ kind: 'flash', x: 300, y: 64, s: 520, life: .55, rgb: CL, a: .95 }); for (let q = 0; q < 90; q++) { const a = rnd(-1.2, 1.4); lp({ x: 300, y: 64 + rnd(-30, 30), vx: Math.cos(a) * rnd(200, 700), vy: Math.sin(a) * rnd(200, 600), drag: 3.2, g: 300, life: rnd(.4, .7), s: rnd(1.6, 2.8), rgb: GOLDW }); } });
    wash(GOLD, t >= MST.hit ? .22 * Math.exp(-(t - MST.hit) * 5) : 0);
    // the coins lock together into a 20, then fall into the rows
    const rowOf = q => q % 7;
    at(k + '.gl', MST.glyph, () => { tsnd('MS.glyph'); lp({ kind: 'flash', x: 520, y: 150, s: 300, life: .45, rgb: CL, a: .6 }); for (let q = 0; q < 6; q++) lp({ kind: 'glint', x: 520 + rnd(-110, 110), y: 150 + rnd(-60, 60), s: rnd(10, 16), life: .6, delay: q * .05 }); });
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    G.forEach(([gx, gy], q) => { const t0 = MST.hit + .05 + (q % 23) * .012, ta = t0 + .42, r = rowOf(q), tf = MST.rows(r) - .3, sx = 300 + (q % 11) * 3, sy = 64 + (q % 7) * 6 - 18;
      if (t < t0 || t > tf + .3) return; let x, y, a = 1, s = 3.2;
      if (t < ta) { const u = eOut(clamp((t - t0) / (ta - t0))); x = sx + (gx - sx) * u; y = sy + (gy - sy) * u - 90 * Math.sin(u * Math.PI); lstreak(x - (gx - sx) * .06, y - (gy - sy) * .06, x, y, 5, .8, GOLD); }
      else if (t < tf) { const ps = t >= MST.glyph ? 1 + .06 * Math.exp(-(t - MST.glyph) * 8) : 1; x = 520 + (gx - 520) * ps; y = 150 + (gy - 150) * ps; s = 3.2 + .8 * Math.sin(t * 7 + q); }
      else { const u = eIn(clamp((t - tf) / .3)), tx = MSRX + 20 + (q * 37) % 220, ty = MSRY(r) - 8; x = gx + (tx - gx) * u; y = gy + (ty - gy) * u; a = 1 - u * .3; lstreak(x, y - 22 * u, x, y, 4, .7, GOLD); }
      lspark(x, y, s, a, GOLDW); });
    ctx.restore();
    if (t >= MST.glyph - .05 && t < MST.rows(0)) { const ga = clamp((t - MST.glyph + .05) / .15) * (1 - clamp((t - MST.rows(0) + .3) / .2)); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(520, 140, 150, GOLD, .22 * ga); ctx.restore(); }
    // the rows: slide in from the right as their coins land, a heavy hit each; the return sweep wipes them
    const wx = t >= MST.wipe ? 300 + (VW - 300) * eIn(clamp((t - MST.wipe) / .7)) : 0; if (t >= MST.wipe) { at(k + '.wp', MST.wipe, () => tsnd('MS.wipe')); if (t < MST.wipe + .75) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = 'rgba(255,240,200,.7)'; ctx.fillRect(wx - 2, 0, 4, VH); lglow(wx, MSRY(3), 80, GOLD, .4); ctx.restore(); } }
    for (let r = 0; r < 8; r++) { const T = r < 7 ? MST.rows(r) : MST.tal + .55, y = MSRY(r) + (r === 7 ? 8 : 0), big = r === BIGG; if (t < T - .2) continue;
      if (r < 7) at(k + '.rw' + r, T, () => { tsnd(big ? 'MS.big' : 'MS.row', r); lp({ kind: 'flash', x: MSRX + 60, y: y - 8, s: big ? 140 : 80, life: .3, rgb: CL, a: .6 }); for (let q = 0; q < (big ? 16 : 7); q++) lp({ x: MSRX + rnd(0, 200), y: y + 4, vx: rnd(-60, 60), vy: -rnd(60, 200), g: 700, drag: 1, life: rnd(.3, .5), s: 1.6, rgb: GOLDW }); });
      if (wx > MSRX + 40) { at(k + '.wr' + r, MST.wipe + .1, () => { for (let q = 0; q < 10; q++) lp({ x: MSRX + rnd(0, 240), y: y - rnd(0, 18), vx: rnd(200, 500), vy: rnd(-40, 40), drag: 3, life: rnd(.2, .4), s: 1.6, rgb: GOLDW }); }); continue; }
      const u = clamp((t - T + .2) / .2), dx = (1 - eOut(u)) * 140, rot = (1 - eOut(u)) * .1, s2 = sqz(t - T, .14, .16);
      ctx.save(); ctx.globalAlpha = clamp(u * 2); fadeRow(MSRX - 12, y - 25, 300, 34, 1); ctx.translate(MSRX + dx, y); ctx.rotate(rot); ctx.scale(1 + (1 - s2) * .3, s2);
      if (r < 7) gainRow(0, 0, r, { sz: 21 }); else txt('+1 Talent point', 0, 0, `800 24px ${F}`, '#ffd36a'); ctx.restore();
      if (big && t > T + .1) { const br = .65 + .35 * Math.sin((t - T) * 4); hair(MSRX - 12, y - 25, 300, .8 * br); hair(MSRX - 12, y + 9, 300, .8 * br); } }
    // the talent coin rolls along under the rows and drops in
    if (t >= MST.tal && t < MST.tal + .6) { const u = clamp((t - MST.tal) / .55), x = 600 + (MSRX + 90 - 600) * eOut(u), y = MSRY(7) + 14 - Math.abs(Math.sin(u * 9)) * 10 * (1 - u); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lspark(x, y, 4.5, 1, GOLDW); ctx.restore(); }
    at(k + '.tl', MST.tal + .55, () => { tsnd('MS.tal'); lp({ kind: 'glint', x: MSRX + 200, y: MSRY(7), s: 15, life: .5 }); lp({ kind: 'flash', x: MSRX + 90, y: MSRY(7), s: 140, life: .35, rgb: '255,211,106', a: .7 }); }); } });

// =============== E. War drum cadence ===============
const WDB = [{ t: .4, rows: [0, 1] }, { t: .95, rows: [2] }, { t: 1.5, rows: [3] }, { t: 1.72, rows: [4] }, { t: 2.3, rows: [6] }], WDF = 3.5, WDE = 3.86, WDO = 5.6;
const WDR = Array.from({ length: 14 }, (_, q) => 2.62 + .78 * Math.sqrt(q / 14)), WDX = 40, WDY = i => 140 + i * 43;
const wdLand = i => i === 5 ? WDF : i === 7 ? WDE : WDB.find(b => b.rows.includes(i)).t;
const WDC = [PF.x + PF.w / 2 + 15, PF.y + PF.h / 2];
const OPT_DRUM2 = makeW('E', 'E. War drum cadence', 'Led by sound (turn it on), one rhythm from start to end. The ding, a held beat with the screen edges darkening a touch, then BOOM: your frame jolts down like a drum skin, a flat ring of light pushes out from it and dust bursts off. The cadence goes boom . boom . boom-boom . boom: every beat is a drum-skin ring, a kick of the screen edges, and one gain dropping from above onto its row under your frame, landing exactly on the beat with a squash and a puff of dust (health and mana together on the first). Then a drum roll that speeds up, the notches of your XP bar flashing one after another in time with it while the frame trembles. The final strike is the biggest: a huge LEVEL 20 drops from the top of the screen and lands beside your frame in a dust explosion with embers, your badge pops, and the biggest gain lands with it and lights gold; the talent point lands on the echo beat right after, with a chord. The dust settles, and at the end each row taps out on a soft drum.', {
  len: 6.9, lvT: WDF, hpT: WDB[0].t,
  jolt(t) { let y = 0, x = 0; WDB.forEach((b, q) => { y += 5 * spring(t - b.t, 28, 9); }); y += 9 * spring(t - WDF, 26, 7) + 4 * spring(t - WDE, 28, 9); WDR.forEach(r => { y += 1.6 * spring(t - r, 40, 14); }); if (t > WDR[0] && t < WDF) x += rnd(-1.4, 1.4) * clamp((t - WDR[0]) / .8); return [x, y]; },
  under(t) { vign(.3 * clamp(t / .3) * (1 - clamp((t - WDO - .6) / .5)));
    // drum-skin rings from the frame
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; [...WDB.map((b, q) => [b.t, .8 + .1 * q]), [WDF, 1.6], [WDE, 1]].forEach(([bt, k]) => { const u = (t - bt) / .6; if (u < 0 || u > 1) return; const e = eOut(u), rx = 40 + 360 * k * e, a = (1 - u) * .8;
        for (const [lw, al] of [[10, .12], [2, .9]]) { ctx.strokeStyle = `rgba(255,211,106,${al * a})`; ctx.lineWidth = lw; ctx.beginPath(); ctx.ellipse(WDC[0], WDC[1], rx, rx * .28, 0, 0, 7); ctx.stroke(); } });
    ctx.restore(); },
  over(t, k) {
    // beats
    WDB.forEach((b, q) => at(k + '.b' + q, b.t, () => { tsnd('WD.drum', q); burst(WDC[0], PF.y + PF.h - 4, 10, 160, '210,180,130'); }));
    WDR.forEach((r, q) => at(k + '.r' + q, r, () => { tsnd('WD.roll', q); }));
    at(k + '.f', WDF, () => { tsnd('WD.final'); lp({ kind: 'flash', x: 560, y: 80, s: 420, life: .5, rgb: CL, a: .8 }); for (let q = 0; q < 70; q++) lp({ x: 360 + rnd(0, 420), y: 92, vx: rnd(-160, 160), vy: -rnd(60, 340), g: 600, drag: 1.2, life: rnd(.45, .8), s: rnd(1.4, 2.6), rgb: q % 3 ? '210,180,130' : GOLDW }); for (let q = 0; q < 24; q++) lp({ kind: 'ember', x: 360 + rnd(0, 420), y: 80, vx: rnd(-80, 80), vy: -rnd(40, 160), drag: 1.5, life: rnd(.8, 1.2), s: rnd(2.5, 4), rgb: GOLD }); });
    at(k + '.e', WDE, () => tsnd('WD.echo'));
    // the screen edges kick on every beat
    const kick = Math.max(...WDB.map(b => t >= b.t ? Math.exp(-(t - b.t) * 9) : 0), t >= WDF ? 1.6 * Math.exp(-(t - WDF) * 5) : 0, t >= WDE ? .7 * Math.exp(-(t - WDE) * 8) : 0);
    if (kick > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; [[0, 0, VW, 14, 0, 1], [0, VH - 14, VW, 14, 0, -1], [0, 0, 14, VH, 1, 0], [VW - 14, 0, 14, VH, -1, 0]].forEach(([x, y, w, h, dx, dy]) => { const g = ctx.createLinearGradient(dx ? (dx > 0 ? x : x + w) : 0, dy ? (dy > 0 ? y : y + h) : 0, dx ? (dx > 0 ? x + w : x) : 0, dy ? (dy > 0 ? y + h : y) : 0); g.addColorStop(0, `rgba(255,211,106,${.45 * Math.min(1, kick)})`); g.addColorStop(1, 'rgba(255,211,106,0)'); ctx.fillStyle = g; ctx.fillRect(x, y, w, h); }); ctx.restore(); }
    // the roll on the XP bar's notches
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; WDR.forEach((r, q) => { const a = t >= r ? Math.exp(-(t - r) * 4) * (t < WDF + .2 ? 1 : 0) : 0; if (a > .02) { const nx = XB.x + XB.w * (q + 3) / 20; lglow(nx, XB.y + 5, 40, GOLD, .9 * a); lglow(nx, XB.y + 5, 12, CW, a); ctx.fillStyle = `rgba(255,240,200,${a})`; ctx.fillRect(nx - 1.5, XB.y - 6, 3, XB.h + 12); } }); ctx.restore();
    // LEVEL 20 drops on the final strike
    if (t >= WDF - .3) { const u = clamp((t - WDF + .3) / .3), y = -60 + (92 + 60) * eIn(u), s2 = sqz(t - WDF, .2, .22), out = clamp((t - WDO - .6) / .4), g = t >= WDF ? Math.exp(-(t - WDF) * 2) : 0;
      ctx.save(); ctx.globalAlpha = 1 - out; ctx.translate(560, y); ctx.scale(1 + (1 - s2) * .5, s2); if (g > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, -24, 220, GOLD, .35 * g); ctx.restore(); } txt('LEVEL 20', 0, 0, `700 64px ${SERIF}`, '#ffd36a', 'center', 1, '4px'); ctx.restore(); if (t >= WDF) hair(360, 104, 400, .6 * (1 - out)); }
    // the gains drop onto their rows on the beat
    for (let i = 0; i < 8; i++) { const T = wdLand(i), y = WDY(i) + (i === 7 ? 10 : 0), big = i === BIGG; if (t < T - .28) continue; const off = WDO + i * .12; if (t >= off) at(k + '.tp' + i, off, () => tsnd('WD.tap', i)); const oa = t >= off ? clamp((t - off) / .2) : 0; if (oa >= 1) continue;
      const u = clamp((t - T + .28) / .28), yy = t < T ? -30 + (y + 30) * eIn(u) : y + 6 * eIn(oa), s2 = sqz(t - T, .15, .2);
      at(k + '.ld' + i, T, () => { for (let q = 0; q < (big ? 16 : 8); q++) lp({ x: WDX + rnd(0, 180), y: y + 4, vx: rnd(-90, 90), vy: -rnd(40, 160), g: 600, drag: 1, life: rnd(.3, .5), s: 1.5, rgb: '210,180,130' }); if (i === 7 || big) lp({ kind: 'flash', x: WDX + 90, y: y - 8, s: 160, life: .35, rgb: '255,211,106', a: .7 }); });
      ctx.save(); ctx.globalAlpha = 1 - oa; if (t >= T) fadeRow(WDX - 14, y - 25, 320, 35, 1); ctx.translate(WDX, yy); ctx.scale(1 + (1 - s2) * .4, s2);
      if (i < 7) gainRow(0, 0, i, { sz: 24 }); else txt('+1 Talent point', 0, 0, `800 27px ${F}`, '#ffd36a'); ctx.restore();
      if ((big || i === 7) && t > T) { const br = .65 + .35 * Math.sin((t - T) * 4); hair(WDX - 14, y - 25, 340, .8 * br * (1 - oa)); hair(WDX - 14, y + 10, 320, .8 * br * (1 - oa)); } } } });

const OPTS = { A: OPT_A, B: OPT_LOOM, C: OPT_WELL, D: OPT_SWEEP, E: OPT_DRUM2 };
const TPS = Object.assign({}, T6S, T7S);
