import numpy as np, sys
src, dst = sys.argv[1], sys.argv[2]
far = np.fromfile(src, dtype='<u2').reshape(1001,1001).astype(np.float64)
x = -6000.0 + 2.0*np.arange(6001)
g = (x + 8000.0)/16.0
i = np.minimum(np.floor(g).astype(int), 999); u = g - i
# separable bilinear: rows then cols
rows = far[i,:]*(1-u)[:,None] + far[i+1,:]*u[:,None]
out = rows[:, i]*(1-u)[None,:] + rows[:, i+1]*u[None,:]
np.clip(np.rint(out),0,65535).astype('<u2').tofile(dst)
print(out.shape, out.min(), out.max())
