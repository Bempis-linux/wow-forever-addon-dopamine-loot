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

// ====================== B. XP pays out ======================
// The XP bar's own Rewind (shine, then the fill runs back with a bright front) gives its light back: eight pulses peel
// off the running front and fly up in real ballistic arcs (apex just above the target, so each comes down onto it),
// turning from XP purple to gold. Landings speed up (gaps x0.8): health, mana, the five stats, then the biggest pulse
// lands the talent point. The camera follows the pulses up from the whole screen to the frame.
const OPT_B = (() => {
  const XB = { x: 260, y: VH - 44, w: 760, h: 11 }, LEN = 5.6, SX = 98, SWD = 196, ST = 97, RY = i => ST + 19 + i * 18, VX = 238;
  const LAND = [.8]; for (let k = 1; k < 7; k++) LAND.push(LAND[k - 1] + .2 * Math.pow(.8, k - 1)); LAND.push(LAND[6] + .2);
  const tgt = k => k === 0 ? [PF.bx + PF.bw * .66, PF.hy + PF.hh / 2] : k === 1 ? [PF.bx + PF.bw * .66, PF.my + PF.mh / 2] : k < 7 ? [VX - 9, RY(k - 2) - 5] : [VX - 9, RY(5) - 5];
  const PU = []; for (let k = 0; k < 8; k++) { const u = (k + .6) / 8.4, tl = .35 + .45 * u, x0 = XB.x + XB.w * (1 - u * u * u), y0 = XB.y + XB.h / 2, [x1, y1] = tgt(k), T = LAND[k] - tl,
      H = 30 + 5 * k, ya = Math.min(y0, y1) - H, U = y0 - ya, D = y1 - ya, g = ((Math.sqrt(2 * U) + Math.sqrt(2 * D)) / T) ** 2, vy0 = -Math.sqrt(2 * g * U), vx = (x1 - x0) / T;
    PU.push({ tl, x0, y0, x1, y1, T, g, vy0, vx, big: k === 7 }); }
  const pos = (p, tau) => [p.x0 + p.vx * tau, p.y0 + p.vy0 * tau + .5 * p.g * tau * tau];
  const PURPLE = '190,130,255';
  function drawPulse(p, t) { const tau = t - p.tl; if (tau < 0 || tau > p.T) return; const col = mixRGB(PURPLE, CB, clamp(tau / p.T / .45)), s = p.big ? 8 : 6, [hx, hy] = pos(p, tau);
    addGlow(() => { let prev = null; for (let j = 9; j >= 0; j--) { const tj = Math.max(0, tau - j * .016), q = pos(p, tj); if (prev) lstreak(prev[0], prev[1], q[0], q[1], s * 2.1 * (1 - j / 11), .9 * (1 - j / 10), col); prev = q; }
      lglow(hx, hy, s * 6, col, .35); lspark(hx, hy, s, 1, col); }); }
  return { name: 'B. XP pays out', length: LEN,
    get view() { const t = S ? S.lt : 0, u = eInOut(clamp((t - .55) / .5)), a = [0, 0, 1280, 720], b = [0, 0, 600, 270]; return a.map((v, i) => lerp(v, b[i], u)); },
    desc: '<b>B. XP pays out</b>. The XP bar does its own Rewind, and the light it gives back pays out as stats: eight pulses peel off the running front of the draining fill and fly up in real ballistic arcs (each peaks just above its target and comes down onto it), turning from XP purple to gold. Landings speed up: health, then mana (the bars flash and count, “+59” / “+35” beside them), the five stats (each pulse pours into its number: gold light fills the new value from below like a liquid, a few embers rise, “+N” fades up), then the biggest pulse lands the talent point and the frame jolts. The sheet grows out of the frame as the first pulse lifts off and tucks back at the end. The view follows the pulses from the whole screen up to the frame; in game there is no camera, so the arcs cross the screen (“Whole game screen” shows it). First hit 0.8 s after the ding, the talent point at 1.75 s.',
    draw(S) { const t = S.lt, st = rvState(S), hit = k => t >= LAND[k] ? t - LAND[k] : -1;
      PU.forEach((p, k) => { at('B.l' + k, p.tl, () => { flashAt(p.x0, p.y0, 34, 1, PURPLE); sparkBurst(p.x0, p.y0, 4, { dir: Math.PI / 2, spread: .9, sp: 120, rgb: PURPLE, g: 300 }); ps('B.up', k); });
        at('B.h' + k, LAND[k], () => { const vy = p.vy0 + p.g * p.T, sp = Math.hypot(p.vx, vy), dir = Math.atan2(-vy * .5, p.vx);
          if (p.big) { flashAt(p.x1, p.y1, 70, 1); flashAt(p.x1, p.y1, 30, 1, CW); sparkBurst(p.x1, p.y1, 18, { sp: 300, g: 420 }); glintsAt(p.x1, p.y1, 3, 11, 20); ps('B.big'); }
          else { flashAt(p.x1, p.y1, 24, .9); for (let q = 0; q < 3; q++) lp({ kind: "ember", x: p.x1 + rnd(-8, 8), y: p.y1 + 4, vx: rnd(-6, 6), vy: rnd(-40, -20), drag: 1, life: rnd(.4, .6), s: 1.6 }); ps('B.hit', k); } }); });
      const J = jolt(hit(7), 5, 9), hp = hit(0) >= 0 ? cntV(HP[0], HP[1], LAND[0], t, .3) : HP[0], mp = hit(1) >= 0 ? cntV(MP[0], MP[1], LAND[1], t, .3) : MP[0];
      playerFrame({ jy: J, lv: lvNow(t), lvScale: t >= 0 ? 1 + .5 * Math.exp(-t * 7) : 1, hp, hpMax: hp, mp, mpMax: mp, hpLabel: '', mpLabel: '',
        inner() { barFlash(PF.hy, PF.hh, hit(0) >= 0 ? Math.exp(-hit(0) * 5) : 0); barFlash(PF.my, PF.mh, hit(1) >= 0 ? Math.exp(-hit(1) * 5) : 0); barLabels(hp, mp); } });
      barGains(LAND[0], LAND[1], LEN - 1, t, J);
      // the sheet: grows out of the frame's bottom as the first pulse lifts off
      const k = openK(t, .5, LEN - 1), H = 124 * k; if (k > 0) { ctx.save(); ctx.translate(0, J); panel(SX, ST - 4, SWD, H + 4, 1, 8); ctx.beginPath(); ctx.rect(SX, ST, SWD, H); ctx.clip();
        for (let i = 0; i < 6; i++) { const kk = i + 2, h = hit(kk), y = RY(i) + jolt(h, 3, 12), tal = i === 5;
          if (!tal) { txt(STATS[i][0], SX + 12, y, `600 11px ${F}`, '#e2dac6'); scaledTxt(String(h >= 0 ? STATS[i][3] : STATS[i][2]), VX, y, 13, h >= 0 ? "#fff" : "#bdb4a0", 1); if (h >= 0 && h < .5) liquidFill(String(STATS[i][3]), VX, y, 13, h); }
          else { txt('Talent point', SX + 12, y + 4, `700 11px ${F}`, h >= 0 ? TALG : 'rgba(226,218,198,.35)'); if (h < 0) txt('–', VX, y + 4, `700 12px ${F}`, 'rgba(226,218,198,.35)', 'right'); }
          if (h >= 0) { const g = tal ? "+1" : "+" + gainI(i), ga = eOut(clamp((h - .12) / .2)); txt(g, VX + 8, y + (tal ? 4 : 0) + 4 * (1 - ga), `800 ${tal ? 15 : 12}px ${F}`, tal ? TALG : GAINCOL, "left", ga);
            if (tal) addGlow(() => { lglow(VX + 16, y, 40, CB, .5 * Math.exp(-h * 2) + .15); }); else addGlow(() => lglow(VX - 9, y - 5, 18, CB, .5 * Math.exp(-h * 6))); }
          if (i === 4) { ctx.fillStyle = 'rgba(255,211,106,.25)'; ctx.fillRect(SX + 10, RY(4) + 8, SWD - 20, 1); } }
        ctx.restore(); if (k < 1) addGlow(() => { ctx.fillStyle = 'rgba(255,225,150,.8)'; ctx.fillRect(SX + 4, ST + H - 1 + J, SWD - 8, 2); }); }
      PU.forEach(p => drawPulse(p, t)); } };
})();

// ====================== C. Seam split ======================
// A hot point races along the frame's bottom seam, the frame cracks open along it with a jump (straight cut, no
// shards), gold light pours out of the gap and the sheet slides out from inside the frame like a drawer. A band of
// light washes down the sheet; each row counts as it passes. At the end the sheet slides back in and the seam clamps
// shut with a heavy clunk.
const OPT_C = (() => {
  const LEN = 5.4, SY = PF.y + PF.h - 6, X0 = PF.x + 30, X1 = PF.x + PF.w, H = 122, CR = .3, W0 = .7, W1 = 1.75, CL = LEN - 1.0, CLAMP = LEN - 1.0 + .26;
  const RB = i => SY + 20 + i * 18, VX = X1 - 40, GAP = .045;
  const reach = i => W0 + (W1 - W0) * clamp((RB(i) - 5 - SY) / (H + 4));   // when the wash passes row i
  return { name: 'C. Seam split', length: LEN, view: [0, 0, 600, 270],
    desc: '<b>C. Seam split</b>. A hot point races along the bottom seam of the player frame, leaving it glowing; at 0.3 s the frame cracks open along that seam with a heavy crack (a straight cut, no shards): the frame jumps up 5 px and stays open, gold light pours out of the gap and the bars count up in it (“+59” / “+35” beside them). The stat sheet slides out from inside the frame like a drawer, as wide as the frame. A bright line of light runs down the sheet: each row knocks as it passes and counts point by point, its number flares, and the talent point lights gold at the bottom (1.75 s). At the end the sheet slides back into the gap and the frame clamps shut on it with a heavy clunk, light squeezing out of both ends.',
    draw(S) { const t = S.lt, run = clamp(t / .28), hx = X0 + (X1 - X0) * (run * .35 + eIn(run) * .65);
      at('C.r', 0, () => ps('C.run'));
      at('C.c', CR, () => { for (let q = 0; q < 6; q++) flashAt(lerp(X0 + 12, X1 - 12, q / 5), SY, 34, .9); sparkBurst((X0 + X1) / 2, SY + 2, 10, { dir: Math.PI / 2, spread: .45, sp: 170, g: 420 }); for (let q = 0; q < 12; q++) sparkBurst(lerp(X0, X1, q / 11), SY + 2, 1, { dir: Math.PI / 2, spread: .5, sp: 200, g: 500 }); ps('C.crack'); });
      at('C.k', CLAMP, () => { for (let q = 0; q < 6; q++) flashAt(lerp(X0 + 12, X1 - 12, q / 5), SY, 30, 1, CW); sparkBurst(X1, SY, 9, { dir: 0, spread: .45, sp: 260, g: 200 }); sparkBurst(X0, SY, 9, { dir: Math.PI, spread: .45, sp: 260, g: 200 }); ps('C.clamp'); });
      for (let i = 0; i < 6; i++) { const r0 = reach(i), n = i === 5 ? 1 : gainI(i); for (let p = 0; p < n; p++) at('C.t' + i + '.' + p, r0 + p * GAP, () => ps('C.tick', p));
        at('C.d' + i, r0 + n * GAP, () => { flashAt(i === 5 ? (X0 + X1) / 2 : VX - 9, RB(i) - 5, i === 5 ? 46 : 22, .8); ps(i === 5 ? 'C.tal' : 'C.row', i); }); }
      const lift = t >= CR && t < CLAMP ? 5 * Math.max(0, eBack(clamp((t - CR) / .12))) : 0, jy = -lift + jolt(t - CLAMP, 4, 10), jc = jolt(t - CLAMP, 2, 10),
        hp = cntV(HP[0], HP[1], CR + .05, t, .45), mp = cntV(MP[0], MP[1], CR + .05, t, .45), bfl = t >= CR ? Math.exp(-(t - CR) * 4) : 0;
      // the sheet behind the frame: slides down out of the seam
      const slide = t < CL ? (t < CR + .04 ? 0 : eBack(clamp((t - CR - .04) / .3))) : 1 - eIn(clamp((t - CL) / .24)), off = -H * (1 - slide), gapOpen = t >= CR && t < CLAMP + .06;
      if (slide > 0) { ctx.save(); ctx.translate(0, jc); ctx.beginPath(); ctx.rect(X0 - 2, SY, X1 - X0 + 4, H + 12); ctx.clip(); ctx.translate(0, off);
        panel(X0, SY - 8, X1 - X0, H + 8, 1, 8);
        for (let i = 0; i < 6; i++) { const y = RB(i) + jolt(t - reach(i), 2.5, 12), r0 = reach(i), tal = i === 5, n = tal ? 1 : gainI(i), end = r0 + n * GAP, cnt = t < r0 ? 0 : Math.min(n, 1 + Math.floor((t - r0) / GAP)), done = t >= end ? t - end : -1;
          if (!tal) { txt(STATS[i][0], X0 + 14, y, `600 11px ${F}`, '#e2dac6'); scaledTxt(String(STATS[i][2] + cnt), VX, y, 13, done >= 0 ? '#fff' : cnt ? '#fff6d8' : '#bdb4a0', 1 + (cnt && done < 0 ? .25 : 0) + (done >= 0 ? .35 * Math.exp(-done * 9) : 0));
            if (done >= 0) scaledTxt('+' + n, VX + 8, y, 12, GAINCOL, punch(done, .8, 12), 'left'); }
          else { ctx.fillStyle = 'rgba(255,211,106,.22)'; ctx.fillRect(X0 + 12, y - 15, X1 - X0 - 24, 1); txt(done >= 0 ? '+1 Talent point' : 'Talent point', X0 + 14, y, `700 11px ${F}`, done >= 0 ? TALG : 'rgba(226,218,198,.35)');
            if (done >= 0) addGlow(() => lglow((X0 + X1) / 2, y - 4, 60, CB, .45 * Math.exp(-done * 2) + .12)); }
          if (done >= 0 && done < .5) addGlow(() => lglow(VX - 9, y - 5, 22, CB, .6 * Math.exp(-done * 7))); }
        // the wash of light
        if (t >= W0 - .1 && t < W1 + .25) { const yw = SY + (H + 4) * clamp((t - W0) / (W1 - W0)), a = 1 - clamp((t - W1) / .25); addGlow(() => { const g = ctx.createLinearGradient(0, yw - 16, 0, yw + 6); g.addColorStop(0, 'rgba(255,220,140,0)'); g.addColorStop(.75, `rgba(255,228,160,${.4 * a})`); g.addColorStop(1, 'rgba(255,228,160,0)'); ctx.fillStyle = g; lstreak(X0 + 6, yw + 1, X1 - 6, yw + 1, 2.2, .9 * a); lstreak(X1 - 6, yw + 1, X0 + 6, yw + 1, 2.2, .9 * a); lspark(X0 + 4, yw + 1, 2.6, a); lspark(X1 - 4, yw + 1, 2.6, a); }); }
        ctx.restore(); }
      playerFrame({ jy, lv: lvNow(t), lvScale: t >= 0 ? 1 + .45 * Math.exp(-t * 7) : 1, hp, hpMax: hp, mp, mpMax: mp, hpLabel: '', mpLabel: '',
        inner() { barFlash(PF.hy, PF.hh, bfl * .8); barFlash(PF.my, PF.mh, bfl * .8); barLabels(hp, mp); } });
      barGains(CR + .05, CR + .05, CL, t, jy);
      // the seam: the hot point, the glow it leaves, the light pouring out of the gap
      addGlow(() => { ctx.save(); ctx.translate(0, jc);
        if (t >= 0 && t < CR + .05) { lstreak(X0, SY, hx, SY, 3, .85); lglow(hx, SY, 16, CB, .7); lspark(hx, SY, 3, 1); if (S.dt > 0 && run < 1 && Math.random() < .7) lp({ x: hx, y: SY + 1, vx: rnd(-40, 20), vy: rnd(20, 90), g: 600, drag: 2, life: rnd(.25, .4), s: 1.5 }); }
        const gop = gapOpen ? eOut(clamp((t - CR) / .15)) * (t > CLAMP ? 1 - clamp((t - CLAMP) / .06) : 1) : 0;
        if (gop > 0) { const gl = .65 + .1 * Math.sin(t * 23), g = ctx.createLinearGradient(0, SY, 0, SY + 26); g.addColorStop(0, `rgba(255,236,180,${gl * gop})`); g.addColorStop(1, 'rgba(255,190,80,0)'); ctx.fillStyle = g; ctx.fillRect(X0 + 4, SY, X1 - X0 - 8, 26);
          ctx.fillStyle = `rgba(255,255,255,${.8 * gop})`; ctx.fillRect(X0 + 4, SY - lift - .5, X1 - X0 - 8, lift + 1.6 + 2 * gop * (slide < .98 ? 1 : .3)); lglow(X0 + 6, SY - lift / 2, 14, CB, .5 * gop); lglow(X1 - 6, SY - lift / 2, 14, CB, .5 * gop);
          if (S.dt > 0 && Math.random() < .25 && t < CL) lp({ kind: 'ember', x: rnd(X0 + 10, X1 - 10), y: SY + 3, vx: rnd(-8, 8), vy: rnd(12, 30), drag: 1, life: rnd(.5, .8), s: 1.4 }); }
        const after = t >= CLAMP ? Math.exp(-(t - CLAMP) * 4) : 0; if (after > .02) { lstreak(X0, SY, X1, SY, 3, after); lstreak(X1, SY, X0, SY, 3, after); }
        ctx.restore(); }); } };
})();

// ====================== D. Flywheel ======================
// The portrait's ring spins up like a flywheel (counter-clockwise): three heads of light race round it with arc trails,
// faster and faster, the ring heating to white-gold, a hum rising. At speed it flings the gains off along the tangent
// (the real release point for each target): health and mana run to the bars' ends, the stats hit cells in a two-column
// sheet (each cell knocked along the hit's direction), the last and fastest fling is the talent point; the wheel brakes
// with a clack.
const OPT_D = (() => {
  const LEN = 5.6, C = [PF.px, PF.py], R = PF.pr, SPIN = .8, WMAX = 32, FL = [], CX = [100, 198], CY = [104, 134, 164], CW_ = 92, CH = 26;
  for (let k = 0; k < 7; k++) FL.push(SPIN + .04 + k * .15); FL.push(FL[6] + .22); const BR = FL[7] + .22;
  const CELL = [[0, 0], [1, 0], [0, 1], [1, 1], [0, 2], [1, 2]].map(([c, r]) => ({ x: CX[c], y: CY[r] }));
  const tgt = k => k === 0 ? [PF.bx + PF.bw - 3, PF.hy + PF.hh / 2] : k === 1 ? [PF.bx + PF.bw - 3, PF.my + PF.mh / 2] : [CELL[k - 2].x + 22, CELL[k - 2].y + 17];
  function tanPt(tx, ty) { const dx = tx - C[0], dy = ty - C[1], d = Math.hypot(dx, dy), phi = Math.atan2(dy, dx), b = Math.acos(Math.min(1, R / d));
    for (const th of [phi + b, phi - b]) { const px = C[0] + R * Math.cos(th), py = C[1] + R * Math.sin(th), vx = Math.sin(th), vy = -Math.cos(th); if (vx * (tx - px) + vy * (ty - py) > 0) return { th, px, py, vx, vy, L: Math.hypot(tx - px, ty - py), tx, ty }; } }
  const FLY = FL.map((t0, k) => { const [tx, ty] = tgt(k), p = tanPt(tx, ty), v = k === 7 ? 1250 : 950; return Object.assign(p, { t0, Tf: p.L / v, big: k === 7 }); });
  const omega = t => t < 0 ? 0 : t < BR ? 3 + (WMAX - 3) * eIn(clamp(t / SPIN)) * .7 + (WMAX - 3) * .3 * clamp(t / SPIN) : WMAX * Math.exp(-(t - BR) * 9);
  return { name: 'D. Flywheel', length: LEN, view: [0, 0, 600, 270],
    desc: '<b>D. Flywheel</b>. On the ding the portrait’s ring spins up like a flywheel: three heads of light race round it, faster and faster, the portrait heating to white-gold under a rising hum. At full speed (0.85 s) it flings the gains off along the tangent, each from the real release point for its target: health and mana shoot to the ends of their bars (the bars flash and count, “+59” / “+35” beside them), the five stats hit cells in a two-column sheet under the frame (each cell is knocked 7 px along the hit’s direction and springs back, the new number in it, “+N” fades in), and the last, fastest fling is the talent point (2.0 s). Then the wheel brakes with a clack and cools.',
    draw(S) { const t = S.lt, st = rvState(S), w = omega(t); st.th = (st.th ?? -1.2) - w * S.dt; const heat = clamp(w / WMAX), hit = k => { const f = FLY[k], th = f.t0 + f.Tf; return t >= th ? t - th : -1; };
      at('D.s', 0, () => ps('D.spin'));
      FLY.forEach((f, k) => { at('D.f' + k, f.t0, () => { flashAt(f.px, f.py, f.big ? 30 : 20, .9); ps('D.fling', k); });
        at('D.h' + k, f.t0 + f.Tf, () => { const back = Math.atan2(-f.vy, -f.vx);
          if (f.big) { flashAt(f.tx, f.ty, 64, 1); flashAt(f.tx, f.ty, 26, 1, CW); sparkBurst(f.tx, f.ty, 16, { sp: 300, g: 380 }); glintsAt(f.tx, f.ty, 3, 11, 22); ps('D.big'); }
          else { flashAt(f.tx, f.ty, 28, .95); sparkBurst(f.tx, f.ty, 7, { dir: back, spread: 1, sp: 230, g: 450 }); ps('D.hit', k); } }); });
      at('D.b', BR, () => { flashAt(C[0], C[1], 54, .55); sparkBurst(C[0], C[1] - R, 6, { dir: -Math.PI / 2, spread: 1.2, sp: 150, g: 500 }); ps('D.brake'); });
      const hp = hit(0) >= 0 ? cntV(HP[0], HP[1], FL[0] + FLY[0].Tf, t, .3) : HP[0], mp = hit(1) >= 0 ? cntV(MP[0], MP[1], FL[1] + FLY[1].Tf, t, .3) : MP[0];
      playerFrame({ lv: lvNow(t), lvScale: t >= 0 ? 1 + .45 * Math.exp(-t * 7) : 1, hp, hpMax: hp, mp, mpMax: mp, hpLabel: '', mpLabel: '',
        portrait() { if (heat > 0) addGlow(() => lglow(C[0], C[1], R * 1.1, CL, .35 * heat)); },
        inner() { barFlash(PF.hy, PF.hh, hit(0) >= 0 ? Math.exp(-hit(0) * 5) : 0); barFlash(PF.my, PF.mh, hit(1) >= 0 ? Math.exp(-hit(1) * 5) : 0); barLabels(hp, mp); } });
      barGains(FL[0] + FLY[0].Tf, FL[1] + FLY[1].Tf, LEN - 1, t);
      // the sheet: two columns of cells
      const ok = openK(t, .55, LEN - 1); if (ok > 0) { const H = 98 * ok; panel(94, 97, 202, H, 1, 8); ctx.save(); ctx.beginPath(); ctx.rect(94, 97, 202, H); ctx.clip();
        CELL.forEach((c, i) => { const k = i + 2, h = hit(k), f = FLY[k], push = jolt(h, 7, 11, 20), x = c.x + f.vx * push, y = c.y + f.vy * push, tal = i === 5;
          ctx.fillStyle = 'rgba(32,28,22,.92)'; ctx.beginPath(); ctx.roundRect(x, y, CW_, CH, 5); ctx.fill(); ctx.strokeStyle = h >= 0 ? `rgba(255,211,106,${.35 + .6 * Math.exp(-h * 4)})` : 'rgba(255,211,106,.18)'; ctx.lineWidth = 1; ctx.stroke();
          if (!tal) { txt(STATS[i][0], x + 7, y + 10.5, `600 9px ${F}`, '#b8ad94'); scaledTxt(String(h >= 0 ? STATS[i][3] : STATS[i][2]), x + 7, y + 23, 13, h >= 0 ? '#fff' : '#bdb4a0', punch(h, .6), 'left');
            if (h >= 0) txt("+" + gainI(i), x + CW_ - 7, y + 22, `800 12px ${F}`, GAINCOL, "right", eOut(clamp((h - .1) / .2))); }
          else { txt("Talent point", x + 7, y + 10.5, `600 9px ${F}`, h >= 0 ? TALG : 'rgba(184,173,148,.4)'); scaledTxt(h >= 0 ? "+1" : "–", x + 7, y + 23, 14, h >= 0 ? TALG : 'rgba(226,218,198,.35)', punch(h, .7), 'left');
            if (h >= 0) addGlow(() => lglow(x + CW_ / 2, y + CH / 2, 50, CB, .5 * Math.exp(-h * 2) + .12)); }
          if (h >= 0 && h < .5) addGlow(() => lglow(x + 22, y + 17, 20, CB, .55 * Math.exp(-h * 7))); });
        ctx.restore(); }
      // the wheel: three heads with arc trails, the ring heating up
      if (w > .3) addGlow(() => {  lglow(C[0], C[1] - R, 10, CB, .2 * heat);
        const a = clamp(w / 4) * clamp(t / .12), L = Math.min(1.5, .4 + w * .04);
        for (let j = 0; j < 3; j++) { const th = st.th + j * 2.094; let px = C[0] + R * Math.cos(th + L), py = C[1] + R * Math.sin(th + L);
          for (let s = 13; s >= 0; s--) { const ang = th + L * s / 14, qx = C[0] + R * Math.cos(ang), qy = C[1] + R * Math.sin(ang), u = 1 - s / 14; lstreak(px, py, qx, qy, 3 + 6 * u, a * u * u, CB); px = qx; py = qy; }
          lglow(C[0] + R * Math.cos(th), C[1] + R * Math.sin(th), 20, CB, .45 * a); lspark(C[0] + R * Math.cos(th), C[1] + R * Math.sin(th), 3.4 + 1.8 * heat, a); } });
      // the flung gains: straight along the tangent, a long streak behind
      addGlow(() => FLY.forEach(f => { const tau = t - f.t0; if (tau < 0 || tau > f.Tf) return; const u = tau / f.Tf, d = f.L * (u * .85 + eOut(u) * .15), x = f.px + f.vx * d, y = f.py + f.vy * d, tail = Math.min(d, f.big ? 90 : 64), s = f.big ? 4.6 : 3.2;
        lstreak(x - f.vx * tail, y - f.vy * tail, x, y, s * 1.8, 1); lglow(x, y, s * 6, CB, .35); lspark(x, y, s, 1); })); } };
})();

// ====================== E. Relay to the level ======================
// Reversed order: the sheet opens quietly first; a spark lights at its bottom and hops up the numbers column, row by
// row (hops shrink and speed up, gaps x0.8, a note per landing climbing the scale), each landing rolling that row to its
// new value; through mana and health, then one straight zip up into the level number, which punches to the new level
// with the biggest hit. The talent point drops in after.
const OPT_E = (() => {
  const LEN = 5.4, SX = 96, SWD = 196, ST = 97, VX = 262, ROWY = [113, 131, 156, 174, 192, 210, 228], H0 = 142;
  // rows top to bottom: Health, Mana, STR, AGI, STA, INT, SPI; the relay climbs SPI -> Health
  const ORDER = [6, 5, 4, 3, 2, 1, 0], IGN = .28, LAND = []; let c = IGN; ORDER.forEach((_, k) => { c += .2 * Math.pow(.8, k); LAND.push(c); });
  const LVX = PF.lvx - 6, LVY = PF.lvy, ZIP = .085, LVH = LAND[6] + ZIP, TAL = LVH + .14;
  const pt = r => [VX - 9, ROWY[r] - 5], start = [VX - 9, ST + H0 - 4];
  const landOf = r => LAND[ORDER.indexOf(r)];
  function hopPos(k, u) { const p0 = k === 0 ? start : pt(ORDER[k - 1]), p1 = pt(ORDER[k]), d = LAND[k] - (k === 0 ? IGN : LAND[k - 1]), bulge = 18 + 110 * d, cx = Math.min(p0[0], p1[0]) - bulge, cy = (p0[1] + p1[1]) / 2, e = u * .35 + eIn(u) * .65, m = 1 - e;
    return [m * m * p0[0] + 2 * m * e * cx + e * e * p1[0], m * m * p0[1] + 2 * m * e * cy + e * e * p1[1]]; }
  return { name: 'E. Relay to the level', length: LEN, view: [0, 0, 600, 280],
    desc: '<b>E. Relay to the level</b>. The order turned around: the sheet opens quietly first (no row lines; the numbers column is a faint track of light), and a spark lights at its bottom and hops up the track row by row, lighting it behind: Spirit, Intellect, Stamina, Agility, Strength, mana, health. The hops shrink and speed up (each gap 0.8 of the last, a note per landing climbing the scale), and each landing only flashes and turns that row to its new value, “+N” fading in (the bars count with mana and health). From health it zips straight up into the level number, which punches to the new level with the biggest hit of the moment (1.3 s): flash, sparks, glints, the frame shakes. Out of that burst a spark drops straight down into a new row: the talent point (0.14 s later).',
    draw(S) { const t = S.lt, rowHit = r => { const l = landOf(r); return t >= l ? t - l : -1; }, lh = t >= LVH ? t - LVH : -1, th = t >= TAL ? t - TAL : -1;
      at('E.o', 0, () => ps('E.open')); at('E.i', IGN, () => { flashAt(start[0], start[1], 16, .8); ps('E.ign'); });
      LAND.forEach((l, k) => at('E.l' + k, l, () => { const [x, y] = pt(ORDER[k]); flashAt(x, y, 24 + 3 * k, .95); ps('E.land', k); }));
      at('E.v', LVH, () => { flashAt(LVX, LVY, 84, 1); flashAt(LVX, LVY, 36, 1, CW); sparkBurst(LVX, LVY, 26, { sp: 340, g: 380, s: 2.8 }); glintsAt(LVX, LVY, 4, 13, 26); ps('E.lv'); });
      at('E.t', TAL, () => { flashAt(SX + SWD / 2, ST + H0 + 12, 50, .7); glintsAt(SX + SWD / 2, ST + H0 + 10, 2, 10, 40, .05); ps('E.tal'); });
      const sh = lh >= 0 ? 5 * Math.exp(-lh * 7) : 0, jx = sh * Math.sin(lh * 61), jy = sh * .7 * Math.cos(lh * 47), hpH = rowHit(0), mpH = rowHit(1),
        hp = hpH >= 0 ? cntV(HP[0], HP[1], landOf(0), t, .25) : HP[0], mp = mpH >= 0 ? cntV(MP[0], MP[1], landOf(1), t, .25) : MP[0];
      playerFrame({ jx, jy, lv: lh >= 0 ? 24 : 23, lvScale: lh >= 0 ? 1 + 1.3 * Math.exp(-lh * 6) * Math.cos(lh * 14) : 1, lvCol: lh >= 0 && lh < .4 ? '#fff6d0' : '#ffd100', hp, hpMax: hp, mp, mpMax: mp, hpLabel: '', mpLabel: '',
        inner() { barFlash(PF.hy, PF.hh, Math.max(hpH >= 0 ? Math.exp(-hpH * 5) : 0, lh >= 0 ? .8 * Math.exp(-lh * 4) : 0)); barFlash(PF.my, PF.mh, Math.max(mpH >= 0 ? Math.exp(-mpH * 5) : 0, lh >= 0 ? .8 * Math.exp(-lh * 4) : 0)); barLabels(hp, mp);
          if (lh >= 0) addGlow(() => lglow(LVX, LVY, 40, CB, .55 * Math.exp(-lh * 2.5) + .1)); } });
      const ok = openK(t, .0, LEN - 1), grow = th >= 0 ? 26 * eOut(clamp(th / .2)) + jolt(th - .2, 3, 14, 34) : 0, H = (H0 + grow) * ok;
      if (ok > 0) { ctx.save(); ctx.translate(jx * .5, jy * .5); panel(SX, ST - 4, SWD, H + 4, 1, 8); ctx.beginPath(); ctx.rect(SX, ST, SWD, H); ctx.clip();
        { const done = LAND.filter(l => t >= l).length, topY = done ? ROWY[ORDER[done - 1]] - 14 : ST + H0, lit = t >= LVH ? Math.exp(-(t - LVH) * 1.5) * .6 + .25 : .55; addGlow(() => { const g = ctx.createLinearGradient(VX - 34, 0, VX + 4, 0); g.addColorStop(0, "rgba(255,190,80,0)"); g.addColorStop(1, "rgba(255,190,80,.10)"); ctx.fillStyle = g; ctx.fillRect(VX - 34, ST + 4, 38, H0 - 8); if (done) { const g2 = ctx.createLinearGradient(VX - 34, 0, VX + 4, 0); g2.addColorStop(0, "rgba(255,200,90,0)"); g2.addColorStop(1, `rgba(255,214,120,${.3 * lit})`); ctx.fillStyle = g2; ctx.fillRect(VX - 34, topY, 38, ST + H0 - 4 - topY); } }); }
        for (let r = 0; r < 7; r++) { const h = rowHit(r), y = ROWY[r] + jolt(h, 2.5, 12), nm = r === 0 ? 'Health' : r === 1 ? 'Mana' : STATS[r - 2][0], a = r < 2 ? (r ? MP : HP) : [STATS[r - 2][2], STATS[r - 2][3]];
          txt(nm, SX + 12, y, `600 11px ${F}`, r === 0 ? '#9ff0a8' : r === 1 ? '#a9c8ff' : '#e2dac6'); scaledTxt(fmt(h >= 0 ? a[1] : a[0]), VX, y, 13, h >= 0 ? '#fff' : '#bdb4a0', punch(h, .55));
          if (h >= 0) txt("+" + (a[1] - a[0]), VX + 5, y, `800 10px ${F}`, r === 0 ? '#36d24a' : r === 1 ? '#7fb2ff' : GAINCOL, "left", eOut(clamp((h - .08) / .2)));
          if (h >= 0 && h < .5) addGlow(() => lglow(VX - 9, y - 5, 18, CB, .5 * Math.exp(-h * 7)));
          }
        if (th >= 0) { const u = eOut(clamp(th / .22)), y = ST + H0 + 18 - 14 * (1 - u); ctx.fillStyle = 'rgba(255,211,106,.28)'; ctx.fillRect(SX + 10, ST + H0 + 1, SWD - 20, 1); txt('+1 Talent point', SX + SWD / 2, y, `800 13px ${F}`, TALG, 'center', u); addGlow(() => lglow(SX + SWD / 2, y - 5, 60, CB, .4 * Math.exp(-th * 2) + .1)); }
        ctx.restore(); }
      // the relay head
      addGlow(() => { let k = LAND.findIndex(l => t < l); const s = 4.2 + .5 * Math.max(0, k);
        if (t >= IGN && k >= 0) { const t0 = k === 0 ? IGN : LAND[k - 1], u = clamp((t - t0) / (LAND[k] - t0)); let prev = null; for (let j = 8; j >= 0; j--) { const q = hopPos(k, Math.max(0, u - j * .05)); if (prev) lstreak(prev[0], prev[1], q[0], q[1], s * 2 * (1 - j / 10), .95 * (1 - j / 9)); prev = q; }
          const q = hopPos(k, u); lglow(q[0], q[1], s * 6, CB, .35); lspark(q[0], q[1], s, 1); }
        else if (t >= LAND[6] && t < LVH) { const u = (t - LAND[6]) / ZIP, p0 = pt(0), x = lerp(p0[0], LVX, u), y = lerp(p0[1], LVY, u); lstreak(p0[0], p0[1], x, y, 7, 1); lglow(x, y, 30, CB, .45); lspark(x, y, 5, 1); }
        else if (lh >= 0 && lh < .15) { const p0 = pt(0), a = 1 - lh / .15; lstreak(p0[0], p0[1], LVX, LVY, 6 * a, a); }
        if (lh >= 0 && t < TAL) { const u = eIn(clamp(lh / (TAL - LVH))), x = lerp(LVX, SX + SWD / 2, u), y = lerp(LVY, ST + H0 + 14, u); lstreak(LVX, LVY, x, y, 6, .9); lglow(x, y, 26, CB, .45); lspark(x, y, 4.5, 1); } }); } };
})();

const REVS = {
  'B.up': [(k = 0) => { tone(98 - k * 3, .14, .22, 'sine', 0, .7); tone(SC5[k % 8] / 2, .1, .05, 'triangle'); }, .045],
  'B.hit': [(k = 0) => { tone(60, .3, .5); tone(120, .14, .25, 'triangle'); noise(.04, .2, 500, 1.1); tone(SC5[k % 8], .4, .1, 'triangle', .005); }, .12],
  'B.big': [() => { tone(46, .6, .7); tone(92, .3, .35, 'triangle'); noise(.08, .3, 420, 1); [523, 659, 784].forEach((f, i) => tone(f, .8, .08, 'triangle', .01 + i * .03)); }, .16],
  'C.run': [() => { tone(196, .3, .08, 'triangle', 0, 2); tone(98, .3, .1, 'sine', 0, 1.5); }, .04],
  'C.crack': [() => { tone(52, .45, .65); noise(.07, .35, 380, .9); tone(110, .2, .3, 'triangle'); tone(523, .6, .07, 'triangle', .02); }, .15],
  'C.tick': [(k = 0) => { tone([523, 587, 659][k % 3], .05, .05, 'triangle'); }, .02],
  'C.row': [(i = 0) => { tone(SC5[i], .35, .1, 'triangle'); tone(SC5[i] / 2, .15, .05); }, .05],
  'C.tal': [() => { [392, 494, 587].forEach((f, k) => tone(f, .6, .08, 'triangle', k * .03)); tone(98, .2, .2); }, .08],
  'C.clamp': [() => { tone(68, .25, .6); tone(136, .12, .3, 'triangle'); noise(.05, .35, 300, 1.2); tone(392, .35, .06, 'triangle', .01); }, .14],
  'D.spin': [() => { tone(110, 1.0, .12, 'sine', 0, 3); tone(220, 1.0, .05, 'triangle', 0, 3); }, .05],
  'D.fling': [(k = 0) => { tone(620 + k * 30, .035, .05, 'triangle'); }, .02],
  'D.hit': [(k = 0) => { tone(64, .26, .45); noise(.035, .2, 550, 1.1); tone(SC5[k % 8], .35, .09, 'triangle', .005); }, .11],
  'D.big': [() => { tone(48, .55, .65); tone(96, .25, .3, 'triangle'); noise(.07, .3, 430, 1); [587, 740, 880].forEach((f, i) => tone(f, .7, .07, 'triangle', .01 + i * .03)); }, .15],
  'D.brake': [() => { noise(.05, .3, 900, 1.4); tone(80, .18, .4); tone(160, .1, .15, 'triangle'); }, .1],
  'E.open': [() => { tone(196, .2, .06, 'triangle'); tone(98, .15, .1); }, .03],
  'E.ign': [() => { tone(587, .12, .05, 'triangle'); }, .025],
  'E.land': [(k = 0) => { tone(SC5[k], .22, .1, 'triangle'); tone(90, .06, .12); }, .06],
  'E.lv': [() => { tone(45, .6, .7); tone(90, .3, .35, 'triangle'); noise(.08, .32, 450, 1); [523, 659, 784, 1047].forEach((f, i) => tone(f, .9, .07, 'triangle', .01 + i * .03)); }, .17],
  'E.tal': [() => { [392, 494, 587].forEach((f, k) => tone(f, .6, .08, 'triangle', k * .03)); tone(98, .2, .2); }, .08],
};
