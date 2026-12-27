const {chromium}=require('playwright'),fs=require('fs');
const D='/mnt/project-files/1.7.0/popups/all-together/sets/';
exports.IDS={sky:'XGLf XRsLf XPLf XBif',legion:'MG MB MP MC',oldgods:'YG NB7 YM CW2 CB',elemental:'W6 E2 LS FS2',ravens:'RS2 RV RM2 RT',uldum:'UG UN4 US5 UH5 UX UO',pirates:'PD5 PC PR PH2 PJ',crew:'WA YC WJ4 JW BV WZ5 ZS3 SP2 WK4 WQ5'};
exports.src=k=>{let s=fs.readFileSync(D+k+'.js','utf8');
 // the game draws the world, the item and the text; here they only leave a note
 s=s.replace('function world(lanes) {','function world(lanes) { return;').replace(/function txt\(([^)]*)\) \{/,(m,a)=>`function txt(${a}) { return 0;`);
 s=s.replace(/function drawModel\(q, x, y, h, turn = 0, rot = 0, light = 0([^)]*)\) \{/g,(m)=>m+` if (window.REC.item && ctx === window.REC.ctx) { window.REC.item(q, x, y, h, turn, rot, null, 0, light, 1); return; }`);
 // (every copy of it: the sky set defines tintModel twice and the last one counts)
 s=s.replace(/function tintModel\(([^)]*)\) \{/g,(m)=>m+` if (window.REC.item && ctx === window.REC.ctx) { window.REC.item(q, x, y, h, turn, rot, rgb, amt, light, alpha); return; }`);
 // fire is only drawn where the mockup's screen is; the game shows more around it
 s=s.replace('c0 = ctx.canvas, P = 24,','c0 = ctx.canvas, P = 400,');
 s=s.replace('ctx.drawImage(GLF.cv, 0, GLF.cv.height - last.px[1], last.px[0], last.px[1], x + last.L, y + last.U, last.px[0] / last.s, last.px[1] / last.s);',m=>'window.REC.fire = 1; '+m+' window.REC.fire = 0;');
 s=s.replace('x0 = Math.max(0, Math.floor(X - r * c)), y0 = Math.max(0, Math.floor(Y - r * c)), x1 = Math.min(W, Math.ceil(X + r * c)), y1 = Math.min(H, Math.ceil(Y + r * c))','x0 = Math.floor(X - r * c), y0 = Math.floor(Y - r * c), x1 = Math.ceil(X + r * c), y1 = Math.ceil(Y + r * c)');
 s=s.replace(/function stuck\(([^)]*)\) \{/,(m)=>m); // (kept: it calls drawModel)
 s=s.replace('function R10name(x, ny, sc, u, f, out, q = 5, NC) {',m=>m+' if (window.REC.on) { if (u > 0) window.REC.ev("name", u, x, ny); return; }');
 s=s.replace('function fuseName(st, x, ny, k0, f, t, C) {',m=>m+' if (window.REC.on) { window.REC.ev("fuse", k0, x, ny); return; }');
 // C'Thun's whispers pick their lines at random and never the same twice running: every run here must draw the same thing
 s=s.replace('const whisperPick = () => {','const whisperPick = () => { WSAY = [0, 2, 1]; return;');
 const i=s.lastIndexOf('return { play(');if(i<0)throw Error('adapter');s=s.slice(0,i)+'window.INNER = { get S() { return S; }, ctx, OPTS, begin, get CURP() { return typeof CURP === "undefined" ? null : CURP; }, fix(d) { try { DPR = d; } catch (e) {} resize(); }, lp(dt) { if (typeof drawLP === "function") drawLP(dt); } };\n'+s.slice(i);
 return s;};
exports.open=async(k,args)=>{const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});const p=await b.newPage({viewport:{width:1280,height:720}});p.on('pageerror',e=>console.log(k,'ERR',e.message));p.on('console',m=>{if(m.type()=='error'||m.text().startsWith('!'))console.log(k,m.text().slice(0,300))});
 await p.setContent('<body style="margin:0"><style>@font-face{font-family:Georgia;src:url(data:font/woff2;base64,'+fs.readFileSync(__dirname+'/gelasio-latin-400-normal.woff2','base64')+')}#h>*{} .screen,#screen{width:1280px;height:720px}</style><div id=h></div></body>');
 await p.evaluate(()=>document.fonts.load('30px Georgia'));await p.addScriptTag({content:fs.readFileSync(__dirname+'/rec.js','utf8')});await p.evaluate(()=>{window.SETS={}});await p.addScriptTag({content:exports.src(k)});
 await p.evaluate(k=>{let sd=12345;Math.random=()=>{sd=(sd*1664525+1013904223)>>>0;return sd/4294967296};document.getElementById('h').innerHTML=SETS[k].html;window.A=SETS[k].run(document,()=>0,()=>{},OfflineAudioContext)},k);
 for(let i=0;i<600;i++){if(await p.evaluate(()=>window.INNER&&A.ready()))break;await p.waitForTimeout(100)}
 await p.addScriptTag({content:fs.readFileSync(__dirname+'/fit.js','utf8')});return{b,p}};
