// Re-chooses BC1/BC3 blocks so the file zips smaller, inside an error limit against what the page shows now.
// g++ -O3 -march=native -ffast-math squeeze.cpp -o squeeze; squeeze in.blp out.blp <weight of size> <most a color or alpha value may move, of 255> <mask>
// mask: one byte per block, 0 = as it is, 1 = drawn larger than stored (careful), 2 = the rest. Smooth blocks may move much less than busy
// ones: a step in a soft glow shows, the same step in a sparkle doesn't
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <cstring>
#include <vector>
#include <algorithm>
#include <cmath>
using namespace std; typedef uint8_t u8;
struct Col{u8 c[48];}; struct Al{u8 a[16];};
static void pal(const u8*b,bool four,int P[4][3]){int c0=b[0]|b[1]<<8,c1=b[2]|b[3]<<8;auto e=[](int c,int*o){int r=c>>11,g=c>>5&63,l=c&31;o[0]=r<<3|r>>2;o[1]=g<<2|g>>4;o[2]=l<<3|l>>2;};e(c0,P[0]);e(c1,P[1]);
 for(int k=0;k<3;k++)if(four||c0>c1){P[2][k]=(2*P[0][k]+P[1][k])/3;P[3][k]=(P[0][k]+2*P[1][k])/3;}else{P[2][k]=(P[0][k]+P[1][k])/2;P[3][k]=0;}}
static void dc(const u8*b,bool four,Col&o){int P[4][3];pal(b,four,P);uint32_t s;memcpy(&s,b+4,4);for(int i=0;i<16;i++){int q=s>>(2*i)&3;for(int k=0;k<3;k++)o.c[i+16*k]=P[q][k];}}
static void da(const u8*b,Al&o){int a[8];a[0]=b[0];a[1]=b[1];if(a[0]>a[1])for(int i=1;i<7;i++)a[i+1]=((7-i)*a[0]+i*a[1])/7;else{for(int i=1;i<5;i++)a[i+1]=((5-i)*a[0]+i*a[1])/5;a[6]=0;a[7]=255;}
 uint64_t s=0;memcpy(&s,b+2,6);for(int i=0;i<16;i++)o.a[i]=a[s>>(3*i)&7];}
int main(int c,char**v){FILE*f=fopen(v[1],"rb");fseek(f,0,2);long n=ftell(f);rewind(f);vector<u8>B(n);fread(B.data(),1,n,f);fclose(f);
 float lam0=atof(v[3]);int cap0=atoi(v[4]);bool five=B[9]==8;int W,H;memcpy(&W,&B[12],4);memcpy(&H,&B[16],4);uint32_t off;memcpy(&off,&B[20],4);int S=five?16:8,bw=W/4,bh=H/4,N=bw*bh;
 u8*D=&B[off];vector<Col>R(N),Q(N);vector<Al>A(N),Z(N);for(int i=0;i<N;i++){u8*b=D+(size_t)i*S;if(five)da(b,A[i]);else memset(A[i].a,255,16);dc(b+(five?8:0),five,R[i]);}
 vector<u8>M(N);f=fopen(v[5],"rb");if(fread(M.data(),1,N,f)!=(size_t)N)return 1;fclose(f);Q=R;Z=A; // weights: a clear pixel's color only counts beside one that shows (the game blends neighbours)
 vector<u8>al(five?(size_t)W*H:0),wt=al;if(five){for(int i=0;i<N;i++)for(int p=0;p<16;p++)al[((size_t)(i/bw)*4+p/4)*W+(i%bw)*4+p%4]=A[i].a[p];
  for(int y=0;y<H;y++)for(int x=0;x<W;x++){int m=0;for(int j=max(0,y-1);j<=min(H-1,y+1);j++)for(int k=max(0,x-1);k<=min(W-1,x+1);k++)m=max(m,(int)al[(size_t)j*W+k]);wt[(size_t)y*W+x]=m;}}
 const int WIN=32000/S;int pd=0,pdA=0;const float LIT=7.4f*1.f,NEW=21;double se=0,cnt=0;int mx=0;
 for(int i=0;i<N;i++){u8*b=D+(size_t)i*S;bool zero=true;for(int k=0;k<S;k++)if(b[k]){zero=false;break;}if(!M[i]){pd=0;continue;}if(zero&&!five){ if(i&&!memcmp(b-S,b,S))pd=1;else pd=0; continue;}
  if(zero){pd=1;continue;}
  float w[48];int wi[16];for(int p=0;p<16;p++){wi[p]=five?wt[((size_t)(i/bw)*4+p/4)*W+(i%bw)*4+p%4]:255;w[p]=w[p+16]=w[p+32]=(wi[p]/255.f)*(wi[p]/255.f);}
  int rg=0;for(int k=0;k<3;k++){int a=255,z=0;for(int p=0;p<16;p++){int q=R[i].c[p+16*k]*(five?A[i].a[p]:255)/255;a=min(a,q);z=max(z,q);}rg=max(rg,z-a);}
  if(five){int a=255,z=0;for(int p=0;p<16;p++){a=min(a,(int)A[i].a[p]);z=max(z,(int)A[i].a[p]);}rg=max(rg,z-a);}
  int cap=min(cap0,2+rg/6);float lam=lam0*min(1.f,(rg+4)/40.f);if(M[i]==1){cap=min(cap,3);lam*=.25f;}
  u8*cb=b+(five?8:0);int lo=max(0,i-WIN);
  // both halves copied from one place continue one match; alpha alone and color alone cost a match each
  float bestA=lam*8*LIT,bestC=lam*8*LIT,bestF=1e30;int iA=-1,iC=-1,iF=-1,iS=-1;float litA=bestA;
  float T[16][4];int TM[16][4];{int P[4][3];pal(cb,five,P);for(int p=0;p<16;p++)for(int s=0;s<4;s++){float e=0;int m=0;for(int k=0;k<3;k++){int d=abs(P[s][k]-R[i].c[p+16*k]);e+=d*d;m=max(m,d);}T[p][s]=e*w[p];TM[p][s]=m*wi[p]/255;}}
  for(int j=i-1;j>=lo;j--){int d=i-j;float eA=0,eC=0;
   if(five){int s=0;for(int p=0;p<16;p++){int q=Z[j].a[p]-A[i].a[p];s+=q*q;}eA=3.f*s;}
   if(eA<bestA+bestC+lam*200){float s=0;const float lim=max(bestF-eA,bestC);for(int k=0;k<48&&s<lim;k+=16)for(int p=k;p<k+16;p++){float q=(float)((int)Q[j].c[p]-(int)R[i].c[p]);s+=q*q*w[p];}eC=s;}else eC=1e30;
   auto okC=[&]{for(int p=0;p<48;p++)if(abs(Q[j].c[p]-R[i].c[p])*wi[p&15]>cap*255)return false;return true;};
   auto okA=[&]{for(int p=0;p<16;p++)if(abs(Z[j].a[p]-A[i].a[p])>cap||(A[i].a[p]==0)!=(Z[j].a[p]==0)&&abs(Z[j].a[p]-A[i].a[p])>2)return false;return true;};
   float jf=eA+eC+lam*(d==pd?1:NEW);if(jf<bestF&&okC()&&(!five||okA())){bestF=jf;iF=j;}
   if(five){float ja=eA+lam*NEW;if(ja<bestA&&okA()){bestA=ja;iA=j;}}
   float jc=eC+lam*NEW;if(jc<bestC&&okC()){bestC=jc;iC=j;iS=-1;}
   {const u8*q=D+(size_t)j*S+(five?12:4);uint32_t s;memcpy(&s,q,4);float e=lam*(4*LIT+NEW);for(int p=0;p<16&&e<bestC;p++)e+=T[p][s>>(2*p)&3];if(e<bestC){bool g=true;for(int p=0;p<16;p++)if(TM[p][s>>(2*p)&3]>cap)g=false;if(g){bestC=e;iS=j;iC=-1;}}}
  }
  if(!five)bestA=0;
  if(iF>=0&&bestF<=bestA+bestC){memcpy(b,D+(size_t)iF*S,S);pd=i-iF;Q[i]=Q[iF];Z[i]=Z[iF];}
  else{ if(five&&iA>=0){memcpy(b,D+(size_t)iA*S,8);Z[i]=Z[iA];}
   if(iC>=0){memcpy(cb,D+(size_t)iC*S+(five?8:0),8);Q[i]=Q[iC];pd=i-iC;}else{pd=0;if(iS>=0){memcpy(cb+4,D+(size_t)iS*S+(five?12:4),4);dc(cb,five,Q[i]);}}}
  for(int p=0;p<16;p++)if(wi[p])for(int k=0;k<3;k++){int d=abs(Q[i].c[p+16*k]-R[i].c[p+16*k])*wi[p]/255;se+=d*d;cnt++;mx=max(mx,d);}
 }
 f=fopen(v[2],"wb");fwrite(B.data(),1,n,f);fclose(f);printf("%s rmse %.2f max %d\n",v[1],cnt?sqrt(se/cnt):0,mx);}
