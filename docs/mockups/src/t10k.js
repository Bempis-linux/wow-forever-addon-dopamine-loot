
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

const OPTS = { A: OPT_A, B: OPT_LSF, C: OPT_BT, D: OPT_MB, E: OPT_ER };
const TPS = Object.assign({}, T6S, T10S, T11S, T12S, T13S);
