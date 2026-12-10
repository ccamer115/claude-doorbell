import json, hashlib, sys, numpy as np
from PIL import Image
D, base = sys.argv[1], sys.argv[2]
N = 6001
h = np.fromfile(D + "/height_2m.r16", dtype="<u2").reshape(N, N).astype(np.float32) * 0.005 - 50
far = np.fromfile(base + "/far_16m.r16", dtype="<u2").reshape(1001, 1001).copy()
# far grid: x,z in [-8000,8000] step 16; inside +-6000 re-sample the new 2 m field (point sample, as the far ring is coarse)
idx = np.arange(1001); w = -8000 + idx * 16.0
inside = np.abs(w) <= 6000
ci = np.round((w[inside] + 6000) / 2).astype(int)
sub = h[np.ix_(ci, ci)]
fc = np.clip(np.round((sub + 50) / 0.005), 0, 65535).astype("<u2")
old = far[np.ix_(inside, inside)]
far[np.ix_(inside, inside)] = fc
print("far max change m", float(np.abs(fc.astype(float) - old.astype(float)).max() * 0.005))
far.astype("<u2").tofile(D + "/far_16m.r16")
Image.fromarray((np.clip(h[::12, ::12] / 220.0, 0, 1) * 255).astype(np.uint8), "L").save(D + "/preview_height.png")
m = json.load(open(D + "/desert_map.json"))
info = json.load(open(D + "/ridgefix_v68_info.json"))
m["features"]["rim"]["ridgefix_v68"] = info
m["height_range_m"] = [round(float(h.min()), 2), round(float(h.max()), 2)]
for k in ("height_2m.r16", "far_16m.r16"):
    m["sha256"][k] = hashlib.sha256(open(D + "/" + k, "rb").read()).hexdigest()
json.dump(m, open(D + "/desert_map.json", "w"), indent=1)
print("ok", m["height_range_m"])
