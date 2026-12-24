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
