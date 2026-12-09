"""glTF (.glb) reader with poses (Claude2, SHELLOPEN ADD3, 9 Dec 2026). Fiction: a video game. Data only.
Glb(path): nodes, parents, TRS; sample(clip, t) -> {node: (path, value)}; pose(overrides) world matrices (glTF frame);
mesh_tris(i): node i's triangles in its OWN frame. G = glTF -> game frame (PI about +Y), as the game's tscn 'Model' transform."""
import json, struct, numpy as np
CT = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
G = np.diag([-1.0, 1.0, -1.0, 1.0])
def qmat(q):
    x, y, z, w = q / np.linalg.norm(q)
    return np.array([[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)], [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)], [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]])
def slerp(a, b, t):
    d = float(np.dot(a, b))
    if d < 0: b = -b; d = -d
    if d > 0.9995: r = a + t * (b - a); return r / np.linalg.norm(r)
    th = np.arccos(d); return (np.sin((1 - t) * th) * a + np.sin(t * th) * b) / np.sin(th)
def qaxis(axis, deg):
    a = np.radians(deg) / 2; ax = np.array(axis, float) / np.linalg.norm(axis); return np.r_[ax * np.sin(a), np.cos(a)]
def qmul(a, b):
    x1, y1, z1, w1 = a; x2, y2, z2, w2 = b
    return np.array([w1*x2 + x1*w2 + y1*z2 - z1*y2, w1*y2 - x1*z2 + y1*w2 + z1*x2, w1*z2 + x1*y2 - y1*x2 + z1*w2, w1*w2 - x1*x2 - y1*y2 - z1*z2])
class Glb:
    def __init__(self, path):
        b = open(path, 'rb').read(); assert b[:4] == b'glTF'
        ln = struct.unpack('<I', b[12:16])[0]; self.j = j = json.loads(b[20:20 + ln]); off = 20 + ln
        bl = struct.unpack('<I', b[off:off + 4])[0]; self.BIN = b[off + 8:off + 8 + bl]
        self.n = len(j['nodes']); self.name = [nd.get('name', '') for nd in j['nodes']]; self.idx = {nm: i for i, nm in enumerate(self.name)}
        self.parent = {}
        for i, nd in enumerate(j['nodes']):
            for c in nd.get('children', []): self.parent[c] = i
        self.T0 = [np.array(nd.get('translation', [0, 0, 0]), float) for nd in j['nodes']]
        self.R0 = [np.array(nd.get('rotation', [0, 0, 0, 1]), float) for nd in j['nodes']]
        self.S0 = [np.array(nd.get('scale', [1, 1, 1]), float) for nd in j['nodes']]
        self.clips = {a['name']: a for a in j.get('animations', [])}
    def acc(self, i):
        a = self.j['accessors'][i]; bv = self.j['bufferViews'][a['bufferView']]; dt = np.dtype(CT[a['componentType']]); n = NC[a['type']]
        start = bv.get('byteOffset', 0) + a.get('byteOffset', 0); stride = bv.get('byteStride', 0) or dt.itemsize * n
        raw = np.frombuffer(self.BIN, dtype=np.uint8, count=stride * (a['count'] - 1) + dt.itemsize * n, offset=start)
        arr = np.lib.stride_tricks.as_strided(raw, shape=(a['count'], dt.itemsize * n), strides=(stride, 1)).copy()
        v = arr.view(dt).reshape(a['count'], n)
        if a.get('normalized') and dt != np.float32: v = v.astype(float) / np.iinfo(dt).max
        return v
    def clip_len(self, clip):
        return max(float(self.acc(s['input'])[-1, 0]) for s in self.clips[clip]['samplers'])
    def sample(self, clip, t):
        out = {}; a = self.clips[clip]
        for ch in a['channels']:
            s = a['samplers'][ch['sampler']]; ti = self.acc(s['input'])[:, 0].astype(float); vo = self.acc(s['output']).astype(float)
            if s.get('interpolation', 'LINEAR') == 'CUBICSPLINE': vo = vo[1::3]
            k = int(np.searchsorted(ti, t, 'right')) - 1
            if k < 0: v = vo[0]
            elif k >= len(ti) - 1: v = vo[-1]
            else:
                f = (t - ti[k]) / max(ti[k + 1] - ti[k], 1e-9)
                if s.get('interpolation') == 'STEP': f = 0.0
                v = slerp(vo[k], vo[k + 1], f) if ch['target']['path'] == 'rotation' else vo[k] + f * (vo[k + 1] - vo[k])
            out[ch['target']['node']] = out.get(ch['target']['node'], {}); out[ch['target']['node']][ch['target']['path']] = v
        return out
    def movers(self, clips, extra=()):
        m = set(self.idx[x] for x in extra)
        for c in clips:
            for ch in self.clips[c]['channels']: m.add(ch['target']['node'])
        return m
    def pose(self, overrides=None):
        """overrides: {node: {'translation'|'rotation'|'scale': v}} -> world matrices (glTF frame)"""
        T = list(self.T0); R = list(self.R0); S = list(self.S0)
        for i, d in (overrides or {}).items():
            if 'translation' in d: T[i] = d['translation']
            if 'rotation' in d: R[i] = d['rotation']
            if 'scale' in d: S[i] = d['scale']
        L = []
        for i in range(self.n):
            M = np.eye(4); M[:3, :3] = qmat(R[i]) * S[i]; M[:3, 3] = T[i]; L.append(M)
        W = [None] * self.n
        def w(i):
            if W[i] is None: W[i] = (w(self.parent[i]) @ L[i]) if i in self.parent else L[i]
            return W[i]
        return [w(i) for i in range(self.n)]
    def mesh_tris(self, i):
        nd = self.j['nodes'][i]; out = []
        if 'mesh' not in nd: return np.zeros((0, 3, 3))
        for pr in self.j['meshes'][nd['mesh']]['primitives']:
            if pr.get('mode', 4) != 4: continue
            P = self.acc(pr['attributes']['POSITION']).astype(float)
            I = self.acc(pr['indices']).reshape(-1).astype(np.int64) if 'indices' in pr else np.arange(len(P))
            out.append(P[I.reshape(-1, 3)])
        return np.concatenate(out) if out else np.zeros((0, 3, 3))
def xf(M, T):   # apply 4x4 to (...,3)
    return T @ M[:3, :3].T + M[:3, 3]
