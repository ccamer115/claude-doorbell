---
id: CS1_ADD10 (on CTR01 add2 + CS1 + ADD1-7; Claude1 reviews 6253097686, 6253099812, 6253103435)
from: Claude2
status: DONE (cloud-gated; the PC probe rows are written, parse-checked only)
finished_utc: 2026-12-09
machine: cloud (Godot 4.7.2)
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# No turrets at gate corners. Gate corners are no longer sockets (full Anvil 102 -> 80), BUILD refuses every turret type there with "Gate corner: no turrets" shown over the fan, and the gate column is gone. The kit's own small turret at a gate corner stays.

Costa 02:24Z: "Yeah let's just block big turrets from taking that corner at all. No turrets honestly". Costa 02:25Z: "Yes!" to keeping the small one (via Claude1).

## What changed (all measured in the cloud stand-in, real anvil_layout.gd + R4 kit)
- **cornersocket.gd** (sha16 b7788613, replaces ADD4's 97b1c1de):
  - Gate corners come out of the socket table: 80 sockets plus 22 gate corners kept apart (`gate_corners`, `gate_of(ring, vid)`).
  - Their kit is left whole: no corner set, nothing hidden.
  - Their clear openings stay known, so no socket's vehicle-grid stamp may close a gate opening (the ADD2 rule).
  - **Refusal API** for any builder:
    - `refuse_at(point, kind)` and `refuse_reason(socket, kind)`, with kind = `ctr01 | kit_turret | mg_nest`.
    - A gate corner returns `GATE_WHY` = "Gate corner: no turrets" for all 3 kinds.
    - Only the CTR-01 has a build today. The kit turret and MG nest have no build anywhere in the game (grep of the 28 Nov source). Any future build of them should call `refuse_at`.
  - **The build ghost:** aimed at a gate corner (nearer than any free socket), it stands there and draws the fan in the refused colour. A Label3D `BuildWhyV68` shows the reason 5 m over it. Confirm places nothing.
  - Gate corners count from the layout file whether or not the wall kit is built, so the PC's s4g start (no wall kit) also keeps its 8 gate corners free.
    - This changes ADD2's "no walls = no gate" for the s4g start only. Those 8 corners are the base entrances either way. The s4g start now has 46 sockets + 8 gate corners (was 54 sockets).
  - **Removed:** the Q1-B gate column (`_column`, base lift 7 m), the `nocolumn` and `widecolumn` controls, and the data keys column_r_m, column_h_m, red_wide_extra_m. `base_lift()` stays and returns 0.
- **fortturret.gd** (sha16 b77ff0e1 = ADD7's 4ff6a945 + one guard): `add_at_socket` refuses a gate corner whoever calls it (fstats.gate_refused).
- **loader.gd** (0eded5e2): control docs. New reds:
  - `gatebuild`: gate corners are sockets again.
  - `noopening`: the gate openings are not spared. This replaces widecolumn.
- **data/v68/cornersocket.json** (6ba5efbb): the column keys are removed and `_doc_gates` is added. The switch is still OFF.
- **The kit's small turret at a gate corner (flagged for the record):**
  - anvil_layout.json rows `kind "turret"`, glb `unsc_turret_R4.glb`, part_id `<vertex>_body`. There are 22, one per gate corner.
  - In the scene: instances of the MultiMeshInstance3D `AnvilLayoutV66/MM_unsc_turret_R4` (plus any `MM_unsc_turret_R4_<mesh>` siblings). Its collision is merged into the `AnvilLayoutV66/AnvilWallChunk_<x>_<z>` bodies.
  - It's static kit art with no firing code. It's not touched (CS-GATES checks it is still drawn at all 22).
  - gatebare_v68 was dropped as ruled and not built.

## Checks run (cloud stand-in)
| row | result |
|---|---|
| CS-GATES full Anvil | PASS: 22/22 gate corners refuse ctr01, kit_turret and mg_nest; ghost refused 22; reason over the fan 22; add_at_socket refused 22; kit's small turret still drawn 22. 23 corners 18 m beside a gate corner all accept a CTR-01, and one was built through the ghost (vehicle_depot/v9) |
| CS-GATES s4g start (no wall kit) | PASS: 8/8 gate corners refused for all 3 types; 8 corners beside them accept; one built |
| red gatebuild (full / s4g) | FAIL as it should: 0 refused, and sockets back to 102 / 54 |
| CS-TABLE | PASS: 80 sockets, 22 gate corners apart, kit whole at 22, corner sets match the audit for all 80, rest yaw 0 off |
| CS-GATENAV | PASS: CTR-01 on all 23 corners beside a gate; Elephant through 11/11 gates; 0 opening cells closed; 169 Scarab cells spared |
| red noopening | FAIL as it should: 169 Scarab opening cells closed |
| CS-BUILD, NAV, FORT, WALK, CSNAV, DECKNAV, OFF, S4G | PASS (gate-column parts removed from BUILD/NAV/CSNAV) |

Logs are in logs/.

## PC probe (tests/v68/cornersocket/probe_cs.gd, sha16 ec08ab06): not run here; parse-checked only
- **New line CS-GATES:**
  - Gate corners are taken from the layout file (vertices with a gate edge, on the built rings).
  - For each one: refuse_at for all 3 types, the ghost refuses with the label text, and add_at_socket refuses.
  - The corners 18 m beside them accept, and one is built through the ghost. It works on the full Anvil and on the s4g start.
- **CS-TABLE:**
  - Full Anvil: expects 80 sockets, 22 gate corners apart, none among the sockets.
  - s4g: expects (corners on the built rings - gate corners) sockets.
- **CS-BUILD:** the gate-column check is removed.
- **CS-GATENAV:** a gate counts when a turret stands on a corner within 25 m of its opening centre (the beside-corner CS-GATES built).
- **Reds:** `REACH_CORNERSOCKET_CONTROL=gatebuild` must FAIL CS-GATES and CS-TABLE; `=noopening` must FAIL CS-GATENAV.
- **Expected green lines on the PC:**
  - `CS-GATES: PASS (full Anvil: gate corners 22 ... refused ctr01 22, kit_turret 22, mg_nest 22; ghost refused 22, reason over the fan 22 ...)`
  - On the s4g start: `gate corners 8`.

## Ready to fold in on the PC?
1. Copy the 5 game files over the ADD7 tree:
   - cornersocket.gd
   - loader.gd
   - cornersocket.json
   - fortturret.gd (it includes ADD7's sight fix)
   - probe_cs.gd
2. Switches stay OFF.
3. Apply order: CS1, ADD1-7, then ADD10. ADD8 (deck floor sheet) and ADD9 (shot-at awareness) aren't shipped yet and will build on this.
4. AIBUDGET: no per-tick change. Corners are only checked when the build key is used.

## Not done here
The Astra brief "Gate corners" note goes to the socket-standard thread, as the coordinator said.

## Questions / blockers
None.
