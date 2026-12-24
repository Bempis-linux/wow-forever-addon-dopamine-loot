// ---------- math ----------
const rnd = (a, b) => a + Math.random() * (b - a), clamp = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v)), lerp = (a, b, t) => a + (b - a) * t;
const eOut = t => 1 - Math.pow(1 - t, 3), eIn = t => t * t * t, eBack = t => 1 + 2.7 * Math.pow(t - 1, 3) + 1.7 * Math.pow(t - 1, 2);
const eInOut = t => t < .5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
const pick = a => a[Math.floor(Math.random() * a.length)];

// ---------- the light kit (wow-animation-craft); colors are given per particle (rgb) ----------
const LP = []; let CB = '255,211,106'; const CW = '255,255,255';
function lglow(x, y, r, rgb, a) { if (a <= 0 || r <= .2) return; if (CURP && CURP.cover && CURP.n > 0 && r > 30 && y > CURP.cover) { const lim = Math.max(20, y - CURP.cover - 2); if (r > lim) r = lerp(r, lim, eInOut(clamp(CURP.n / .5))); } const g = ctx.createRadialGradient(x, y, 0, x, y, r); g.addColorStop(0, `rgba(${rgb},${a})`); g.addColorStop(.4, `rgba(${rgb},${a * .35})`); g.addColorStop(1, `rgba(${rgb},0)`); ctx.fillStyle = g; ctx.beginPath(); ctx.arc(x, y, r, 0, 7); ctx.fill(); }
function lspark(x, y, s, a, rgb = CB) { lglow(x, y, s * 3.4, rgb, a * .5); lglow(x, y, s * 1.2, CW, a); }
function lglint(x, y, s, rot, a, rgb = CB) { if (a <= 0 || s <= .5) return; ctx.save(); ctx.translate(x, y); ctx.rotate(rot); lglow(0, 0, s * .7, rgb, a * .6); ctx.fillStyle = `rgba(255,255,255,${a})`;
  for (const [w, h] of [[s * .08, s], [s, s * .08]]) { ctx.beginPath(); ctx.moveTo(-w, 0); ctx.lineTo(0, -h); ctx.lineTo(w, 0); ctx.lineTo(0, h); ctx.closePath(); ctx.fill(); } ctx.restore(); }
function lstreak(x0, y0, x1, y1, w, a, rgb = CB) { if (a <= 0) return; ctx.lineCap = 'round'; for (const [ww, col, aa] of [[w, rgb, a * .55], [w * .38, CW, a]]) { const g = ctx.createLinearGradient(x0, y0, x1, y1); g.addColorStop(0, `rgba(${col},0)`); g.addColorStop(1, `rgba(${col},${aa})`); ctx.strokeStyle = g; ctx.lineWidth = ww; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); } }
function lp(o) { LP.push(Object.assign({ vx: 0, vy: 0, g: 0, drag: 0, age: 0, delay: 0, life: .6, s: 2, kind: 'spark', tw: rnd(0, 6.28), rot: rnd(-.4, .4) }, o)); }
function drawLP(dt) { ctx.save(); ctx.globalCompositeOperation = 'lighter';
  for (const p of LP) { if (p.delay > 0) { p.delay -= dt; continue; } p.age += dt; if (p.upd) p.upd(p, dt); const d = Math.exp(-p.drag * dt); p.vx *= d; p.vy = p.vy * d + p.g * dt; p.x += p.vx * dt; p.y += p.vy * dt;
    if (p.land !== undefined && p.vy > 0 && p.y >= p.land) { p.y = p.land; p.age = p.life; if (p.onLand) p.onLand(p); continue; }
    const k = clamp(p.age / p.life), rgb = p.rgb || CB;
    if (p.kind === 'spark') { const sp = Math.hypot(p.vx, p.vy), L = Math.min(p.maxL || 26, sp * .04), a = (1 - k * k) * (p.a || 1); if (L > 1.5) lstreak(p.x - p.vx / sp * L, p.y - p.vy / sp * L, p.x, p.y, p.s * 1.5, a * .8, rgb); lspark(p.x, p.y, p.s * (1 - k * .5), a, rgb); }
    else if (p.kind === 'ember') lspark(p.x, p.y, p.s, (1 - k) * (.55 + .45 * Math.sin(p.age * 34 + p.tw)) * (p.a || 1), rgb);
    else if (p.kind === 'glint') { const u = clamp(p.age / (p.life * .3)), sc = u < 1 ? Math.max(0, eBack(u)) : 1; lglint(p.x, p.y, p.s * sc * (1 - clamp((k - .55) / .45)), p.rot + p.age * 1.6, 1 - clamp((k - .5) / .5), rgb); }
    else if (p.kind === 'flash') lglow(p.x, p.y, p.s * (.35 + .65 * eOut(clamp(k * 3))), p.rgb || CW, (1 - k) ** 2 * (p.a || 1)); }
  ctx.restore(); for (let i = LP.length - 1; i >= 0; i--) if (LP[i].age >= LP[i].life) LP.splice(i, 1); }
function trailOf(o, key, x, y, n = 8) { const tr = (o.tr ||= {})[key] ||= []; tr.push([x, y]); if (tr.length > n) tr.shift(); return tr; }

// ---------- sound: every node goes through out() so autoLevel can render it offline ----------
let AC = null, MASTER = null, CUR = null, LEVEL = {};
function ac() { if (!AC) { AC = new (window.AudioContext || window.webkitAudioContext)(); MASTER = AC.createGain(); const comp = AC.createDynamicsCompressor(); comp.threshold.value = -10; comp.ratio.value = 3; MASTER.connect(comp).connect(AC.destination); } if (AC.state === 'suspended') AC.resume(); return AC; }
function out() { if (CUR) return CUR; if (!document.getElementById('snd').checked || (S && S.mute) || window.__mute) return null; const a = ac(); MASTER.gain.value = document.getElementById('boost').checked ? 2 : 1; return { a, dest: MASTER, gain: 1 }; }
function tone(f, dur, gain, type = 'sine', at = 0, bend = 1, attack = .006) {
  const o = out(); if (!o) return; const t0 = o.a.currentTime + at, osc = o.a.createOscillator(), g = o.a.createGain();
  osc.type = type; osc.frequency.setValueAtTime(f, t0); if (bend !== 1) osc.frequency.exponentialRampToValueAtTime(f * bend, t0 + dur);
  g.gain.setValueAtTime(0.0001, t0); g.gain.exponentialRampToValueAtTime(gain * o.gain, t0 + attack); g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);
  osc.connect(g).connect(o.dest); osc.start(t0); osc.stop(t0 + dur + 0.02); }
function noise(dur, gain, freq = 800, q = 1, at = 0, type = 'bandpass') {
  const o = out(); if (!o) return; const t0 = o.a.currentTime + at, n = Math.ceil(o.a.sampleRate * dur), buf = o.a.createBuffer(1, n, o.a.sampleRate), d = buf.getChannelData(0);
  for (let i = 0; i < n; i++) d[i] = Math.random() * 2 - 1;
  const src = o.a.createBufferSource(), bp = o.a.createBiquadFilter(), g = o.a.createGain(); src.buffer = buf; bp.type = type; bp.frequency.value = freq; bp.Q.value = q;
  g.gain.setValueAtTime(gain * o.gain, t0); g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur); src.connect(bp).connect(g).connect(o.dest); src.start(t0); }
// a bell-like warm ping: a sine, a slightly detuned twin, a soft octave (the addon's chime recipe)
function bell(f, dur, gain, at = 0) { tone(f, dur, gain, 'sine', at); tone(f * 1.004, dur * .9, gain * .5, 'sine', at); tone(f * 2, dur * .45, gain * .2, 'sine', at); }
function sndK(name, fn, k) { const o = out(); if (!o) return; const prev = CUR; CUR = { ...o, gain: o.gain * (LEVEL[name] ?? 1) * k }; try { fn(); } finally { CUR = prev; } }
function snd(name, fn, arg) { const o = out(); if (!o) return; const prev = CUR; CUR = { ...o, gain: o.gain * (LEVEL[name] ?? 1) }; try { fn(arg); } finally { CUR = prev; } }
// SOUNDS: name -> [fn, target loudness]. Every option's tiers step up in loudness with rarity.
const SOUNDS = {};
async function autoLevel(sounds) { for (const [name, [fn, target]] of Object.entries(sounds)) { const oc = new OfflineAudioContext(1, 44100 * 3, 44100); CUR = { a: oc, dest: oc.destination, gain: 1 }; try { fn(0); } finally { CUR = null; }
    const d = (await oc.startRendering()).getChannelData(0), win = 2205; let best = 0, sum = 0; for (let i = 0; i < d.length; i++) { sum += d[i] * d[i]; if (i >= win) sum -= d[i - win] * d[i - win]; if (i >= win) best = Math.max(best, Math.sqrt(Math.max(0, sum) / win)); }
    LEVEL[name] = best > 0 ? target / best : 1; } }
const CURP = null, fadeOf = st => st.out >= 0 ? 1 - eIn(clamp(st.out / .5)) : 1;
const TIER_LOUD = { 2: .07, 3: .1, 4: .13, 5: .15 };   // Uncommon is heard thousands of times: the quietest
const SCALE = [523.25, 587.33, 659.25, 783.99, 880, 1046.5];   // C major pentatonic: repeats pick a note, never climb

// ---------- the game: a 1280 x 720 screen, your character mid-screen ----------
const VW = 1280, VH = 720;
const GROUNDS = { dark: ['#26262e', '#121218', '#08080b'], dirt: ['#6a5a44', '#43382a', '#241e16'], grass: ['#4f7a3a', '#2f4f24', '#1b2c15'], bright: ['#e6dcc0', '#c9bb96', '#9c8e6a'] };
let GROUND = 'dark';
let FIT = { s: 1, x: 0, y: 0 };
function fit() { const nar = W < 760 && typeof MOMENTS !== 'undefined' && MOM && MOMENTS[MOM] && !MOMENTS[MOM].wide, R = nar ? { x: 500, y: 26, w: 720, h: 500 } : { x: 0, y: 0, w: VW, h: VH }; const s = Math.min(W / R.w, H / R.h); FIT = { s, x: (W - R.w * s) / 2 - R.x * s, y: (H - R.h * s) / 2 - R.y * s }; ctx.setTransform(DPR * s, 0, 0, DPR * s, DPR * FIT.x, DPR * FIT.y); }
function txt(s, x, y, font, col, align = 'left', a = 1, ls = '0px') { if (a <= 0) return 0; ctx.save(); ctx.globalAlpha *= a; ctx.font = font; ctx.textAlign = align; ctx.letterSpacing = ls; ctx.shadowColor = 'rgba(0,0,0,.95)'; ctx.shadowBlur = 3; ctx.shadowOffsetY = 1; ctx.fillStyle = col; ctx.fillText(s, x, y); const w = ctx.measureText(s).width; ctx.restore(); return w; }
function tw(s, font) { ctx.save(); ctx.font = font; const w = ctx.measureText(s).width; ctx.restore(); return w; }
const MORPH = 'Georgia, "Palatino Linotype", serif', FRIZ = 'system-ui, sans-serif';   // stand-ins for Morpheus and Friz Quadrata
function world(lanes) {
  const g = GROUNDS[GROUND], gr = ctx.createRadialGradient(VW * .45, VH * .72, 0, VW * .45, VH * .72, VW * .8); gr.addColorStop(0, g[0]); gr.addColorStop(.6, g[1]); gr.addColorStop(1, g[2]); ctx.fillStyle = gr; ctx.fillRect(-VW, -VH, VW * 3, VH * 3);
  if (lanes) { for (let i = 0; i < 4; i++) { const x = LANES[i]; txt(['UNCOMMON', 'RARE', 'EPIC', 'LEGENDARY'][i], x, 46, `600 11px ${FRIZ}`, `rgb(${QC[i + 2]})`, 'center', .75, '2px'); if (i) { ctx.fillStyle = 'rgba(255,255,255,.05)'; ctx.fillRect(x - 160, 60, 1, VH - 110); } } return; }
  // the character (a stand-in shape) with the action bars below
  const c = ctx.createLinearGradient(0, 374, 0, 494); c.addColorStop(0, '#6d5a44'); c.addColorStop(1, '#3b2f22'); ctx.save(); ctx.globalAlpha = .9; ctx.fillStyle = c; ctx.beginPath(); ctx.roundRect(612, 374, 56, 120, [28, 28, 8, 8]); ctx.fill(); ctx.restore();
  for (let i = 0; i < 12; i++) { const s = 34, x = VW / 2 - 6 * (s + 3) + i * (s + 3); ctx.fillStyle = 'rgba(20,18,14,.92)'; ctx.fillRect(x, VH - 30, s, 26); ctx.strokeStyle = '#4a4234'; ctx.strokeRect(x + .5, VH - 29.5, s - 1, 25); }
}

// ---------- the test items (content shared by every option: the game draws the real model and icon) ----------
const QC = { 2: '30,255,0', 3: '0,112,221', 4: '163,53,238', 5: '255,128,0' };      // the game's quality colors
const QL = { 2: '160,255,150', 3: '130,195,255', 4: '216,168,255', 5: '255,205,130' }; // the same, lifted (light)
const QHEX = { 2: '#1eff00', 3: '#0070dd', 4: '#a335ee', 5: '#ff8000' };
const ITEMS = {
  2: { name: 'Tarnished Militia Blade', info: 'One-Hand Sword', ilvl: 18 },
  3: { name: 'Edge of the Quiet Vale', info: 'One-Hand Sword', ilvl: 33 },
  4: { name: 'Duskforged Greatsword', info: 'Two-Hand Sword', ilvl: 61 },
  5: { name: 'Emberheart, Oath of Ash', info: 'Two-Hand Sword', ilvl: 80 },
};
// the 3D model stand-in: a sword, tip up, drawn about its center, `h` tall; turn = model yaw (squeezes the width)
const MODELS = {
  2: { bw: 6.5, steel: [150, 150, 150], guard: '#6b5a44', guardW: 22, grip: '#4a3220', pom: '#7a6a54', gem: null },
  3: { bw: 7, steel: [170, 182, 200], guard: '#8a96aa', guardW: 26, grip: '#2b3550', pom: '#9aa6ba', gem: '60,140,255' },
  4: { bw: 9.5, steel: [120, 112, 140], guard: '#3a2c4c', guardW: 34, grip: '#251a30', pom: '#5a4870', gem: '190,90,255' },
  5: { bw: 10, steel: [190, 170, 150], guard: '#c8902c', guardW: 38, grip: '#3a1c10', pom: '#e0a840', gem: '255,140,30', glow: true },
};
function drawModel(q, x, y, h, turn = 0, rot = 0, light = 0) {
  if (CURP && CURP.kind !== 'sword' && Math.abs(rot) > 3) return drawKind(CURP.kind, q, x, y, h, turn, light);
  if (CURP && CURP.wep && Math.abs(rot) > 3) return drawWep(CURP.wep, q, x, y, h, turn, rot, light);
  const M = MODELS[q], k = h / 140, cs = Math.cos(turn), sx = Math.max(.07, Math.abs(cs)), sh = .7 + .3 * sx;
  ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(sx * k, k);
  const [r, g, b] = M.steel, bw = M.bw, st = ctx.createLinearGradient(-bw, 0, bw, 0), side = cs >= 0 ? 1 : -1;
  st.addColorStop(0, `rgb(${r * .55 * sh | 0},${g * .55 * sh | 0},${b * .58 * sh | 0})`); st.addColorStop(.5 - .2 * side * (1 - sx), `rgb(${Math.min(255, r * 1.45 * sh) | 0},${Math.min(255, g * 1.45 * sh) | 0},${Math.min(255, b * 1.4 * sh) | 0})`); st.addColorStop(1, `rgb(${r * .4 * sh | 0},${g * .4 * sh | 0},${b * .45 * sh | 0})`);
  ctx.fillStyle = st; ctx.beginPath(); ctx.moveTo(0, -70); ctx.lineTo(bw, -56); ctx.lineTo(bw * .86, 22); ctx.lineTo(-bw * .86, 22); ctx.lineTo(-bw, -56); ctx.closePath(); ctx.fill();
  ctx.fillStyle = 'rgba(0,0,0,.28)'; ctx.fillRect(-1, -52, 2, 70);   // the fuller
  if (M.glow) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const eg = ctx.createLinearGradient(0, -70, 0, 22); eg.addColorStop(0, 'rgba(255,170,60,.85)'); eg.addColorStop(1, 'rgba(255,90,20,.2)'); ctx.fillStyle = eg; ctx.fillRect(-1.6, -60, 3.2, 78); ctx.restore(); }
  const gw = M.guardW; ctx.fillStyle = M.guard; ctx.beginPath(); ctx.roundRect(-gw / 2, 20, gw, 8, 3); ctx.fill(); ctx.fillStyle = 'rgba(255,255,255,.22)'; ctx.fillRect(-gw / 2 + 2, 21, gw - 4, 2);
  if (M.gem) { lglowF(0, 24, 5, M.gem); }
  ctx.fillStyle = M.grip; ctx.fillRect(-3.6, 28, 7.2, 30); ctx.fillStyle = 'rgba(255,255,255,.12)'; for (let i = 0; i < 5; i++) ctx.fillRect(-3.6, 31 + i * 6, 7.2, 1.5);
  ctx.fillStyle = M.pom; ctx.beginPath(); ctx.arc(0, 63, 6, 0, 7); ctx.fill(); ctx.fillStyle = 'rgba(255,255,255,.3)'; ctx.beginPath(); ctx.arc(-1.5, 61.5, 2, 0, 7); ctx.fill();
  if (light > 0) { ctx.globalCompositeOperation = 'lighter'; ctx.globalAlpha = light; ctx.fillStyle = '#fff'; ctx.beginPath(); ctx.moveTo(0, -70); ctx.lineTo(bw, -56); ctx.lineTo(bw * .86, 22); ctx.lineTo(gw / 2, 22); ctx.lineTo(gw / 2, 28); ctx.lineTo(4, 28); ctx.lineTo(4, 69); ctx.lineTo(-4, 69); ctx.lineTo(-4, 28); ctx.lineTo(-gw / 2, 28); ctx.lineTo(-gw / 2, 22); ctx.lineTo(-bw * .86, 22); ctx.lineTo(-bw, -56); ctx.closePath(); ctx.fill(); }
  ctx.restore();
}
function lglowF(x, y, r, rgb) { const g = ctx.createRadialGradient(x, y, 0, x, y, r); g.addColorStop(0, '#fff'); g.addColorStop(.35, `rgb(${rgb})`); g.addColorStop(1, `rgba(${rgb},.6)`); ctx.fillStyle = g; ctx.beginPath(); ctx.arc(x, y, r, 0, 7); ctx.fill(); }
// the icon stand-in (the game's square item icon, its quality border drawn by whoever uses it)
const ICONS = {};
function iconCanvas(q, kind = 'sword') {
  const key = q + kind; if (ICONS[key]) return ICONS[key]; const c = document.createElement('canvas'); c.width = c.height = 128; const g = c.getContext('2d'), keep = ctx;
  const bg = g.createRadialGradient(54, 50, 4, 64, 64, 96); const hue = { 2: ['#3c4a2e', '#10160c'], 3: ['#2c3e5c', '#0a1020'], 4: ['#3e2a58', '#120a1c'], 5: ['#6a3a14', '#1c0c04'] }[q];
  bg.addColorStop(0, hue[0]); bg.addColorStop(1, hue[1]); g.fillStyle = bg; g.fillRect(0, 0, 128, 128);
  ctx = g; try { if (kind === 'helm') drawHelm(q, 64, 68, 92); else if (kind === 'ring') drawRingItem(q, 64, 60, 78); else drawModel(q, 64, 64, 150, 0, Math.PI / 4); } finally { ctx = keep; }
  const sh = g.createLinearGradient(0, 0, 0, 128); sh.addColorStop(0, 'rgba(255,255,255,.14)'); sh.addColorStop(.45, 'rgba(255,255,255,0)'); sh.addColorStop(1, 'rgba(0,0,0,.35)'); g.fillStyle = sh; g.fillRect(0, 0, 128, 128);
  g.strokeStyle = 'rgba(0,0,0,.8)'; g.lineWidth = 6; g.strokeRect(3, 3, 122, 122);
  return (ICONS[key] = c);
}
function drawIcon(q, x, y, s, a = 1, border = true, kind = 'sword') {
  const c = iconCanvas(q, kind); ctx.save(); ctx.globalAlpha *= a; ctx.beginPath(); ctx.roundRect(x - s / 2, y - s / 2, s, s, s * .08); ctx.save(); ctx.clip(); ctx.drawImage(c, x - s / 2, y - s / 2, s, s); ctx.restore();
  if (border) { ctx.lineWidth = Math.max(1.5, s * .05); ctx.strokeStyle = QHEX[q]; ctx.stroke(); }
  ctx.restore();
}

// more test items (content, used by B's item-type moments): a helmet and a ring, drawn about their center, `h` tall
function drawHelm(q, x, y, h, rot = 0, light = 0) {
  const k = h / 100, M = { 2: ['#8a8f96', '#4a4e54'], 3: ['#9fb0c8', '#46566e'], 4: ['#6a5a86', '#2c2238'], 5: ['#d8a84a', '#6a4414'] }[q];
  ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(k, k);
  const g = ctx.createLinearGradient(-40, -50, 40, 50); g.addColorStop(0, M[0]); g.addColorStop(.55, M[1]); g.addColorStop(1, '#16141a');
  ctx.fillStyle = g; ctx.beginPath(); ctx.moveTo(-38, 40); ctx.lineTo(-40, -6); ctx.bezierCurveTo(-40, -44, -20, -52, 0, -52); ctx.bezierCurveTo(20, -52, 40, -44, 40, -6); ctx.lineTo(38, 40); ctx.lineTo(16, 50); ctx.lineTo(-16, 50); ctx.closePath(); ctx.fill(); ctx.strokeStyle = `rgba(${QL[q]},.55)`; ctx.lineWidth = 2; ctx.stroke();
  ctx.fillStyle = 'rgba(0,0,0,.85)'; ctx.fillRect(-28, -6, 56, 7); ctx.fillRect(-3, 1, 6, 30);   // the visor slit and nose guard gap
  ctx.fillStyle = 'rgba(255,255,255,.28)'; ctx.beginPath(); ctx.ellipse(-16, -30, 9, 14, -.5, 0, 7); ctx.fill();
  ctx.fillStyle = M[0]; ctx.fillRect(-4, -60, 8, 14); ctx.fillStyle = `rgb(${QC[q]})`; ctx.beginPath(); ctx.arc(0, -20, 4.5, 0, 7); ctx.fill();
  if (light > 0) { ctx.globalCompositeOperation = 'lighter'; ctx.globalAlpha = light; ctx.fillStyle = '#fff'; ctx.beginPath(); ctx.moveTo(-38, 40); ctx.lineTo(-40, -6); ctx.bezierCurveTo(-40, -44, -20, -52, 0, -52); ctx.bezierCurveTo(20, -52, 40, -44, 40, -6); ctx.lineTo(38, 40); ctx.lineTo(16, 50); ctx.lineTo(-16, 50); ctx.closePath(); ctx.fill(); }
  ctx.restore(); }
function drawRingItem(q, x, y, h, rot = 0, light = 0) {
  const k = h / 60; ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(k, k);
  ctx.lineWidth = 7; const g = ctx.createLinearGradient(-24, -24, 24, 24); g.addColorStop(0, '#ffe7a0'); g.addColorStop(.5, '#b8862c'); g.addColorStop(1, '#ffe08a'); ctx.strokeStyle = g;
  ctx.beginPath(); ctx.ellipse(0, 6, 22, 22, 0, 0, 7); ctx.stroke(); lglowF(0, -18, 8, QC[q]);
  if (light > 0) { ctx.globalCompositeOperation = 'lighter'; ctx.globalAlpha = light; ctx.strokeStyle = '#fff'; ctx.beginPath(); ctx.ellipse(0, 6, 22, 22, 0, 0, 7); ctx.stroke(); }
  ctx.restore(); }

const SPOT = { x: 860, y: 300 }, HOLD = { 2: 3.0, 3: 4.0, 4: 5.0, 5: 6.5 };
const OPTS = {};
const HQ = { 2: 76, 3: 104, 4: 124, 5: 140 }, NFS = { 2: 18, 3: 20, 4: 21, 5: 24 };
function namePlain(q, x, y, st, from, sc = 1) { const u = clamp((st.age - from) / .3); if (u <= 0) return; const a = u * fadeOf(st), off = (1 - eOut(u)) * 10;
  const it = ITEMS[q]; txt(it.name, x, y + off, `${Math.round(NFS[q] * (sc < 1 ? .9 : 1))}px ${MORPH}`, QHEX[q], 'center', a); txt(`${it.info}  ·  item level ${it.ilvl}`, x, y + 19 * sc + off, `${sc < 1 ? 11 : 12}px ${FRIZ}`, '#ccc2ad', 'center', a * .9); }
// the model tinted (hot metal, silhouette): drawn offscreen at 2x, tinted source-atop, then placed
const TC = document.createElement('canvas'); TC.width = TC.height = 720;
let TINTING = false;   // the light goes on the item itself, not on an icon's black edge or its shadow: lit, those draw a pale line around it
function tintModel(q, x, y, h, turn, rot, rgb, amt, light = 0, alpha = 1, soft = 0) { const g = TC.getContext('2d'); g.setTransform(2, 0, 0, 2, 0, 0); g.clearRect(0, 0, 360, 360); const keep = ctx; ctx = g;
  TINTING = true; try { drawModel(q, 180, 180, h, turn, rot, light); } finally { ctx = keep; TINTING = false; }
  if (amt > 0) { g.globalCompositeOperation = 'source-atop'; g.fillStyle = `rgba(${rgb},${amt})`; g.fillRect(0, 0, 360, 360); g.globalCompositeOperation = 'source-over'; }
  if (soft) { const m = g.createLinearGradient(0, 180 + h * (.5 - soft * 1.7), 0, 180 + h * (.5 - soft * .3)); for (const u of [0, .25, .5, .75, 1]) m.addColorStop(u, `rgba(0,0,0,${u * u * (3 - 2 * u)})`); g.globalCompositeOperation = 'destination-in'; g.fillStyle = m; g.fillRect(0, 0, 360, 360); g.globalCompositeOperation = 'source-over'; }   // only the low part, fading in over a long stretch
  ctx.save(); ctx.globalAlpha *= alpha; ctx.drawImage(TC, x - 180, y - 180, 360, 360); ctx.restore(); }
// a column of light in the current fill, brightest down its middle, with no hard sides: slices under a bell curve, same light in all
function softColumn(x, y, w, h) { const T = ctx.getTransform(), px = 1 / T.a, a0 = ctx.globalAlpha, l = Math.round((x - w) * T.a + T.e), r = Math.round((x + w) * T.a + T.e), st = Math.max(1, Math.round((r - l) / 48)); for (let i = l; i < r; i += st) { const u = ((i + st / 2 - T.e) * px - x) / w; if (Math.abs(u) >= 1) continue; ctx.globalAlpha = a0 * Math.pow(1 - u * u, 2); ctx.fillRect((i - T.e) * px, y, st * px, h); } ctx.globalAlpha = a0; }
function ellipseRing(x, y, rx, ry, w, a, rgb) { if (a <= 0 || rx < 1) return; ctx.save(); if (CURP && CURP.behind) CURP.behind(); ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(${rgb},${a})`; ctx.lineWidth = w; ctx.beginPath(); ctx.ellipse(x, y, rx, ry, 0, 0, 7); ctx.stroke(); ctx.strokeStyle = `rgba(255,255,255,${a * .5})`; ctx.lineWidth = Math.max(.6, w * .35); ctx.stroke(); ctx.restore(); }
function defSound(id, q, fn) { SOUNDS[id] = [fn, TIER_LOUD[q]]; }
// the stuck item: tip at (tx, ty), leaning by `lean` from point-down; clipped at the ground line
// how much of the weapon's low end is hidden in the ground: nothing any more (it was 9 or 13 px until the name came in)
const HIDE = px => 0;
function stuck(q, tx, ty, h, lean, light, sink = 0, turn = 0) { const rot = Math.PI + lean, cx = tx - Math.sin(rot) * h / 2, cy = ty + Math.cos(rot) * h / 2 + sink;
  drawModel(q, cx, cy, h, turn, rot, light); }


const HEAT = [[1, [255, 250, 235]], [.78, [255, 222, 140]], [.55, [255, 160, 60]], [.32, [230, 80, 28]], [.12, [140, 30, 12]], [0, [60, 12, 6]]];
function heatRGB(T) { T = clamp(T); for (let i = 1; i < HEAT.length; i++) { const [t1, c1] = HEAT[i - 1], [t0, c0] = HEAT[i]; if (T >= t0) { const k = (T - t0) / (t1 - t0); return `${c0[0] + (c1[0] - c0[0]) * k | 0},${c0[1] + (c1[1] - c0[1]) * k | 0},${c0[2] + (c1[2] - c0[2]) * k | 0}`; } } return '60,12,6'; }
function R10parts() { const P = [];
  return { P, add(p) { P.push(Object.assign({ vx: 0, vy: 0, g: 0, drag: 0, age: 0, life: 1, s: 2, heat: 1, cool: 1, kind: 'spark', ph: rnd(0, 6), rot: 0, vr: 0 }, p)); },
    step(dt, onLand) { for (const p of P) { if (p.delay > 0) { p.delay -= dt; continue; } p.age += dt; const d = Math.exp(-p.drag * dt); p.vx *= d; p.vy = p.vy * d + p.g * dt;
        if (p.wob) p.vx += Math.sin(p.age * 3 + p.ph) * p.wob * dt; p.x += p.vx * dt; p.y += p.vy * dt; p.rot += p.vr * dt;
        if (p.land !== undefined && p.vy > 0 && p.y >= p.land) { if (p.kind === 'chunk' && p.vy > 120) { p.vy *= -.3; p.vx *= .5; p.y = p.land; p.vr *= .5; } else { p.y = p.land; if (onLand) onLand(p); p.age = p.life; } } }
      for (let i = P.length - 1; i >= 0; i--) if (P[i].age >= P[i].life) P.splice(i, 1); },
    draw(f) { for (const p of P) if (p.kind === 'dust' && !(p.delay > 0)) { const k = p.age / p.life, r = p.s * (.6 + .9 * k), a = (p.a || .3) * Math.sin(Math.PI * k) * f; const g = ctx.createRadialGradient(p.x, p.y, 0, p.x, p.y, r); g.addColorStop(0, `rgba(${p.rgb || '34,24,18'},${a})`); g.addColorStop(1, `rgba(${p.rgb || '34,24,18'},0)`); ctx.fillStyle = g; ctx.beginPath(); ctx.arc(p.x, p.y, r, 0, 7); ctx.fill(); }
      for (const p of P) if (p.kind === 'chunk' && !(p.delay > 0)) { const k = p.age / p.life, a = f * (1 - clamp((k - .8) / .2)); ctx.save(); ctx.globalAlpha = a; ctx.translate(p.x, p.y); ctx.rotate(p.rot); ctx.fillStyle = p.c || '#1d1410'; ctx.beginPath(); ctx.moveTo(-p.s, -p.s * .5); ctx.lineTo(p.s * .3, -p.s * .8); ctx.lineTo(p.s, p.s * .2); ctx.lineTo(-p.s * .2, p.s * .7); ctx.closePath(); ctx.fill(); ctx.restore();
          if (p.hot) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(p.x, p.y, p.s * 2.2, heatRGB(.6 * (1 - k)), .5 * a * (1 - k)); ctx.restore(); } }
      ctx.save(); ctx.globalCompositeOperation = 'lighter';
      for (const p of P) { if (p.delay > 0 || p.kind === 'dust' || p.kind === 'chunk') continue; const k = p.age / p.life;
        if (p.kind === 'glint') { const u = clamp(p.age / (p.life * .3)), s2 = u < 1 ? Math.max(0, eBack(u)) : 1; lglint(p.x, p.y, p.s * s2 * (1 - clamp((k - .55) / .45)), p.rot + p.age * 1.6, f * (1 - clamp((k - .5) / .5)), p.rgb || '255,215,130'); continue; }
        const T = p.heat * Math.pow(1 - k, p.cool), rgb = p.rgb || heatRGB(T), a = f * (p.kind === 'ember' ? Math.sin(Math.PI * Math.min(1, k * 1.15)) * (.7 + .3 * Math.sin(p.age * 30 + p.ph)) : 1 - k * k), s = p.s * (p.rgb ? 1 - .5 * k : .55 + .45 * T);
        const sp = Math.hypot(p.vx, p.vy); if (sp > 120 && p.kind !== 'ember') { const L = Math.min(34, sp * .035); lstreak(p.x - p.vx / sp * L, p.y - p.vy / sp * L, p.x, p.y, s * 1.6, a * .7, rgb); }
        lglow(p.x, p.y, s * 4.2, rgb, a * .4); lglow(p.x, p.y, s * 1.3, p.rgb ? '255,255,255' : heatRGB(Math.min(1, T + .25)), a); }
      ctx.restore(); } }; }
function R10name(x, ny, sc, u, f, out, q = 5, NC) { if (CURP) { CURP.nameOn(u, f); return; } if (u <= 0) return; const a = u * f, off = (1 - eOut(u)) * 10; ny += off;
  ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.save(); ctx.translate(x, ny - 6); ctx.scale(1, .22); lglow(0, 0, 150 * sc, NC ? NC[0] : '255,120,30', .25 * a); ctx.restore(); ctx.restore();
  ctx.save(); ctx.globalAlpha = u; namePlain(q, x, ny, { age: 9, out }, 0, sc); ctx.restore();
  const hl = ctx.createLinearGradient(x - 130 * sc, 0, x + 130 * sc, 0); hl.addColorStop(0, `rgba(${NC ? NC[0] : '255,128,0'},0)`); hl.addColorStop(.5, `rgba(${NC ? NC[1] : '255,190,110'},${.8 * a})`); hl.addColorStop(1, `rgba(${NC ? NC[0] : '255,128,0'},0)`); ctx.fillStyle = hl; ctx.fillRect(x - 130 * sc, ny + 6 * sc, 260 * sc, 1.5); }
const popIn = ht => { const u = clamp(ht / .34); return u < .6 ? lerp(1.28, .96, eOut(u / .6)) : lerp(.96, 1, (u - .6) / .4); };   // today's item pop
function shakeOf(sh, t) { if (!sh) return [0, 0]; const k = t - sh.t, a = sh.a * Math.exp(-k * sh.k); return [a * .6 * Math.sin(k * 61), a * Math.cos(k * 47)]; }
function fullFlash(a, rgb = '255,255,255') { if (a <= 0) return; ctx.fillStyle = `rgba(${rgb},${a})`; ctx.fillRect(-VW, -VH, VW * 3, VH * 3); }
function dimAll(a) { if (a > 0) { ctx.fillStyle = `rgba(4,3,8,${a})`; ctx.fillRect(-VW, -VH, VW * 3, VH * 3); } if (CURP && CURP.late && CURP.n >= 0) drawBack(CURP); }   // the style's backdrop goes over the dim, under the landing's light
function boltPath(x0, y0, x1, y1, rough, n = 5) { let pts = [[x0, y0], [x1, y1]];
  for (let k = 0; k < n; k++) { const np = []; for (let i = 0; i < pts.length - 1; i++) { const [ax, ay] = pts[i], [bx, by] = pts[i + 1], len = Math.hypot(bx - ax, by - ay); np.push([ax, ay], [(ax + bx) / 2 + rnd(-1, 1) * len * rough, (ay + by) / 2 + rnd(-.15, .15) * len * rough]); } np.push(pts[pts.length - 1]); pts = np; } return pts; }
function skyBase(q, x, y, o) { const sc = o.lanes ? .8 : 1, h = HQ[q] * sc, bite = (q >= 4 ? 17 : 11) * sc, yL = y + h / 2 - bite; return { sc, h, bite, yL, tx: x, ty: yL + bite, side: o.third ? .42 : o.side ? .6 : 1, PS: R10parts(), FY: .24, st: { age: 0, out: -1, dead: false } }; }
function skyLife(B, dt0, hit, q) { const st = B.st; if (hit !== undefined && st.out < 0 && !STAY() && st.age > hit + .5 + HOLD[q]) st.out = 0; if (st.out >= 0) { st.out += dt0; if ((st.out > .55 && !B.PS.P.length) || st.out > 3) st.dead = true; } }
const skyFade = st => st.out >= 0 ? 1 - eIn(clamp(st.out / .5)) : 1;
OPTS.XBi = { q: 5, name: 'Ember burst + the name ignites', desc: '<b>The name ignites.</b> The ember burst you liked, unchanged until the name. Then the name burns in from left to right like a lit fuse: a hot white-gold head runs along it, the letters behind it glow and cool to Legendary orange, and tiny embers lift off them. The item type fades in once it has burned through. Only Legendaries get this.<br><br><b>Ember burst.</b> The build-up and the slam you like, no shake. Then the beam cuts out and only the burnt ring smoulders in the dark around one point of light. Then one release: a crisp burst of sharp glowing embers, gold cooling to deep orange, one clean ring along the ground, and the sword revealed inside. A few embers rise afterwards.<br><br><b>Sky beam (the build-up).</b> No meteor. A ring of golden light draws itself on the ground around the spot and starts to tighten; motes of light are pulled in toward it and a hairline of light comes down from above, aiming. As the ring closes, time slows. Then the beam slams down: a column of light the full height of the screen, a white-gold flash, a shockwave along the ground blowing dust and sparks outward, and the sword is standing in the column as it narrows to a thread and fades. It settles in a ring burnt into the ground, its molten edge cooling, gold motes drifting up.',
  make(q, x, y, o) {
    const sc = o.lanes ? .8 : 1, h = 140 * sc, HR = h * 1.15, bite = 17 * sc, yL = y + h / 2 - bite, tx = x, ty = yL + bite, side = o.side ? .6 : 1, st = { age: 0, out: -1, dead: false };
    const PS = R10parts(), FY = .24, RA = 230 * sc * side, RZ = 34 * sc, GOLDB = '255,214,120';
    const T = { draw: .12, close: .62, slowB: .84 }; T.hit = T.slowB + .04;
    const slowNow = t => st.hit === undefined && t >= T.close && t < T.slowB ? .3 : 1;
    const ringR = t => { if (t < T.draw) return RA; const u = clamp((t - T.draw) / (T.hit - T.draw)); return lerp(RA, RZ, u * .35 + eIn(u) * .65); };
    const CUT = .22, REL = .62; const EMB = [];
    function release() { st.rel = st.age; for (let i = 0; i < 92; i++) { const an = rnd(0, 6.283), cls = i < 7 ? 2 : i < 32 ? 1 : 0, big = cls === 2 ? 0 : cls === 1 ? .3 : 1, v = (cls === 2 ? rnd(380, 620) : cls === 1 ? rnd(320, 800) : rnd(260, 1000)) * sc * side ** .4; EMB.push({ x: tx, y: yL - HR * .4, vx: Math.cos(an) * v, vy: Math.sin(an) * v * .72 - rnd(40, 140) * sc, cls, s: (cls === 2 ? rnd(5, 7) : cls === 1 ? rnd(2.4, 3.6) : rnd(.8, 1.5)) * sc, life: cls === 2 ? rnd(1, 1.4) : cls === 1 ? rnd(.7, 1.1) : rnd(.45, .8), age: 0, d: rnd(0, .04), up: Math.random() < .3 }); } }
    function slam() { const t = st.age; st.hit = t; }
    function slamOld() { const t = st.age;
      for (let i = 0; i < 90; i++) { const a = rnd(0, 6.28), v = rnd(300, 950) * sc; PS.add({ x: tx + Math.cos(a) * RZ, y: yL + Math.sin(a) * RZ * FY, vx: Math.cos(a) * v, vy: Math.sin(a) * v * FY - rnd(40, 180), g: 900, drag: 2, s: rnd(1.5, 2.8) * sc, life: rnd(.5, 1), heat: 1, cool: rnd(.8, 1.2), land: yL + Math.sin(a) * 40 * sc * FY + rnd(0, 10) }); }
      for (let i = 0; i < 18; i++) { const a = rnd(0, 6.28); PS.add({ kind: 'dust', x: tx + Math.cos(a) * RZ * 1.4, y: yL + Math.sin(a) * RZ * FY, vx: Math.cos(a) * rnd(260, 480) * sc, vy: Math.sin(a) * 60 - rnd(0, 30), drag: 2.2, s: rnd(26, 42) * sc, life: rnd(1, 1.6), a: .34 }); }
      for (let i = 0; i < 10; i++) PS.add({ kind: 'glint', x: tx + rnd(-60, 60) * sc, y: yL - rnd(40, 300) * sc, life: .5, delay: .05 + i * .06, s: rnd(14, 22) * sc, rot: rnd(-.4, .4) }); }
    const fade = () => st.out >= 0 ? 1 - eIn(clamp(st.out / .5)) : 1;
    return { get done() { return st.dead; },
      cam() { return null; },
      update(dt0) { const dt = dt0 * slowNow(st.age); st.age += dt; const t = st.age;
        if (st.hit === undefined && t > T.draw) { st.mc = (st.mc || 0) + dt * 40; while (st.mc >= 1) { st.mc--; const a = rnd(0, 6.28), r = ringR(t) * rnd(1.15, 1.8); PS.add({ x: tx + Math.cos(a) * r, y: yL + Math.sin(a) * r * FY, vx: -Math.cos(a) * r * 2.2, vy: -Math.sin(a) * r * FY * 2.2, drag: 0, s: rnd(.9, 1.5) * sc, life: .3, rgb: GOLDB }); } }
        if (st.hit === undefined && t >= T.hit) slam();
        if (st.hit !== undefined && st.rel === undefined && t - st.hit >= REL) release();
        for (const p of EMB) { if (st.rel === undefined) break; if (p.d > 0) { p.d -= dt; continue; } p.age += dt; p.vx *= Math.exp(-2.9 * dt); p.vy = p.vy * Math.exp(-2.9 * dt) + (p.up && p.age > .25 ? -120 : 170) * sc * dt; if (p.up && p.age > .25) p.life = Math.max(p.life, 1.6); p.x += p.vx * dt; p.y += p.vy * dt; }
        if (st.rel !== undefined && st.out < 0) { st.em = (st.em || 0) + dt * 7; while (st.em >= 1) { st.em--; const a = rnd(0, 6.28), r = rnd(6, 46) * sc; PS.add({ kind: 'ember', x: tx + Math.cos(a) * r, y: yL + Math.sin(a) * r * FY, vx: rnd(-6, 6), vy: -rnd(22, 50), drag: .5, g: -8, wob: 20, s: rnd(1.4, 2.6) * sc, life: rnd(2.2, 3.4), heat: rnd(.6, .85), cool: .8 }); }
          st.gl = 0; if (false) { PS.add({ kind: 'glint', x: tx + rnd(-5, 5) * sc, y: yL - HR * rnd(.55, .9), life: .7, s: rnd(14, 20) * sc, rot: rnd(-.4, .4) }); } }
        if (st.fuse && st.fuse.on) { st.fe = (st.fe || 0) + dt * 55; while (st.fe >= 1) { st.fe--; PS.add({ kind: 'ember', x: st.fuse.x - rnd(0, 26) * sc, y: st.fuse.y - rnd(4, 18) * sc, vx: rnd(-12, 12), vy: -rnd(30, 75) * sc, drag: .8, g: -12, wob: 18, s: rnd(.8, 1.6) * sc, life: rnd(.5, 1), heat: rnd(.75, .95), cool: 1 }); } }
        PS.step(dt);
        if (st.hit !== undefined && st.out < 0 && !STAY() && t > st.hit + REL + .8 + HOLD[5] + 1) st.out = 0;
        if (st.out >= 0) { st.out += dt0; if ((st.out > .55 && !PS.P.length) || st.out > 3) st.dead = true; } },
      draw() { const t = st.age, f = fade(), ht = st.hit !== undefined ? t - st.hit : -1, slow = slowNow(t) < 1;
        dimAll((.55 * clamp(t / .25) + (slow || (ht >= CUT && ht < REL) ? .15 : 0)) * (ht >= 0 ? 1 - clamp((ht - REL - 1.6) / .5) : 1) * f);
        ctx.save(); ctx.globalAlpha = f;
        // before: the ring drawing itself and tightening, the aiming hairline, the sky opening
        if (ht < 0 && t > .04) { const r = ringR(t), dr = clamp((t - .04) / T.draw), u = clamp((t - T.draw) / (T.hit - T.draw)); ctx.save(); ctx.globalCompositeOperation = 'lighter';
          ctx.save(); ctx.translate(tx, yL); ctx.scale(1, FY); lglow(0, 0, r * 1.1, '255,190,90', .14 + .3 * u); ctx.restore();
          ctx.lineCap = 'round'; for (const [w, a, col] of [[9 * sc, .25, '255,170,70'], [3 * sc, .8, GOLDB], [1.2 * sc, .9, '255,255,240']]) { ctx.strokeStyle = `rgba(${col},${a * (.8 + .2 * Math.sin(t * 30))})`; ctx.lineWidth = w; ctx.beginPath(); ctx.ellipse(tx, yL, r, r * FY, 0, -Math.PI / 2, -Math.PI / 2 + 6.283 * dr); ctx.stroke(); }
          for (let k = 0; k < 6; k++) { const a = -Math.PI / 2 + 6.283 * dr * ((k / 6 + t * .9) % 1); lglint(tx + Math.cos(a) * r, yL + Math.sin(a) * r * FY, 9 * sc, t * 3, .8, GOLDB); }
          const hl = .15 + .55 * u * u; const g = ctx.createLinearGradient(0, -VH, 0, yL); g.addColorStop(0, `rgba(255,230,170,${hl})`); g.addColorStop(1, `rgba(255,210,130,${hl * .6})`); ctx.fillStyle = g; ctx.fillRect(tx - (1.5 + 2 * u) * sc, -VH, (3 + 4 * u) * sc, yL + VH); const g2 = ctx.createLinearGradient(tx - 14 * sc, 0, tx + 14 * sc, 0); g2.addColorStop(0, 'rgba(255,190,90,0)'); g2.addColorStop(.5, `rgba(255,190,90,${hl * .25})`); g2.addColorStop(1, 'rgba(255,190,90,0)'); ctx.fillStyle = g2; ctx.fillRect(tx - 14 * sc, -VH, 28 * sc, yL + VH);
          lglow(tx, -20, (120 + 200 * u) * sc, '255,200,120', .2 + .4 * u); ctx.restore(); }
        // after: the burnt ring
        if (ht >= 0) { const rk0 = st.rel !== undefined ? t - st.rel : -1, bra = rk0 < 0 ? 1 : 0; ctx.save(); ctx.globalAlpha *= bra; const rk = rk0, cool = rk < 0 ? .55 + .15 * Math.sin(t * 9) * Math.sin(t * 5.3) : Math.exp(-rk * .7), R = RZ + 46 * sc * Math.min(1, eOut(ht * 2)), fl = .9 + .1 * Math.sin(t * 13) * Math.sin(t * 7.3);
          ctx.save(); ctx.translate(tx, yL); ctx.scale(1, FY); ctx.strokeStyle = 'rgba(6,3,2,.8)'; ctx.lineWidth = 34 * sc; ctx.beginPath(); ctx.arc(0, 0, R, 0, 7); ctx.stroke(); const sg = ctx.createRadialGradient(0, 0, 0, 0, 0, R * 1.9); sg.addColorStop(0, 'rgba(10,5,3,.35)'); sg.addColorStop(1, 'rgba(10,5,3,0)'); ctx.fillStyle = sg; ctx.beginPath(); ctx.arc(0, 0, R * 1.9, 0, 7); ctx.fill();
          ctx.globalCompositeOperation = 'lighter'; ctx.strokeStyle = `rgba(${heatRGB(.4 + .55 * cool)},${(.45 + .5 * cool) * fl})`; ctx.lineWidth = (4 + 8 * cool) * sc; ctx.stroke(); ctx.strokeStyle = `rgba(255,240,200,${.6 * cool})`; ctx.lineWidth = 2 * sc; ctx.beginPath(); ctx.arc(0, 0, R, 0, 7); ctx.stroke(); lglow(0, 0, R * 1.3, heatRGB(.3 + .5 * cool), .45 * (.35 + .65 * cool)); ctx.restore(); ctx.restore();
          ctx.save(); ctx.globalCompositeOperation = 'lighter'; const rk2 = st.rel !== undefined ? t - st.rel : -1; if (rk2 >= 0) lglow(x, y - h * .1, 120 * sc, '255,150,60', .3 * Math.exp(-rk2 * .8) + .12);
          if (rk2 >= 0 && rk2 < .65) { const u = rk2 / .65, rr = RZ + 210 * sc * side ** .5 * eOut(u); ellipseRing(tx, yL, rr, rr * FY, 14 * (1 - u) + 2, .35 * (1 - u), '255,150,50'); ellipseRing(tx, yL, rr, rr * FY, 6 * (1 - u) + 1.2, (1 - u), '255,215,130'); }
          if (rk2 < 0 && ht >= CUT) { const k = (ht - CUT) / (REL - CUT), pu = .85 + .15 * Math.sin(t * 40); lglow(tx, yL - HR * .4, (5 + 7 * k * k) * sc, '255,252,240', pu); lglow(tx, yL - HR * .4, (22 + 30 * k * k) * sc, '255,185,80', (.4 + .4 * k) * pu); }
          if (rk2 >= 0) { const bx = tx, by = yL - HR * .4, gr = eOut(Math.min(1, rk2 / .1)), bk = Math.exp(-rk2 * 4.5); lglow(bx, by, 400 * sc * gr, '255,115,30', .5 * bk); lglow(bx, by, 230 * sc * gr, '255,175,65', .85 * bk); lglow(bx, by, 80 * sc * gr, '255,235,170', Math.min(1, 1.1 * bk)); lglow(bx, by, 34 * sc, '255,252,240', Math.exp(-rk2 * 9));
            lglow(tx, yL - HR * .45, 95 * sc, '255,150,55', .38 * Math.min(1, rk2 * 3)); lglow(tx, yL - HR * .2, 55 * sc, '255,190,90', .22 * Math.min(1, rk2 * 3) * (.85 + .15 * Math.sin(t * 3))); } ctx.restore(); }
        PS.draw(f);
        // the ember burst: sharp bright cores, short tails, gold cooling to deep orange, dark space between
        if (st.rel !== undefined) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; for (const p of EMB) { if (p.d > 0) continue; const k = p.age / p.life; if (k >= 1) continue; const c = k < .07 ? '255,240,200' : k < .35 ? '255,196,85' : k < .7 ? '255,138,40' : '215,75,20', cc = k < .07 ? '255,252,240' : k < .35 ? '255,232,160' : k < .7 ? '255,190,100' : '250,130,60', a = (1 - k * k) * f, sp = Math.hypot(p.vx, p.vy), r = p.s * (1 - k * .45);
            if (sp > 60) { const L = Math.min(26 * sc, sp * .04); lstreak(p.x - p.vx / sp * L, p.y - p.vy / sp * L, p.x, p.y, r * 1.3, a * .8, c); } lglow(p.x, p.y, r * (p.cls === 2 ? 4.5 : 3.2), c, a * (p.cls === 2 ? .6 : .45)); ctx.fillStyle = `rgba(${cc},${a.toFixed(3)})`; ctx.beginPath(); ctx.arc(p.x, p.y, r, 0, 6.283); ctx.fill(); } ctx.restore(); }
        const rs = st.rel !== undefined ? t - st.rel : -1;
        if (rs >= 0) { const ht = rs, hp = HR * popIn(ht), turn = .22 * Math.sin(ht * .8), heat = Math.exp(-ht * 1.2); stuck(5, tx, ty, hp, 0, 0, 0, turn);
          if (heat > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.beginPath(); ctx.rect(tx - 300, -800, 600, ty + 800 - HIDE(17 * sc) + .5); ctx.clip(); tintModel(5, tx, ty - hp / 2, hp, turn, Math.PI, '255,235,180', .9, 0, heat * .8); ctx.restore(); } }
        // the beam: full width at the slam, narrowing to a thread, gone by 1.8 s
        if (ht >= 0 && ht < CUT + .05) { const u = ht < .1 ? 0 : eOut(clamp((ht - .1) / .4)), w = lerp(150, 60, u) * sc * side ** .3, a = ht < CUT ? 1 : 1 - clamp((ht - CUT) / .05); ctx.save(); ctx.globalCompositeOperation = 'lighter';
          for (const [ww, col, aa] of [[w * 2.4, '255,170,70', .25], [w, '255,214,130', .55], [w * .35, '255,250,235', .95]]) { const g = ctx.createLinearGradient(tx - ww / 2, 0, tx + ww / 2, 0); g.addColorStop(0, `rgba(${col},0)`); g.addColorStop(.5, `rgba(${col},${aa * a})`); g.addColorStop(1, `rgba(${col},0)`); ctx.fillStyle = g; ctx.fillRect(tx - ww / 2, -VH, ww, yL + VH); }
          ctx.save(); ctx.translate(tx, yL); ctx.scale(1, FY); lglow(0, 0, (w * 1.6 + 40 * sc), '255,230,170', .9 * a); ctx.restore(); ctx.restore(); }
        ctx.restore();
        if (ht >= 0 && ht < .2) fullFlash(.4 * (ht < .05 ? 1 : 1 - eOut((ht - .05) / .15)), '255,246,222');
        if (rs >= 0 && rs < .16) fullFlash(.22 * (rs < .04 ? 1 : 1 - eOut((rs - .04) / .12)), '255,220,160');
        if (rs >= .45 && CURP) { CURP.nameOn(1, f); st.fuse = CURP.fuse; } else if (rs >= .45) { // the name: a lit fuse from left to right
          const ny = yL + 62 * sc, it = ITEMS[5], font = `${Math.round(NFS[5] * (sc < 1 ? .9 : 1))}px ${MORPH}`; ctx.save(); ctx.font = font; const W = ctx.measureText(it.name).width, x0 = x - W / 2, dur = clamp(W / 330, .55, 1.1), k = clamp((rs - .45) / dur), fx = x0 + W * k, burning = k < 1;
          st.fuse = { on: burning && st.out < 0, x: fx, y: ny };
          // the warm wash under the name and the underline, lit as far as the fuse
          ctx.globalCompositeOperation = 'lighter'; ctx.save(); ctx.translate(x, ny - 6); ctx.scale(1, .22); lglow(0, 0, 150 * sc, '255,120,30', .25 * f * k); ctx.restore();
          ctx.globalCompositeOperation = 'source-over'; ctx.beginPath(); ctx.rect(x0 - 8, ny - 40 * sc, fx - x0 + 8, 60 * sc); ctx.clip();
          ctx.globalAlpha = f; ctx.textAlign = 'center'; ctx.textBaseline = 'middle'; ctx.fillStyle = QHEX[5]; ctx.fillText(it.name, x, ny);
          if (burning || rs - .45 - dur < .4) { const cool = burning ? 0 : (rs - .45 - dur) / .4, g = ctx.createLinearGradient(fx - 70 * sc, 0, fx, 0); g.addColorStop(0, 'rgba(255,200,110,0)'); g.addColorStop(.7, `rgba(255,225,150,${.75 * (1 - cool)})`); g.addColorStop(1, `rgba(255,250,235,${1 - cool})`); ctx.fillStyle = g; ctx.fillText(it.name, x, ny); }
          ctx.restore();
          const hl = ctx.createLinearGradient(x - 130 * sc, 0, x + 130 * sc, 0); hl.addColorStop(0, 'rgba(255,128,0,0)'); hl.addColorStop(.5, `rgba(255,190,110,${.8 * f})`); hl.addColorStop(1, 'rgba(255,128,0,0)'); ctx.save(); ctx.beginPath(); ctx.rect(x - 130 * sc, ny, Math.max(0, fx - x + 130 * sc), 20 * sc); ctx.clip(); ctx.fillStyle = hl; ctx.fillRect(x - 130 * sc, ny + 6 * sc, 260 * sc, 1.5); ctx.restore();
          if (burning) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const fl = .8 + .2 * Math.sin(t * 47); lglow(fx, ny, 22 * sc, '255,160,60', .6 * fl * f); lglow(fx, ny, 8 * sc, '255,250,230', fl * f); ctx.restore(); }
          const ia = clamp((rs - .45 - dur + .05) / .35) * f; if (ia > 0) txt(`${it.info}  ·  item level ${it.ilvl}`, x, ny + 19 * sc, `${sc < 1 ? 11 : 12}px ${FRIZ}`, '#ccc2ad', 'center', ia * .9); } } };
  } };
defSound('XBi', 5, () => { const close = .62, hit = close + .22 / .3 + .04;
  tone(196, hit - .1, .025, 'sine', .1, 1.12, .5); tone(293.66, hit - .3, .015, 'sine', .3, 1.08, .5);   // a soft pad as the ring draws and tightens
  tone(55, hit - close, .08, 'sine', close, 1.4, .3);   // the hush of the slow beat
  tone(75, .5, .36, 'sine', hit, .45); tone(150, .1, .14, 'sine', hit, .35);   // the slam, cut short
  tone(55, .4, .05, 'sine', hit + .25, 1.3, .3);   // the dark beat: a low swell
  const rl = hit + .62; tone(70, 1.6, .44, 'sine', rl, .5); tone(35, 2.2, .34, 'sine', rl); tone(140, .12, .16, 'sine', rl, .35);   // the release
  [1, 1.25, 1.5, 2].forEach((m, i) => bell(SCALE[4] * m / 2, 2.4, .08, rl + .04 + i * .04)); bell(SCALE[4] * 1.5, 1.4, .04, rl + .4);
  [0, .15, .32, .5, .7].forEach((d, i) => tone(SCALE[i % 5] * 2, .18, .012, 'sine', rl + .5 + d, 1, .02));   // the fuse: soft little crackles along the name
  bell(SCALE[4] * 2, 1.6, .03, rl + 1.35); });



