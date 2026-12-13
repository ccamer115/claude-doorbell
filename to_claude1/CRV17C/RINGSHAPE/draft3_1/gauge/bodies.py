import json,math,sys
from scipy.spatial import cKDTree
base=[p for p in json.load(open('/root/w/rsw/data/v68/ridgefix/props.json'))['props'] if p.get('nav') and p.get('mesh')]
rs=json.load(open(sys.argv[1]))['pieces']; t=cKDTree([(p['x'],p['z']) for p in rs]); tb=cKDTree([(p['x'],p['z']) for p in base])
best=(0,0,0)
for x in range(-2000,2001,50):
    for z in range(-2000,2001,50):
        n=len(t.query_ball_point((x,z),300))+len(tb.query_ball_point((x,z),300))
        if n>best[0]: best=(n,x,z)
print('BODIES max rock bodies within 300 m of one spot: %d at (%d, %d) (today max 278); ringshape pieces %d' % (best[0],best[1],best[2],len(rs)))
