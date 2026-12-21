
// ---------- page 2: Lantern rise, Unchained, Victory slashes, Ribbon rivers ----------
const BELL = [392, 440, 494, 523, 587, 659, 784, 880];
const T8S = {
  'LR.pop': [(k = 0) => { tone(330 + 20 * (k % 4), .2, .04, 'triangle'); tone(98, .1, .1); }, .03],
  'LR.open': [(k = 0) => { const f = BELL[k % 8]; tone(62, .4, .5); noise(.03, .1, 500, 1); tone(f, 1.4, .055, 'sine'); tone(f * 2.01, .9, .016, 'sine', .01); tone(f * 1.5, 1.0, .02, 'sine', .02); }, .11],
  'LR.level': [() => { tone(44, 1.2, .85); noise(.08, .25, 380, .9); [262, 392, 523, 659, 784].forEach((f, k) => { tone(f, 2.2, .045, 'sine', .03 * k); tone(f * 2.01, 1.4, .012, 'sine', .03 * k); }); }, .14],
  'LR.land': [(k = 0) => { tone([784, 659, 587, 523, 440, 392, 330, 294][k % 8], .3, .03, 'sine'); tone(110, .06, .08); }, .025],
  'UC.clank': [(k = 0) => { tone(92 - 3 * k, .25, .45); tone(184, .1, .16, 'triangle'); noise(.05, .22, 900, 1.6); noise(.03, .1, 1600, 2.5, .01); }, .11],
  'UC.strain': [(k = 0) => { tone(98 + 14 * k, .7, .06, 'triangle', 0, 1.04); tone(49 + 7 * k, .7, .12, 'sine'); }, .05],
  'UC.snap': [(k = 0) => { tone(52, .5, .7); tone(104, .15, .25, 'triangle'); noise(.05, .35, 900, 1.5); noise(.1, .2, 420, 1); tone([392, 440, 494, 523, 587, 659][k % 6], .6, .055, 'triangle', .01); for (let q = 0; q < 4; q++) noise(.02, .06, 1300, 2, .1 + q * .07); }, .15],
  'UC.final': [() => { tone(32, 2.0, 1); tone(64, .8, .55, 'triangle'); noise(.2, .55, 500, 1); noise(.12, .3, 1100, 1.6); [131, 196, 262, 392, 523, 659].forEach((f, k) => tone(f, 2.0, .05, 'triangle', .015 * k)); for (let q = 0; q < 8; q++) noise(.02, .06, 1300, 2, .15 + q * .06); }, .18],
  'UC.row': [(k = 0) => { tone(64, .25, .5); tone(128, .1, .2, 'triangle'); noise(.03, .15, 600, 1); tone([392, 440, 494, 523, 587, 659][k % 6], .45, .055, 'triangle', .01); }, .11],
  'UC.tal': [() => { tone(46, .8, .8); [392, 494, 587, 784].forEach((f, k) => tone(f, 1.3, .06, 'triangle', .03 * k)); }, .14],
  'UC.fade': [(k = 0) => { tone([523, 440, 392, 330, 294, 262, 220, 196][k % 8], .3, .03, 'triangle'); }, .02],
  'VS.cut': [(k = 0) => { tone(95, .2, .55, 'sine', 0, .7); tone(700 + 45 * k, .1, .05, 'triangle', 0, .85); noise(.03, .2, 1300, .9); }, .13],
  'VS.open': [(k = 0) => { tone(62, .3, .5); noise(.05, .12, 500, 1); tone([392, 440, 494, 523, 587, 659, 784][k % 7], .7, .055, 'triangle', .01); for (let q = 0; q < 3; q++) noise(.015, .05, 1000 + 200 * q, 1.5, .04 + q * .05); }, .12],
  'VS.x': [() => { tone(34, 1.8, 1); tone(68, .7, .55, 'triangle'); noise(.22, .5, 320, .7); noise(.05, .3, 1300, .9); [131, 196, 262, 330, 392, 523].forEach((f, k) => tone(f, 2.0, .05, 'triangle', .015 * k)); }, .18],
  'VS.tal': [() => { tone(95, .2, .5, 'sine', 0, .7); noise(.03, .2, 1300, .9); tone(46, .8, .7, 'sine', .15); [392, 494, 587, 784].forEach((f, k) => tone(f, 1.3, .055, 'triangle', .15 + .03 * k)); }, .14],
  'VS.heal': [(k = 0) => { tone([784, 659, 587, 523, 440, 392, 330, 294, 262][k % 9], .35, .03, 'triangle'); }, .02],
  'RR.latch': [(k = 0) => { tone(80, .25, .4); tone(160, .1, .14, 'triangle'); noise(.03, .12, 700, 1.2); }, .09],
  'RR.tick': [(k = 0) => { tone(SCALE[3 + k % 10], .07, .02, 'triangle'); noise(.012, .04, 1300, 1.5); }, .015],
  'RR.snap': [() => { tone(40, 1.2, .9); tone(80, .4, .45, 'triangle'); noise(.15, .45, 380, .8); for (let q = 0; q < 10; q++) noise(.02, .07, 1100 + 100 * (q % 3), 1.4, .04 + q * .04); }, .17],
  'RR.unfurl': [() => { tone(65, .5, .5); [392, 494, 587, 784].forEach((f, k) => tone(f, 1.2, .05, 'triangle', .03 * k)); }, .13],
  'RR.row': [(k = 0) => { tone(66, .25, .5); tone(132, .1, .18, 'triangle'); noise(.03, .14, 650, 1); tone([392, 440, 494, 523, 587, 659, 784][k % 7], .45, .05, 'triangle', .01); for (let q = 0; q < 2; q++) noise(.015, .05, 1200 + 150 * q, 1.5, .03 + q * .05); }, .11],
  'RR.big': [() => { tone(46, .6, .8); noise(.05, .25, 500, 1); [523, 659, 784].forEach((f, k) => tone(f, .9, .05, 'triangle', .02 + .03 * k)); }, .15],
  'RR.tal': [() => { tone(44, .8, .8); noise(.06, .25, 420, .9); [392, 494, 587, 784].forEach((f, k) => tone(f, 1.4, .06, 'triangle', .03 * k)); }, .15],
  'RR.ret': [(k = 0) => { tone(140 - 6 * k, .12, .14, 'triangle', 0, .7); }, .03],
};

// =============== B. Lantern rise ===============
// eight lights: the seven gains lift off the XP bar's notches, the level light from notch 12, the talent light from the badge
const LRN = [3, 5, 7, 9, 13, 15, 17], LRP = [[360, 250], [480, 330], [560, 200], [760, 300], [880, 205], [1010, 290], [1130, 215]];
const LRD = q => .35 + q * .2, LRF = 1.55, LRO = q => LRD(q) + LRF + (q % 3) * .12;   // detach, float time, open
const LRL = { d: 1.95, o: 3.75, x: 720, y: 120 }, LRT = { d: 2.25, o: 4.25, x: 400, y: 130 }, LRX = 5.9;
function lrLight(t, x0, y0, x1, y1, t0, t1, ph) { const u = clamp((t - t0) / (t1 - t0)), e = 1 - Math.pow(1 - u, 2.2), sw = Math.sin((t - t0) * 2.2 + ph) * 18 * Math.sin(u * Math.PI); return [x0 + (x1 - x0) * e + sw, y0 + (y1 - y0) * e, u]; }
const OPT_LANT = makeW('B', 'B. Lantern rise', 'The calm one. On the ding your XP bar glows warm, and one by one small lights lift off its notches with soft pops, glinting on the bar as they leave. They float slowly up the screen at their own speeds, swaying, trailing glow and dropping a few glimmers, the screen dimming a little around them. Each reaches its height and bursts open with weight: a ring, a flash, a soft thump under a warm bell, petals of light unfolding, and its gain shown in the light (+59 Health, +2 Strength, …), hanging there, gently bobbing, so the screen fills with your gains at different heights. The biggest light rises last and highest and opens into LEVEL 20 with a deep chord as your badge pops; a gold light lifts off your level badge and opens into the talent point. At the end every gain drifts down on an arc into your bars, one by one, each landing with a soft note and a shimmer.', {
  len: 7.4, lvT: LRL.o, hpT: LRO(0),
  under(t) { vign(.35 * clamp(t / .6) * (1 - clamp((t - LRX - .8) / .6))); },
  over(t, k) { const [bx, by] = BARC(), out = q => LRX + q * .1;
    // the warm XP bar
    const wb = clamp(t / .4) * (1 - clamp((t - 2.6) / .8)); if (wb > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = `rgba(255,190,110,${.35 * wb})`; ctx.fillRect(XB.x, XB.y, XB.w, XB.h); for (let n = 1; n < 20; n++) lglow(XB.x + XB.w * n / 20, XB.y + 5, 10, GOLD, .5 * wb); ctx.restore(); }
    const L = [...LRN.map((n, q) => ({ q, i: q, x0: XB.x + XB.w * n / 20, y0: XB.y + 4, x1: LRP[q][0], y1: LRP[q][1], d: LRD(q), o: LRO(q), sz: q === BIGG ? 1.25 : 1 })),
      { q: 7, i: 'L', x0: XB.x + XB.w * 12 / 20, y0: XB.y + 4, x1: LRL.x, y1: LRL.y, d: LRL.d, o: LRL.o, sz: 1.6 }, { q: 8, i: 7, x0: PF.lvx - 8, y0: PF.lvy, x1: LRT.x, y1: LRT.y, d: LRT.d, o: LRT.o, sz: 1.2 }];
    L.forEach(l => { if (t < l.d) return; at(k + '.d' + l.q, l.d, () => { tsnd('LR.pop', l.q); lp({ kind: 'glint', x: l.x0, y: l.y0 - 2, s: 11, life: .45 }); });
      const ph = l.q * 1.3;
      if (t < l.o) { const [x, y, u] = lrLight(t, l.x0, l.y0, l.x1, l.y1, l.d, l.o, ph), fl = .85 + .15 * Math.sin(t * 13 + ph);
        ctx.save(); ctx.globalCompositeOperation = 'lighter';
        for (let s = 1; s <= 6; s++) { const [tx, ty] = lrLight(t - s * .05, l.x0, l.y0, l.x1, l.y1, l.d, l.o, ph); lglow(tx, ty, 10 * l.sz, '255,180,90', .12 * (1 - s / 7)); }
        lglow(x, y, 34 * l.sz, '255,170,80', .45 * fl); lglow(x, y, 14 * l.sz, '255,225,160', .9 * fl); lspark(x, y, 3.2 * l.sz, fl, '255,236,200');
        if (y > XB.y - 160) lglow(x, XB.y + 5, 40, '255,180,90', .4 * (1 - (XB.y - y) / 160));
        if (S.dt > 0 && Math.random() < .12) lp({ x: x + rnd(-6, 6), y: y + 8, vx: rnd(-10, 10), vy: rnd(10, 40), g: 30, life: rnd(.5, .8), s: 1.1, rgb: '255,210,150' });
        ctx.restore(); return; }
      // it opens: ring, flash, petals, the gain in the light
      at(k + '.o' + l.q, l.o, () => { if (l.i === 'L') { tsnd('LR.level'); lp({ kind: 'flash', x: l.x1, y: l.y1, s: 380, life: .6, rgb: CL, a: .9 }); burst(l.x1, l.y1, 40, 320); } else { tsnd('LR.open', l.q); lp({ kind: 'flash', x: l.x1, y: l.y1, s: 150 * l.sz, life: .4, rgb: '255,200,130', a: .8 }); burst(l.x1, l.y1, 14 * l.sz, 200, '255,220,160'); } });
      const age = t - l.o, back = l.i === 'L' ? LRX + .9 : out(l.q), ba = t >= back ? clamp((t - back) / .55) : 0; if (ba >= 1) { at(k + '.ld' + l.q, back + .55, () => { tsnd('LR.land', l.q); lp({ kind: 'flash', x: bx, y: by, s: 40, life: .25, rgb: CL, a: .6 }); }); return; }
      const bob = Math.sin(age * 1.6 + ph) * 3, e = eIn(ba), x = l.x1 + (bx - l.x1) * e, y = l.y1 + bob + (by - l.y1 - bob) * e - 60 * Math.sin(ba * Math.PI) * (1 - e);
      ctx.save(); ctx.globalCompositeOperation = 'lighter';
      if (age < .6) { const u = age / .6; ctx.strokeStyle = `rgba(255,220,160,${.8 * (1 - u)})`; ctx.lineWidth = 2; ctx.beginPath(); ctx.arc(l.x1, l.y1, 14 + 70 * l.sz * eOut(u), 0, 7); ctx.stroke();
        for (let p = 0; p < 6; p++) { const a = p * 1.047 + .3, r = 30 * l.sz * eOut(clamp(age / .35)); ctx.save(); ctx.translate(l.x1 + Math.cos(a) * r * .5, l.y1 + Math.sin(a) * r * .5); ctx.rotate(a); ctx.scale(1, .35); lglow(0, 0, r * .6, '255,210,150', .55 * (1 - u)); ctx.restore(); } }
      lglow(x, y - 6, (l.i === 'L' ? 150 : 70) * (1 - e * .6), '255,180,90', (l.i === 'L' ? .3 : .22) * (1 - e * .5));
      if (ba > 0) lspark(x, y, 3, 1, '255,236,200');
      ctx.restore();
      ctx.save(); ctx.globalAlpha = 1 - e; const s = bmp(age, .35, 9) * (1 - e * .6); ctx.translate(x, y); ctx.scale(s, s);
      if (l.i === 'L') txt('LEVEL 20', 0, 8, `700 54px ${SERIF}`, '#ffd36a', 'center', 1, '3px'); else { const w = l.i === 7 ? tw('+1 Talent point', `800 25px ${F}`) : gainW(l.i, 26); if (l.i === 7) txt('+1 Talent point', 0, 8, `800 28px ${F}`, '#ffd36a', 'center'); else gainRow(-w / 2, 8, l.i, { sz: 26, noVal: true }); }
      ctx.restore(); }); } });

// =============== C. Unchained ===============
const UCF = [[292, 46], [292, 86], [250, 102], [140, 102], [70, 100], [200, 34]];   // latch points on the frame
const UCC = [ // [frame latch, edge anchor, freed gains, break time]
  { f: [292, 50], e: [VW, 140], g: [0, 1], b: 1.6 }, { f: [292, 86], e: [VW, 380], g: [2], b: 2.05 }, { f: [240, 102], e: [880, VH], g: [3], b: 2.42 },
  { f: [150, 102], e: [380, VH], g: [4], b: 2.74 }, { f: [60, 100], e: [0, 420], g: [6], b: 3.0 }, { f: [292, 70], e: [VW, 600], g: [5], b: 3.26 }, { f: [200, 34], e: [760, 0], g: [], b: 3.75, top: 1 }];
const UCX = 330, UCY = i => 138 + i * 42, UCO = 6.0;
const ucFree = i => UCC.find(c => c.g.includes(i)).b;
const OPT_CHAIN2 = makeW('C', 'C. Unchained', 'A whole scene about breaking free. On the ding chains of light shoot in from the edges of the screen and latch onto your frame with heavy clanks and sparks, seven of them, the thickest from the top. They go taut: light runs along them toward the frame, the links heat from gold to white and tremble, and your frame strains and shakes harder under a rising creak. Then they snap, one by one, faster and faster: each snap is a layered metal hit, the links fly apart, tumble and bounce, and the chain frees one gain, which shoots out of the frame and lands in its row with a slam (health and mana first; the biggest gain’s chain breaks hardest). The last and thickest chain breaks with the biggest hit of the scene: LEVEL 20 bursts free above, with a ring and embers, and your badge pops; the talent point falls out of the break into its row with a chord. The broken links dissolve where they settle, and at the end the rows fade into your frame.', {
  len: 7.3, lvT: UCC[6].b, hpT: UCC[0].b,
  jolt(t) { const st = t > .7 && t < 3.75 ? clamp((t - .7) / 2) : 0; let x = rnd(-1, 1) * 3 * st, y = rnd(-1, 1) * 2 * st; UCC.forEach((c, q) => { x += shake(t - c.b, c.top ? 9 : 3 + q * .5, 55, 9); y += shake(t - c.b, c.top ? 7 : 2, 45, 9); }); UCC.forEach((c, q) => { x += 3 * spring(t - .15 - q * .05, 30, 10); }); return [x, y]; },
  over(t, k) { if (!S['uc' + k]) S['uc' + k] = []; const DB = S['uc' + k], heat = clamp((t - .7) / 2.6);
    [.75, 1.25, 1.7, 2.2].forEach((h, q) => at(k + '.st' + q, h, () => tsnd('UC.strain', q)));
    UCC.forEach((c, q) => { const t0 = .1 + q * .06, d = .3, [fx, fy] = c.f, [ex, ey] = c.e, top = !!c.top, L = Math.hypot(fx - ex, fy - ey), ang = Math.atan2(fy - ey, fx - ex), sp = top ? 20 : 17;
      if (t < t0) return; const u = eIn(clamp((t - t0) / d)), hx = ex + (fx - ex) * u, hy = ey + (fy - ey) * u;
      at(k + '.l' + q, t0 + d, () => { tsnd('UC.clank', q); burst(fx, fy, 12, 220, GOLDW); lp({ kind: 'flash', x: fx, y: fy, s: 60, life: .25, rgb: CL, a: .8 }); });
      if (t >= c.b) { at(k + '.b' + q, c.b, () => { tsnd(top ? 'UC.final' : 'UC.snap', q); const n = Math.floor(L / sp); for (let m = 0; m < n; m++) { const s = m / n, x = ex + (fx - ex) * s, y = ey + (fy - ey) * s, mid = .5, dir = s < mid ? -1 : 1, a = ang + (dir > 0 ? 0 : Math.PI);
          DB.push({ x, y, vx: Math.cos(a) * rnd(80, 380) * (top ? 1.4 : 1) + rnd(-120, 120), vy: Math.sin(a) * rnd(80, 300) - rnd(100, 320), r: rnd(0, 6.28), vr: rnd(-14, 14), age: 0, life: rnd(.9, 1.4), sz: top ? 1.3 : 1, hot: 1 }); }
          const mx = (fx + ex) / 2, my = (fy + ey) / 2; lp({ kind: 'flash', x: mx, y: my, s: top ? 360 : 150, life: .4, rgb: CL, a: .9 }); burst(mx, my, top ? 50 : 18, top ? 420 : 260, GOLDW);
          if (top) { ringSparks(2.4); for (let m = 0; m < 30; m++) lp({ kind: 'ember', x: 720 + rnd(-140, 140), y: 120 + rnd(-20, 20), vx: rnd(-150, 150), vy: -rnd(40, 200), drag: 1.5, life: rnd(.7, 1.1), s: rnd(2.6, 4.2), rgb: GOLD }); } }); return; }
      // the chain: oval links, heating, trembling, light running along it toward the frame
      const vib = t > .7 ? (1.5 + 3 * heat) * (top ? 1.2 : 1) : 0, n = Math.floor(Math.hypot(hx - ex, hy - ey) / sp), col = mixc([255, 196, 80], [255, 250, 235], heat);
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.lineWidth = top ? 2.8 : 2.2;
      for (let m = 0; m <= n; m++) { const s = m / Math.max(1, n), x = ex + (hx - ex) * s, y = ey + (hy - ey) * s, j = Math.sin(t * 55 + m * 1.7) * vib, px = -Math.sin(ang) * j, py = Math.cos(ang) * j;
        ctx.save(); ctx.translate(x + px, y + py); ctx.rotate(ang); ctx.strokeStyle = col; ctx.globalAlpha = .9; if (m % 2) { ctx.beginPath(); ctx.ellipse(0, 0, sp * .62, sp * .3, 0, 0, 7); ctx.stroke(); } else { ctx.beginPath(); ctx.moveTo(-sp * .6, 0); ctx.lineTo(sp * .6, 0); ctx.stroke(); } ctx.restore();
        if (heat > .3 && m % 4 === 0) lglow(x, y, 10, GOLD, .25 * heat); }
      if (t > .7) { const pu = ((t * 1.4 + q * .3) % 1), x = ex + (hx - ex) * pu, y = ey + (hy - ey) * pu; lspark(x, y, 3.5, .8, GOLDW); }
      lspark(hx, hy, 4 + 2 * heat, 1, GOLDW); ctx.restore(); });
    // the broken links: fly, tumble, bounce on a floor line, dissolve
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; for (let q = DB.length - 1; q >= 0; q--) { const p = DB[q]; if (S.dt > 0) { p.age += S.dt; p.vy += 900 * S.dt; p.x += p.vx * S.dt; p.y += p.vy * S.dt; p.r += p.vr * S.dt; if (p.y > 640 && p.vy > 0) { p.y = 640; p.vy *= -.35; p.vx *= .6; p.vr *= .5; } p.hot = Math.max(0, p.hot - S.dt * 2); }
      if (p.age >= p.life) { DB.splice(q, 1); continue; } const a = 1 - clamp((p.age - p.life + .4) / .4); ctx.save(); ctx.translate(p.x, p.y); ctx.rotate(p.r); ctx.strokeStyle = `rgba(${p.hot > .1 ? '255,240,210' : '255,196,80'},${.85 * a})`; ctx.lineWidth = 2 * p.sz; ctx.beginPath(); ctx.ellipse(0, 0, 10 * p.sz, 5 * p.sz, 0, 0, 7); ctx.stroke(); ctx.restore(); }
    ctx.restore();
    // LEVEL 20, burst free above
    const LT = UCC[6].b; if (t >= LT) { const age = t - LT, s = 1 + .5 * Math.exp(-age * 8), out = clamp((t - UCO - .7) / .4), g = Math.exp(-age * 2); ctx.save(); ctx.globalAlpha = 1 - out; ctx.translate(720, 130); ctx.scale(s, s); if (g > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, -20, 240, GOLD, .35 * g); ctx.restore(); } txt('LEVEL 20', 0, 0, `700 60px ${SERIF}`, '#ffd36a', 'center', 1, '4px'); ctx.restore(); hair(520, 146, 400, .6 * (1 - out)); }
    // the freed gains: shoot out of the frame along their chain's line, land with a slam
    for (let i = 0; i < 8; i++) { const T = i === 7 ? LT + .45 : ucFree(i) + .2 + (i === 1 ? .12 : 0), y = UCY(i) + (i === 7 ? 10 : 0), big = i === BIGG; if (t < T - .22) continue; const off = UCO + i * .1, oa = t >= off ? clamp((t - off) / .3) : 0; if (oa >= 1) continue; if (t >= off) at(k + '.fo' + i, off, () => tsnd('UC.fade', i));
      at(k + '.r' + i, T, () => { tsnd(i === 7 ? 'UC.tal' : 'UC.row', i); lp({ kind: 'flash', x: UCX + 60, y: y - 8, s: big || i === 7 ? 150 : 70, life: .3, rgb: GL[i][3], a: .55 }); burst(UCX + 10, y - 8, big ? 20 : 8, big ? 260 : 150, GL[i][3]); });
      const u = clamp((t - T + .22) / .22), [bx, by] = i === 7 ? [720, 130] : [292, 70], x = t < T ? bx + (UCX - bx) * eOut(u) : UCX + 12 * spring(t - T, 32, 10), yy = t < T ? by + (y - by) * eOut(u) - (i === 7 ? 80 * Math.sin(u * Math.PI) : 0) : y, s2 = sqz(t - T, .14, .18);
      ctx.save(); ctx.globalAlpha = 1 - oa; if (t >= T) fadeRow(UCX - 14, y - 26, 340, 36, 1); ctx.translate(x - (UCX - 292) * eIn(oa), yy - (y - 70) * eIn(oa)); ctx.scale(1 + (1 - s2) * .4, s2);
      if (i < 7) gainRow(0, 0, i, { sz: 23 }); else txt('+1 Talent point', 0, 0, `800 26px ${F}`, '#ffd36a'); ctx.restore();
      if ((big || i === 7) && t > T) { const br = .65 + .35 * Math.sin((t - T) * 4); hair(UCX - 14, y - 26, 340, .8 * br * (1 - oa)); hair(UCX - 14, y + 10, 340, .8 * br * (1 - oa)); } } } });

// =============== D. Victory slashes ===============
// seven cuts (one per gain), a big X for the level, a last vertical cut for the talent; embers leak from every open seam
const VSC = [[430, 190, -.22, 300, 0], [930, 78, .16, 320, 1], [1080, 330, -.35, 300, 2], [400, 380, .28, 300, 3], [1100, 470, -.12, 300, 4], [990, 610, .1, 300, 6], [470, 560, -.18, 300, 5]];
const VSF = q => .35 + q * .085, VSO = q => 1.05 + q * .3, VSX = 3.25, VSXO = 3.55, VSXC = [820, 260], VSTL = 4.2, VSH = 6.0;
const VSXS = [[VSXC[0], VSXC[1], .62, 420], [VSXC[0], VSXC[1], -.62, 420]];
function vsSeam(t, k, id, cx, cy, ang, len, tc, to, gap, th, heal, ember) { const dx = Math.cos(ang), dy = Math.sin(ang); if (t < tc) return 0;
  const cu = clamp((t - tc) / .07), hl = 1 - (heal > 0 ? eIn(heal) : 0), L = len * hl, x0 = cx - dx * len / 2, y0 = cy - dy * len / 2, hx = x0 + dx * len * cu, hy = y0 + dy * len * cu;
  ctx.save(); ctx.globalCompositeOperation = 'lighter';
  if (cu < 1 || t - tc < .3) { const a = 1 - clamp((t - tc - .07) / .25); lstreak(x0, y0, hx, hy, 16 * th, a, GOLD); lspark(hx, hy, 7 * th, a, GOLDW); }
  if (cu >= 1 && L > 2) { const op = to !== null && t >= to ? eOut(clamp((t - to) / .22)) * gap * hl : 0, br = .75 + .25 * Math.sin(t * 5 + cx);
    ctx.save(); ctx.translate(cx, cy); ctx.rotate(ang);
    if (op > .5) { const g = ctx.createLinearGradient(0, -op, 0, op); ctx.beginPath(); ctx.moveTo(-L / 2, 0); ctx.quadraticCurveTo(0, -op * 2, L / 2, 0); ctx.quadraticCurveTo(0, op * 2, -L / 2, 0); ctx.globalCompositeOperation = 'source-over'; ctx.fillStyle = 'rgba(16,8,4,.9)'; ctx.fill(); ctx.globalCompositeOperation = 'lighter'; g.addColorStop(0, `rgba(255,170,70,${.55 * br})`); g.addColorStop(.3, 'rgba(255,120,40,.05)'); g.addColorStop(.7, 'rgba(255,120,40,.05)'); g.addColorStop(1, `rgba(255,170,70,${.55 * br})`); ctx.fillStyle = g; ctx.fill(); ctx.shadowColor = 'rgba(255,150,60,.9)'; ctx.shadowBlur = 14;
      ctx.strokeStyle = `rgba(255,230,170,${br})`; ctx.lineWidth = 2.2; ctx.stroke(); ctx.shadowBlur = 0; lglow(0, -op, L * .3, '255,150,60', .18 * br * (op / gap)); lglow(0, op, L * .3, '255,150,60', .18 * br * (op / gap)); }
    else { ctx.strokeStyle = `rgba(255,236,190,${.9 * br})`; ctx.lineWidth = 2 * th; ctx.beginPath(); ctx.moveTo(-L / 2, 0); ctx.lineTo(L / 2, 0); ctx.stroke(); }
    ctx.restore();
    // embers and drips leak out of the open seam
    if (op > 2 && ember && S.dt > 0 && heal <= 0) { const n = (op / gap) * 22 * th * S.dt; for (let q = 0; q < n + (Math.random() < n % 1 ? 1 : 0); q++) { const s = rnd(-.45, .45) * L, side = Math.random() < .5 ? -1 : 1, px = cx + dx * s - dy * side * op * .8, py = cy + dy * s + dx * side * op * .8;
      lp({ kind: Math.random() < .7 ? 'ember' : 'spark', x: px, y: py, vx: -dy * side * rnd(20, 90) + rnd(-20, 20), vy: dx * side * rnd(20, 90) - rnd(30, 90), g: -30, drag: 1.4, life: rnd(.6, 1.1), s: rnd(1.6, 3.2), rgb: Math.random() < .6 ? '255,150,60' : GOLD }); } } }
  ctx.restore(); return cu; }
const OPT_SLASH = makeW('D', 'D. Victory slashes', 'A whole scene of cuts. The ding, a beat of stillness, then a flurry of seven fast slashes of light across the screen, each a blade hit (impacts only, no swoosh) that kicks the screen, leaving a glowing straight seam hanging in the air with a fading afterimage of the blade. Then the seams split open one after another: their edges pull apart, hot light pours out, and embers and sparks keep leaking out of every open seam, drifting up; inside each a gain shines (+59 Health, +35 Mana, +2 Strength, …), each opening landing with a thud and a spark shower along the cut. The final cut is a big X through the screen: it opens wide and LEVEL 20 is revealed inside with the biggest hit and a chord, and your badge pops; one last vertical cut through the X drops the talent point out into place. The open seams glow and breathe and leak embers, and at the end they heal shut from their ends inward, each with a soft note, the gains going with them.', {
  len: 7.4, lvT: VSXO, hpT: VSO(0),
  jolt(t) { let x = 0, y = 0; VSC.forEach((c, q) => { x += shake(t - VSF(q), 4, 60, 12); }); x += shake(t - VSX, 8, 55, 9) + shake(t - VSX - .08, 8, 55, 9); y += shake(t - VSXO, 6, 45, 9); return [x, y]; },
  under(t) { vign(.35 * clamp(t / .3) * (1 - clamp((t - VSH - .6) / .6))); },
  over(t, k) { const heal = q => t >= VSH + q * .1 ? clamp((t - VSH - q * .1) / .45) : 0;
    VSC.forEach(([cx, cy, ang, len, i], q) => { at(k + '.c' + q, VSF(q), () => { tsnd('VS.cut', q); const dx = Math.cos(ang), dy = Math.sin(ang); [-1, 1].forEach(s => burst(cx + dx * len / 2 * s, cy + dy * len / 2 * s, 8, 220, GOLDW)); });
      at(k + '.o' + q, VSO(q), () => { tsnd('VS.open', q); lp({ kind: 'flash', x: cx, y: cy, s: 160, life: .35, rgb: '255,200,120', a: .8 }); const dx = Math.cos(ang), dy = Math.sin(ang); for (let m = 0; m < 16; m++) { const s = rnd(-.5, .5) * len; lp({ x: cx + dx * s, y: cy + dy * s, vx: rnd(-80, 80), vy: rnd(-160, 40), g: 300, drag: 1, life: rnd(.3, .6), s: 1.6, rgb: GOLDW }); } });
      const h = heal(q); if (h > 0) at(k + '.h' + q, VSH + q * .1, () => tsnd('VS.heal', q)); if (h >= 1) return;
      vsSeam(t, k, q, cx, cy, ang, len, VSF(q), VSO(q), 24, 1, h, true);
      if (t >= VSO(q)) { const age = t - VSO(q), s = Math.min(1, .3 + age / .18) * (1 - eIn(h)), a = clamp(age / .12) * (1 - h); ctx.save(); ctx.globalAlpha = a; ctx.translate(cx, cy); ctx.rotate(ang); ctx.scale(s * bmp(age, .25, 9), s * bmp(age, .25, 9)); const w = gainW(i, 22); gainRow(-w / 2, 8, i, { sz: 22, noVal: true }); ctx.restore(); } });
    // the X and LEVEL 20
    VSXS.forEach(([cx, cy, ang, len], q) => { at(k + '.x' + q, VSX + q * .08, () => { tsnd('VS.cut', 6 + q); }); vsSeam(t, k, 'x' + q, cx, cy, ang, len, VSX + q * .08, VSXO, 52, 1.8, heal(8), true); });
    at(k + '.xo', VSXO, () => { tsnd('VS.x'); lp({ kind: 'flash', x: VSXC[0], y: VSXC[1], s: 480, life: .55, rgb: CL, a: .95 }); burst(VSXC[0], VSXC[1], 60, 460, GOLDW, 20); for (let m = 0; m < 30; m++) lp({ kind: 'ember', x: VSXC[0] + rnd(-120, 120), y: VSXC[1] + rnd(-60, 60), vx: rnd(-160, 160), vy: -rnd(40, 220), drag: 1.5, life: rnd(.7, 1.1), s: rnd(2.6, 4.4), rgb: '255,150,60' }); });
    wash('255,170,70', t >= VSXO ? .22 * Math.exp(-(t - VSXO) * 5) : 0);
    // the talent: a vertical cut through the X; the talent point drops out of it
    at(k + '.tc', VSTL, () => tsnd('VS.tal')); vsSeam(t, k, 'tl', VSXC[0], VSXC[1] - 10, Math.PI / 2, 300, VSTL, VSTL + .1, 16, 1.2, heal(9), true);
    if (t >= VSTL + .1) { const u = clamp((t - VSTL - .1) / .3), y = VSXC[1] + (VSXC[1] + 190 - VSXC[1]) * eIn(u), s2 = sqz(t - VSTL - .4, .16, .2), h = heal(9); at(k + '.tl', VSTL + .4, () => { lp({ kind: 'flash', x: VSXC[0], y: VSXC[1] + 180, s: 200, life: .4, rgb: '255,211,106', a: .75 }); burst(VSXC[0], VSXC[1] + 180, 24, 260); });
      ctx.save(); ctx.globalAlpha = 1 - h; ctx.translate(VSXC[0], y); ctx.scale(1 + (1 - s2) * .4, s2); txt('+1 Talent point', 0, 0, `800 27px ${F}`, '#ffd36a', 'center'); ctx.restore(); }       if (t >= VSXO) { const age = t - VSXO, h = heal(8), s = (.4 + .6 * eOut(clamp(age / .22))) * bmp(age, .2, 8) * (1 - eIn(h)); ctx.save(); ctx.globalAlpha = 1 - h; ctx.translate(VSXC[0], VSXC[1] + 18); ctx.scale(s, s); txt('LEVEL 20', 0, 0, `700 58px ${SERIF}`, '#ffd36a', 'center', 1, '4px'); ctx.restore(); }
} });

// =============== E. Ribbon rivers ===============
const RRB = [[VW, 0, 760, 160], [VW, VH, 900, 260], [0, VH, 300, 500], [760, 0, 380, 60]];   // corner, control point
const RRT = { flow0: .55, flowL: 2.05, cut: 2.65, lvl: 3.0, rows: r => 3.55 + r * .2, tal: 5.1, ret: 6.05 }, RRX = 300, RRY = r => 220 + r * 40, RRW = r => r === BIGG ? 330 : 300;
function rrStrip(pts, w, rgb, a, sheen) { if (pts.length < 2 || a <= 0) return; const L = [], R = []; for (let q = 0; q < pts.length; q++) { const [x, y] = pts[q], [x2, y2] = pts[Math.min(pts.length - 1, q + 1)], [x1, y1] = pts[Math.max(0, q - 1)], dx = x2 - x1, dy = y2 - y1, m = Math.hypot(dx, dy) || 1; L.push([x - dy / m * w / 2, y + dx / m * w / 2]); R.push([x + dy / m * w / 2, y - dx / m * w / 2]); }
  ctx.save(); ctx.beginPath(); L.forEach(([x, y], q) => q ? ctx.lineTo(x, y) : ctx.moveTo(x, y)); for (let q = R.length - 1; q >= 0; q--) ctx.lineTo(R[q][0], R[q][1]); ctx.closePath(); ctx.fillStyle = `rgba(${rgb},${.28 * a})`; ctx.fill();
  ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(${rgb},${.75 * a})`; ctx.lineWidth = 1.2; ctx.beginPath(); L.forEach(([x, y], q) => q ? ctx.lineTo(x, y) : ctx.moveTo(x, y)); ctx.stroke(); ctx.beginPath(); R.forEach(([x, y], q) => q ? ctx.lineTo(x, y) : ctx.moveTo(x, y)); ctx.stroke();
  if (sheen !== null) { const q = Math.floor(clamp(sheen) * (pts.length - 1)); lglow(pts[q][0], pts[q][1], w * 1.6, GOLDW, .5 * a); } ctx.restore(); }
function rrPts(k, s0, s1, n = 28) { const [bx, by] = BARC(), [ex, ey, cx, cy] = RRB[k], P = []; for (let q = 0; q <= n; q++) { const s = s0 + (s1 - s0) * q / n; P.push([qb(s, bx, cx, ex), qb(s, by, cy, ey)]); } return P; }
function rrCoins() { const L = []; for (let k = 0; k < 4; k++) { let tt = RRT.flow0; while (tt < RRT.cut - .1) { const u = (tt - RRT.flow0) / RRT.flowL; L.push({ k, t0: tt, d: .7 - .35 * u, w: u, off: rnd(-.4, .4) }); tt += 1 / (10 + 120 * u * u); } } return L; }
const OPT_RIBB2 = makeW('E', 'E. Ribbon rivers', 'A whole scene of four gold ribbons. On the ding they launch out of your bars to the corners and edges of the screen, each a flat band with one clean curve, and latch there with a glint. Coins start flowing along them into your frame: a trickle, then a river, then a flood, the ribbons brightening with the flow, the ticks quickening, your bars filling white-hot. At full flood all four snap off at once with a release hit and whip back into the frame; one of them lays out to the right of your frame and unfurls with LEVEL 20 on it as your badge pops. Then the ribbons spring out again and lay themselves down as your rows: each unrolls from the frame with a rolling head, coins tumbling off its end, and lands with a thud as its gain appears (health and mana in green and blue, the biggest gain on a wider, glowing ribbon); a gold ribbon drops in last for the talent point. At the end they retract into your frame like tape measures, one by one.', {
  len: 7.2, lvT: RRT.lvl + .25, hpT: RRT.rows(0),
  jolt: t => [-6 * spring(t - RRT.cut, 30, 8), 0],
  inner(t) { const f = t > RRT.flow0 && t < RRT.cut ? clamp((t - RRT.flow0) / RRT.flowL) : t >= RRT.cut ? Math.exp(-(t - RRT.cut) * 4) : 0; if (f > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.fillStyle = `rgba(255,250,235,${.6 * f})`; ctx.fillRect(PF.bx, PF.hy, PF.bw, PF.hh); ctx.fillRect(PF.bx, PF.my, PF.bw, PF.mh); ctx.restore(); } },
  over(t, k) { if (!S['rr' + k]) S['rr' + k] = rrCoins(); const C = S['rr' + k], fl = clamp((t - RRT.flow0) / RRT.flowL);
    // the four ribbons: launch, carry the flow, snap and whip back
    for (let q = 0; q < 4; q++) { const t0 = .1 + q * .07; if (t < t0) continue; const u = eOut(clamp((t - t0) / .32)); at(k + '.lt' + q, t0 + .32, () => { tsnd('RR.latch', q); lp({ kind: 'glint', x: RRB[q][0] === VW ? VW - 14 : RRB[q][0] || 14, y: RRB[q][1] === VH ? VH - 14 : RRB[q][1] || 14, s: 14, life: .5 }); });
      const wb = t >= RRT.cut ? 1 - eIn(clamp((t - RRT.cut) / .22)) : 1; if (wb <= 0) continue; rrStrip(rrPts(q, 0, u * wb), 14 + 6 * fl, '255,200,90', .7 + .3 * fl, t > RRT.flow0 && t < RRT.cut ? 1 - ((t * .9 + q * .25) % 1) : null); }
    at(k + '.cut', RRT.cut, () => { tsnd('RR.snap'); const [bx, by] = BARC(); lp({ kind: 'flash', x: bx, y: by, s: 380, life: .5, rgb: CL, a: .9 }); ringSparks(2); for (let q = 0; q < 4; q++) burst(RRB[q][0] === VW ? VW - 20 : RRB[q][0] || 20, RRB[q][1] === VH ? VH - 20 : RRB[q][1] || 20, 14, 240); });
    let n = 0; ctx.save(); ctx.globalCompositeOperation = 'lighter';
    C.forEach((c, q) => { const u = (t - c.t0) / c.d; if (u >= 1) { n++; return; } if (u < 0 || t >= RRT.cut) return; const s = 1 - u, P = rrPts(c.k, s, s, 1)[0], P2 = rrPts(c.k, Math.min(1, s + .04), Math.min(1, s + .04), 1)[0]; lstreak(P2[0], P2[1], P[0], P[1], 5 + 3 * c.w, .9, GOLD); lspark(P[0] + c.off * 6, P[1] + c.off * 6, 2.6 + 1.4 * c.w, 1, GOLDW); });
    ctx.restore(); for (let q = 0; q < 16; q++) { const tt = RRT.flow0 + RRT.flowL * Math.sqrt(q / 16) + .3; at(k + '.tk' + q, tt, () => tsnd('RR.tick', q)); }
    // LEVEL 20 on a ribbon unfurling to the right of the frame
    const unr = (y, t0, d, w, rgb, h, back) => { const u = eOut(clamp((t - t0) / d)), bu = back ? eIn(clamp((t - back) / .2)) : 0, L = w * u * (1 - bu); if (L < 2) return 0; const x0 = RRX;
      ctx.save(); ctx.fillStyle = `rgba(14,10,6,.82)`; ctx.fillRect(x0, y - h / 2, L, h); ctx.globalCompositeOperation = 'lighter'; const g = ctx.createLinearGradient(0, y - h / 2, 0, y + h / 2); g.addColorStop(0, `rgba(${rgb},.32)`); g.addColorStop(.5, `rgba(${rgb},.06)`); g.addColorStop(1, `rgba(${rgb},.22)`); ctx.fillStyle = g; ctx.fillRect(x0, y - h / 2, L, h);
      ctx.fillStyle = `rgba(${rgb},.9)`; ctx.fillRect(x0, y - h / 2, L, 1.5); ctx.fillRect(x0, y + h / 2 - 1.5, L, 1.5); const sx = x0 + ((t * 300) % (w + 200)) - 100; if (sx > x0 && sx < x0 + L) lglow(sx, y, h, GOLDW, .25);
      if (u < 1 || bu > 0) { ctx.fillStyle = `rgba(${rgb},.85)`; ctx.beginPath(); ctx.ellipse(x0 + L, y, 5, h / 2 + 2, 0, 0, 7); ctx.fill(); lglow(x0 + L, y, h, GOLDW, .5); } ctx.restore(); return L; };
    { const back = RRT.ret + 1.0, L = unr(150, RRT.lvl, .3, 440, '255,211,106', 64, back); at(k + '.lv', RRT.lvl, () => tsnd('RR.unfurl')); if (L > 2) { ctx.save(); ctx.beginPath(); ctx.rect(RRX, 100, L, 100); ctx.clip(); txt('LEVEL 20', RRX + 220, 170, `700 50px ${SERIF}`, '#ffd36a', 'center', 1, '4px'); ctx.restore(); } }
    for (let r = 0; r < 8; r++) { const T = r < 7 ? RRT.rows(r) : RRT.tal, y = RRY(r) + (r === 7 ? 8 : 0), big = r === BIGG, w = r === 7 ? 300 : RRW(r), back = RRT.ret + (7 - r) * .1; if (t < T) continue;
      at(k + '.rw' + r, T + .22, () => { tsnd(r === 7 ? 'RR.tal' : big ? 'RR.big' : 'RR.row', r); lp({ kind: 'flash', x: RRX + w - 20, y, s: big || r === 7 ? 140 : 70, life: .3, rgb: GL[r][3], a: .55 }); });
      if (t >= back) at(k + '.rt' + r, back, () => tsnd('RR.ret', r));
      const L = unr(y, T, .22, w, r === 7 ? '255,211,106' : r < 2 ? GL[r][3] : big ? '255,225,140' : '255,196,80', big ? 38 : 32, back); if (L < 2) continue;
      if (t < T + .22 && S.dt > 0 && Math.random() < .6) lp({ x: RRX + L, y: y + 6, vx: rnd(-30, 60), vy: rnd(-20, 40), g: 700, life: rnd(.3, .5), s: 1.5, rgb: GOLDW });
      ctx.save(); ctx.beginPath(); ctx.rect(RRX, y - 30, L, 60); ctx.clip(); const s = bmp(t - T - .22, .25, 10); ctx.translate(RRX + 14, y + 8); if (r === 7) txt('+1 Talent point', 0, 0, `800 24px ${F}`, '#ffd36a'); else gainRow(0, 0, r, { sz: 21 }); ctx.restore();
      if (big && t > T + .22) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(RRX + w, y, 30, GOLD, .45 + .25 * Math.sin(t * 4)); ctx.restore(); } } } });

const OPTS = { A: OPT_A, B: OPT_LANT, C: OPT_CHAIN2, D: OPT_SLASH, E: OPT_RIBB2 };
const TPS = Object.assign({}, T6S, T8S);
