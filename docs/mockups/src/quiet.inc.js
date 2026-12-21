// ---------- tenth level, "earned milestone, quiet pride" round (2026-12-19) ----------
// each option is the WHOLE tenth-level moment, drawn from a game the user named (Pokemon evolution, Souls, Zelda,
// WoW's own level-up, Persona 5) plus the evolution build-up as its own idea. Nothing stays on screen afterwards.
// The every-level 2b stat sheet is left out so the moment can be judged alone.
const TCX = VW / 2, QGOLD = '#ffd36a', QG = '255,211,106';
const HPG = HP[1] - HP[0], MPG = MP[1] - MP[0];
const qPre = () => OPTS[OPT].pre || DING;
const qT = () => S.t - qPre();                                         // seconds since this option's ding
const atq = (k, tq, fn) => at(k, tq + qPre() - DING, fn);
function dimAll(a, col = '0,0,0') { if (a <= 0) return; ctx.fillStyle = `rgba(${col},${a})`; ctx.fillRect(-VW, -VH, VW * 3, VH * 3); }
function ringAt(x, y, t, T, R, dur, w, rgb, a0, flat = .6) { const v = (t - T) / dur; if (v <= 0 || v >= 1) return; const rx = 20 + R * eOut(v), a = a0 * Math.pow(1 - v, 1.5);
  ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(${rgb},${a * .3})`; ctx.lineWidth = w * 4; ctx.beginPath(); ctx.ellipse(x, y, rx, rx * flat, 0, 0, 7); ctx.stroke();
  ctx.strokeStyle = `rgba(255,248,235,${a})`; ctx.lineWidth = w; ctx.beginPath(); ctx.ellipse(x, y, rx, rx * flat, 0, 0, 7); ctx.stroke(); ctx.restore(); }
// the shipped Rewind (1.5.1), started at t0: a shine over the full bar, the fill runs back, the new level's XP grows in
const rwF = (t, t0) => { const u = t - t0; return u < .35 ? 1 : u < .8 ? 1 - ((u - .35) / .45) ** 3 : .03 * eOut(clamp((u - .8) / .4)); };
function rwFX(t, t0) { const u = t - t0, b = XB; if (u < 0 || u > .9) return; ctx.save(); ctx.globalCompositeOperation = 'lighter';
  if (u < .45) { const x = b.x + b.w * (u / .35) * 1.1 - 30, sg = ctx.createLinearGradient(x - 40, 0, x + 40, 0); sg.addColorStop(0, 'rgba(255,255,255,0)'); sg.addColorStop(.5, 'rgba(255,255,255,.5)'); sg.addColorStop(1, 'rgba(255,255,255,0)'); ctx.fillStyle = sg; ctx.fillRect(b.x, b.y, b.w, b.h); }
  if (u >= .35 && u < .85) { const x = b.x + b.w * Math.max(0, rwF(t, t0)), a = 1 - clamp((u - .8) / .05); ctx.fillStyle = `rgba(255,255,255,${.8 * a})`; ctx.fillRect(x - 2, b.y - 2, 4, b.h + 4); lglow(x, b.y + b.h / 2, 12, '215,175,255', .55 * a); }
  ctx.restore(); }
// the world: ground, the character, the action bar, and the XP bar driven by the option (o.xp(t) -> {f | seg, rw, white, jy})
world = function () { const g = GROUNDS[GROUND], gr = ctx.createRadialGradient(VW * .4, VH * .7, 0, VW * .4, VH * .7, VW * .75); gr.addColorStop(0, g[0]); gr.addColorStop(.6, g[1]); gr.addColorStop(1, g[2]); ctx.fillStyle = gr; ctx.fillRect(-VW, -VH, VW * 3, VH * 3);
  const c = ctx.createLinearGradient(0, 374, 0, 494); c.addColorStop(0, '#6d5a44'); c.addColorStop(1, '#3b2f22'); ctx.save(); ctx.globalAlpha = .9; ctx.fillStyle = c; ctx.beginPath(); ctx.roundRect(612, 374, 56, 120, [28, 28, 8, 8]); ctx.fill(); ctx.restore();
  for (let i = 0; i < 12; i++) { const s = 34, x = VW / 2 - 6 * (s + 3) + i * (s + 3); ctx.fillStyle = 'rgba(20,18,14,.92)'; ctx.fillRect(x, VH - 30, s, 26); ctx.strokeStyle = '#4a4234'; ctx.strokeRect(x + .5, VH - 29.5, s - 1, 25); }
  const o = OPTS[OPT], t = qT(), X = (o.xp && o.xp(t)) || {}, b = XB, rw = X.rw ?? 0;
  const f = X.f != null ? X.f : t < 0 ? .93 + .07 * eOut(clamp(S.t / DING)) : t < rw ? 1 : rwF(t, rw), seg = X.seg || [0, f];
  ctx.save(); ctx.translate(0, X.jy || 0);
  ctx.fillStyle = '#0a0a0a'; ctx.fillRect(b.x - 2, b.y - 2, b.w + 4, b.h + 4); ctx.fillStyle = '#1a1424'; ctx.fillRect(b.x, b.y, b.w, b.h);
  if (seg[1] > seg[0]) { const xg = ctx.createLinearGradient(0, b.y, 0, b.y + b.h); xg.addColorStop(0, '#b070f0'); xg.addColorStop(1, '#5a22a0'); ctx.fillStyle = xg; ctx.fillRect(b.x + b.w * seg[0], b.y, b.w * (seg[1] - seg[0]), b.h);
    if (X.white) { ctx.fillStyle = `rgba(245,236,255,${X.white})`; ctx.fillRect(b.x + b.w * seg[0], b.y, b.w * (seg[1] - seg[0]), b.h); } }
  if (X.f == null && !X.seg && t >= rw) rwFX(t, rw);
  ctx.fillStyle = '#0a0a0a'; for (let i = 1; i < 20; i++) ctx.fillRect(b.x + b.w * i / 20 - .5, b.y, 1, b.h);
  ctx.restore(); if (o.xpOver) { ctx.save(); o.xpOver(t); ctx.restore(); } };
function makeQ(key, name, desc, o) { const pre = o.pre || DING;
  return { name, pre, xp: o.xp, xpOver: o.xpOver, length: pre + o.post - DING, view: [0, 0, VW, VH], desc: `<b>${name}</b>. ${desc}`,
    draw(S) { const t = qT(); at(key + '.f0', -9, () => { S.q = {}; });
      if (o.under) { ctx.save(); o.under(t, key); ctx.restore(); }
      const L = o.lv ? o.lv(t) : { lv: t < 0 ? 19 : 20 }, up = L.lv >= 20;
      playerFrame({ lv: L.lv, lvScale: L.lvScale || 1, lvCol: L.lvCol || '#ffd100', hpFill: 1, mpFill: 1, hpLabel: `${fmt(up ? HP[1] : HP[0])} / ${fmt(up ? HP[1] : HP[0])}`, mpLabel: `${fmt(up ? MP[1] : MP[0])} / ${fmt(up ? MP[1] : MP[0])}` });
      ctx.save(); o.draw(t, key); ctx.restore(); } };
}
// the frame's level number turning over at T: a pop and a glint
const lvAt = (T, pop = .7) => t => t < T ? { lv: 19 } : { lv: 20, lvScale: 1 + pop * Math.exp(-(t - T) * 7) };
const lvGlint = (key, T) => atq(key + '.lvg', T, () => { lp({ kind: 'glint', x: PF.lvx - 4, y: PF.lvy - 8, s: 12, life: .6 }); lp({ kind: 'flash', x: PF.lvx - 8, y: PF.lvy - 4, s: 40, life: .35, rgb: QG, a: .6 }); });

// ---------- A. Evolution "Oh?" (Pokemon evolution) ----------
const EVC = [TCX, 300];
const EVS = (() => { const r = []; let c = .95, d = .42; while (c < 3.35) { r.push(c); c += d; d = Math.max(.05, d * .8); } return r; })();
const EV_FLASH = 3.65, EV_FLY = 5.45, EV_LAND = 6.0;
function evGlyph(s, x, y, sc, a, white) { if (a <= 0) return; ctx.save(); ctx.translate(x, y); ctx.scale(sc, sc);
  ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, 0, 170, white ? '200,165,255' : '255,200,120', (white ? .5 : .35) * a); ctx.restore();
  txt(s, 0, 56, `700 160px ${BIG}`, white ? '#fbf7ff' : QGOLD, 'center', a); ctx.restore(); }
function drawEvolve(t, key) {
  atq(key + '.oh', .15, () => tsnd('EV.oh'));
  // "Oh?": play pauses, one curious line
  const ohA = clamp((t - .15) / .3) * (1 - clamp((t - .75) / .25)); txt('Oh?', TCX, 316, `italic 400 58px ${BIG}`, '#ece4f8', 'center', ohA, '2px');
  // the flicker: the old and the new level, white, swapping faster and faster
  let k = -1; EVS.forEach((s, i) => { if (t >= s) k = i; atq(key + '.sw' + i, s, () => tsnd('EV.tick', i)); });
  const prog = clamp((t - .95) / 2.4);
  if (t < EV_FLASH) { const a = clamp((t - .9) / .3), last = k >= 0 ? EVS[k] : .9, pulse = 1 + .05 * Math.exp(-(t - last) * 14), glyph = t >= 3.38 ? '20' : k % 2 === 0 ? '20' : '19';
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(EVC[0], EVC[1], 120 + 220 * prog, '190,150,255', (.15 + .35 * prog) * a); ctx.restore();
    evGlyph(glyph, EVC[0], EVC[1], pulse, a, true);
    // light drawn in: a soft lilac ring closes in on the number with each swap (no dots: they read as stars)
    EVS.forEach((s, i) => { const v = (t - s) / .55; if (v <= 0 || v >= 1 || t > 3.38) return; const rx = 60 + 340 * (1 - eOut(v)), aa = Math.sin(Math.PI * v) * (.25 + .35 * prog);
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(200,165,255,${aa * .35})`; ctx.lineWidth = 10; ctx.beginPath(); ctx.ellipse(EVC[0], EVC[1], rx, rx * .62, 0, 0, 7); ctx.stroke();
      ctx.strokeStyle = `rgba(240,230,255,${aa})`; ctx.lineWidth = 1.5; ctx.beginPath(); ctx.ellipse(EVC[0], EVC[1], rx, rx * .62, 0, 0, 7); ctx.stroke(); ctx.restore(); }); }
  // the flash, then the new level in colour
  atq(key + '.fl', EV_FLASH, () => { tsnd('EV.fan'); lp({ kind: 'flash', x: EVC[0], y: EVC[1], s: 420, life: .7, rgb: '255,240,220', a: .8 }); });
  const fv = (t - EV_FLASH) / .55; if (fv > 0 && fv < 1) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; dimAll(.5 * (1 - fv) ** 2, '255,250,240'); ctx.restore(); }
  ringAt(EVC[0], EVC[1], t, EV_FLASH, 640, .7, 3, QG, .7, .62);
  if (t >= EV_FLASH && t < EV_LAND) { const kf = eInOut(clamp((t - EV_FLY) / (EV_LAND - EV_FLY))), x = lerp(EVC[0], PF.lvx - 9, kf), y = lerp(EVC[1], PF.lvy - 2, kf) - 50 * Math.sin(Math.PI * kf), sc = lerp(1 + .15 * (1 - eBack(clamp((t - EV_FLASH) / .4))), .1, eIn(kf));
    if (S.dt > 0 && kf > 0 && kf < 1) lp({ x, y, vx: rnd(-30, 30), vy: rnd(-30, 30), life: .4, s: 2.4, rgb: QG });
    evGlyph('20', x, y, sc, 1, false); }
  const cA = clamp((t - 3.95) / .35) * (1 - clamp((t - 5.2) / .3)); txt('Hero reached level 20', TCX, 440, `600 28px ${F}`, '#efe6d0', 'center', cA, '3px');
  atq(key + '.ld', EV_LAND, () => tsnd('EV.land')); lvGlint(key, EV_LAND); }

// ---------- B. Victory line (Souls) ----------
const VL_STRIKE = .9;
function drawVictory(t, key) { const out = 1 - clamp((t - 4.6) / 1); if (out <= 0) return;
  atq(key + '.st', VL_STRIKE, () => tsnd('VL.strike')); lvGlint(key, VL_STRIKE);
  ctx.globalAlpha = out;
  // the dark band across the middle
  const bA = eOut(clamp((t - .3) / .7)); if (bA > 0) { const g = ctx.createLinearGradient(0, 205, 0, 395); g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(.3, `rgba(0,0,0,${.72 * bA})`); g.addColorStop(.7, `rgba(0,0,0,${.72 * bA})`); g.addColorStop(1, 'rgba(0,0,0,0)'); ctx.fillStyle = g; ctx.fillRect(-VW, 205, VW * 3, 190); }
  // the line: fades up on the strike and keeps growing very slowly
  const a = eOut(clamp((t - VL_STRIKE) / 1.2)), sc = 1 + .05 * clamp((t - VL_STRIKE) / 4.5);
  ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.translate(TCX, 288); ctx.scale(1, .22); lglow(0, 0, 460, '255,200,120', .28 * a); ctx.restore();
  ctx.save(); ctx.translate(TCX, 300); ctx.scale(sc, sc); txt('LEVEL 20', 0, 34, `600 96px "Times New Roman", serif`, '#e8c87e', 'center', a, '22px'); ctx.restore();
  const sA = clamp((t - 1.75) / .7) * .9; txt(`+${HPG} HEALTH      +${MPG} MANA      +1 TALENT POINT`, TCX, 386, `600 21px ${F}`, '#cdbf9f', 'center', sA, '5px');
  ctx.globalAlpha = 1; }

// ---------- C. Held aloft (Zelda) ----------
const HA_UP = .5, HA_TOP = 1.25, HA_DROP = 3.65, HA_SET = 4.25, HAC = [TCX, 290];
function haEmblem(x, y, sc, a, orb) { ctx.save(); ctx.translate(x, y); ctx.scale(sc * 1.4, sc * 1.4);
  ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(0, 0, 110, '255,215,150', .45 * a + .4 * orb); lglow(0, 0, 26, '255,250,235', orb); ctx.restore();
  const e = a * (1 - orb); if (e > 0) { ctx.globalAlpha *= e; ctx.fillStyle = 'rgba(14,11,8,.94)'; ctx.beginPath(); ctx.arc(0, 0, 60, 0, 7); ctx.fill();
    ctx.strokeStyle = QGOLD; ctx.lineWidth = 4; ctx.stroke(); ctx.strokeStyle = 'rgba(255,211,106,.45)'; ctx.lineWidth = 1; ctx.beginPath(); ctx.arc(0, 0, 50, 0, 7); ctx.stroke();
    txt('20', 0, 20, `700 56px ${BIG}`, QGOLD, 'center'); }
  ctx.restore(); }
function drawHeld(t, key) {
  atq(key + '.pl', 0, () => tsnd('HA.pull')); atq(key + '.tp', HA_TOP, () => { tsnd('HA.fan'); lp({ kind: 'flash', x: HAC[0], y: HAC[1], s: 300, life: .6, rgb: '255,220,150', a: .6 }); });
  atq(key + '.dp', HA_DROP, () => tsnd('HA.drop')); atq(key + '.st', HA_SET, () => { tsnd('HA.set'); lp({ kind: 'flash', x: PF.lvx - 8, y: PF.lvy - 4, s: 70, life: .4, rgb: QG, a: .8 }); }); lvGlint(key, HA_SET);
  // the bar's fill gathers into a ball of light at its middle
  if (t >= 0 && t < HA_UP + .05) { const k = clamp(t / HA_UP); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(XC[0], XC[1], 16 + 30 * k, '255,220,160', .4 + .5 * k); ctx.restore(); }
  // rays behind it while it is held up
  const rA = clamp((t - HA_TOP) / .3) * (1 - clamp((t - HA_DROP + .1) / .35)); if (rA > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.translate(HAC[0], HAC[1]); ctx.rotate((t - HA_TOP) * .18);
    for (let i = 0; i < 14; i++) { ctx.rotate(Math.PI * 2 / 14); const g = ctx.createLinearGradient(0, 0, 0, -250); g.addColorStop(0, `rgba(255,220,150,${.3 * rA})`); g.addColorStop(1, 'rgba(255,220,150,0)'); ctx.fillStyle = g; ctx.beginPath(); ctx.moveTo(-5, 0); ctx.lineTo(-24, -250); ctx.lineTo(24, -250); ctx.lineTo(5, 0); ctx.fill(); }
    ctx.restore(); }
  let x = XC[0], y = XC[1], sc = .5, a = 1, orb = 1;
  if (t < HA_UP) { if (t < 0) return; sc = .3 + .2 * clamp(t / HA_UP); }
  else if (t < HA_TOP + .3) { const k = clamp((t - HA_UP) / (HA_TOP - HA_UP)); y = lerp(XC[1], HAC[1] - 10, eInOut(k)) + 10 * eOut(clamp((t - HA_TOP) / .3)); sc = lerp(.5, 1, eOut(k)); orb = 1 - clamp((k - .7) / .3);
    if (S.dt > 0 && k < 1) lp({ x: x + rnd(-6, 6), y: y + 20, vx: rnd(-20, 20), vy: rnd(10, 60), life: .45, s: 2.4, rgb: '255,215,150' }); }
  else if (t < HA_DROP) { x = HAC[0]; y = HAC[1] + 4 * Math.sin((t - HA_TOP - .3) * 2.4); sc = 1; orb = 0; }
  else if (t < HA_SET) { const k = eInOut(clamp((t - HA_DROP) / (HA_SET - HA_DROP))); x = lerp(HAC[0], PF.lvx - 9, k); y = lerp(HAC[1], PF.lvy - 4, k) - 90 * Math.sin(Math.PI * k); sc = lerp(1, .15, eIn(k)); orb = 0;
    if (S.dt > 0) lp({ x, y, vx: rnd(-30, 30), vy: rnd(-30, 30), life: .4, s: 2.4, rgb: QG }); }
  else return;
  haEmblem(x, y, sc, a, orb);
  const gA = clamp((t - 1.7) / .4) * (1 - clamp((t - HA_DROP + .2) / .3)); txt(`+${HPG} Health   ·   +${MPG} Mana   ·   +1 Talent point`, TCX, HAC[1] + 140, `600 23px ${F}`, '#efe6d0', 'center', gA, '1px'); }

// ---------- D. Gold column (WoW's level-up column, rising from where the bar was finished) ----------
const GCX = XB.x + XB.w - 6, GC_TOP = 300;
function drawColumn(t, key) { if (t < 0) return;
  atq(key + '.st', 0, () => { tsnd('GC.sting'); lp({ kind: 'flash', x: GCX, y: XC[1], s: 160, life: .5, rgb: QG, a: .8 }); }); atq(key + '.tp', 1.05, () => tsnd('GC.top')); lvGlint(key, .15);
  const top = lerp(XC[1], -30, eOut(clamp(t / .45))), bot = lerp(XC[1] + 6, -30, eIn(clamp((t - 2.5) / 1.1))), I = 1 - clamp((t - 3.4) / .3);
  if (bot > top && I > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const W = 96;
    const hg = ctx.createLinearGradient(GCX - W, 0, GCX + W, 0); hg.addColorStop(0, 'rgba(255,190,90,0)'); hg.addColorStop(.32, `rgba(255,195,100,${.22 * I})`); hg.addColorStop(.5, `rgba(255,235,190,${.42 * I})`); hg.addColorStop(.68, `rgba(255,195,100,${.22 * I})`); hg.addColorStop(1, 'rgba(255,190,90,0)');
    ctx.fillStyle = hg; ctx.fillRect(GCX - W, top, W * 2, bot - top);
    const tg = ctx.createLinearGradient(0, top, 0, top + 90); tg.addColorStop(0, 'rgba(255,240,200,0)'); tg.addColorStop(1, 'rgba(0,0,0,0)'); ctx.fillStyle = `rgba(255,250,235,${.22 * I})`; ctx.fillRect(GCX - 3, top + 30, 6, bot - top - 30);
    // two streams of motes winding up the column
    for (let i = 0; i < 26; i++) { const yy = XC[1] - ((t * 330 + i * 31) % 740), side = Math.sin(t * 5 + i * 1.7), xx = GCX + 44 * side, dep = .5 + .5 * Math.cos(t * 5 + i * 1.7); if (yy < top || yy > bot) continue; lglow(xx, yy, 7 + 3 * dep, '255,215,140', (.35 + .55 * dep) * I); }
    ctx.translate(GCX, XC[1] + 2); ctx.scale(1, .28); lglow(0, 0, 110, '255,200,110', .7 * I * (1 - clamp((t - 2.5) / .6))); ctx.restore(); }
  if (S.dt > 0 && t < 2.6) lp({ x: GCX + rnd(-30, 30), y: XC[1] - rnd(0, 40), vx: rnd(-8, 8), vy: -rnd(220, 420), life: rnd(.8, 1.3), s: rnd(1.6, 2.6), rgb: '255,225,160' });
  // the new number rides up inside it and fades as the light lifts past it
  const ry = lerp(XC[1] - 10, GC_TOP, eOut(clamp((t - .2) / .9))), nA = clamp((t - .2) / .25) * (1 - clamp((t - 3.05) / .4));
  if (nA > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(GCX, ry - 28, 90, '255,215,140', .45 * nA); ctx.restore(); txt('20', GCX, ry, `700 84px ${BIG}`, QGOLD, 'center', nA); } }

// ---------- E. Persona cut-in ----------
const PC_POP = .12, PC_OUT = 1.75;
function drawPersona(t, key) { if (t < 0 || t > 2.3) return;
  atq(key + '.in', 0, () => tsnd('PC.in')); atq(key + '.pp', PC_POP, () => tsnd('PC.pop')); atq(key + '.ot', PC_OUT, () => tsnd('PC.out')); lvGlint(key, PC_POP);
  dimAll(.32 * clamp(t / .12) * (1 - clamp((t - PC_OUT) / .3)));
  const kick = 7 * Math.exp(-(t - PC_POP) * 18) * (t > PC_POP ? 1 : 0);
  const slide = d => 1700 * (1 - eOut(clamp((t - d) / .16))) - 2000 * eIn(clamp((t - PC_OUT) / .2));
  ctx.save(); ctx.translate(TCX + kick * Math.sin(t * 90), 300 + kick * .6 * Math.cos(t * 70)); ctx.rotate(-.17);
  const xg = slide(.045), xb = slide(0);
  ctx.fillStyle = QGOLD; ctx.fillRect(-1000 + xg, -84, 2000, 168);
  ctx.fillStyle = '#0b0a0c'; ctx.fillRect(-1000 + xb, -72, 2000, 144);
  ctx.save(); ctx.beginPath(); ctx.rect(-1000 + xb, -72, 2000, 144); ctx.clip(); ctx.fillStyle = 'rgba(255,211,106,.2)';
  for (let c = 0; c < 26; c++) for (let r = 0; r < 7; r++) { const rr = .6 + c * .2; ctx.beginPath(); ctx.arc(xb + 60 + c * 20 + (r % 2) * 10, -60 + r * 20, rr, 0, 7); ctx.fill(); }
  ctx.restore();
  ctx.save(); ctx.translate(xb - 14 * clamp(t / PC_OUT), 0); ctx.transform(1, 0, -.22, 1, 0, 0);
  txt('LEVEL UP', -360, 14, `italic 900 64px ${F}`, '#ffffff', 'left', 1, '2px');
  const pA = clamp((t - PC_POP) / .04), ps = 1 + .55 * (1 - eOut(clamp((t - PC_POP) / .15)));
  ctx.save(); ctx.translate(210, 4); ctx.scale(ps, ps); txt('20', 0, 52, `italic 900 150px ${F}`, QGOLD, 'center', pA); ctx.restore();
  txt(`+${HPG} HP    +${MPG} MP    +1 TALENT`, -356, 52, `italic 700 22px ${F}`, '#e8e0d0', 'left', clamp((t - .3) / .15), '3px');
  ctx.restore();
  const sv = (t - PC_OUT - .2) / .3; if (sv > 0 && sv < 1) { const w = 1500 * (1 - eIn(sv)); ctx.fillStyle = QGOLD; ctx.fillRect(-w / 2, -1.5, w, 3); }
  ctx.restore(); }

// ---------- F. Approach glow (the evolution's long build as the main event) ----------
const AGS = [[-3.8, .78, .82], [-3.0, .82, .86], [-2.3, .86, .895], [-1.6, .895, .93], [-1.0, .93, .96], [-.45, .96, .985], [0, .985, 1]];
const agF = t => { let f = .78; for (const [s, a, b] of AGS) if (t >= s) f = a + (b - a) * eOut(clamp((t - s) / .25)); return f; };
const agW = t => t < 0 ? clamp((agF(t) - .84) / .16) : Math.exp(-t * 4);
function agOver(t) { const f = t < .7 ? agF(t) : 1, W = agW(t), br = .72 + .28 * Math.sin(t * 5.4), fx = XB.x + XB.w * f; if (W <= .01 || t > .7) return;
  ctx.globalCompositeOperation = 'lighter';
  const g = ctx.createLinearGradient(fx - 220, 0, fx, 0); g.addColorStop(0, 'rgba(255,190,110,0)'); g.addColorStop(1, `rgba(255,205,130,${.85 * W * br})`); ctx.fillStyle = g; ctx.fillRect(Math.max(XB.x, fx - 220), XB.y, Math.min(220, fx - XB.x), XB.h);
  ctx.save(); ctx.translate(fx - 30, XC[1]); ctx.scale(1, .3); lglow(0, 0, 50 + 150 * W, '255,195,115', .65 * W * br); ctx.restore();
  ctx.fillStyle = `rgba(255,211,106,${.7 * W * br})`; ctx.fillRect(XB.x + XB.w + 4, XB.y - 3, 2, XB.h + 6); }
function drawApproach(t, key) {
  AGS.forEach(([s], i) => atq(key + '.g' + i, s, () => { if (i < AGS.length - 1) { tsnd('AG.gain', i); lp({ kind: 'flash', x: XB.x + XB.w * AGS[i][2], y: XC[1], s: 36, life: .3, rgb: i > 3 ? '255,200,130' : '215,175,255', a: .7 }); } }));
  atq(key + '.rl', 0, () => { tsnd('AG.release'); lp({ kind: 'flash', x: XB.x + XB.w - 10, y: XC[1], s: 140, life: .45, rgb: QG, a: .8 }); }); lvGlint(key, 0);
  // the release: the gathered warmth lifts off the bar in one wave and the screen warms for a moment
  for (const [d, k] of [[0, 1], [.14, .5]]) { const v = (t - d) / 1.5; if (v <= 0 || v >= 1) continue; ctx.save(); ctx.globalCompositeOperation = 'lighter'; if (!d) dimAll(.12 * (1 - v) ** 2, '255,190,120');
    const y = XC[1] - 330 * eOut(v); ctx.save(); ctx.translate(XC[0], y); ctx.scale(1, .06 + .1 * v); lglow(0, 0, 440, '255,200,130', .9 * k * (1 - v) ** 1.5); ctx.restore();
    const w = 760 * (1 + .25 * v), lg = ctx.createLinearGradient(XC[0] - w / 2, 0, XC[0] + w / 2, 0); lg.addColorStop(0, 'rgba(255,230,180,0)'); lg.addColorStop(.5, `rgba(255,242,210,${.95 * k * (1 - v) ** 2})`); lg.addColorStop(1, 'rgba(255,230,180,0)'); ctx.fillStyle = lg; ctx.fillRect(XC[0] - w / 2, y - 1.5, w, 3);
    ctx.restore(); } }

const QS = {
  'EV.oh': [() => { tone(330, .3, .06, 'triangle'); tone(440, .45, .06, 'triangle', .16); }, .03],
  'EV.tick': [(i = 0) => { tone(i % 2 ? 392 : 523, .1, .035, 'sine'); tone(55 + 3 * Math.min(i, 12), .22, .05 + .015 * Math.min(i, 14)); }, .03],
  'EV.fan': [() => { tone(60, .4, .4); [523, 659, 784].forEach((f, k) => tone(f, .16, .07, 'triangle', k * .1)); tone(1047, 1.4, .07, 'triangle', .3); [262, 330, 392].forEach(f => tone(f, 1.5, .04, 'triangle', .3)); tone(131, 1.3, .1, 'sine', .3); }, .12],
  'EV.land': [() => { tone(70, .18, .3); tone(784, .5, .04, 'sine', .01); }, .05],
  'VL.strike': [() => { noise(.06, .22, 180, .8); tone(55, 3.2, .5); tone(110, 2.6, .18); tone(165, 2.2, .07); tone(330, 1.7, .025); }, .14],
  'HA.pull': [() => { tone(196, .5, .04, 'sine', 0, 1.25); tone(98, .4, .1); }, .03],
  'HA.fan': [() => { tone(65, .35, .35); [392, 523, 659, 784].forEach((f, k) => tone(f, .18, .07, 'triangle', k * .11)); [523, 659, 784, 1047].forEach(f => tone(f, 1.6, .035, 'triangle', .44)); tone(131, 1.5, .09, 'sine', .44); }, .12],
  'HA.drop': [() => { tone(659, .2, .03, 'triangle'); tone(523, .25, .03, 'triangle', .08); }, .02],
  'HA.set': [() => { tone(70, .2, .35); tone(1047, .6, .03, 'sine', .01); tone(784, .5, .03, 'sine', .01); }, .06],
  'GC.sting': [() => { tone(65, .4, .4); noise(.04, .12, 500, 1); [523, 659, 784, 1047].forEach((f, k) => tone(f, .5, .06, 'triangle', k * .05)); [392, 494, 587, 784].forEach(f => tone(f, 1.8, .025, 'sine', .2)); }, .11],
  'GC.top': [() => { tone(784, .7, .035, 'sine'); tone(1175, .6, .02, 'sine', .04); }, .03],
  'PC.in': [() => { tone(82, .25, .35); noise(.03, .12, 900, 1); [330, 392, 494, 587].forEach(f => tone(f, .16, .05, 'triangle')); }, .08],
  'PC.pop': [() => { tone(60, .22, .5); [370, 440, 554, 659].forEach(f => tone(f, .3, .055, 'triangle', .01)); }, .1],
  'PC.out': [() => { tone(587, .12, .035, 'triangle'); tone(440, .16, .035, 'triangle', .07); }, .025],
  'AG.gain': [(i = 0) => { const f = [392, 440, 523, 587, 659, 784][i % 6]; tone(f, .3, .04, 'triangle'); tone(f * 2, .2, .012, 'sine', .01); }, .025],
  'AG.release': [() => { tone(65, .45, .35); tone(523, 2.4, .08); tone(784, 1.9, .035); tone(1047, 1.5, .02); tone(262, 1.8, .06, 'triangle'); }, .11],
};
const QD = 'The whole tenth-level moment (19 \u2192 20); nothing stays on screen afterwards. The every-level stat sheet is left out here so the moment can be judged alone. ';
const OPTS = {
  A: makeQ('A', 'A. Evolution \u201cOh?\u201d', QD + 'From Pok\u00e9mon evolution. On the ding the XP bar holds full and turns white, the screen dims and a single \u201cOh?\u201d appears. A big white level number shows mid-screen and flickers between 19 and 20, slowly at first, then faster and faster while lilac light gathers into it. A short silent beat, a clean flash, and 20 stands in gold with a warm fanfare and \u201cHero reached level 20\u201d. Then the number flies to the player frame and becomes its level; the bar does the usual Rewind.', { post: 7, draw: drawEvolve, lv: lvAt(EV_LAND, .8),
    xp: t => t >= 0 && t < EV_FLASH ? { f: 1, white: .5 + .25 * Math.sin(t * 6) } : { rw: EV_FLASH },
    under: t => dimAll(.5 * eOut(clamp(t / .5)) * (1 - clamp((t - EV_FLY) / .7))) }),
  B: makeQ('B', 'B. Victory line', QD + 'From Souls. The XP bar does its calm Rewind while the screen slowly dims and a wide dark band forms across the middle. On one deep, ringing tone \u201cLEVEL 20\u201d fades up in large serif type and keeps growing very slightly; a quiet line of what you gained fades in under it. It holds about three seconds with almost no motion, then everything fades away.', { post: 6.2, draw: drawVictory, lv: lvAt(VL_STRIKE, .4),
    under: t => dimAll(.5 * eInOut(clamp(t / 1)) * (1 - clamp((t - 4.6) / 1))) }),
  C: makeQ('C', 'C. Held aloft', QD + 'From Zelda\u2019s heart container. On the ding the XP bar\u2019s fill pulls in from both ends into a ball of light at its middle. The ball rises to mid-screen and opens into a gold emblem with the new level; it is held up there in slowly turning rays with a short rising fanfare, what you gained written under it. Then it drops in an arc to the player frame and sets into the level number with a soft knock.', { post: 5.6, draw: drawHeld, lv: lvAt(HA_SET, 1),
    xp: t => t < 0 ? null : t < HA_UP ? { seg: [.5 * eIn(clamp(t / HA_UP)), 1 - .5 * eIn(clamp(t / HA_UP))] } : { f: .03 * eOut(clamp((t - HA_SET - .1) / .4)) },
    under: t => dimAll(.35 * eOut(clamp((t - .4) / .6)) * (1 - clamp((t - HA_DROP) / .7))) }),
  D: makeQ('D', 'D. Gold column', QD + 'From WoW\u2019s own level-up, moved off the character: a column of warm gold light shoots up from the end of the XP bar, where the level was just finished, with motes winding up through it. The new number rides up inside the column and hangs there with a short warm sting; then the light lifts away from the bottom up, taking the number with it. The bar does its Rewind under it.', { post: 4.6, draw: drawColumn, lv: lvAt(.15, .6),
    xp: t => ({ rw: .9 }), under: t => dimAll(.22 * eOut(clamp(t / .4)) * (1 - clamp((t - 2.8) / .8))) }),
  E: makeQ('E', 'E. Persona cut-in', QD + 'From Persona 5. A black band with a gold edge slashes across the screen at an angle, \u201cLEVEL UP\u201d in bold slanted type; a big gold 20 pops in with a small camera kick and a crisp chord stab, a short line of what you gained under it. It drifts for a moment, then the band slides off the other side and leaves a thin gold line that snaps shut. Quick and stylish, not loud.', { post: 2.8, draw: drawPersona, lv: lvAt(PC_POP, .7) }),
  F: makeQ('F', 'F. Approach glow', QD + 'The evolution\u2019s long build as the main event. Through the last stretch of level 19 (shown sped up) each kill moves the fill, and from about 85% the fill\u2019s front warms toward gold, breathing slowly, with a small gold tick at the bar\u2019s end as the goal. The ding releases it all at once: one warm tone, a wave of gold light lifts off the bar and rises away, the screen warms for a moment, then the bar does its calm Rewind.', { pre: 4.2, post: 3.2, draw: drawApproach, xpOver: agOver,
    xp: t => t < .7 ? { f: agF(t), jy: t > 0 ? 2.5 * Math.exp(-t * 9) * Math.sin(t * 40) : 0 } : { rw: .7 } }),
};
const TPAGE = 'E,F'.split(','); for (const k of Object.keys(OPTS)) if (!TPAGE.includes(k)) delete OPTS[k];
