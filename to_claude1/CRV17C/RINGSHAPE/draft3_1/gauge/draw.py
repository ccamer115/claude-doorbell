import pickle, json, math, sys
import numpy as np, matplotlib, os
matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon
d=pickle.load(open(sys.argv[1]+'/ring.pkl','rb')); H2=d['H2']; B=2600.0
pc=json.load(open(sys.argv[2]))['pieces']; tors=json.load(open(sys.argv[3]))['tors']
H=H2[::2,::2]; gz,gx=np.gradient(H,4.0); hs=np.clip(0.6+(-gx-gz)*0.25,0,1)
TITLE=os.environ.get('RS_TITLE','ringshape_v70 draft (CRV17C RINGSHAPE, 13 Dec): %d pieces. North up. Cyan = least-cost tank paths from the 16 ring-edge bearings.')
fig,ax=plt.subplots(figsize=(11,11),dpi=110)
ax.imshow(hs,cmap='gray',extent=[-B,B,B,-B],vmin=0,vmax=1.2)
col={'texture':'#16a085','split_mass':'#c0392b','split_fill':'#e67e22','canyon_ridge':'#6c3483','canyon_rubble':'#9b59b6','butte_fin':'#8e44ad','rock_maze':'#5d3a9b','post':'#7f0000','wreck_rubble':'#a04000','pinch':'#ff0000','callout_pedestal':'#ff00ff','callout_tor':'#ff00ff','callout_hull_standin':'#ff66cc','sight_fin':'#000000','inner_mass':'#c0392b','outer_mass':'#e67e22','spur':'#d35400','shelf':'#f1c40f','central_mass':'#8e44ad','central_mass_top':'#8e44ad','field':'#16a085','fin':'#2980b9','canyon_wall':'#6c3483','sight_wall':'#000000','west_mass':'#7f0000','callout':'#ff00ff','heavy_post':'#ffffff','pinch_xlane':'#ff4444','callout_low_shelf':'#ffd54f','beetle_screen':'#000000'}
for p in pc:
    dx,dy,dz=p['dim']; c,s=math.cos(p['yaw']),math.sin(p['yaw']); x,z=p['x'],p['z']
    pts=[(x+kx*c+kz*s, z-kx*s+kz*c) for kx,kz in ((dx/2,dz/2),(-dx/2,dz/2),(-dx/2,-dz/2),(dx/2,-dz/2))]
    ax.add_patch(Polygon(pts,closed=True,fc=col.get(p['role'],'k'),ec='none'))
for c_ in d['lanes']['wraith']['corridors']:
    pth=c_['path']; ax.plot(-B+4*pth[:,1],-B+4*pth[:,0],'-',color='#00e5ff',lw=1.2)
if len(sys.argv)>5:
    R1=json.load(open(sys.argv[5]))
    for r in R1['routes']:
        pl=np.array([(p[0],p[1]) for p in r['polyline_xzy']]); ax.plot(pl[:,0],pl[:,1],'-',color='#ff9800' if r['mode']=='vehicle' else '#7CFC00',lw=1.6 if r['mode']=='vehicle' else 0.8)
    tors=[dict(id=t['id'],x=t['x'],z=t['z']) for t in R1['b_gate_posts']]+[dict(id='T5',x=R1['tor_T5_moved']['x'],z=R1['tor_T5_moved']['z'])]+[t for t in tors if t['id'] not in ('T1','T3','T5')]
    for g in R1.get('heavy_gates',[]):
        ax.add_patch(plt.Circle((g['x'],g['z']),60,fill=False,color='white',lw=2)); ax.text(g['x']+70,g['z'],g['name'],color='white',fontsize=8,weight='bold')
    for r in R1['routes']:
        if r['mode']=='vehicle' and 'pinch' in r: ax.text(r['pinch']['x'],r['pinch']['z'],r['pinch']['name'],color='#ffcc80',fontsize=6)
WK=os.environ.get('RS_WALK')
if WK:
    for w in json.load(open(WK))['walkers']:
        if w['mover']=='beetle_walker' and 'pts' in w:
            pl=np.array(w['pts']); ax.plot(pl[:,0],pl[:,1],'--',color='#ff1744',lw=1.4)
            ax.text(pl[0,0],pl[0,1],'%g' % w['bearing'],color='#ff1744',fontsize=7)
        elif w['mover']=='beetle_walker':
            b=math.radians(w['bearing']); ax.plot(1750*math.sin(b),-1750*math.cos(b),'x',color='#ff1744',ms=9,mew=2)
for t in tors: ax.plot(t['x'],t['z'],'^',color='w',mec='k',ms=9); ax.text(t['x']+30,t['z'],t['id'],color='w',fontsize=8)
for r in (300,1000,1400,2000): ax.add_patch(plt.Circle((0,0),r,fill=False,ls=':',color='w',lw=0.8))
for b,l in ((270,'A  Salt Pan, open (N)'),(325,'B  neck (NE)'),(40,'B2/C  canyon (SE)'),(100,'D  butte (S)'),(185,'E  wreck field (W)')):
    ax.text(2150*math.cos(math.radians(b)),2150*math.sin(math.radians(b)),l,color='yellow',fontsize=10,ha='center',weight='bold')
ax.set_xlim(-2400,2400); ax.set_ylim(2400,-2400); ax.set_title(TITLE%len(pc),fontsize=8)
from matplotlib.lines import Line2D
plt.tight_layout(); plt.savefig(sys.argv[4],dpi=110)
