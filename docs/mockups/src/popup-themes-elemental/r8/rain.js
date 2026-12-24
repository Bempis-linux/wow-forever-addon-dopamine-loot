// ===== The Frozen Rain: thin blue rain falls all around and stops dead; silence; then every drop shoots into one point and it goes off =====
OPTS.FR = { q: 3, name: 'The Frozen Rain', make(q, x, y, o) { const B = skyBase(q, x, y, o), { h, yL, ty, st } = B, tx = x, FY = .24, T = { stop: .6, go: .96, home: 1.16, hit: 1.24 }; T.rel = T.hit; const cy = ty - h * .47, SP = [], STAYS = [];
  const mk = () => { const d = Math.pow(Math.random(), 1.3); return { d, v: lerp(620, 1050, d), r: lerp(.75, 2.5, d), b: lerp(.42, 1, d) }; };
  // the drops that will hang: scattered but never two on one spot, thinner toward the edges
  const HANG = []; for (let n = 0; HANG.length < 27 && n < 4000; n++) { const px = (Math.random() + Math.random() + Math.random() - 1.5) / 1.5 * 175, yy = rnd(-205, -8); if (HANG.some(q2 => Math.hypot(q2.px - px, (q2.yy - yy) * .6) < 25)) continue; HANG.push({ ...mk(), px, yy, tw: rnd(0, 6), del: 0 }); }
  for (const p of HANG) { p.dist = Math.hypot(p.px, yL + p.yy - cy); p.t0 = T.go + p.dist / 210 * .07 + rnd(0, .035); p.dur = rnd(.085, .115); }
  const FALL = Array.from({ length: 24 }, () => { const p = mk(); return { ...p, px: (Math.random() + Math.random() + Math.random() - 1.5) / 1.5 * 175, yy: rnd(-4, 12), at: rnd(.17, .62) }; }).filter(p => p.at < T.stop);
  function burst() { st.hit = st.age; const a0 = rnd(0, 6.283); for (let i = 0; i < 34; i++) { const cls = i < 6 ? 2 : i < 18 ? 1 : 0, an = cls === 2 ? clear(a0 + i * 1.05 + rnd(-.35, .35)) : rnd(0, 6.283), R = cls === 2 ? rnd(50, 100) : cls === 1 ? rnd(55, 130) : rnd(35, 145); SP.push({ X: Math.cos(an) * R, Y: Math.sin(an) * R * .72, r: cls === 2 ? rnd(2.4, 3.2) : cls === 1 ? rnd(1.4, 2.2) : rnd(.7, 1.1), life: cls === 2 ? rnd(.45, .65) : rnd(.28, .6), k: rnd(7, 11) }); }
    // the few that stay: rain again, hanging beside the item, never evenly
    let last = 0; for (let i = 0; i < 8; i++) { const sd = i % 2 ? 1 : -1; STAYS.push({ X: sd * (i < 2 ? rnd(26, 38) : rnd(30, 84)), Y: lerp(-62, 34, (i + rnd(.05, .95)) / 8), d: rnd(.15, .8), r: rnd(1, 1.9), b: rnd(.6, 1), k: rnd(8, 12), tw: rnd(0, 6), ts: rnd(.9, 2) }); } }
  // a drop is a needle of light, sharp at both ends, brightest low down
  const drop = (X, Y, p, L, a) => { const w = p.r * 1.15, tip = Math.min(5, L * .16), K = (ww, c, aa, up) => { const g = ctx.createLinearGradient(0, Y - L * up, 0, Y + tip); g.addColorStop(0, `rgba(${c},0)`); g.addColorStop(.82, `rgba(${c},${aa * a})`); g.addColorStop(1, `rgba(${c},${aa * a})`); ctx.fillStyle = g; ctx.beginPath(); ctx.moveTo(X, Y - L * up); ctx.lineTo(X + ww / 2, Y - tip * .4); ctx.lineTo(X, Y + tip); ctx.lineTo(X - ww / 2, Y - tip * .4); ctx.closePath(); ctx.fill(); };
    K(w * 2.3, BLU, .7, 1); K(w, HOT, 1, .8); glow(X, Y - L * .1, p.r * 4.6, BLU, .75 * a, .8, 1.5); };
  return { T, get done() { return st.dead; },
    update(dt) { st.age += dt; if (st.hit === undefined && st.age >= T.hit) burst(); skyLife(B, dt, st.hit, q); },
    draw() { const t = st.age, f = skyFade(st), ht = st.hit === undefined ? -1 : t - st.hit; ctx.save(); ctx.globalAlpha = f;
      if (ht < 0) lit(() => { const still = t - T.stop;
        for (const p of FALL) { const k = t - p.at; if (k < 0) { const Y = yL + p.yy + k * p.v; const a = clamp((Y - yL + 260) / 70) * p.b; drop(tx + p.px, Y, p, p.v * .045, a); } else if (k < .12 && still < 0) glow(tx + p.px, yL + p.yy, 11 * p.r, PALE, .8 * p.b * (1 - k / .12), 1, .3); }
        let home = 0; for (const p of HANG) { const Y0 = yL + p.yy, L = p.v * .045;
          if (still < 0) { const Y = Y0 + still * p.v; drop(tx + p.px, Y, p, L, clamp((Y - yL + 260) / 70) * p.b); continue; }
          const u = (t - p.t0) / p.dur; if (u >= 1) { home++; continue; }
          if (u <= 0) { const c = Math.exp(-still * 26), tw = .88 + .12 * Math.sin(p.tw + still * 9); drop(tx + p.px, Y0, p, L * lerp(.86, 1, c), Math.min(1, p.b * tw + .5 * c)); if (c > .05) glow(tx + p.px, Y0, p.r * 9, PALE, .6 * c * p.b); continue; }
          const P = v => { v = clamp(v); const e = v * v * .7 + v * .3; return [tx + p.px * (1 - e), lerp(Y0, cy, e)]; }, [X, Y] = P(u), [bx, by] = P(u - .5), hold = 1 - clamp(u * 2.4); if (hold > 0) drop(X, Y, p, L * .86, p.b * hold); needle(bx, by, X, Y, p.r * 2.6, BLU, .8); needle(lerp(bx, X, .3), lerp(by, Y, .3), X, Y, p.r * 1.4, HOT, 1); glow(X, Y, p.r * 4.5, PALE, .9); }
        if (home) { const n = home / HANG.length, k = clamp((t - T.home) / (T.hit - T.home)), s = (.3 + .7 * Math.sqrt(n)) * (1 + .3 * k), fl = .95 + .05 * Math.sin(t * 70); point(tx, cy, s * fl, 1, .5 + .5 * n); glow(tx, yL, 90, BLU, .5 * n, 1, FY); } });
      if (ht >= 0) { lit(() => { const a = 1 - eOut(clamp(ht / .46));
          glow(tx, cy, 185, BLU, .95 * a); glow(tx, cy, 98, '140,190,255', a); { const w = flare(ht); glow(tx, cy, 86, '255,255,255', w); glow(tx, cy, 92, '255,255,255', w, .5, 1.5); if (w > .05) { const s2 = 1 + 1.6 * w; for (const [ux, uy, L] of [[0, -1, 58], [0, 1, 40], [-1, 0, 46], [1, 0, 46]]) needle(tx + ux * L * s2, cy + uy * L * s2, tx, cy, 9 * w, '255,255,255', w); } }   // the point's own star, blown up
         
          // every drop goes back out the way it came in, faster than it came
          for (const p of HANG) { const D = p.dur * 2.1, u = (ht - .012) / D; if (u <= 0 || u >= 1) continue; const e = v => eOut(clamp(v)), l = clamp(p.dist, 70, 138), ux = p.px / p.dist, uy = (yL + p.yy - cy) / p.dist, r1 = 12 + l * 1.02 * e(u), r0 = 12 + l * 1.02 * e(u - .3), al = 1 - u * u * u; needle(tx + ux * r0, cy + uy * r0, tx + ux * r1, cy + uy * r1, p.r * 2.5 + 1, BLU, .85 * al); needle(tx + ux * lerp(r0, r1, .25), cy + uy * lerp(r0, r1, .25), tx + ux * r1, cy + uy * r1, p.r * 1.3 + .5, HOT, al); glow(tx + ux * r1, cy + uy * r1, p.r * 4 + 2, PALE, .8 * al); }
          const br = .5 + .5 * Math.sin(ht * 1.9); glow(tx, ty - h * .5, h * .75, BLU, (.24 + .1 * br) * clamp(ht / .3)); });
        reveal(q, tx, ty, h, ht);
        lit(() => { for (const p of SP) { const k = ht / p.life; if (k >= 1) continue; const e = 1 - Math.exp(-ht * p.k), b = 1 - Math.exp(-Math.max(0, ht - .045) * p.k), mv = Math.hypot(p.X, p.Y) * (e - b); body(tx + p.X * e, cy + p.Y * e, p.r * (1 - .5 * k), k, 1 - k ** 3, mv > 2 ? tx + p.X * b : undefined, cy + p.Y * b); }
          // at rest: rain that stopped again, hanging in the air beside the item
          for (const p of STAYS) { const e = 1 - Math.exp(-ht * p.k), g = clamp((ht - .1) / .25), tw = .62 + .38 * Math.pow(.5 + .5 * Math.sin(p.tw + ht * p.ts), 2); if (g > 0) drop(tx + p.X * e, cy + p.Y * e, p, 15 + 14 * p.d, p.b * tw * g); } });
        R10name(x, yL + 56, 1, clamp((ht - .5) / .3), f, st.out, q, ['40,120,255', '150,200,255']); }
      ctx.restore(); } }; } };
