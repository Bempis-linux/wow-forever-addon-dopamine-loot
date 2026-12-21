// ---------- 2b revisit round (2026-12-20): four whole scenes next to the lock (A). Each option draws its own frame,
// sheet, hits and sound from the light kit; nothing from the lock's bars or sheet code. ----------
const gainI = i => STATS[i][3] - STATS[i][2];
function ps(name, ...a) { snd(name, () => SOUNDS[name][0](...a)); }
const SC5 = [392, 440, 494, 587, 659, 784, 880, 988];
const GAINCOL = '#36e05a', TALG = '#ffd36a';
function sparkBurst(x, y, n, o = {}) { for (let q = 0; q < n; q++) { const a = o.dir !== undefined ? o.dir + rnd(-(o.spread ?? .8), o.spread ?? .8) : rnd(0, 6.28), v = rnd((o.sp ?? 200) * .45, o.sp ?? 200);
  lp({ x, y, vx: Math.cos(a) * v, vy: Math.sin(a) * v, g: o.g ?? 500, drag: o.drag ?? 3.2, life: rnd(.28, o.life ?? .55), s: rnd(1.5, o.s ?? 2.6), rgb: o.rgb || CB, delay: o.delay || 0, maxL: o.maxL }); } }
function glintsAt(x, y, n, s = 10, spread = 16, d0 = 0) { for (let q = 0; q < n; q++) lp({ kind: 'glint', x: x + rnd(-spread, spread), y: y + rnd(-spread * .6, spread * .6), s: rnd(s * .7, s), life: rnd(.5, .75), delay: d0 + q * .07 }); }
function flashAt(x, y, s, a = 1, rgb, life = .3) { lp({ kind: 'flash', x, y, s, life, a, rgb }); }
const punch = (dt, amp = .6, k = 10) => dt < 0 ? 1 : 1 + amp * Math.exp(-dt * k) * Math.cos(dt * 18);
const jolt = (dt, amp, k = 10, f = 26) => dt < 0 ? 0 : amp * Math.exp(-dt * k) * Math.cos(dt * f);
const cntV = (a, b, t0, t, d) => Math.round(lerp(a, b, eOut(clamp((t - t0) / d))));
const mixRGB = (a, b, u) => a.split(',').map((v, i) => Math.round(lerp(+v, +b.split(',')[i], u))).join(',');
function scaledTxt(s, x, y, px, col, sc, align = 'right', weight = 800, a = 1) { ctx.save(); ctx.translate(x, y); ctx.scale(sc, sc); txt(s, 0, 0, `${weight} ${px}px ${F}`, col, align, a); ctx.restore(); }
function addGlow(fn) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; fn(); ctx.restore(); }
// the frame's bar labels redrawn bold (the frame's own label is hidden while a count runs)
function barLabels(hp, mp, jx = 0, jy = 0) { [['#000', 1, 1], ['#000', -1, 1], ['#000', 1, -1], ['#000', -1, -1], ['#fff', 0, 0]].forEach(([c, d, e]) => {
  txt(`${fmt(hp)} / ${fmt(hp)}`, PF.bx + PF.bw / 2 + d + jx, PF.hy + PF.hh / 2 + 4 + e + jy, `700 11px ${F}`, c, 'center'); txt(`${fmt(mp)} / ${fmt(mp)}`, PF.bx + PF.bw / 2 + d + jx, PF.my + PF.mh / 2 + 3 + e + jy, `700 9px ${F}`, c, 'center'); }); }
function barFlash(y, h, a, jx = 0, jy = 0) { if (a <= .01) return; addGlow(() => { ctx.fillStyle = `rgba(255,240,200,${.55 * a})`; ctx.fillRect(PF.bx + jx, y + jy, PF.bw, h); lglow(PF.bx + PF.bw + jx, y + h / 2 + jy, 18, CB, .5 * a); }); }
// B's landing: gold light fills the new number from below like a liquid (0.22 s), a bright surface line riding up
function liquidFill(s, x, y, px, h) { const f = eOut(clamp(h / .22)), a = 1 - clamp((h - .3) / .2), w = tw(s, `800 ${px}px ${F}`), top = y - px * .82, bot = y + 2, ly = lerp(bot, top, f);
  ctx.save(); ctx.beginPath(); ctx.rect(x - w - 2, ly, w + 4, bot - ly + 1); ctx.clip(); txt(s, x, y, `800 ${px}px ${F}`, `rgba(255,214,110,${a})`, 'right'); ctx.restore();
  if (f < 1) addGlow(() => { lstreak(x - w - 3, ly, x + 3, ly, 2, .9 * a); lglow(x - w / 2, ly, 12, CB, .5 * a); }); }
// health/mana gains beside the frame's bars (right of the frame), held until the sheet closes
function barGains(thp, tmp, tclose, t, jy = 0) { [[thp, HP, PF.hy + PF.hh / 2 + 4, '#36d24a'], [tmp, MP, PF.my + PF.mh / 2 + 4, '#7fb2ff']].forEach(([t0, v, y, col]) => {
  if (t < t0) return; const a = eOut(clamp((t - t0) / .2)) * (1 - clamp((t - tclose) / .3)); txt('+' + (v[1] - v[0]), PF.x + PF.w + 6 + 4 * (1 - a), y + jy, `800 12px ${F}`, col, 'left', a); }); }
// a grow/shrink factor for a sheet that opens at o and closes at c
const openK = (t, o, c, d = .26) => t < o ? 0 : t < c ? eOut(clamp((t - o) / d)) : 1 - eIn(clamp((t - c) / .3));
const rvState = S => S.rv || (S.rv = {});

// ---------- tenth level from scratch (2026-12-20): whole scenes, power surge + tally of the climb, ~3 s ----------
// Level 29 -> 30; the sheet shows the totals since level 21 (yellow numbers grinding up from 0, growth bars).
const TN = { lv0: 29, lv1: 30, from: 21, tot: [18, 9, 21, 27, 19], hp: [1420, 1960], mp: [1100, 1490] };
const TN_ROWS = [['Health', TN.hp[1] - TN.hp[0], '#9ff0a8'], ['Mana', TN.mp[1] - TN.mp[0], '#a9c8ff'], ...STATS.slice(0, 5).map(([n], i) => [n, TN.tot[i], '#e2dac6'])];
const YEL = '#ffd36a', YELW = '255,211,106';

// ====================== R. Ricochet (the user's concept, built faithfully) ======================
// A bolt shoots out of the level number and ricochets off the screen's edges with real reflections (angle in = angle
// out; the start angle is solved so the path after five bounces runs into the frame's name). Each bounce it speeds up
// x1.35 until it is blindingly fast; the fast segments leave after-image lines that hold on the screen, then it slams
// into the nameplate: the frame is knocked along the hit, three shockwaves echo out, and the ten levels' totals fly
// out of the impact into the sheet, where they grind up from 0.
const OPT_R = (() => {
  const S0 = [PF.lvx - 6, PF.lvy - 4], TG = [PF.bx + 16, PF.hy - 12], W = [6, 6, VW - 6, VH - 6], NB = 5, V0 = 1600, VK = 1.35, L0 = .2;
  function trace(a) { let x = S0[0], y = S0[1], dx = Math.cos(a), dy = Math.sin(a); const pts = [[x, y]];
    for (let b = 0; b <= NB; b++) { const tx = dx > 0 ? (W[2] - x) / dx : dx < 0 ? (W[0] - x) / dx : 1e9, ty = dy > 0 ? (W[3] - y) / dy : dy < 0 ? (W[1] - y) / dy : 1e9, tt = Math.min(tx, ty);
      if (b === NB) { const px = TG[0] - x, py = TG[1] - y, along = px * dx + py * dy, off = Math.abs(px * dy - py * dx); return along > 0 && along < tt ? { pts: [...pts, TG], off } : null; }
      x += dx * tt; y += dy * tt; pts.push([x, y]); if (tt === tx) dx = -dx; else dy = -dy; } }
  let best = null; for (let a = -1.45; a < 1.45; a += .00025) { const r = trace(a); if (!r || r.off > 2) continue; let len = 0; for (let i = 1; i < r.pts.length; i++) len += Math.hypot(r.pts[i][0] - r.pts[i - 1][0], r.pts[i][1] - r.pts[i - 1][1]);
    const sc = r.off + Math.abs(len - 4300) * .01; if (!best || sc < best.sc) best = { ...r, len, sc }; }
  const P = best.pts, SEG = [], tl = [L0]; for (let i = 0; i < P.length - 1; i++) { const L = Math.hypot(P[i + 1][0] - P[i][0], P[i + 1][1] - P[i][1]), v = V0 * Math.pow(VK, i); SEG.push({ a: P[i], b: P[i + 1], L, v, t0: tl[i], t1: tl[i] + L / v }); tl.push(tl[i] + L / v); }
  const TS = tl[tl.length - 1], LEN = TS + 3.2, inDir = (() => { const s = SEG[SEG.length - 1]; return [(s.b[0] - s.a[0]) / s.L, (s.b[1] - s.a[1]) / s.L]; })();
  // the sheet (its own design: a header, rows with growth bars, yellow totals)
  const SX = 96, SWD = 208, ST = 97, RY = r => [131, 148, 168, 185, 202, 219, 236][r], TALY = 258, HFULL = 172, VX = SX + SWD - 14;
  const CH = TN_ROWS.map((_, r) => ({ r, a: [-.5, -.35, -.2, -.05, .1, .25, .4][r], arr: TS + .55 + r * .05 })).concat([{ r: 7, a: .55, arr: TS + .95 }]);
  const tgtOf = r => r < 7 ? [VX - 16, RY(r) - 5] : [SX + SWD / 2, TALY - 5];
  function chipPos(c, t) { const tau = t - TS; if (tau < 0) return null; const sp = 1000, k = 5.5, a = c.a, p1 = Math.min(tau, .22), ox = TG[0] + Math.cos(a) * sp * (1 - Math.exp(-k * p1)) / k, oy = TG[1] + Math.sin(a) * sp * (1 - Math.exp(-k * p1)) / k;
    if (tau <= .22) return [ox, oy, 0]; const u = clamp((t - TS - .22) / (c.arr - TS - .22)), e = eIn(u), [tx, ty] = tgtOf(c.r); return [lerp(ox, tx, e), lerp(oy, ty, e), u]; }
  const label = r => r < 7 ? '+' + TN_ROWS[r][1] : '+1';
  function pathBack(i, d, D) { // points from the head back along the path over distance D
    const out = []; let seg = i, rem = D, x = SEG[i].a[0] + (SEG[i].b[0] - SEG[i].a[0]) * d / SEG[i].L, y = SEG[i].a[1] + (SEG[i].b[1] - SEG[i].a[1]) * d / SEG[i].L, back = d; out.push([x, y]);
    while (rem > 0 && seg >= 0) { const s = SEG[seg], step = Math.min(rem, back); x -= (s.b[0] - s.a[0]) / s.L * step; y -= (s.b[1] - s.a[1]) / s.L * step; out.push([x, y]); rem -= step; seg--; if (seg >= 0) back = SEG[seg].L; } return out; }
  return { name: 'R. Ricochet', length: LEN,
    get view() { const t = S ? S.lt : 0, u = eInOut(clamp((t - TS - .05) / .45)), a = [0, 0, VW, VH], b = [0, 0, 620, 300]; return a.map((v, i) => lerp(v, b[i], u)); },
    desc: `<b>R. Ricochet</b> (your concept). The level number fires a bolt (the level turns 30 as it leaves). It ricochets off the edges of the screen with real reflections, five bounces, and the start angle is solved so the last one leads straight into the frame. Every bounce it speeds up 1.35x (from 1,600 px/s), the head growing and turning white, a ping climbing per bounce. From the third bounce it is so fast it leaves after-image lines that hold on the screen. At ${TS.toFixed(2)} s it slams into the nameplate: a heavy hit, the frame knocked along the bolt’s direction, the after-images snuffed, and three shockwaves echoing out (each a thud, quieter). The ten levels’ totals fly out of the impact (they burst out, then home into the sheet) and grind up from 0 in yellow with growth bars: health, mana, the five stats since level 21, and the talent point last. The view follows from the whole screen to the frame after the slam (in game there is no camera: the bounces cross the whole screen).`,
    draw(S) { const t = S.lt, sl = t >= TS ? t - TS : -1, si = SEG.findIndex(s => t < s.t1);
      at('R.c', 0, () => ps('R.charge')); at('R.f', L0, () => { flashAt(S0[0], S0[1], 40, 1); ps('R.fire'); });
      SEG.forEach((s, i) => { if (i === 0) return; at('R.b' + i, s.t0, () => { const d = [(s.b[0] - s.a[0]) / s.L, (s.b[1] - s.a[1]) / s.L]; flashAt(s.a[0], s.a[1], 44 + 10 * i, 1); flashAt(s.a[0], s.a[1], 18 + 4 * i, 1, CW); sparkBurst(s.a[0], s.a[1], 6 + 2 * i, { dir: Math.atan2(d[1], d[0]), spread: .7, sp: 300 + 70 * i, g: 300, maxL: 40 }); ps('R.bounce', i); }); });
      at('R.s', TS, () => { flashAt(TG[0], TG[1], 150, 1); flashAt(TG[0], TG[1], 60, 1, CW); sparkBurst(TG[0], TG[1], 17, { sp: 560, g: 260, s: 3, maxL: 46 }); ps('R.slam');
        [0, .16, .32].forEach((d, k) => { for (let q = 0; q < 14 - 4 * k; q++) { const a = q / (14 - 4 * k) * 6.283 + rnd(-.1, .1); lp({ x: TG[0], y: TG[1], vx: Math.cos(a) * 760 * (1 - .2 * k), vy: Math.sin(a) * 760 * (1 - .2 * k), drag: 4.2, life: .55, s: 2.2 - .4 * k, delay: d }); } }); });
      CH.forEach((c, n) => at('R.a' + n, c.arr, () => { const [x, y] = tgtOf(c.r); flashAt(x, y, c.r === 7 ? 60 : 26, .9); ps(c.r === 7 ? 'R.tal' : 'R.land', c.r); }));
      [0, .16, .32].forEach((d, k) => { if (k) at('R.e' + k, TS + d, () => ps('R.echo', k)); });
      const kb = sl >= 0 ? 12 * Math.exp(-sl * 8) * Math.cos(sl * 22) : 0, sh = sl >= 0 ? 4 * Math.exp(-sl * 6) : 0, jx = inDir[0] * kb + sh * Math.sin(sl * 57), jy = inDir[1] * kb + sh * Math.cos(sl * 43);
      const arr = r => { const c = CH.find(q => q.r === r); return t >= c.arr ? t - c.arr : -1; }, hpA = arr(0), mpA = arr(1), hp = hpA >= 0 ? cntV(TN.hp[0], TN.hp[1], CH[0].arr, t, .4) : TN.hp[0], mp = mpA >= 0 ? cntV(TN.mp[0], TN.mp[1], CH[1].arr, t, .4) : TN.mp[0];
      playerFrame({ jx, jy, lv: t >= L0 ? TN.lv1 : TN.lv0, lvScale: t >= L0 ? 1 + .9 * Math.exp(-(t - L0) * 7) * Math.cos((t - L0) * 16) : 1 + .25 * clamp(t / L0), lvCol: t >= 0 && t < L0 + .3 ? '#fff6d0' : '#ffd100', hp, hpMax: hp, mp, mpMax: mp, hpLabel: '', mpLabel: '',
        inner() { barFlash(PF.hy, PF.hh, Math.max(hpA >= 0 ? Math.exp(-hpA * 4) : 0, sl >= 0 ? Math.exp(-sl * 5) : 0)); barFlash(PF.my, PF.mh, Math.max(mpA >= 0 ? Math.exp(-mpA * 4) : 0, sl >= 0 ? Math.exp(-sl * 5) : 0)); barLabels(hp, mp);
          if (t >= 0 && t < L0 + .2) addGlow(() => lglow(S0[0], S0[1], 30, CB, .7 * clamp(t / L0) * (1 - clamp((t - L0) / .2)))); } });
      // the sheet
      const ok = openK(t, TS + .1, LEN - 1, .22), tal = arr(7), H = (HFULL - 22 + 22 * (tal >= 0 ? eOut(clamp(tal / .18)) : 0)) * ok;
      if (ok > 0) { ctx.save(); ctx.translate(jx * .4, jy * .4); panel(SX, ST - 4, SWD, H + 4, 1, 8); ctx.beginPath(); ctx.rect(SX, ST, SWD, H); ctx.clip();
        txt(`Levels ${TN.from}–${TN.lv1}`, SX + 12, 113, `700 10px ${F}`, YEL, 'left', 1, '1px'); ctx.fillStyle = `rgba(${YELW},.25)`; ctx.fillRect(SX + 10, 118, SWD - 20, 1);
        TN_ROWS.forEach(([nm, n, col], r) => { const a = arr(r), y = RY(r), v = a >= 0 ? cntV(0, n, CH.find(q => q.r === r).arr, t, .45) : 0, mx = r < 2 ? n : 27;
          txt(nm, SX + 12, y, `600 11px ${F}`, col, 'left', a >= 0 ? 1 : .45); scaledTxt(a >= 0 ? '+' + fmt(v) : '', VX, y, 13, YEL, punch(a, .5), 'right');
          ctx.fillStyle = 'rgba(255,255,255,.07)'; ctx.fillRect(SX + 78, y - 6, 74, 3); if (a >= 0) { const f = v / mx * (r < 2 ? 1 : 1); ctx.fillStyle = `rgba(${YELW},.85)`; ctx.fillRect(SX + 78, y - 6, 74 * f, 3); addGlow(() => lglow(SX + 78 + 74 * f, y - 4.5, 7, CB, .6 * (1 - clamp(a / .6)))); }
          if (r === 1) { ctx.fillStyle = `rgba(${YELW},.18)`; ctx.fillRect(SX + 10, 155, SWD - 20, 1); } });
        if (tal >= 0) { const u = eOut(clamp(tal / .2)); ctx.fillStyle = `rgba(${YELW},.3)`; ctx.fillRect(SX + 10, 244, SWD - 20, 1); scaledTxt('+1 Talent point', SX + SWD / 2, TALY, 13, YEL, punch(tal, .6), 'center', 800, u); addGlow(() => lglow(SX + SWD / 2, TALY - 5, 64, CB, .5 * Math.exp(-tal * 2) + .1)); }
        ctx.restore(); }
      addGlow(() => {
        // after-images: the fast segments hold as lines of light until the slam snuffs them
        SEG.forEach((s, i) => { if (i < 2 || t < s.t0) return; const end = Math.min(t, s.t1), u = (end - s.t0) / (s.t1 - s.t0), hold = t < TS ? .55 + .1 * i : .9 * Math.exp(-(t - TS) * 9); if (hold < .02) return;
          const x1 = s.a[0] + (s.b[0] - s.a[0]) * u, y1 = s.a[1] + (s.b[1] - s.a[1]) * u; lstreak(s.a[0], s.a[1], x1, y1, 4 + i, hold * .8); lstreak(x1, y1, s.a[0], s.a[1], 4 + i, hold * .5); });
        // the bolt
        if (t >= L0 && t < TS && si >= 0) { const s = SEG[si], d = (t - s.t0) * s.v, D = Math.min(40 + s.v * .06, 420), pts = pathBack(si, d, D), sz = 4.5 + 1.6 * si;
          for (let j = pts.length - 1; j > 0; j--) lstreak(pts[j][0], pts[j][1], pts[j - 1][0], pts[j - 1][1], sz * 2.2, .95, si >= 3 ? CL : CB);
          const [hx, hy] = pts[0]; lglow(hx, hy, 22 + 12 * si, si >= 3 ? CL : CB, .55); lglow(hx, hy, 7 + 2 * si, CW, .9); lspark(hx, hy, sz, 1); }
        // the echoing shockwaves: soft thick bands of light, each smaller and later
        if (sl >= 0) [0, .16, .32].forEach((d, k) => { const age = sl - d; if (age < 0 || age > .7) return; const u = age / .7, r = 26 + (300 - 60 * k) * eOut(u), w = Math.max(4, 46 * (1 - u * .5)), a = Math.pow(1 - u, 1.6) * (1 - .3 * k);
          const g = ctx.createRadialGradient(TG[0], TG[1], Math.max(.5, r - w), TG[0], TG[1], r + w); g.addColorStop(0, "rgba(255,190,80,0)"); g.addColorStop(.62, `rgba(255,214,130,${.32 * a})`); g.addColorStop(.72, `rgba(255,240,200,${.38 * a})`); g.addColorStop(1, "rgba(255,190,80,0)"); ctx.fillStyle = g; ctx.beginPath(); ctx.arc(TG[0], TG[1], r + w, 0, 7); ctx.fill(); });
        // the totals flying out of the impact
        CH.forEach(c => { const p = chipPos(c, t); if (!p || t >= c.arr || p[0] < PF.x + PF.w + 4 && p[2] === 0) return; lglow(p[0], p[1] - 4, 22, CB, .55); });
      });
      CH.forEach(c => { const p = chipPos(c, t); if (!p || t >= c.arr || p[0] < PF.x + PF.w + 4 && p[2] === 0) return; const [x, y] = p; txt(label(c.r), x, y, `800 ${c.r === 7 ? 15 : 13}px ${F}`, '#fff3c8', 'center'); }); } };
})();

const TNS = {
  'R.charge': [() => { tone(262, .2, .06, 'triangle', 0, 1.5); tone(131, .2, .08, 'sine', 0, 1.5); }, .03],
  'R.fire': [() => { tone(784, .09, .08, 'triangle'); tone(130, .12, .3); noise(.03, .2, 1200, 1.5); }, .08],
  'R.bounce': [(i = 1) => { tone(SC5[Math.min(7, i + 1)], .16, .1, 'triangle'); tone(72, .07, .22); noise(.02, .14, 1400, 1.4); }, .07],
  'R.slam': [() => { tone(40, .75, .8); tone(80, .35, .4, 'triangle'); noise(.1, .4, 380, 1); [392, 523, 659].forEach((f, i) => tone(f, .9, .07, 'triangle', .01 + i * .03)); }, .18],
  'R.echo': [(k = 1) => { tone(50, .4, .5); noise(.05, .2, 320, 1); }, .09],
  'R.land': [(r = 0) => { tone(SC5[r % 8], .2, .08, 'triangle'); tone(98, .06, .1); }, .045],
  'R.tal': [() => { [392, 494, 587, 784].forEach((f, k) => tone(f, .7, .07, 'triangle', k * .03)); tone(98, .25, .2); }, .09],
};

// ====================== G. Barrage of the climb ======================
// The XP bar is cut into ten segments, one per level 21..30. Each fires a heavy tracer (straight: a slug this fast
// doesn't arc) up at the sheet, slow then frantic (each gap x0.74), every slug heavier than the last. Each hit adds
// that level's gains to the running totals: every row's growth bar is built from ten pieces, one per shot, and the sheet
// is knocked by the momentum. The tenth, heaviest slug hits the level number itself: 29 -> 30, the frame recoils, a
// shine runs down the finished bars and the talent point drops in.
const OPT_G = (() => {
  const XB = { x: 260, y: VH - 44, w: 760, h: 11 }, LEN = 5.4, SX = 96, SWD = 222, ST = 97, VX = SX + SWD - 12, BX = SX + 72, BW = 100, RY = r => [131, 148, 168, 185, 202, 219, 236][r], TALY = 258;
  const lvG = (tot, k) => Math.floor((k + 1) * tot / 10) - Math.floor(k * tot / 10), TOT = TN_ROWS.map(r => r[1]), MX = r => r < 2 ? TOT[r] : 27;
  const FIRE = [.15]; for (let k = 1; k < 10; k++) FIRE.push(FIRE[k - 1] + (k === 9 ? .24 : .32 * Math.pow(.74, k - 1)));
  const SH = FIRE.map((f, k) => { const x0 = XB.x + XB.w * (k + .5) / 10, y0 = XB.y, big = k === 9, tx = big ? PF.lvx - 6 : SX + SWD, ty = big ? PF.lvy - 5 : RY([6, 3, 5, 1, 4, 2, 6, 0, 3][k % 9]) - 4, L = Math.hypot(tx - x0, ty - y0), v = big ? 2600 : 2200;
    return { k, f, x0, y0, tx, ty, L, dx: (tx - x0) / L, dy: (ty - y0) / L, T: L / v, hit: f + L / v, big }; });
  const LVH = SH[9].hit, done = (t, k) => t >= SH[k].hit;
  return { name: 'G. Barrage of the climb', length: LEN,
    get view() { const t = S ? S.lt : 0, u = eInOut(clamp((t - .25) / .45)), a = [0, 0, VW, VH], b = [0, 0, 700, 394]; return a.map((v, i) => lerp(v, b[i], u)); },
    desc: `<b>G. Barrage of the climb</b>. The XP bar is cut into ten segments, one per level from 21 to 30, and each fires a heavy tracer up at the sheet under the frame: slow at first, then frantic (each gap 0.74 of the last), every slug heavier and louder than the one before. A muzzle flash marks each shot on the bar. Each hit adds that level’s gains to the running totals: the rows’ growth bars are built from ten pieces, one per shot, the yellow totals grind up, and the sheet is knocked by each impact. The tenth and heaviest slug hits the level number itself at ${LVH.toFixed(2)} s: 29 → 30, the frame recoils, a shine runs down the finished bars and the talent point drops in. The view starts on the whole screen and moves in on the frame (in game there is no camera).`,
    draw(S) { const t = S.lt, nd = SH.filter(s => t >= s.hit).length, lh = t >= LVH ? t - LVH : -1;
      SH.forEach((s, k) => { at('G.f' + k, s.f, () => { flashAt(s.x0, s.y0, 34 + 4 * k, 1); flashAt(s.x0, s.y0, 14, 1, CW); sparkBurst(s.x0, s.y0 + 4, 4, { dir: Math.PI / 2, spread: .8, sp: 160, g: 400 }); ps('G.shot', k); });
        at('G.h' + k, s.hit, () => { if (s.big) { flashAt(s.tx, s.ty, 74, .8, CB, .18); flashAt(s.tx, s.ty, 26, .9, CW, .15); sparkBurst(s.tx + 10, s.ty - 6, 22, { dir: -.6, spread: 1.3, sp: 480, g: 300, s: 3, maxL: 40 }); ps('G.big'); }
          else { flashAt(s.tx, s.ty, 30 + 3 * k, 1); sparkBurst(s.tx, s.ty, 5 + k, { dir: Math.atan2(-s.dy, -s.dx) + .3, spread: .9, sp: 220 + 30 * k, g: 420 }); ps('G.hit', k); } }); });
      at('G.t', LVH + .3, () => { flashAt(SX + SWD / 2, TALY - 5, 56, .8); ps('G.tal'); });
      // momentum: each hit knocks the sheet along the slug; the last knocks the frame
      let kx = 0, ky = 0; SH.forEach(s => { if (s.big) return; const a = t - s.hit; if (a < 0) return; const j = (1.6 + .35 * s.k) * Math.exp(-a * 14) * Math.cos(a * 30); kx += s.dx * j; ky += s.dy * j; });
      const fk = lh >= 0 ? 9 * Math.exp(-lh * 8) * Math.cos(lh * 22) : 0, fx = SH[9].dx * fk, fy = SH[9].dy * fk;
      const hp = TN.hp[0] + TOT[0] * nd / 10 | 0, mp = TN.mp[0] + TOT[1] * nd / 10 | 0;
      playerFrame({ jx: fx, jy: fy, lv: lh >= 0 ? TN.lv1 : TN.lv0, lvScale: lh >= 0 ? 1 + 1.2 * Math.exp(-lh * 6) * Math.cos(lh * 14) : 1, lvCol: lh >= 0 && lh < .4 ? '#fff6d0' : '#ffd100', hp, hpMax: hp, mp, mpMax: mp, hpLabel: '', mpLabel: '',
        inner() { barFlash(PF.hy, PF.hh, lh >= 0 ? Math.exp(-lh * 4) : 0); barFlash(PF.my, PF.mh, lh >= 0 ? Math.exp(-lh * 4) : 0); barLabels(hp, mp); if (lh >= 0) addGlow(() => lglow(PF.lvx - 6, PF.lvy - 5, 44, CB, .5 * Math.exp(-lh * 2) + .1)); } });
      // the sheet: ten pieces per row, one per shot
      const ok = openK(t, SH[0].hit - .02, LEN - 1, .14), tal = t >= LVH + .3 ? t - LVH - .3 : -1, H = (150 + 22 * (tal >= 0 ? eOut(clamp(tal / .18)) : 0)) * ok;
      if (ok > 0) { ctx.save(); ctx.translate(kx + fx * .5, ky + fy * .5); panel(SX, ST - 4, SWD, H + 4, 1, 8); ctx.beginPath(); ctx.rect(SX, ST, SWD, H); ctx.clip();
        txt(`Levels ${TN.from}–${TN.lv1}`, SX + 12, 113, `700 10px ${F}`, YEL, 'left', 1, '1px'); for (let k = 0; k < 10; k++) { const lit = t >= SH[k].hit; addGlow(() => lglow(BX + 5 + k * 10, 109, 4, CB, lit ? .9 : .12)); }
        ctx.fillStyle = `rgba(${YELW},.25)`; ctx.fillRect(SX + 10, 118, SWD - 20, 1);
        TN_ROWS.forEach(([nm, n, col], r) => { const y = RY(r); let sum = 0, x = BX; txt(nm, SX + 12, y, `600 11px ${F}`, col, 'left', nd ? 1 : .5);
          ctx.fillStyle = 'rgba(255,255,255,.06)'; ctx.fillRect(BX, y - 7, BW, 4);
          for (let k = 0; k < 10; k++) { const g = lvG(n, k), w = g / MX(r) * BW, a = t - SH[k].hit; if (a >= 0) { const grow = eOut(clamp(a / .1)); ctx.fillStyle = `rgba(${YELW},${.6 + .3 * (k % 2)})`; ctx.fillRect(x, y - 7, Math.max(0, w * grow - .6), 4); if (a < .3) addGlow(() => lglow(x + w, y - 5, 9, CB, .8 * (1 - a / .3))); sum += g; } x += w; }
          if (lh >= 0) { const sx = BX + (lh - r * .05) * 500; if (sx > BX && sx < BX + BW + 20) addGlow(() => lstreak(sx - 16, y - 5, sx, y - 5, 4, .9)); }
          const last = SH.reduce((m, s) => t >= s.hit ? s.hit : m, -9); scaledTxt(sum ? '+' + fmt(sum) : '', VX, y, 13, YEL, punch(t - last, .3, 14), 'right');
          if (r === 1) { ctx.fillStyle = `rgba(${YELW},.18)`; ctx.fillRect(SX + 10, 155, SWD - 20, 1); } });
        if (tal >= 0) { const u = eOut(clamp(tal / .2)); ctx.fillStyle = `rgba(${YELW},.3)`; ctx.fillRect(SX + 10, 244, SWD - 20, 1); scaledTxt('+1 Talent point', SX + SWD / 2, TALY + 12 * (1 - u), 13, YEL, 1, 'center', 800, u); addGlow(() => lglow(SX + SWD / 2, TALY - 5, 64, CB, .5 * Math.exp(-tal * 2) + .1)); }
        ctx.restore(); }
      // the tracers
      addGlow(() => SH.forEach(s => { const tau = t - s.f; if (tau < 0 || tau > s.T) return; const d = s.L * tau / s.T, x = s.x0 + s.dx * d, y = s.y0 + s.dy * d, sz = 2.8 + .45 * s.k + (s.big ? 2 : 0), tail = Math.min(d, 90 + 14 * s.k);
        lstreak(x - s.dx * tail, y - s.dy * tail, x, y, sz * 2.2, 1, s.k > 6 ? CL : CB); lglow(x, y, 10 + 2.5 * s.k, CB, .5); lspark(x, y, sz, 1); })); } };
})();

Object.assign(TNS, {
  'G.shot': [(k = 0) => { tone(110 - 4 * k, .1, .35); noise(.035, .25 + .02 * k, 900, 1.2); tone(330, .06, .05, 'triangle'); }, .07],
  'G.hit': [(k = 0) => { tone(62 - 1.5 * k, .22 + .02 * k, .5); noise(.04, .2, 480, 1.1); tone(SC5[k % 8], .25, .07, 'triangle', .005); }, .1],
  'G.big': [() => { tone(42, .8, .8); tone(84, .4, .4, 'triangle'); noise(.12, .4, 360, 1); [392, 523, 659, 784].forEach((f, i) => tone(f, .9, .07, 'triangle', .02 + i * .03)); }, .18],
  'G.tal': [() => { [392, 494, 587].forEach((f, k) => tone(f, .6, .08, 'triangle', k * .03)); tone(98, .2, .2); }, .08],
});

// shared data helper (numbers only): level k's share of a ten-level total
const lvShare = (tot, k) => Math.floor((k + 1) * tot / 10) - Math.floor(k * tot / 10);
const sumTo = (tot, n) => Math.floor(n * tot / 10);

// ====================== K. Gold column ======================
// The ten levels stack up under the frame as ten slabs of light. Each is released from the frame's bottom edge and
// falls under gravity (g 5000 px/s^2) onto the stack; the stack grows, so each fall is shorter and quicker (the speed-up
// is the physics). Each landing squashes the slab, jolts the stack, adds that level's gains to the totals beside it. The
// tenth fills the last gap: the column locks into the frame (29 -> 30), a shine runs down it and its light blows into
// the totals while the slabs sink away.
const OPT_K = (() => {
  const LEN = 5.4, CX = 100, CWD = 54, FB = PF.y + PF.h - 4, HL = 18, B = FB + HL * 10, G = 5000, REL = [], LAND = [];
  let r = .15; for (let k = 0; k < 9; k++) { const h = (B - HL * (k + 1)) - FB; REL.push(r); const tf = Math.sqrt(2 * h / G); LAND.push(r + tf); r += tf + .02; }
  const LOCK = LAND[8] + .14, BURST = LOCK + .22, TX = 162, TW = 140, RY = r => 126 + r * 19, TALY = RY(7) + 2, VX = TX + TW - 10;
  const top = (k, t) => { if (k === 9) return t >= LOCK ? FB : null; if (t < REL[k]) return null; const rest = B - HL * (k + 1); if (t >= LAND[k]) return rest; const tau = t - REL[k]; return FB + .5 * G * tau * tau; };
  const landedAt = k => k === 9 ? LOCK : LAND[k], nLand = t => [...LAND, LOCK].filter(l => t >= l).length;
  function slab(x, y, w, h, a, lbl) { if (a <= .01) return; addGlow(() => { const g = ctx.createLinearGradient(0, y, 0, y + h); g.addColorStop(0, `rgba(255,236,180,${.5 * a})`); g.addColorStop(.45, `rgba(255,190,80,${.26 * a})`); g.addColorStop(1, `rgba(190,110,30,${.12 * a})`); ctx.fillStyle = g; ctx.beginPath(); ctx.roundRect(x, y, w, Math.max(1, h), 3); ctx.fill();
      ctx.fillStyle = `rgba(255,255,255,${.75 * a})`; ctx.fillRect(x + 3, y + 1, w - 6, 1.3); lglow(x + w / 2, y + h / 2, w * .8, CB, .32 * a); }); txt(lbl, x + w / 2, y + h / 2 + 4.5, `800 12px ${F}`, `rgba(255,246,220,${a})`, "center"); }
  return { name: 'K. Gold column', length: LEN, view: [0, 0, 600, 300],
    desc: `<b>K. Gold column</b>. The ten levels stack up under the frame as ten slabs of light, each marked with its level (21 to 30). Each is released from the frame’s bottom edge and falls under gravity onto the stack; the stack grows, so every fall is shorter and quicker (the speed-up is the physics, not a timer). Each landing squashes the slab, jolts the stack with a thud that gets heavier, and adds that level’s gains to the totals beside the column (yellow, grinding up). The tenth slab fills the last gap at ${LOCK.toFixed(2)} s: the column locks into the frame with the biggest hit (29 → 30, the frame pushed up), a shine runs down the column, and its light blows across into the totals while the slabs sink away; the talent point lands last.`,
    draw(S) { const t = S.lt, nl = nLand(t), lk = t >= LOCK ? t - LOCK : -1, bu = t >= BURST ? t - BURST : -1;
      LAND.forEach((l, k) => { at('K.r' + k, REL[k], () => { flashAt(CX + CWD / 2, FB, 22, .7); ps('K.rel', k); }); at('K.l' + k, l, () => { const y = B - HL * k; flashAt(CX + CWD / 2, y, 34 + 2 * k, .9); sparkBurst(CX - 2, y - 2, 3 + (k >> 1), { dir: Math.PI, spread: .4, sp: 160 + 15 * k, g: 600 }); sparkBurst(CX + CWD + 2, y - 2, 3 + (k >> 1), { dir: 0, spread: .4, sp: 160 + 15 * k, g: 600 }); ps('K.land', k); }); });
      at('K.k', LOCK, () => { flashAt(CX + CWD / 2, FB, 110, 1); flashAt(CX + CWD / 2, FB, 40, 1, CW); sparkBurst(CX + CWD / 2, FB, 26, { sp: 420, g: 400, s: 2.8 }); ps('K.lock'); });
      at('K.b', BURST, () => { for (let k = 0; k < 10; k++) for (let q = 0; q < 3; q++) { const r = (k + q * 3) % 7, sx = CX + CWD / 2 + rnd(-18, 18), sy = B - HL * (k + .5), tx = VX - 12, ty = RY(r) - 5;
          lp({ x: sx, y: sy, vx: rnd(60, 220), vy: rnd(-120, 120), drag: 2, life: 1.2, s: 2.2, delay: k * .015, upd: (p, dt) => { const a = p.age; if (a > .12) { const dx = tx - p.x, dy = ty - p.y, d = Math.hypot(dx, dy), v = 300 + 1600 * eIn(clamp((a - .12) / .35)); p.vx = dx / d * v; p.vy = dy / d * v; if (d < 8) p.age = p.life; } } }); } ps('K.burst'); });
      at('K.t', BURST + .45, () => { flashAt(TX + TW / 2, TALY - 5, 50, .8); ps('K.tal'); });
      const fj = lk >= 0 ? -6 * Math.exp(-lk * 9) * Math.cos(lk * 24) : 0, hp = TN.hp[0] + sumTo(TN_ROWS[0][1], nl), mp = TN.mp[0] + sumTo(TN_ROWS[1][1], nl);
      playerFrame({ jy: fj, lv: lk >= 0 ? TN.lv1 : TN.lv0, lvScale: lk >= 0 ? 1 + 1 * Math.exp(-lk * 6) * Math.cos(lk * 14) : 1, lvCol: lk >= 0 && lk < .4 ? '#fff6d0' : '#ffd100', hp, hpMax: hp, mp, mpMax: mp, hpLabel: '', mpLabel: '',
        inner() { barFlash(PF.hy, PF.hh, lk >= 0 ? Math.exp(-lk * 4) : 0); barFlash(PF.my, PF.mh, lk >= 0 ? Math.exp(-lk * 4) : 0); barLabels(hp, mp); } });
      // the totals beside the column
      const ok = openK(t, .1, LEN - 1, .22), tal = t >= BURST + .45 ? t - BURST - .45 : -1, H = (RY(6) + 12 - 97 + (tal >= 0 ? 26 * eOut(clamp(tal / .18)) : 0)) * ok;
      if (ok > 0) { panel(TX, 97, TW, H, 1, 8); ctx.save(); ctx.beginPath(); ctx.rect(TX, 97, TW, H); ctx.clip(); txt(`Levels ${TN.from}–${TN.lv1}`, TX + 10, 110, `700 9px ${F}`, YEL, 'left', 1, '1px');
        TN_ROWS.forEach(([nm, n, col], r) => { const y = RY(r), last = nl ? landedAt(nl - 1) : 0, prev = sumTo(n, Math.max(0, nl - 1)), v = nl ? cntV(prev, sumTo(n, nl), last, t, .12) : 0, glowB = bu >= 0 ? Math.exp(-Math.max(0, bu - .25 - r * .03) * 4) * (bu > .2 + r * .03 ? 1 : 0) : 0;
          txt(nm, TX + 10, y, `600 10px ${F}`, col, 'left', nl ? 1 : .5); scaledTxt(nl ? '+' + fmt(v) : '', VX, y, 12, YEL, 1 + .35 * glowB, 'right'); if (glowB > .02) addGlow(() => lglow(VX - 12, y - 4, 18, CB, .6 * glowB)); });
        if (tal >= 0) { const u = eOut(clamp(tal / .2)); scaledTxt('+1 Talent point', TX + TW / 2, TALY, 12, YEL, 1, 'center', 800, u); addGlow(() => lglow(TX + TW / 2, TALY - 5, 50, CB, .5 * Math.exp(-tal * 2) + .1)); }
        ctx.restore(); }
      // the column
      const sink = bu >= 0 ? eIn(clamp(bu / .5)) : 0, fade = 1 - clamp((bu - .1) / .45);
      for (let k = 0; k < 10; k++) { const y0 = top(k, t); if (y0 === null) continue; const a = t - landedAt(k), sq = a >= 0 ? 1 - .3 * Math.exp(-a * 14) * Math.cos(a * 26) : 1;
        let jl = 0; for (let j = k + 1; j < 10; j++) { const aj = t - landedAt(j); if (aj >= 0) jl += jolt(aj, 1.2 + .2 * j, 14, 30); } const bot = y0 + HL + jl + sink * 30, h = (HL - 2) * sq;
        slab(CX, bot - h - 1, CWD, h, (bu >= 0 ? fade : 1) * (k === 9 && lk >= 0 ? clamp(lk / .05) : 1), String(TN.from + k)); }
      if (lk >= 0 && lk < .3) addGlow(() => { const y = FB + (B - FB) * (lk / .22); if (lk < .22) { const g = ctx.createLinearGradient(0, y - 24, 0, y); g.addColorStop(0, 'rgba(255,255,255,0)'); g.addColorStop(1, 'rgba(255,255,255,.8)'); ctx.fillStyle = g; ctx.fillRect(CX, y - 24, CWD, 24); } }); } };
})();

// ====================== U. Surge current ======================
// The XP bar pours its light upward as a continuous current of particles (each homing on the frame, the stream
// thickening from 40 to 560 a second and speeding up). Inside the frame the light level rises like a vessel filling
// (straight surface, bottom to top). When it is full the frame slams the ten-level totals out to its right: the sheet
// shoots out of the frame's edge and stops hard; the totals grind up; 29 -> 30.
const OPT_U = (() => {
  const XB = { x: 260, y: VH - 44, w: 760, h: 11 }, LEN = 5.4, TGT = [PF.x + PF.w - 20, PF.hy + 14], OV = 1.6, SX = PF.x + PF.w + 10, SWD = 214, ST = 30, RY = r => [64, 81, 101, 118, 135, 152, 169][r], TALY = 192, VX = SX + SWD - 12;
  const lev = t => clamp((t - .35) / (OV - .35)) ** 1.15, rate = t => 30 + 200 * eIn(clamp((t - .15) / (OV - .15))), vmax = t => 520 + 1000 * clamp((t - .15) / (OV - .15));
  return { name: 'U. Surge current', length: LEN,
    get view() { const t = S ? S.lt : 0, u = eInOut(clamp((t - .35) / .6)), a = [0, 0, VW, VH], b = [0, 0, 600, 300]; return a.map((v, i) => lerp(v, b[i], u)); },
    desc: `<b>U. Surge current</b>. The XP bar pours its light upward as a continuous current: hundreds of particles a second, each homing on the frame, the stream thickening and speeding up (40 to 560 a second). Inside the frame the light rises like a vessel filling, a straight bright surface climbing from the bottom; health and mana count up with it. When it is full (${OV.toFixed(2)} s) the frame slams: the level turns 30, the light empties out, and the sheet of the ten levels’ totals shoots out of the frame’s right edge and stops hard with a jolt; its yellow totals grind up, the talent point last. The view starts on the whole screen and moves in (in game there is no camera: the current crosses the screen).`,
    draw(S) { const t = S.lt, st = rvState(S), ov = t >= OV ? t - OV : -1;
      if (t >= .15 && t < OV && S.dt > 0) { st.acc = (st.acc || 0) + rate(t) * S.dt; const vm = vmax(t);
        while (st.acc >= 1) { st.acc--; const x = XB.x + rnd(0, XB.w), ox = rnd(-14, 14), oy = rnd(-8, 8);
          lp({ x, y: XB.y + rnd(0, XB.h), vx: rnd(-80, 80), vy: rnd(-300, -160), life: 3, s: rnd(1.6, 2.6), maxL: 12, upd: (p, dt) => { const dx = TGT[0] + ox - p.x, dy = TGT[1] + oy - p.y, d = Math.hypot(dx, dy), k = Math.min(1, 3.2 * dt); p.vx += (dx / d * vm - p.vx) * k; p.vy += (dy / d * vm - p.vy) * k; if (d < 10) p.age = p.life; } }); } }
      at('U.f', .15, () => ps('U.flow')); at('U.o', OV, () => { LP.forEach(p => { if (p.upd) { p.upd = null; p.g = 700; p.drag = 2; p.life = p.age + rnd(.2, .4); } }); flashAt(TGT[0], TGT[1], 130, 1); flashAt(TGT[0], TGT[1], 50, 1, CW); sparkBurst(PF.x + PF.w, PF.hy + 10, 30, { dir: 0, spread: 1.1, sp: 520, g: 300, s: 2.8 }); ps('U.slam'); });
      at('U.t', OV + .5, () => { flashAt(SX + SWD / 2, TALY - 5, 50, .8); ps('U.tal'); });
      const L = ov >= 0 ? Math.max(0, 1 - ov / .18) : lev(t), kx = ov >= 0 ? -7 * Math.exp(-ov * 9) * Math.cos(ov * 24) : 0, hp = cntV(TN.hp[0], TN.hp[1], .35, t, OV - .35), mp = cntV(TN.mp[0], TN.mp[1], .35, t, OV - .35);
      playerFrame({ jx: kx, lv: ov >= 0 ? TN.lv1 : TN.lv0, lvScale: ov >= 0 ? 1 + 1 * Math.exp(-ov * 6) * Math.cos(ov * 14) : 1, lvCol: ov >= 0 && ov < .4 ? '#fff6d0' : '#ffd100', hp, hpMax: hp, mp, mpMax: mp, hpLabel: '', mpLabel: '',
        inner() { if (L > 0) addGlow(() => { const x0 = PF.bx - 2, x1 = PF.bx + PF.bw + 2, yb = PF.my + PF.mh + 2, ys = yb - (yb - PF.hy + 4) * L, g = ctx.createLinearGradient(0, ys, 0, yb); g.addColorStop(0, "rgba(255,228,160,.26)"); g.addColorStop(1, "rgba(255,170,60,.06)"); ctx.fillStyle = g; ctx.fillRect(x0, ys, x1 - x0, yb - ys);
            lstreak(x0, ys, x1, ys, 2.4, .9); lstreak(x1, ys, x0, ys, 2.4, .6); lglow(x1, ys, 14, CB, .6); });
          barFlash(PF.hy, PF.hh, ov >= 0 ? Math.exp(-ov * 4) : .25 * L); barFlash(PF.my, PF.mh, ov >= 0 ? Math.exp(-ov * 4) : .25 * L); barLabels(hp, mp); } });
      // where the current meets the frame: a hot contact point
      if (t >= .5 && t < OV) addGlow(() => { const a = clamp((t - .5) / .4); lglow(TGT[0], TGT[1], 16 + 22 * lev(t), CB, .55 * a); lglow(TGT[0], TGT[1], 6 + 6 * lev(t), CW, .6 * a); });
      if (t >= .15 && t < OV + .1) addGlow(() => { const a = clamp((t - .15) / .3) * (1 - clamp((t - OV) / .1)), g = ctx.createLinearGradient(0, XB.y - 16, 0, XB.y + XB.h); g.addColorStop(0, 'rgba(255,190,80,0)'); g.addColorStop(1, `rgba(255,210,120,${.35 * a * (.4 + rate(t) / 560)})`); ctx.fillStyle = g; ctx.fillRect(XB.x, XB.y - 16, XB.w, XB.h + 16); });
      // the sheet slammed out of the frame's right edge
      if (ov >= 0 && t < LEN) { const u = clamp(ov / .12), over = ov > .12 ? 10 * Math.exp(-(ov - .12) * 10) * Math.cos((ov - .12) * 26) : 0, x = lerp(PF.x + PF.w - SWD, SX, eIn(u)) + over, cl = 1 - eIn(clamp((t - (LEN - 1)) / .3)), tal = ov >= .5 ? ov - .5 : -1, H = (TALY - ST - 14 + (tal >= 0 ? 16 * eOut(clamp(tal / .18)) : 0));
        ctx.save(); ctx.globalAlpha = cl; ctx.beginPath(); ctx.rect(PF.x + PF.w + 2, 0, 400, 300); ctx.clip(); ctx.translate(x - SX, 0); panel(SX, ST, SWD, H + 10, 1, 8);
        txt(`Levels ${TN.from}–${TN.lv1}`, SX + 12, ST + 17, `700 10px ${F}`, YEL, 'left', 1, '1px'); ctx.fillStyle = `rgba(${YELW},.25)`; ctx.fillRect(SX + 10, ST + 22, SWD - 20, 1);
        TN_ROWS.forEach(([nm, n, col], r) => { const y = RY(r), t0 = OV + .1 + r * .03, v = cntV(0, n, t0, t, .3), mx = r < 2 ? n : 27; txt(nm, SX + 12, y, `600 11px ${F}`, col); scaledTxt('+' + fmt(v), VX, y, 13, YEL, 1, 'right');
          ctx.fillStyle = 'rgba(255,255,255,.06)'; ctx.fillRect(SX + 74, y - 7, 86, 4); ctx.fillStyle = `rgba(${YELW},.85)`; ctx.fillRect(SX + 74, y - 7, 86 * v / mx, 4); });
        if (tal >= 0) { const a = eOut(clamp(tal / .2)); scaledTxt('+1 Talent point', SX + SWD / 2, TALY + 6, 13, YEL, 1, 'center', 800, a); addGlow(() => lglow(SX + SWD / 2, TALY, 54, CB, .5 * Math.exp(-tal * 2) + .1)); }
        ctx.restore(); if (ov < .4) addGlow(() => lglow(x, ST + 80, 40, CB, .7 * (1 - ov / .4))); } } };
})();

// ====================== M. Meteor tally ======================
// Ten meteors fall from beyond the top of the screen onto the frame's bars, one per level: real gravity (1600 px/s^2)
// on each, the gaps shrinking (x0.74). Each impact throws debris up that falls back, leaves a short scorch of light on
// the bar and adds that level's gains to the totals; the tenth is a huge one, slower and from higher, that hits the
// middle of the frame: 29 -> 30, the frame shakes hard and the talent point lands.
const OPT_M = (() => {
  const LEN = 5.4, G = 1600, IMP = [.45]; for (let k = 1; k < 10; k++) IMP.push(IMP[k - 1] + (k === 9 ? .34 : .3 * Math.pow(.74, k - 1)));
  const MT = IMP.map((I, k) => { const big = k === 9, tx = big ? PF.bx + PF.bw / 2 : (k % 2 ? PF.bx + PF.bw - 6 - 18 * ((k * .37) % 1) : PF.bx + 6 + 18 * ((k * .61) % 1)), ty = big ? PF.hy + 10 : ((k >> 1) % 2 ? PF.my - 1 : PF.hy - 1), Tf = big ? .62 : .42, x0 = tx + (big ? 300 : 200 + 40 * (k % 3)), y0 = big ? -220 : -110, vx = (tx - x0) / Tf, vy0 = (ty - y0 - .5 * G * Tf * Tf) / Tf;
    return { k, I, big, tx, ty, Tf, x0, y0, vx, vy0, t0: I - Tf }; });
  const pos = (m, tau) => [m.x0 + m.vx * tau, m.y0 + m.vy0 * tau + .5 * G * tau * tau], HOT = '255,150,60';
  const CXS = [96, 198], CYS = [104, 132, 160, 188], CW_ = 98, CH_ = 24, BIGT = IMP[9];
  const CELLS = [[0, 0], [1, 0], [0, 1], [1, 1], [0, 2], [1, 2], [0, 3]].map(([c, r]) => [CXS[c], CYS[r]]);
  return { name: 'M. Meteor tally', length: LEN, view: [0, 0, 600, 300],
    desc: `<b>M. Meteor tally</b>. Ten meteors fall from beyond the top of the screen onto the frame’s health and mana bars, one per level from 21 to 30, under real gravity, the gaps between them shrinking (each 0.74 of the last). Each impact throws debris that falls back, leaves a short scorch of light on the bar, and adds that level’s gains to the totals in the cells under the frame (yellow, grinding up). The tenth is a huge meteor, slower and from higher, that hits the middle of the frame at ${BIGT.toFixed(2)} s: 29 → 30, the frame shakes hard, the debris flies high, and the talent point lands.`,
    draw(S) { const t = S.lt, nl = MT.filter(m => t >= m.I).length, bg = t >= BIGT ? t - BIGT : -1;
      MT.forEach(m => { at('M.s' + m.k, m.t0, () => ps('M.fall', m.k)); at('M.i' + m.k, m.I, () => { if (m.big) { flashAt(m.tx, m.ty, 160, 1, HOT); flashAt(m.tx, m.ty, 60, 1, CW); sparkBurst(m.tx, m.ty, 40, { dir: -Math.PI / 2, spread: 1.5, sp: 560, g: 900, s: 3, rgb: HOT, life: .8 }); ps('M.big'); }
        else { flashAt(m.tx, m.ty, 44, 1, HOT); flashAt(m.tx, m.ty, 18, 1, CW); sparkBurst(m.tx, m.ty, 8 + m.k, { dir: -Math.PI / 2 - .5, spread: .9, sp: 300 + 20 * m.k, g: 900, rgb: HOT, life: .6 }); ps('M.hit', m.k); } }); });
      at('M.t', BIGT + .35, () => { flashAt(CXS[1] + CW_ / 2, CYS[3] + 12, 50, .8); ps('M.tal'); });
      let sx = 0, sy = 0; MT.forEach(m => { const a = t - m.I; if (a < 0) return; const amp = m.big ? 7 : 1.2 + .2 * m.k; sx += amp * Math.exp(-a * 9) * Math.sin(a * 61 + m.k); sy += amp * Math.exp(-a * 9) * Math.cos(a * 47 + m.k); });
      const hp = TN.hp[0] + sumTo(TN_ROWS[0][1], nl), mp = TN.mp[0] + sumTo(TN_ROWS[1][1], nl);
      playerFrame({ jx: sx, jy: sy, lv: bg >= 0 ? TN.lv1 : TN.lv0, lvScale: bg >= 0 ? 1 + 1 * Math.exp(-bg * 6) * Math.cos(bg * 14) : 1, lvCol: bg >= 0 && bg < .4 ? '#fff6d0' : '#ffd100', hp, hpMax: hp, mp, mpMax: mp, hpLabel: '', mpLabel: '',
        inner() { barLabels(hp, mp); addGlow(() => MT.forEach(m => { const a = t - m.I; if (a < 0 || a > .9) return; const s = 1 - a / .9; lglow(m.tx, m.ty + 2, (m.big ? 40 : 14) * (1 + a), HOT, .6 * s); lstreak(m.tx - 10, m.ty + 1, m.tx + 10, m.ty + 1, 3, .7 * s, HOT); })); } });
      // the cells
      const ok = openK(t, .2, LEN - 1, .22), H = 118 * ok; if (ok > 0) { ctx.save(); ctx.translate(sx * .5, sy * .5); panel(90, 97, 212, H, 1, 8); ctx.beginPath(); ctx.rect(90, 97, 212, H); ctx.clip();
        TN_ROWS.forEach(([nm, n, col], r) => { const [x, y] = CELLS[r], last = nl ? MT[nl - 1].I : 0, v = nl ? cntV(sumTo(n, nl - 1), sumTo(n, nl), last, t, .12) : 0, a = t - last;
          ctx.fillStyle = 'rgba(32,28,22,.92)'; ctx.beginPath(); ctx.roundRect(x, y, CW_, CH_, 5); ctx.fill(); ctx.strokeStyle = `rgba(${YELW},${.18 + (nl && a < .3 ? .5 * (1 - a / .3) : 0)})`; ctx.lineWidth = 1; ctx.stroke();
          txt(nm, x + 7, y + 15.5, `600 10px ${F}`, col, 'left', nl ? 1 : .5); scaledTxt(nl ? '+' + fmt(v) : '', x + CW_ - 7, y + 16.5, 12, YEL, 1, 'right'); });
        const tl = t >= BIGT + .35 ? t - BIGT - .35 : -1, [x, y] = [CXS[1], CYS[3]]; if (tl >= 0) { const sc = eBack(clamp(tl / .2)); ctx.save(); ctx.translate(x + CW_ / 2, y + CH_ / 2); ctx.scale(sc, sc); ctx.fillStyle = "rgba(32,28,22,.92)"; ctx.beginPath(); ctx.roundRect(-CW_ / 2, -CH_ / 2, CW_, CH_, 5); ctx.fill(); ctx.strokeStyle = `rgba(${YELW},.8)`; ctx.stroke(); txt("+1 Talent", 0, 4, `800 12px ${F}`, YEL, "center"); ctx.restore(); }
        if (tl >= 0) addGlow(() => lglow(x + CW_ / 2, y + 12, 50, CB, .5 * Math.exp(-tl * 2) + .1));
        ctx.restore(); }
      // the meteors: a hot core in an orange bloom, a widening trail, embers shed behind
      addGlow(() => MT.forEach(m => { const tau = t - m.t0; if (tau < 0 || tau > m.Tf) return; const [x, y] = pos(m, tau), s = m.big ? 12 : 6; let prev = null;
        for (let j = 10; j >= 0; j--) { const q = pos(m, Math.max(0, tau - j * .022)); if (prev) lstreak(prev[0], prev[1], q[0], q[1], s * 2.6 * (1 - j / 12), .95 * (1 - j / 11), HOT); prev = q; }
        lglow(x, y, s * 7, HOT, .5); lglow(x, y, s * 2.4, CL, .9); lspark(x, y, s, 1, HOT);
        if (S.dt > 0 && Math.random() < (m.big ? .9 : .5)) lp({ kind: 'ember', x, y, vx: rnd(-30, 30), vy: rnd(-30, 10), drag: 2, life: rnd(.25, .45), s: m.big ? 2 : 1.4, rgb: HOT }); })); } };
})();

Object.assign(TNS, {
  'K.rel': [(k = 0) => { tone(523, .05, .03, 'triangle'); }, .015],
  'K.land': [(k = 0) => { tone(70 - 2 * k, .22 + .02 * k, .5); tone(140 - 4 * k, .1, .2, 'triangle'); noise(.03, .15, 420, 1.1); }, .09],
  'K.lock': [() => { tone(44, .8, .8); tone(88, .4, .4, 'triangle'); noise(.1, .35, 380, 1); [392, 523, 659].forEach((f, i) => tone(f, .9, .07, 'triangle', .02 + i * .03)); }, .18],
  'K.burst': [() => { [587, 740, 880].forEach((f, i) => tone(f, .5, .05, 'triangle', i * .05)); }, .05],
  'K.tal': [() => { [392, 494, 587].forEach((f, k) => tone(f, .6, .08, 'triangle', k * .03)); tone(98, .2, .2); }, .08],
  'U.flow': [() => { tone(70, 1.8, .3, 'sine', 0, 2.2); tone(140, 1.8, .08, 'triangle', 0, 2.2); tone(210, 1.8, .03, 'triangle', .3, 2); }, .06],
  'U.slam': [() => { tone(42, .8, .8); tone(84, .4, .4, 'triangle'); noise(.1, .4, 360, 1); [440, 554, 659].forEach((f, i) => tone(f, .9, .07, 'triangle', .02 + i * .03)); }, .18],
  'U.tal': [() => { [392, 494, 587].forEach((f, k) => tone(f, .6, .08, 'triangle', k * .03)); tone(98, .2, .2); }, .08],
  'M.fall': [(k = 0) => { tone(200 - 6 * k, .3, .03, 'sine', 0, .5); }, .02],
  'M.hit': [(k = 0) => { tone(58 - k, .28, .55); noise(.06, .3, 400, .9); tone(SC5[k % 8] / 2, .2, .06, 'triangle', .005); }, .11],
  'M.big': [() => { tone(36, .9, .85); tone(72, .45, .45, 'triangle'); noise(.16, .45, 320, .9); [392, 523, 659, 784].forEach((f, i) => tone(f, 1, .07, 'triangle', .03 + i * .03)); }, .19],
  'M.tal': [() => { [392, 494, 587].forEach((f, k) => tone(f, .6, .08, 'triangle', k * .03)); tone(98, .2, .2); }, .08],
});
