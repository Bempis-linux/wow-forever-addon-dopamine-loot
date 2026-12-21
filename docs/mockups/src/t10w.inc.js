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

// ---------- tenth level, whole-scene round (2026-12-20): every option draws its whole scene on a bare player frame
// (no 2b charge, coins or sheet). t = level time (0 = the ding). Built on t10s.js lines 1-40 (helpers). ----------
// the gains, in one list: 0 Health, 1 Mana, 2-6 the five stats, 7 the talent point; BIGG = the biggest gain (Intellect)
const GL = [['Health', HP[1] - HP[0], '#36d24a', '54,210,74', HP[1]], ['Mana', MP[1] - MP[0], '#7fb2ff', '74,140,255', MP[1]],
  ...STATS.slice(0, 5).map(([n, , o, v]) => [n, v - o, '#1eff00', '30,255,0', v]), ['Talent point', 1, '#ffd36a', '255,211,106', 1]];
const BIGG = 5;
// "+2 Strength  50": the gain in its color, the name in cream, the new value dim (o: sz, a, noVal)
function gainRow(x, y, i, o = {}) { const sz = o.sz || 22, a = o.a ?? 1, [nm, d, col, , v] = GL[i], big = i === BIGG || i === 7, s = `+${d}`;
  const w1 = txt(s, x, y, `800 ${sz + (big ? 3 : 0)}px ${F}`, col, 'left', a); const w2 = txt(nm, x + w1 + sz * .4, y, `600 ${sz * .86}px ${F}`, i === 7 ? '#ffe9a8' : '#efe4c8', 'left', a);
  if (!o.noVal && i < 7) txt(fmt(v), x + w1 + w2 + sz * .9, y, `600 ${sz * .7}px ${F}`, '#a89f8c', 'left', a); return w1 + w2; }
const gainW = (i, sz = 22) => tw(`+${GL[i][1]}`, `800 ${sz}px ${F}`) + sz * .4 + tw(GL[i][0], `600 ${sz * .86}px ${F}`);
const sqz = (age, d = .16, k = .18) => age >= 0 && age < d ? 1 - k * Math.sin(age / d * Math.PI) : 1;   // a landing squash
const bmp = (age, k = .5, r = 10) => age >= 0 ? 1 + k * Math.exp(-age * r) : 1;
const vign = a => { if (a <= .005) return; const g = ctx.createRadialGradient(VW / 2, VH / 2, VH * .3, VW / 2, VH / 2, VW * .75); g.addColorStop(0, `rgba(0,0,0,${a * .35})`); g.addColorStop(1, `rgba(0,0,0,${a})`); ctx.fillStyle = g; ctx.fillRect(-VW, -VH, VW * 3, VH * 3); };
const BARC = () => [PF.bx + PF.bw / 2, PF.hy + 16];   // the bars' center
const XB = { x: 260, y: VH - 44, w: 760, h: 11 };
const T6S = {
  'W.badge': [() => { tone(98, .3, .4); tone(392, .5, .07, 'triangle', .01); tone(587, .6, .05, 'triangle', .04); tone(784, .7, .04, 'triangle', .07); }, .11],
};
// a scene on the bare frame. o: len, lvT (badge pops to 20), hpT (the bars' numbers count to the new max), jolt(t) -> [x, y],
// under(t, key) (before the frame), inner(t, key) (inside the frame, jolted with it), over(t, key) (after the frame), frame(t) -> playerFrame opts
function makeW(key, name, desc, o) { return { name, length: o.len, view: WHOLE, desc: `<b>${name}</b>. ${desc}`, mute: o.mute,
  draw(S) { const t = S.lt; if (typeof AVOID !== 'undefined') AVOID = null;
    if (o.lvT !== undefined) at(key + '.lv', o.lvT, () => { tsnd('W.badge'); lp({ kind: 'glint', x: PF.lvx - 6, y: PF.lvy - 4, s: 14, life: .6 }); lp({ kind: 'flash', x: PF.lvx - 8, y: PF.lvy, s: 60, life: .35, rgb: CL, a: .8 }); });
    if (o.under) { ctx.save(); o.under(t, key); ctx.restore(); }
    const J = o.jolt ? o.jolt(t) : [0, 0], lvT = o.lvT ?? 0, hp = cntTo(HP[0], HP[1], o.hpT ?? 9, t, .5), mp = cntTo(MP[0], MP[1], o.hpT ?? 9, t, .5);
    if (o.xf) { ctx.save(); o.xf(t); }
    playerFrame(Object.assign({ jx: J[0], jy: J[1], lv: t < lvT ? 19 : 20, lvScale: t < lvT ? 1 : 1 + .7 * Math.exp(-(t - lvT) * 7), lvCol: t >= lvT && t < lvT + .6 ? '#fff6d0' : '#ffd100', hp, hpMax: hp, mp, mpMax: mp,
      inner() { if (o.inner) { ctx.save(); o.inner(t, key); ctx.restore(); } } }, o.frame ? o.frame(t) : {}));
    if (o.xf) ctx.restore();
    if (o.over) { ctx.save(); o.over(t, key); ctx.restore(); } } }; }
function thr(x0, y0, x1, y1, a, w = 1.3, rgb = '255,211,106') { if (a <= 0) return; ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.lineCap = 'round';
  ctx.strokeStyle = `rgba(${rgb},${.13 * a})`; ctx.lineWidth = w * 4; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke();
  ctx.strokeStyle = `rgba(${rgb},${.8 * a})`; ctx.lineWidth = w; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); ctx.restore(); }
const qb = (s, a, b, c) => (1 - s) * (1 - s) * a + 2 * (1 - s) * s * b + s * s * c;   // a quadratic bezier coordinate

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


// ---------- tenth level, Ricochet & Crossfire round (2026-12-20). A NEW impact kit, none of the 2b pieces (no ringPump,
// ringSparks, emberFinish, gold spark bursts, lit edge pieces): anime hit spikes, black/white impact frames, a shock band
// racing through the bars' fill, the frame squashing, chromatic echo rings, speed lines, after-images, whole-screen
// shake. The scene builds its own sheet: what it shoots/bounces/echoes lands each stat. Page 1 (this file): Ricochet. ----------
let NOFLY = false;
const CYAN = '120,205,255', CYW = '225,245,255', TRC = '255,120,60';
const T13S = {
  'IK.slam': [(big = 1) => { const g = Math.min(1, big); tone(34, 1.6, g, 'sine', 0, .55); tone(68, .5, .55 * g, 'triangle', 0, .7); noise(.18, .45 * g, 260, .7); noise(.05, .25 * g, 1400, .8); [262, 392, 523, 784].forEach((f, q) => tone(f, 1.8, .05 * g, 'triangle', .02 * q)); }, .2],
  'IK.echo': [(q = 1) => { const g = [1, .6, .4][q % 3]; tone(38, 1.0, .7 * g, 'sine', 0, .6); noise(.1, .16 * g, 300, .7); tone([523, 440, 392][q % 3], 1.0, .04 * g, 'triangle'); }, .12],
  'IK.bounce': [(k = 0) => { const p = Math.min(14, Math.floor(k * .55)); tone(86 + 7 * p, .22, .5, 'sine', 0, .6); tone(SCALE[p], .28, .045, 'triangle'); noise(.025, .12, 1000, .9); }, .03],
  'IK.crack': [() => { tone(1250, .09, .07, 'triangle', 0, .5); tone(62, .35, .55, 'sine', 0, .6); noise(.04, .2, 900, .9); }, .08],
  'IK.split': [(g = 0) => { tone(70, .4, .6, 'sine', 0, .6); [0, 1].forEach(q => tone(SCALE[4 + g * 2 + q * 2], .45, .05, 'triangle', .03 * q)); noise(.05, .18, 700, .9); }, .1],
  'IK.freeze': [() => { tone(1568, .7, .012, 'sine'); tone(2093, .7, .006, 'sine', .05); }, .01],
  'IK.snap': [() => { tone(180, .16, .35, 'sine', 0, 5); tone(360, .16, .08, 'triangle', 0, 5); }, .05],
  'IK.rise': [() => { tone(55, 1.1, .5, 'sine', 0, 2.2); tone(110, 1.1, .12, 'triangle', 0, 2.2); tone(880, 1.0, .015, 'sine', 0, 1.5); }, .08],
  'IK.echoF': [(q = 0) => { tone(70 - 6 * q, .35, .5, 'sine', 0, .6); tone(SCALE[10 - q * 2], .35, .04, 'triangle'); }, .06],
  'IK.land': [(k = 0) => { tone(SCALE[(4 + k) % 15], .3, .05, 'triangle'); tone(80, .12, .3); noise(.02, .08, 1200, .9); }, .04],
  'IK.shot': [(k = 0, w = 1) => { const g = Math.min(1.1, w + .3); tone(112 - (k % 3) * 8, .08, .32 * g, 'sine', 0, .45); noise(.022, .12 * g, 1100, .9); }, .016],
  'IK.heavy': [(k = 0) => { tone(52 - (k % 3) * 4, .6, .85, 'sine', 0, .6); tone(104, .2, .3, 'triangle'); noise(.08, .3, 320, .8); tone(SCALE[3 + (k * 2) % 10], .7, .05, 'triangle', .01); }, .14],
  'IK.cannon': [() => { tone(42, .9, .9, 'sine', 0, .55); noise(.14, .4, 300, .7); }, .15],
  'IK.blowout': [(k = 0) => { tone(60 - (k % 4) * 3, .5, .6, 'sine', 0, .6); noise(.08, .24, 450, .8); tone(SCALE[6 + k % 6], .4, .03, 'triangle'); }, .08],
};

// ---------- the kit ----------
function screenShake(dx, dy) { if (Math.abs(dx) + Math.abs(dy) < .3) return; ctx.save(); ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.globalCompositeOperation = 'copy'; ctx.drawImage(cv, Math.round(dx * DPR * FIT.k), Math.round(dy * DPR * FIT.k)); ctx.restore(); }
// an impact: where, which side, how heavy; spikes (anime hit spark) picked once
function mkImp(t, x, y, side, w, o = {}) { const [nx, ny] = NRM[side] || [0, 0], n = Math.round(7 + 5 * w), sp = [];
  for (let q = 0; q < n; q++) sp.push([side === 'c' || o.all ? rnd(0, 6.283) : Math.atan2(ny, nx) + rnd(-1.15, 1.15), rnd(.45, 1), rnd(.025, .06)]);
  return Object.assign({ t, x, y, side, nx, ny, w, sp, bar: true }, o); }
function drawImps(t, I) { ctx.save(); I.forEach(m => { const a = t - m.t; if (a < 0 || a > .45) return;
    if (a < .2) { const L = (40 + 90 * m.w) * (a < .05 ? eOut(a / .05) : 1 - eIn((a - .05) / .15)); ctx.fillStyle = m.col ? `rgb(${m.col})` : '#fff';
      m.sp.forEach(([an, k, wd]) => { const ang = an + (m.inv ? Math.PI : 0), l = L * k, c = Math.cos(ang), s = Math.sin(ang); ctx.beginPath(); ctx.moveTo(m.x - s * l * wd, m.y + c * l * wd); ctx.lineTo(m.x + c * l, m.y + s * l); ctx.lineTo(m.x + s * l * wd, m.y - c * l * wd); ctx.closePath(); ctx.fill(); }); }
    if (a < .06) { ctx.fillStyle = '#fff'; ctx.beginPath(); ctx.arc(m.x, m.y, 6 + 9 * m.w, 0, 7); ctx.fill(); }
    const u = a / .45, r = 10 + 60 * m.w * eOut(u); ctx.strokeStyle = `rgba(255,255,255,${.75 * (1 - u)})`; ctx.lineWidth = 2.5 * (1 - u) + .5; ctx.beginPath(); ctx.ellipse(m.x, m.y, r, r * .55, 0, 0, 7); ctx.stroke(); }); ctx.restore(); }
// the hit travels through the bars' fill: a white-hot band races from the hit to the far end and back
function barShock(t, I) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; BARS.forEach(b => { ctx.save(); ctx.beginPath(); ctx.rect(PF.bx, b.y(), PF.bw, b.h()); ctx.clip();
    I.forEach(m => { if (!m.bar) return; const a = t - m.t; if (a < 0 || a > .5) return; const f = Math.exp(-a * 5), x0 = clamp(m.x, PF.bx, PF.bx + PF.bw), dirs = m.side === 'l' ? [1] : m.side === 'r' ? [-1] : [-1, 1];
      dirs.forEach(d => { const far = d < 0 ? PF.bx : PF.bx + PF.bw, u = a / .22, pos = u < 1 ? x0 + (far - x0) * eOut(u) : far + (x0 - far) * eOut(clamp(u - 1)) * .7, bw = 10 + 8 * m.w, g = ctx.createLinearGradient(pos - bw, 0, pos + bw, 0);
        g.addColorStop(0, 'rgba(255,255,255,0)'); g.addColorStop(.5, `rgba(255,255,255,${.95 * f})`); g.addColorStop(1, 'rgba(255,255,255,0)'); ctx.fillStyle = g; ctx.fillRect(pos - bw, b.y(), bw * 2, b.h()); });
      ctx.fillStyle = `rgba(255,255,255,${.35 * Math.exp(-a * 14) * Math.min(1.5, m.w)})`; ctx.fillRect(PF.bx, b.y(), PF.bw, b.h()); });
    ctx.restore(); }); ctx.restore(); }
const impJolt = (t, I) => I.reduce(([x, y], m) => { if (!m.bar) return [x, y]; const p = spring(t - m.t, 30, 8) * 5 * m.w; return [x - m.nx * p + shake(t - m.t, 1.2 * m.w, 70, 12), y - m.ny * p * .7]; }, [0, 0]);
const impSquash = (t, I) => clamp(I.reduce((s, m) => m.bar ? s + spring(t - m.t, 32, 7) * .03 * m.w * (m.side === 'l' || m.side === 'r' ? -1 : 1) : s, 0), -.22, .22);
const impShake = (t, I) => I.reduce(([x, y], m) => { const s = m.sh ?? 1.2 * m.w; return [x + shake(t - m.t, s, 55, 10), y + shake(t - m.t - .013, s * .8, 47, 10)]; }, [0, 0]);
// anime impact frames: one black frame and one white, radial lines from the hit, the frame as a silhouette
function impactFrame(t, t0, x, y) { return; const a = t - t0;  // removed: the user rejected impact frames (2026-12-20) if (a < 0 || a > .11) return; const inv = a > .055; ctx.save();
  ctx.fillStyle = inv ? 'rgba(255,250,240,.93)' : 'rgba(0,0,0,.92)'; ctx.fillRect(-20, -20, VW + 40, VH + 40); ctx.fillStyle = inv ? '#000' : '#fff';
  for (let q = 0; q < 48; q++) { const an = q / 48 * 6.283 + ((q * 37) % 11) * .01, w = .005 + .012 * ((q * 7) % 5) / 5, r0 = 50 + 70 * ((q * 13) % 7) / 7; ctx.beginPath(); ctx.moveTo(x + Math.cos(an) * r0, y + Math.sin(an) * r0); ctx.lineTo(x + Math.cos(an - w) * 1900, y + Math.sin(an - w) * 1900); ctx.lineTo(x + Math.cos(an + w) * 1900, y + Math.sin(an + w) * 1900); ctx.closePath(); ctx.fill(); }
  ctx.beginPath(); ctx.roundRect(PF.x, PF.y, PF.w, PF.h, 6); ctx.fill(); ctx.beginPath(); ctx.arc(PF.px, PF.py, PF.pr + 2, 0, 7); ctx.fill(); ctx.fillStyle = inv ? '#fff' : '#000'; BARS.forEach(b => ctx.fillRect(PF.bx, b.y(), PF.bw, b.h())); ctx.restore(); }
// echo shockwaves, split red / white / cyan
function chromaRings(t, t0, x, y, n = 3, gap = .26, big = 1) { ctx.save(); for (let q = 0; q < n; q++) { const a = t - t0 - q * gap; if (a < 0 || a > 1) continue; const u = a, r = 20 + 1500 * eOut(u) * (1 - .22 * q), al = (1 - u) * (1 - .28 * q) * big, lw = 10 * (1 - u) + 1.5;
    [[-4, `rgba(255,70,90,${.55 * al})`], [4, `rgba(70,220,255,${.55 * al})`], [0, `rgba(255,255,255,${.9 * al})`]].forEach(([d, c]) => { ctx.strokeStyle = c; ctx.lineWidth = lw; ctx.beginPath(); ctx.ellipse(x + d, y, r, r * .6, 0, 0, 7); ctx.stroke(); }); } ctx.restore(); }
function slam2(t, k, t0, big = 1, q = 0) { at(k + '.sl' + q, t0, () => tsnd('IK.slam', big)); if (big >= .9) [.36, .62].forEach((d, e) => at(k + '.se' + q + e, t0 + d, () => tsnd('IK.echo', e + 1)));
  chromaRings(t, t0 + .1, BXC[0], BXC[1], big >= .9 ? 3 : 1, .26, big);
  const f = t >= t0 ? Math.exp(-(t - t0) * 3) : 0; if (f > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; BARS.forEach(b => { ctx.fillStyle = `rgba(255,255,255,${.85 * f * Math.min(1, big)})`; ctx.fillRect(PF.bx, b.y(), PF.bw, b.h()); }); ctx.restore(); } }
// speed lines: straight thin lines streaking across the whole screen in the direction of travel
function speedLines(dir, inten, seed = 0) { if (inten <= .01) return; const [dx, dy] = dir, m = Math.hypot(dx, dy) || 1, ux = dx / m, uy = dy / m; ctx.save(); ctx.globalCompositeOperation = 'lighter';
  for (let q = 0, n = Math.round(46 * inten); q < n; q++) { const off = rnd(-800, 800), c = rnd(-700, 700), L = rnd(140, 560), cx = VW / 2 - uy * off + ux * c, cy = VH / 2 + ux * off + uy * c; ctx.strokeStyle = `rgba(225,242,255,${rnd(.08, .32) * inten})`; ctx.lineWidth = rnd(.6, 2.2); ctx.beginPath(); ctx.moveTo(cx - ux * L / 2, cy - uy * L / 2); ctx.lineTo(cx + ux * L / 2, cy + uy * L / 2); ctx.stroke(); }
  ctx.restore(); }
// a capsule of energy stretched along its travel (the faster, the longer)
function capsule(x, y, dx, dy, len, r, a = 1, col = CYAN) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.translate(x, y); ctx.rotate(Math.atan2(dy, dx)); lglow(0, 0, r * 3.5, col, .65 * a);
  ctx.fillStyle = `rgba(${col},${.5 * a})`; ctx.beginPath(); ctx.ellipse(-len * .4, 0, len * .6 + r, r * 1.3, 0, 0, 7); ctx.fill(); ctx.fillStyle = `rgba(255,255,255,${a})`; ctx.beginPath(); ctx.ellipse(-len * .25, 0, len * .4 + r * .6, r * .65, 0, 0, 7); ctx.fill(); ctx.restore(); }
function capFly(x0, y0, x1, y1, u, r, col = CYAN, ease = eIn) { if (u < 0 || u >= 1) return; const e = ease(u), x = x0 + (x1 - x0) * e, y = y0 + (y1 - y0) * e; for (let j = 3; j >= 1; j--) { const e2 = ease(Math.max(0, u - j * .06)); capsule(x0 + (x1 - x0) * e2, y0 + (y1 - y0) * e2, x1 - x0, y1 - y0, 10, r * .8, .25 * (1 - j / 4), col); } capsule(x, y, x1 - x0, y1 - y0, 14 + 24 * u, r, 1, col); }

// the sheet's landing spots (crest/pips, gauges/bars, tiles/rows, talent), shifted to the scene's sheet time
function sheetTargets(kind, off) { const L = kind === 'card' ? [{ t: C2T.slot, x: C2.x + 46, y: C2.y + 46 }, { t: C2T.hp, x: C2.x + 199, y: C2.y + 118 }, { t: C2T.mp, x: C2.x + 199, y: C2.y + 144 }, ...[0, 1, 2, 3, 4].map(r => { const [x, y] = CBTILE(r); return { t: C2T.tile(r), x: x + 97, y: y + 21 }; }), { t: C2T.tal, x: C2.x + 254, y: C2.y + 279 }]
  : [{ t: G2T.pip, x: G2.x + 18 + 19 * 17 + 6, y: G2.y + 51 }, ...[0, 1, 2, 3, 4, 5, 6].map(r => ({ t: G2T.blk(r), x: G2.x + 112 + G2OLD(r) + G2ADD(r) / 2, y: GYROW(r) + 1 })), { t: G2T.tal, x: G2.x + 127, y: GYROW(7) + 1 }];
  return L.map(g => ({ ...g, t: g.t + off })); }
const landImps = tg => tg.map((g, i) => mkImp(g.t, g.x, g.y, 'c', .55, { bar: false, sh: .4, snd: ['IK.land', i] }));

// o: sheet 'card'|'growth', SA (when the sheet starts, like the release), slams [[t, big]], plan() -> {I, ...}, build(t,k,p)
function makeIK(key, name, desc, o) { const SH = SHEET[o.sheet], off = o.SA + .2 - GR2, K = 'ik' + key, P = () => S[K] || (S[K] = o.plan(sheetTargets(o.sheet, off))), first = o.slams[0][0];
  return makeW(key, name, desc, { len: SH.len + off, lvT: first, hpT: first + .05,
    jolt(t) { if (!S[K]) return [0, 0]; const p = P(), [x, y] = impJolt(t, p.I), [ex, ey] = o.jolt ? o.jolt(t, p) : [0, 0]; return [x + ex, y + ey]; },
    xf(t) { if (!S[K]) return; const sq = impSquash(t, P().I), cx = PF.x + PF.w / 2, cy = PF.y + PF.h / 2; ctx.translate(cx, cy); ctx.scale(1 + sq, 1 - sq); ctx.translate(-cx, -cy); },
    under(t, k) { const p = P(), dk = (o.dark ? o.dark(t, p) : 0) + .4 * clamp(t / .5) * (1 - clamp((t - first - .4) / .8)); ctx.fillStyle = `rgba(0,0,0,${Math.min(.85, dk)})`; ctx.fillRect(-20, -20, VW + 40, VH + 40); if (o.under) o.under(t, k, p); },
    over(t, k) { const p = P(); p.I.forEach((m, i) => { if (m.snd) at(k + '.is' + i, m.t, () => tsnd(...m.snd)); });
      o.build(t, k, p); barShock(t, p.I); o.slams.forEach(([T, big], q) => slam2(t, k, T, big, q)); drawImps(t, p.I);
      NOFLY = !o.flights; SH.sheet(t - off, k); flowBack(t - off, k, SH.flowEnd); if (o.after) o.after(t, k, p);
      p.I.forEach(m => { if (m.big) impactFrame(t, m.t, m.x, m.y); });
      const [sx, sy] = impShake(t, p.I), [ox, oy] = o.shake ? o.shake(t, p) : [0, 0]; screenShake(sx + ox, sy + oy); } }); }

// ---------- ricochet pieces ----------
const EDGES = { b: () => [rnd(340, VW - 40), VH - 22], r: () => [VW - 6, rnd(30, VH - 50)], t: () => [rnd(380, VW - 40), 6], l: () => [6, rnd(210, VH - 60)] };
function nextEdge(prev) { const o = ['b', 'r', 't', 'l'].filter(s => s !== prev), s = o[Math.floor(Math.random() * o.length)]; return [s, ...EDGES[s]()]; }
const geoLegs = (d0, r, dmin, total) => { const L = []; let d = d0, s = 0; while (s + d <= total) { L.push(d); s += d; d = Math.max(dmin, d * r); } return L; };
function ricoPath(t0, start, legs, prev = '') { const W = [{ t: t0, x: start[0], y: start[1], s: '' }]; let tt = t0; legs.forEach(d => { tt += d; const [s, x, y] = nextEdge(prev); prev = s; W.push({ t: tt, x, y, s, d }); }); return W; }
function ricoPos(W, t) { for (let i = 1; i < W.length; i++) if (t < W[i].t) { const a = W[i - 1], b = W[i], u = (t - a.t) / (b.t - a.t), e = b.ease ? b.ease(u) : u; return [a.x + (b.x - a.x) * e, a.y + (b.y - a.y) * e, b.x - a.x, b.y - a.y, .42 / b.d, i]; } const z = W[W.length - 1]; return [z.x, z.y, 1, 0, 1, W.length]; }
// the legs: crisp white lines with a cyan fringe; o.hold freezes them, o.floor keeps fast ones on screen, o.col collapses them into the bars
function ricoLines(t, W, o = {}) { const tc = o.hold !== undefined ? Math.min(t, o.hold) : t; ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.lineCap = 'round';
  for (let i = 1; i < W.length; i++) { const a = W[i - 1], b = W[i]; if (tc < a.t) break; if (b.noLine) continue; const u = clamp((tc - a.t) / (b.t - a.t)), sp = .42 / b.d; let x0 = a.x, y0 = a.y, x1 = a.x + (b.x - a.x) * u, y1 = a.y + (b.y - a.y) * u;
    let al = u < 1 ? 1 : Math.max(o.floor ? o.floor(sp) : 0, Math.exp(-(tc - b.t) * (o.fadeK || 6))); if (o.col > 0) { const e = o.col; x0 += (BXC[0] - x0) * e; y0 += (BXC[1] - y0) * e; x1 += (BXC[0] - x1) * e; y1 += (BXC[1] - y1) * e; al = Math.max(al, .8); }
    if (al <= .01) continue; ctx.strokeStyle = `rgba(${CYAN},${.3 * al})`; ctx.lineWidth = 5 + Math.min(5, sp * .4); ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); ctx.strokeStyle = `rgba(255,255,255,${.9 * al})`; ctx.lineWidth = 1.2 + Math.min(1.6, sp * .12); ctx.stroke(); }
  ctx.restore(); }
// the bolt: a capsule stretched with speed and a row of after-images behind it
function ricoHead(t, W, scale = 1) { const [x, y, dx, dy, sp] = ricoPos(W, t), r = (6 + Math.min(14, sp * 1.1)) * scale;
  for (let j = 5; j >= 1; j--) { const [gx, gy, gdx, gdy] = ricoPos(W, t - j * .016); capsule(gx, gy, gdx, gdy, 10 + sp * 3, r * .8, .3 * (1 - j / 6)); }
  capsule(x, y, dx, dy, 12 + Math.min(70, sp * 6), r); return [x, y, dx, dy, sp]; }
const ricoImps = (W, k0 = 0) => W.slice(1).filter(b => b.s).map((b, i) => { const sp = .42 / b.d; return mkImp(b.t, b.x, b.y, b.s, .45 + Math.min(.6, sp * .05), { bar: false, inv: true, sh: .5 + Math.min(3, sp * .25), snd: ['IK.bounce', k0 + i], col: CYW }); });
const levelCrack = () => mkImp(.05, PF.lvx - 8, PF.lvy, 'c', 1.1, { bar: false, sh: 1.5, snd: ['IK.crack'], all: true });
const blindK = sp => clamp((sp - 5) / 6);

// =============== B. Light-speed freeze ===============
const R1 = { REL: 3.95, TF: 3.3, TC: 3.8 };
const OPT_LSF = makeIK('B', 'B. Light-speed freeze → card', 'On the ding your level number cracks and a bolt of energy shoots out of it. It ricochets off the edges of the screen, every bounce a hit (white spikes off the edge, a crack of sound, the screen jolting), each one faster, and each leaves its line on the screen a little longer. Then it goes blindingly fast: a blur trailing after-images, speed lines streaking across the whole screen, the bounces a roar, and the screen filling with a web of lines. FREEZE: everything stops dead in silence, the web hanging in the air. Then the whole web snaps into your nameplate at once: impact frames (black, then white), the frame squashed and driven back, a shock racing through your bars, the screen shaking, and three echo shockwaves rolling out. Out of the frame, bolts carry the 20 and every stat onto a card that drops in beside it: each one lands with a hit, then grinds up hot from 0.', {
  sheet: 'card', SA: R1.REL, slams: [[R1.REL, 1.2]],
  plan(tg) { const W = ricoPath(.05, [PF.lvx - 8, PF.lvy], geoLegs(.42, .86, .028, R1.TF - .07)); return { W, tg, I: [levelCrack(), ...ricoImps(W), mkImp(R1.REL, BXC[0], BXC[1], 'c', 3, { big: true, sh: 11 }), ...landImps(tg)] }; },
  dark: t => t >= R1.TF && t < R1.REL ? .25 : 0,
  build(t, k, p) { at(k + '.fz', R1.TF, () => tsnd('IK.freeze')); at(k + '.sn', R1.TC, () => tsnd('IK.snap'));
    const col = t >= R1.TC ? eIn(clamp((t - R1.TC) / (R1.REL - R1.TC))) : 0; if (t < R1.REL) ricoLines(t, p.W, { hold: R1.TF, floor: sp => clamp((sp - 2.2) / 6) * .6, fadeK: 3, col });
    if (t > .05 && t < R1.TC) { const hd = ricoHead(Math.min(t, R1.TF), p.W); if (t < R1.TF) { speedLines([hd[2], hd[3]], blindK(hd[4])); wash('235,245,255', .1 * blindK(hd[4])); } }
    p.tg.forEach((g, i) => capFly(BXC[0], BXC[1], g.x, g.y, (t - g.t + .26) / .26, 8)); } });

// =============== C. Bullet time ===============
const R2 = { TL: 2.6, REL: 3.75 };
const OPT_BT = makeIK('C', 'C. Bullet time → growth bars', 'On the ding the bolt shoots out of your level number and ricochets off the screen edges, faster and faster, every bounce a hit, until it is blindingly fast with speed lines streaking the screen. The last bounce aims it at your nameplate, and time slows to a crawl: the screen darkens, the lines it left freeze where they are, a deep rising tone, the bolt inching toward your bars, huge and bright. Time snaps back: it slams in at full speed: impact frames, the frame squashed and driven back, a shock racing through the bars, the screen shaking, echo shockwaves rolling out. Then more echoes keep rolling out of your frame, one ring per stat, and each ring lands one row of the growth panel (bars charging up gold, molten gain blocks).', {
  sheet: 'growth', SA: R2.REL, slams: [[R2.REL, 1.2]],
  plan(tg) { const W = ricoPath(.05, [PF.lvx - 8, PF.lvy], geoLegs(.42, .86, .035, R2.TL - .1)), R = barsR(), last = W[W.length - 1], tx = R[0] + R[2], ty = R[1] + R[3] / 2; R2.TL = last.t;
    return { W, tg, last, tx, ty, I: [levelCrack(), ...ricoImps(W), mkImp(R2.REL, tx, ty, 'r', 3, { big: true, sh: 11 }), ...landImps(tg)] }; },
  dark: t => t >= R2.TL && t < R2.REL ? .35 * clamp((t - R2.TL) / .2) : 0,
  build(t, k, p) { at(k + '.ri', p.last.t, () => tsnd('IK.rise')); at(k + '.sn', R2.REL - .12, () => tsnd('IK.snap'));
    if (t < R2.REL) ricoLines(t, p.W, { hold: p.last.t, floor: sp => clamp((sp - 3) / 6) * .45, fadeK: 4 });
    if (t > .05 && t < p.last.t) { const hd = ricoHead(t, p.W); speedLines([hd[2], hd[3]], blindK(hd[4])); }
    // the slow final leg: 80% of the way in a second, then the rest in a snap
    if (t >= p.last.t && t < R2.REL) { const T0 = p.last.t, D = R2.REL - T0, u = t - T0 < D - .12 ? .8 * (t - T0) / (D - .12) : .8 + .2 * eIn((t - T0 - D + .12) / .12), x = p.last.x + (p.tx - p.last.x) * u, y = p.last.y + (p.ty - p.last.y) * u;
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(${CYAN},.35)`; ctx.lineWidth = 8; ctx.beginPath(); ctx.moveTo(p.last.x, p.last.y); ctx.lineTo(x, y); ctx.stroke(); ctx.strokeStyle = 'rgba(255,255,255,.8)'; ctx.lineWidth = 2; ctx.stroke(); lglow(BXC[0], BXC[1], 60 + 80 * u, CYAN, .3 * u); ctx.restore();
      capsule(x, y, p.tx - p.last.x, p.ty - p.last.y, 60, 16 + 4 * Math.sin(t * 9), 1); }
    // one echo ring per stat, rolling out of the frame and landing it
    p.tg.forEach(g => { const u = (t - g.t + .35) / .35; if (u < 0 || u >= 1) return; const r = Math.hypot(g.x - BXC[0], g.y - BXC[1]) * eOut(u); ctx.save(); [[-3, `rgba(255,70,90,${.5 * (1 - u * .5)})`], [3, `rgba(70,220,255,${.5 * (1 - u * .5)})`], [0, `rgba(255,255,255,${.85 * (1 - u * .5)})`]].forEach(([d, c]) => { ctx.strokeStyle = c; ctx.lineWidth = 3; ctx.beginPath(); ctx.arc(BXC[0] + d, BXC[1], r, 0, 7); ctx.stroke(); }); ctx.restore(); }); } });

// =============== D. Multiball ===============
const R3 = { REL: 2.95, GEN: [.45, .42, .36, .3, .26], MORE: [.22, .19, .16, .14] };
function multiPaths() { let P = [{ W: [{ t: .05, x: PF.lvx - 8, y: PF.lvy, s: '' }], own: 0, prev: '' }]; let tt = .05;
  R3.GEN.forEach((d, g) => { tt += d; const nx = []; P.forEach(p => { for (let c = 0; c < (g === 0 ? 1 : 2); c++) { const [s, x, y] = nextEdge(p.prev), W = p.W.concat([{ t: tt, x, y, s, d, split: g }]); nx.push({ W, own: c === 0 ? p.own : p.W.length - 1, prev: s }); } }); P = nx; });
  R3.MORE.forEach(d => { tt += d; P.forEach(p => { const [s, x, y] = nextEdge(p.prev); p.W.push({ t: tt, x, y, s, d }); p.prev = s; }); });
  P.forEach(p => { const z = p.W[p.W.length - 1], [hx, hy, side] = edgeHit(z.x, z.y); p.W.push({ t: R3.REL, x: hx, y: hy, s: '', d: R3.REL - z.t, ease: eIn, side }); }); return P; }
const OPT_MB = makeIK('D', 'D. Multiball → growth bars', 'On the ding one bolt shoots out of your level number and hits the screen edge, and splits in two. Each bounce splits them again: four, eight, sixteen bolts tearing round the screen, faster every time, every split a hit you hear climbing in pitch, the screen a storm of after-images. At their fastest all sixteen turn at once and dive into your nameplate from every direction: they hit together, impact frames, the frame crushed and springing back, a shock through the bars, echo shockwaves. Then bolts burst back out of the frame, one per stat, each landing a row of the growth panel with a hit.', {
  sheet: 'growth', SA: R3.REL, slams: [[R3.REL, 1.25]],
  plan(tg) { const P = multiPaths(), I = [levelCrack()], seen = {}; P.forEach(p => p.W.slice(1).forEach((b, i) => { if (!b.s) return; const key = Math.round(b.t * 1000) + ':' + Math.round(b.x) + ':' + Math.round(b.y); if (seen[key]) return; seen[key] = 1; const g = b.split; I.push(mkImp(b.t, b.x, b.y, b.s, b.split !== undefined ? 1.1 : .7, { bar: false, inv: true, col: CYW, sh: b.split !== undefined ? 1.5 + g * .6 : .5, snd: b.split !== undefined ? ['IK.split', g] : null })); }));
    R3.MORE.reduce((tt, d, q) => { const T = tt + d; I.push({ t: T, x: -99, y: -99, side: 'c', nx: 0, ny: 0, w: 0, sp: [], bar: false, sh: 0, snd: ['IK.bounce', 8 + q * 2] }); return T; }, R3.GEN.reduce((s, d) => s + d, .05));
    P.forEach(p => { const z = p.W[p.W.length - 1]; I.push(mkImp(R3.REL, z.x, z.y, z.side, .7, { bar: false, sh: 0 })); }); I.push(mkImp(R3.REL, BXC[0], BXC[1], 'c', 3, { big: true, sh: 12 }));
    return { P, tg, I: I.concat(landImps(tg)) }; },
  build(t, k, p) { if (t < .05 || t >= R3.REL) { p.tg.forEach(g => capFly(BXC[0], BXC[1], g.x, g.y, (t - g.t + .26) / .26, 8)); return; }
    p.P.forEach(q => { ricoLines(t, q.W.map((b, i) => i <= q.own && i > 0 ? Object.assign({}, b, { noLine: true }) : b), { fadeK: 7 }); const [x, y, dx, dy, sp] = ricoPos(q.W, t); capsule(x, y, dx, dy, 12 + Math.min(50, sp * 5), 6 + Math.min(8, sp * .6)); });
    const n = p.P.length > 0 ? ricoPos(p.P[0].W, t)[4] : 1; wash('235,245,255', .05 * blindK(n)); } });

// =============== E. Echo replay ===============
const R4 = { REL1: 3.0, E: [[3.35, 1, 1.9], [3.8, 2, 1.4], [4.2, 4, 1.0]], FL: .22, SA: 4.6 };
const OPT_ER = makeIK('E', 'E. Echo replay → card', 'On the ding the bolt shoots out of your level number and ricochets off the screen edges, faster and faster to blinding speed, then dives into your nameplate: impact frames, the frame squashed, a shock through the bars, echo shockwaves. A beat later the echo: every spot it bounced off flashes again at once, a ring of hits all round the screen, and each fires a bolt back into your frame, a second slam. Then a softer second echo from half the spots, and a third from a quarter. The spots keep echoing after that: one bolt from them per stat, landing the 20 and every stat on a card that drops in beside your frame.', {
  sheet: 'card', SA: R4.SA, slams: [[R4.REL1, 1.2], ...R4.E.map(([T, , w]) => [T + R4.FL, w / 3])],
  plan(tg) { const W = ricoPath(.05, [PF.lvx - 8, PF.lvy], geoLegs(.42, .86, .035, 2.55)), z = W[W.length - 1], R = barsR(); W.push({ t: R4.REL1, x: R[0] + R[2], y: R[1] + R[3] / 2, s: '', d: R4.REL1 - z.t, ease: eIn });
    const pts = W.filter(b => b.s), I = [levelCrack(), ...ricoImps(W), mkImp(R4.REL1, R[0] + R[2], R[1] + R[3] / 2, 'r', 3, { big: true, sh: 11 })];
    R4.E.forEach(([T, every, w], q) => { pts.forEach((b, j) => { if (j % every) return; I.push(mkImp(T, b.x, b.y, b.s, .8, { bar: false, inv: true, col: CYW, sh: 0 })); }); I.push({ t: T, x: -99, y: -99, side: 'c', nx: 0, ny: 0, w: 0, sp: [], bar: false, sh: 2, snd: ['IK.echoF', q] }); I.push(mkImp(T + R4.FL, BXC[0], BXC[1], 'c', w, { big: q === 0, sh: 4 * w })); });
    return { W, pts, tg, I: I.concat(landImps(tg)) }; },
  build(t, k, p) { if (t < R4.REL1) { ricoLines(t, p.W, { floor: sp => clamp((sp - 3) / 6) * .3, fadeK: 4 }); if (t > .05) { const hd = ricoHead(t, p.W); speedLines([hd[2], hd[3]], blindK(hd[4])); } }
    R4.E.forEach(([T, every]) => p.pts.forEach((b, j) => { if (j % every) return; capFly(b.x, b.y, BXC[0], BXC[1], (t - T) / R4.FL, 7 + 3 / every); }));
    p.tg.forEach((g, i) => { const b = p.pts[(i * 5) % p.pts.length]; capFly(b.x, b.y, g.x, g.y, (t - g.t + .3) / .3, 8); }); } });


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
