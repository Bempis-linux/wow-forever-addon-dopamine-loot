// ---------- the light Primal Might is drawn with: the same glow, spark, ring, point and strand as the other three, each in any of the four colors ----------
const VIO = '146,72,255', HOT = '255,252,246', FIR = '255,112,24', AMB = '255,176,70', RED = '226,52,10', GRN = '70,240,110', SEA = '60,214,170', BLU = '50,130,255', CYA = '90,190,255';
// each color's own white end and dark end
const ENDS = { [VIO]: ['212,176,255', '84,24,200'], [FIR]: ['255,226,160', '170,24,4'], [AMB]: ['255,240,200', '220,70,10'], [RED]: ['255,170,80', '110,10,4'], [GRN]: ['200,255,190', '14,140,70'], [SEA]: ['190,255,236', '10,120,110'], [BLU]: ['176,216,255', '20,60,200'], [CYA]: ['214,240,255', '24,90,220'] };
// lglow's light as a picture per color, so a frame full of points stays cheap
const GLOWS = {};
function glow(x, y, r, rgb, a, sx = 1, sy = 1) { if (a <= .004 || r <= .2) return; let c = GLOWS[rgb]; if (!c) { c = GLOWS[rgb] = document.createElement('canvas'); c.width = c.height = 256; const g = c.getContext('2d'), k = g.createRadialGradient(128, 128, 0, 128, 128, 128);
    for (const [u, v] of [[0, 1], [.12, .74], [.25, .49], [.4, .28], [.6, .12], [.8, .035], [1, 0]]) k.addColorStop(u, `rgba(${rgb},${v})`); g.fillStyle = k; g.fillRect(0, 0, 256, 256); }
  const g0 = ctx.globalAlpha; ctx.globalAlpha = g0 * Math.min(1, a); ctx.drawImage(c, x - r * sx, y - r * sy, r * 2 * sx, r * 2 * sy); ctx.globalAlpha = g0; }
// a tapered needle of light: nothing at the back, full width at the front
function needle(x0, y0, x1, y1, w, rgb, a) { const dx = x1 - x0, dy = y1 - y0, L = Math.hypot(dx, dy); if (a <= .004 || L < .5) return; const nx = -dy / L * w / 2, ny = dx / L * w / 2, g = ctx.createLinearGradient(x0, y0, x1, y1); g.addColorStop(0, `rgba(${rgb},0)`); g.addColorStop(1, `rgba(${rgb},${Math.min(1, a)})`);
  ctx.fillStyle = g; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1 + nx, y1 + ny); ctx.arc(x1, y1, w / 2, Math.atan2(ny, nx), Math.atan2(-ny, -nx), true); ctx.closePath(); ctx.fill(); }
// one spark: a hard bright body, a tight halo, a short tail. k = its life 0..1, white first, then violet, then deep violet
function body(x, y, r, k, a, tx, ty, C = FIR) { const c = k < .1 ? ENDS[C][0] : C, cc = k < .22 ? '255,255,255' : k < .7 ? ENDS[C][0] : C;
  if (tx !== undefined) { needle(tx, ty, x, y, r * 2, c, a * .75); needle(lerp(tx, x, .4), lerp(ty, y, .4), x, y, r * 1.1, cc, a); }
  glow(x, y, r * 4.2, c, a * .8); ctx.fillStyle = `rgba(${cc},${Math.min(1, a).toFixed(3)})`; ctx.beginPath(); ctx.arc(x, y, r, 0, 6.283); ctx.fill(); }
// a thin crisp ring lying on the ground: a soft violet line under a white hairline
function thin(x, y, r, w, a, FY = .24, white = 1, C = FIR) { if (a <= .004 || r < 1) return; for (const [ww, c, aa] of [[w * 5, C, .16], [w * 2.4, C, .5], [w, HOT, .95 * white]]) { ctx.strokeStyle = `rgba(${c},${aa * a})`; ctx.lineWidth = ww; ctx.beginPath(); ctx.ellipse(x, y, r, r * FY, 0, 0, 6.2832); ctx.stroke(); } }
// the point of light with its four hairlines
function point(x, y, s, a, arm = 1) { glow(x, y, 34 * s, FIR, .95 * a); glow(x, y, 13 * s, '255,255,255', a); ctx.fillStyle = `rgba(255,255,255,${Math.min(1, a)})`; ctx.beginPath(); ctx.arc(x, y, 2.6 * s, 0, 7); ctx.fill();
  for (const [ux, uy, L] of [[0, -1, 46], [0, 1, 46], [-1, 0, 32], [1, 0, 32]]) needle(x + ux * L * s * arm, y + uy * L * s * arm, x, y, 2.2 * s, '255,222,170', .85 * a); }
// the item: white-hot when it is revealed, cooling through orange to itself
function reveal(q, tx, ty, h, ht) { const hp = h * popIn(ht), turn = .3 * Math.sin(ht * .8), white = Math.exp(-Math.max(0, ht - .05) * 3), warm = Math.exp(-ht * 1.0); stuck(q, tx, ty, hp, 0, 0, 0, turn);
  if (warm > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; if (white > .02) tintModel(q, tx, ty - hp / 2, hp, turn, Math.PI, '255,248,232', 1, 0, .95 * white); tintModel(q, tx, ty - hp / 2, hp, turn, Math.PI, '255,132,40', .9, 0, .62 * warm * (1 - white * .7)); ctx.restore(); } }
const lit = fn => { ctx.save(); ctx.globalCompositeOperation = 'lighter'; fn(); ctx.restore(); };
// how a hit's white middle holds and lets go: full for three frames, then gone fast
const flare = ht => ht < .05 ? 1 : Math.exp(-(ht - .05) * 13);
// the big sparks never fly straight up or down, where they would sit on the item
const clear = an => { const c = Math.cos(an); return Math.abs(c) > .55 ? an : an + (c >= 0 ? 1 : -1) * (Math.sin(an) > 0 ? -1 : 1) * .75; };
// (white-hot at the head, its own color, deep violet at the tail)
// a strand of light through the points P [x, y, x, y ...]: from nothing at the tail (last point) to full near the head (first point). Crisp: a body and, for the bright ones, a thin white line in it
function strand(P, w, rgb, a, core = 0, peak = .22, halo = .26) { const n = P.length / 2; if (n < 3 || a <= .01) return;
  const side = (ww, c, aa) => { const L = [], R = []; for (let i = 0; i < n; i++) { const p = Math.max(0, i - 1), q = Math.min(n - 1, i + 1), dx = P[q * 2] - P[p * 2], dy = P[q * 2 + 1] - P[p * 2 + 1], d = Math.hypot(dx, dy) || 1, u = i / (n - 1), e = u < peak ? Math.sin(u / peak * 1.5708) : Math.pow(Math.cos((u - peak) / (1 - peak) * 1.5708), 1.2), k = ww * e / 2 / d; L.push(P[i * 2] - dy * k, P[i * 2 + 1] + dx * k); R.push(P[i * 2] + dy * k, P[i * 2 + 1] - dx * k); }
    const g = ctx.createLinearGradient(P[0], P[1], P[n * 2 - 2], P[n * 2 - 1]), T = c === HOT ? [HOT, rgb, rgb] : [ENDS[rgb][0], rgb, ENDS[rgb][1]]; g.addColorStop(0, `rgba(${T[0]},${aa.toFixed(3)})`); g.addColorStop(.3, `rgba(${T[1]},${(aa * .92).toFixed(3)})`); g.addColorStop(1, `rgba(${T[2]},${(aa * .35).toFixed(3)})`); ctx.fillStyle = g; ctx.beginPath(); ctx.moveTo(L[0], L[1]); for (let i = 1; i < n; i++) ctx.lineTo(L[i * 2], L[i * 2 + 1]); for (let i = n - 1; i >= 0; i--) ctx.lineTo(R[i * 2], R[i * 2 + 1]); ctx.closePath(); ctx.fill(); };
  if (halo) side(w * 2.6, rgb, a * halo); side(w, rgb, a); if (core) side(w * .5, HOT, a * core); }
