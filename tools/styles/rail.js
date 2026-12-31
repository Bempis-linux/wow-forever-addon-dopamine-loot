// Runs inside the locked appearances page (its functions draw the art): the clothes rail in pieces. As pieces.js.
function pieces() {
  const L = [];
  const add = (name, w, h, s, draw, o = [0, 0]) => { const c = document.createElement('canvas'); c.width = Math.ceil(w * s); c.height = Math.ceil(h * s); const g = c.getContext('2d'); g.imageSmoothingQuality = 'high'; g.scale(c.width / w, c.height / h); const keep = ctx; ctx = g; try { draw(g); } finally { ctx = keep; } L.push({ page: 'Rail', name, w, h, o, n: 0, p: 0, src: c.toDataURL() }); };
  for (const n of [1, 2, 3]) { const half = Math.round(((n - 1) * RL.PITCH + RL.SLACK + 6) / 2 + RL.PAD), w = half * 2 + 40; add('rail' + n, w, 34, 2, () => put(railArt(half), 0, 0), [half + 20 + 21, 17]); }
  add('railRing', 20, 26, 3, () => put(ringArt(), 0, 0), [10, 13]);
  add('railArms', 110, 60, 3, () => put(armsArt(), 0, 0), [55, 6]);
  add('railArmsDim', 110, 60, 3, g => { put(armsArt(), 0, 0); g.translate(55, 6); const k = g.createRadialGradient(0, 27, 2, 0, 27, 34); k.addColorStop(0, 'rgba(14,6,2,.72)'); k.addColorStop(1, 'rgba(14,6,2,0)'); armsPath(g); g.clip(); g.fillStyle = k; g.fillRect(-40, 8, 80, 32); }, [55, 6]); // (behind a 3D item)
  add('railHook0', 24, 30, 4, g => { g.translate(12, 13); hook(0); }, [12, 13]);
  add('railHook1', 24, 30, 4, g => { g.translate(12, 13); hook(1); }, [12, 13]);
  add('railClip', 16, 20, 4, () => put(clip3(), 0, 0), [8, 3]);
  return L;
}
