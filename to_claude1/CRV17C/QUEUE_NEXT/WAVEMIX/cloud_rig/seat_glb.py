# Cloud stand-in vehicle glbs that carry the row's seat nodes (placeholder art has none -> drivable false). Usage: seat_glb.py <tree>
import json, struct, sys, os
def glb(nodes):
    pos = struct.pack('<9f', -1,0,-1, 1,0,-1, 0,0,1)
    idx = struct.pack('<3H', 0,1,2) + b'\x00\x00'
    binb = pos + idx
    g = {"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],
         "nodes":[{"name":"ph","mesh":0,"children":list(range(1,len(nodes)+1))}]+[{"name":n,"translation":t} for n,t in nodes],
         "meshes":[{"primitives":[{"attributes":{"POSITION":0},"indices":1}]}],
         "accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[-1,0,-1],"max":[1,0,1]},
                      {"bufferView":1,"componentType":5123,"count":3,"type":"SCALAR"}],
         "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":36},{"buffer":0,"byteOffset":36,"byteLength":6}],
         "buffers":[{"byteLength":len(binb)}]}
    j = json.dumps(g).encode(); j += b' ' * ((4 - len(j) % 4) % 4)
    body = struct.pack('<I4s', len(j), b'JSON') + j + struct.pack('<I4s', len(binb), b'BIN\x00') + binb
    return struct.pack('<4sII', b'glTF', 2, 12 + len(body)) + body
V = "assets/official/Covenant/vehicles/n21_final_2026-11-24/"
rows = {
 V+"wraith_r5/Wraith_R5c.glb": [("SEAT_DRIVER",[0,1.5,-1.5])],
 V+"shadow/RuwaaShadow_R5c.glb": [("SEAT_DRIVER",[0,2.0,-5.0]),("SEAT_GUNNER",[0,3.0,0])] + [("SEAT_TROOP_%s_%d"%(s,i),[x,1.5,-2.0+1.5*i]) for s,x in (("PORT",-2.0),("STARBOARD",2.0)) for i in range(1,5)],
 V+"scarab/type-47b-scarab_R5c.glb": [("ACCESS_TOP_PORT_04",[-3,10,0])],
}
for p,nodes in rows.items():
    f = os.path.join(sys.argv[1], p)
    if os.path.exists(f) and os.path.getsize(f) > 4000:
        print("REAL ART, skipped", p); continue
    open(f,'wb').write(glb(nodes)); print("stand-in", p, len(nodes), "seat nodes")
