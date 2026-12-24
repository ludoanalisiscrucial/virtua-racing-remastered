"""des.py PROG.bin INI FIN [pc.txt [col]]: desensamblado del SSP1601 con nombres claros y veces"""
import struct,sys
R="- X Y A ST STK PC P PM0 PM1 PM2 XST PM4 e13 PMC AL".split()
def des(W,a):
    op=W[a]; k=op>>9; b=(op>>8)&1; i=op&3; m=(op>>2)&3; d=(op>>4)&15; s=op&15; o=op>>13
    q=("a" if not b else "b"); rr=(f"{q}[{m}]" if i==3 else f"(r{i+4*b}{['','++','-%','+%'][m]})")
    im=W[a+1]; C=lambda: {0:"",5:("Z" if b else "NZ"),7:("N" if b else "P")}.get((op>>4)&15,"?")
    if op==0: return 1,"nop"
    if op==0x65: return 1,"ret"
    if k==0: return 1,f"{R[d]} = {R[s]}"
    if k==1: return 1,f"{R[d]} = {rr}"
    if k==2: return 1,f"{rr} = {R[d]}"
    if k==3: return 1,f"A = {q}{op&255:02X}"
    if k==4: return 2,f"{R[d]} = #{im:04X}"
    if k==5: return 1,f"{R[d]} = prog[{rr}++]"
    if k==6: return 2,f"{rr} = #{im:04X}"
    if k==7: return 1,f"{q}{op&255:02X} = A"
    if k==9: return 1,f"{R[d]} = r{i+4*b}"
    if k==10: return 1,f"r{i+4*b} = {R[d]}"
    if 12<=k<=15: return 1,f"r{(op>>8)&7} = #{op&255:02X}"
    if k==0x24: return 2,f"call{C()} {im:04X}"
    if k==0x26: return 2,f"bra{C()} {im:04X}"
    if k==0x25: return 1,f"{R[d]} = prog[A]"
    if k==0x48: return 1,{2:"shr",3:"shl",6:"neg",7:"abs"}.get(op&7,"mod?")+(" si "+C() if C() else "")
    if k in(0x1b,0x4b,0x5b): 
        j=(op>>4)&3; n=(op>>6)&3; M=["","++","-%","+%"]
        return 1,{0x1b:"A-=P",0x4b:"A+=P",0x5b:"A=0"}[k]+f"; X=(r{i}{M[m]}) Y=(r{j+4}{M[n]})"
    if o in(1,3,4,5,6,7):
        O={1:"A -= ",3:"cmp ",4:"A += ",5:"A &= ",6:"A |= ",7:"A ^= "}[o]; z=k&15
        return {0:(1,O+R[s]),1:(1,O+rr),3:(1,O+f"{q}{op&255:02X}"),4:(2,O+f"#{im:04X}"),5:(1,O+f"prog[{rr}++]"),9:(1,O+f"r{i+4*b}"),12:(1,O+f"#{op&255:02X}")}.get(z,(1,f"?{op:04X}"))
    return 1,f"?{op:04X}"
if __name__=="__main__":
    d=open(sys.argv[1],"rb").read(); W=struct.unpack(">%dH"%(len(d)//2),d); a,f=(int(x,16) for x in sys.argv[2:4]); c={}
    if len(sys.argv)>4: c={int(l.split()[0],16):int(l.split()[int(sys.argv[5]) if len(sys.argv)>5 else 2]) for l in open(sys.argv[4])}
    L=[]
    while a<=f: n,t=des(W,a); L.append("%04X %-26s%s"%(a,t,("x%d"%c[a] if a in c else ""))); a+=n
    h=(len(L)+2)//3
    for i in range(h): print("".join(x.ljust(42) for x in (L[i::h])).rstrip())