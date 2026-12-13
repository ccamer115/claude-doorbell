# REFILL 30 fold: A3's clumped draft 3.1 pieces (condition 4) - the old NW straight sight wall + this thread's new pieces from gen7 (a4):
# mass_grow (condition 1), sight_clump (condition 2), sight_fin_aimed (condition 5). Texture pieces that overlap a new piece are dropped,
# then the body budget (<= 400 rock bodies within 300 m, today's rocks included) thins texture nearest the hot spot.
import json,math,sys,numpy as np
from scipy.spatial import cKDTree
C=json.load(open(sys.argv[1]))['pieces']; N=json.load(open(sys.argv[2]))['pieces']; OUT=sys.argv[3]; BASEP=sys.argv[4]
new=[p for p in N if p['role'] in ('mass_grow','sight_clump','sight_fin_aimed')]
keep=[p for p in C if p['role']!='sight_fin']
for p in keep: p.pop('clump30',None)
def rad(p): return 0.5*math.hypot(p['dim'][0],p['dim'][2])
T=cKDTree([(p['x'],p['z']) for p in new]); drop=set()
for i,p in enumerate(keep):
    for j in T.query_ball_point((p['x'],p['z']),60):
        q=new[j]
        if math.hypot(p['x']-q['x'],p['z']-q['z'])<0.6*(rad(p)+rad(q)):
            if p['role'] in ('texture','fin'): drop.add(i)
            break
# pocket A spacing (AA1 point 1): new A clumps >= 80 m edge to edge from other A groups; drop A fins/texture that break it
def inA(x,z): return 225<=(math.degrees(math.atan2(z,x))+360)%360<315
for q in new:
    if q['role']!='sight_clump': continue
    for i,p in enumerate(keep):
        if inA(p['x'],p['z']) and math.hypot(p['x']-q['x'],p['z']-q['z'])-rad(p)-rad(q)<80 and p['role'] in ('fin','texture'): drop.add(i)
od=len(drop); P=[p for i,p in enumerate(keep) if i not in drop]+new
BASE=[q for q in json.load(open(BASEP))['props'] if q.get('nav') and q.get('mesh')]
TB=cKDTree([(q['x'],q['z']) for q in BASE]); grid=[(x,z) for x in range(-2100,2101,50) for z in range(-2100,2101,50)]
bc=np.array([len(TB.query_ball_point(g,300)) for g in grid]); thin=0
for it in range(60):
    T2=cKDTree([(q['x'],q['z']) for q in P]); cnt=bc+np.array([len(v) for v in T2.query_ball_point(grid,300)]); k=int(np.argmax(cnt))
    if cnt[k]<=400: break
    g=grid[k]; idx=[i for i in T2.query_ball_point(g,300) if P[i]['role'] in ('texture','fin') and P[i].get('dy',0)==0]
    idx.sort(key=lambda i:(P[i]['role']!='texture',-math.hypot(P[i]['x']-g[0],P[i]['z']-g[1]))); d=set(idx[:int(cnt[k]-400)])
    if not d: break
    thin+=len(d); P=[q for i,q in enumerate(P) if i not in d]
T2=cKDTree([(q['x'],q['z']) for q in P]); cnt=bc+np.array([len(v) for v in T2.query_ball_point(grid,300)])
for i,q in enumerate(P): q['id']='RS%04d'%i
from collections import Counter
print('FOLD clumped %d - NW wall %d - overlap/A-spacing drops %d + new %d - budget thin %d = %d pieces; body max %d (today %d)'%(len(C),len(C)-len(keep),od,len(new),thin,len(P),cnt.max(),bc.max()))
print(dict(Counter(p['role'] for p in P)))
with open(OUT,'w') as f:
    f.write('{"_comment": "ringshape_v70 DRAFT 3.1.1 pieces (REFILL 30, 13 Dec): draft 3.1 on R1 v3.2 with the A3 clumped texture (condition 4), masses grown on the 1 km band in B/D/E (condition 1), the NW sight wall as 3 bent clumps (condition 2) and 3 sight fins in E (condition 5). dim = drawn size after rv; y is set live from the ground by fps/v70/ringshape/ringshape.gd. Fiction: a video game.",\n "pieces": [\n')
    f.write(',\n'.join('  '+json.dumps(p,separators=(',',':')) for p in P)); f.write('\n ]\n}\n')
