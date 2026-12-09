# which drawn triangles (ramp down) poke into a cut region (shrunk 1 cm)? = would the cut open a hole where the model is solid
import sys, json, numpy as np
d = np.load(sys.argv[1]); T = d['tris']; N = d['names']
cuts = json.load(open(sys.argv[2]))['cuts']
P = np.concatenate([T, T.mean(1, keepdims=True)], 1)  # 3 vertices + centroid
for k in [1, 2]:   # edge midpoints too
    pass
P = np.concatenate([P, ((T[:, 0] + T[:, 1]) / 2)[:, None], ((T[:, 1] + T[:, 2]) / 2)[:, None], ((T[:, 0] + T[:, 2]) / 2)[:, None]], 1)
for name, hs in cuts.items():
    inside = np.ones(P.shape[:2], bool)
    for a, b in hs:
        a = np.array(a, float); n = np.linalg.norm(a)
        inside &= (P @ a) / n <= b / n - 0.01
    hit = inside.any(1)
    names = {}
    for i in np.nonzero(hit)[0]: names[str(N[i])] = names.get(str(N[i]), 0) + 1
    pts = P[inside]
    print(name, 'triangles inside:', int(hit.sum()), names, ('bbox %s..%s' % (pts.min(0).round(2), pts.max(0).round(2))) if len(pts) else '')
