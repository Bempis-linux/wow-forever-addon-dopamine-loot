// ---------- tenth level, round 5 (2026-12-19): built on the locked 2b (coins, pumps, sheet), scaled up ----------
// each option = makeX (the locked moment with hooks) + its own additions; o.mute silences locked sounds it replaces
const addJ = (a, b) => [a[0] + b[0], a[1] + b[1]];
const SCALE = [262, 294, 330, 392, 440, 523, 587, 659, 784, 880, 1047, 1175, 1319, 1568, 1760];
const T2S = {
  'H.bolt': [(k = 0) => { tone(52 - k, .45, .6); tone(104, .2, .28, 'triangle'); noise(.05, .22, 500, 1); tone(SCALE[3 + k % 10], .5, .09, 'triangle', .01); }, .14],
  'H.tenth': [() => { tone(41, .9, .85); tone(82, .4, .45, 'triangle'); noise(.08, .35, 400, 1); [262, 392, 523, 659, 784].forEach((f, k) => tone(f, 1.2, .07, 'triangle', .02 * k)); }, .17],
  'RC.hit': [(k = 0) => { tone(SCALE[5 + k % 6] * 2, .07, .02, 'triangle'); }, .012],
  'RC.note': [(k = 0) => { tone(110, .06, .18); tone(SCALE[k % 15], .3, .07, 'triangle'); tone(SCALE[k % 15] * 2, .15, .02, 'sine'); }, .05],
  'SC.note': [(i = 0) => { const f = SCALE[Math.min(14, Math.floor(i * 15 / 40))]; tone(f, .45, .05, 'triangle'); tone(f * 2, .2, .012, 'sine'); tone(90, .03, .05); }, .035],
  'SC.pump': [(k = 0) => { const ch = [[131, 196], [131, 196, 330, 440], [65, 131, 196, 262, 330, 392, 523, 659]][k]; tone(48 - 4 * k, .5 + .25 * k, .5 + .15 * k); noise(.05, .2 + .08 * k, 480, 1); ch.forEach((f, q) => tone(f, k === 2 ? 2.4 : 1.1, k === 2 ? .07 : .05, 'triangle', .015 * q)); }, .15],
  'GS.lift': [(k = 0) => { tone([392, 440, 494, 523, 587][k % 5], .12, .035, 'triangle'); }, .025],
  'GS.hit': [(k = 0) => { const b = k === 4; tone(b ? 42 : 52, b ? .8 : .45, b ? .85 : .55); tone(b ? 84 : 104, .25, .3, 'triangle'); noise(.06, b ? .32 : .22, 480, 1); tone([392, 440, 494, 523, 659][k], .55, .09, 'triangle', .01); if (b) [523, 659, 784].forEach((f, q) => tone(f, 1, .06, 'triangle', .03 + .03 * q)); }, .15],
  'GS.roar': [() => { tone(55, .7, .5); tone(110, .5, .22, 'triangle'); [392, 494, 587, 784].forEach((f, k) => tone(f, .8, .07, 'triangle', .03 * k)); }, .12],
  'SV.strike': [() => { noise(.06, .22, 180, .8); tone(55, 3.2, .5); tone(110, 2.6, .18); tone(165, 2.2, .07); tone(330, 1.7, .025); }, .14],
  'SV.fly': [(k = 0) => { tone([523, 587, 659, 784, 880, 1047][k % 6], .1, .03, 'triangle'); }, .02],
  'SV.slam': [(k = 0) => { tone(70, .35, .5); tone(140, .15, .2, 'triangle'); noise(.04, .2, 420, 1); tone([294, 330, 392, 440, 523, 587][k % 6], .6, .06, 'triangle', .01); }, .12],
};
const rowYS = i => SH.top + 33 + i * 17, VALX = SH.x + SH.w - 56, GAINX = SH.x + SH.w - 12;
const ptList = P => { const L = []; let k = 0; for (let i = 0; i < 5; i++) { const [, , a, b] = STATS[i]; for (let p = 0; p < b - a; p++) L.push({ i, k: k++, t: P.starts[i] + p * P.GAP }); } return L; };
const gainOf = i => STATS[i][3] - STATS[i][2];
const ringsAt = (t, list) => { ctx.save(); ctx.globalCompositeOperation = 'lighter'; noPortrait(); list.forEach(([p, big]) => ringPump(t, p, big)); ctx.restore(); };
const burst = (x, y, n, sp, rgb = GOLDW, up = 0) => { for (let q = 0; q < n; q++) { const a = rnd(0, 6.28); lp({ x, y, vx: Math.cos(a) * rnd(sp * .5, sp), vy: Math.sin(a) * rnd(sp * .5, sp) - up, drag: 3, life: rnd(.3, .5), s: 2.6, rgb }); } };

// ---- B. Ten heavy strikes: after the coins, ten big gold bolts; each lights a notch on the frame's top rim, the tenth the 20 ----
const HV = P => { const t0 = P.DONE + .6; return i => t0 + i * .27; };
const notchX = i => 130 + i * 14, RIMY = PF.y + 8;
const boltX = i => i < 9 ? notchX(i) : LVX - 2, boltY = i => i < 9 ? BTOP : LVY - 6;
const OPT_HEAVY = makeX('B', 'B. Ten heavy strikes', 'The locked moment plays (coins, pumps, the sheet counting). Then, with the sheet open, ten big gold bolts come down one after another, a quarter second apart, each straight through a notch on the frame’s top rim into the health bar: a deep hit a note higher each time, a pump of the bars, the frame jolting down, sparks. Each notch it passes stays lit, so a row of nine fills across the top of the frame. The tenth bolt comes down on the level number itself: the 20 flares big and white-gold with the deepest hit and a chord, the biggest pump, and the whole lit row flashes with it.', {
  len: 7.6,
  lv(t, P) { const T9 = HV(P)(9); if (t < T9) return {}; const u = t - T9; return { lvScale: 1 + 1.4 * Math.exp(-u * 6), lvCol: u < .35 ? '#fff6d0' : '#ffd100' }; },
  jolt(t, P) { const T = HV(P); let x = 0, y = 0; for (let i = 0; i < 10; i++) { const b = i === 9 ? 3.2 : 1; x += shake(t - T(i), 1.2 * b); y += Math.max(0, shake(t - T(i), 2.6 * b, 50, 14)); } return [x, y]; },
  inner(t, P) { const T = HV(P), T9 = T(9), all = t >= T9 ? Math.exp(-(t - T9) * 3) : 0, fade = 1 - clamp((t - (P.CLOSE + .1)) / .4);
    for (let i = 0; i < 9; i++) { const lit = t >= T(i), u = t - T(i), x = notchX(i);
      ctx.fillStyle = lit ? `rgba(255,214,110,${fade})` : 'rgba(255,211,106,.22)'; if (!lit && t < T(0) - .4) ctx.fillStyle = `rgba(255,211,106,${.22 * clamp((t - (T(0) - .9)) / .5)})`;
      ctx.fillRect(x - 2, RIMY - 6, 4, 12);
      if (lit) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(x, RIMY, 12 + 16 * all, GOLD, (.45 + .5 * all + .6 * Math.exp(-u * 6)) * fade); ctx.restore(); } } },
  post(t, P, key) { const T = HV(P);
    for (let i = 0; i < 10; i++) { const ti = T(i), x = boltX(i), y = boltY(i), big = i === 9;
      at(key + '.hb' + i, ti, () => { tsnd(big ? 'H.tenth' : 'H.bolt', i); lp({ kind: 'flash', x, y, s: big ? 170 : 64, life: big ? .45 : .26, rgb: CL, a: .95 }); burst(x, y, big ? 34 : 10, big ? 230 : 150, GOLDW, 60);
        if (big) { lp({ kind: 'glint', x: LVX + 4, y: LVY - 8, s: 22, life: .8 }); ringSparks(1.6); for (let q = 0; q < 9; q++) lp({ kind: 'flash', x: notchX(q), y: RIMY, s: 30, life: .35, rgb: GOLD, a: .8 }); } });
      const u = (t - (ti - .16)) / .16; ctx.save(); ctx.globalCompositeOperation = 'lighter';
      if (u >= 0 && u < 1) { const sx = x + 46, sy = -30, e = eIn(u), e0 = eIn(Math.max(0, u - .35)); const cx = sx + (x - sx) * e, cy = sy + (y - sy) * e, px = sx + (x - sx) * e0, py = sy + (y - sy) * e0; lstreak(px, py, cx, cy, big ? 32 : 22, 1, GOLD); lspark(cx, cy, big ? 9 : 6, 1, GOLDW); }
      // the bolt's path stays lit for a moment after it lands
      const v = t - ti; if (v >= 0 && v < .3) { const a = 1 - v / .3; lstreak(x + 46, -30, x, y, (big ? 18 : 11) * a, .7 * a, GOLD);
        if (!big) { const g = ctx.createLinearGradient(x - 26, 0, x + 26, 0); g.addColorStop(0, `rgba(${GOLDW},0)`); g.addColorStop(.5, `rgba(255,255,255,${a})`); g.addColorStop(1, `rgba(${GOLDW},0)`); ctx.strokeStyle = g; ctx.lineWidth = 4; ctx.beginPath(); ctx.moveTo(x - 26, BTOP); ctx.lineTo(x + 26, BTOP); ctx.stroke(); } }
      ctx.restore(); }
    ringsAt(t, [...Array(10).keys()].map(i => [T(i), i === 9 ? 1.7 : .55])); } });

// ---- C. Ricochet to sheet: every stat point is a coin that strikes the bars and drops into its row ----
const OPT_RICO = Object.assign(makeX('C', 'C. Ricochet to sheet', 'The locked moment, with the counting slowed a little so each point can be seen. Every stat point is its own bigger coin: it streaks in from the upper right, strikes the top of the health bar with a bright tick, hops up off it and drops straight down in front of the bars into its row, landing on the number as it counts up: a flash, a little spray of sparks and a note, each point one note higher than the last, so the ten points climb a scale. The locked coins, pumps, gains and finish play as they are.', {
  gap: .17, len: 7.2,
  post(t, P, key) { ptList(P).forEach(({ i, k, t: tl }) => { const ry = rowYS(i) + 8, hx = VALX + 16 + (k % 3) * 6, tb = tl - .26, sx = hx + 90 + (k % 4) * 14, sy = -24 - (k % 3) * 10;
      at(key + '.rh' + k, tb, () => { tsnd('RC.hit', k); lp({ kind: 'flash', x: hx, y: BTOP, s: 30, life: .2, rgb: CL, a: .9 }); for (let q = 0; q < 4; q++) lp({ x: hx, y: BTOP, vx: rnd(-80, 80), vy: -rnd(60, 140), drag: 3, life: .3, s: 2.4, rgb: GOLDW }); });
      at(key + '.rl' + k, tl, () => { tsnd('RC.note', k); lp({ kind: 'flash', x: VALX - 14, y: ry, s: 24, life: .2, rgb: CL, a: .6 }); burst(VALX - 10, ry, 6, 120); });
      ctx.save(); ctx.globalCompositeOperation = 'lighter';
      const u = (t - (tb - .22)) / .22; if (u >= 0 && u < 1) { const e = eIn(u), e0 = eIn(Math.max(0, u - .3)); lstreak(sx + (hx - sx) * e0, sy + (BTOP - sy) * e0, sx + (hx - sx) * e, sy + (BTOP - sy) * e, 9, 1, GOLD); lspark(sx + (hx - sx) * e, sy + (BTOP - sy) * e, 4, 1, GOLDW); }
      // the hop: up off the bar, then straight down in front of the bars into the row
      const w = (t - tb) / (tl - tb); if (w >= 0 && w < 1) { const pos = q => [hx + (VALX - hx) * q, BTOP - 30 * q * (1 - q) * 4 * .6 + (ry - BTOP) * q * q]; const [x, y] = pos(w), [px, py] = pos(Math.max(0, w - .2)); lstreak(px, py, x, y, 7, .9, GOLD); lspark(x, y, 3, 1, GOLDW); }
      ctx.restore(); }); } }), { mute: { 'T7b.strike': 1 } });

// ---- D. Struck chord: every coin a note up a scale, the pumps add harmony, the last hit the full chord ----
const SCP = P => [[BLOW + .4, 0], [P.ends[2], 1], [P.DONE, 2]];
const OPT_CHORD = Object.assign(makeX('D', 'D. Struck chord', 'Led by sound (turn it on). The locked moment, but every coin that strikes the bars plays the next note of a rising scale, so the forty hits climb three octaves. Each of the three pumps adds harmony that keeps ringing: two low notes, then four, and the last hit lands the full chord with a deep hit. The light follows the music: each hit flashes a little bigger than the one before, the bars’ bottom edge lights on the first pump and the top edge on the second, and they keep glowing. On the last hit both edges and the whole frame flash white, a much bigger ring goes out, the frame kicks, and the glow fades as the chord rings out.', {
  jolt(t, P) { const D = P.DONE; return [shake(t - D, 4), Math.max(0, shake(t - D, 5, 40, 10))]; },
  post(t, P, key) { const sc = SCP(P), D = P.DONE;
    (S.mo || []).forEach((m, i) => at(key + '.sn' + i, m.ta, () => { tsnd('SC.note', i); lp({ kind: 'flash', x: m.tx, y: m.ty, s: 20 + i * 1.1, life: .25, rgb: CL, a: .6 + .01 * i }); }));
    sc.forEach(([p, k]) => at(key + '.sp' + k, p, () => { tsnd('SC.pump', k); if (k === 2) { lp({ kind: 'flash', x: PF.bx + PF.bw / 2, y: BYC, s: 200, life: .45, rgb: '255,236,190', a: .5 }); ringSparks(2.2); burst(LVX, LVY, 16, 200); } }));
    const R = barsR(), fade = t > D ? Math.exp(-(t - D - .2) * 1.2) : 1, fin = t >= D ? Math.exp(-(t - D) * 5) : 0;
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    [[sc[0][0], R[1] + R[3]], [sc[1][0], R[1]]].forEach(([p, y]) => { if (t < p) return; const a = Math.min(1, (t - p) / .1) * fade * (.55 + .1 * Math.sin((t - p) * 9)) + .5 * fin;
      const g = ctx.createLinearGradient(R[0], 0, R[0] + R[2], 0); g.addColorStop(0, `rgba(${GOLD},0)`); g.addColorStop(.15, `rgba(255,236,190,${Math.min(1, a)})`); g.addColorStop(.85, `rgba(255,236,190,${Math.min(1, a)})`); g.addColorStop(1, `rgba(${GOLD},0)`); ctx.fillStyle = g; ctx.fillRect(R[0] - 6, y - 1.5, R[2] + 12, 3);
      for (let q = 0; q <= 6; q++) lglow(R[0] + R[2] * q / 6, y, 10, GOLD, .25 * Math.min(1, a)); });
    if (fin > .01) { ctx.strokeStyle = `rgba(255,250,235,${fin})`; ctx.lineWidth = 2; ctx.beginPath(); ctx.roundRect(PF.x + 30, PF.y + 8, PF.w - 30, PF.h - 14, 8); ctx.stroke(); lglow(PF.x + PF.w / 2 + 20, PF.y + PF.h / 2, 160, GOLD, .18 * fin); }
    ctx.restore(); ringsAt(t, [[D, 1.9]]); } }), { mute: { 'S.tink': 1, 'R.pump': 1, 'P.roar': 1 } });

// ---- E. Gains strike back: after the count each gain flies up out of its row and slams into the bars, biggest last ----
const GSO = (() => [0, 1, 2, 3, 4].sort((a, b) => gainOf(a) - gainOf(b) || a - b))();
const GST = (P, n) => P.DONE + .55 + n * .36;
const OPT_BACK = Object.assign(makeX('E', 'E. Gains strike back', 'The locked moment plays, the sheet counts, then the gains hit back. One by one, smallest first, each row’s “+N” lifts out of the sheet with a soft note, glows, and shoots up into the underside of the bars like a gold bolt: a deep hit, a pump of the bars, the frame kicking up, sparks, each hit a step heavier. The biggest gain (here Intellect +3) goes last, bigger and hardest: the biggest pump, a chord, and the ember finish rising off the bars after it.', {
  len: 6.9,
  jolt(t, P) { let x = 0, y = 0; GSO.forEach((r, n) => { const th = GST(P, n) + .34, b = n === 4 ? 3 : 1 + .25 * n; x += shake(t - th, 1.1 * b); y += Math.min(0, -Math.abs(shake(t - th, 2.2 * b, 50, 14))); }); return [x, y]; },
  post(t, P, key) { const pumps = [];
    GSO.forEach((i, n) => { const t0 = GST(P, n), tf = t0 + .12, th = tf + .22, big = n === 4, ry = rowYS(i) + 8, hx = PF.bx + 34 + n * 26, s = `+${gainOf(i)}`;
      pumps.push([th, big ? 1.8 : .5 + .15 * n]);
      at(key + '.gl' + n, t0, () => { tsnd('GS.lift', n); lp({ kind: 'flash', x: GAINX, y: ry, s: 34, life: .25, rgb: '200,255,160', a: .7 }); });
      at(key + '.gh' + n, th, () => { tsnd('GS.hit', n); lp({ kind: 'flash', x: hx, y: BBOT, s: big ? 180 : 60 + 12 * n, life: big ? .45 : .28, rgb: CL, a: .95 }); burst(hx, BBOT, big ? 30 : 10, big ? 230 : 150, GOLDW); if (big) ringSparks(1.8); });
      if (big) { at(key + '.gr', th + .08, () => tsnd('GS.roar')); emberFinish(t, th + .08, key + 'g'); }
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; const fs = big ? 26 : 19;
      if (t >= t0 && t < tf) { const u = (t - t0) / (tf - t0); lglow(GAINX, ry - 6 * u, 18, GOLD, .6); txt(s, GAINX, ry - 6 * u + 5, `800 ${fs}px ${F}`, '#fff2c8', 'center'); }
      if (t >= tf && t < th) { const u = eIn((t - tf) / (th - tf)), u0 = eIn(Math.max(0, (t - tf) / (th - tf) - .3)), x = GAINX + (hx - GAINX) * u, y = ry - 6 + (BBOT - ry + 6) * u, px = GAINX + (hx - GAINX) * u0, py = ry - 6 + (BBOT - ry + 6) * u0;
        lstreak(px, py, x, y, big ? 16 : 11, 1, GOLD); lglow(x, y, big ? 30 : 20, GOLD, .7); txt(s, x, y + 5, `800 ${fs}px ${F}`, '#fff6dc', 'center'); }
      ctx.restore(); });
    ringsAt(t, pumps); } }), { mute: { 'P.roar': 1 } });

// ---- F. Souls line, gains fill it: a dark band and LEVEL 20 mid-screen; each finished gain flies up and slams into the line ----
const SVY = 380, SVL = 456, SVLS = [0, 1, 2, 3, 4, 5].map(i => i < 5 ? `+${gainOf(i)} ${STAT_NAMES[i].toUpperCase()}` : '+1 TALENT POINT');
const SV_STRIKE = BLOW + .35, SV_OUT = 5.9;
const svSlots = () => { const f = `600 21px ${F}`, ws = SVLS.map(s => tw(s, f) + s.length * 3), gap = 34, tot = ws.reduce((a, b) => a + b, 0) + gap * (ws.length - 1); let x = VW / 2 - tot / 2; return ws.map(w => { const c = x + w / 2; x += w + gap; return c; }); };
const OPT_SOULS = makeX('F', 'F. Souls line, gains fill it', 'Shown on the whole game screen. The locked moment plays on the frame (counting a little slower). On the ding a wide dark band forms across the middle of the screen and “LEVEL 20” fades up in large serif type on one deep, ringing tone, growing very slightly, as in Souls. Then, as each stat finishes counting on the sheet, its gain flies out of its row up to the band and slams into the line under the title with a thud and a note, the band jolting slightly: +2 Strength, +1 Agility … and last +1 Talent point. The full line holds a moment, then the band, title and line fade together while the sheet tucks away.', {
  gap: .2, len: 7.2, view: [0, 0, VW, VH],
  post(t, P, key) { const out = 1 - clamp((t - SV_OUT) / .9); if (out <= 0 || t < BLOW) return; const xs = svSlots(), srcT = i => i < 5 ? P.ends[i] + .14 : P.DONE + .45;
    at(key + '.vs', SV_STRIKE, () => tsnd('SV.strike'));
    let jy = 0; for (let i = 0; i < 6; i++) { const tl = srcT(i) + .45; jy += shake(t - tl, 2.2, 45, 12);
      at(key + '.vf' + i, srcT(i), () => tsnd('SV.fly', i)); at(key + '.vl' + i, tl, () => { tsnd('SV.slam', i); lp({ kind: 'flash', x: xs[i], y: SVL - 6, s: 70, life: .3, rgb: CL, a: .8 }); for (let q = 0; q < 10; q++) lp({ x: xs[i] + rnd(-50, 50), y: SVL + (q % 2 ? -20 : 8), vx: rnd(-60, 60), vy: (q % 2 ? -1 : 1) * rnd(40, 110), drag: 3, life: .4, s: 2.4, rgb: GOLDW }); }); }
    ctx.save(); ctx.globalAlpha = out;
    const bA = eOut(clamp((t - BLOW) / .7)), bt = SVY - 100 + jy, bb = SVY + 120 + jy, g = ctx.createLinearGradient(0, bt, 0, bb); g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(.25, `rgba(0,0,0,${.74 * bA})`); g.addColorStop(.75, `rgba(0,0,0,${.74 * bA})`); g.addColorStop(1, 'rgba(0,0,0,0)'); ctx.fillStyle = g; ctx.fillRect(-VW, bt, VW * 3, bb - bt);
    const a = eOut(clamp((t - SV_STRIKE) / 1.1)), sc = 1 + .05 * clamp((t - SV_STRIKE) / 4.5);
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.translate(VW / 2, SVY - 12 + jy); ctx.scale(1, .22); lglow(0, 0, 460, '255,200,120', .28 * a); ctx.restore();
    ctx.save(); ctx.translate(VW / 2, SVY + jy); ctx.scale(sc, sc); txt('LEVEL 20', 0, 34, `600 96px "Times New Roman", serif`, '#e8c87e', 'center', a, '22px'); ctx.restore();
    for (let i = 0; i < 6; i++) { const t0 = srcT(i), tl = t0 + .45, src = i < 5 ? [GAINX, rowYS(i) + 8] : [GAINX - 30, rowYS(5) + 12];
      if (t >= t0 && t < tl) { const u = eInOut((t - t0) / .45), u0 = eInOut(Math.max(0, (t - t0) / .45 - .18)), pos = q => { const a = (1 - q) * (1 - q), b = 2 * (1 - q) * q, c = q * q, cy = SVL + 70; return [a * src[0] + b * src[0] + c * xs[i], a * src[1] + b * cy + c * (SVL + jy)]; }, [x, y] = pos(u), [px, py] = pos(u0);
        ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(px, py, x, y, 9, .9, GOLD); lglow(x, y, 22, GOLD, .6); ctx.restore(); txt(SVLS[i], x, y + 6, `700 ${(13 + 8 * u).toFixed(1)}px ${F}`, '#fff2c8', 'center', 1, '3px'); }
      if (t >= tl) { const v = t - tl, s = 1 + .7 * Math.exp(-v * 18), hot = Math.exp(-v * 4); ctx.save(); ctx.translate(xs[i], SVL + jy); ctx.scale(s, s); txt(SVLS[i], 0, 7, `600 21px ${F}`, hot > .05 ? mixc([205, 191, 159], [255, 246, 220], hot) : '#cdbf9f', 'center', .95, '3px'); ctx.restore(); } }
    ctx.restore(); } });

const OPTS = { A: OPT_A, B: OPT_HEAVY, C: OPT_RICO, D: OPT_CHORD, E: OPT_BACK, F: OPT_SOULS };
const TPAGE = 'A,B,C,D,E'.split(','); for (const k of Object.keys(OPTS)) if (!TPAGE.includes(k)) delete OPTS[k];
