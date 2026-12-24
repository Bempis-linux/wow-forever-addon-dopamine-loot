function showerFall() { [.39, .49, .58, .66].forEach((at, i) => { tone(SCALE[i % 5] * 2, .2, .035 + i * .012, 'sine', at, .7, .005); tone(SCALE[i % 5] * 3, .14, .015 + i * .005, 'sine', at + .01, .8, .005); tone(90 - i * 6, .22, .07 + i * .025, 'sine', at, .6); }); }
defSound('XRs2', 3, () => { showerFall(); const c = .88, hit = c + .26; tone(120, .1, .12, 'sine', c, .6); tone(200, .26, .05, 'sine', c + .02, 2.2, .2);   // the suck: a soft rising note, then a hush
  tone(80, 1.5, .58, 'sine', hit, .45); tone(40, 2.1, .42, 'sine', hit); tone(160, .1, .22, 'sine', hit, .35); [1, 1.5, 2, 3].forEach((m, i) => bell(SCALE[2] * m, 1.4, .042 - i * .008, hit + .05 + i * .05)); });
function showerLocked(END) { const IE = END === 'IE'; return { q: 3, name: IE ? 'Shooting-star shower: implode, then explode' : 'Shooting-star shower: triple shockwave',
  desc: `<b>Shooting-star shower (Rare).</b> The spot stirs and a glimmer opens straight above it. Five meteors with white-hot heads and blue tails fall straight down one after another. The first four land close around the spot, each harder than the last, each leaving glittering bits of star and knocking a blue glow on the spot one step brighter. The fifth is a comet, a big flickering head and a thick tail shedding sparks, and lands right on it: a white-hot flash along the ground, sparks in a ring, and the item is revealed white-hot, cooling to blue, while the comet's light bursts out in a tight ring of star pieces round it, hangs for a blink and snaps back into the item. That lights it: no ground mark at the end, the item keeps the star's light, a soft blue aura that breathes around it, motes of it drifting up.`,
  make(q, x, y, o) { const B = skyBase(q, x, y, o), { sc, h, yL, tx, ty, PS, FY, st, side } = B, N = 5, sw = Math.max(.6, side), sp = 46 * sc * sw;
    const RAD = [tx, yL - 250 * sc];   // where the glimmer opens: straight above the spot, below the top of the screen   // the radiant: where the shower comes from
    const gaps = [0, .1, .19, .27, .38], t0 = .24, M = [1, 1.3, 1.7, 2.2, 4.2];
    const stars = gaps.map((g, i) => { const last = i === N - 1, OFF = [[-52, 7], [46, -6], [-30, -9], [26, 9]], ex = tx + (last ? 0 : OFF[i][0] * sc * sw), ey = yL + (last ? 0 : OFF[i][1] * sc);
      const sx = ex, sy = ey - (last ? 250 : 210 + rnd(-15, 15)) * sc, ang = Math.PI / 2;
      return { i, m: M[i], at: t0 + g, dur: last ? .26 : .15, ex, ey, sx, sy, ang, last, hit: false, w: .5 + i * .14 }; });
    stars.forEach(s => { const n = s.last ? 10 : 3 + s.i, R0 = (s.last ? 26 : 8 + 3 * s.i) * sc; s.specks = Array.from({ length: n }, () => { const a = rnd(0, 6.28), r = Math.sqrt(Math.random()) * R0; return { x: s.ex + Math.cos(a) * r, y: s.ey + Math.sin(a) * r * FY, ph: rnd(0, 6), sp: rnd(3, 7), s: rnd(.8, 1.4) }; }); });
    // the finale: pieces of the last star thrown up by the hit fall back round the item and stay in the ground glittering
    const shards = Array.from({ length: 16 }, () => { const a = rnd(0, 6.28), r = rnd(30, 95) * sc * sw, dx = Math.cos(a) * r, dy = Math.sin(a) * r * FY, T = rnd(.55, .95); return { dx, dy, T, up: rnd(170, 260) * sc, ph: rnd(0, 6), sp: rnd(3, 7) }; });
    const motes = Array.from({ length: 10 }, () => ({ x: tx + rnd(-30, 30) * sc, ph: rnd(0, 1), sp: rnd(.6, 1) }));
    const shardAt = (d, k) => { const u = clamp(k / d.T); return [tx + d.dx * u, yL + d.dy * u - d.up * 4 * u * (1 - u) - 6 * sc * (1 - u)]; };
    const SUCK = .14, HOLD = .26, WAVES = [0, .22, .44], AU = IE ? .3 : .7, NAME = IE ? .55 : .85;
    // not a drawn pattern (the user: the sparks looked "perfect"): clumps and gaps, a wide mix of sizes and speeds,
    // curved paths, staggered arrivals with the big pieces leading
    const clumps = Array.from({ length: 5 }, () => rnd(0, 6.283)), RG = Array.from({ length: 24 }, () => Math.random());
    const ring = Array.from({ length: 26 }, () => { const big = Math.random() < .25, s2 = big ? rnd(1.3, 1.9) : rnd(.45, 1.1); return { a: (Math.random() < .75 ? pick(clumps) + rnd(-.4, .4) : rnd(0, 6.283)), r: rnd(60, 140) * sc * Math.max(.75, side), s: s2, d0: big ? rnd(0, .02) : rnd(.01, .05), d1: big ? rnd(.07, .09) : rnd(.08, .11), curl: rnd(-.9, .9), b: rnd(.55, 1) }; });
    const rays = Array.from({ length: 28 }, () => ({ a: (Math.random() < .6 ? pick(clumps) + rnd(-.5, .5) : rnd(0, 6.283)), L: rnd(45, 175) * sc * side ** .5, w: rnd(.35, 1.7), d: rnd(0, .07), sp: rnd(.6, 1.4), b: rnd(.5, 1), bend: rnd(-.25, .25) }));
    const spark = (x0, y0, ang, d, life, w, b, seed) => { if (life >= 1) return; const hx = x0 + Math.cos(ang) * d, hy = y0 + Math.sin(ang) * d, hot = 1 - life, fl = .75 + .25 * Math.sin(seed * 7 + life * 40), sz = w * sc * (2 + 4.5 * hot);
      const tl = (6 + 16 * hot) * sc * w; for (let k = 1; k <= 3; k++) { const f2 = k / 3; lglow(hx - Math.cos(ang) * tl * f2, hy - Math.sin(ang) * tl * f2, sz * (1 - f2 * .7), '60,140,255', .5 * b * hot * (1 - f2)); }
      lglow(hx, hy, sz * 2.6, '60,140,255', .9 * b * fl * (.35 + .65 * hot)); lglow(hx, hy, sz * .9, hot > .45 ? '235,244,255' : '120,180,255', b * fl * (.4 + .6 * hot));
      if (life > .45) for (let k = 0; k < 3; k++) { const back = (k + 1) * 5 * sc * w * (life - .4) * 3, jx = Math.sin(seed * 13 + k * 5) * 3 * sc, jy = Math.cos(seed * 11 + k * 3) * 3 * sc; lglow(hx - Math.cos(ang) * back + jx, hy - Math.sin(ang) * back + jy, 1.6 * sc, '120,180,255', .6 * b * (1 - life) * (.5 + .5 * Math.sin(seed + life * 60 + k))); } };
    const glints = Array.from({ length: 6 }, (_, i) => ({ a: i / 6 * 6.28, ph: rnd(0, 1), sp: rnd(.25, .4) }));
    const ITEM = ht => { const hp = h * popIn(ht), turn = .3 * Math.sin(ht * .8), white = Math.exp(-ht * 2.2), blue = Math.exp(-ht * .7), au = clamp((ht - AU) / .35), br = .5 + .5 * Math.sin(ht * 2.2);
      // the aura: the item keeps the star's light, a soft blue around it that breathes, motes of it drifting up
      if (au > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const ig = Math.exp(-Math.max(0, ht - AU) * 5) * (ht >= AU ? 1 : 0); lglow(tx, ty - hp * .5, hp * .8 * (.92 + .16 * br + .3 * ig), '40,120,255', (.35 + .25 * br + .3 * ig) * au); lglow(tx, ty - 6 * sc, 30 * sc, '90,160,255', (.3 + .15 * br) * au); ctx.restore(); }
      stuck(q, tx, ty, hp, 0, 0, 0, turn);
      if (au > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; tintModel(q, tx, ty - hp / 2, hp, turn, Math.PI, '90,160,255', .9, 0, (.3 + .15 * br) * au);
        for (const g of glints) { const k = (ht * g.sp + g.ph) % 1, a = g.a + ht * .5, gx = tx + Math.cos(a) * 24 * sc * (1 - k * .4), gy = ty - 8 * sc - k * hp * .95; lglow(gx, gy, 4.5 * sc, '60,140,255', .8 * Math.sin(k * Math.PI) * au); lglow(gx, gy, 1.2 * sc, '255,255,255', .8 * Math.sin(k * Math.PI) * au); } ctx.restore(); }
      ctx.save(); ctx.globalCompositeOperation = 'lighter'; if (white > .02) tintModel(q, tx, ty - hp / 2, hp, turn, Math.PI, '255,246,232', .95, 0, .55 * white);
      if (blue > .02) { ctx.beginPath(); ctx.rect(tx - 200, ty - hp * 1.2, 400, hp * 1.2 - HIDE(9 * sc) + .5); ctx.clip(); tintModel(q, tx, ty - hp / 2, hp, turn, Math.PI, '120,170,255', .9, 0, .7 * blue * (1 - white * .6), .45); } ctx.restore(); };
    function touch(s) { s.hit = true; s.ht = st.age; st.pool = (st.pool || 0) + 1; st.knock = st.age;
      const fx = Math.cos(s.ang), fy = Math.sin(s.ang);
      if (!s.last) { 
        for (let i = 0; i < Math.round(12 * s.m * s.m); i++) { const a = Math.atan2(-.5, fx) + rnd(-.7, .5) + (Math.random() < .3 ? Math.PI * .7 : 0), v = rnd(160, 420) * sc * (.5 + .3 * s.m); PS.add({ x: s.ex, y: s.ey - 2, vx: Math.cos(a) * v, vy: Math.sin(a) * v, g: 1300, drag: 1, s: rnd(1.2, 2) * sc, life: rnd(.35, .6), rgb: i % 3 ? '70,150,255' : '230,240,255', land: s.ey + rnd(-2, 4) }); }
        if (false) PS.add({ kind: 'chunk', x: s.ex, y: s.ey - 2, vx: fx * rnd(120, 260) * sc, vy: -rnd(120, 240), g: 1400, drag: .6, s: rnd(1.8, 3) * sc, life: rnd(.7, 1), vr: rnd(-12, 12), land: s.ey + rnd(0, 5), c: '#2a2622' });
        return; }
      st.c = st.age; if (!IE) st.hit = st.age; else st.det = st.age + HOLD;
      }
    return { get done() { return st.dead; },
      cam() { return null; },
      update(dt) { st.age += dt; for (const s of stars) if (!s.hit && st.age >= s.at + s.dur) touch(s); if (st.det !== undefined && st.hit === undefined && st.age >= st.det) st.hit = st.age;
        // sparks shed off each head in flight
        for (const s of stars) { const u = (st.age - s.at) / s.dur; if (u < 0 || u >= 1 || s.hit) continue; const p = eIn(u) * .6 + u * .4, hx = lerp(s.sx, s.ex, p), hy = lerp(s.sy, s.ey, p); for (let n = 0; n < (s.last ? 3 : 1); n++) if (Math.random() < (s.last ? .9 : .5)) PS.add({ x: hx + rnd(-1, 1) * (s.last ? 14 : 2) * sc, y: hy - rnd(0, 30) * sc, vx: rnd(-40, 40), vy: -60, g: 500, drag: 2, s: rnd(.9, 1.5) * sc, life: rnd(.25, .45), rgb: '170,205,255' }); }
        if (st.hit !== undefined && st.out < 0 && st.age - st.hit > .7) { st.m = (st.m || 0) + dt * 2; while (st.m >= 1) { st.m--; const s = pick(stars); if (!s.last) continue; PS.add({ kind: 'ember', x: s.ex + rnd(-8, 8) * sc, y: s.ey, vx: rnd(-6, 6), vy: -rnd(16, 40), drag: .5, g: -6, wob: 12, s: rnd(1, 1.6) * sc, life: rnd(1.2, 2), rgb: Math.random() < .3 ? '255,244,228' : '150,190,255' }); } }
        PS.step(dt); skyLife(B, dt, st.hit, q); },
      draw() { const t = st.age, f = skyFade(st), ht = st.hit !== undefined ? t - st.hit : -1; ctx.save(); ctx.globalAlpha = f;
        // where each star landed: a faint dent, and bits of star in the ground glittering (no scorch: stars don't burn
        // down like the Sky beam); the blue under them settles to a low glow that stays
        for (const s of stars) { if (!s.hit) continue; const k = t - s.ht, cool = Math.exp(-k * (s.last ? 1.2 : 2.2)), Rr = (s.last ? 30 : 9 + 3 * s.i) * sc, gone = 1 - clamp((t - (st.hit === undefined ? 99 : st.hit) - .9) / .9); if (gone <= 0) continue; ctx.save(); ctx.globalAlpha *= gone;
          ctx.save(); ctx.translate(s.ex, s.ey); ctx.scale(1, FY); const sg = ctx.createRadialGradient(0, 0, 0, 0, 0, Rr * 1.3); sg.addColorStop(0, 'rgba(24,22,22,.4)'); sg.addColorStop(1, 'rgba(24,22,22,0)'); ctx.fillStyle = sg; ctx.beginPath(); ctx.arc(0, 0, Rr * 1.3, 0, 7); ctx.fill();
          ctx.globalCompositeOperation = 'lighter'; lglow(0, 0, Rr * (1.1 + 1.6 * Math.exp(-k * 9)), '120,170,255', .14 + .55 * cool); ctx.restore();
          ctx.save(); ctx.globalCompositeOperation = 'lighter'; for (const p of s.specks) { const tw = .5 + .5 * Math.sin(t * p.sp + p.ph); lglow(p.x, p.y, 4 * sc * p.s, '150,190,255', .25 + .35 * tw + .4 * cool); lglow(p.x, p.y, 1.2 * sc * p.s, '255,255,255', .35 + .55 * tw * tw); } ctx.restore(); ctx.restore();
          // the ring each landing knocks out across the ground
          if (k < .35) { const w = k / .35, rr = (s.last ? 0 : 10 * s.m * sc) + (s.last ? 0 : 22 * s.m * sc * eOut(w)); if (false) { ctx.save(); ctx.strokeStyle = `rgba(60,140,255,${.8 * (1 - w)})`; ctx.lineWidth = 2 * s.m * sc; ctx.beginPath(); ctx.arc(0, 0, rr, 0, 7); ctx.stroke(); ctx.restore(); } } }
        ctx.save(); ctx.globalCompositeOperation = 'lighter';
        // the start: the spot stirs (motes lifting off it) and a glimmer opens where the shower will come from
        if (ht < 0 && t < stars[0].at + .05) { const u = clamp(t / .24), fl = .85 + .15 * Math.sin(t * 40); lglow(RAD[0], RAD[1], (10 + 34 * u) * sc, '50,130,255', .8 * u * fl); lglow(RAD[0], RAD[1], (3 + 5 * u) * sc, '255,255,255', u); }
        if (ht < 0) for (const m of motes) { const k = (t * m.sp * 1.5 + m.ph) % 1, mx = lerp(m.x + (m.x - tx) * 1.5, tx, k); lglow(mx, yL - (1 - k) * 30 * sc, 2.6 * sc, '90,160,255', .8 * Math.sin(k * Math.PI) * clamp(t / .2)); }
        // ending A, implode then explode: the comet lands and everything is sucked into one blinding point; it holds for
        // a beat, then detonates (the hit): rays and a ring blasting out, the item revealed in the blast
        if (IE && st.c !== undefined && ht < 0) { const k = t - st.c, cy = ty - h * .45;
          if (k < .08) lglow(tx, yL - 6, 80 * sc, '200,220,255', .7 * (1 - k / .08));
          if (k < SUCK) { const u = k / SUCK; for (const p of ring) { const v = clamp((k - p.d0) / p.d1); if (v >= 1) continue; const at = (q2) => { const rr = p.r * (1 - eIn(q2)), aa = p.a + p.curl * (1 - q2) * .8; return [tx + Math.cos(aa) * rr, cy + Math.sin(aa) * rr * .55]; }, [px, py] = at(v), [bx, by] = at(Math.max(0, v - .25));
              for (let q3 = 1; q3 <= 3; q3++) { const [qx, qy] = at(Math.max(0, v - .05 * q3)); lglow(qx, qy, 3.5 * sc * p.s * (1 - q3 * .22), '60,140,255', .45 * p.b * (1 - q3 * .28)); } lglow(px, py, 8 * sc * p.s, '60,140,255', .8 * p.b); lglow(px, py, 3 * sc * p.s, '235,244,255', p.b); }
            lglow(tx, cy, (90 - 60 * u) * sc, '40,120,255', .4 + .5 * u); ctx.save(); ctx.translate(tx, cy); ctx.scale(1, .55); lglow(0, 0, 150 * sc * (1 - eIn(u)) + 20 * sc, '40,120,255', .25 + .3 * u); ctx.restore(); }
          else { const u = (k - SUCK) / (HOLD - SUCK), ph = u * u * 3 * 6.283, fl = .75 + .25 * Math.cos(ph), g = 1 + .7 * u; lglow(tx, cy, 40 * sc * g * fl, '60,140,255', .95); lglow(tx, cy, 13 * sc * g * fl, '255,255,255', 1); lglow(tx, cy, 4 * sc, '255,255,255', 1);
            lstreak(tx, cy - 50 * sc * g, tx, cy, 2.4 * sc, .8 * fl, '170,205,255'); lstreak(tx, cy + 50 * sc * g, tx, cy, 2.4 * sc, .8 * fl, '170,205,255'); lstreak(tx - 34 * sc * g, cy, tx, cy, 1.8 * sc, .6 * fl, '170,205,255'); lstreak(tx + 34 * sc * g, cy, tx, cy, 1.8 * sc, .6 * fl, '170,205,255'); } }
        if (IE && ht >= 0 && ht < .8) { const cy = ty - h * .45, w = Math.min(1, ht / .55), a = 1 - w, w2 = ht / .8, a2 = 1 - w2;
          for (const p of rays) { const kk = ht - p.d - .06; if (kk < 0) continue; const L0 = 30 * sc + p.L * 1.3 * eOut(Math.min(1, kk / (.45 * p.sp))), L1 = 30 * sc + p.L * 1.3 * eOut(Math.min(1, kk / (.8 * p.sp))) * .9, aa = p.a + .3 + p.bend * .5; if (p.w < .9) continue; spark(tx, cy, aa, L0, clamp(kk / (.75 * p.sp)), p.w * .7, p.b * .8, p.a * 7 + 3); }
          { const pw = 34 * sc * (1 - w2 * .5), ph = h * 1.9; const pg = ctx.createLinearGradient(0, ty, 0, ty - ph); pg.addColorStop(0, `rgba(120,180,255,${CURP ? 0 : .55 * a2})`); if (CURP) pg.addColorStop(.2, `rgba(114,176,255,${.44 * a2})`); pg.addColorStop(1, 'rgba(60,140,255,0)'); ctx.fillStyle = pg; softColumn(tx, ty - ph, pw, ph); }
          for (const p of rays) { const kk = ht - p.d; if (kk < 0) continue; const L0 = 14 * sc + p.L * eOut(Math.min(1, kk / (.32 * p.sp))), L1 = 20 * sc + p.L * eOut(Math.min(1, kk / (.42 * p.sp))) * .85; spark(tx, cy, p.a, L0, clamp(kk / (.5 * p.sp)), p.w, p.b, p.a * 10); }
          const rr = 30 * sc + 160 * sc * side ** .5 * eOut(w); ctx.save(); if (CURP && CURP.behind) CURP.behind(); ctx.translate(tx, yL); ctx.scale(1, FY); const fg = ctx.createRadialGradient(0, 0, 0, 0, 0, rr); fg.addColorStop(0, 'rgba(60,140,255,0)'); fg.addColorStop(.8, `rgba(60,140,255,${.18 * a})`); fg.addColorStop(1, 'rgba(60,140,255,0)'); ctx.fillStyle = fg; ctx.beginPath(); ctx.arc(0, 0, rr, 0, 7); ctx.fill(); ctx.strokeStyle = `rgba(60,140,255,${.75 * a})`; ctx.lineWidth = (36 - 26 * w) * sc; ctx.beginPath(); ctx.arc(0, 0, rr, 0, 7); ctx.stroke(); ctx.restore();
          lglow(tx, cy, h * (.7 + .8 * eOut(w)), '60,140,255', .8 * a); }
        // ending B, triple shockwave: the comet lands and three thick rings of light pulse out along the ground, each
        // bigger and brighter, a pulse of light on the item with each
        if (!IE && ht >= 0) for (let i = 0; i < 3; i++) { const D = [.4, .45, .75][i], k = ht - WAVES[i]; if (k < 0 || k > D) continue; const w = k / D, a = 1 - w, mx = [60, 90, 165][i] * sc * side ** .5, rr = 24 * sc + mx * eOut(w), th = [6, 10, 34][i] * sc, al = [.5, .7, 1][i];
          if (i === 2) { const cy = ty - h * .45; for (const p of rays) { const L0 = 24 * sc + p.L * eOut(Math.min(1, k / .25)), L1 = 24 * sc + p.L * eOut(Math.min(1, k / .55)) * .85; lstreak(tx + Math.cos(p.a) * L1, cy + Math.sin(p.a) * L1, tx + Math.cos(p.a) * L0, cy + Math.sin(p.a) * L0, 4.5 * sc * p.w, .9 * a, '70,150,255'); }
            const wh = 40 * sc * a; ctx.save(); ctx.translate(tx, yL); for (let j = 0; j < 40; j++) { const an = j / 40 * 6.283, px = Math.cos(an) * rr, py = Math.sin(an) * rr * FY; if (Math.sin(an) < -.2) continue; lstreak(px, py, px, py - wh * (.6 + .4 * Math.sin(j * 2.3)), 3 * sc, .45 * a, '70,150,255'); } ctx.restore();
            const pw = 30 * sc * a, ph = h * 1.8, pg = ctx.createLinearGradient(0, ty, 0, ty - ph); pg.addColorStop(0, `rgba(120,180,255,${.5 * a})`); pg.addColorStop(1, 'rgba(60,140,255,0)'); ctx.fillStyle = pg; ctx.fillRect(tx - pw / 2, ty - ph, pw, ph); }
          ctx.save(); ctx.translate(tx, yL); ctx.scale(1, FY); ctx.strokeStyle = `rgba(60,140,255,${al * a})`; ctx.lineWidth = th * (1 - w * .6); ctx.beginPath(); ctx.arc(0, 0, rr, 0, 7); ctx.stroke(); ctx.strokeStyle = `rgba(230,240,255,${al * a})`; ctx.lineWidth = 2.5 * sc; ctx.beginPath(); ctx.arc(0, 0, rr + th * .4, 0, 7); ctx.stroke(); lglow(0, 0, rr, '60,140,255', .25 * al * a); ctx.restore();
          const pa = Math.exp(-k * (i === 2 ? 4 : 9)); lglow(tx, ty - h * .45, h * (.45 + .4 * i), '60,140,255', (.35 + .3 * i) * pa); lglow(tx, yL - 6, (30 + 22 * i) * sc, '240,246,255', (.45 + .25 * i) * pa); }
        // the build on the spot: a blue pool knocked one step brighter by each landing
        if (ht < 0 && st.pool && st.c === undefined) { const kn = Math.exp(-(t - st.knock) * 7), lv = st.pool / 4; ctx.save(); ctx.translate(tx, yL); ctx.scale(1, FY); lglow(0, 0, (30 + 50 * lv) * sc, '50,130,255', .2 + .5 * lv + .35 * kn); lglow(0, 0, (6 + 12 * lv) * sc, '190,215,255', .35 * lv + .5 * kn); ctx.restore(); }
        // the trails: crisp while falling, then they linger, fanned out from the radiant, fading
        for (const s of stars) { const u = (t - s.at) / s.dur; if (u < 0) continue; const p = s.hit ? 1 : eIn(clamp(u)) * .6 + clamp(u) * .4, hx = lerp(s.sx, s.ex, p), hy = lerp(s.sy, s.ey, p);
          if (!s.hit) { const L = Math.hypot(hx - s.sx, hy - s.sy); lstreak(s.sx + (hx - s.sx) * .1, s.sy + (hy - s.sy) * .1, hx, hy, 11 * s.m * sc, .45, '40,120,255'); lstreak(hx - Math.cos(s.ang) * Math.min(L, 160 * sc), hy - Math.sin(s.ang) * Math.min(L, 160 * sc), hx, hy, 5 * s.m * sc, 1, '90,160,255');
            if (s.last) { const fl = .85 + .15 * Math.sin(t * 50), str = 1 + 1.4 * clamp((u - .6) / .4); lglow(hx, hy - 10 * sc, 100 * sc * fl, '40,120,255', .6); ctx.save(); ctx.translate(hx, hy - 20 * sc * str); ctx.scale(.75, 1.4 * str); lglow(0, 0, 40 * sc, '120,180,255', .8 * fl); lglow(0, 0, 18 * sc, '235,242,255', .9); ctx.restore(); lglow(hx, hy, 26 * sc, '255,250,242', 1); }
            else { lglow(hx, hy, 13 * s.m * sc, '90,160,255', .9); lglow(hx, hy, 4.2 * s.m * sc, '255,250,242', 1); } }
          else { const k = t - s.ht, a = .4 * (1 - clamp(k / .25)); if (a > .01) lstreak(lerp(s.sx, s.ex, clamp(k / .25)), lerp(s.sy, s.ey, clamp(k / .25)), s.ex, s.ey - 4 * sc, 3 * s.m * sc, a, '40,120,255'); } }
        // the hit: white-hot core, a flat flare along the ground
        if (ht >= 0 && ht < .45) { const a = 1 - eOut(ht / .45); lglow(tx, yL - 6, 95 * sc, '40,120,255', a); lglow(tx, yL - 6, 38 * sc, '255,250,242', a); ctx.save(); ctx.translate(tx, yL - 4); ctx.scale(1, .14); lglow(0, 0, 120 * sc * side ** .5, '120,180,255', .95 * a); ctx.restore(); lglow(tx, yL - h * .35, h * 1.25, '200,220,255', .7 * a);
          // a short upward burst of light out of the strike, no taller than the item
          const cw = 26 * sc * (1 - ht / .45); ctx.save(); const cg = ctx.createLinearGradient(0, yL, 0, yL - h * 1.3); cg.addColorStop(0, `rgba(230,240,255,${.9 * a})`); cg.addColorStop(1, 'rgba(150,190,255,0)'); ctx.fillStyle = cg; softColumn(tx, yL - h * 1.3, cw, h * 1.3); ctx.restore(); }
        if (ht >= 0 && ht < .3) { const w = ht / .3, rr = 30 * sc + 85 * sc * side ** .5 * eOut(w); ctx.save(); ctx.translate(tx, yL); ctx.scale(1, FY); ctx.strokeStyle = `rgba(50,135,255,${.6 * (1 - w)})`; ctx.lineWidth = 14 * sc * (1 - w * .5); ctx.beginPath(); ctx.arc(0, 0, rr, 0, 7); ctx.stroke(); ctx.restore(); }
        ctx.restore();
        PS.draw(f);
        if (ht >= 0) ITEM(ht);
        ctx.restore();
        if (ht >= 0) { const env = k => k < 0 || k > .16 ? 0 : k < .03 ? 1 : 1 - eOut(clamp((k - .03) / .13)), a = IE ? env(ht) : env(ht - WAVES[2]); if (a > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(tx, yL - 6 * sc, 150 * sc, '230,240,255', .55 * a); ctx.restore(); } }
        if (ht >= 0) R10name(x, yL + 56 * sc, sc, clamp((ht - NAME) / .3), f, st.out, q, ['40,120,255', '150,200,255']); } }; } }; }

OPTS.XRsL = showerLocked('IE'); SOUNDS.XRsL = SOUNDS.XRs2;
