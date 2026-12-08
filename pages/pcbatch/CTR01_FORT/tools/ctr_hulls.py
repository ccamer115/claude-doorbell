# CTR-01 collision hulls from Astra's own GLBs (read-only inputs, nothing written into them).
# Static pedestal: convex hull of every static mesh (everything outside TURRET). Head: convex hull of TURRET + BARREL meshes, in the TURRET node's frame.
# Damaged: hull of the whole damaged model, split at the collar (below / above 2.9 m) so the broken top stays tight. Wreck: one hull.
# Output: data/v68/fortturret_hulls.json (points as flat arrays, metres, glTF frame = Godot model frame).
import sys, json, struct, numpy as np, trimesh, hashlib
src = sys.argv[1]; out = sys.argv[2]
def nodes_meshes(path):
    sc = trimesh.load(path)
    g = sc.graph
    rows = []
    for name in g.nodes_geometry:
        T, geom = g[name]
        m = sc.geometry[geom].copy(); m.apply_transform(T)
        # parent chain names
        chain = []
        n = name
        while n != g.base_frame:
            chain.append(n)
            par = [e[0] for e in g.to_edgelist() if e[1] == n]
            if not par: break
            n = par[0]
        rows.append((name, chain, m))
    return sc, rows
def hull(pts):
    h = trimesh.convex.convex_hull(np.asarray(pts))
    return h
def flat(h, ndp=4):
    return [round(float(v), ndp) for v in np.asarray(h.vertices).reshape(-1)]
res = {"job": "CTR01-FORT (Claude2, 8 Dec 2026)", "frame": "glTF/Godot model frame, metres, +Y up, +Z forward (the gun's rest facing), origin = base centre at grade", "inputs": {}}
for f in ["CTR_01_intact.glb", "CTR_01_damaged.glb", "CTR_01_wreck.glb", "CTR_01_far.glb"]:
    res["inputs"][f] = hashlib.sha256(open(src + "/" + f, "rb").read()).hexdigest()
sc, rows = nodes_meshes(src + "/CTR_01_intact.glb")
static = np.vstack([m.vertices for n, ch, m in rows if "TURRET" not in ch])
head = np.vstack([m.vertices for n, ch, m in rows if "TURRET" in ch])
tur = np.array([0, 2.99, 0.72])
hp = hull(static); hh = hull(head - tur)
# two hulls for the pedestal (the collar overhangs the base by up to ~0.1 m: one hull would stand off the lower walls)
smesh0 = trimesh.util.concatenate([m for n, ch, m in rows if "TURRET" not in ch])
def slab(m, y0, y1):
    s = trimesh.intersections.slice_mesh_plane(m, [0, 1, 0], [0, y0, 0], cap=False)
    s = trimesh.intersections.slice_mesh_plane(s, [0, -1, 0], [0, y1, 0], cap=False)
    return s.vertices
SLABS = [(0.0, 0.2), (0.15, 1.87), (1.83, 2.35), (2.3, 3.3)]   # the prisms below replace the first three
ped = [hull(slab(smesh0, a, b)) for a, b in SLABS]
base_h, collar_h = ped[0], ped[-1]
# WALK FIX (cloud FT-WALK, 8 Dec): the mesh-vertex hull of the 0.15-1.87 m body slab carried 3-4 cm bevel slivers at its front chamfers and a
# slanted skin (the wall tapers 1.97 -> 1.85 m); the player capsule locked on them (44 of 630 walks; a plain box in the same place: 0).
# The three walkable slabs are now clean upright prisms: the slab's section at its mid height, simplified to its 8-sided outline
# (shapely simplify 0.05 m: the bevels go), extruded over the slab's height. The collar (above head height) keeps its mesh hull.
from shapely.geometry import MultiPoint as _MP
def prism(m, y0, y1, ysec):
    s = m.section(plane_origin=[0, ysec, 0], plane_normal=[0, 1, 0])
    poly = _MP([tuple(p) for p in s.vertices[:, [0, 2]]]).convex_hull.simplify(0.05)
    pts = [(x, y, z) for (x, z) in list(poly.exterior.coords)[:-1] for y in (y0, y1)]
    return trimesh.convex.convex_hull(np.array(pts)), len(poly.exterior.coords) - 1
PRISMS = [(0.0, 0.2, 0.1), (0.15, 1.87, 1.0), (1.83, 2.35, 2.1)]
clean = [prism(smesh0, a, b, c) for a, b, c in PRISMS]
ped = [h for h, n in clean] + [ped[-1]]
res["prism_sides"] = [n for h, n in clean]
res["intact_pedestal"] = [flat(h) for h in ped]
# standoff gauge: at each height, how far the hull section reaches past the mesh section (max over directions, 72 rays)
from shapely.geometry import MultiPoint, Polygon
from shapely.ops import unary_union
def sec_poly(m, y):
    s = m.section(plane_origin=[0, y, 0], plane_normal=[0, 1, 0])
    return None if s is None else MultiPoint([tuple(p) for p in s.vertices[:, [0, 2]]]).convex_hull
worst = []
for y in np.arange(0.05, 3.25, 0.1):
    ms = sec_poly(smesh0, y)
    hs = [sec_poly(h, y) for h, (a, b) in zip(ped, SLABS) if a <= y <= b]
    hs = [h for h in hs if h is not None]
    if ms is None or not hs: continue
    hu = unary_union(hs)
    worst.append((round(float(y), 2), round(float(hu.hausdorff_distance(ms)), 3)))
res["standoff_m_by_height"] = worst; res["intact_head_in_turret"] = flat(hh)
smesh = trimesh.util.concatenate([m for n, ch, m in rows if "TURRET" not in ch])
res["stats"] = {"intact_pedestal_hull_m3_one": round(float(hp.volume), 3), "intact_pedestal_hulls_m3": [round(float(h.volume),3) for h in ped], "base_hull_bounds": np.round(base_h.bounds,3).tolist(), "collar_hull_bounds": np.round(collar_h.bounds,3).tolist(), "intact_pedestal_bounds": np.round(hp.bounds, 3).tolist(),
                "intact_head_bounds_in_turret": np.round(hh.bounds, 3).tolist(), "intact_static_mesh_bounds": np.round(smesh.bounds, 3).tolist()}
scd, rd = nodes_meshes(src + "/CTR_01_damaged.glb")
dv = np.vstack([m.vertices for n, ch, m in rd])
lo = dv[dv[:, 1] <= 2.9]; hi = dv[dv[:, 1] >= 2.8]
res["damaged"] = [flat(hull(lo))] + ([flat(hull(hi))] if len(hi) > 8 else [])
scw, rw = nodes_meshes(src + "/CTR_01_wreck.glb")
wv = np.vstack([m.vertices for n, ch, m in rw])
res["wreck"] = [flat(hull(wv))]
res["stats"]["damaged_bounds"] = np.round([dv.min(0), dv.max(0)], 3).tolist()
res["stats"]["wreck_bounds"] = np.round([wv.min(0), wv.max(0)], 3).tolist()
res["stats"]["hull_points"] = {"pedestal": [len(h.vertices) for h in ped], "head": len(hh.vertices), "damaged": [len(r)//3 for r in res["damaged"]], "wreck": len(res["wreck"][0])//3}
json.dump(res, open(out, "w"), indent=1)
print(json.dumps(res["stats"], indent=1))
