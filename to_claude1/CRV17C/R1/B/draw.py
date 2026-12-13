import sys,json,numpy as np,matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
H=np.load('/tmp/r1b_H.npy'); X0,X1,Z0,Z1=-200,3400,-2400,1300
gz,gx=np.gradient(H,4.0); s=np.arctan(np.hypot(gx,gz)); az,alt=np.radians(315),np.radians(40)
hs=np.sin(alt)*np.cos(s)+np.cos(alt)*np.sin(s)*np.cos(az-np.arctan2(-gx,gz))
d=json.load(open(sys.argv[1])); fig,ax=plt.subplots(figsize=(13,13))
ax.imshow(hs,cmap='gray',extent=(X0,X1,Z1,Z0),vmin=0.2,vmax=1.0)
cs=ax.contour(np.linspace(X0,X1,H.shape[1]),np.linspace(Z0,Z1,H.shape[0]),H,levels=range(-20,260,10),colors='k',linewidths=0.25,alpha=0.5)
ax.clabel(cs,fontsize=5,fmt='%d')
col={'B1-risky':'#d62728','B1-safe':'#2ca02c','B1-foot':'#ff7f0e','B2-risky':'#9467bd','B2-safe':'#1f77b4','B2-foot':'#e377c2'}
for r in d['routes']:
    p=np.array(r['polyline']); c=col.get(r['id'],'b')
    ax.plot(p[:,0],p[:,2],color=c,lw=3 if r['class']=='vehicle' else 1.5,ls='-' if r['class']=='vehicle' else '--',label='%s %s %s: %.0f m, x%.2f straight'%(r['id'],r['class'],r['risk'],r['length_m'],r['ratio']))
    for m in r['landmarks']:
        ax.plot(m['x'],m['z'],'o',color=c,ms=5,mec='k'); ax.text(m['x']+18,m['z']+6,m['name'],fontsize=6.5,bbox=dict(fc='w',alpha=0.7,lw=0,pad=0.6))
    pq=r['pinch']
    if 'x' in pq: ax.plot(pq['x'],pq['z'],'X',color=c,ms=13,mec='k'); ax.text(pq['x']+20,pq['z']-20,'PINCH: '+pq['name'],fontsize=7.5,weight='bold',color='k',bbox=dict(fc='yellow',alpha=0.8,lw=0,pad=0.8))
for f in d.get('planned_features',[]):
    p=np.array(f['poly']); ax.fill(p[:,0],p[:,1],color='#8c564b',alpha=0.55,lw=0.8,ec='k'); ax.text(p[:,0].mean(),p[:,1].mean(),f['name'],fontsize=6,color='w',ha='center',weight='bold')
t=np.linspace(0,2*np.pi,400)
for R in (300,1000,2000): ax.plot(R*np.cos(t),R*np.sin(t),'c-',lw=0.7)
for n,(x,z,p) in {'Outpost Kilo pad':(1760,-1760,150),'Glass Flats pad':(2800,-320,150),'Anvil pad':(0,0,300)}.items(): ax.plot(x+p*np.cos(t),z+p*np.sin(t),'y-',lw=2); ax.text(x-70,z,n,color='#806000',fontsize=9,weight='bold')
ax.set_xlim(X0,X1); ax.set_ylim(Z1,Z0); ax.grid(alpha=0.25); ax.legend(loc='lower left',fontsize=8.5,framealpha=0.85)
ax.set_xlabel('x east (m)'); ax.set_ylabel('z south (m), north up')
ax.set_title(sys.argv[2] if len(sys.argv)>2 else 'pocket B'); plt.tight_layout(); plt.savefig(sys.argv[3] if len(sys.argv)>3 else sys.argv[1].replace('.json','.png'),dpi=int(sys.argv[4]) if len(sys.argv)>4 else 70)
