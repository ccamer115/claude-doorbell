# Cloud stand-in vehicle glbs for the I4 film (rig only, never shipped): boxes at the real sizes with the row's nodes. Usage: box_glb.py <tree>
import json, struct, sys, os
def glb(W, H, L, children):
    pos = struct.pack('<24f', -W,0,-L, W,0,-L, W,0,L, -W,0,L, -W,H,-L, W,H,-L, W,H,L, -W,H,L)
    idx = struct.pack('<36H', 0,1,2,0,2,3, 4,6,5,4,7,6, 0,4,5,0,5,1, 1,5,6,1,6,2, 2,6,7,2,7,3, 3,7,4,3,4,0)
    binb = pos + idx
    nodes = [{"name":"ph","mesh":0,"children":[]}]
    def add(parent, spec):
        name, t, kids = spec
        nodes.append({"name":name,"translation":t}); me = len(nodes) - 1
        nodes[parent].setdefault("children", []).append(me)
        for k in kids: add(me, k)
    for c in children: add(0, c)
    g = {"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":nodes,
         "materials":[{"pbrMetallicRoughness":{"baseColorFactor":[0.35,0.22,0.45,1],"metallicFactor":0.2,"roughnessFactor":0.6}}],
         "meshes":[{"primitives":[{"attributes":{"POSITION":0},"indices":1,"material":0}]}],
         "accessors":[{"bufferView":0,"componentType":5126,"count":8,"type":"VEC3","min":[-W,0,-L],"max":[W,H,L]},
                      {"bufferView":1,"componentType":5123,"count":36,"type":"SCALAR"}],
         "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":96},{"buffer":0,"byteOffset":96,"byteLength":72}],
         "buffers":[{"byteLength":len(binb)}]}
    j = json.dumps(g).encode(); j += b' ' * ((4 - len(j) % 4) % 4)
    body = struct.pack('<I4s', len(j), b'JSON') + j + struct.pack('<I4s', len(binb), b'BIN\x00') + binb
    return struct.pack('<4sII', b'glTF', 2, 12 + len(body)) + body
V = "assets/official/Covenant/vehicles/n21_final_2026-11-24/"
rows = {
 V+"wraith_r5/Wraith_R5c.glb": (4.6, 2.6, 4.4, [("SEAT_DRIVER",[0,1.5,-1.5],[]), ("TURRET",[0,2.6,0],[("BARREL",[0,0.4,0],[("MUZZLE",[0,0,3.0],[])])])]),
 V+"shadow/RuwaaShadow_R5c.glb": (3.2, 3.0, 9.0, [("SEAT_DRIVER",[0,2.0,-5.0],[]),("SEAT_GUNNER",[0,3.0,0],[])] + [("SEAT_TROOP_%s_%d"%(s,i),[x,1.5,-2.0+1.5*i],[]) for s,x in (("PORT",-2.0),("STARBOARD",2.0)) for i in range(1,5)]),
}
for p,(W,H,L,ch) in rows.items():
    f = os.path.join(sys.argv[1], p)
    if os.path.exists(f) and os.path.getsize(f) > 4000:
        print("REAL ART, skipped", p); continue
    open(f,'wb').write(glb(W,H,L,ch)); print("box stand-in", p)
