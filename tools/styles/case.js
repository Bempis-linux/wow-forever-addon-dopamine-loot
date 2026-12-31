// Runs inside the locked What's new page (its functions draw the art): the leather case in pieces. As pieces.js.
function pieces() {
  const L = [], S = 1.5;
  const add = (name, w, h, s, draw, x = {}) => { const c = document.createElement('canvas'); c.width = Math.ceil(w * s); c.height = Math.ceil(h * s); const g = c.getContext('2d'); g.imageSmoothingQuality = 'high'; g.scale(c.width / w, c.height / h); const keep = ctx; ctx = g; try { draw(g); } finally { ctx = keep; } L.push({ page: 'Case', name, w, h, o: x.o || [0, 0], n: x.n || 0, p: 0, src: c.toDataURL() }); };
  NEWS[0].v = ''; for (const k in CART) delete CART[k]; // (the version on the clasp is written by the addon)
  add('caseOutL', CASE_W, CH, S, g => g.drawImage(doorOut(-1), 0, 0, CASE_W, CH)); add('caseOutR', CASE_W, CH, S, g => g.drawImage(doorOut(1), 0, 0, CASE_W, CH));
  add('caseInL', CASE_W, CH, S, g => g.drawImage(doorIn(-1), 0, 0, CASE_W, CH)); add('caseInR', CASE_W, CH, S, g => g.drawImage(doorIn(1), 0, 0, CASE_W, CH));
  add('caseBody', BW, CH, S, g => g.drawImage(bodyArt(), 0, 0, BW, CH));
  add('caseSide', 60, CH, .75, g => g.drawImage(hideSheet(), 60, 0, 120, CH * 2, 0, 0, 60, CH));
  add('caseTag', 166, 64, S, g => g.drawImage(hideSheet(), 20, 40, 332, 128, 0, 0, 166, 64));
  add('caseHinge', 16, 54, 2, g => { g.translate(8, 25); g.fillStyle = 'rgba(0,0,0,.55)'; g.beginPath(); g.roundRect(-6.5, -22, 14, 48, 4); g.fill(); const h = g.createLinearGradient(-6, 0, 6, 0); for (const [o, c] of [[0, '#5a3f16'], [.3, '#e9cd8e'], [.55, '#a97f3d'], [1, '#3f2b0d']]) h.addColorStop(o, c); g.fillStyle = h; for (const [y, t] of [[-24, 14], [-8.5, 17], [10, 14]]) { g.beginPath(); g.roundRect(-6, y, 12, t, 2.5); g.fill(); } }, { o: [8, 25] });
  add('caseFloor', 364, 300, .5, () => floor(364, 300));
  add('btn', 16, 16, 2, g => { g.fillStyle = '#fff'; g.beginPath(); g.roundRect(0, 0, 16, 16, 4); g.fill(); }, { n: 6 });
  add('btnLine', 16, 16, 2, g => { g.strokeStyle = '#fff'; g.lineWidth = 1.2; g.beginPath(); g.roundRect(.6, .6, 14.8, 14.8, 3.6); g.stroke(); }, { n: 6 });
  add('knob', 16, 16, 2, g => { g.fillStyle = '#fff'; g.beginPath(); g.arc(8, 8, 7, 0, 7); g.fill(); }, { o: [8, 8] });
  for (const k of ['popup', 'looks', 'better', 'wardrobe', 'settings', 'xp']) add('news_' + k, 32, 32, 3, g => { g.translate(16, 16); glyph(k, 32); }, { o: [16, 16] });
  return L;
}
