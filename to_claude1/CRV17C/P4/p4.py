# P4 rock footprint bake feasibility: numbers from props.json. Fiction: a video game.
import json, math, sys, time
import numpy as np
props = json.load(open(sys.argv[1]))['props']
rocks = [p for p in props if p['nav'] and p['mesh']]
small = [p for p in rocks if max(p['dim']) < 8.0]
dims = np.array([p['dim'] for p in small], dtype=np.float32)   # x, y(height), z
fx, fz, hy = dims[:,0], dims[:,2], dims[:,1]
foot = np.maximum(fx, fz)
print("boulders %d; footprint (longer side) m: min %.1f p10 %.1f median %.1f p90 %.1f max %.1f; height median %.1f p90 %.1f" % (
    len(small), foot.min(), *np.percentile(foot, [10, 50, 90]), foot.max(), np.median(hy), np.percentile(hy, 90)))
print("footprint area m2: median %.1f; total %.0f m2 = %.3f%% of the 12x12 km ground" % (np.median(fx*fz), (fx*fz).sum(), 100*(fx*fz).sum()/144e6))
HALF = 6000.0
for step in (4.0, 2.0, 1.0):
    n = int(2*HALF/step) + 1
    t0 = time.time()
    g = np.zeros((n, n), dtype=np.float32)
    # coverage + a soft shadow skirt (1.5 x the footprint), supersampled 4x4 per texel near each rock
    for p in small:
        r = 0.5*max(p['dim'][0], p['dim'][2]); rs = r*1.5
        i0 = int((p['z']+HALF-rs)/step); i1 = int((p['z']+HALF+rs)/step)+1
        j0 = int((p['x']+HALF-rs)/step); j1 = int((p['x']+HALF+rs)/step)+1
        if i1 < 0 or j1 < 0 or i0 >= n or j0 >= n: continue
        i0, j0 = max(i0, 0), max(j0, 0); i1, j1 = min(i1, n-1), min(j1, n-1)
        zz = (np.arange(i0, i1+1)*step - HALF)[:, None] - p['z']
        xx = (np.arange(j0, j1+1)*step - HALF)[None, :] - p['x']
        d = np.sqrt(zz*zz + xx*xx)
        v = np.clip((rs - d)/(rs - r*0.5 + 1e-3), 0, 1)
        g[i0:i1+1, j0:j1+1] = np.maximum(g[i0:i1+1, j0:j1+1], v)
    dt = time.time() - t0
    lit = int((g > 0.05).sum()); full = int((g > 0.9).sum())
    print("bake %.0f m: %d x %d texels; bake %.1f s (python, 1 core); texels touched %d (%.2f%%), solid %d; per boulder: %.1f texels solid on average" % (
        step, n, n, dt, lit, 100*lit/n/n, full, full/len(small)))
    print("   memory: as the spare splat1.b channel %s; as its own R8 texture %.1f MB (+33%% with mipmaps), BC4 %.1f MB" % (
        "0 MB extra (same 3001x3001 texture)" if step == 4.0 else "n/a (splat is 4 m)", n*n/1e6, n*n/2e6))
    if step == 4.0:
        np.save("/tmp/p4/bake4.npy", g)
    if step == 2.0:
        np.save("/tmp/p4/bake2.npy", g)
# screen model: 1920x1080, vertical fov 75 deg (Godot default camera fov 75 is vertical), pixel = fov/1080 rad
pix = math.radians(75.0)/1080
for h, who in ((1.7, "on foot"), (3.0, "in a vehicle"), (150.0, "flying 150 m"), (400.0, "flying 400 m")):
    for dist in (300.0, 600.0, 900.0, 1500.0):
        rng = math.hypot(dist, h); graze = math.atan2(h, dist)
        across = rng*pix; along = across/max(math.sin(graze), 1e-6)
        print("view %-13s ground at %4.0f m: one pixel covers %.2f m across x %.1f m along the ground; a 4 m boulder is %.1f px wide; footprint along %.2f px" % (
            who, dist, across, along, 4.0/across, 4.0/along))
