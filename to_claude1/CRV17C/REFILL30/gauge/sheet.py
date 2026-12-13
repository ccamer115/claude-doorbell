# R1V3 final picture sheet: R1 v3.1 routes + ringshape draft 3 masses + F2 v3/F4 v2 cover + Beetle-size walker paths. Fiction: a video game.
# usage: sheet.py <ring.pkl dir> <routes.json> <pieces.json> <f2 moves.json> <f4 json> <walk json> <out.png> [title]
import pickle, json, math, sys
import numpy as np, matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon, Wedge
from matplotlib.lines import Line2D
d=pickle.load(open(sys.argv[1]+'/ring.pkl','rb')); H=d['H2'][::2,::2]; B=2600.0
R1=json.load(open(sys.argv[2])); pc=json.load(open(sys.argv[3]))['pieces']; mv=json.load(open(sys.argv[4]))['moves']; f4=json.load(open(sys.argv[5]))['props']
W=json.load(open(sys.argv[6]))['walkers']; title=sys.argv[8] if len(sys.argv)>8 else ''
gz,gx=np.gradient(H,4.0); hs=np.clip(0.6+(-gx-gz)*0.25,0,1)
fig,ax=plt.subplots(figsize=(14,14),dpi=100)
ax.imshow(hs,cmap='gray',extent=[-B,B,B,-B],vmin=-0.1,vmax=1.4)
grp={'mass':('#8b1a1a',('split_mass','split_fill','canyon_ridge','canyon_rubble','butte_fin','rock_maze','post','wreck_rubble','shelf','sight_fin')),
     'pinch':('#ff1a1a',('pinch','pinch_xlane')),'heavy':('#ffffff',('heavy_post',)),'callout':('#ff33ff',('callout_tor','callout_pedestal','callout_hull_standin','callout_low_shelf')),
     'texture':('#1abc9c',('texture',)),'fin':('#3498db',('fin','sight_fin_aimed')),'grow':('#e74c3c',('mass_grow',)),'nw':('#f39c12',('sight_clump',))}
role2={r:c for c,rs in grp.values() for r in rs}
for p in pc:
    dx,dy,dz=p['dim']; c,s=math.cos(p['yaw']),math.sin(p['yaw']); x,z=p['x'],p['z']; k=1.0 if p['role'] not in ('fin',) else 1.6
    pts=[(x+kx*c*k+kz*s*k, z-kx*s*k+kz*c*k) for kx,kz in ((dx/2,dz/2),(-dx/2,dz/2),(-dx/2,-dz/2),(dx/2,-dz/2))]
    ax.add_patch(Polygon(pts,closed=True,fc=role2.get(p['role'],'k'),ec='k' if p['role'] in ('heavy_post','pinch') else 'none',lw=0.4))
ax.scatter([m['x'] for m in mv],[m['z'] for m in mv],s=3,c='#c68642',lw=0,zorder=3)
ax.scatter([q['x'] for q in f4],[q['z'] for q in f4],s=4,c='#ffd400',lw=0,zorder=3)
for r in R1['routes']:
    pl=np.array([(p[0],p[1]) for p in r['polyline_xzy']]); veh=r['mode']=='vehicle'
    ax.plot(pl[:,0],pl[:,1],'-',color='#ff9800' if veh else '#7CFC00',lw=1.8 if veh else 0.8,zorder=4,alpha=0.9)
    if veh and 'pinch' in r and 'Heavy' not in r['pinch']['name']:
        ax.text(r['pinch']['x']+15,r['pinch']['z'],r['pinch']['name'],color='#ffe0b2',fontsize=6.5,zorder=6)
for hb in R1.get('heavy_lanes_beetle',[]):
    pl=np.array(hb['pts']); ax.plot(pl[:,0],pl[:,1],':',color='black',lw=2.2,zorder=4)
for g in R1.get('heavy_gates',[]):
    ax.add_patch(plt.Circle((g['x'],g['z']),70,fill=False,color='white',lw=2.2,zorder=6)); ax.text(g['x']+80,g['z']-20,g['name'],color='white',fontsize=9,weight='bold',zorder=6)
for t in R1['b_gate_posts']+[dict(id='T5',**{k:R1['tor_T5_moved'][k] for k in ('x','z')})]:
    ax.plot(t['x'],t['z'],'^',color='w',mec='k',ms=8,zorder=6); ax.text(t['x']+25,t['z']+25,t['id'],color='w',fontsize=7,zorder=6)
# survival Titan Beetle spawn arc (r 475, game angles 355-95) + keep-out r 525
ax.add_patch(Wedge((0,0),525,-5,95,width=50,fc='#ff1744',alpha=0.18,ec='#ff1744',lw=0.8,zorder=2))
for w in W:
    if w['mover']=='beetle_walker' and 'pts' in w:
        pl=np.array(w['pts']); ax.plot(pl[:,0],pl[:,1],'--',color='#ff1744',lw=1.6,zorder=5)
        b=math.radians(w['bearing']); ax.text(1990*math.sin(b),-1990*math.cos(b),'%g' % w['bearing'],color='#ff8a80',fontsize=7,zorder=6)
    elif w['mover']=='beetle_walker':
        b=math.radians(w['bearing']); ax.plot(1990*math.sin(b),-1990*math.cos(b),'x',color='#ff1744',ms=10,mew=2.5,zorder=6)
for r in (300,1000,1400,2000): ax.add_patch(plt.Circle((0,0),r,fill=False,ls=':',color='w',lw=0.7))
for b,l in ((270,'A  Salt Pan (N), open'),(330,'B  neck (NE)'),(45,'C  canyon (SE)'),(105,'D  butte (S)'),(185,'E  wreck field (W)')):
    ax.text(2230*math.cos(math.radians(b)),2230*math.sin(math.radians(b)),l,color='yellow',fontsize=11,ha='center',weight='bold')
leg=[Line2D([],[],color='#ff9800',lw=2,label='R1 v3.2 vehicle lane'),Line2D([],[],color='#7CFC00',lw=1,label='R1 foot path'),
     Line2D([],[],marker='s',ls='',color='#8b1a1a',label='ringshape mass (split masses, ridges, maze, shelf)'),Line2D([],[],marker='s',ls='',color='#ff1a1a',label='pinch posts (40-60 m; A 80 m)'),
     Line2D([],[],marker='o',ls='',mfc='none',mec='white',mew=2,ms=10,label='heavy gate 75-80 m (white posts)'),Line2D([],[],marker='s',ls='',color='#ff33ff',label='callouts (tor, pedestal, hull, low shelf)'),
     Line2D([],[],marker='s',ls='',color='#1abc9c',label='standable texture outcrops'),Line2D([],[],marker='s',ls='',color='#3498db',label='sight fins'),Line2D([],[],marker='s',ls='',color='#e74c3c',label='REFILL 30: masses grown on the 1 km band (B, D, E)'),Line2D([],[],marker='s',ls='',color='#f39c12',label='REFILL 30: NW row as 3 bent clumps'),
     Line2D([],[],marker='o',ls='',color='#c68642',ms=4,label='F2 v33 moved rocks (no-spokes)'),Line2D([],[],marker='o',ls='',color='#ffd400',ms=4,label='F4 v33 cover boulders'),
     Line2D([],[],color='black',ls=':',lw=2,label='heavy lane = Beetle least-cost line (R1 v3.2)'),Line2D([],[],color='#ff1744',ls='--',lw=1.6,label='Beetle-size walker path (scarab grid); x = refused'),Line2D([],[],marker='s',ls='',color='#ff1744',alpha=0.3,ms=10,label='survival Titan Beetle spawn arc + keep-out')]
ax.legend(handles=leg,loc='lower left',fontsize=8,framealpha=0.85)
ax.set_xlim(-2450,2450); ax.set_ylim(2450,-2450); ax.set_title(title,fontsize=10); ax.set_xlabel('x m (east)'); ax.set_ylabel('z m (south); north is up')
plt.tight_layout(); plt.savefig(sys.argv[7],dpi=100)
