// the locked sky set's Uncommon, Rare and Epic, unchanged (frozen in locked/r8/src/landings.js); its Legendary is in core.js
function greenLocked(bold) { return { q: 2, make(q, x, y, o) { const B = skyBase(q, x, y, o), { sc, h, yL, tx, ty, PS, FY, st } = B, G = '120,255,110', GL = '200,255,170';
    const T = { t0: .05, fall: .2 }; T.land = T.t0 + T.fall; const H0 = 170 * sc, ARC = []; { let a0 = rnd(0, 6.28); while (ARC.length < 5) { const len = rnd(.5, 1.5); ARC.push([a0, a0 + len, rnd(.55, 1)]); a0 += len + rnd(.2, .75); if (a0 > ARC[0][0] + 6.0) break; } }
    return { get done() { return st.dead; },
      update(dt0) { st.age += dt0; const t = st.age;
        if (st.hit === undefined && t >= T.land) { st.hit = t; }
        if (st.hit !== undefined && st.out < 0) { st.m = (st.m || 0) + dt0 * 2.5; while (st.m >= 1) { st.m--; PS.add({ kind: 'ember', x: tx + rnd(-16, 16) * sc, y: yL + rnd(-2, 3), vx: rnd(-6, 6), vy: -rnd(18, 40), drag: .5, g: -6, wob: 16, s: rnd(1, 1.5) * sc, life: rnd(1.6, 2.4), rgb: GL }); } }
        PS.step(dt0); skyLife(B, dt0, st.hit, q); },
      draw() { const t = st.age, f = skyFade(st), ht = st.hit !== undefined ? t - st.hit : -1; if (t < T.t0) return;
        ctx.save(); ctx.globalAlpha = f;
        if (ht >= 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.save(); ctx.translate(tx, yL); ctx.scale(1, FY); lglow(0, 0, 60 * sc, G, .2 + .3 * Math.exp(-ht * 3)); ctx.restore();
          if (ht < .4) { const u = ht / .4, rr = 10 * sc + (bold ? 74 : 62) * sc * eOut(u); for (const [b0, b1, k] of ARC) { const w = ((bold ? 3.2 : 2.2) * (1 - u) + .6) * k; ctx.strokeStyle = `rgba(${GL},${(.95 * (1 - u) * k).toFixed(3)})`; ctx.lineWidth = w; ctx.lineCap = 'round'; ctx.beginPath(); ctx.ellipse(tx, yL, rr, rr * FY, 0, b0, b1); ctx.stroke(); ctx.strokeStyle = `rgba(255,255,255,${(.5 * (1 - u) * k).toFixed(3)})`; ctx.lineWidth = Math.max(.6, w * .35); ctx.stroke(); } }
          if (ht < .3) { const gr = eOut(Math.min(1, ht / .06)), bk = Math.exp(-ht * 14); lglow(tx, yL - 8 * sc, (bold ? 100 : 80) * sc * gr, G, (bold ? .5 : .35) * bk); lglow(tx, yL - 8 * sc, (bold ? 40 : 30) * sc * gr, '235,255,225', bk); }
          lglow(tx, yL - h * .5, 60 * sc, G, .2); lglow(tx, yL - 4, 26 * sc, G, .3); ctx.restore(); }
        PS.draw(f);
        let sink = 0; if (ht < 0) { const u = clamp((t - T.t0) / T.fall); sink = -H0 * (1 - u * u); } else if (ht < .2) sink = -9 * sc * Math.sin(Math.PI * ht / .2);
        if (ht < 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const u = clamp((t - T.t0) / T.fall), hy = ty + sink - h, tail = 70 * sc * u; lstreak(tx, hy - tail, tx, hy + h * .6, 10 * sc, .5 * u, G); ctx.restore(); }
        stuck(q, tx, ty, h, 0, 0, sink, .3 * Math.sin(t * .8));
        if (ht >= 0 && ht < .3) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.beginPath(); ctx.rect(tx - 200, -800, 400, ty + 800 - HIDE(9 * sc) + .5); ctx.clip(); tintModel(q, tx, ty - h / 2 + sink, h, .3 * Math.sin(t * .8), Math.PI, GL, .9, 0, .7 * (1 - ht / .3)); ctx.restore(); }
        ctx.restore();
        if (ht >= 0) R10name(x, yL + 40 * sc, sc, clamp((ht - .15) / .3), f, st.out, q, ['40,200,60', '170,255,150']); } }; } }; }
function greenRingSound() { const land = .25; tone(130, .14, .15, 'sine', land, .5); tone(65, .2, .11, 'sine', land); tone(260, .05, .04, 'sine', land, .6); bell(pick(SCALE) * 2, .5, .04, land + .02); }
const PNAME = { combo: '1 + 2: flicker strike that blows the transformer', base: 'Clean base: the original strike, no shake', transformer: '1. Blown transformer', flicker: '2. Flicker strike', charge: '3. Live charge', prestatic: '4. Static before the strike' };
const PDESC = { combo: '<b>1 + 2 together.</b> The bolt flickers three times, fast and uneven, each on a slightly different path. The third is the hardest: it sets off the spray of white-hot violet sparks low and wide along the ground (skipping once, then gone) and the sword appears in it. One clear payoff, and the strike is no slower.', base: '<b>Clean base.</b> The original strike at its speed, with the shake gone, a lighter lavender flash instead of the grey one, the Epic sword and name, all violet (no gold glow, ground ring, dust or stars), and the scar fading away instead of staying.',
  transformer: '<b>1. Blown transformer.</b> The instant the bolt hits, a dense spray of white-hot violet sparks blasts out low and wide along the ground, skips once and dies.',
  flicker: '<b>2. Flicker strike.</b> The bolt flashes three times in a split second, a slightly different path each time, like real lightning, each one lighting the sword. Faster and more violent.',
  charge: '<b>3. Live charge.</b> After the strike the violet glow around the sword surges and stutters like a bad power line, with an electric buzz, then settles into a steady violet glow.',
  prestatic: '<b>4. Static before the strike.</b> No leader stepping down: it goes quiet and dark, a few sparks of static lift off the ground and hover while a hum climbs, then the bolt hits with no warning, at full speed.' };
function purpleLocked(mode) { return { q: 4, name: PNAME[mode], desc: PDESC[mode] + '<br><br><b>The strike (as you liked it).</b> No meteor. The sky goes dark and cold, sheet lightning flickers somewhere above the screen, and blue static crawls on the ground. Time slows while a thin leader of lightning steps down from above and a short spark reaches up from the ground. When they meet, the bolt strikes: a white flash, two flickering re-strikes, the shake, and the sword is standing where it hit, charged blue-white with sparks crawling on the blade, cooling to gold. It settles on a branching scar burnt into the ground.',
  make(q, x, y, o) {
    const sc = o.lanes ? .8 : 1, h = HQ[4] * sc, HR = h * 1.15, bite = 17 * sc, yL = y + h / 2 - bite, tx = x, ty = yL + bite, side = o.side ? .6 : 1, st = { age: 0, out: -1, dead: false };
    const PS = R10parts(), FY = .24, CB0 = 70 * sc, ELEC = '200,175,255', VIO = '176,112,255', WV = '240,232,255', PRE = mode === 'prestatic', CMB = mode === 'combo', FLK = mode === 'flicker' || CMB, CHG = mode === 'charge', TRF = mode === 'transformer' || CMB, OFF = CMB ? .115 : 0;
    const T = { slowA: .62, slowB: .9 }; T.hit = T.slowB + .04; if (PRE) T.hit = .62 + .28 / .3 + .04;
    const slowNow = t => !PRE && st.hit === undefined && t >= T.slowA && t < T.slowB ? .3 : 1;
    const main = boltPath(tx + rnd(-40, 40) * sc * side, -30 * sc, tx, yL - 30 * sc, .32);
    main.push([tx, yL]); const alt = FLK ? [0, 1].map(() => { const p = boltPath(tx + rnd(-60, 60) * sc * side, -30 * sc, tx + rnd(-3, 3) * sc, yL - 30 * sc, .36); p.push([tx, yL]); return p; }) : null;
    const TRS = [], LIFT = PRE ? Array.from({ length: 16 }, () => ({ x: tx + (Math.random() < .5 ? -1 : 1) * Math.pow(Math.random(), .7) * 75 * sc, z: rnd(-1, 1), at: rnd(.35, 1.35), rise: rnd(20, 70) * sc, s: rnd(1.6, 2.8) * sc, ph: rnd(0, 6) })) : null;
    const CHN = Array.from({ length: 60 }, () => Math.random() < .2 ? rnd(.05, .3) : rnd(.6, 1.5));
    const branches = [.25, .4, .55].map(fr => { const i = Math.floor(main.length * fr), [bx, by] = main[i], dir = Math.random() < .5 ? -1 : 1; return { from: fr, pts: boltPath(bx, by, bx + dir * rnd(60, 120) * sc * side, by + rnd(60, 110) * sc, .4, 4) }; });
    const _unused = Array.from({ length: 18 }, (_, i) => ({ x: tx + (i / 17 - .5) * 680 * sc * side + rnd(-20, 20), y: rnd(10, CB0 + 10 * sc), r: rnd(70, 120) * sc, ph: rnd(0, 6), d: rnd(.7, 1) }));
    // the scar: a branching fern on the ground plane (unit coordinates, then flattened)
    const scar = []; (function grow(x0, y0, a, len, w, depth) { if (depth > 4 || len < 6) return; const n = 4; let px = x0, py = y0; for (let i = 0; i < n; i++) { a += rnd(-.45, .45); const nx = px + Math.cos(a) * len / n, ny = py + Math.sin(a) * len / n; scar.push([px, py, nx, ny, w, depth]); px = nx; py = ny; if (Math.random() < .45) grow(px, py, a + rnd(.5, 1.1) * (Math.random() < .5 ? -1 : 1), len * .55, w * .6, depth + 1); } })(0, 0, 0, 0, 0, 9);
    for (let k = 0; k < 7; k++) { const a = k / 7 * 6.28 + rnd(-.3, .3); (function grow(x0, y0, a, len, w, depth) { if (depth > 3 || len < 8) return; const n = 4; let px = x0, py = y0; for (let i = 0; i < n; i++) { a += rnd(-.4, .4); const nx = px + Math.cos(a) * len / n, ny = py + Math.sin(a) * len / n; scar.push([px, py, nx, ny, w, depth]); px = nx; py = ny; if (Math.random() < .5) grow(px, py, a + rnd(.5, 1) * (Math.random() < .5 ? -1 : 1), len * .5, w * .6, depth + 1); } })(0, 0, a, rnd(90, 150) * sc * Math.max(.75, side), 3.2, 0); }
    const _arcsOn = () => { const a = []; for (let i = 0; i < 3; i++) { const yy = rnd(.15, .85), x0 = tx + rnd(-6, 6) * sc, y0 = ty - HR * yy; a.push(boltPath(x0, y0, x0 + rnd(-22, 22) * sc, y0 + rnd(-20, 20) * sc, .5, 3)); } return a; };
    function strike() { const t = st.age; st.hit = t; st.sh = { t, a: 17 * sc, k: 7 }; st.kick = t;
      if (!TRF) for (let i = 0; i < 46; i++) { const a = rnd(0, 6.28), v = rnd(260, 700) * sc * side ** .4; PS.add({ x: tx, y: yL - rnd(0, 20) * sc, vx: Math.cos(a) * v, vy: Math.sin(a) * v * .7 - 120, g: 900, drag: 2.6, s: rnd(1.3, 2.4) * sc, life: rnd(.3, .6), rgb: i % 3 ? ELEC : WV, land: yL + rnd(-4, 12) * sc }); }
      // 1. blown transformer: a dense spray of white-hot violet sparks blasting out low and wide, skipping once
      if (TRF) for (let i = 0; i < 220; i++) { const dir = Math.random() < .5 ? -1 : 1, a = (dir > 0 ? 0 : Math.PI) + dir * -rnd(.04, .55) * (Math.random() < .25 ? 1.6 : 1), v = (Math.random() < .2 ? rnd(650, 900) : rnd(250, 650)) * sc * side ** .4; TRS.push({ x: tx + rnd(-4, 4) * sc, y: yL - rnd(2, 14) * sc, vx: Math.cos(a) * v, vy: Math.sin(a) * v - rnd(0, 120) * sc, s: Math.random() < .15 ? rnd(2.8, 3.8) * sc : rnd(1.2, 2.3) * sc, life: rnd(.4, .8), age: 0, land: yL + rnd(-6, 10) * sc, hop: 0, d: OFF + (Math.random() < .7 ? 0 : rnd(.01, .05)) }); } }
    const fade = () => st.out >= 0 ? 1 - eIn(clamp(st.out / .5)) : 1;
    const drawBolt = (pts, w, a, upto = 1, rgb = ELEC) => { if (a <= 0) return; const n = Math.max(2, Math.floor(pts.length * upto)); ctx.lineJoin = ctx.lineCap = 'round';
      for (const [ww, col, aa] of [[w * 5, rgb, a * .18], [w * 2.2, rgb, a * .45], [w, '255,255,255', a]]) { ctx.strokeStyle = `rgba(${col},${aa})`; ctx.lineWidth = ww; ctx.beginPath(); for (let i = 0; i < n; i++) { const [px, py] = pts[i]; i ? ctx.lineTo(px, py) : ctx.moveTo(px, py); } ctx.stroke(); } };
    return { get done() { return st.dead; },
      cam() { return null; },   // no shake or zoom (round 37)
      update(dt0) { const dt = dt0 * slowNow(st.age); st.age += dt; const t = st.age;
        if (!PRE && st.hit === undefined && t > .35) { st.stc = (st.stc || 0) + dt * (t > T.slowA ? 30 : 12); while (st.stc >= 1) { st.stc--; const a = rnd(0, 6.28), r = rnd(10, 60) * sc; PS.add({ x: tx + Math.cos(a) * r, y: yL + Math.sin(a) * r * FY, vx: rnd(-30, 30), vy: -rnd(20, 90), drag: 3, s: rnd(.9, 1.5) * sc, life: rnd(.12, .25), rgb: ELEC }); } }
        if (st.hit === undefined && t >= T.hit) strike();
        for (const p of TRS) { if (p.d > 0) { p.d -= dt; continue; } p.age += dt; p.vx *= Math.exp(-3 * dt); p.vy += 1500 * sc * dt; p.x += p.vx * dt; p.y += p.vy * dt; if (p.vy > 0 && p.y >= p.land) { if (!p.hop && p.vy > 120) { p.hop = 1; p.y = p.land; p.vy *= -.32; p.vx *= .6; } else p.age = p.life; } }
        for (let i = TRS.length - 1; i >= 0; i--) if (TRS[i].age >= TRS[i].life) TRS.splice(i, 1);
        if (false) { st.em = (st.em || 0) + dt * 20; while (st.em >= 1) { st.em--; const sg = pick(scar), k = Math.random(); PS.add({ kind: 'ember', x: tx + lerp(sg[0], sg[2], k), y: yL + lerp(sg[1], sg[3], k) * FY, vx: rnd(-8, 8), vy: -rnd(35, 85), drag: .6, g: -12, wob: 30, s: rnd(1, 1.8) * sc, life: rnd(1.6, 3), heat: rnd(.55, .8), cool: .9 }); }
          st.gl = (st.gl || 0) + dt; if (t - st.hit > 1 && st.gl > 1.5) { st.gl = 0; PS.add({ kind: 'glint', x: tx + rnd(-5, 5) * sc, y: yL - HR * rnd(.55, .9), life: .7, s: rnd(14, 20) * sc, rot: rnd(-.4, .4) }); } }
        PS.step(dt);
        if (st.hit !== undefined && st.out < 0 && !STAY() && t > st.hit + .8 + HOLD[5] + 1) st.out = 0;
        if (st.out >= 0) { st.out += dt0; if ((st.out > .55 && !PS.P.length) || st.out > 3) st.dead = true; } },
      draw() { const t = st.age, f = fade(), ht = st.hit !== undefined ? t - st.hit : -1, slow = slowNow(t) < 1;
        const storm = clamp(t / .4) * (ht >= 0 ? 1 - clamp((ht - .5) / 1.2) : 1);
        dimAll((.45 + .25 * storm + (slow ? .1 : 0) + (PRE && ht < 0 ? .12 * clamp((t - .4) / .6) : 0)) * (ht >= 0 ? 1 - clamp((ht - 1.8) / .4) * .45 / (.45 + .25 * storm + .001) : 1) * f);
        ctx.save(); ctx.globalAlpha = f;
        // the storm, with no clouds drawn: the sky above the frame darkens to a cold blue-black and sheet lightning
        // flickers out of sight above the top edge, lighting the top of the frame in wide soft pulses
        if (storm > 0) { const flick = (ht < 0 ? (PRE ? 0 : Math.max(0, Math.sin(t * 23) * Math.sin(t * 7)) * (t > .3 ? 1 : 0)) : 0) + (ht >= 0 && ht < .25 ? 1 - ht / .25 : 0);
          const g = ctx.createLinearGradient(0, -VH, 0, yL * .8); g.addColorStop(0, `rgba(3,4,10,${.85 * storm})`); g.addColorStop(.55, `rgba(6,8,18,${.55 * storm})`); g.addColorStop(1, 'rgba(6,8,18,0)'); ctx.fillStyle = g; ctx.fillRect(-VW, -VH, VW * 3, VH + yL * .8);
          ctx.save(); ctx.globalCompositeOperation = 'lighter'; for (const [dx, r, k] of [[-.18, 380, 1], [.22, 300, .7], [0, 460, .5]]) { ctx.save(); ctx.translate(tx + dx * 600 * sc * side, -40 * sc); ctx.scale(1.6, .55); lglow(0, 0, r * sc, '150,175,235', .32 * flick * storm * k * (.6 + .4 * Math.sin(t * 11 + dx * 30))); ctx.restore(); } ctx.restore(); }
        // the scar
        if (ht >= 0 && ht < 1.3) { const cool = Math.exp(-ht * 2.2), blaze = Math.exp(-ht * 5), gone = 1 - clamp((ht - .5) / .8); ctx.save(); ctx.globalAlpha *= gone; ctx.translate(tx, yL); ctx.scale(1, FY); ctx.lineCap = 'round';
          ctx.strokeStyle = 'rgba(8,4,3,.7)'; for (const [x0, y0, x1, y1, w] of scar) { ctx.lineWidth = (w + 2) * sc; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); }
          const sg = ctx.createRadialGradient(0, 0, 0, 0, 0, 60 * sc); sg.addColorStop(0, 'rgba(8,4,2,.6)'); sg.addColorStop(1, 'rgba(8,4,2,0)'); ctx.fillStyle = sg; ctx.beginPath(); ctx.arc(0, 0, 60 * sc, 0, 7); ctx.fill();
          ctx.globalCompositeOperation = 'lighter'; for (const [x0, y0, x1, y1, w, d] of scar) { const a = (.4 + .6 * cool) * (1 - d * .15) * (.85 + .15 * Math.sin(t * 6 + x0)); ctx.strokeStyle = `rgba(${ELEC},${a})`; if (false) { ctx.save(); ctx.strokeStyle = `rgba(${ELEC},${a * (1 - (ht - 2.2) / .5)})`; ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.lineWidth = w * sc * 1.3; ctx.stroke(); ctx.restore(); } ctx.lineWidth = w * sc * (1.3 + blaze); ctx.beginPath(); ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); }
          lglow(0, 0, 50 * sc, VIO, .7 * cool); ctx.restore();
          }
        // the leader and the streamer, in the slow beat
        if (PRE && ht < 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; for (const p of LIFT) { const k = t - p.at; if (k < 0) continue; const up = eOut(clamp(k / .7)), px = p.x + Math.sin(t * 3 + p.ph) * 3 * sc, py = yL + p.z * 8 * sc - p.rise * up, fl = .7 + .3 * Math.sin(t * 31 + p.ph) * Math.sin(t * 13 + p.ph), a = Math.min(1, k / .15) * fl;
            lglow(px, py, p.s * 5, VIO, .7 * a); ctx.fillStyle = `rgba(245,240,255,${(.95 * a).toFixed(3)})`; ctx.beginPath(); ctx.arc(px, py, p.s, 0, 6.283); ctx.fill(); } ctx.restore(); }
        if (!PRE && ht < 0 && t >= T.slowA - .05) { const u = clamp((t - T.slowA + .05) / (T.slowB - T.slowA + .05)); ctx.save(); ctx.globalCompositeOperation = 'lighter'; drawBolt(main, 1.3 * sc, .55 + .3 * Math.sin(t * 60), .12 + .78 * u);
            for (const b of branches) if (u > b.from) drawBolt(b.pts, .9 * sc, .4, clamp((u - b.from) / .4));  lglow(tx, yL, 40 * sc, ELEC, .4 * u); ctx.restore(); }
        PS.draw(f);
        if (TRS.length) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; for (const p of TRS) { if (p.d > 0) continue; const k = p.age / p.life, a = (1 - k * k) * f, c = k < .2 ? '255,250,255' : k < .5 ? '225,200,255' : '170,110,255', sp = Math.hypot(p.vx, p.vy);
            if (sp > 90) { const L = Math.min(16 * sc, sp * .022); lstreak(p.x - p.vx / sp * L, p.y - p.vy / sp * L, p.x, p.y, p.s * 1.3, a * .8, c); } lglow(p.x, p.y, p.s * 3.4, k < .3 ? '220,190,255' : VIO, a * .55); ctx.fillStyle = `rgba(${k < .4 ? '255,252,255' : '225,205,255'},${a.toFixed(3)})`; ctx.beginPath(); ctx.arc(p.x, p.y, p.s, 0, 6.283); ctx.fill(); }
          if (st.hit !== undefined && t - st.hit >= OFF && t - st.hit < OFF + .25) { const k = (t - st.hit - OFF) / .25; ctx.save(); ctx.translate(tx, yL); ctx.scale(1, .28); lglow(0, 0, 170 * sc * side ** .4, VIO, .7 * (1 - k)); lglow(0, 0, 60 * sc, WV, 1 - k); ctx.restore(); } ctx.restore(); }
        // the sword: there at the strike, charged blue-white, cooling to gold
        if (ht >= OFF) { const hp = HR * popIn(ht - OFF), turn = .22 * Math.sin(ht * .8), stut = CHG && ht > .25 && ht < 1.7 ? CHN[Math.floor(ht * 22) % CHN.length] : 1, ch = CHG ? (ht < 1.7 ? .65 * stut : .3) : Math.exp(-ht * 1.4), heat = 0; stuck(4, tx, ty, hp, 0, 0, 0, turn);
          ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.beginPath(); ctx.rect(tx - 300, -800, 600, ty + 800 - HIDE(17 * sc) + .5); ctx.clip(); if (ch > .02) tintModel(4, tx, ty - hp / 2, hp, turn, Math.PI, ELEC, .9, 0, Math.min(1, ch * .85)); ctx.restore();
          if (!CHG && ht > .15) { const hk = Math.min(1, (ht - .15) / .5); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(tx, ty - hp * .5, 85 * sc, VIO, .3 * hk * (.92 + .08 * Math.sin(t * 3))); ctx.restore(); }
          if (CHG && ht > .2) { const hal = ht < 1.7 ? stut : .75 + .05 * Math.sin(t * 4); ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(tx, ty - hp * .5, 95 * sc * (.85 + .2 * Math.min(hal, 1.3)), VIO, .42 * hal); lglow(tx, ty - hp * .5, 38 * sc, '220,195,255', .25 * hal); ctx.restore(); }
          
          const ag = 0 * f; if (ag > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; for (const [w, a] of [[70, .1], [26, .12]]) { ctx.save(); ctx.translate(tx, yL - 160 * sc); ctx.scale(w / 160, 1); lglow(0, 0, 160 * sc, '185,130,255', a * ag); ctx.restore(); } ctx.restore(); } }
        // the return stroke and its re-strikes
        if (FLK && ht >= 0 && ht < .34) { const seq = CMB ? [[0, .03, main], [.05, .075, alt[0]], [.115, .16, alt[1]]] : [[0, .035, main], [.06, .095, alt[0]], [.12, .16, alt[1]]]; ctx.save(); ctx.globalCompositeOperation = 'lighter'; for (const [a0, a1, p] of seq) { const on = ht >= a0 && ht < a1 ? 1 : p === alt[1] && ht >= a1 ? 1 - (ht - a1) / .18 : 0; if (on <= 0) continue; const last = CMB && p === alt[1]; drawBolt(p, (last ? 7 : CMB ? 4.2 : 5.5) * sc, on * (CMB && !last ? .8 : 1)); lglow(tx, yL, (last ? 170 : 130) * sc, ELEC, on * .85); lglow(tx, yL - HR * .5, 80 * sc, WV, on * .5); } ctx.restore(); }
        if (!FLK && ht >= 0 && ht < .4) { const on = ht < .05 ? 1 : ht < .07 ? 0 : ht < .11 ? .85 : ht < .15 ? 0 : ht < .2 ? .6 : .6 * (1 - (ht - .2) / .2); ctx.save(); ctx.globalCompositeOperation = 'lighter'; drawBolt(main, 5 * sc, on); for (const b of branches) drawBolt(b.pts, 2.4 * sc, on * .8); lglow(tx, yL, 120 * sc, ELEC, on * .8); ctx.restore(); }
        ctx.restore();
        if (ht >= 0 && ht < .5) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const k = ht / .5; lglow(tx, yL - HR * .4, 240 * sc * side ** .4, VIO, .55 * (1 - k) * (1 - k)); lglow(tx, yL - HR * .4, 90 * sc, WV, .6 * (1 - k) * (1 - k)); ctx.restore(); }
        if (!FLK && ht >= 0 && ht < .3) { const on = ht < .05 ? 1 : ht < .07 ? .25 : ht < .11 ? .7 : ht < .15 ? .15 : .5 * (1 - eOut(clamp((ht - .15) / .15))); fullFlash(.26 * on, '215,195,255'); }
        if (FLK && !CMB && ht >= 0 && ht < .3) { const on = ht < .035 ? 1 : ht < .06 ? .1 : ht < .095 ? 1 : ht < .12 ? .1 : ht < .16 ? 1 : 1 - (ht - .16) / .14; fullFlash(.26 * on, '215,195,255'); }
        if (CMB && ht >= 0 && ht < .36) { const on = ht < .03 ? .7 : ht < .05 ? .05 : ht < .075 ? .6 : ht < .115 ? .05 : ht < .16 ? 1.25 : 1.25 * (1 - (ht - .16) / .2); fullFlash(.24 * on, '215,195,255'); }
        if (ht >= 0) R10name(x, yL + 52 * sc, sc, clamp((ht - .7) / .35), f, st.out, 4, ['150,60,255', '210,170,255']); } };
  } }; }

OPTS.XPL = purpleLocked('combo'); OPTS.XPL.name = 'Purple, locked: flicker strike that blows the transformer';
const purpleSound = (mode) => () => { const hit = .62 + .28 / .3 + .04;
  tone(45, hit, .1, 'sine', 0, 1, .5); tone(47.5, hit, .06, 'sine', 0, 1, .5);
  if (mode === 'prestatic') { tone(70, hit - .4, .05, 'sine', .4, 3.2, .6); tone(140, hit - .7, .02, 'sine', .7, 2.2, .5); }
  else { tone(1568, .25, .006, 'sine', .45); tone(1975, .25, .005, 'sine', .62); tone(60, .6, .03, 'sine', .62, 1.6, .5); }
  const cracks = mode === 'flicker' ? [0, .06, .12] : mode === 'combo' ? [0, .05, .115] : [0]; cracks.forEach((d, i) => tone(110 - i * 8, .16, .3 * (i ? .8 : 1), 'sine', hit + d, .4));
  tone(55, 2.2, .4, 'sine', hit, .7); tone(38, 2.6, .3, 'sine', hit + .08, .8); tone(70, 1.6, .16, 'sine', hit + .22, .7);
  if (mode === 'transformer' || mode === 'combo') [0, .03, .07, .12, .18, .26].forEach((d, i) => tone(200 - i * 22, .05, .07, 'sine', hit + (mode === 'combo' ? .125 : .02) + d, .5));
  if (mode === 'charge') [.3, .38, .5, .55, .7, .86, .9, 1.1, 1.3, 1.36].forEach((d, i) => tone(120 + (i % 3) * 6, .05 + (i % 2) * .04, .05, 'sine', hit + d, 1.02));
  [1, 1.25, 1.5, 2].forEach((m, i) => bell(SCALE[2] * m, 2.2, .075, hit + .1 + i * .04)); bell(SCALE[2] * 3, 1.4, .04, hit + .4); };
SOUNDS.XPL = [purpleSound('combo'), TIER_LOUD[4]];
OPTS.XGL = greenLocked(false); SOUNDS.XGL = [greenRingSound, TIER_LOUD[2]];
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