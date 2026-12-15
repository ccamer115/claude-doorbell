import json,sys
sys.path.insert(0,'.')
from sfmodel import summary
C={
'sabre':dict(top=325,static=1.6,induced=1.2,own=75,fade_from=1000,fade_to=4000,alt_static=0.9,boost_x=1.25),
'longsword':dict(top=300,static=1.6,induced=3.2,fade_from=1000,fade_to=4000,alt_static=0.6,boost_x=1.2,stall_drag=0.4),
'banshee':dict(top=365,own=44,static=0.6,induced=3.2,boost_x=1.15),
'seraph':dict(top=300,static=0.6,induced=3.2),
'gigas':dict(top=300,static=0.6,induced=3.2),
'pelican':dict(top=225,own=50,top_x=0.9,static=0.8,induced=0.8,boost_x=1.4),
'vulture':dict(top=150,own=40,static=0.8,induced=0.8),
'falcon':dict(top=162,own=40,static=0.8,induced=0.8,boost_x=1.306),
'hawk':dict(top=180,own=40,static=0.8,induced=0.8,boost_x=1.306),
'lich':dict(top=122,static=0.6,induced=3.2),
}
out={}
for k,p in C.items():
    out[k]={'params':p,'now':summary(p)}
P={'sabre':dict(top=300),'banshee':dict(top=300,induced=0.8),'lich':dict(induced=0.8),'seraph':dict(induced=0.8),'gigas':dict(induced=0.8)}
for k,ch in P.items():
    p=dict(C[k]); p.update(ch); out[k]['prop_params']=p; out[k]['prop']=summary(p)
json.dump(out,open(sys.argv[1],'w'),indent=1)
for k,v in out.items(): print(k,v['now'],v.get('prop'))
