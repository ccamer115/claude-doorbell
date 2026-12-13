import pickle, json, math, sys
import numpy as np, matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon
d=pickle.load(open(sys.argv[1]+'/ring.pkl','rb')); H2=d['H2']; B=2600.0
pc=json.load(open(sys.argv[2]))['pieces']; tors=json.load(open(sys.argv[3]))['tors']
H=H2[::2,::2]; gz,gx=np.gradient(H,4.0); hs=np.clip(0.6+(-gx-gz)*0.25,0,1)
fig,ax=plt.subplots(figsize=(11,11),dpi=110)
ax.imshow(hs,cmap='gray',extent=[-B,B,B,-B],vmin=0,vmax=1.2)
col={'inner_mass':'#c0392b','outer_mass':'#e67e22','spur':'#d35400','shelf':'#f1c40f','central_mass':'#8e44ad','central_mass_top':'#8e44ad','field':'#16a085','fin':'#2980b9','canyon_wall':'#6c3483','sight_wall':'#000000','west_mass':'#7f0000','callout':'#ff00ff'}
for p in pc:
    dx,dy,dz=p['dim']; c,s=math.cos(p['yaw']),math.sin(p['yaw']); x,z=p['x'],p['z']
    pts=[(x+kx*c+kz*s, z-kx*s+kz*c) for kx,kz in ((dx/2,dz/2),(-dx/2,dz/2),(-dx/2,-dz/2),(dx/2,-dz/2))]
    ax.add_patch(Polygon(pts,closed=True,fc=col.get(p['role'],'k'),ec='none'))
for c_ in d['lanes']['wraith']['corridors']:
    pth=c_['path']; ax.plot(-B+4*pth[:,1],-B+4*pth[:,0],'-',color='#00e5ff',lw=1.2)
for t in tors: ax.plot(t['x'],t['z'],'^',color='w',mec='k',ms=9); ax.text(t['x']+30,t['z'],t['id'],color='w',fontsize=8)
for r in (300,1000,1400,2000): ax.add_patch(plt.Circle((0,0),r,fill=False,ls=':',color='w',lw=0.8))
for b,l in ((270,'A  open vehicle (N)'),(345,'B  neck (NE)'),(55,'C  canyon (SE)'),(110,'D  central mass (S)'),(185,'E  wrecks (W)')):
    ax.text(2150*math.cos(math.radians(b)),2150*math.sin(math.radians(b)),l,color='yellow',fontsize=10,ha='center',weight='bold')
ax.set_xlim(-2400,2400); ax.set_ylim(2400,-2400); ax.set_title('ringshape_v70 draft (CRV17C RINGSHAPE, 13 Dec): %d pieces. North up. Cyan = least-cost tank paths from the 16 ring-edge bearings.\nred inner ring ~1 km, orange outer ring ~1.4 km, spurs, yellow A shelf, purple D mass + C canyon, teal outcrop fields, blue sight fins, black sight wall, magenta callouts, white = tors'%len(pc),fontsize=8)
from matplotlib.lines import Line2D
plt.tight_layout(); plt.savefig(sys.argv[4],dpi=110)
