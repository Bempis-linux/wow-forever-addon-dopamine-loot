// ---------- BURNING LEGION, Legendary: something looks at you, then hellfire ----------
// Darkness pours in from both sides and piles up behind the spot. Two burning eyes part, find you, and blaze: their own
// light picks a horned shape out of the dark. They snap shut. Black. One fel spark at your feet, then the ground gives way.
glProg('demon', `uniform vec4 uE; uniform vec4 uF; // uE: open, blaze, gather 0..1, squint; uF: horn light, eye drop, -, fade
float lids(vec2 q,float o,float sq){ float a=37.; float x=q.x/a; float k=max(0.,1.-x*x); float up=(11.-4.5*sq)*pow(k,.8)*o-1.*sq*o, lo=-(16.-3.*sq)*pow(k,.62)*o; return max(max(q.y-up,lo-q.y),(abs(q.x)-a)*.8); }
vec2 bez(vec2 p){ vec2 A=vec2(46.,150.),B=vec2(182.,150.),C=vec2(128.,266.); float best=1e9,bt=0.; for(int i=0;i<=30;i++){ float t=float(i)/30.; vec2 c=mix(mix(A,B,t),mix(B,C,t),t); float d=length(p-c)-(25.*pow(1.-t,.75)+.6); if(d<best){ best=d; bt=t; } } return vec2(best,bt); }
void scene(vec2 p, inout vec3 add, inout vec4 occ){ float T=uT; float fade=uF.w;
  // the dark: ink with torn edges, streaming in from the sides toward the middle, thickest behind the eyes
  vec2 c=p-vec2(0.,112.); float side=abs(c.x); vec2 fA=vec2(-c.x*.013+T*.55,c.y*.016-3.),fB=vec2(c.x*.013+T*.55,c.y*.016+3.); vec2 wA=vec2(fbm(fA*1.3+T*.10),fbm(fA*1.3+7.-T*.08)),wB=vec2(fbm(fB*1.3+T*.10),fbm(fB*1.3+7.-T*.08)); float mx=smoothstep(-60.,60.,c.x); float n=mix(fbm(fA*1.5+wA*1.7),fbm(fB*1.5+wB*1.7),mx), n2=mix(ridge(fA*2.3+wA*1.5),ridge(fB*2.3+wB*1.5),mx); float eD=min(length(p-vec2(49.,126.)),length(p-vec2(-49.,126.)));
  float rad=length(c*vec2(.0054+.000040*max(0.,-c.y),.0072)); float g=uE.z; float front=mix(1.35,.0,g); float body=smoothstep(1.02,.35,rad+(n-.5)*.75); float come=smoothstep(front-.12,front+.12,rad+(.5-n)*.4+.02); body*=smoothstep(.96,.76,rad); float dens=body*mix(come,1.,smoothstep(.85,1.,g)); float al=smoothstep(.16,.34,dens);
  occ=vec4(vec3(.012,.017,.014)+vec3(.018,.026,.018)*n2,al*.93*fade);
  float rimS=smoothstep(.14,.24,dens)*smoothstep(.46,.26,dens); add+=vec3(.05,.30,.05)*rimS*(.25+1.1*n2)*(.10+(.55*uF.x+.9*uE.y)*exp(-eD*.0165)*1.6)*(.10+.90*smoothstep(95.,185.,p.y))*fade;
  // eyes
  vec2 e=vec2(abs(p.x)-49.,p.y-126.-uF.y); e=rot(-.30-.10*uE.w)*e; float o=uE.x; float sd=lids(e,max(o,.0001),uE.w)+(vn(vec2(e.x*.22,T*7.))-.5)*1.6;
  float on=smoothstep(.0,.10,o);
  vec2 ed=length(e)*vec2(1.); float glow=exp(-dot(e*vec2(.017,.024),e*vec2(.017,.024))); float glow2=exp(-dot(e*vec2(.036,.055),e*vec2(.036,.055)));
  float ex=e.x-max(0.,e.y-2.)*.62; float kx=max(0.,1.-ex*ex/1369.); float uy=e.y-(11.-4.5*uE.w)*pow(kx,.8)*o*.55; float fh=(8.+78.*uE.y)*(.12+1.15*vn(vec2(ex*.15+sign(p.x)*5.,T*2.6)))*pow(kx,.8)*(.55+.45*smoothstep(-37.,20.,ex)); float fv=uy/max(fh,1.); float fn=fbm(vec2(ex*.075+3.*sign(p.x),e.y*.040-T*4.2)), fr=ridge(vec2(ex*.05+sign(p.x),e.y*.03-T*3.)); float lick=uy<-9.||kx<=0.?0.:smoothstep(0.,.62,(1.-fv)*1.0-(1.-fn)*(.45+.5*fv)+fr*.25*(1.-fv))*step(fv,1.4)*on*smoothstep(.0,.42,kx)*smoothstep(-6.,1.,uy);
  float in1=smoothstep(1.2,-1.6,sd), heat=smoothstep(2.,-9.,sd); float core=exp(-dot(e*vec2(.075,.16),e*vec2(.075,.16)));
  // the shape the eyes light up: brow and cheek planes, horns
  float hl=uF.x*on; vec2 hb=bez(vec2(abs(p.x),p.y)); float hd=hb.x+(vn(vec2(p.x*.09,p.y*.09))-.5)*3.; float hm=smoothstep(1.,-1.,hd); float hv=smoothstep(.16,.5,uF.x)*smoothstep(.10,.24,hb.y);
  occ=mix(occ,vec4(.010,.013,.011,.97*fade),hm*hv); vec2 h2b=bez(vec2(abs(p.x)-2.,p.y+2.2)); vec2 gn=vec2(bez(vec2(abs(p.x)+1.5,p.y)).x-hb.x,bez(vec2(abs(p.x),p.y+1.5)).x-hb.x)/1.5; vec2 toE=normalize(vec2(49.,118.)-vec2(abs(p.x),p.y)); float fac=sat(dot(gn,toE)); float dE=length(vec2(abs(p.x),p.y)-vec2(49.,126.));
  float rings=.55+.45*smoothstep(.25,.6,abs(fract(hb.y*13.+hd*.02)-.5)*2.); float rl=hm*(smoothstep(-13.,-.5,hd)*fac*1.25+.10)*rings*exp(-dE*.0085); add+=vec3(.20,.95,.10)*rl*hl*1.7*hv*fade;
  vec2 b=vec2(abs(p.x),p.y-uF.y); float brow=b.y-(143.+(b.x-20.)*.30-.0032*(b.x-50.)*(b.x-50.)); float bm=smoothstep(-15.,-2.,brow)*smoothstep(1.6,-1.2,brow)*smoothstep(4.,22.,b.x)*smoothstep(98.,70.,b.x); float str=.6+.6*fbm(vec2(b.x*.07,b.y*.16)); add+=vec3(.17,.80,.09)*bm*str*hl*.50*(1.-in1)*fade;
  float ch=b.y-(98.-.35*(b.x-30.)+.006*(b.x-52.)*(b.x-52.)); float cm=smoothstep(-22.,2.,ch)*smoothstep(3.,-1.,ch)*smoothstep(22.,38.,b.x)*smoothstep(86.,60.,b.x); add+=vec3(.12,.60,.07)*cm*str*hl*.20*fade;
  add+=(vec3(.10,.62,.05)*glow*.20+vec3(.30,.95,.10)*glow2*.40)*on*(.35+.8*uE.y)*o*fade;
  vec3 ey=felRamp(max(in1*(.52+.30*heat+.42*core),lick*(.50+.34*uE.y))); add+=ey*on*fade; occ.a=mix(occ.a,1.,in1*on*.5*fade); }
` + GLMAIN);
glProg('hellfire', `uniform vec4 uP,uR,uG; // uP: pillar height, half width, strength, erosion; uR: ring radius, flame height, strength, erosion; uG: crack reach, heat, scorch, -
float tongue(float x,float y,float H,float seed,float er){ float a=vn(vec2(x*.050+seed,uT*2.1+seed)),b=vn(vec2(x*.021+seed*1.7,uT*1.1)); float h=H*(.30+.62*a+.42*b); float v=y/max(h,1.); if(v<-.12||v>1.6) return 0.; float n=fbm(vec2(x*.045+seed+y*.004,y*.026-uT*3.6)), n2=ridge(vec2(x*.032+seed*2.,y*.019-uT*2.7)); float cl=vn(vec2(x*.017+seed*3.1,uT*.5)); float d=(1.-v)*.86-(1.-n)*(.62+.45*v)+n2*.34*(1.-v)-(1.-smoothstep(.25,.62,cl))*.32-er*(.55+.9*(1.-b)); return d*smoothstep(-.12,.10,v); }
void scene(vec2 p, inout vec3 add, inout vec4 occ){ const float FY=.24;
  if(uL<.5&&uG.z>.01){ vec2 g=vec2(p.x,p.y/FY)/uG.x; float r=length(g); if(r<1.5){ float sc=smoothstep(1.25,.25,r+(fbm(g*3.)-.5)*.6)*uG.z; occ=vec4(.020,.022,.016,sc*.80);
      vec2 w=g+vec2(fbm(g*4.),fbm(g*4.+8.))*.32,x=w*3.1,n=floor(x),f=fract(x); float d1=9.,d2=9.; vec2 b,br; for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){ vec2 q=vec2(i,j),rr=q+h22(n+q+2.)*.9-f; float d=dot(rr,rr); if(d<d1){ d1=d; br=rr; b=q; } } for(int j=-2;j<=2;j++)for(int i=-2;i<=2;i++){ vec2 q=b+vec2(i,j),rr=q+h22(n+q+2.)*.9-f,df=rr-br; if(dot(df,df)>1e-4) d2=min(d2,dot(.5*(br+rr),normalize(df))); }
      float ht=uG.y*(1.15-r)*(.55+.75*fbm(g*3.5+vec2(0.,uT*.35))); float wd=.20*sat(ht); float ck=smoothstep(wd,wd*.25,d2)*smoothstep(1.05,.85,r); add+=felRamp(ck*sat(ht*1.05))*sat(uG.z*1.4)+vec3(.05,.32,.03)*sat(ht)*exp(-d2*9.)*.6*smoothstep(1.1,.6,r)*uG.z; } }
  if(uP.z>.01&&uL<.5){ float y=p.y+6., H=uP.x; float v=y/H; if(v>-.05&&v<1.25){ float sway=(fbm(vec2(y*.012-uT*2.6,1.))-.5)*30.*v; float w=uP.y*(1.05-.35*v+.75*exp(-v*13.))*(.80+.5*vn(vec2(y*.03-uT*6.,p.x>0.?3.:9.))); float ax=abs(p.x-sway)/w; float n=fbm(vec2(p.x*.045,y*.020-uT*5.2)), n2=ridge(vec2(p.x*.035+4.,y*.012-uT*4.)); float d=1.06-ax*.95-(1.-n)*(.45+.55*v)+n2*.30*(1.-v*.6)-smoothstep(.55,1.2,v)*1.1-uP.w*(.5+1.3*n2*.8+.5*(1.-v)); d*=smoothstep(-.05,.02,v); float t=smoothstep(0.,.78,d); t*=mix(.60,1.,max(smoothstep(12.,34.,abs(p.x)),smoothstep(165.,215.,p.y))); add+=felRamp(t)*uP.z*smoothstep(0.,.08,d); occ=mix(occ,vec4(.02,.05,.01,.85),smoothstep(.04,.3,d)*uP.z*.7); } }
  if(uR.z>.01){ for(int i=0;i<2;i++){ float fi=float(i),R=uR.x*(1.-.15*fi)*(1.+.13*(vn(vec2(p.x*.028+fi*7.+uL*3.,2.+uL*5.))-.5)); if(abs(p.x)<R*1.35){ float lean=.22*uR.w+.10; float x=p.x-sign(p.x)*max(0.,p.y)*lean*abs(p.x)/R+(vn(vec2(p.y*.05-uT*2.,sign(p.x)))-.5)*14.*smoothstep(0.,30.,p.y); float q=1.-x*x/(R*R); if(q>0.){ float yb=(uL<.5?1.:-1.)*FY*R*sqrt(q); float y=p.y-yb; float ed=smoothstep(0.,.24,q); float d=tongue(x,y,uR.y*(.30+.70*ed)*(uL<.5?.85:1.)*(1.-.25*fi),fi*5.+uL*6.+2.,uR.w); d-=(1.-smoothstep(0.,.50,q))*.95; d*=smoothstep(0.,.8,ed); float t=smoothstep(0.,.95,d)*(uL<.5?.95:.84); add+=felRamp(t)*uR.z*smoothstep(0.,.08,d)*(1.-.2*fi); occ=mix(occ,vec4(.02,.05,.01,.85),smoothstep(.0,.5,d)*uR.z*.30); } } } } }
` + GLMAIN);
const FELC = { hot: ['250,255,215', '205,255,70', '110,235,35', '30,130,20'], core: ['255,255,235', '240,255,170', '185,255,95', '80,190,40'], head: '130,240,50', trail: '225,255,150' };
OPTS.BL5 = { q: 5, name: 'Burning Legion', desc: '',
  make(q, x, y, o) { const h = 140, HR = h * 1.15, bite = 17, yL = y + h / 2 - bite, tx = x, ty = yL + bite, FY = .24, st = { age: 0, out: -1, dead: false }, PS = R10parts(), EMB = [];
    const T = { peek: .72, wide: 1.12, blaze: 1.46, shut: 1.84, rel: 2.20 }, CORE = 14;
    function release() { st.rel = st.age; for (let i = 0; i < 84; i++) { const c = i < 7 ? 2 : i < 30 ? 1 : 0, a = -Math.PI / 2 + (Math.random() < .7 ? rnd(-.55, .55) : rnd(-1.35, 1.35)), v = c === 2 ? rnd(360, 640) : rnd(260, 980); EMB.push({ x: tx + rnd(-14, 14), y: yL - 8, vx: Math.cos(a) * v, vy: Math.sin(a) * v, c, s: c === 2 ? rnd(4, 5.8) : c ? rnd(2.2, 3.3) : rnd(.8, 1.5), age: -rnd(0, .09), life: c === 2 ? rnd(1, 1.5) : rnd(.5, 1.1), up: true }); } }
    return { get done() { return st.dead; }, T, cam() { return null; },
      update(dt) { st.age += dt; const t = st.age; if (st.rel === undefined && t >= T.rel) release();
        for (const p of EMB) { p.age += dt; if (p.age < 0) continue; const d = Math.exp(-3.1 * dt); p.vx = p.vx * d + Math.sin(p.age * 5 + p.s * 9) * 60 * dt; p.vy = p.vy * d + -40 * dt; p.x += p.vx * dt; p.y += p.vy * dt; }
        if (st.rel !== undefined && st.out < 0) { const k = t - st.rel; st.em = (st.em || 0) + dt * (k < 1.6 ? 20 : 7); while (st.em >= 1) { st.em--; const a = rnd(0, 6.28), r = rnd(14, 96) * (k < 1.6 ? 1 : .6); PS.add({ kind: 'ember', x: tx + Math.cos(a) * r, y: yL + Math.sin(a) * r * FY, vx: rnd(-8, 8), vy: -rnd(30, 70), drag: .5, g: -10, wob: 24, s: rnd(1.1, 2.3), life: rnd(1.4, 2.8), rgb: pick(['190,255,70', '120,235,40', '225,255,130']) }); } }
        fuseStep(st, PS, dt, null); PS.step(dt);
        if (st.rel !== undefined && st.out < 0 && !STAY() && t > st.rel + .8 + HOLD[5] + 1) st.out = 0; if (st.out >= 0) { st.out += dt; if (st.out > 1) st.dead = true; } },
      draw() { const t = st.age, f = fadeOf(st), rs = st.rel !== undefined ? t - st.rel : -1, dark = t >= T.shut + .07 && rs < 0;
        dimAll((.58 * clamp(t / .4) + (dark ? .16 : 0)) * (rs >= 0 ? 1 - clamp((rs - 1.5) / .5) : 1) * f);
        ctx.save(); ctx.globalAlpha = f;
        const ease = (a, b, k) => lerp(a, b, eInOut(clamp(k)));
        let open = 0; if (t > T.peek) open = ease(0, .30, (t - T.peek) / .16); if (t > T.wide) open = ease(.30, 1, (t - T.wide) / .13); if (t > T.blaze) open = ease(1, .92, (t - T.blaze) / .1); if (t > T.shut) open = .92 * (1 - clamp((t - T.shut) / .055));
        const blaze = t > T.blaze ? eOut(clamp((t - T.blaze) / .2)) * (1 - clamp((t - T.shut) / .06)) : 0, horn = t > T.wide ? ease(0, .55, (t - T.wide) / .2) + .55 * blaze : .12 * clamp((t - T.peek) / .2);
        const gone = rs >= 0 ? 1 - clamp(rs / .10) : 1; if (gone > 0) glLive('demon', tx, yL, [-235, -70, 470, 360], { uT: t, uL: 0, uE: [open, blaze, eInOut(clamp(t / .95)), t > T.blaze ? clamp((t - T.blaze) / .1) * .8 : 0], uF: [(dark ? 0 : 1) * horn * (t > T.shut ? 1 - clamp((t - T.shut) / .06) : 1), 0, 0, gone] });
        ctx.save(); ctx.globalCompositeOperation = 'lighter';
        if (t > T.blaze && rs < 0 && !dark) for (const s of [-1, 1]) lglow(tx + s * 49, yL - 126, 130 * blaze, '90,230,40', .20 * blaze);
        if (dark) { const d = clamp((t - T.shut - .1) / (T.rel - T.shut - .1)), pu = .86 + .14 * Math.sin(t * 53) * Math.sin(t * 37); if (d > 0) { lglow(tx, yL - CORE, 14 + 26 * d * d, '120,240,50', .7 * pu); lglow(tx, yL - CORE, 4 + 6 * d * d, '250,255,225', pu); ctx.save(); ctx.translate(tx, yL); ctx.scale(1, FY); lglow(0, 0, 60 * d, '90,220,40', .35 * d); ctx.restore(); } }
        if (rs >= 0) { const g = eOut(Math.min(1, rs / .08)), b = Math.exp(-rs * 5); lglow(tx, yL - 60, 330 * g, '95,215,35', .36 * b); lglow(tx, yL - 40, 175 * g, '185,255,80', .70 * b); lglow(tx, yL - 12, 60 * g, '250,255,215', Math.min(1, 1.15 * b) * Math.exp(-rs * 14)); }
        ctx.restore();
        const un = rs >= 0 ? { uT: t, uL: 0, uP: [330 * eOut(clamp(rs / .10)), 58 * (1 - .25 * clamp(rs / .5)), 1, 1.35 * eIn(clamp((rs - .10) / .50)) + .35 * clamp((rs - .1) / .5)], uR: [22 + 118 * eOut(clamp(rs / .34)), 128 * eOut(clamp(rs / .12)) * lerp(1, .42, eInOut(clamp((rs - .25) / .8))), 1, .95 * eInOut(clamp((rs - .22) / 1.5))], uG: [40 + 95 * eOut(clamp(rs / .3)), .25 + 1.05 * Math.exp(-rs * .55), clamp(rs / .06), 0] } : null;
        if (un && rs > .62) un.uP[2] = 0; if (un && rs > 2.6) un.uR[2] = 0;
        const BX = [-215, -70, 430, 410];
        if (un) glLive('hellfire', tx, yL, BX, un);
        if (rs >= 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; lglow(tx, yL - HR * .45, 92, '255,150,55', .40 * clamp((rs - .1) * 2.5)); lglow(tx, yL - 30, 55, '255,190,90', .2 * clamp((rs - .1) * 2.5)); ctx.restore(); }
        PS.draw(f); drawEmbers(EMB, f, FELC);
        if (rs >= 0) { const hp = HR * popIn(rs), turn = .22 * Math.sin(rs * .8), heat = Math.exp(-rs * 1.7); stuck(5, tx, ty, hp, 0, 0, 0, turn); if (heat > .02) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; tintModel(5, tx, ty - hp / 2, hp, turn, Math.PI, '235,255,185', .9, 0, heat * .8); ctx.restore(); } }
        if (un && un.uR[2]) { un.uL = 1; glLive('hellfire', tx, yL, [-215, -70, 430, 230], un); }
        ctx.restore();
        if (rs >= .42) fuseName(st, x, yL + 68, rs - .42, f, t, FELC); } }; } };

defSound('BL5', 5, () => { const T = { peek: .72, wide: 1.12, blaze: 1.46, shut: 1.84, rel: 2.20 };
  tone(41, 1.8, .16, 'sine', .05, 1.18, 1.0); tone(61.7, 1.5, .07, 'triangle', .25, 1.06, .9);   // the dark piling up: two low notes that don't agree
  tone(92.5, .5, .07, 'triangle', T.peek, .94, .08); tone(98, .5, .05, 'triangle', T.peek, .95, .08);   // the lids part
  tone(55, .7, .22, 'sawtooth', T.wide, .82, .05); tone(110, .45, .06, 'triangle', T.wide, .9, .03); tone(233, .8, .035, 'sine', T.wide + .02, .97, .06); tone(247, .8, .03, 'sine', T.wide + .02, .97, .06);   // they open
  tone(65, .42, .14, 'sawtooth', T.blaze, 1.35, .16);   // the blaze: a growl that climbs
  tone(150, .07, .22, 'sine', T.shut, .4); tone(48, .22, .2, 'sine', T.shut, .6);   // snap shut
  tone(660, .28, .018, 'sine', T.shut + .12, 1.3, .1);   // the spark
  const h = T.rel; tone(62, 1.7, .5, 'sine', h, .45); tone(31, 2.3, .34, 'sine', h); tone(124, .16, .2, 'triangle', h, .35); tone(82, .9, .12, 'sawtooth', h + .02, .55, .01);   // hellfire
  [1, 1.189, 1.498, 2].forEach((m, i) => bell(220 * m, 2.4, .075, h + .05 + i * .045)); bell(554.4, 1.8, .045, h + .42);   // minor, ending on a bright major third
  [0, .15, .32, .5, .7].forEach((d, i) => tone(SCALE[i % 5] * 2, .18, .012, 'sine', h + .47 + d, 1, .02)); bell(880, 1.6, .03, h + 1.35); });
