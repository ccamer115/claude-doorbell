# REBASE TASK 4: golden boot_world moves with J-42 rockpal ON (main fec5a422) -- DECLARED INTENDED
finished_utc: 13:51Z 14 Dec (date -u), machine: cloud

## Diagnosis (measured)
Tree: main fec5a422 (3b73c817 + MAIN_3b73c817_to_fec5a422.diff, gz sha 1994545d) + cloud rock stand-ins + J-42 diff. Rock glbs re-imported so rocks draw (first cloud run had no rock meshes and showed ON == OFF, so that run proved nothing).
tests/golden/g_boot_world.gd, three runs:
- main without J-42 (base): MultiMeshInstance3D 1585, nodes_total 21497
- J-42, REACH_ROCKPAL_V70=off: byte-identical to base (cmp OK) -> red/off path is clean
- J-42, rockpal ON: MultiMeshInstance3D 1551 (-34), nodes_total 21463 (-34). NOTHING else moves: meshes, surfaces, static_bodies, buried_static_bodies, collision_shapes, soldiers, vehicles/aircraft/veh58 parked positions (mm) all identical.

## Why
rockpal swaps 974 v66 + 1,263 rim rocks to another mesh kind (mostly table -> sail). rockcell c512 builds one MultiMeshInstance3D per (512 m cell, kind). After swaps some cells no longer hold a kind at all, so 34 (cell, kind) MMIs disappear -- that is the draw saving J-42 was built for (worst view 121 -> 101 draws). Bodies and parked vehicles don't move: one body per rock either way, and the 0.5 m nav/footprint guard keeps tops near parked spots unchanged (vehicle mm positions identical).

## Verdict
Intended. Re-record golden boot_world with rockpal ON (expected delta only classes.MultiMeshInstance3D and nodes_total, -34 each on the cloud tree; PC count may differ in size because PC loads the real rock glbs, but should stay MMI/nodes only). If the PC delta shows any other field (vehicles y, bodies), that is NOT explained here -> ring back.
Evidence JSONs: bw2_base.json, bw2_off.json, bw2_on.json beside this file.
