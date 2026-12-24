// ---------- the flat hand: every drawn thing here is a few flat shapes in two or three shades, like the addon's mining
// stone (gathering-p2.html), with glow around it. Fire and water are nested flat shapes too. No rendered surfaces. ----------
const h01 = n => { const s = Math.sin(n * 127.1 + 311.7) * 43758.5453; return s - Math.floor(s); };
const ARTREADY = Promise.resolve(); let LIVE_RES = 1;
function poly(P) { ctx.beginPath(); for (let i = 0; i < P.length; i++) i ? ctx.lineTo(P[i][0], P[i][1]) : ctx.moveTo(P[i][0], P[i][1]); ctx.closePath(); }
function fillP(P, c) { ctx.fillStyle = c; poly(P); ctx.fill(); }
const mixC = (a, b, k) => a.map((v, i) => Math.round(lerp(v, b[i], clamp(k)))), rgbS = c => `rgb(${c.join(',')})`;
// smooth wandering value, -1..1 (a few sines that never line up)
const wave = (x, s) => (Math.sin(x * 1.0 + s * 5.1) + .6 * Math.sin(x * 2.17 + s * 9.7) + .35 * Math.sin(x * 4.3 + s * 3.3)) / 1.95;
// a closed smooth shape through points
function smoothPath(P) { const n = P.length, m = (a, b) => [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2]; let s = m(P[n - 1], P[0]); ctx.moveTo(...s); for (let i = 0; i < n; i++) { const e = m(P[i], P[(i + 1) % n]); ctx.quadraticCurveTo(P[i][0], P[i][1], e[0], e[1]); } ctx.closePath(); }
// one lick of flame standing on (x, y): a leaf with a hooked tip. dx, dy point where it burns to (unit), bend hooks the tip sideways
function lickPath(x, y, w, h, dx, dy, bend) { const nx = -dy, ny = dx, at = (u, v) => [x + dx * h * u + nx * v, y + dy * h * u + ny * v];
  const a = at(0, -w * .5), b = at(.30, -w * .72), c = at(.62, -w * .10 + bend * .25), tip = at(1, bend), d = at(.55, w * .52 + bend * .30), e = at(.22, w * .72), f = at(0, w * .5), g = at(-.10, 0);
  ctx.moveTo(...a); ctx.bezierCurveTo(...b, ...c, ...tip); ctx.bezierCurveTo(...d, ...e, ...f); ctx.quadraticCurveTo(...g, ...a); }
// many licks painted as one fire: all the outer shapes first, then the middle ones, then the cores, so they melt into one flat flame
const FIRE3 = [[[158, 40, 18], 1, 1], [[240, 116, 30], .70, .74], [[255, 226, 150], .40, .46]], FEL3 = [[[22, 104, 20], 1, 1], [[96, 218, 34], .70, .74], [[226, 255, 140], .40, .46]];
function licks(L, C, a) { if (a <= 0) return; const A0 = ctx.globalAlpha; for (const [c, kw, kh] of C) { ctx.fillStyle = rgbS(c); ctx.globalAlpha = A0 * a; ctx.beginPath(); for (const l of L) if (l.h > 1) lickPath(l.x, l.y, l.w * kw, l.h * kh, l.dx || 0, l.dy === undefined ? -1 : l.dy, l.b * kh); ctx.fill('nonzero'); } ctx.globalAlpha = A0; }
