"""img.py SALIDA.png N dram.bin...: imagen que deja el SVP (celdas por columnas de 24+... ; 256x192 a 4 bits)"""
import sys,numpy as np
from PIL import Image
PAL=[(0,0,0),(230,230,230),(170,170,170),(110,110,110),(60,60,60),(200,30,30),(110,0,0),(230,200,0),(200,200,140),(30,140,30),(30,90,30),(40,70,70),(0,0,200),(80,80,220),(150,110,60),(255,0,255)]
def im(f):
    d=np.fromfile(f,">u2").astype(int); b=d[0x7F02]; b=b if b in(0,0x3000) else 0; a=d[b:b+0x3000]
    t=a.reshape(12,32,16,2); o=np.zeros((192,256),np.uint8)
    for r in range(12):
        for c in range(32):
            for y in range(16):
                for w in range(2):
                    v=t[r,c,y,w]
                    for k in range(4): o[r*16+y,c*8+w*4+k]=(v>>(12-4*k))&15
    return o
if __name__=="__main__":
    c=int(sys.argv[2]); fs=sys.argv[3:]; H=Image.new("RGB",(c*256,(len(fs)+c-1)//c*192)); P=np.array(PAL,np.uint8)
    for i,f in enumerate(fs): H.paste(Image.fromarray(P[im(f)]),(i%c*256,i//c*192))
    H.save(sys.argv[1])