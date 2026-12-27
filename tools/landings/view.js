// what the mockup draws at some moments, and the biggest pictures
const l=require('./load'),fs=require('fs');(async()=>{const [,,k,id,ts]=process.argv;const {b,p}=await l.open(k);
await p.evaluate(()=>{REC.item=null});
const u=await p.evaluate(([id,ts])=>{const X=INNER;X.fix(1);let sd=987654321;Math.random=()=>{sd=(Math.imul(sd,1664525)+1013904223)>>>0;return sd/4294967296};A.play(id,true);const o=document.createElement('canvas');const n=ts.length,cw=440,ch=400;o.width=cw*Math.min(5,n);o.height=ch*Math.ceil(n/5);const g=o.getContext('2d');let t=0,j=0;for(let f=0;f<900&&j<n;f++){A.step(1/60);t+=1/60;if(t>=ts[j]-1e-6){A.render();g.drawImage(X.ctx.canvas,540,70,660,600,(j%5)*cw,Math.floor(j/5)*ch,cw,ch);j++}}return o.toDataURL('image/jpeg',.9)},[id,ts.split(',').map(Number)]);
fs.writeFileSync('view.jpg',Buffer.from(u.split(',')[1],'base64'));await b.close()})()
