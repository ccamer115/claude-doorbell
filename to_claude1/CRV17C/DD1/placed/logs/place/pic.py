# REFILL 27 picture: pieces_v70 on the final ring (R1 v3.2 + ringshape 3.1 + F2/F4 v32). Fiction: a video game.
import json, sys, numpy as np, matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
from scipy import ndimage as ndi
HP, PIECES, ROUTES, RS, F4, OUT = sys.argv[1:7]
n=6001; step=2.0; half=6000.0
raw=np.memmap(HP,dtype='<u2',mode='r',shape=(n,n))
R=2450; c0=int(half/step); k=int(R/step)
H=raw[c0-k:c0+k+1,c0-k:c0+k+1].astype(np.float32)*0.005-50.0
def shade(h, st):
    gz,gx=np.gradient(h,st); s=(-gx*0.7-gz*0.7)/np.sqrt(1+gx*gx+gz*gz); return s
P=json.load(open(PIECES)); RD=json.load(open(ROUTES)); rs=json.load(open(RS))['pieces']; f4=json.load(open(F4))['props']
col={'hull':'#d62728','maze':'#9467bd','plates':'#8c564b','shelf':'#17becf','terrace':'#ff7f0e','ravine':'#1f77b4'}
def site_col(s): return col[s.split('_')[0]]
fig=plt.figure(figsize=(20,13),dpi=100)
ax=fig.add_axes([0.01,0.03,0.6,0.92])
Hs=H[::2,::2]; ax.imshow(shade(Hs,4.0),cmap='gray',extent=[-R,R,R,-R],vmin=-0.3,vmax=0.9)
for r in RD['routes']:
    xy=np.array([(p[0],p[1]) for p in r['polyline_xzy']])
    if r['mode']=='foot': ax.plot(xy[:,0],xy[:,1],color='#2ca02c',lw=0.8,ls='--',alpha=0.8)
    else: ax.plot(xy[:,0],xy[:,1],color='#ffd700',lw=1.4,alpha=0.85)
ax.scatter([p['x'] for p in rs],[p['z'] for p in rs],s=3,c='#3a3a3a',alpha=0.7,lw=0)
ax.scatter([p['x'] for p in f4],[p['z'] for p in f4],s=2,c='#606060',alpha=0.6,lw=0)
for g in RD.get('heavy_gates',[]):
    ax.plot(g['x'],g['z'],'kD',ms=7); ax.text(g['x']+40,g['z'],g['name'],fontsize=8,color='k',weight='bold')
for p in P['patches']:
    hx=p['cols']-1; hz=p['rows']-1; kind=p['id'].split('_')[1]
    ax.add_patch(Rectangle((p['x']-hx,p['z']-hz),2*hx,2*hz,fill=False,ec=col[kind],lw=2))
sites={}
for o in P['objects']: sites.setdefault(o['site'],[]).append(o)
patch_sites={p['id'].replace('pieces_','') for p in P['patches']}
for s,os_ in sites.items():
    xs=[o['x'] for o in os_]; zs=[o['z'] for o in os_]
    ax.scatter(xs,zs,s=6,c=site_col(s) if s.split('_')[0] in col else 'k',lw=0)
    if s in patch_sites: continue
    ax.text(np.mean(xs)+35,np.mean(zs)-30,s,fontsize=9,color=site_col(s) if s.split('_')[0] in col else 'k',weight='bold',bbox=dict(fc='white',alpha=0.6,lw=0,pad=1))
for p in P['patches']:
    ax.text(p['x']+35,p['z']+45,p['id'].replace('pieces_',''),fontsize=9,color=col[p['id'].split('_')[1]],weight='bold',bbox=dict(fc='white',alpha=0.6,lw=0,pad=1))
t=np.linspace(0,2*np.pi,400)
for rr in (1000,2000): ax.plot(rr*np.cos(t),rr*np.sin(t),color='w',lw=0.5,alpha=0.5)
ax.plot(0,0,'w*',ms=12); ax.text(30,-30,'Anvil',color='w',fontsize=9)
ax.set_xlim(-2300,2300); ax.set_ylim(2300,-2300); ax.set_xticks([]); ax.set_yticks([])
ax.set_title('pieces_v70 on the final ring: R1 v3.2 lanes (yellow), foot paths (green dashes), ringshape 3.1 + F4 rocks (grey), heavy gates (black). North up. Fiction: a video game.',fontsize=10)
# zooms on the 6 patches (stamped heights, 1 m contours of the patch's own change)
base=None
for i,p in enumerate(P['patches']):
    a=fig.add_axes([0.62+(i%2)*0.19,0.66-(i//2)*0.31,0.18,0.29])
    W=110; cx=int((p['x']+half)/step); cz=int((p['z']+half)/step); w=int(W/step)
    h=raw[cz-w:cz+w+1,cx-w:cx+w+1].astype(np.float32)*0.005-50.0
    a.imshow(shade(h,2.0),cmap='gray',extent=[p['x']-W,p['x']+W,p['z']+W,p['z']-W],vmin=-0.4,vmax=1.0)
    dh=np.array(p['dh']).reshape(p['rows'],p['cols']); hx=p['cols']-1; hz=p['rows']-1
    X,Z=np.meshgrid(np.arange(p['cols'])*2+p['x']-hx,np.arange(p['rows'])*2+p['z']-hz)
    a.contour(X,Z,dh,levels=[-2.0,-1.0,-0.25,0.25,1.0,2.0],colors=[col['ravine']]*3+[col['terrace']]*3,linewidths=0.8)
    for o in P['objects']:
        if abs(o['x']-p['x'])<W and abs(o['z']-p['z'])<W: a.plot(o['x'],o['z'],'o',ms=3,color='k')
    a.set_xlim(p['x']-W,p['x']+W); a.set_ylim(p['z']+W,p['z']-W); a.set_xticks([]); a.set_yticks([])
    a.set_title(p['id'].replace('pieces_','')+' (%d, %d), 220 m box'%(p['x'],p['z']),fontsize=9)
fig.text(0.62,0.02,'Zooms: stamped ground (pieces ON), contours of the patch\'s own change: orange = raised\n(terrace 2.75 m, tank ramp + foot ramps), blue = dug (ravine 2.5 m, 4 m floor, climb-outs every 24 m). Black dots = piece rocks.\nGG1 ALL PASS, Y1 ALL PASS, AA1 nav 0 new failures, Beetle 12/16.',fontsize=9)
plt.savefig(OUT,dpi=100)
