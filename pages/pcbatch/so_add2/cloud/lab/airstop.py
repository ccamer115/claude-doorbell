import sys,json; sys.path.insert(0,'/home/user/w/shell/add2'); from splitpiece import *; from p7down import *
from scipy.spatial import cKDTree
exec('def samples'+open('/home/user/w/shell/add2/p8notch.py').read().split('def samples')[1].split('if __name__')[0])
T=tris('rampopen'); S,ids=samples(T,np.array([-4,1.5,-13]),np.array([4,9,0.5]),step=0.0002); KD=cKDTree(S)
def airstops(EQ, lines, lim=0.10):
    out=[]
    for L in lines:
        o=np.array(L['from']);dd=np.array(L['dir']);h=np.array(L['hit']); th=np.linalg.norm(h-o)
        t,k=first_hit(o,dd,EQ)
        if th-t<=0.05: continue
        dist=KD.query(o+dd*t)[0]
        if dist>lim: out.append((th-t,dist))
    return out
if __name__=='__main__':
    p7=[r for r in D1['replace'] if r['part']==7][0]['pieces']; G=dict(np.load('/tmp/g7o.npz'))
    for b in (0,4,6,8):
        new=list(p7[:28])
        if b: pcs,air,lost=split_piece(p7[28],G,b,cell=0.2); new+=[x.tolist() for x in pcs]
        else: new.append(p7[28])
        allp,idx=down_shell(new); a=airstops(eqs(allp),plate['down'])
        print('7.28 %s: lines stopped in air (>10 cm from any drawn face) %d, worst early %.2f m' % ('as ADD1' if not b else 'split %d'%b, len(a), max([x[0] for x in a]) if a else 0))
