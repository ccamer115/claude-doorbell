"""Zone split of the shot mesh's triangles (Claude2, 9 Dec 2026): a triangle that crosses the edge of a weapons / cockpit / engine part is cut along
that part's faces (Sutherland-Hodgman, fan triangulation); each piece takes: the specific zone if inside that part, else hull if inside a hull part, else
the nearest part's zone. Used by mkmesh.py."""
import numpy as np
def clip(poly, n, d, keep_inside=True):
    out = []; m = len(poly)
    for k in range(m):
        a = poly[k]; b = poly[(k + 1) % m]
        da = n @ a + d; db = n @ b + d
        if not keep_inside: da, db = -da, -db
        ina, inb = da <= 0, db <= 0
        if ina: out.append(a)
        if ina != inb:
            t = da / (da - db); out.append(a + (b - a) * t)
    return out
def area(poly):
    if len(poly) < 3: return 0.0
    s = np.zeros(3)
    for k in range(1, len(poly) - 1): s += np.cross(poly[k] - poly[0], poly[k + 1] - poly[0])
    return np.linalg.norm(s) / 2
def split_poly(poly, E):
    """poly ∩ part (inside), and the pieces of poly outside the part (convex pieces)"""
    inside = poly; outs = []
    for j in range(len(E)):
        n = E[j, :3]; d = E[j, 3]
        o = clip(inside, n, d, False)
        if area(o) > 1e-7: outs.append(o)
        inside = clip(inside, n, d, True)
        if area(inside) <= 1e-7: return None, [poly]
    return inside, outs
def make(eq, zones, specific):
    """returns zone_at(points) and split(tri) -> list of (tri3x3, part index)"""
    def part_at(P):
        D = np.stack([(P @ e[:, :3].T + e[:, 3]).max(1) for e in eq], 1)
        out = []
        for i in range(len(P)):
            ins = np.nonzero(D[i] <= 0.0)[0]
            sp = [j for j in ins if j in specific]
            if sp: out.append(sp[np.argmin(D[i][sp])])   # the deepest specific part
            elif len(ins): out.append(ins[np.argmin(D[i][ins])])
            else: out.append(int(D[i].argmin()))
        return np.array(out)
    def zone_key(j): return zones[j] if j in specific else ('hull' if zones[j].lower() == 'hull' else zones[j])
    def split(tri):
        S = np.concatenate([tri, (tri + np.roll(tri, -1, 0)) / 2, tri.mean(0, keepdims=True)])
        pa = part_at(S); zk = {zones[j].lower() for j in pa}
        if len(zk) == 1: return [(tri, int(part_at(tri.mean(0, keepdims=True))[0]))]
        pieces = [list(tri)]; done = []
        for j in specific:
            nxt = []
            for poly in pieces:
                ins, outs = split_poly(poly, eq[j])
                if ins is not None and area(ins) > 1e-7: done.append(ins)
                nxt += outs
            pieces = nxt
        done += pieces
        res = []
        for poly in done:
            if area(poly) <= 1e-7: continue
            c = np.mean(poly, 0); j = int(part_at(c[None])[0])
            for k in range(1, len(poly) - 1):
                t = np.array([poly[0], poly[k], poly[k + 1]])
                if area(list(t)) > 1e-8: res.append((t, j))
        return res
    return part_at, split
