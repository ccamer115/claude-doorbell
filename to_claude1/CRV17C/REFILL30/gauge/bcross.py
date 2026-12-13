# Beetle-line crossings by source: 16 AA1 straight survival Beetle lines (compass k*22.5, r 475 -> 160 m) vs every nav prop footprint
import json,math,sys
props=json.load(open(sys.argv[1]))['props']; nrs=int(sys.argv[2])   # last nrs props are the ringshape pieces (place.py appends them)
rf={(p['mesh'],round(p['x'],1),round(p['z'],1)) for p in json.load(open('/root/w/s1/data/v68/ridgefix/props.json'))['props']}
M=float(sys.argv[3]) if len(sys.argv)>3 else 1.0
def src(i,p):
    if i>=len(props)-nrs: return 'RINGSHAPE'
    if p.get('kind')=='cover_clump_v70': return 'F4'
    return 'today' if (p['mesh'],round(p['x'],1),round(p['z'],1)) in rf else 'F2_moved'
def hit(p,k):
    ux,uz=math.sin(math.radians(22.5*k)),-math.cos(math.radians(22.5*k))
    c,s=math.cos(p['yaw']),math.sin(p['yaw']); hx,hz=p['dim'][0]/2+M,p['dim'][2]/2+M
    for t in [160+i*1.0 for i in range(316)]:
        X,Z=ux*t-p['x'],uz*t-p['z']; u=X*c-Z*s; v=X*s+Z*c
        if abs(u)<=hx and abs(v)<=hz: return True
    return False
rows=[]
for i,p in enumerate(props):
    if not p.get('nav') or p['dim'][1]<0.5: continue
    r=math.hypot(p['x'],p['z'])
    if not (120<r<520): continue
    for k in range(16):
        if hit(p,k): rows.append((k,src(i,p),p['mesh'],round(p['x'],1),round(p['z'],1),round(p['dim'][1],2)))
from collections import Counter
print('BEETLE LINE CROSSINGS (margin %.1f m): %d pieces;'%(M,len(rows)),dict(Counter(r[1] for r in rows)),' lines hit',len({r[0] for r in rows}))
for r in sorted(rows): print('  bearing %5.1f  %-9s %-28s (%7.1f, %7.1f) h %.2f'%(22.5*r[0],r[1],r[2],r[3],r[4],r[5]))
