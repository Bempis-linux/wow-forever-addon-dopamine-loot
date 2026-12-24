// ===== The Breaker: a thin line of light far off that comes at you, rises, curls over the spot and crashes =====
// One stroke of light. Far away it is a flat line on the horizon; its distance shrinks evenly, so on screen (everything / z)
// it grows and speeds up by itself. Near, the stroke is bent by one number, the curl: 0 is flat, 1 is a breaking wave.
OPTS.BK = { q: 3, name: 'The Breaker', make(q, x, y, o) { const B = skyBase(q, x, y, o), { h, yL, ty, st } = B, tx = x, T = { go: .1, up: .84, fall: 1.0, hit: 1.09 }; T.rel = T.hit;
  const HZ = yL - 62, N = 56, LEN = 415, SP = [], DR = [];
  const state = t => { const u = clamp((t - T.go) / (T.up - T.go)), z = lerp(10, 1, Math.pow(u, 1.1)), near = (1 / z - .1) / .9;
    let len = lerp(38, LEN, near), curl = Math.pow(near, .8) * .93, base = lerp(HZ, yL - 2, near), th = lerp(1.1, 7.4, near), a = clamp(t / .2) * lerp(.8, 1, near), v = 0;
    if (t > T.up) { const k = (t - T.up) / (T.fall - T.up); curl += .11 * Math.min(1, k); len *= 1 + .05 * Math.min(1, k); th += .8 * Math.min(1, k); }   // it never stands still: the lip keeps creeping over
    if (t > T.fall) { v = clamp((t - T.fall) / (T.hit - T.fall)); curl += .14 * v; }
    return { len, curl, base, th, a, near, v }; };
  // the stroke: which way it heads at each point along it. It climbs, bends over, and the lip comes back in underneath
  const head = m => m < .5 ? 1.2 * Math.sin(m / .5 * Math.PI / 2) ** 2 : lerp(1.2, -3.05, Math.pow((m - .5) / .5, 1.25));
  const shape = s => { const P = []; let X = 0, Y = 0; for (let i = 0; i <= N; i++) { P.push([X, Y]); const m = (i + .5) / N, step = s.len / N * (m > .5 ? lerp(1, lerp(1, .62, s.curl), (m - .5) / .5) : 1), an = head(m) * s.curl; X += Math.cos(an) * step; Y -= Math.sin(an) * step; }
    // the hollow of the wave stands over the spot; while it is flat, its middle does
    const eye = P[Math.round(N * .86)][0] - 6, mid = P[N >> 1][0], cx = lerp(mid, eye, clamp(s.curl * 1.1)), w = s.v; return P.map(([px, py], i) => { const X2 = tx + px - cx, Y2 = s.base + py, p = clamp(w * 1.55 - (1 - i / N) * .55) ** 2;   /* the lip goes first, the back of the wave after it */ return [lerp(X2, tx, p * .7), lerp(Y2, yL - 2, p), Math.pow(Math.sin(Math.PI * Math.pow(i / N, lerp(1, 1.75, clamp(s.curl)))), lerp(.75, 1.15, clamp(s.curl)))]; }); };
  const line = (s, a, halo) => { const P = shape(s); if (halo) for (let i = 1; i < N; i++) { const [px, py, e] = P[i]; glow(px, py, (s.th * 3.4 + 5) * (.3 + .7 * e), BLU, .2 * a * e); }
    for (const [w, c, aa] of halo ? [[2.1, BLU, .55], [1, HOT, 1]] : [[1.9, BLU, 1]]) { const L = [], R = []; for (let i = 0; i <= N; i++) { const [px, py, e] = P[i], [ax, ay] = P[Math.max(0, i - 1)], [bx, by] = P[Math.min(N, i + 1)], d = Math.hypot(bx - ax, by - ay) || 1, k = s.th * w * e / 2 / d; L.push([px - (by - ay) * k, py + (bx - ax) * k]); R.push([px + (by - ay) * k, py - (bx - ax) * k]); }
      ctx.fillStyle = `rgba(${c},${aa * a})`; ctx.beginPath(); for (const [X, Y] of L) ctx.lineTo(X, Y); for (const [X, Y] of R.reverse()) ctx.lineTo(X, Y); ctx.fill(); } return P; };
  function crash() { st.hit = st.age;
    // spray: up and forward, the way the wave was going, in uneven bunches; sharp, and gone before it can fall
    const bun = [-2.15, -1.16, -.98, -.74, -.4, -.2]; for (let i = 0; i < 44; i++) { const cls = i < 5 ? 2 : i < 20 ? 1 : 0, back = Math.random() < .24, an = cls === 2 ? clear(back ? rnd(-2.7, -2.1) : pick(bun)) : back ? rnd(-2.95, -1.9) : Math.random() < .75 ? pick(bun) + rnd(-.16, .16) : rnd(-1.9, -.1), v = (cls === 2 ? rnd(300, 480) : cls === 1 ? rnd(300, 740) : rnd(240, 900)) * (back ? .8 : 1.12); SP.push({ x: tx + rnd(-20, 20), y: ty - 4, vx: Math.cos(an) * v, vy: Math.sin(an) * v * .86, r: cls === 2 ? rnd(2.4, 3.1) : cls === 1 ? rnd(1.4, 2.1) : rnd(.7, 1.1), life: cls === 2 ? rnd(.55, .75) : cls === 1 ? rnd(.4, .68) : rnd(.26, .52), age: -rnd(0, .03) }); } }
  const flat = (hw, w, a) => { glow(tx, ty + 4, hw, BLU, a, 1, w * 3.4 / hw); glow(tx, ty + 4, hw * .8, PALE, .8 * a, 1, w * 1.7 / hw); const g = ctx.createLinearGradient(tx - hw, 0, tx + hw, 0); for (const [u, v] of [[0, 0], [.32, .95], [.68, .95], [1, 0]]) g.addColorStop(u, `rgba(${HOT},${v * a})`); ctx.fillStyle = g; ctx.beginPath(); ctx.ellipse(tx, ty + 4, hw, w / 2, 0, 0, 7); ctx.fill(); };
  return { T, get done() { return st.dead; },
    update(dt) { st.age += dt; const t = st.age; if (st.hit === undefined && t >= T.hit) crash();
      // fine points torn off the back of the crest while it runs in
      if (t > .5 && t < T.fall) { st.m = (st.m || 0) + dt * 110 * clamp((t - .5) / .3); const s = state(t), P = shape(s); while (st.m >= 1) { st.m--; const [px, py] = P[Math.floor(rnd(.42, .8) * N)]; DR.push({ x: px, y: py - s.th / 2, vx: -rnd(20, 120) * s.near, vy: -rnd(20, 90) * s.near, r: rnd(.5, 1.3) * (.5 + .5 * s.near), life: rnd(.16, .38), age: 0 }); } }
      for (const L of [SP, DR]) { for (const p of L) { p.age += dt; if (p.age < 0) continue; const d = Math.exp(-(L === SP ? 3.4 : 2) * dt); p.vx *= d; p.vy *= d; p.x += p.vx * dt; p.y += p.vy * dt; } for (let i = L.length - 1; i >= 0; i--) if (L[i].age >= L[i].life) L.splice(i, 1); }
      skyLife(B, dt, st.hit, q); },
    draw() { const t = st.age, f = skyFade(st), ht = st.hit === undefined ? -1 : t - st.hit; ctx.save(); ctx.globalAlpha = f;
      if (ht < 0) lit(() => { const s = state(t), pool = s.near * s.near;
        glow(tx, HZ + 2, 62, BLU, .32 * s.a * (1 - s.near), 1.6, .16);                                                          // the far glow on the horizon
        glow(tx, yL, 120, BLU, .3 * pool + .5 * s.v, 1, .24); glow(tx, yL, 44, PALE, .45 * pool * pool + .5 * s.v, 1, .24);      // its light reaches the spot before it does
        for (let i = 8; i >= 1; i--) { const b = t - i * .0036; if (b > .5) line(state(b), s.near * .15 * (1 - i / 9), false); }   // the smear of its own speed, soft and blue
        const P = line(s, s.a, true), [lx, ly] = P[Math.round(N * .9)]; if (s.near > .75) glow(lx, ly, 46, PALE, .55 * clamp((s.near - .75) * 5));
        for (const p of DR) body(p.x, p.y, p.r, .3 + p.age / p.life * .6, 1 - (p.age / p.life) ** 2); });
      if (ht >= 0) { lit(() => { const a = 1 - eOut(clamp(ht / .46));
          glow(tx, yL - 36, 178, BLU, .95 * a); glow(tx, yL - h * .4, 94, '140,190,255', a); { const w = flare(ht); glow(tx + 8, ty - 12, 92, '255,255,255', w, 2.1, .62); glow(tx + 5, ty - 26, 78, '255,255,255', w, 1.35, 1); glow(tx + 40, ty - 4, 100, HOT, .8 * w, 1.9, .2); }   // low, wide and thrown forward
          // the line itself again: the crash throws it out flat along the ground, and it draws in to lie still under the item, a horizon
          const k = clamp(ht / .16), w = eInOut(clamp((ht - .2) / .5)), br = .5 + .5 * Math.sin(ht * 1.7), hw = lerp(lerp(30, 178, eOut(k)), 92, w); flat(hw, lerp(4.4, 1.6, clamp(ht / .55)), lerp(1, .85, w)); glow(tx, ty + 4, hw, BLU, lerp(.8, .42 + .16 * br, w), 1, .13);
          const g = clamp((ht - .3) / .5); glow(tx, ty - h * .5, h * .75, BLU, (.22 + .1 * br) * clamp(ht / .3));
          for (let i = 0; i < 4; i++) { const c = (ht * [.16, .12, .19, .14][i] + [.1, .55, .35, .8][i]) % 1, d = i % 2 ? 1 : -1; body(tx + d * 86 * c, ty + 4, 1.2, .3, Math.sin(c * Math.PI) * g); }
          for (const p of SP) { if (p.age < 0) continue; const c = p.age / p.life, sp = Math.hypot(p.vx, p.vy) || 1, L = Math.min(46, sp * .075, Math.hypot(p.x - tx, p.y - ty + 4) * .7); body(p.x, p.y, p.r * (1 - c * .5), c, 1 - c * c, p.x - p.vx / sp * L, p.y - p.vy / sp * L); } });
        reveal(q, tx, ty, h, ht); R10name(x, yL + 56, 1, clamp((ht - .5) / .3), f, st.out, q, ['40,120,255', '150,200,255']); }
      ctx.restore(); } }; } };
