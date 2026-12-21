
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
