
// ---------- page 3: World tree, Wellspring, Water orb ----------
const WAT = '150,210,255', WATW = '225,242,255';
const T9S = {
  'WT.grip': [(k = 0) => { tone(70 - 3 * k, .3, .45, 'sine', 0, .8); tone(140, .12, .12, 'triangle', 0, .9); noise(.05, .15, 260, .9); }, .1],
  'WT.surge': [() => { tone(45, 1.4, .8, 'sine', 0, 1.5); tone(90, 1.0, .25, 'triangle', 0, 1.5); noise(.5, .1, 200, .7); [131, 196, 262].forEach((f, k) => tone(f, 1.4, .04, 'triangle', .3 + .1 * k)); }, .13],
  'WT.bloom': [(k = 0) => { const f = [523, 587, 659, 784, 880, 988][k % 6]; tone(f, .9, .035, 'sine'); tone(f * 2.01, .5, .01, 'sine', .01); }, .025],
  'WT.reach': [() => { tone(60, .5, .55); tone(120, .2, .2, 'triangle'); [392, 494, 587].forEach((f, k) => tone(f, 1.0, .04, 'triangle', .03 * k)); }, .12],
  'WT.sap': [(k = 0) => { tone([262, 330][k], .5, .05, 'sine', 0, 1.5); tone(80, .2, .2); }, .06],
  'WT.fruit': [(k = 0) => { tone(66, .22, .45); noise(.02, .08, 700, 1.2); const f = [392, 440, 494, 523, 587, 659, 784][k % 7]; tone(f, .9, .055, 'sine'); tone(f * 2.01, .5, .014, 'sine', .01); tone(f * 1.5, .6, .016, 'sine', .02); }, .11],
  'WT.heart': [() => { tone(36, 2.0, 1); tone(72, .8, .45, 'triangle'); noise(.15, .35, 300, .8); [131, 196, 262, 330, 392, 523, 659].forEach((f, k) => { tone(f, 2.4, .045, 'sine', .03 * k); tone(f * 2.01, 1.4, .01, 'sine', .03 * k); }); }, .17],
  'WT.seed': [(k = 0) => { tone(620 - 60 * k, .08, .06, 'triangle'); tone(300 - 30 * k, .06, .08, 'sine'); }, .03],
  'WT.tal': [() => { tone(48, .7, .7); [392, 494, 587, 784, 988].forEach((f, k) => tone(f, 1.5, .05, 'sine', .03 * k)); }, .14],
  'WT.fall': [(k = 0) => { tone([784, 659, 587, 523, 440, 392][k % 6], .5, .025, 'sine'); }, .015],
  'WS.burst': [() => { tone(42, 1.0, .85, 'sine', 0, 1.6); tone(84, .5, .3, 'triangle', 0, 1.6); noise(.18, .4, 260, .7); for (let q = 0; q < 10; q++) tone(900 + 140 * (q % 5), .06, .02, 'sine', .15 + q * .05, 1.4); }, .15],
  'WS.surge': [(k = 0) => { tone(60, .4, .5, 'sine', 0, 1.5); noise(.1, .2, 300, .8); const f = [392, 440, 494, 523, 587, 659, 784, 880][k % 8]; tone(f, .7, .05, 'sine', .12); tone(f * 2.01, .4, .012, 'sine', .13); for (let q = 0; q < 3; q++) tone(1000 + 160 * q, .05, .016, 'sine', .15 + q * .05, 1.4); }, .11],
  'WS.level': [() => { tone(34, 1.8, 1, 'sine', 0, 1.6); tone(68, .8, .45, 'triangle', 0, 1.5); noise(.25, .45, 260, .7); [131, 196, 262, 392, 523, 659].forEach((f, k) => tone(f, 2.2, .045, 'sine', .2 + .03 * k)); for (let q = 0; q < 12; q++) tone(900 + 120 * (q % 6), .06, .02, 'sine', .3 + q * .05, 1.4); }, .17],
  'WS.close': [(k = 0) => { tone([659, 587, 523, 440, 392, 330, 294, 262][k % 8], .3, .025, 'sine', 0, .7); }, .015],
  'WO.plink': [(k = 0) => { const f = [523, 587, 659, 784, 880, 988, 1175][k % 7]; tone(f, .14, .05, 'sine', 0, 1.6); tone(f * .5, .1, .02, 'sine'); }, .03],
  'WO.rise': [(k = 0) => { const f = [392, 440, 494, 523, 587, 659, 784, 880][k % 8]; tone(f, 1.0, .04, 'sine'); tone(f * 1.5, .8, .014, 'sine', .04); tone(70, .2, .15); }, .07],
  'WO.swell': [() => { tone(50, .5, .5, 'sine', 0, 1.6); tone(100, .5, .1, 'triangle', 0, 1.6); }, .07],
  'WO.burst': [() => { tone(32, 1.8, 1); tone(64, .6, .45, 'triangle'); noise(.22, .5, 280, .7); [131, 196, 262, 392, 523].forEach((f, k) => tone(f, 2.0, .045, 'sine', .03 * k)); for (let q = 0; q < 14; q++) tone(800 + 130 * (q % 7), .06, .02, 'sine', .05 + q * .04, 1.5); }, .17],
  'WO.land': [(k = 0) => { tone(62, .2, .45); noise(.05, .14, 320, .9); const f = [392, 440, 494, 523, 587, 659, 784, 880][k % 8]; tone(f, .4, .045, 'sine'); tone(1100 + 60 * k, .05, .015, 'sine', .03, 1.5); }, .1],
  'WO.mist': [(k = 0) => { tone([784, 659, 587, 523, 440, 392, 330, 294][k % 8], .3, .022, 'sine', 0, 1.3); }, .015],
};

// =============== B. World tree ===============
const WTX = 960, WTTOP = 300, WTE = 6.0;
const WTB = { a: [955, 365], c: [640, 92], b: [PF.x + PF.w + 2, 62] };   // the great branch to the frame
const wtBr = s => [qb(s, WTB.a[0], WTB.c[0], WTB.b[0]), qb(s, WTB.a[1], WTB.c[1], WTB.b[1])];
const WTS = [.9, .8, .7, .6, .5, .4, .3], WTH = [32, 84, 32, 84, 32, 84, 32];   // where each gain hangs on the branch, thread lengths
const WTF = r => 2.6 + r * .27, WTL = 4.55, WTT = 5.05;
function wtTree() { const S2 = [], L = []; let n = 0;
  const grow = (x, y, ang, len, d, t0) => { const x2 = x + Math.cos(ang) * len, y2 = y + Math.sin(ang) * len, d0 = .2; S2.push({ x, y, x2, y2, w: Math.max(1.2, 7 - d * 1.5), t0, d: d0 });
    if (d >= 4) { for (let q = 0; q < 5; q++) L.push({ x: x2 + rnd(-26, 26), y: y2 + rnd(-20, 14), r: rnd(5, 9), a: rnd(0, 3.14), t0: t0 + d0 + rnd(0, .25), n: n++ }); return; }
    const k = d === 0 ? 3 : 2; for (let q = 0; q < k; q++) grow(x2, y2, ang + (q - (k - 1) / 2) * rnd(.5, .75) + rnd(-.12, .12), len * rnd(.66, .78), d + 1, t0 + d0); };
  grow(WTX, WTTOP + 10, -Math.PI / 2 - .25, 70, 0, 1.1); grow(WTX, WTTOP + 10, -Math.PI / 2 + .3, 64, 0, 1.12); grow(WTX + 4, WTTOP + 70, -.5, 70, 1, 1.05);
  return { S: S2, L }; }
const OPT_TREE = makeW('B', 'B. World tree', 'A whole scene of one mythical tree, growing out of your XP bar on the right half of the screen, away from your character. On the ding glowing roots creep out and grip the XP bar, each with a deep creak. Then an ancient trunk surges up with a rising roar, light running up the runes in its bark, and branches fork out into a canopy of glowing leaves that bloom with soft bells. One great branch reaches all the way across to your frame and touches it; green and blue sap runs down it into your bars. Then your gains ripen along the branch one by one: a bud swells and opens with a note, and its gain hangs from it on a thread of light (the biggest gain glows gold). The heart of the canopy opens with the deepest chord and LEVEL 20 shines out of it as your badge pops; a golden seed falls from the heart, bounces off the branch and lands, opening into the talent point. At the end the leaves turn gold and fall like autumn, the gains drop with them, and the tree sinks back into your XP bar.', {
  len: 7.7, lvT: WTL, hpT: 2.25,
  under(t) { vign(.42 * clamp(t / .6) * (1 - clamp((t - WTE - .8) / .7))); },
  over(t, k) { if (!S['wt' + k]) S['wt' + k] = wtTree(); const TR = S['wt' + k], sink = t >= WTE + .5 ? eIn(clamp((t - WTE - .5) / .9)) : 0, clipY = WTTOP - 260 + (XB.y - WTTOP + 260) * sink, autumn = clamp((t - WTE) / .5);
    const gcol = mixc([255, 211, 106], [255, 150, 60], autumn);
    ctx.save(); if (sink > 0) { ctx.beginPath(); ctx.rect(0, clipY, VW, VH); ctx.clip(); }
    // roots grip the XP bar
    [[-1, 120], [1, 140], [-1, 230], [1, 250], [-1, 330], [1, 340]].forEach(([s, d], q) => { const t0 = .12 + q * .06, u = eOut(clamp((t - t0) / .35)); if (u <= 0) return; at(k + '.g' + q, t0 + .3, () => { tsnd('WT.grip', q); lp({ kind: 'glint', x: WTX + s * d, y: XB.y, s: 10, life: .4 }); });
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.lineCap = 'round'; ctx.beginPath(); const N = 16; for (let m = 0; m <= N * u; m++) { const v = m / N, x = WTX + s * d * v, y = XB.y - 6 - 18 * Math.sin(v * Math.PI) * (1 - v * .5) + 8 * v; m ? ctx.lineTo(x, y) : ctx.moveTo(x, y); }
      ctx.strokeStyle = `rgba(255,196,80,.18)`; ctx.lineWidth = 9 - q; ctx.stroke(); ctx.strokeStyle = gcol; ctx.lineWidth = 3.4 - q * .35; ctx.stroke(); ctx.restore(); });
    // the trunk surges up: dark bark with lit edges and runes of light running up it
    at(k + '.su', .45, () => tsnd('WT.surge'));
    const tu = eOut(clamp((t - .45) / .7)), ty = XB.y - (XB.y - WTTOP) * tu;
    if (tu > 0) { const wAt = y => 26 - 15 * (XB.y - y) / (XB.y - WTTOP), xAt = y => WTX + 10 * Math.sin((XB.y - y) * .012);
      ctx.save(); ctx.beginPath(); for (let y = XB.y; y >= ty; y -= 6) ctx.lineTo(xAt(y) - wAt(y), y); for (let y = ty; y <= XB.y; y += 6) ctx.lineTo(xAt(y) + wAt(y), y); ctx.closePath(); ctx.fillStyle = 'rgba(22,15,9,.95)'; ctx.fill();
      ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = gcol; ctx.globalAlpha = .65; ctx.lineWidth = 1.6; ctx.stroke(); ctx.globalAlpha = 1;
      for (let b = -1; b <= 1; b++) { ctx.beginPath(); for (let y = XB.y; y >= ty; y -= 8) ctx.lineTo(xAt(y) + b * wAt(y) * .45 + 2 * Math.sin(y * .05 + b), y); ctx.strokeStyle = 'rgba(255,196,80,.22)'; ctx.lineWidth = 1; ctx.stroke(); }
      for (let m = 0; m < 6; m++) { const v = ((t * .55 + m / 6) % 1), y = XB.y - (XB.y - ty) * v; if (y > ty) { lglow(xAt(y), y, 12, GOLD, .5); ctx.fillStyle = 'rgba(255,236,190,.9)'; ctx.fillRect(xAt(y) - 3, y - 1, 6, 2); ctx.fillRect(xAt(y) - 1, y - 4, 2, 8); } }
      if (tu < 1) { lglow(xAt(ty), ty, 40, GOLD, .7); if (S.dt > 0) lp({ x: xAt(ty) + rnd(-12, 12), y: ty, vx: rnd(-60, 60), vy: rnd(-40, 30), drag: 2, life: .4, s: 1.6, rgb: GOLDW }); }
      ctx.restore(); }
    // branches and the canopy
    ctx.save(); ctx.lineCap = 'round'; TR.S.forEach(s => { const u = eOut(clamp((t - s.t0) / s.d)); if (u <= 0) return; const x = s.x + (s.x2 - s.x) * u, y = s.y + (s.y2 - s.y) * u; ctx.strokeStyle = 'rgba(22,15,9,.95)'; ctx.lineWidth = s.w + 2; ctx.beginPath(); ctx.moveTo(s.x, s.y); ctx.lineTo(x, y); ctx.stroke();
      ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = gcol; ctx.globalAlpha = .55; ctx.lineWidth = Math.max(1, s.w * .35); ctx.stroke(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over'; });
    ctx.restore();
    const heartG = t >= WTL ? Math.exp(-(t - WTL) * 1.2) : 0;
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(WTX, 190, 210, GOLD, .12 * clamp((t - 1.3) / .5) * (1 - autumn) + .4 * heartG);
    TR.L.forEach((l, q) => { if (t < l.t0) return; if (q % 9 === 0) at(k + '.lf' + q, l.t0, () => tsnd('WT.bloom', q / 9)); const u = eOut(clamp((t - l.t0) / .25)), fall = t >= WTE + (q % 13) * .05 ? (t - WTE - (q % 13) * .05) : 0; if (fall > 1.6) return;
      const x = l.x + Math.sin(fall * 3 + q) * 20 * Math.min(1, fall), y = l.y + 140 * fall * fall + 30 * fall, br = .75 + .25 * Math.sin(t * 2 + q), col = autumn > 0 ? (q % 3 ? '255,170,70' : '255,210,110') : (q % 4 ? '255,211,106' : '255,236,190'), a = u * (1 - clamp((fall - 1.1) / .5)) * br;
      ctx.save(); ctx.translate(x, y); ctx.rotate(l.a + fall * 4); ctx.scale(1, .55); lglow(0, 0, l.r * 1.8 * u, col, .5 * a); ctx.fillStyle = `rgba(${col},${.85 * a})`; ctx.beginPath(); ctx.ellipse(0, 0, l.r * u, l.r * .5 * u, 0, 0, 7); ctx.fill(); ctx.restore(); });
    ctx.restore();
    ctx.restore();   // the sink clip
    // the great branch reaches the frame
    const bu = eOut(clamp((t - 1.3) / .7)), bout = t >= WTE + .3 ? clamp((t - WTE - .3) / .6) : 0;
    at(k + '.re', 2.0, () => { tsnd('WT.reach'); lp({ kind: 'flash', x: WTB.b[0], y: WTB.b[1], s: 120, life: .35, rgb: CL, a: .8 }); burst(WTB.b[0], WTB.b[1], 12, 200); });
    if (bu > 0 && bout < 1) { const s1 = bout > 0 ? 1 - bout : bu, N = 40; ctx.save(); ctx.lineCap = 'round';
      for (const [lw, st, op] of [[15, 'rgba(22,15,9,.95)', 'source-over'], [3, gcol, 'lighter']]) { ctx.globalCompositeOperation = op; ctx.strokeStyle = st; for (let m = 0; m < N * s1; m++) { const v0 = m / N, v1 = Math.min(s1, (m + 1) / N), [x0, y0] = wtBr(v0), [x1, y1] = wtBr(v1); ctx.lineWidth = (lw * (1 - v0 * .6)) * (op === 'lighter' ? .7 : 1); ctx.globalAlpha = op === 'lighter' ? .85 : 1; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); } }
      ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'lighter'; if (bu < 1) { const [x, y] = wtBr(bu); lglow(x, y, 26, GOLD, .8); }
      // sap: green and blue lights run down the branch into the bars
      [0, 1].forEach(q => { const t0 = 2.05 + q * .12, u = clamp((t - t0) / .35); if (u <= 0 || u >= 1) return; const [x, y] = wtBr(eIn(u)); at(k + '.sp' + q, t0, () => tsnd('WT.sap', q)); lglow(x, y, 20, GL[q][3], .9); lspark(x, y, 4, 1, GL[q][3]); });
      ctx.restore(); }
    // the gains ripen along the branch and hang from it
    for (let r = 0; r < 7; r++) { const T = WTF(r), [x, y] = wtBr(WTS[r]), hl = WTH[r], big = r === BIGG; if (t < T - .3) continue; const fall = t >= WTE + .1 + r * .06 ? t - WTE - .1 - r * .06 : 0; if (fall > .8) continue;
      at(k + '.fr' + r, T, () => { tsnd('WT.fruit', r); lp({ kind: 'flash', x, y, s: big ? 110 : 70, life: .35, rgb: GL[r][3], a: .6 }); burst(x, y, big ? 16 : 8, 140, GL[r][3]); });
      if (fall > 0 && fall < .05) at(k + '.fa' + r, WTE + .1 + r * .06, () => r % 2 || tsnd('WT.fall', r));
      const bud = clamp((t - T + .3) / .3), age = t - T; ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(x, y, 10 + 12 * bud, GL[r][3], .7 * (1 - clamp(age / .6) * .5)); lspark(x, y, 2 + 2 * bud, 1, GL[r][3]); ctx.restore();
      if (age < 0) continue; const drop = Math.min(1, eOut(clamp(age / .25))), sway = Math.sin(age * 2.2 + r) * 3 * (1 - fall), ty2 = y + hl * drop + 160 * fall * fall, a = 1 - clamp(fall / .8);
      thr(x, y, x + sway, y + hl * drop - 14, .7 * a * (1 - fall * 2), 1, GL[r][3]);
      ctx.save(); ctx.globalAlpha = a; const s = bmp(age, .3, 10), w = gainW(r, 20); ctx.translate(x + sway, ty2); ctx.rotate(sway * .01 + fall * .6); ctx.scale(s, s); if (big) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, -6, 60, GOLD, .3 + .12 * Math.sin(age * 4)); ctx.restore(); } gainRow(-w / 2, 4, r, { sz: 22, noVal: true }); ctx.restore(); }
    // the canopy heart opens: LEVEL 20
    at(k + '.ht', WTL, () => { tsnd('WT.heart'); lp({ kind: 'flash', x: WTX, y: 190, s: 420, life: .6, rgb: CL, a: .95 }); burst(WTX, 190, 50, 380); for (let q = 0; q < 6; q++) lp({ kind: 'glint', x: WTX + rnd(-140, 140), y: 190 + rnd(-60, 60), s: rnd(10, 16), life: .6 }); });
    if (t >= WTL - .2) { const age = t - WTL, op = eOut(clamp((age + .2) / .3)), out = clamp((t - WTE - .4) / .5); ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.globalAlpha = 1 - out;
      for (let p = 0; p < 8; p++) { const a = p * .785 + .2, rr = 60 * op; ctx.save(); ctx.translate(WTX + Math.cos(a) * rr * .6, 180 + Math.sin(a) * rr * .45); ctx.rotate(a); ctx.scale(1, .3); lglow(0, 0, rr * .7, GOLD, .45); ctx.restore(); }
      if (age > 0 && age < .7) { ctx.strokeStyle = `rgba(255,225,150,${.8 * (1 - age / .7)})`; ctx.lineWidth = 2; ctx.beginPath(); ctx.ellipse(WTX, 185, 40 + 240 * eOut(age / .7), (40 + 240 * eOut(age / .7)) * .4, 0, 0, 7); ctx.stroke(); }
      ctx.restore(); if (age >= 0) { const s = (.5 + .5 * op) * bmp(age, .2, 8); ctx.save(); ctx.globalAlpha = 1 - out; ctx.translate(WTX, 200); ctx.scale(s, s); { ctx.save(); ctx.scale(1, .32); const g = ctx.createRadialGradient(0, -60, 10, 0, -60, 190); g.addColorStop(0, 'rgba(10,6,2,.85)'); g.addColorStop(.55, 'rgba(10,6,2,.6)'); g.addColorStop(1, 'rgba(10,6,2,0)'); ctx.fillStyle = g; ctx.fillRect(-200, -260, 400, 400); ctx.restore(); } txt('LEVEL 20', 0, 0, `700 54px ${SERIF}`, '#ffd36a', 'center', 1, '4px'); ctx.restore(); } }
    // the golden seed: falls from the heart, bounces off the branch, lands and opens into the talent point
    if (t >= WTT) { const [bx, by] = wtBr(.12), tx = 760, tyy = 470, f1 = .32, f2 = .5, age = t - WTT, out = clamp((t - WTE - .4) / .5); let x, y;
      if (age < f1) { const u = eIn(age / f1); x = WTX + (bx - WTX) * u; y = 215 + (by - 215) * u; } else if (age < f1 + f2) { const u = (age - f1) / f2; x = bx + (tx - bx) * u; y = by + (tyy - by) * u - 90 * Math.sin(u * Math.PI) * (1 - u * .4); } else { x = tx; y = tyy; }
      at(k + '.sd0', WTT + f1, () => { tsnd('WT.seed', 0); burst(bx, by, 6, 120); }); at(k + '.sd1', WTT + f1 + f2, () => { tsnd('WT.tal'); lp({ kind: 'flash', x: tx, y: tyy, s: 200, life: .4, rgb: '255,211,106', a: .8 }); burst(tx, tyy, 26, 260); });
      ctx.save(); ctx.globalAlpha = 1 - out; ctx.globalCompositeOperation = 'lighter'; if (age < f1 + f2) { lglow(x, y, 16, GOLD, .9); lspark(x, y, 4, 1, GOLDW); } ctx.restore();
      if (age >= f1 + f2) { const a2 = age - f1 - f2, s = bmp(a2, .5, 10); ctx.save(); ctx.globalAlpha = 1 - out; ctx.translate(tx, tyy + 10); ctx.scale(s, s); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, -8, 90, GOLD, .3 * Math.exp(-a2 * 1.5)); ctx.restore(); txt('+1 Talent point', 0, 0, `800 26px ${F}`, '#ffd36a', 'center'); ctx.restore(); } } } });

// =============== C. Wellspring ===============
const WSP = { x: 200, y: 448, rx: 170, ry: 24 }, WSJ = 180, WSR = r => 180 + r * 33, WSL = 3.95, WSO = 6.0;
const WSS = r => 1.25 + r * .3;   // each gain's surge
function wsJet(x, y0, top, w, a) { if (a <= 0 || y0 - top < 2) return; ctx.save(); ctx.globalCompositeOperation = 'lighter'; const g = ctx.createLinearGradient(0, top, 0, y0); g.addColorStop(0, `rgba(${WATW},${.9 * a})`); g.addColorStop(1, `rgba(${WAT},${.35 * a})`);
  ctx.fillStyle = g; ctx.beginPath(); const N = 14; for (let m = 0; m <= N; m++) { const v = m / N, y = top + (y0 - top) * v; ctx.lineTo(x - w / 2 * (.6 + .4 * v) + 1.5 * Math.sin(y * .08 + S.t * 20), y); } for (let m = N; m >= 0; m--) { const v = m / N, y = top + (y0 - top) * v; ctx.lineTo(x + w / 2 * (.6 + .4 * v) + 1.5 * Math.sin(y * .09 - S.t * 18), y); } ctx.closePath(); ctx.fill();
  ctx.fillStyle = `rgba(255,255,255,${.6 * a})`; ctx.fillRect(x - 1, top, 2, y0 - top); lglow(x, top, w * 1.6, WAT, .6 * a); ctx.restore(); }
const wsH = (t, T, top, up = .25, hold = .1, dn = .35) => { if (t < T) return null; const a = t - T; if (a < up) return [WSP.y - (WSP.y - top) * eOut(a / up), WSP.y]; if (a < up + hold) return [top + 3 * Math.sin(a * 40), WSP.y]; if (a < up + hold + dn) { const u = (a - up - hold) / dn; return [top + (WSP.y - top) * eIn(u) * .2, WSP.y - (WSP.y - top) * eIn(u)]; } return null; };
const OPT_WELL2 = makeW('C', 'C. Wellspring', 'A compact scene under your frame, about one spring. On the ding a pool of light-water opens under your frame and wells up, rippling. Then the spring bursts: a jet of water shoots up with a deep rush and a patter of droplets, and falls back. Surge after surge follows, each carrying one gain on its crown up to its row (health first), cresting with a bright splash and a note, then falling back into the pool and leaving the gain floating there, gently bobbing; each surge sends rings across the pool. The biggest gain rides a stronger surge and glows. The tallest surge comes last, beside the others: it carries LEVEL 20 up on its crown with the deepest chord and a shower of droplets, and your badge pops. The water calms; at the end the rows sink back into the pool one by one and it closes.', {
  len: 7.3, lvT: WSL + .3, hpT: WSS(0) + .25,
  over(t, k) { const op = eOut(clamp((t - .1) / .45)), cl = t >= WSO + .9 ? clamp((t - WSO - .9) / .4) : 0, rx = WSP.rx * op * (1 - eIn(cl)), ry = WSP.ry * op * (1 - eIn(cl));
    const surges = [[.7, 200, 22, 'b'], ...Array.from({ length: 8 }, (_, r) => [WSS(r), WSR(r) - 12, r === BIGG ? 22 : 15, r]), [WSL, 152, 30, 'L']];
    // the pool
    if (rx > 1) { ctx.save(); ctx.fillStyle = 'rgba(6,14,26,.85)'; ctx.beginPath(); ctx.ellipse(WSP.x, WSP.y, rx, ry, 0, 0, 7); ctx.fill(); ctx.globalCompositeOperation = 'lighter';
      const g = ctx.createRadialGradient(WSP.x, WSP.y, 0, WSP.x, WSP.y, rx); g.addColorStop(0, `rgba(${WAT},.28)`); g.addColorStop(1, `rgba(${WAT},.04)`); ctx.fillStyle = g; ctx.fill();
      ctx.strokeStyle = `rgba(${WATW},.7)`; ctx.lineWidth = 1.6; ctx.stroke();
      surges.forEach(([T, , , id]) => { for (let m = 0; m < 2; m++) { const a = t - T - m * .18; if (a < 0 || a > 1.1) continue; const u = a / 1.1, r2 = 12 + (rx - 12) * eOut(u); ctx.strokeStyle = `rgba(${WATW},${.6 * (1 - u)})`; ctx.lineWidth = 1.2; ctx.beginPath(); ctx.ellipse(id === 'L' ? WSP.x + 150 : WSJ, WSP.y, Math.min(r2, rx), Math.min(r2, rx) * ry / rx, 0, 0, 7); ctx.stroke(); } });
      for (let m = 0; m < 3; m++) { const u = ((t * .4 + m / 3) % 1); ctx.strokeStyle = `rgba(${WAT},${.25 * (1 - u)})`; ctx.beginPath(); ctx.ellipse(WSP.x, WSP.y, rx * u, ry * u, 0, 0, 7); ctx.stroke(); }
      ctx.restore(); }
    // the surges
    surges.forEach(([T, top, w, id], q) => { const x = id === 'L' ? WSP.x + 150 : WSJ, h = wsH(t, T, top, id === 'L' ? .32 : .25, id === 'L' ? .18 : .1); const crest = T + (id === 'L' ? .32 : .25);
      at(k + '.s' + q, T, () => { if (id === 'b') tsnd('WS.burst'); else if (id === 'L') tsnd('WS.level'); else tsnd('WS.surge', id); });
      at(k + '.c' + q, crest, () => { const n = id === 'L' ? 40 : id === 'b' ? 26 : 10; for (let m = 0; m < n; m++) lp({ x: x + rnd(-6, 6), y: top, vx: rnd(-1, 1) * (id === 'L' ? 220 : 130), vy: -rnd(40, id === 'L' ? 260 : 160), g: 700, life: rnd(.4, .8), s: rnd(1.4, 2.6), rgb: m % 3 ? WATW : WAT, land: WSP.y });
        if (id === 'L') { lp({ kind: 'flash', x, y: top, s: 320, life: .5, rgb: WAT, a: .85 }); lp({ kind: 'flash', x: PF.lvx - 9, y: PF.lvy, s: 90, life: .4, rgb: CL, a: .7 }); } else if (id !== 'b') lp({ kind: 'flash', x, y: top, s: id === BIGG ? 120 : 70, life: .3, rgb: WAT, a: .6 }); });
      if (h) wsJet(x, h[1], h[0], w, 1); });
    // the gains: ride the crest up, then float in their rows
    for (let r = 0; r < 8; r++) { const T = WSS(r), up = .25, y = WSR(r), big = r === BIGG; if (t < T) continue; const age = t - T, sk = WSO + (7 - r) * .1, sa = t >= sk ? clamp((t - sk) / .35) : 0; if (sa >= 1) continue; if (t >= sk) at(k + '.k' + r, sk, () => tsnd('WS.close', r));
      const ry2 = age < up ? WSP.y - (WSP.y - y) * eOut(age / up) : y + 1.5 * Math.sin(age * 2.2 + r), yy = ry2 + (WSP.y - y) * eIn(sa), w = r < 7 ? gainW(r, 24) : tw('+1 Talent point', `800 26px ${F}`), s = (age < up ? .7 + .3 * age / up : bmp(age - up, .25, 9)) * (1 - sa * .5);
      ctx.save(); ctx.globalAlpha = 1 - sa; if (age >= up) { ctx.globalCompositeOperation = 'lighter'; lglow(WSJ, y - 6, w * .6, big || r === 7 ? GOLD : WAT, (big || r === 7 ? .25 : .12) * (1 - sa)); ctx.globalCompositeOperation = 'source-over'; }
      ctx.translate(WSJ, yy); ctx.scale(s, s); if (r < 7) gainRow(-w / 2, 0, r, { sz: 24, noVal: true }); else txt('+1 Talent point', 0, 0, `800 26px ${F}`, '#ffd36a', 'center'); ctx.restore(); }
    // LEVEL 20 on the tallest crown
    if (t >= WSL) { const age = t - WSL, up = .32, x = WSP.x + 150, y = age < up ? WSP.y - (WSP.y - 140) * eOut(age / up) : 140 + 2 * Math.sin(age * 2), out = clamp((t - WSO - .6) / .4), s = age < up ? .6 + .4 * age / up : bmp(age - up, .25, 8);
      ctx.save(); ctx.globalAlpha = 1 - out; ctx.translate(x, y); ctx.scale(s, s); if (age >= up) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, -14, 150, WAT, .25 * Math.exp(-(age - up) * 1.5)); ctx.restore(); } txt('LEVEL 20', 0, 0, `700 50px ${SERIF}`, '#ffd36a', 'center', 1, '3px'); ctx.restore(); } } });

// =============== D. Water orb ===============
const WOC = [440, 160], WOR = 84, WOS = 4.15, WOB = 4.5, WOE = 6.2, WORX = 345, WORY = r => 282 + r * 31;
const WOI = r => 1.55 + r * .3;   // each gain rises inside
function woDrops() { const L = []; for (let q = 0; q < 26; q++) { const a = rnd(0, 6.28), d = rnd(150, 250); L.push({ x: WOC[0] + Math.cos(a) * d, y: Math.max(20, WOC[1] + Math.sin(a) * d * .8), t0: .05 + q * .02, ta: .5 + 1.0 * Math.sqrt(q / 26), side: rnd(-.4, .4), a: Math.atan2(Math.sin(a) * .8, Math.cos(a)) }); } return L.sort((p, q) => p.ta - q.ta); }
const OPT_ORB = makeW('D', 'D. Water orb', 'A compact scene beside your frame, about one drop of water. On the ding droplets of light appear around your frame and are drawn together one by one, each merging with a bright plink and a wobble, into a sphere of water floating beside the frame, its surface trembling with every drop. Then your gains rise up inside the orb one after another, magnified and bent by the water like things seen through a lens, each with a soft note. The orb swells, wobbling harder and glowing, and bursts with a deep hit and a shower of droplets: LEVEL 20 is left hanging in the air where it was, your badge pops, and the gains fall out of the burst into rows below it, each landing with a splash and a note. At the end the rows rise as mist and drift into your frame one by one.', {
  len: 7.6, lvT: WOB, hpT: WOB + .1,
  jolt: t => [shake(t - WOB, 4, 50, 10), shake(t - WOB, 3, 45, 10)],
  over(t, k) { if (!S['wo' + k]) S['wo' + k] = woDrops(); const D = S['wo' + k]; let n = 0; const imps = [];
    D.forEach((d, q) => { if (t >= d.ta) { n++; imps.push([d.a, t - d.ta]); at(k + '.p' + q, d.ta, () => { if (q % 2 === 0) tsnd('WO.plink', q / 2); }); return; } if (t < d.t0) return;
      const fa = clamp((t - d.t0) / .2), u = clamp((t - d.t0 - .2) / (d.ta - d.t0 - .2)), e = eIn(u), mx = (d.x + WOC[0]) / 2 + (WOC[1] - d.y) * d.side, my = (d.y + WOC[1]) / 2 + (d.x - WOC[0]) * d.side, x = qb(e, d.x, mx, WOC[0]), y = qb(e, d.y, my, WOC[1]);
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; if (u > 0) { const e0 = eIn(Math.max(0, u - .15)); lstreak(qb(e0, d.x, mx, WOC[0]), qb(e0, d.y, my, WOC[1]), x, y, 4, fa, WAT); } lglow(x, y, 9, WAT, .6 * fa); lspark(x, y, 2.6, fa, WATW); ctx.restore(); });
    // the orb: radius grows with the drops; every merge wobbles the surface
    const swell = t >= WOS ? eIn(clamp((t - WOS) / (WOB - WOS))) : 0, gone = t >= WOB, R = WOR * Math.sqrt(n / D.length) * (1 + .3 * swell);
    if (!gone && R > 2) { const rad = th => { let r = R; imps.slice(-8).forEach(([a, age]) => { r += R * .14 * Math.cos(th - a) * Math.sin(age * 26) * Math.exp(-age * 5); }); r += R * .05 * swell * Math.sin(th * 3 + t * 30) + R * .015 * Math.sin(th * 2 + t * 3); return r; };
      const path = () => { ctx.beginPath(); for (let m = 0; m <= 48; m++) { const th = m / 48 * 6.283, r = rad(th); m ? ctx.lineTo(WOC[0] + Math.cos(th) * r, WOC[1] + Math.sin(th) * r) : ctx.moveTo(WOC[0] + r, WOC[1]); } ctx.closePath(); };
      ctx.save(); path(); ctx.fillStyle = 'rgba(6,14,28,.82)'; ctx.fill(); ctx.clip();
      // the gains rise inside, magnified and bent by the water
      for (let r = 0; r < 8; r++) { const T = WOI(r), u = (t - T) / 1.1; if (u < 0 || u > 1) continue; at(k + '.i' + r, T, () => tsnd('WO.rise', r)); const y = WOC[1] + R * .75 - R * 1.5 * u, d = (y - WOC[1]) / R, mag = 1.25 - .35 * d * d, w = r < 7 ? gainW(r, 22) : tw('+1 Talent point', `800 22px ${F}`);
        ctx.save(); ctx.globalAlpha = Math.sin(u * Math.PI); ctx.translate(WOC[0], y + 6); ctx.scale(mag * 1.1, mag * (1 - .15 * d * d)); if (r < 7) gainRow(-w / 2, 0, r, { sz: 22, noVal: true }); else txt('+1 Talent point', 0, 0, `800 22px ${F}`, '#ffd36a', 'center'); ctx.restore(); }
      ctx.globalCompositeOperation = 'lighter'; const g = ctx.createRadialGradient(WOC[0], WOC[1], R * .2, WOC[0], WOC[1], R * 1.05); g.addColorStop(0, `rgba(${WAT},${.04 + .3 * swell})`); g.addColorStop(.8, `rgba(${WAT},.1)`); g.addColorStop(1, `rgba(${WATW},.4)`); ctx.fillStyle = g; ctx.fillRect(WOC[0] - R * 1.5, WOC[1] - R * 1.5, R * 3, R * 3);
      ctx.restore();
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; path(); ctx.strokeStyle = `rgba(${WATW},.85)`; ctx.lineWidth = 1.8; ctx.stroke(); ctx.strokeStyle = `rgba(${WAT},.2)`; ctx.lineWidth = 8; ctx.stroke();
      ctx.save(); ctx.translate(WOC[0] - R * .38, WOC[1] - R * .42); ctx.rotate(-.6); ctx.scale(1, .45); lglow(0, 0, R * .32, WATW, .7); ctx.restore(); lspark(WOC[0] - R * .45, WOC[1] - R * .45, 3, .9, '255,255,255');
      ctx.beginPath(); ctx.arc(WOC[0], WOC[1], R * .82, .4, 1.4); ctx.strokeStyle = `rgba(${WATW},.3)`; ctx.lineWidth = 2; ctx.stroke();
      if (swell > 0) lglow(WOC[0], WOC[1], R * 1.4, WAT, .35 * swell);
      ctx.restore(); }
    at(k + '.sw', WOS, () => tsnd('WO.swell'));
    at(k + '.b', WOB, () => { tsnd('WO.burst'); lp({ kind: 'flash', x: WOC[0], y: WOC[1], s: 360, life: .5, rgb: WAT, a: .9 }); for (let q = 0; q < 80; q++) { const a = rnd(0, 6.28), v = rnd(150, 520); lp({ x: WOC[0] + Math.cos(a) * WOR, y: WOC[1] + Math.sin(a) * WOR, vx: Math.cos(a) * v, vy: Math.sin(a) * v - 80, g: 800, drag: 1.2, life: rnd(.5, .9), s: rnd(1.6, 3), rgb: q % 3 ? WATW : WAT }); } });
    if (gone && t - WOB < .5) { const u = (t - WOB) / .5; ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(${WATW},${.8 * (1 - u)})`; ctx.lineWidth = 2.5; ctx.beginPath(); ctx.arc(WOC[0], WOC[1], WOR * 1.3 + 160 * eOut(u), 0, 7); ctx.stroke(); ctx.restore(); }
    // LEVEL 20 left hanging in the air
    if (gone) { const age = t - WOB, out = clamp((t - WOE - .8) / .4), s = bmp(age, .3, 8); ctx.save(); ctx.globalAlpha = 1 - out; ctx.translate(WOC[0], WOC[1] + 16); ctx.scale(s, s); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, -14, 150, WAT, .3 * Math.exp(-age * 1.5) + .08); ctx.restore(); txt('LEVEL 20', 0, 0, `700 46px ${SERIF}`, '#ffd36a', 'center', 1, '3px'); ctx.restore(); }
    // the gains fall out of the burst into rows, a splash each; at the end they rise as mist into the frame
    for (let r = 0; r < 8; r++) { const T = WOB + .15 + (7 - r) * .09, y = WORY(r), big = r === BIGG; if (t < WOB) continue; const ev = WOE + r * .1, ea = t >= ev ? clamp((t - ev) / .4) : 0; if (ea >= 1) continue;
      at(k + '.l' + r, T, () => { tsnd('WO.land', r); for (let q = 0; q < 6; q++) lp({ x: WORX + rnd(0, 160), y: y + 4, vx: rnd(-50, 50), vy: -rnd(50, 160), g: 700, life: rnd(.25, .45), s: 1.5, rgb: WATW }); if (big || r === 7) lp({ kind: 'flash', x: WORX + 80, y: y - 8, s: 140, life: .35, rgb: '255,211,106', a: .65 }); });
      if (t >= ev) at(k + '.m' + r, ev, () => tsnd('WO.mist', r));
      const u = clamp((t - WOB) / (T - WOB)), x = t < T ? WOC[0] + (WORX - WOC[0]) * u : WORX, yy = t < T ? WOC[1] + (y - WOC[1]) * eIn(u) : y, s2 = sqz(t - T, .14, .2), a = t < T ? .6 + .4 * u : 1;
      const ex = x + (PF.bx + 40 - x) * eIn(ea), ey = yy + (PF.hy + 10 - yy) * eIn(ea);
      if (ea > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lstreak(ex + (x - ex) * .25, ey + (yy - ey) * .25, ex, ey, 14, 1 - ea, WAT); ctx.restore(); }
      ctx.save(); ctx.globalAlpha = a * (1 - ea); if (t >= T) fadeRow(WORX - 12, y - 24, 300, 33, 1); ctx.translate(ex, ey); ctx.scale(1 + (1 - s2) * .4, s2 * (1 - ea * .5)); if (r < 7) gainRow(0, 0, r, { sz: 21 }); else txt('+1 Talent point', 0, 0, `800 24px ${F}`, '#ffd36a'); ctx.restore();
      if ((big || r === 7) && t > T && ea === 0) { const br = .65 + .35 * Math.sin((t - T) * 4); hair(WORX - 12, y - 24, 300, .8 * br); hair(WORX - 12, y + 9, 300, .8 * br); } } } });

const OPTS = { A: OPT_A, B: OPT_TREE, C: OPT_WELL2, D: OPT_ORB };
const TPS = Object.assign({}, T6S, T9S);
