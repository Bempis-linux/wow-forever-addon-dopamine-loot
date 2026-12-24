// ===== The Wisps: three small lights with minds of their own. The eager one shoots in and overshoots, the second takes the long way round, the third is still looking the other way. One goes off, two goes off, the late one notices, dashes in, THREE =====
OPTS.W3 = { q: 2, name: 'The Wisps', make(q, x, y, o) { const B = skyBase(q, x, y, o), { h, yL, ty, st } = B, tx = x, FY = .26, cy = ty - h * .52, SP = [], HANG = [];
  const T = { one: .56, two: .75, start: .81, dash: .89, dark: .84, hit: 1.0 }; T.rel = T.hit; const sd = rnd(0, 6.283);
  // where each one is at time t, as a turn round the spot: [distance, angle, how flat its circle lies]
  const LATE = [-122, -78];
  const pos = [
    t => { const u = clamp((t - .03) / .19), k = t - .22; let r, a = 2.75 + .55 * u; if (u < 1) r = 12 + 178 * (1 - u * u * .55 - u * .45); else { r = 12 - 34 * Math.exp(-k * 13) * Math.sin(k * 21); a += 15 * k; } return [tx + Math.cos(a) * r, cy + Math.sin(a) * r * .8]; },
    t => { const u = clamp((t - .07) / .47), k = Math.max(0, t - .54), r = (40 + 135 * Math.pow(1 - u, 1.7)) * (1 - eIn(clamp((t - .61) / .14))), a = -.55 - 7.9 * Math.pow(u, 1.12) - 12 * k; return [tx + Math.cos(a) * r, cy + Math.sin(a) * r * lerp(.62, .85, u)]; },
    t => { const k = t - .30, up = eOut(clamp((t - T.start) / .05)), e = clamp((t - T.dash) / (T.hit - T.dash)), g = Math.pow(e, 1.45), X = LATE[0] + 15 * Math.sin(k * 6.2 + 1) - 21 * up, Y = LATE[1] + 8 * Math.sin(k * 11) - 15 * up; return [tx + lerp(X, 0, g), cy + lerp(Y, 0, g) - Math.sin(g * 3.14) * 16]; }];
  // the late one, as it is now: it tears in from the far side, shoots past just over the spot, whips round in a tight loop and dives in, one unbroken line at full speed
  const NEW = o && o.late, V = { on: .54, loop: .80, dive: .905, x: -88, y: -62, r: 27 }, lx = V.x, ly = V.y;
  if (NEW) pos[2] = t => { if (t < V.loop) { const u = clamp((t - V.on) / (V.loop - V.on)), v = 1 - u; return [tx + v * v * 225 + 2 * v * u * 30 + u * u * lx, cy + v * v * 62 + (2 * v * u + u * u) * (ly + V.r)]; }
    const k = clamp((t - V.loop) / (V.dive - V.loop)), a = 1.5708 + 3.93 * k, r = V.r * (1 + .2 * Math.sin(k * 3.1416)), X = lx + Math.cos(a) * r, Y = ly + Math.sin(a) * r; if (t <= V.dive) return [tx + X, cy + Y];
    const g = Math.pow(clamp((t - V.dive) / (T.hit - V.dive)), 1.22); return [tx + lerp(X, 0, g) + 10 * Math.sin(g * 3.1416), cy + lerp(Y, 0, g) - 6 * Math.sin(g * 3.1416)]; };
  // one dance: all three come in from different sides on the same tightening spiral, all turning the same way. The first two leave it for the middle, one after the other; the third keeps to its circle, and every pop makes it brighter, faster and its circle tighter, until it winds into the middle itself
  const ONE = o && o.dance, S = (t, a, b) => { const u = clamp((t - a) / (b - a)); return u * u * (3 - 2 * u); }, pw = t => S(t, T.one, T.one + .1) * .45 + S(t, T.two, T.two + .1) * .55, dAt = [];
  if (ONE) { let A = 0; for (let i = 0; i <= 1100; i++) { const t = i / 1000; dAt.push(A); A += (4.6 + 5.6 * S(t, .05, .5) + 5 * S(t, .55, .72) + 9 * S(t, .74, .9) + 14 * S(t, .88, .99)) / 1000; }
    const turn = t => dAt[Math.max(0, Math.min(1100, Math.round(t * 1000)))] + (t < 0 ? t * 4.6 : 0), DN = [[2.95, .94, .50, -12, -.16], [.55, 1.08, .60, 9, .13], [-1.45, 1.0, .64, 0, -.05]], wide = t => 62 + 128 * Math.pow(Math.max(0, 1 - (t - .02) / .60), 1.8);
    [t => 1 - Math.pow(S(t, .36, .60) / S(T.one, .36, .60), 1.25), t => 1 - Math.pow(S(t, .53, .80) / S(T.two, .53, .80), 1.25), t => (1 + .16 * S(t, .3, .55)) * (1 - .13 * S(t, .55, .72)) * (1 - Math.pow(clamp((t - .72) / (T.hit - .72)), 2.7))].forEach((k, i) => { const [a0, sc, sq, dy, tl] = DN[i]; pos[i] = t => { const r = wide(t) * sc * Math.max(0, k(t)), a = a0 - turn(t), X = Math.cos(a) * r, Y = Math.sin(a) * r * sq; return [tx + X * Math.cos(tl) - Y * Math.sin(tl), cy + X * Math.sin(tl) + Y * Math.cos(tl) + dy * r / 100]; }; }); }
  const FEED = Array.from({ length: 10 }, (_, i) => ({ i: i % 2, d: (i >> 1) * .012, w: rnd(1.4, 2.8), b: rnd(-.5, .5), c: i % 3 ? GRN : SEA }));
  const W = [{ on: .03, off: T.one, r: 2.9, len: .15, amp: 5, sp: 34, c: [GRN, '150,255,120', GRN] }, { on: .07, off: T.two, r: 3.4, len: .22, amp: 7, sp: 22, c: [SEA, GRN, SEA] }, { on: NEW ? V.on : .33, off: T.hit, r: NEW ? 3.1 : 2.7, len: NEW ? .145 : .17, amp: 5, sp: 28, c: ['150,255,120', GRN, '190,255,140'] }];
  // a wisp: a hard little light, and a tail of five fine strands that wave along the way it came, out of step with each other
  if (ONE) { W[1].on = .03; W[2] = { on: .03, off: T.hit, r: 2.9, len: .17, amp: 5.5, sp: 28, c: W[2].c }; W[0].len = .17; W[1].len = .18; }
  const wisp = (i, t) => { const w = W[i]; if (t < w.on || t >= w.off) return; const pow = ONE && i === 2 ? pw(t) : 0; const p = pos[i], a = clamp((t - w.on) / .05), [X, Y] = p(t), n = 26, Q = []; for (let j = 0; j < n; j++) { const s = t - j / (n - 1) * w.len * (1 + .25 * pow); if (s < w.on - .02 || i === 2 && !NEW && !ONE && t > T.dash + .012 && s < T.dash - .004) break; const e = p(s); if (i === 2 && !NEW && !ONE) { const lag = (1 - clamp((t - T.start) / .05)) * j; e[0] -= lag * .85; e[1] -= lag * (.75 + .012 * j) - Math.sin(j * .28 - t * 13) * j * .13; } Q.push(e); }   // while the late one dawdles its tail floats up and away from it
    const near = clamp((w.off - t) / .07), full = 1 - near, wide = 1 + (pow ? .85 * pow : .35 * full);
    if (Q.length > 3) for (let k = 0; k < 5; k++) { const P = [], m = Q.length, L = Math.max(4, Math.ceil(m * [1, .9, .72, .82, .6][k])); for (let j = 0; j < L; j++) { const A = Q[Math.max(0, j - 1)], C = Q[Math.min(m - 1, j + 1)], dx = A[0] - C[0], dy = A[1] - C[1], d = Math.hypot(dx, dy) || 1, off = w.amp * [0, 1.9, -1.8, .9, -1][k] * Math.pow(j / n, .8) * (.75 + .5 * Math.sin(j * .3 - t * w.sp + k * 1.7)); P.push(Q[j][0] - dy / d * off, Q[j][1] + dx / d * off); } strand(P, [2.7, 2.1, 1.9, 1.3, 1.3][k] * (1 + .9 * pow), k ? w.c[k % 3] : GRN, a * [1, .8, .8, .7, .7][k], k ? 0 : .7, .1, .12); }
    glow(X, Y, 30 * wide, GRN, .85 * a); glow(X, Y, 12 * wide, '255,255,255', .9 * a); ctx.fillStyle = `rgba(255,255,255,${a})`; ctx.beginPath(); ctx.arc(X, Y, w.r * wide * (1 + .08 * Math.sin(t * 47 + i)), 0, 7); ctx.fill(); };
  const throwN = (X, Y, n, v0, v1, big) => { const a0 = rnd(0, 6.283), bun = Array.from({ length: 4 }, () => rnd(0, 6.283)); for (let i = 0; i < n; i++) { const c2 = i < big, an = c2 ? clear(a0 + i * 1.6 + rnd(-.4, .4)) : Math.random() < .6 ? pick(bun) + rnd(-.35, .35) : rnd(0, 6.283), v = c2 ? rnd(v0, v1) * .75 : rnd(v0, v1); SP.push({ x: X, y: Y, ox: X, oy: Y, vx: Math.cos(an) * v, vy: Math.sin(an) * v * .85 - 20, r: c2 ? rnd(2, 2.7) : Math.random() < .4 ? rnd(1.2, 1.8) : rnd(.6, 1), life: (c2 ? rnd(.5, .75) : rnd(.22, .5)) * (st.hit === undefined ? .4 : 1), age: rnd(.008, .03) }); } };
  // what stays: a few plain sparks, uneven, drifting up beside the item, never over it
  for (let i = 0; i < 13; i++) { const s = i % 2 ? 1 : -1; HANG.push({ x: s * rnd(16, 58), y: rnd(-h * .9, 0), v: rnd(5, 13), r: Math.random() < .3 ? rnd(1.3, 1.8) : rnd(.6, 1.1), ph: rnd(0, 6.283), w: rnd(.8, 1.7), T: rnd(1.5, 2.9), c: Math.random() < .25 }); }
  // the loosened tails: three sprays of strands, one for each wisp, flung out along the ground
  const OUT = [.35, 2.3, 4.35].flatMap((a, m) => { const L = rnd(50, 70), tw = rnd(1.1, 1.5); return Array.from({ length: 7 }, (_, k) => ({ a: a - (k / 6 - .3) * 1.35, L: L * rnd(.7, 1.05), tw: tw + rnd(-.1, .1), d: rnd(-.012, .012), D: rnd(.3, .42), w: k % 3 === 1 ? rnd(2, 2.7) : rnd(.8, 1.6), c: m === 1 ? SEA : k % 3 ? GRN : '150,255,120', b: rnd(.65, 1) })); });
  let n = 0; const POP = [];
  const pop = i => { const [X, Y] = pos[i](W[i].off); POP.push({ x: X, y: Y, t: W[i].off, i }); throwN(X, Y, 10 + i * 6, 120, 330 + i * 60, 2); };
  // the seed they leave: each pop makes it bigger, then it folds up to a point
  const seed = t => { if (ONE) return 0; const a = t >= T.one ? 1 : 0, b = t >= T.two ? 1 : 0; if (!a) return 0; return (4 + 4 * Math.exp(-(t - T.one) * 14) + (b ? 7 + 6 * Math.exp(-(t - T.two) * 14) : 0)) * (1 - .9 * eIn(clamp((t - T.two - .035) / .055))); };
  return { T, path: pos, get done() { return st.dead; },
    update(dt) { const t0 = st.age; st.age += dt; for (; n < 2 && st.age >= W[n].off; n++) pop(n); if (st.hit === undefined && st.age >= T.hit) { st.hit = st.age; throwN(tx, cy, 34, 200, 620, 5); }
      for (const p of SP) { p.age += dt; const d = Math.exp(-4 * dt); p.vx *= d; p.vy *= d; p.x += p.vx * dt; p.y += p.vy * dt; } for (let i = SP.length - 1; i >= 0; i--) if (SP[i].age >= SP[i].life) SP.splice(i, 1); skyLife(B, dt, st.hit, q); },
    draw() { const t = st.age, f = skyFade(st), ht = st.hit === undefined ? -1 : t - st.hit; ctx.save(); ctx.globalAlpha = f;
      const sparks = () => { for (const p of SP) { const k = p.age / p.life, sp = Math.hypot(p.vx, p.vy) || 1, L = Math.min(20, sp * .045, Math.hypot(p.x - p.ox, p.y - p.oy) * .7); body(p.x, p.y, p.r * (1 - k * .5), k, 1 - k * k, p.x - p.vx / sp * L, p.y - p.vy / sp * L); } };
      if (ht < 0) lit(() => { const s = seed(t), dk = t > T.dark; glow(tx, yL, 60, GRN, (.16 * clamp((t - .15) / .2) + .16 * n) * (1 - clamp((t - .8) / .05)), 1, FY);
        if (s) { if (dk) point(tx, cy, .5, 1, .75); else { glow(tx, cy, s * 3.6, GRN, .7); glow(tx, cy, s * 2.2, SEA, .4); glow(tx, cy, s * 1.5, '255,255,255', 1); glow(tx, cy, s, '255,255,255', 1);
          for (let k = 0; k < 6 + 6 * n; k++) { const P = [], a0 = k * 2.4 + t * (11 + k % 4 * 2) * (k % 2 ? 1 : -1), r = s * (1 + .12 * (k % 5)); for (let j = 0; j < 12; j++) { const a = a0 - j * .13 * (k % 2 ? 1 : -1), c = Math.cos(a) * r, d = Math.sin(a) * r * (.5 + .1 * (k % 4)), z = k * .9; P.push(tx + c * Math.cos(z) - d * Math.sin(z), cy + c * Math.sin(z) + d * Math.cos(z)); } strand(P, 1.1 + s * .06, k % 3 ? GRN : SEA, .85, 0, .3, 0); } } }
        if (ONE) { for (const s of FEED) { const t0 = [T.one, T.two][s.i] + s.d, u = (t - t0) / .15; if (u <= 0 || u >= 1.3) continue; const e = pos[2](t), P = []; for (let j = 0; j < 14; j++) { const v = u - j * .03; if (v < 0) break; if (v > 1) continue; const g = v * v * (3 - 2 * v), m = Math.sin(v * 3.14) * s.b * 34, dx = e[0] - tx, dy = e[1] - cy, d = Math.hypot(dx, dy) || 1; P.push(tx + dx * g - dy / d * m, cy + dy * g + dx / d * m); } strand(P, s.w, s.c, .95, .3, .2, .12); } const p2 = pw(t); if (p2 > 0) glow(tx, cy, 46 + 30 * p2, GRN, .3 * p2 * (1 - clamp((t - .9) / .1) * .3)); }
        for (let i = 0; i < 3; i++) wisp(i, t);
        for (const p of POP) { const k = t - p.t, S = .62 + p.i * .2, a = 1 - eOut(clamp(k / .16)); if (a <= .01) continue; glow(p.x, p.y, 62 * S, GRN, .95 * a); glow(p.x, p.y, 24 * S, '255,255,255', k < .035 ? 1 : a * a); thin(p.x, p.y, 6 + 32 * S * eOut(clamp(k / .13)), 1.7, (1 - clamp(k / .13)) ** 1.2, 1); }
        sparks(); });
      else { lit(() => { const a = 1 - eOut(clamp(ht / .38)), w = flare(ht);
          glow(tx, cy, 135, GRN, .95 * a); glow(tx, cy, 70, '150,255,150', a); glow(tx, yL - 1, 112, '255,255,255', w * .9, 1, .2); glow(tx, cy, 48, '255,255,255', w, .7, 1.2);
          { const u = ht / .4; if (u < 1) thin(tx, yL, 12 + 68 * eOut(u), 2.4 * (1 - .4 * u), 1 - u * u, FY); }
          for (const s of OUT) { const u = (ht - s.d) / s.D; if (u <= 0 || u >= 1) continue; const P = []; for (let j = 0; j < 24; j++) { const v = (ht - s.d - j * .0075) / s.D; if (v < 0) break; const e = eOut(v), r = 14 + s.L * e, an = s.a + s.tw * (.6 * e + .4 * v); P.push(tx + Math.cos(an) * r, yL - 1 + Math.sin(an) * r * FY); } strand(P, s.w, s.c, s.b * Math.min(1, 1.6 * (1 - u)) * (1 - u * u), s.w > 1.9 ? .3 : 0, .3, .1); }
          const g = clamp(ht / .35); glow(tx, ty - h * .5, h * .72, GRN, .24 * g); glow(tx, ty - 4, 52, GRN, .42 * g, 1, FY);
          for (const p of HANG) { const u = ((ht + p.ph) % p.T) / p.T, al = clamp((ht - .12) / .3) * Math.sin(u * 3.14) * (.7 + .3 * Math.sin(ht * 7 + p.ph)); if (al > .02) { const X = tx + p.x + Math.sin(ht * p.w + p.ph) * 4, Y = ty + p.y - (u - .5) * p.T * p.v; glow(X, Y, p.r * 5, p.c ? SEA : GRN, .7 * al); ctx.fillStyle = `rgba(232,255,226,${al.toFixed(3)})`; ctx.beginPath(); ctx.arc(X, Y, p.r, 0, 7); ctx.fill(); } }
          sparks(); });
        reveal(q, tx, ty, h, ht); R10name(x, yL + 52, 1, clamp((ht - .3) / .28), f, st.out, q, ['34,200,70', '150,255,160']); }
      ctx.restore(); } }; } };
// ---------- sound: three small voices (quick, sing-song, sleepy), two soft pops climbing, a breath, the hit ----------
defSound('W3', 2, () => { const k = pick([1, 1, 1.1225, .8909]), chirp = (f, at, g) => { tone(f * k, .09, g, 'sine', at, 1.35, .015); };
  chirp(880, .05, .03); chirp(1175, .13, .026); bell(784 * k, .3, .02, .12); bell(988 * k, .3, .018, .28); bell(880 * k, .3, .016, .42); chirp(660, .40, .018);
  [[587, .56], [784, .75]].forEach(([f, at], i) => { tone(170 + 25 * i, .12, .12 + .03 * i, 'sine', at, .6, .004); bell(f * k, .35, .05 + .01 * i, at); });
  chirp(1320, .81, .024); tone(330 * k, .11, .03, 'sine', .87, 2.4, .05);
  const hit = 1.0; tone(150, .08, .16, 'sine', hit, .4, .004); tone(98, .7, .34, 'sine', hit, .5, .004); [1, 1.5, 2].forEach((m, i) => bell(523 * k * m, 1.1, .05 - i * .012, hit + .02 + i * .045)); });
// the version where all three dance in together
OPTS.W5 = { q: 2, name: 'The Wisps', make: (q, x, y, o) => OPTS.W3.make(q, x, y, { ...o, dance: true }) };
defSound('W5', 2, () => { const k = pick([1, 1, 1.1225, .8909]); [[587, .06], [740, .13], [880, .21]].forEach(([f, at], i) => bell(f * k, .3, .022, at)); tone(294 * k, .55, .02, 'sine', .05, 1.5, .2);
  [[587, .56], [784, .75]].forEach(([f, at], i) => { tone(170 + 25 * i, .12, .12 + .03 * i, 'sine', at, .6, .004); bell(f * k, .35, .05 + .01 * i, at); bell(f * k * 1.5, .22, .02 + .01 * i, at + .07); });
  tone(440 * k, .25, .034, 'sine', .75, 2, .14);
  const hit = 1.0; tone(150, .08, .16, 'sine', hit, .4, .004); tone(98, .7, .34, 'sine', hit, .5, .004); [1, 1.5, 2].forEach((m, i) => bell(523 * k * m, 1.1, .05 - i * .012, hit + .02 + i * .045)); });
// the version with the late wisp that never stands still
OPTS.W4 = { q: 2, name: 'The Wisps', make: (q, x, y, o) => OPTS.W3.make(q, x, y, { ...o, late: true }) };
defSound('W4', 2, () => { const k = pick([1, 1, 1.1225, .8909]), chirp = (f, at, g) => { tone(f * k, .09, g, 'sine', at, 1.35, .015); };
  chirp(880, .05, .03); chirp(1175, .13, .026); bell(784 * k, .3, .02, .12); bell(988 * k, .3, .018, .28); bell(880 * k, .3, .016, .42);
  [[587, .56], [784, .75]].forEach(([f, at], i) => { tone(170 + 25 * i, .12, .12 + .03 * i, 'sine', at, .6, .004); bell(f * k, .35, .05 + .01 * i, at); });
  tone(520 * k, .22, .026, 'sine', .55, 1.7, .05); chirp(1319, .81, .024); tone(740 * k, .1, .03, 'sine', .905, 1.9, .03);
  const hit = 1.0; tone(150, .08, .16, 'sine', hit, .4, .004); tone(98, .7, .34, 'sine', hit, .5, .004); [1, 1.5, 2].forEach((m, i) => bell(523 * k * m, 1.1, .05 - i * .012, hit + .02 + i * .045)); });
