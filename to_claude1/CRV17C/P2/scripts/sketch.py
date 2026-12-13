import pickle,json,math,numpy as np
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
d=pickle.load(open('/tmp/p2/ring.pkl','rb')); o2=json.load(open('/tmp/p2/ring_part2.json'))
H2=d['H2']; B=2600
fig,ax=plt.subplots(figsize=(9,9),dpi=110)
ls=matplotlib.colors.LightSource(315,40); rgb=ls.shade(H2[::2,::2],cmap=plt.cm.YlOrBr_r,vert_exag=3,blend_mode='soft')
ax.imshow(rgb,extent=(-B,B,B,-B))
for c in d['lanes']['wraith']['corridors']:
    p=c['path']; ax.plot(-B+p[:,1]*4,-B+p[:,0]*4,color='#2266cc',lw=1,alpha=.7)
for b,ux,uz,ts in d['froutes']: ax.plot(ts*ux,ts*uz,color='#cc2222',lw=1.4,ls='--')
R=np.array([(p['x'],p['z']) for p in d['rocks']]); ax.scatter(R[:,0],R[:,1],s=.4,c='k',alpha=.5)
for l in o2['landmarks']['list']:
    if l['r_from_anvil']<=2300: ax.plot(l['x'],l['z'],marker='^',color='#7a1fa2',ms=7)
for r in (300,2000): ax.add_patch(plt.Circle((0,0),r,fill=False,color='w',lw=1.5))
ax.set_xlim(-2300,2300); ax.set_ylim(2300,-2300)
ax.set_title('P2: the 2 km ring around Firebase Anvil today (Rim v4 heights, ridgefix props)\nblack = boulders, red dashed = planned foot routes, blue = least-cost tank paths, purple = landmarks; north up',fontsize=9)
ax.set_xlabel('x east (m)'); ax.set_ylabel('z south (m), north is up')
plt.tight_layout(); plt.savefig('/mnt/project-files/CRV17C/P2/P2_ring_today.png')
