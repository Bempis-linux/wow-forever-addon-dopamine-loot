
// ---------- high-impact round, page 2: Chain eruption, Burst rays, Pulse cannon, Crossfire (uses t10i.js) ----------

// =============== Chain eruption: bursts march across the screen to the frame; the last launches into it ===============
const CHAIN = [[.35, .7, 1150, 600], [.7, .8, 990, 520], [1.05, .95, 830, 445], [1.4, 1.1, 680, 375], [1.75, 1.25, 540, 310], [2.1, 1.4, 410, 255]], CHF = { t: 2.6, w: 1.8 };
function erupt(t, k, i, T, w, x, y) { const a = t - T; at(k + '.er' + i, T, () => { tsnd('GI.erupt', i, w); lp({ kind: 'flash', x, y, s: 240 * w, life: .4, rgb: CL, a: .9 });
    for (let q = 0; q < 16; q++) { const an = rnd(0, 6.283), v = rnd(200, 520) * w; lp({ x, y, vx: Math.cos(an) * v, vy: Math.sin(an) * v * .55, drag: 3, life: rnd(.35, .6), s: rnd(2.4, 3.6), rgb: q % 3 ? GOLDW : '255,255,255' }); }
    for (let q = 0; q < 8; q++) lp({ x: x + rnd(-10, 10), y, vx: rnd(-60, 60), vy: -rnd(260, 520) * w, g: 600, drag: .8, life: rnd(.5, .8), s: rnd(2.6, 3.8), rgb: GOLDW }); });
  if (a < 0 || a > .9) return; const f = Math.exp(-a * 3.5), ru = eOut(clamp(a / .5)), r = 20 + 130 * w * ru;
  ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(x, y, 100 * w, GOLD, .8 * Math.exp(-a * 4));
  ctx.strokeStyle = `rgba(255,236,190,${.8 * (1 - clamp(a / .5))})`; ctx.lineWidth = 3 * w; ctx.beginPath(); ctx.ellipse(x, y, r, r * .38, 0, 0, 7); ctx.stroke();
  const ph = 170 * w * eOut(clamp(a / .25)), pw = 22 * w, g = ctx.createLinearGradient(0, y - ph, 0, y); g.addColorStop(0, 'rgba(255,211,106,0)'); g.addColorStop(1, `rgba(255,236,190,${.7 * f})`);
  ctx.fillStyle = g; ctx.beginPath(); ctx.moveTo(x - pw * .2, y - ph); ctx.lineTo(x + pw * .2, y - ph); ctx.lineTo(x + pw * .5, y); ctx.lineTo(x - pw * .5, y); ctx.closePath(); ctx.fill(); ctx.fillStyle = `rgba(255,255,255,${.8 * f})`; ctx.fillRect(x - 1.5, y - ph * .8, 3, ph * .8); ctx.restore(); }
const OPT_CHAIN = makeBig('B', 'B. Chain eruption → card', 'On the ding a burst of light erupts at the far right of the screen with a deep boom: a flash, a ring spreading over the ground, a plume shooting up, sparks flung out. The next ones go off one after another, each closer to your frame and bigger, six in a chain marching across the screen, every one a thud you feel in the frame. The last eruption goes off right under your frame and launches its light straight up into the bottom of your bars: the contact holds with the screen lit, then it all breaks loose: the release (the bars blow full, double shockwave, ember finish). The 20 rises out of your bars to the card (forged crest, numbers grinding up from 0, fuse borders, the talent point, a shine); it flows back into your bars.', Object.assign({}, SHEET.card, {
  hits: () => { const R = barsR(); return [{ t: GR2, w: 2.4, x: R[0] + R[2] * .5, y: R[1] + R[3], side: 'b' }]; },
  jolt: t => [CHAIN.reduce((s, [T, w]) => s + shake(t - T, 1.0 * w, 50, 9), 0) + shake(t - CHF.t, 2.5, 50, 9), CHAIN.reduce((s, [T, w]) => s + shake(t - T - .02, .8 * w, 44, 9), 0)],
  fx(t, k, H) { CHAIN.forEach(([T, w, x, y], i) => erupt(t, k, i, T, w, x, y)); const fx = H[0].x, fy = 250; erupt(t, k, 6, CHF.t, CHF.w, fx, fy);
    let ws = 0; CHAIN.concat([[CHF.t, CHF.w]]).forEach(([T, w]) => { const a = t - T; if (a >= 0 && a < .4) ws = Math.max(ws, .07 * w * Math.exp(-a * 9)); }); wash('255,236,200', ws);
    bolt(fx, fy, fx, H[0].y, (t - CHF.t) / (GR2 - CHF.t), 14); } }));

// =============== Burst rays: on each heavy beat, rays burst out of the frame across the screen ===============
const RAYS = [[.5, 1.0, 380], [1.1, 1.2, 620], [1.6, 1.4, 860], [2.0, 1.6, 1100], [GR2, 2.4, 1600]], RANG = [-.12, .08, .26, .44, .62, .82, 1.04, 1.28, 1.52];
function drawRays(t, T, w, L) { const a = t - T; if (a < 0 || a > .9) return; const grow = eOut(clamp(a / .14)), f = a < .14 ? 1 : Math.exp(-(a - .14) * (L > 1200 ? 7 : 4)), [ox, oy] = BXC, bw = 6 + 5 * w;
  ctx.save(); ctx.globalCompositeOperation = 'lighter'; RANG.forEach((an, j) => { const len = L * grow * (j % 2 ? .72 : 1), cx = Math.cos(an), cy = Math.sin(an), px = -cy, py = cx, ex = ox + cx * len, ey = oy + cy * len, g = ctx.createLinearGradient(ox, oy, ex, ey);
    g.addColorStop(0, `rgba(255,250,230,${.9 * f})`); g.addColorStop(.25, `rgba(255,220,140,${.55 * f})`); g.addColorStop(1, 'rgba(255,211,106,0)'); ctx.fillStyle = g; ctx.beginPath(); ctx.moveTo(ox + px * bw, oy + py * bw); ctx.lineTo(ex, ey); ctx.lineTo(ox - px * bw, oy - py * bw); ctx.closePath(); ctx.fill(); });
  lglow(ox, oy, 90 * w, GOLD, .7 * f); ctx.restore(); }
const OPT_RAYS = makeBig('C', 'C. Burst rays → growth bars', 'On the ding your bars flash. Beat one: a fan of long rays bursts out of your frame across a third of the screen and fades, the bars struck from inside (the contact held with the screen lit, then the whole outline flashing, a shockwave pump, the frame jolting, a deep hit) and a third fuller. Beats two, three and four come closer together, the rays longer and brighter each time. A pause with the bars glowing white; then the last beat: rays across the whole screen, the release (the bars blow full, double shockwave, ember finish). The rays never sweep or turn; they burst and fade. The 20 rises out of your bars into the growth panel (bars charging up gold from 0, molten gain blocks, pulses back along the bars); it flows back into your bars.', Object.assign({}, SHEET.growth, {
  hits: () => RAYS.map(([T, w]) => ({ t: T, w, x: BXC[0], y: BXC[1], side: 'c' })),
  fx(t) { RAYS.forEach(([T, w, L]) => drawRays(t, T + HS * .5, w, L)); } }));

// =============== Pulse cannon: the XP bar fires orbs of light across the screen into the frame ===============
const ORB0 = () => [XB.x + XB.w / 2, XB.y - 40], SHOTS = [[.75, 1.0, .42], [1.35, 1.25, .38], [1.85, 1.5, .34], [GR2, 2.4, .4]];
const OPT_CANNON = makeBig('D', 'D. Pulse cannon → card', 'On the ding the XP bar glows (its fill untouched) and a bright orb gathers above its middle. It fires: the XP bar kicks with a flash along its length and the orb shoots across the screen, speeding up, into your bars: the contact holds with the screen lit, then a burst, a shockwave pump, the struck edge lit, the frame shoved back, the bars a step fuller. Two more, bigger and faster, the orb regrowing between them. Then it charges the last one with a short hum, swelling big, and fires: the huge orb lands, the release (the bars blow full, double shockwave, ember finish). The 20 rises out of your bars to the card (forged crest, numbers grinding up from 0, fuse borders, the talent point, a shine); it flows back into your bars.', Object.assign({}, SHEET.card, {
  hits: () => SHOTS.map(([T, w], i) => { const o = ORB0(); return hitAtEdge([o[0] + (i - 1.5) * 140, o[1]], T, w); }),
  fx(t, k, H) { const o = ORB0(), fires = SHOTS.map(([T, , fl]) => T - fl); at(k + '.hum', 2.2, () => tsnd('GI.hum'));
    SHOTS.forEach(([T, w, fl], i) => at(k + '.of' + i, T - fl, () => { tsnd('GI.orb', i); lp({ kind: 'flash', x: o[0], y: o[1], s: 180 * w, life: .35, rgb: CL, a: .85 }); }));
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    // the XP bar glows around its edge and kicks on every shot (the fill itself untouched)
    const kick = fires.reduce((s, F) => s + (t >= F ? Math.exp(-(t - F) * 5) : 0), 0), base = .25 * clamp(t / .3) * (1 - clamp((t - GR2) / .5));
    if (base + kick > .02) { ctx.strokeStyle = `rgba(255,226,160,${Math.min(1, base + .8 * kick)})`; ctx.lineWidth = 1.5 + 2 * kick; ctx.strokeRect(XB.x - 2, XB.y - 2, XB.w + 4, XB.h + 4); for (let q = 0; q <= 8; q++) lglow(XB.x + XB.w * q / 8, XB.y + XB.h / 2, 18 + 12 * kick, GOLD, Math.min(.5, .15 + .4 * kick)); }
    // the orb at rest: regrows after each shot; the last one charges big
    const nf = fires.filter(F => t >= F).length; if (t > .1 && nf < SHOTS.length) { const lf = nf ? fires[nf - 1] : .1, grow = clamp((t - lf) / .3), big = nf === 3 ? clamp((t - 2.2) / .4) : 0, r = (8 + 4 * SHOTS[nf][1]) * grow + 16 * big;
      lglow(o[0], o[1], r * 3.5, GOLD, .75); lspark(o[0], o[1], r * .6, 1, '255,255,255'); if (big > 0 && S.dt > 0 && Math.random() < .5) { const an = rnd(0, 6.28); lp({ x: o[0] + Math.cos(an) * r * 2.4, y: o[1] + Math.sin(an) * r * 2.4, vx: -Math.cos(an) * 120, vy: -Math.sin(an) * 120, drag: 1, life: .25, s: 2, rgb: GOLDW }); } }
    ctx.restore();
    SHOTS.forEach(([T, w, fl], i) => bolt(o[0], o[1], H[i].x, H[i].y, (t - T + fl) / fl, 15 + 9 * w)); } }));

// =============== Crossfire: heavy shots from the left and right screen edges in turn ===============
const XF = [[.6, .9, 'R', 150], [1.0, .95, 'L', 300], [1.35, 1.05, 'R', 60], [1.65, 1.1, 'L', 420], [1.9, 1.2, 'R', 250], [2.12, 1.3, 'L', 200], [GR2, 1.9, 'R', 110], [GR2, 1.9, 'L', 360]], XFL = .34;
const xfSrc = ([, , s, y]) => [s === 'R' ? VW + 10 : -10, y];
const OPT_CROSS = makeBig('E', 'E. Crossfire → growth bars', 'On the ding both side edges of the screen glow. A heavy shot flies from the right edge into your bars: the contact holds with the screen lit, then a burst, a shockwave pump, the frame kicked left. One from the left edge below: kicked the other way. Faster and faster back and forth, the frame rocking between them, each a hit you feel. Then both sides fire at once: the two shots land together, the release (the bars blow full, double shockwave, ember finish). The 20 rises out of your bars into the growth panel (bars charging up gold from 0, molten gain blocks, pulses back along the bars); it flows back into your bars.', Object.assign({}, SHEET.growth, {
  hits: () => XF.map(f => hitAtEdge(xfSrc(f), f[0], f[1])), hit: { washK: .45 },
  fx(t, k, H) { XF.forEach((f, i) => at(k + '.xs' + i, f[0] - XFL, () => { const [x, y] = xfSrc(f); lp({ kind: 'flash', x: x < 0 ? 0 : VW, y, s: 160 * f[1], life: .3, rgb: CL, a: .85 }); }));
    const base = .18 * clamp(t / .3) * (1 - clamp((t - GR2) / .4)); if (base > .01) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; [['L', 0, 1], ['R', VW, -1]].forEach(([s, x0, d]) => { const p = XF.reduce((a, f) => a + (f[2] === s && t >= f[0] - XFL ? Math.exp(-(t - f[0] + XFL) * 6) : 0), 0), g = ctx.createLinearGradient(x0, 0, x0 + d * 70, 0); g.addColorStop(0, `rgba(255,220,150,${Math.min(.8, base + .5 * p)})`); g.addColorStop(1, 'rgba(255,211,106,0)'); ctx.fillStyle = g; ctx.fillRect(d > 0 ? 0 : VW - 70, 0, 70, VH); }); ctx.restore(); }
    XF.forEach((f, i) => { const [x, y] = xfSrc(f); bolt(x, y, H[i].x, H[i].y, (t - f[0] + XFL) / XFL, 12 + 4 * f[1]); }); } }));

const OPTS = { A: OPT_A, B: OPT_CHAIN, C: OPT_RAYS, D: OPT_CANNON, E: OPT_CROSS };
const TPS = Object.assign({}, T6S, T10S, T11S, T12S);
