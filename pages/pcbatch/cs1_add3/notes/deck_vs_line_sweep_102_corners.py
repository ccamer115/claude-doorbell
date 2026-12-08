import json,math,itertools
V=json.load(open('/root/stub2/data/v66/desert/anvil_layout.json'))['vertices']
socks={(round(v['x'],2),round(v['z'],2)):v for v in V}
def cen(p): return math.floor(p/2)*2+1
def segdist(ax,az,bx,bz):
    dx,dz=bx-ax,bz-az; L=dx*dx+dz*dz
    t=max(0,min(1,-(ax*dx+az*dz)/L)) if L>0 else 0
    return math.hypot(ax+t*dx,az+t*dz)
cands=[3.15,3.0,2.9,2.75,2.6,2.4,2.2,2.0]
def evaluate(x,z,Rc):
    R=Rc/math.cos(math.pi/16)
    closed=lambda px,pz: math.hypot(cen(px)-x,cen(pz)-z)<=R
    deck=sum(not closed(x+3.2*math.cos(2*math.pi*k/8),z+3.2*math.sin(2*math.pi*k/8)) for k in range(8))
    cells=[(cx,cz) for cx in range(int(cen(x-7)),int(cen(x+7))+1,2) for cz in range(int(cen(z-7)),int(cen(z+7))+1,2) if not closed(cx,cz) and math.hypot(cx-x,cz-z)<7]
    m=9
    for (a,b) in itertools.combinations(cells,2):
        d=segdist(a[0]-x,a[1]-z,b[0]-x,b[1]-z)
        if d>=m: continue
        L=math.hypot(b[0]-a[0],b[1]-a[1]); n=int(L/0.1)+1; ok=True
        for i in range(n+1):
            if closed(a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n): ok=False;break
        if ok: m=d
    return deck,m
both=0;res={}
for (x,z),v in socks.items():
    ev={Rc:evaluate(x,z,Rc) for Rc in cands}
    good=[Rc for Rc in cands if ev[Rc][0]==8 and ev[Rc][1]>=2.6]
    res[(x,z)]=(good[0] if good else None, ev)
    both+= bool(good)
print("sockets where some radius gives 8/8 deck AND no line inside 2.6:",both,"/",len(socks))
f=[ (v['ring'],v['id'],res[k][0]) for k,v in socks.items() if v['ring']=='firebase_command' and v['id'] in ('v0','v16')]
print(f)
# best compromise when none: max deck with line>=2.6
for k,(g,ev) in res.items():
    if g is None:
        bestd=max(ev[Rc][0] for Rc in cands if ev[Rc][1]>=2.6) if any(ev[Rc][1]>=2.6 for Rc in cands) else None
        res[k]=(None,ev,bestd)
import collections
print(collections.Counter(r[2] if r[0] is None else 8 for r in res.values()))
