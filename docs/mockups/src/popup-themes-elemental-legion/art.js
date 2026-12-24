// ---------- the stone: every rock is a solid cut by random planes, lit from the upper left, painted once ----------
const ROCKG = `uniform vec4 uS, uR; uniform float uLit;
vec3 pn(float i){ vec3 v=vec3(h1(i*1.7+uS.x*13.1),h1(i*2.9+uS.x*7.7+3.),h1(i*4.3+uS.x*3.3+9.))*2.-1.; return normalize(v+1e-3); }
mat3 R3(float a,float b){ float c=cos(a),s=sin(a),d=cos(b),e=sin(b); return mat3(c,0.,-s,0.,1.,0.,s,0.,c)*mat3(1.,0.,0.,0.,d,e,0.,-e,d); }
float edge;
float map(vec3 q){ vec3 p=q/vec3(uS.y,uS.z,uS.y); p.x+=uS.w*p.y*p.y; float m1=-9.,m2=-9.; for(int i=0;i<15;i++){ float f=float(i); vec3 n=pn(f); float d=dot(p,n)-(.62+.34*h1(f*5.1+uS.x)); if(d>m1){ m2=m1; m1=d; } else m2=max(m2,d); } edge=m1-m2; float ro=fbm3(q*vec3(3.4,2.2,3.4)+uS.x)-.5; return (m1+.10*ro+.03*(vn3(q*13.+uS.x)-.5))*min(uS.y,uS.z)*.72; }
`;
glProg('rock', ROCKG + `void main(){ vec2 s=uBox.xy+vU*uBox.zw; mat3 M=R3(uR.x,uR.y); vec3 o=M*vec3(s,3.),d=M*vec3(0,0,-1.); float t=0.,h=1.; for(int i=0;i<70;i++){ h=map(o+d*t); if(h<.002||t>6.) break; t+=h; }
  if(t>6.||h>.02){ gl_FragColor=vec4(0); return; } vec3 p=o+d*t; float eg=edge; vec2 e=vec2(.012,0); vec3 n=normalize(vec3(map(p+e.xyy)-map(p-e.xyy),map(p+e.yxy)-map(p-e.yxy),map(p+e.yyx)-map(p-e.yyx))); n=n*M;
  float tex=fbm3(p*vec3(7.,11.,7.)+uS.x*3.), wear=smoothstep(.10,.0,eg), crk=smoothstep(.02,.0,abs(fbm3(p*vec3(1.6,.9,1.6)+uS.x*9.)-.47))*.4;
  if(uLit<.5){ float k=sat(dot(n,normalize(vec3(-.5,.75,.55)))), sk=.5+.5*n.y; vec3 c=mix(vec3(.21,.18,.165),vec3(.44,.385,.33),tex); c*=.20+.22*sk+1.05*k; c+=vec3(.34,.30,.25)*wear*(.25+k); c*=1.-crk; gl_FragColor=vec4(c,1.); }
  else { vec3 L=normalize(vec3(uR.z,uR.w,.35)); float k=pow(sat(dot(n,L)),1.2), rim=pow(1.-sat(n.z),2.5)*sat(dot(n,L)+.35); vec3 c=vec3(1.)*(k*(.55+.6*tex)*(1.-crk)+rim*.9+wear*k*.6); gl_FragColor=vec4(c,1.); } }`);
// the broken crust: plates of ground, each heaved and tilted its own way, seen from the popup's low angle
glProg('crust', `uniform float uUp,uLit,uSeed; uniform vec2 uC;
float ga,ge; vec2 gc;
float H(vec2 g){ vec2 w=g+vec2(fbm(g*3.+uSeed),fbm(g*3.+9.+uSeed))*.34, x=w*3.6,n=floor(x),f=fract(x); float d1=9.; vec2 b,br; for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){ vec2 q=vec2(i,j),r=q+h22(n+q+uSeed)*.9-f; float d=dot(r,r); if(d<d1){ d1=d; br=r; b=q; } }
  float ed=9.; for(int j=-2;j<=2;j++)for(int i=-2;i<=2;i++){ vec2 q=b+vec2(i,j),r=q+h22(n+q+uSeed)*.9-f; vec2 df=r-br; if(dot(df,df)>1e-4) ed=min(ed,dot(.5*(br+r),normalize(df))); }
  vec2 id=n+b; gc=(x+br)/3.6; ge=ed; float rc=length(gc), rr=1.15*uUp; float on=smoothstep(rr,rr-.45,rc)*smoothstep(1.12,.8,rc); vec2 rn=h22(id+3.7+uSeed); float lift=on*(.015+.10*rn.x*rn.x)*smoothstep(.02,.42,rc); vec2 out2=gc/max(rc,.05); float tl=on*(.12+.5*rn.y);
  float slab=lift+dot(w-gc,out2)*-tl*.55+dot(w-gc,vec2(rn.x-.5,rn.y-.5))*on*.35; float gap=smoothstep(.0,.035+.05*on,ed); ga=on; return mix(-.22*on,slab,gap)+(fbm(g*14.)-.5)*.018*(.3+on); }
void main(){ vec2 s=uBox.xy+vU*uBox.zw; float ce=.971,se=.24; // ray: look down at 13.9 degrees
  vec3 o=vec3(s.x,s.y*ce+3.*se,-s.y*se+3.*ce),d=vec3(0,-se,-ce); float t0=(o.y-.26)/se; vec3 p=o+d*t0; bool hit=false; vec3 q0=p; for(int i=0;i<190;i++){ float hh=H(p.xz); if(p.y<hh){ hit=true; break; } q0=p; p+=d*clamp((p.y-hh)*.6,.004,.07); if(p.y<-.3) break; } bool wall=false; if(hit){ vec3 a0=q0,b0=p; for(int i=0;i<6;i++){ vec3 m=.5*(a0+b0); if(m.y<H(m.xz)) b0=m; else a0=m; } p=b0; wall=H(p.xz)-p.y>.012; }
  float hh=H(p.xz),on=ga,ed=ge; float R=length(p.xz); vec2 e=vec2(.012,0); vec3 n=normalize(vec3(H(p.xz-e.xy)-H(p.xz+e.xy),.024,H(p.xz-e.yx)-H(p.xz+e.yx))); float tex=fbm(p.xz*9.+3.), deep=sat(-p.y*5.);
  float a=smoothstep(.2,.28,on)*smoothstep(1.0,.95,R+(fbm(p.xz*6.)-.5)*.2); if(wall){ n=normalize(vec3(0.,.12,1.)); tex=.55*fbm(vec2(p.x*7.,p.y*46.))+.2; ed=1.; } if(!hit) a=0.;
  if(uLit<.5){ float k=sat(dot(n,normalize(vec3(-.5,.75,.35)))); vec3 c=mix(vec3(.15,.125,.11),vec3(.36,.31,.26),tex)*(.22+1.0*k); c+=vec3(.26,.22,.18)*smoothstep(.07,.0,ed)*k*(1.-deep); if(wall) c*=.62; c*=1.-.93*deep; gl_FragColor=vec4(c*a,a); }
  else { vec3 L=normalize(vec3(-p.x,.30,-p.z)); float k=sat(dot(n,L))*exp(-R*1.5); float g=k*(.8+.6*tex)+deep*1.5*smoothstep(.95,.1,R); gl_FragColor=vec4(vec3(g)*a,a); } }`);
const tint = (c, rgb) => { const o = document.createElement('canvas'); o.width = c.width; o.height = c.height; const g = o.getContext('2d'); g.drawImage(c, 0, 0); g.globalCompositeOperation = 'multiply'; g.fillStyle = `rgb(${rgb})`; g.fillRect(0, 0, o.width, o.height); g.globalCompositeOperation = 'destination-in'; g.drawImage(c, 0, 0); return o; };
const RS = 84, RN = 12, RK = 5, SW = 150, SH = 250, SK = 9, CW_ = 690, CH_ = 240, CK = 8, WARM = '255,140,48', COOL = '70,170,255';
const ART = {};
function atlas(name, w, h, cols, rows, fn) { const c = document.createElement('canvas'); c.width = w * cols; c.height = h * rows; const g = c.getContext('2d'); for (let r = 0; r < rows; r++) for (let q = 0; q < cols; q++) g.drawImage(fn(q, r), q * w, r * h); ART[name] = c; }
function bakeArt(part) {
  const R = (j, k, lx) => { const B = [-1.2, -1.2, 2.4, 2.4], a = j / RN * 6.283, u = { uS: [k * 1.37 + 2.1, .74, .62 + .1 * (k % 3), 0], uR: [a, .5 + a, lx, -.1], uLit: lx ? 1 : 0 }; return bake('rock', RS, RS, B, u); };
  const T = (k, lx) => bake('rock', SW, SH, [-1.05, -1.75, 2.1, 3.5], { uS: [k * 2.13 + 5.3, .40 + .1 * h01(k), 1.12, .16 * (k % 2 ? 1 : -1)], uR: [k * 1.9, .12, lx, -.1], uLit: lx ? 1 : 0 });
  const half = c => { const o = document.createElement('canvas'); o.width = c.width / 2; o.height = c.height / 2; const g = o.getContext('2d'); g.imageSmoothingQuality = 'high'; g.drawImage(c, 0, 0, o.width, o.height); return o; };
  const C = (j, l) => half(bake('crust', CW_ * 2, CH_ * 2, [-1.15, -.4, 2.3, .8], { uUp: (j + 1) / CK, uLit: l, uSeed: 4.0 }));
  if (!part || part === 'rock') { atlas('rock', RS, RS, RN, RK, (j, k) => R(j, k, 0)); atlas('rockW', RS, RS, RN, RK, (j, k) => tint(R(j, k, .9), WARM)); atlas('rockC', RS, RS, RN, RK, (j, k) => tint(R(j, k, -.9), COOL)); }
  if (!part || part === 'stone') { atlas('stone', SW, SH, SK, 1, k => T(k, 0)); atlas('stoneR', SW, SH, SK, 1, k => tint(T(k, 1), WARM)); atlas('stoneL', SW, SH, SK, 1, k => tint(T(k, -1), WARM)); }
  if (!part || part === 'crust') { atlas('crust', CW_, CH_, 2, CK / 2, (q, r) => C(r * 2 + q, 0)); atlas('crustL', CW_, CH_, 2, CK / 2, (q, r) => tint(C(r * 2 + q, 1), WARM)); } }
const h01 = n => { const x = Math.sin(n * 127.1) * 43758.5453; return x - Math.floor(x); };
function lit(img, x, y, w, h, a) { if (a <= .01) return; ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.globalAlpha *= Math.min(1, a); ctx.drawImage(img, x, y, w, h); if (a > 1) { ctx.globalAlpha *= Math.min(1, a - 1); ctx.drawImage(img, x, y, w, h); } ctx.restore(); }
// the crust's rim dissolves into the ground instead of ending in a hard lip
function softRim(c) { const g = c.getContext('2d'), m = document.createElement('canvas'); m.width = c.width; m.height = c.height; const k = m.getContext('2d'); for (let r = 0; r < CK / 2; r++) for (let q = 0; q < 2; q++) { k.save(); k.beginPath(); k.rect(q * CW_, r * CH_, CW_, CH_); k.clip(); k.translate((q + .5) * CW_, (r + .47) * CH_); k.scale(1, .315); const w = k.createRadialGradient(0, 0, 0, 0, 0, 335); w.addColorStop(0, '#000'); w.addColorStop(.74, '#000'); w.addColorStop(.9, 'rgba(0,0,0,.45)'); w.addColorStop(1, 'rgba(0,0,0,0)'); k.fillStyle = w; k.fillRect(-400, -800, 800, 1600); k.restore(); } g.globalCompositeOperation = 'destination-in'; g.drawImage(m, 0, 0); g.globalCompositeOperation = 'source-over'; }
