// ---------- the painter: textures worked out per pixel (WebGL). Everything it draws is a picture the addon can ship:
// rocks, crystals and crust are painted once at load; fire, water and shadow become frame sheets in the game. ----------
const GLC = document.createElement('canvas'), GLG = GLC.getContext('webgl', { premultipliedAlpha: true, preserveDrawingBuffer: true, antialias: false });
const GLSL = `precision highp float; varying vec2 vU; uniform vec4 uBox; uniform float uMode, uT, uL;
float h1(float n){ return fract(sin(n)*43758.5453); }
float h2(vec2 p){ vec3 q=fract(vec3(p.xyx)*.1031); q+=dot(q,q.yzx+33.33); return fract((q.x+q.y)*q.z); }
vec2 h22(vec2 p){ vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973)); q+=dot(q,q.yzx+33.33); return fract((q.xx+q.yz)*q.zy); }
float h3(vec3 p){ p=fract(p*.1031); p+=dot(p,p.zyx+31.32); return fract((p.x+p.y)*p.z); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*f*(f*(f*6.-15.)+10.); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
float vn3(vec3 p){ vec3 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z); }
float fbm(vec2 p){ float a=.5,s=0.; for(int i=0;i<4;i++){ s+=a*vn(p); p=mat2(1.6,1.2,-1.2,1.6)*p+3.1; a*=.5; } return s; }
float fbm3(vec3 p){ float a=.5,s=0.; for(int i=0;i<4;i++){ s+=a*vn3(p); p=p*2.03+7.7; a*=.5; } return s; }
float ridge(vec2 p){ float a=.5,s=0.; for(int i=0;i<4;i++){ s+=a*(1.-abs(2.*vn(p)-1.)); p=mat2(1.6,1.2,-1.2,1.6)*p+5.3; a*=.5; } return s; }
mat2 rot(float a){ float c=cos(a),s=sin(a); return mat2(c,-s,s,c); }
float sat(float x){ return clamp(x,0.,1.); }
const float PI=3.14159265, TAU=6.2831853;
vec3 fireRamp(float t){ t=sat(t); vec3 c=mix(vec3(0),vec3(.42,.05,.01),smoothstep(0.,.22,t)); c=mix(c,vec3(1.,.30,.03),smoothstep(.18,.45,t)); c=mix(c,vec3(1.,.66,.16),smoothstep(.42,.7,t)); return mix(c,vec3(1.,.96,.80),smoothstep(.68,.98,t)); }
vec3 felRamp(float t){ t=sat(t); vec3 c=mix(vec3(0),vec3(.02,.20,.02),smoothstep(0.,.22,t)); c=mix(c,vec3(.16,.74,.05),smoothstep(.18,.45,t)); c=mix(c,vec3(.70,1.,.16),smoothstep(.42,.7,t)); return mix(c,vec3(1.,1.,.78),smoothstep(.68,.98,t)); }
`;
const GLP = {};
function glProg(name, body) { const g = GLG; const sh = (t, s) => { const o = g.createShader(t); g.shaderSource(o, s); g.compileShader(o); if (!g.getShaderParameter(o, g.COMPILE_STATUS)) console.error(name, g.getShaderInfoLog(o)); return o; };
  const p = g.createProgram(); g.attachShader(p, sh(g.VERTEX_SHADER, 'attribute vec2 a; varying vec2 vU; void main(){ vU=a*.5+.5; gl_Position=vec4(a,0,1); }')); g.attachShader(p, sh(g.FRAGMENT_SHADER, GLSL + body)); g.bindAttribLocation(p, 0, 'a'); g.linkProgram(p); if (!g.getProgramParameter(p, g.LINK_STATUS)) console.error(name, g.getProgramInfoLog(p));
  return (GLP[name] = { p, u: {} }); }
if (GLG) { const b = GLG.createBuffer(); GLG.bindBuffer(GLG.ARRAY_BUFFER, b); GLG.bufferData(GLG.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), GLG.STATIC_DRAW); GLG.enableVertexAttribArray(0); GLG.vertexAttribPointer(0, 2, GLG.FLOAT, false, 0, 0); }
// paint `name` into a pw x ph picture; box = [x, y, w, h] in the shader's own units (y up)
function glPaint(name, pw, ph, box, un, x0 = 0) { const g = GLG, P = GLP[name]; g.useProgram(P.p); g.viewport(x0, 0, pw, ph);
  const set = (k, v) => { const l = k in P.u ? P.u[k] : (P.u[k] = g.getUniformLocation(P.p, k)); if (!l) return; if (typeof v === 'number') g.uniform1f(l, v); else if (v.length === 2) g.uniform2fv(l, v); else if (v.length === 3) g.uniform3fv(l, v); else if (v.length === 4) g.uniform4fv(l, v); else g.uniform4fv(l, v); };
  set('uBox', box); for (const k in un) set(k, un[k]); g.drawArrays(g.TRIANGLES, 0, 3); }
function glSize(w, h) { if (GLC.width < w) GLC.width = w; if (GLC.height < h) GLC.height = h; }
// painted once: a picture on its own canvas
function bake(name, w, h, box, un) { if (!GLG) return document.createElement('canvas'); glSize(w, h); GLG.clearColor(0, 0, 0, 0); GLG.clear(GLG.COLOR_BUFFER_BIT); glPaint(name, w, h, box, un); const c = document.createElement('canvas'); c.width = w; c.height = h; c.getContext('2d').drawImage(GLC, 0, GLC.height - h, w, h, 0, 0, w, h); return c; }
// painted live over the scene, centred on the spot (tx, yL): first what covers (dark, solid), then what glows
function glLive(name, tx, yL, box, un, alpha = 1, cover = true) { if (!GLG || alpha <= 0) return; const T = ctx.getTransform(), res = Math.min(LIVE_RES, Math.max(.5, T.a)), w = Math.round(box[2] * res), h = Math.round(box[3] * res); glSize(w, h);
  const A0 = ctx.globalAlpha; ctx.save();
  for (const m of cover ? [1, 0] : [0]) { GLG.clearColor(0, 0, 0, 0); GLG.clear(GLG.COLOR_BUFFER_BIT); glPaint(name, w, h, box, { ...un, uMode: m }); ctx.globalAlpha = A0 * alpha; ctx.globalCompositeOperation = m ? 'source-over' : 'lighter'; ctx.drawImage(GLC, 0, GLC.height - h, w, h, tx + box[0], yL - box[1] - box[3], box[2], box[3]); }
  ctx.restore(); }
let LIVE_RES = 1.5;
const GLMAIN = `void main(){ vec2 p=uBox.xy+vU*uBox.zw; vec3 add=vec3(0); vec4 occ=vec4(0); scene(p,add,occ); vec2 e=smoothstep(vec2(0),vec2(.06),vU)*smoothstep(vec2(0),vec2(.06),1.-vU); float ed=e.x*e.y; gl_FragColor = uMode>.5 ? vec4(occ.rgb*occ.a,occ.a)*ed : vec4(add*ed,1.); }`;
