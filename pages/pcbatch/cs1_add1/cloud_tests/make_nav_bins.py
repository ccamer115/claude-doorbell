# CS1 ADD1 stand-in: synthetic DESNAV1 grids (600 m square, all open, component 1, cost 1, no portal graph) for the REAL nav_desert.gd in the cloud
import json, struct, sys
out = sys.argv[1] if len(sys.argv) > 1 else "."
for name, cell in [('soldier', 2.0), ('ghost', 4.0), ('wraith', 4.0), ('locust', 4.0), ('scarab', 4.0)]:
    half = 300.0; n = int(2 * half / cell); S = 32; ns = (n + S - 1) // S
    hdr = json.dumps({"n": n, "cell": cell, "half": half, "sector_cells": S, "sectors": ns, "nodes": 0, "edges": 0}).encode()
    b = b"DESNAV1\0" + struct.pack('<I', len(hdr)) + hdr + struct.pack('<H', 1) * (n * n) + bytes([1]) * (n * n) + struct.pack('<i', 0)
    open(f'{out}/nav_{name}.bin', 'wb').write(b)
