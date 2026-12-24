/* vrsim ROM volcado.bin... : ejecuta la orden 2 (carrera) del programa del SVP de VR con cada volcado de su DRAM.
   Una linea por volcado: instrucciones de geometria y de dibujo. Opciones: -r ORDEN (5 = letras de SEGA, 6 = intro), -o DIR (DRAM resultante), -p FICHERO (veces por PC y fase),
   -q FICHERO (por poligono: volcado, pc de quien lo mete, objeto, instrucciones). Semantica: la de los emuladores (1 instruccion = 1). */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef uint16_t u16; typedef uint32_t u32; typedef uint8_t u8;
static u16 rom[0x100000], prog[0x10000], ram[2][256], dram[0x10000];
static u32 A, PMC, pmac[2][5]; static u16 X, Y, ST, PC, stk[6], XST, XST2; static int sp, have, set, err;
static u8 r[8]; static unsigned long ni; static unsigned long cnt[2][0x10000]; static int fase;
static int32_t P(void){ return (int32_t)(int16_t)X * (int16_t)Y * 2; }
static int inc(int mode){ int i=(mode>>11)&7; if(i){ if(i!=7) i--; i=1<<i; if(mode&0x8000) i=-i; } return i; }
static void ow(u16 *p, u16 d){ int s; for(s=0;s<16;s+=4) if(d&(15<<s)) *p=(u16)((*p&~(15<<s))|(d&(15<<s))); }
static u32 pmio(int reg,int w,u32 d,u16 op){
  if(set){ set=0; if((op&0xff0f)&&(op&0xfff0)) return 0; pmac[w][reg]=PMC; return 0; }
  have=0;
  if(reg==4||(ST&0x60)){
    int mode=pmac[w][reg]>>16, a=pmac[w][reg]&0xffff;
    if(w){
      if((mode&0x43ff)==0x18){ if(mode&0x400) ow(&dram[a],d); else dram[a]=d; pmac[1][reg]+=inc(mode); }
      else if((mode&0xfbff)==0x4018){ if(mode&0x400) ow(&dram[a],d); else dram[a]=d; pmac[1][reg]+=(a&1)?31:1; }
      else if((mode&0x47ff)==0x1c){ prog[a&0x3ff]=d; pmac[1][reg]+=inc(mode); }
      else { if(!err) fprintf(stderr,"escritura %04X:%04X en %04X\n",mode,a,PC-1); err=1; }
    } else {
      if((mode&0xfff0)==0x800){ pmac[0][reg]+=1; d=rom[a|((mode&15)<<16)]; }
      else if((mode&0x47ff)==0x18){ d=dram[a]; pmac[0][reg]+=inc(mode); }
      else { if(!err) fprintf(stderr,"lectura %04X:%04X en %04X\n",mode,a,PC-1); err=1; d=0; }
    }
    PMC=pmac[w][reg]; return d;
  }
  return 0xffffffff;
}
static u16 rd(int g,u16 op){ u32 d;
  switch(g){ case 0: return 0xffff; case 1: return X; case 2: return Y; case 3: return A>>16; case 4: return ST;
    case 5: sp=(sp+5)%6; return stk[sp]; case 6: return PC; case 7: return (u32)P()>>16;
    case 8: d=pmio(0,0,0,op); if(d!=0xffffffff) return d; d=XST2; XST2&=~2; return d;
    case 9: d=pmio(1,0,0,op); return d; case 10: d=pmio(2,0,0,op); return d;
    case 11: d=pmio(3,0,0,op); return d!=0xffffffff?d:XST; case 12: return pmio(4,0,0,op);
    case 14: if(have){ have=0; set=1; { u16 l=PMC; return (u16)(((l<<4)&0xfff0)|((l>>4)&15)); } } have=1; return PMC;
    case 15: have=set=0; return A; } return 0; }
static void wr(int g,u16 v,u16 op){
  switch(g){ case 1: X=v; break; case 2: Y=v; break; case 3: A=(A&0xffff)|((u32)v<<16); break; case 4: ST=v; break;
    case 5: stk[sp]=v; sp=(sp+1)%6; break; case 6: PC=v; break;
    case 8: if(pmio(0,1,v,op)==0xffffffff) XST2=v; break; case 9: pmio(1,1,v,op); break; case 10: pmio(2,1,v,op); break;
    case 11: if(pmio(3,1,v,op)==0xffffffff){ XST=v; XST2|=1; } break; case 12: pmio(4,1,v,op); break;
    case 14: if(have){ have=0; set=1; PMC=(PMC&0xffff)|((u32)v<<16); } else { have=1; PMC=(PMC&0xffff0000)|v; } break;
    case 15: have=set=0; A=(A&0xffff0000)|v; break; } }
static u16 *pt(int p,int m){ int b=p>>2, i=p&3; u8 v; if(i==3) return &ram[b][m]; v=r[p];
  if(m==1) r[p]++; else if(m){ int k=ST&7; u8 q=k?(1<<k)-1:255; r[p]=(v&~q)|((m==2?v-1:v+1)&q); } return &ram[b][v]; }
static void zn(void){ ST&=0x0fff; if(!A) ST|=0x2000; else ST|=(A>>16)&0x8000; }
static int cond(u16 op){ int c=op&0xf0; if(!c) return 1; if(c==0x50) return !((ST^(op<<5))&0x2000); if(c==0x70) return !((ST^(op<<7))&0x8000); fprintf(stderr,"cond %04X\n",op); exit(3); }
static void alu(int o,u32 b){ u32 t;
  switch(o){ case 1: A-=b; break; case 3: t=A-b; ST&=0x0fff; if(!t) ST|=0x2000; else ST|=(t>>16)&0x8000; return;
    case 4: A+=b; break; case 5: A&=b; break; case 6: A|=b; break; case 7: A^=b; break; } zn(); }
static struct {u16 pc,op; u32 a; u16 f0,f1,f3;} tz[64]; static unsigned ntz;
static void traza(void){ unsigned i; for(i=ntz>40?ntz-40:0;i<ntz;i++) fprintf(stderr,"%04X %04X A=%08X F0=%04X F1=%04X F3=%04X\n",tz[i&63].pc,tz[i&63].op,tz[i&63].a,tz[i&63].f0,tz[i&63].f1,tz[i&63].f3); }
static void step(void){
  static long vp=-2; if(vp==-2) vp=getenv("VP")?(long)strtoul(getenv("VP"),0,16):-1;   /* VP=direccion: poligono y listas al pasar por ahi */
  if(PC==vp){ int q; fprintf(stderr,"PC %04X v",PC); for(q=8;q<16;q++) fprintf(stderr," %d",(short)ram[0][q]); fprintf(stderr," | 75 %d 76 %d 79 %d | r0 %02X r1 %02X ST %04X L",(short)ram[0][0x75],(short)ram[0][0x76],(short)ram[0][0x79],r[0],r[1],ST); for(q=0x90;q<0xB4;q++) fprintf(stderr," %d",(short)ram[0][q]); fprintf(stderr,"\n"); }
  { int q=ntz++&63; tz[q].pc=PC; tz[q].op=prog[PC]; tz[q].a=A; tz[q].f0=ram[0][0xF0]; tz[q].f1=ram[0][0xF1]; tz[q].f3=ram[0][0xF3]; }
  u16 op=prog[PC]; int k=op>>9,p=((op>>6)&4)|(op&3),m=(op>>2)&3,d=(op>>4)&15,s=op&15,o=op>>13; u32 b; u16 *a,v;
  cnt[fase][PC]++; ni++; PC++;
  switch(k){
    case 0: if(!op) return; if(op==0x37){ A=P(); return; } v=rd(s,op); wr(d,v,op); return;
    case 1: wr(d,*pt(p,m),op); return; case 2: v=rd(d,op); *pt(p,m)=v; return;
    case 3: A=(A&0xffff)|((u32)ram[(op>>8)&1][op&255]<<16); return; case 4: v=prog[PC++]; wr(d,v,op); return;
    case 5: a=pt(p,m); v=prog[(*a)++]; wr(d,v,op); return; case 6: v=prog[PC++]; *pt(p,m)=v; return;
    case 7: ram[(op>>8)&1][op&255]=A>>16; return; case 9: wr(d,r[p],op); return; case 10: r[p]=rd(d,op); return;
    case 12: case 13: case 14: case 15: r[(op>>8)&7]=op; return;
    case 0x24: v=prog[PC++]; if(cond(op)){ stk[sp]=PC; sp=(sp+1)%6; PC=v; } return;
    case 0x25: wr(d,prog[A>>16],op); return; case 0x26: v=prog[PC++]; if(cond(op)) PC=v; return;
    case 0x48: if(!cond(op)) return; switch(op&7){ case 2: A=(int32_t)A>>1; break; case 3: A<<=1; break; case 6: A=-A; break; case 7: if((int32_t)A<0) A=-A; break; default: fprintf(stderr,"mod %04X\n",op); exit(3); } zn(); return;
    case 0x1b: A-=P(); zn(); goto mu; case 0x4b: A+=P(); zn(); goto mu; case 0x5b: A=0; ST&=0x0fff;
    mu: X=*pt(op&3,m); Y=*pt(4|((op>>4)&3),(op>>6)&3); return; }
  if(o==1||o>=3) switch(k&15){
    case 0: b=s==7?(u32)P():s==3?A:(u32)rd(s,op)<<16; alu(o,b); return; case 1: alu(o,(u32)*pt(p,m)<<16); return;
    case 3: alu(o,(u32)ram[(op>>8)&1][op&255]<<16); return; case 4: b=prog[PC++]; alu(o,b<<16); return;
    case 5: a=pt(p,m); b=prog[(*a)++]; alu(o,b<<16); return; case 9: alu(o,(u32)r[p]<<16); return; case 12: alu(o,(u32)(op&255)<<16); return; }
  fprintf(stderr,"codigo %04X en %04X\n",op,PC-1); traza(); exit(3); }
static u8 raw[0x200000];
static long lee(const char *n){ FILE *f=fopen(n,"rb"); long k; if(!f){ perror(n); exit(2);} k=fread(raw,1,sizeof raw,f); fclose(f); return k; }
int main(int c,char **v){
  const char *id=0,*od=0,*pf=0,*qf=0; int i,j,n=1,orden=2; FILE *q=0; unsigned long tg=0,td=0; int nv=0;
  while(n<c&&v[n][0]=='-'){ if(v[n][1]=='o') od=v[n+1]; if(v[n][1]=='i') id=v[n+1]; if(v[n][1]=='p') pf=v[n+1]; if(v[n][1]=='q') qf=v[n+1]; if(v[n][1]=='r') orden=atoi(v[n+1]); n+=2; }
  long k=lee(v[n++]); for(i=0;i<k/2;i++) rom[i]=raw[2*i]<<8|raw[2*i+1];
  if(qf) q=fopen(qf,"w");
  for(;n<c;n++){ unsigned long g=0,t0,lim=2500000ul; int img; u16 pp; long pol=0;
    lee(v[n]); for(i=0;i<0x10000;i++) dram[i]=raw[2*i]<<8|raw[2*i+1];
    for(i=0;i<0x400;i++) prog[i]=0; for(;i<0x10000;i++) prog[i]=rom[i];
    A=PMC=0; memset(pmac,0,sizeof pmac); memset(ram,0,sizeof ram); X=Y=ST=XST2=0; sp=have=set=err=0; memset(r,0,8);
    dram[0x7f04]=0; PC=0x400; XST=0x4f48; XST2=2; fase=0;
    { unsigned long lm=5000000; while(PC!=0x42a&&--lm) step(); if(!lm){ printf("%s no arranca PC %04X\n",v[n],PC); continue; } }
    /* pasada previa, sin contar: el volcado puede ser de media imagen y en las casillas de profundidad quedan poligonos viejos */
    { static unsigned long c0[2][0x10000]; memcpy(c0,cnt,sizeof cnt); dram[0x7f04]=orden; dram[0x7f03]=1; dram[0x7f01]=0; ni=0; PC=0x425; have=set=0;
      while(ni<lim&&!(PC==0x42a&&dram[0x7f04]==0&&ni>1000)) step();
      memcpy(cnt,c0,sizeof cnt); }
    for(i=0;i<0x6000;i++) dram[i]=0;
    dram[0x7f04]=orden; dram[0x7f03]=0; dram[0x7f01]=0; ni=0; img=0; pp=0; PC=0x425; have=set=0;
    unsigned long base=0; int obj=0;
    while(ni<lim){ 
      if(PC==0x2789&&!dram[0x7f03]){ g=ni; dram[0x7f03]=1; fase=1; }
      if(PC==0x42a&&dram[0x7f04]==0&&ni>1000){ img=1; break; }
      step();
      if(q&&fase==0&&ram[1][0x13]!=pp){ if(ram[1][0x13]>pp) fprintf(q,"%d %d %04X %lu\n",nv,obj,PC,ni-base); pp=ram[1][0x13]; base=ni; }
    }
    t0=ni; printf("%s geo %lu dib %lu tot %lu polis %d%s\n",v[n],g,t0-g,t0,(ram[1][0x13]-0x6000)/11,img?"":" SIN ACABAR"); tg+=g; td+=t0-g; nv++;
    if(od){ char nm[600]; const char *b=strrchr(v[n],'/'); { const char *b2=strrchr(v[n],'\\'); if(!b||(b2&&b2>b)) b=b2; } b=b?b+1:v[n]; snprintf(nm,600,"%s/%d_%s",od,nv-1,b); FILE *f=fopen(nm,"wb"); if(!f){ perror(nm); exit(4); } for(j=0;j<0x10000;j++){ fputc(dram[j]>>8,f); fputc(dram[j]&255,f);} fclose(f); }
  }
  printf("MEDIA geo %lu dib %lu tot %lu\n",tg/(nv?nv:1),td/(nv?nv:1),(tg+td)/(nv?nv:1));
  if(pf){ FILE *f=fopen(pf,"w"); for(i=0;i<0x10000;i++) if(cnt[0][i]||cnt[1][i]) fprintf(f,"%04X %lu %lu\n",i,cnt[0][i]/nv,cnt[1][i]/nv); fclose(f); }
  if(id){ FILE *f=fopen(id,"wb"); for(i=0;i<0x10000;i++){ fputc(prog[i]>>8,f); fputc(prog[i]&255,f);} for(j=0;j<2;j++) for(i=0;i<256;i++){ fputc(ram[j][i]>>8,f); fputc(ram[j][i]&255,f);} fclose(f); }
  return 0; }
