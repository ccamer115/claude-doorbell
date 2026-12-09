# glTF (.glb) -> world triangles in the GAME frame (glTF rotated PI about +Y: x -> -x, z -> -z), with animation clips posed at their last key.
# usage: python -I glbtris.py <glb> <out.npz> [clip,clip,...]   Fiction: a video game. Reads data only.
import sys, json, struct
import numpy as np
p, out = sys.argv[1], sys.argv[2]
clips = sys.argv[3].split(',') if len(sys.argv) > 3 else []
b = open(p, 'rb').read()
ln = struct.unpack('<I', b[12:16])[0]
j = json.loads(b[20:20 + ln])
off = 20 + ln
bl = struct.unpack('<I', b[off:off + 4])[0]
BIN = b[off + 8:off + 8 + bl]
CT = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
def acc(i):
    a = j['accessors'][i]; bv = j['bufferViews'][a['bufferView']]
    dt = np.dtype(CT[a['componentType']]); n = NC[a['type']]
    start = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    stride = bv.get('byteStride', 0) or dt.itemsize * n
    raw = np.frombuffer(BIN, dtype=np.uint8, count=stride * (a['count'] - 1) + dt.itemsize * n, offset=start)
    arr = np.lib.stride_tricks.as_strided(raw, shape=(a['count'], dt.itemsize * n), strides=(stride, 1)).copy()
    return arr.view(dt).reshape(a['count'], n)
def qmat(q):
    x, y, z, w = q
    return np.array([[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)], [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)], [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]])
T = {}; R = {}; S = {}
for i, n in enumerate(j['nodes']):
    T[i] = np.array(n.get('translation', [0, 0, 0]), float); R[i] = np.array(n.get('rotation', [0, 0, 0, 1]), float); S[i] = np.array(n.get('scale', [1, 1, 1]), float)
posed = []
for an in j.get('animations', []):
    if an.get('name') not in clips:
        continue
    for ch in an['channels']:
        s = an['samplers'][ch['sampler']]; tgt = ch['target']; nd = tgt['node']; v = acc(s['output'])[-1]
        if tgt['path'] == 'translation': T[nd] = v.astype(float)
        elif tgt['path'] == 'rotation': R[nd] = v.astype(float)
        elif tgt['path'] == 'scale': S[nd] = v.astype(float)
        posed.append((an['name'], j['nodes'][nd].get('name'), tgt['path']))
def local(i):
    M = np.eye(4); M[:3, :3] = qmat(R[i]) * S[i]; M[:3, 3] = T[i]; return M
parent = {}
for i, n in enumerate(j['nodes']):
    for c in n.get('children', []): parent[c] = i
def world(i):
    M = local(i)
    while i in parent:
        i = parent[i]; M = local(i) @ M
    return M
G = np.diag([-1.0, 1.0, -1.0, 1.0])   # glTF -> game frame
tris = []; names = []
for i, n in enumerate(j['nodes']):
    if 'mesh' not in n: continue
    M = G @ world(i)
    for pr in j['meshes'][n['mesh']]['primitives']:
        if pr.get('mode', 4) != 4: continue
        P = acc(pr['attributes']['POSITION']).astype(float)
        P = (np.c_[P, np.ones(len(P))] @ M.T)[:, :3]
        I = acc(pr['indices']).reshape(-1).astype(np.int64) if 'indices' in pr else np.arange(len(P))
        t = P[I.reshape(-1, 3)]
        tris.append(t); names += [n.get('name')] * len(t)
tris = np.concatenate(tris)
np.savez(out, tris=tris, names=np.array(names))
print('triangles', len(tris), 'posed', sorted(set(posed))[:12], 'bounds', tris.reshape(-1, 3).min(0).round(2), tris.reshape(-1, 3).max(0).round(2))
