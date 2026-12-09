import sys,time,pickle; sys.path.insert(0,'/home/user/w/shell/add2'); from merge import *
cell=float(sys.argv[1]); bud=int(sys.argv[2]); part=int(sys.argv[3]) if len(sys.argv)>3 else 22
G=dict(np.load('/tmp/g%d.npz'%part)); P=np.array(COL['parts'][part],float)
t=time.time(); groups,c=build(P,G,cell=cell,budget=bud,log=lambda s:None)
pcs,air,lost=fine_pieces(P,G,groups,c)
print('cell %.2f budget %d: pieces %d air %.2f m3 lost %d verts mean %.0f max %d (%.0fs)'%(cell,bud,len(pcs),air,lost,np.mean([len(p) for p in pcs]),max(len(p) for p in pcs),time.time()-t))
pickle.dump((groups,c,pcs),open('/tmp/p%d_%s_%d.pkl'%(part,cell,bud),'wb'))
