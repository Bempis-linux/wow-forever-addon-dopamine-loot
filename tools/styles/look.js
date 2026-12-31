// Runs inside the locked appearances page: the sign of a new look (the hanger, drawn on in FRAMES pictures) and what each
// style puts it on. As pieces.js. The words are the game's own letters, so none are baked.
const FRAMES = { notes: 8, story: 8, journals: 8, vault: 8, frameours: 8, banner: 8, embers2: 8, posters: 1, chest3: 1 };
const NAME = { notes: 'notes', story: 'story', posters: 'bounty', journals: 'journal', banner: 'banner', vault: 'vault', frameours: 'bars', chest3: 'velvet', embers2: 'embers' };
function pieces() {
  const L = [], text = CanvasRenderingContext2D.prototype.fillText; CanvasRenderingContext2D.prototype.fillText = () => {}; lglow = () => {}; lstreak = () => {};
  const add = (name, w, h, s, draw, o = [0, 0], n = 0, p = 0) => { const c = document.createElement('canvas'); c.width = Math.ceil(w * s); c.height = Math.ceil(h * s); const g = c.getContext('2d'); g.imageSmoothingQuality = 'high'; g.scale(c.width / w, c.height / h); const keep = ctx; ctx = g; try { draw(g); } finally { ctx = keep; } L.push({ page: /^hang/.test(name) ? 'Hang' : 'Look', name, w, h, o, n, p, src: c.toDataURL() }); };
  const big = h => h > 40 ? h / 2 : 13; // (the hanger's middle)
  const hang = (name, st, q, k, w = 28, h = 23, s = 2.75) => add(name, w, h, s, g => { g.translate(w / 2, big(h)); const P = { q, t: .514, mn: 1, ma: 0, style: st }, M = MARKS[st]; if (st === 'frameours') { hangLine(g, k, 4.4, 'rgba(0,0,0,.75)'); hangLine(g, k, 2.5, '#ffd36a'); } else M.draw(g, k, P); if (M.over && k > .1) M.over(g); }, [w / 2, big(h)]);
  for (const st in FRAMES) { const N = FRAMES[st], big = st === 'posters', one = !['banner', 'embers2'].includes(st); for (const q of one ? [4] : [2, 3, 4, 5]) for (let i = 1; i <= N; i++) hang('hang_' + NAME[st] + (one ? '' : q) + '_' + i, st, q, i / N, big ? 44 : st === 'story' ? 38 : 28, big ? 44 : st === 'chest3' ? 27 : 23); }
  // on a small line of its own the unit frame's hanger is a badge
  add('hangBadge', 36, 36, 3, g => { g.translate(18, 18); MARKS.frameours.draw(g, 1, { q: 4 }); }, [18, 18]);
  add('hangCoin', 28, 23, 3, g => { g.translate(14, 13); hangLine(g, 1, 3.3, 'rgba(255,248,214,.85)', .3, 1); hangLine(g, 1, 3.1, '#3a1d02'); }, [14, 13]);
  add('hangGroove', 28, 23, 3, g => { g.translate(14, 13); MARKS.chest2.draw(g, 1, { q: 4 }); }, [14, 13]);
  add('lookRibbon', 230, 41, 2, () => put(ribbonArt(206), 0, 0), [12, 8]);
  add('lookSlip', 196, 76, 2, () => put(tornArt(172, 52, 67, g => { g.save(); g.globalCompositeOperation = 'multiply'; g.fillStyle = '#ffd7e2'; g.fillRect(-6, -6, 184, 64); g.restore(); }), 0, 0), [12, 12]);
  add('lookPennon', PNW + 16, PNH + 30, 2, () => put(pennonArt(), 0, 0), [(PNW + 16) / 2, 8]);
  add('lookRing', 14, 14, 3, g => { g.translate(7, 7); g.beginPath(); g.arc(0, 0, 3.2, 0, 7); g.lineWidth = 3.4; g.strokeStyle = 'rgba(20,8,12,.9)'; g.stroke(); g.lineWidth = 1.8; g.strokeStyle = '#dcae5c'; g.stroke(); }, [7, 7]);
  { const w = 176, h = 22, R = (g, x, y, a, b, r, c) => { g.fillStyle = c; g.beginPath(); g.roundRect(x, y, a, b, r); g.fill(); };
    add('lookWin', w + 8, h + 8, 2, g => { g.translate(4, 4); R(g, -1, 0, w + 2, h + 1.6, 4, 'rgba(226,232,246,.3)'); R(g, -1.4, -1.4, w + 2.8, h + 2, 4, '#060608'); R(g, 0, 0, w, h, 3, '#17161a'); }, [4, 4]);
    add('lookDrum', 8, h + 3, 2, g => { const k = g.createLinearGradient(0, 0, 0, h); k.addColorStop(0, '#5c1735'); k.addColorStop(.45, '#b03c6a'); k.addColorStop(1, '#6d1d3f'); g.fillStyle = k; g.fillRect(0, 0, 8, h + 3); g.fillStyle = 'rgba(255,214,228,.5)'; g.fillRect(0, 0, 8, .8); });
    add('lookWinIn', 8, h, 2, g => { const s = g.createLinearGradient(0, 0, 0, h); s.addColorStop(0, 'rgba(0,0,0,.72)'); s.addColorStop(.3, 'rgba(0,0,0,.05)'); s.addColorStop(.75, 'rgba(0,0,0,0)'); s.addColorStop(1, 'rgba(0,0,0,.5)'); g.fillStyle = s; g.fillRect(0, 0, 8, h); });
    add('lookTab', 64, 37, 2, g => { g.translate(1.6, 1.6); const a = 60.8, b = 34; R(g, -1.6, -1.6, a + 3.2, b, 6, '#08080a'); R(g, -.7, -.7, a + 1.4, b, 5.4, '#8d7440'); const k = g.createLinearGradient(0, 0, 0, 24); k.addColorStop(0, '#5b1a37'); k.addColorStop(1, '#2a0f1c'); R(g, .4, .4, a - .8, b, 4.6, k); }, [1.6, 1.6], 9, 0); }
  add('lookHoldB', 166, 41, 2, () => put(holderArt(146, 21, 0), 0, 0), [10, 10]); add('lookHoldF', 166, 41, 2, () => put(holderArt(146, 21, 1), 0, 0), [10, 10]);
  add('lookCard', 146, 21, 2, g => put3(g, cardArt(146, 21, 12.5), 0, 0));
  for (const h of [83, 95]) for (const q of [2, 3, 4, 5]) add('strap' + h + '_' + q, SW2 + 24, h + 24, 1.5, () => put(strapArt(h, q), 0, 0), [12, 12]);
  VPH = 101; add('plateTall', VW0 + 20, VPH + 20, 2, () => put(plateArt(), 0, 0), [10, 10]); VPH = 73;
  CanvasRenderingContext2D.prototype.fillText = text; return L;
}
