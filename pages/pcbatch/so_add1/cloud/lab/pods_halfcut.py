import json, numpy as np, sys
sys.path.insert(0,'/home/user/w/shell/pods')
from trycut import *
def region_ok(part, hs):
    a = np.load('/home/user/w/shell/pods/air%d.npz' % part); air = a['air']; inh = a['inh']; lo = a['lo']; V = float(a['V'])
    g = np.stack(np.meshgrid(*[lo[i] + V * (np.arange(air.shape[i]) + 0.5) for i in range(3)], indexing='ij'), -1).reshape(-1, 3)
    m = np.ones(len(g), bool)
    for a_, b_ in hs:
        a_ = np.array(a_, float); n = np.linalg.norm(a_); m &= (g @ a_) / n <= b_ / n
    m = m.reshape(air.shape)
    return int((m & inh & ~air).sum()), float((m & inh).sum() * V**3)
