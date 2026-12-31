// Runs inside the locked styles page (its functions draw the art): cuts every style's artwork into pieces.
// A piece is drawn in mockup pixels; `o` is where its own origin sits in the picture, `s` how many texture pixels a mockup
// pixel gets, `n` the corner of a piece that is stretched in the middle (nine parts), `p` the room its shadow takes.
function pieces() {
  const L = [], white = '#fff';
  const add = (page, name, w, h, s, draw, x = {}) => { const c = document.createElement('canvas'); c.width = Math.ceil(w * s); c.height = Math.ceil(h * s); const g = c.getContext('2d'); g.scale(c.width / w, c.height / h); const keep = ctx; ctx = g; try { draw(g); } finally { ctx = keep; } L.push({ page, name, w, h, o: x.o || [0, 0], n: x.n || 0, p: x.p || 0, src: c.toDataURL() }); };
  const lin = (g, x0, y0, x1, y1, ...st) => { const k = g.createLinearGradient(x0, y0, x1, y1); st.forEach(([o, c]) => k.addColorStop(o, c)); return k; };
  const rad = (g, x, y, r, ...st) => { const k = g.createRadialGradient(x, y, 0, x, y, r); st.forEach(([o, c]) => k.addColorStop(o, c)); return k; };
  const Q = [2, 3, 4, 5];

  // ---- shared by all: lines, glows, triangles, sparks
  add('Kit', 'ln', 4, 5, 2, g => { g.fillStyle = lin(g, 0, 0, 0, 5, [0, 'rgba(255,255,255,0)'], [.14, white], [.86, white], [1, 'rgba(255,255,255,0)']); g.fillRect(0, 0, 4, 5); });
  add('Kit', 'sq', 4, 4, 2, g => { g.fillStyle = white; g.fillRect(0, 0, 4, 4); });
  add('Kit', 'fadeR', 64, 4, 2, g => { g.fillStyle = lin(g, 0, 0, 64, 0, [0, white], [1, 'rgba(255,255,255,0)']); g.fillRect(0, 0, 64, 4); });
  add('Kit', 'fadeD', 4, 64, 2, g => { g.fillStyle = lin(g, 0, 0, 0, 64, [0, white], [1, 'rgba(255,255,255,0)']); g.fillRect(0, 0, 4, 64); });
  add('Kit', 'band', 64, 4, 2, g => { g.fillStyle = lin(g, 0, 0, 64, 0, [0, 'rgba(255,255,255,0)'], [.5, white], [1, 'rgba(255,255,255,0)']); g.fillRect(0, 0, 64, 4); });
  add('Kit', 'glow', 100, 100, 1.28, g => { const s = []; for (let i = 0; i <= 12; i++) { const k = i / 12; s.push([k, `rgba(255,255,255,${Math.pow(1 - k, 2.1)})`]); } g.fillStyle = rad(g, 50, 50, 50, ...s); g.fillRect(0, 0, 100, 100); }, { o: [50, 50] });
  add('Kit', 'shade', 100, 100, 1.28, g => { const s = []; for (let i = 0; i <= 12; i++) { const k = i / 12; s.push([k, `rgba(255,255,255,${Math.pow(1 - k * k, 1.6)})`]); } g.fillStyle = rad(g, 50, 50, 50, ...s); g.fillRect(0, 0, 100, 100); }, { o: [50, 50] });
  add('Kit', 'disc', 44, 44, 2, g => { g.fillStyle = white; g.beginPath(); g.arc(22, 22, 20, 0, 7); g.fill(); }, { o: [22, 22] });
  add('Kit', 'dot', 11, 11, 2, g => { g.fillStyle = white; g.beginPath(); g.arc(5.5, 5.5, 5, 0, 7); g.fill(); }, { o: [5.5, 5.5] }); // (small rounds)
  add('Kit', 'ring', 44, 44, 2, g => { g.strokeStyle = white; g.lineWidth = 6; g.beginPath(); g.arc(22, 22, 17, 0, 7); g.stroke(); }, { o: [22, 22] });
  for (const [n, up] of [['triUp', 1], ['triDn', -1]]) add('Kit', n, 30, 30, 3, () => arrow(15, 15, 10, up), { o: [15, 15] });
  for (const [n, up] of [['inkUp', 1], ['inkDn', -1]]) add('Kit', n, 30, 30, 3, () => inkArrow(15, 15, 10, up, 1), { o: [15, 15] });
  add('Kit', 'star', 60, 60, 2, g => { g.translate(30, 30); g.fillStyle = white; g.beginPath(); for (let i = 0; i < 8; i++) { const R = i % 2 ? 28 * .13 : i % 4 ? 28 * .62 : 28, b = i * Math.PI / 4 - Math.PI / 2; g.lineTo(Math.cos(b) * R, Math.sin(b) * R); } g.closePath(); g.fill(); }, { o: [30, 30] });
  for (let i = 0; i < 4; i++) add('Kit', 'chip' + i, 30, 30, 2, g => { g.translate(15, 15); g.scale(10, 10); g.fillStyle = white; g.fill(CHIP[i]); }, { o: [15, 15] });
  add('Kit', 'tail', 40, 10, 2, g => { g.fillStyle = lin(g, 0, 0, 40, 0, [0, 'rgba(255,255,255,0)'], [1, white]); g.beginPath(); g.moveTo(0, 5); g.lineTo(40, 0); g.lineTo(40, 10); g.closePath(); g.fill(); }, { o: [40, 5] });

  // ---- War banner: the weave in the dye's top color (the game darkens it on the way down), the tail, the roundel, the rod
  for (const q of Q) { const th = DYE[q][2], keep = DYE[q][1]; DYE[q][1] = DYE[q][0]; const A = clothArt(q, 196, 230, { top: -900, yL: -900, ry: 0, R: 30 }); DYE[q][1] = keep;
    add('Banner', 'cloth' + q, 196, 230, 2, g => g.drawImage(A.body, 0, 0, 196, 230));
    add('Banner', 'tail' + q, 196, 26, 2, g => { const sh = () => { g.beginPath(); g.moveTo(0, 0); g.lineTo(196, 0); g.lineTo(196, 26); g.lineTo(98, 5); g.lineTo(0, 26); g.closePath(); }; g.save(); sh(); g.clip(); g.drawImage(A.body, 0, 0, 196 * CK, 26 * CK, 0, 0, 196, 26); g.drawImage(A.trim, 0, 0, 196, 26); g.restore(); });
    add('Banner', 'roundel' + q, 108, 108, 2, b => { const R = 50; b.translate(54, 54); b.fillStyle = rad(b, 0, 0, R, [0, alphaHex(th, .42)], [.8, alphaHex(th, .16)], [1, alphaHex(th, .1)]); b.beginPath(); b.arc(0, 0, R, 0, 7); b.fill(); b.strokeStyle = alphaHex(th, .85); b.lineWidth = 2.2; b.beginPath(); b.arc(0, 0, R, 0, 7); b.stroke(); b.lineWidth = 1.1; b.setLineDash([4, 3]); b.beginPath(); b.arc(0, 0, R - 6, 0, 7); b.stroke(); }, { o: [54, 54] }); }
  add('Banner', 'rod', 4, 8, 3, g => { g.fillStyle = lin(g, 0, -1, 0, 9, [0, '#17150f'], [.3, '#8d8371'], [.5, '#4c453a'], [1, '#0d0b08']); g.fillRect(0, 0, 4, 8); }, { o: [0, 4] });
  add('Banner', 'rodEnd', 26, 18, 3, g => { g.translate(6, 9); g.fillStyle = '#c69a4a'; g.fillRect(-5, -5, 4, 10); g.fillStyle = lin(g, 0, -6, 0, 6, [0, '#f2dca6'], [.5, '#a87a30'], [1, '#4a3212']); g.beginPath(); g.moveTo(0, -3); g.quadraticCurveTo(6, -8, 17, 0); g.quadraticCurveTo(6, 8, 0, 3); g.closePath(); g.fill(); }, { o: [6, 9] });

  // ---- Storybook: the woodcut block and the vine's leaves
  for (const q of Q) add('Story', 'block' + q, 112, 112, 1.9, g => put(blockArt(q), 0, 0), { o: [6, 6] });
  for (const [n, up] of [['leafUp', true], ['leafDn', false]]) add('Story', n, 26, 22, 4, g => { const r = ctx.rotate; g.translate(3, 11); g.rotate(up ? .42 : -.62); leaf(0, 0, 1, up, 0); }, { o: [3, 11] });

  // ---- Vault lock
  add('Vault', 'plate', VW0 + 20, VPH + 20, 2, () => put(plateArt(), 0, 0), { o: [10, 10] });
  add('Vault', 'collar', 70, 22, 3, () => put(collarArt(), 0, 0), { o: [35, 7] });
  { const D = dialArt(26); add('Vault', 'dial', D.M * 2, D.M * 2, 3, () => put(D.base, 0, 0), { o: [D.M, D.M] }); add('Vault', 'marks', D.M * 2, D.M * 2, 3, () => put(D.marks, 0, 0), { o: [D.M, D.M] }); }
  for (const [n, a, b] of [['litUp', 'rgb(22,92,38)', 'rgb(3,18,7)'], ['litDn', 'rgb(118,24,14)', 'rgb(22,4,2)']]) add('Vault', n, 40, 40, 2, g => { g.fillStyle = rad(g, 20, 22, 19, [0, a], [1, b]); g.beginPath(); g.arc(20, 20, 18.2, 0, 7); g.fill(); }, { o: [20, 20] });
  add('Vault', 'wellRing', 44, 44, 3, g => { g.strokeStyle = white; g.lineWidth = 1.4; g.beginPath(); g.arc(22, 22, 19.3, 0, 7); g.stroke(); }, { o: [22, 22] });
  add('Vault', 'tray', 180, 110, 2, () => put(ironPlate(160, 90, 8, 40, 90, 1), 0, 0), { n: 22, p: 10 });
  add('Vault', 'iron', 180, 60, 2, () => put(ironPlate(160, 40, 7, 30, 60), 0, 0), { n: 18, p: 10 });
  add('Vault', 'bolt', 4, 11.4, 3, g => { g.fillStyle = 'rgba(0,0,0,.6)'; g.fillRect(0, 0, 4, 11.4); g.fillStyle = lin(g, 0, .8, 0, 9.8, [0, '#8b8a88'], [.3, '#c9c6be'], [1, '#2d2c2b']); g.fillRect(0, .8, 4, 9); }, { o: [0, .8] });

  // ---- Power bars: rims first, faces over them, so the round part and the plate become one piece
  const K = SKIN.ours, rim = (g, p) => { g.save(); g.shadowColor = 'rgba(0,0,0,.6)'; g.shadowBlur = 7 * 2; g.shadowOffsetY = 5; g.fillStyle = '#0b0b0d'; g.fill(p); g.restore(); g.lineJoin = 'round'; g.strokeStyle = '#08080a'; g.lineWidth = 4.6; g.stroke(p); g.strokeStyle = '#8d7440'; g.lineWidth = 2.2; g.stroke(p); g.fillStyle = '#121118'; g.fill(p); };
  const box = (x, y, w, h) => { const p = new Path2D(); K.rect(p, x, y, w, h); return p; }, circ = (x, y, r) => { const p = new Path2D(); K.circ(p, x, y, r); return p; };
  add('Bars', 'plateRim', 120, 70, 2, g => rim(g, box(12, 12, 96, 46)), { n: 21, p: 12 });
  add('Bars', 'plateFace', 96, 60, 2, g => { g.save(); g.clip(box(0, 0, 96, 60)); from(g, K.sheet(), 0, 0, 96, 60, 40, 40); g.restore(); }, { n: 8 });
  add('Bars', 'discRim', 112, 112, 2, g => rim(g, circ(56, 56, FR + 4)), { o: [56, 56] });
  for (const q of Q) add('Bars', 'disc' + q, 86, 86, 2, g => { g.translate(43, 43); const R = FR + 4, r = R - 2; g.save(); g.clip(circ(0, 0, R)); from(g, K.sheet(), -43, -43, 86, 86, 10, 10); g.restore(); g.fillStyle = rad(g, 0, r * .3, r, [0, '#17161c'], [1, '#0a0a0e']); g.beginPath(); g.arc(0, 0, r, 0, 7); g.fill(); g.save(); g.clip(); g.globalCompositeOperation = 'lighter'; lglow(0, r * .15, r, LIT[q], .17); g.restore(); g.strokeStyle = alphaHex(DYE1[q], .2); g.lineWidth = 3; g.beginPath(); g.arc(0, 0, R - 5, 0, 7); g.stroke(); }, { o: [43, 43] });
  add('Bars', 'arc', 84, 14, 3, g => { g.translate(42, 44); g.strokeStyle = white; g.lineWidth = 3; g.beginPath(); g.arc(0, 0, 36, -Math.PI / 2 - .14, -Math.PI / 2 + .14); g.stroke(); }, { o: [42, 44] });
  for (const [n, c] of [['steel', STEEL], ['green', GREEN], ['red', REDS]]) add('Bars', n, 4, 14, 2, g => { g.fillStyle = lin(g, 0, 0, 0, 14, [0, c[0]], [.3, c[1]], [.7, c[1]], [1, c[2]]); g.fillRect(0, 0, 4, 14); });
  add('Bars', 'trough', 4, 14, 2, g => { g.fillStyle = lin(g, 0, 0, 0, 14, [0, '#070809'], [1, '#17191d']); g.fillRect(0, 0, 4, 14); });

  // ---- Velvet case: leather frames without their lining, the lining as pictures cut to size, brass
  const hole = (g, c, x, y, w, h) => { g.drawImage(c, 0, 0, c.w, c.h); g.save(); g.globalCompositeOperation = 'destination-out'; g.beginPath(); g.roundRect(x, y, w, h, 4); g.fill(); g.restore(); };
  { const qk = quilt3; const A = caseHalf('ex1', 4, 160, 160, [30, 30, 100, 100], [8, 8, 8, 8], 0, [[-1, -1], [1, -1], [-1, 1], [1, 1]]), B = caseHalf('ex2', 4, 160, 160, [30, 30, 100, 100], [0, 8, 8, 0], 0, [[1, -1], [1, 1]]);
    const plain = (c, name, rd) => add('Velvet', name, 184, 184, 2, g => { g.drawImage(c, 0, 0, c.w, c.h); g.save(); g.beginPath(); g.rect(12 + 24, 12 + 24, 112, 112); g.clip(); cloth3(g, leather3(), 36, 36, 112, 112, 30 + 72, 20 + 72); g.fillStyle = lin(g, 0, 12, 0, 172, [0, 'rgba(255,236,206,.2)'], [.12, 'rgba(255,236,206,.05)'], [.7, 'rgba(0,0,0,.12)'], [1, 'rgba(0,0,0,.42)']); g.fillRect(36, 36, 112, 112); g.restore(); }, { n: 36, p: 12 }); plain(A, 'leather'); plain(B, 'leatherR');
    add('Velvet', 'well', 60, 60, 3, g => { g.beginPath(); g.roundRect(4, 4, 52, 52, 4); g.save(); g.clip(); g.fillStyle = lin(g, 0, 4, 0, 17, [0, 'rgba(0,0,0,.62)'], [1, 'rgba(0,0,0,0)']); g.fillRect(4, 4, 52, 13); g.fillStyle = lin(g, 4, 0, 13, 0, [0, 'rgba(0,0,0,.4)'], [1, 'rgba(0,0,0,0)']); g.fillRect(4, 4, 9, 52); g.restore(); g.strokeStyle = 'rgba(0,0,0,.6)'; g.lineWidth = 3.4; g.beginPath(); g.roundRect(3, 3, 54, 54, 5); g.stroke(); g.strokeStyle = goldLine(g, 4, 56); g.lineWidth = 1.2; g.beginPath(); g.roundRect(3.1, 3.1, 53.8, 53.8, 4.6); g.stroke(); }, { n: 18, p: 4 }); }
  for (const q of Q) { add('Velvet', 'quilt' + q, 220, 210, 1.6, () => put(quilt3(q, 220, 210, .42), 0, 0)); add('Velvet', 'quiltR' + q, 200, 210, 1.6, () => put(quilt3(q, 200, 210, 0), 0, 0)); }
  add('Velvet', 'clasp', 40, 44, 3, () => put(claspArt(0), 0, 0), { o: [20, 22] }); add('Velvet', 'tongue', 40, 44, 3, () => put(claspArt(1), 0, 0), { o: [20, 22] }); add('Velvet', 'hinge', 26, 30, 3, () => put(hingeArt(), 0, 0), { o: [13, 15] });

  // ---- Treasure chest: strap, buckle, heap and coins
  for (const q of Q) add('Chest', 'strap' + q, SW2 + 24, 82, 2, () => put(strapArt(58, q), 0, 0), { o: [12, 12], n: 40, p: 12 });
  add('Chest', 'buckle', 50, 94, 3, () => put(buckleArt(58), 0, 0), { o: [10, 12], n: 24, p: 0 });
  add('Chest', 'prong', 46, 20, 3, () => put(prongArt(), 0, 0), { o: [6, 10] });
  add('Chest', 'heap', 250, 60, 2, () => put(heapArt(4), 0, 0), { o: [125, 32] });
  for (const k of ['gain', 'loss']) for (const b of [0, 1]) add('Chest', 'coin' + (k === 'gain' ? 'Up' : 'Dn') + b, 60, 60, 2.4, () => put(coinFace(k, b), 0, 0), { o: [30, 30] });

  // ---- Bounty poster
  { const W = 206, H = 330; add('Bounty', 'notice', W + 24, H + 24, 2, b => { b.translate(12, 12); b.save(); b.shadowColor = 'rgba(0,0,0,.65)'; b.shadowBlur = 12; b.shadowOffsetY = 6; roughPath(b, 0, 0, W, H, 2.6, 13, 9); b.fillStyle = '#e7c893'; b.fill(); b.restore(); b.save(); roughPath(b, 1.4, 1.4, W - 2.8, H - 2.8, 2.6, 11, 12); b.clip(); from(b, noticeSheet(), -4, -4, W + 8, H + 8, 44, 30); softPatch(b, 14, 10, W - 28, 50, 'rgba(255,228,176,.5)', 20); b.save(); b.shadowColor = 'rgba(58,28,8,.8)'; b.shadowBlur = 24; b.strokeStyle = 'rgba(58,28,8,.5)'; b.lineWidth = 4; b.strokeRect(-3, -3, W + 6, H + 6); b.restore();
      wornInk(b, W, H, k => { k.strokeStyle = PRESS; k.globalAlpha = .72; k.lineWidth = 1.3; k.strokeRect(4.4, 4.6, W - 8.8, H + 20); k.globalAlpha = 1; });
      for (const [x, y] of [[15.5, 15.5], [W - 15.5, 15.5]]) { b.fillStyle = (() => { const s = b.createRadialGradient(x, y + 2, 1, x, y + 3, 9); s.addColorStop(0, 'rgba(92,40,10,.6)'); s.addColorStop(1, 'rgba(92,40,10,0)'); return s; })(); b.fillRect(x - 10, y - 8, 20, 22); b.fillStyle = '#1a0c04'; b.beginPath(); b.ellipse(x, y, 1.9, 2.2, .3, 0, 7); b.fill(); b.strokeStyle = 'rgba(255,232,186,.6)'; b.lineWidth = .7; b.beginPath(); b.arc(x, y + .3, 2.6, .3, 2.6); b.stroke(); } b.restore(); }, { o: [12, 12] }); }
  add('Bounty', 'fold', 4, 8, 2, g => foldLine(g, 0, 4, 4, 4, 1), { o: [0, 4] });
  for (const v of [1, 2, 3]) add('Bounty', 'waxUp' + v, 60, 60, 2.4, () => put(waxArt(true, v), 0, 0), { o: [30, 30] });
  for (const v of [4, 5]) add('Bounty', 'waxDn' + (v - 3), 60, 60, 2.4, () => put(waxArt(false, v), 0, 0), { o: [30, 30] });
  add('Bounty', 'stamp', 46, 74, 2.4, () => put(stampArt(), 0, 0), { o: [23, 70] });
  add('Bounty', 'roll', 24, 14, 3, g => { const rr = 5; g.fillStyle = lin(g, 0, 2, 0, 12, [0, '#7b5024'], [.3, '#ecc98f'], [.6, '#b98647'], [1, '#4a2b0f']); g.beginPath(); g.roundRect(1, 2, 22, 10, rr); g.fill(); g.strokeStyle = '#4a2b0f'; g.lineWidth = .9; for (const x of [2.4, 21.6]) { g.beginPath(); g.ellipse(x, 7, 1.5, 3.6, 0, 0, 7); g.stroke(); } }, { o: [1, 7] });

  // ---- Explorer's journal
  { const W = 165, H = 235, g0 = { q: 4 }; add('Journal', 'page', W + 24, H + 24, 2, k => { const art = tornArt(W, H, 7, g => { const fy = H * .5, c = lin(g, 0, fy - 5, 0, fy + 5, [0, 'rgba(90,58,22,0)'], [.48, 'rgba(90,58,22,.2)'], [.52, 'rgba(255,250,232,.5)'], [1, 'rgba(255,250,232,0)']); g.fillStyle = c; g.fillRect(-4, fy - 5, W + 8, 10); foldFade(g, W * .5, 180, .55); stainRing(g, W - 7, H - 8, 16, 10, '78,44,18', .5); const e = 19; g.save(); g.globalCompositeOperation = 'destination-out'; g.beginPath(); g.moveTo(W - e, -8); g.lineTo(W + 8, -8); g.lineTo(W + 8, e); g.closePath(); g.fill(); g.restore(); }); put(art, 0, 0); g0.W = W; STY.journals.after(g0); put(g0.ear, 12 + W - 19 - 8, 12 - 8); }, { o: [12, 12], p: 12 }); }
  for (const q of Q) add('Journal', 'wash' + q, 136, 136, 2, g => { g.translate(68, 68); const R = 50, I = INK[q], sep = 'rgba(92,60,28,', cx = 0, cy = 0; g.strokeStyle = sep + '.3)'; g.lineWidth = .9; g.beginPath(); g.ellipse(0, 0, R + 6, (R + 6) * .985, .2, 0, 6.1); g.stroke(); for (let i = 0; i < 8; i++) { g.save(); g.rotate(i * Math.PI / 4); const L2 = i % 2 ? R + 3 : R + 11, w = i % 2 ? 7 : 10; g.fillStyle = sep + (i % 2 ? '.07)' : '.14)'); g.beginPath(); g.moveTo(0, -L2); g.lineTo(w, -w); g.lineTo(0, 0); g.closePath(); g.fill(); g.strokeStyle = sep + '.24)'; g.lineWidth = .8; g.beginPath(); g.moveTo(-w, -w); g.lineTo(0, -L2); g.lineTo(w, -w); g.stroke(); g.restore(); }
    // (the mockup brushes it on with "multiply", which the game has not; on this paper a darker see-through ink comes out the same)
    const wash = (k, a) => { g.beginPath(); for (let i = 0; i <= 80; i++) { const t = i / 80 * Math.PI * 2, o = 1 + (fbm(Math.cos(t) * 1.6 + 5 + q, Math.sin(t) * 1.6 + 5, 3) - .5) * .75; g.lineTo(Math.cos(t) * R * k * o, Math.sin(t) * R * k * o * 1.04); } g.closePath(); g.fillStyle = alphaHex(I, a); }; wash(1.02, .34); g.fill(); g.strokeStyle = alphaHex(I, .5); g.lineWidth = 1.6; g.stroke(); wash(.8, .32); g.fill(); }, { o: [68, 68] });
  for (const i of [0, 1]) add('Journal', 'slip' + i, 138, 128, 2, () => put(tornArt(114, 104, 25 + i * 6), 0, 0), { o: [12, 12], p: 12 });
  add('Journal', 'quill', 74, 86, 2.4, () => put(quillArt(), 0, 0), { o: [6, 80] });
  // ---- the one-line versions (Strips.lua): what the whole popups' pieces can't be cut into, and a plain grey-brown for Poor and Common
  { DYE[1] = ['#5b564c', '#2a2721', '#d8d2c4']; BLOCKC[1] = ['#2b2822', '#6d675b', '#cfc8b8', '#e6e2d8']; VELV[1] = [[30, 28, 25], [92, 87, 78], '#d6d0c2']; ENAM[1] = '#e6e2d8'; LIT[1] = '210,204,190'; QL[1] = '230,226,216';
    const keep = DYE[1][1]; DYE[1][1] = DYE[1][0]; const A = clothArt(1, 196, 230, { top: -900, yL: -900, ry: 0, R: 30 }); DYE[1][1] = keep; add('Banner', 'cloth1', 196, 116, 2, g => g.drawImage(A.body, 0, 0, 196 * CK, 116 * CK, 0, 0, 196, 116)); }
  add('Banner', 'dash', 85, 4, 3, g => { g.strokeStyle = white; g.lineWidth = 1.2; g.setLineDash([5, 3.5]); g.beginPath(); g.moveTo(0, 2); g.lineTo(85, 2); g.stroke(); }, { o: [0, 2] });
  add('Banner', 'post', 8, 4, 3, g => { g.fillStyle = lin(g, 1, 0, 7, 0, [0, '#17150f'], [.35, '#8d8371'], [1, '#0d0b08']); g.fillRect(1, 0, 6, 4); }, { o: [0, 0] });
  add('Banner', 'postEnd', 12, 9, 3, g => { g.fillStyle = '#c69a4a'; g.beginPath(); g.moveTo(2.500, 1); g.quadraticCurveTo(1, 4, 5.500, 7); g.quadraticCurveTo(10, 4, 8.500, 1); g.closePath(); g.fill(); }, { o: [6, 1] });
  add('Story', 'block1', 112, 112, 1.9, g => put(blockArt(1), 0, 0), { o: [6, 6] });
  add('Velvet', 'quilt1', 60, 50, 1.6, () => put(quilt3(1, 60, 50, .42), 0, 0));
  add('Chest', 'strapS', SW2 + 24, 59, 1.5, () => put(strapArt(35, 2), 0, 0), { o: [12, 12] });
  { const W = 232, H = 104; add('Bounty', 'noticeS', W + 24, H + 24, 2, b => { b.translate(12, 12); b.save(); b.shadowColor = 'rgba(0,0,0,.6)'; b.shadowBlur = 5 * 2; b.shadowOffsetY = 4; roughPath(b, 0, 0, W, H, 2.2, 13, 28); b.fillStyle = '#e7c893'; b.fill(); b.restore(); roughPath(b, 1.2, 1.2, W - 2.4, H - 2.4, 2.2, 11, 31); b.clip(); from(b, noticeSheet(), -4, -4, W + 8, H + 8, 67, 90); softPatch(b, 42, 6, W - 60, 28, 'rgba(255,228,176,.5)', 14); }, { o: [12, 12] }); }
  add('Journal', 'pageS', 256, 64, 2, () => put(tornArt(232, 40, 44), 0, 0), { o: [12, 12] });
  add('Journal', 'pageU', 234, 98, 2, () => put(tornArt(210, 74, 54), 0, 0), { o: [12, 12] });
  return L;
}
