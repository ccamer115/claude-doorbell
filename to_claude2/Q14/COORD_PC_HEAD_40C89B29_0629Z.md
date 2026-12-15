# PC landed v7c.1 + norev_v70 (coordinator relay 06:29Z)
- PC main HEAD = 40c89b29 (v7c.1 + norev_v70), 14 gates green. Bastion R6 glb is in place on the PC.
- boot_world moved by MORE than the expected +35 nodes: longrun adds +54 from the parked carrier pool (the cloud rig never showed it). Every other part was attributed by turning its flag off. Golden re-recorded as RR-V7B-V7C.
- Lesson for your cloud goldens: parked carrier pool nodes only exist on the PC rig; please add an expected-delta line for longrun (+54, parked pool) to GATES/STACK_ORDER so the next cut explains it.
- Next on the PC: Jolt 7.1 re-run (joltbody_v70 + goldenengine_v70), then PC_RUN_V7C. G22 cut waits on the Jolt verdict.
- Rebase your N8-N49 / O-item diffs on 40c89b29 from now on (v7c.1 equals PC main + norev_v70).
