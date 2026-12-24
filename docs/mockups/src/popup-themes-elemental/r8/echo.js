// ===== The Echo: a point falls, thin rings race out, stop dead, and snap back one by one into it; then it goes off =====
OPTS.EC = { q: 3, name: 'The Echo', make(q, x, y, o) { const B = skyBase(q, x, y, o), { h, yL, ty, st } = B, tx = x, FY = .24, V = 560;
  const T = { fall: .06, land: .28, stop: .6, back: [.8, .97, 1.1], dur: .075, hit: 1.32 }; T.rel = T.hit; const out = [.222, .138, 0], R = out.map(d => (T.stop - T.land - d) * V), SP = [], cy = ty - h * .47;
  const come = i => T.back[i] + T.dur;                                   // when ring i is home
  const lev = t => T.back.reduce((n, _, i) => n + (t >= come(i) ? 1 : 0), 0), py = l => lerp(yL - 5, cy, [0, .4, .74, 1][l]);
  const ptY = t => { const l = lev(t); if (!l) return yL - 5; return lerp(py(l - 1), py(l), eOut(clamp((t - come(l - 1)) / .07))); };
  function burst() { st.hit = st.age; const bun = Array.from({ length: 6 }, () => rnd(0, 6.283)); for (let i = 0; i < 58; i++) { const cls = i < 6 ? 2 : i < 22 ? 1 : 0, an = cls === 2 ? clear(bun[0] + i * 1.05 + rnd(-.35, .35)) : Math.random() < .7 ? pick(bun) + rnd(-.3, .3) : rnd(0, 6.283), v = cls === 2 ? rnd(300, 430) : cls === 1 ? rnd(280, 620) : rnd(220, 760); SP.push({ x: tx, y: cy, vx: Math.cos(an) * v, vy: Math.sin(an) * v * .8 - 30, r: cls === 2 ? rnd(2.4, 3.2) : cls === 1 ? rnd(1.5, 2.3) : rnd(.7, 1.2), life: cls === 2 ? rnd(.55, .75) : cls === 1 ? rnd(.4, .65) : rnd(.26, .5), age: -rnd(0, .03) }); } }
  return { T, get done() { return st.dead; },
    update(dt) { st.age += dt; if (st.hit === undefined && st.age >= T.hit) burst(); for (const p of SP) { p.age += dt; if (p.age < 0) continue; const d = Math.exp(-3.6 * dt); p.vx *= d; p.vy *= d; p.x += p.vx * dt; p.y += p.vy * dt; } for (let i = SP.length - 1; i >= 0; i--) if (SP[i].age >= SP[i].life) SP.splice(i, 1); skyLife(B, dt, st.hit, q); },
    draw() { const t = st.age, f = skyFade(st), ht = st.hit === undefined ? -1 : t - st.hit; ctx.save(); ctx.globalAlpha = f;
      if (ht < 0) lit(() => {
        if (t < T.land) { const u = clamp((t - T.fall) / (T.land - T.fall)), p = u * u * .75 + u * .25, y0 = yL - 235, hy = lerp(y0, yL - 5, p), a = clamp(t / .08); needle(tx, Math.max(y0, hy - 20 - 95 * u), tx, hy, 5, BLU, .8 * a); needle(tx, Math.max(y0, hy - 10 - 60 * u), tx, hy, 2.4, HOT, a); glow(tx, hy, 24, BLU, a); glow(tx, hy, 8, '255,255,255', a); return; }
        const l = lev(t), k = t - T.land, hum = t > T.stop ? 1 : 0, last = l ? t - come(l - 1) : 9, kn = Math.exp(-last * 13), yy = ptY(t);
        if (k < .16) { const a = 1 - k / .16; glow(tx, yL - 4, 78, BLU, .9 * a, 1, .5); glow(tx, yL - 5, 26, '255,255,255', a); }
        // the light of the point on the ground under it, a step brighter with each ring
        glow(tx, yL, 46 + 12 * l + 26 * kn * (l ? 1 : 0), BLU, .22 + .09 * l + (l ? .3 * kn : 0), 1, FY);
        for (let i = 0; i < 3; i++) { const b = t - T.back[i]; if (b >= T.dur) continue; const run = Math.min(t, T.stop) - T.land - out[i]; if (run <= 0) continue; let r = run * V, a = 1, yy2 = yL;
          if (b > 0) { const p = v => { v = clamp(v); return v * v * v * .6 + v * .4; }, v = b / T.dur; for (let g = 3; g >= 1; g--) { const e = p(v - g * .16); if (v - g * .16 > 0 || g === 1) thin(tx, lerp(yL, py(i), e), R[i] * (1 - e), 1.2, .3 * (1 - g / 4), FY, .5); } r *= 1 - p(v); yy2 = lerp(yL, py(i), p(v)); }
          else if (t > T.stop) a = .8 + .2 * Math.exp(-(t - T.stop) * 20); thin(tx, yy2, r, b > 0 ? 2.3 : lerp(2.7, 1.15, clamp(r / 160)), a * lerp(1, .62, clamp(r / 175)), FY); }
        const s = [.42, .62, .84, 1.12][l] * (1 + .55 * kn * (l ? 1 : 0)) * (l === 3 ? 1 + .25 * clamp(last / .14) : 1), fl = .94 + .06 * Math.sin(t * 60); point(tx, yy, s * fl, 1, l ? 1 : .55); });
      if (ht >= 0) { lit(() => { const a = 1 - eOut(clamp(ht / .46));
          glow(tx, cy, 185, BLU, .95 * a); glow(tx, cy, 95, '140,190,255', a); { const w = flare(ht); glow(tx, yL - 1, 168, '255,255,255', w, 1, .2); glow(tx, yL - 3, 90, '255,255,255', w, 1, .24); glow(tx, cy, 78, '255,255,255', w); }   // a flat white plate where the rings met, and the point above it
          // the three rings let go at once, each at its own speed
          for (const [v, D, w] of [[1, .52, 3], [.52, .27, 1.5], [.3, .2, 1.2]]) { const u = ht / D; if (u < 1) thin(tx, yL, 18 + 172 * v * eOut(u), w * (1 - .4 * u), (v === 1 ? 1 : .6) * (1 - u * u), FY); }
          // at rest: three points keep going round it where the rings were, behind it and in front
          const g = clamp((ht - .35) / .5), br = .5 + .5 * Math.sin(ht * 2.1); glow(tx, ty - h * .5, h * .75, BLU, (.24 + .12 * br) * clamp(ht / .3)); glow(tx, ty - 4, 56, BLU, .45 * clamp(ht / .3), 1, FY); st.orb = g; if (g > 0) orbs(ht, g, -1);
          for (const p of SP) { if (p.age < 0) continue; const k = p.age / p.life, sp = Math.hypot(p.vx, p.vy), L = Math.min(26, sp * .05, Math.hypot(p.x - tx, p.y - cy) * .7); body(p.x, p.y, p.r * (1 - k * .5), k, 1 - k * k, p.x - p.vx / (sp || 1) * L, p.y - p.vy / (sp || 1) * L); } });
        reveal(q, tx, ty, h, ht); if (st.orb > 0) lit(() => orbs(ht, st.orb, 1)); R10name(x, yL + 56, 1, clamp((ht - .5) / .3), f, st.out, q, ['40,120,255', '150,200,255']); }
      ctx.restore(); } };
  function orbs(ht, g, side) { for (const [ph, r0] of [[.3, 2.5], [2.0, 1.8], [4.6, 2.1]]) { const n = 20; for (let j = n; j >= 0; j--) { const an = ph + (ht - j * .034) * 1.5, z = Math.sin(an); if (z * side < 0) continue; const X = tx + Math.cos(an) * 60, Y = ty - 5 + z * 60 * FY, d = .72 + .28 * z; if (j) glow(X, Y, r0 * 3 * (1 - j / (n + 4)) * d, j < 6 ? PALE : BLU, .75 * g * (1 - j / n)); else body(X, Y, r0 * d, .2, g * d); } } } } };
