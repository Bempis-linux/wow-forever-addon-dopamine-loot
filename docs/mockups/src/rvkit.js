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

