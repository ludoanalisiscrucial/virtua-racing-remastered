import subprocess,sys,os,glob,random,concurrent.futures as cf
d=os.path.dirname(os.path.abspath(__file__)); V=os.path.dirname(d); random.seed(7); o=d+"/azar"; os.makedirs(o,exist_ok=True); fs=[]
base=sorted(glob.glob(os.environ.get("VR_VOL",d+"/vol")+"/[bme2l]/*.bin"))
for i in range(240):
    b=bytearray(open(base[i%len(base)],"rb").read())
    for k in range(random.choice((1,3,8))):               # camara, matrices y coches ($30EC00-$30FDFF)
        a=0xEC00+2*random.randrange(0x900); v=random.choice((0x7FFF,0x8000,random.randrange(65536))); b[a:a+2]=v.to_bytes(2,"big")
    f=o+"/z%03d.bin"%i; open(f,"wb").write(b); fs.append(f)
def uno(x):
    r=subprocess.run([d+"/vrsim.exe",x[0],x[1]],capture_output=True,text=True); return r.returncode or ("SIN" in r.stdout)
with cf.ThreadPoolExecutor(10) as ex:
    A=list(ex.map(uno,[(sys.argv[1],f) for f in fs])); B=list(ex.map(uno,[(sys.argv[2],f) for f in fs]))
print("fallan: antes",sum(map(bool,A)),"ahora",sum(map(bool,B)),"solo ahora",[os.path.basename(f) for f,a,b in zip(fs,A,B) if b and not a])