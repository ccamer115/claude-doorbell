# COBRAFIX v7.4: what the rail round hit on the PC, and the fix (Claude1, 10 Dec 2026)

Fiction: a video game. Supersedes v7.3 (same patch file name, a superset of it).

## The answer: the next parked vehicle (the Grizzly), not the Cobra's own hull
With survival off, the Cobra parks in the motor-pool row at (6, 47, 150). Its neighbours are the Grizzly at (24, 47, 150), 18 m to the +x side, and the Chopper at (-12, 47, 150).
v7.2's target search only checked that the seat camera could see the sand (world layer 1). On the PC it picked 540 m at +105°.
A ray from bore height on the shell's own mask (1|4|8|32) at +105° meets **V58_grizzly (layer 4) 11.8 m out, 14.8 m from the Cobra's centre** (cloud_results/line_neighbours.txt). That matches the PC's "landed 17 m out, flight 0.01 s".
The same check gives +75° and +90° = Grizzly, -90° = Chopper, -120° = Shadow at 38 m, and +120° = clear (the cloud's pick, which landed 459 m out).
**Not a game bug.** The shell ray leaves out its own body, and the AI gunner's capsule is disabled while seated (crew_v58._board). This was a parked neighbour in the line of fire.

## v7.4 changes to the patcher
- **RAIL line:** a heading is taken only if the round's own line is clear as well. That means 3 rays on the shell mask (bore height, then 1.5 m either side) from the hull to the target, none hitting more than 15 m short. Rejected headings print `COBRA rail heading ... blocked ... by <collider>`.
- **RAIL report:** when the round lands short, the probe re-casts the round's first 40 m and prints `COBRA rail report: ... first hit <collider> (parent, layer) <m> from the muzzle`.
- Everything else is as v7.3: the `var ba` anchor, driver boarding, closed-loop aim, NOBACK, rail target.

## Order on the PC
BADGER_R10, then COBRAFIX v5, then `python tools\patch_cobrafix_v6.py <src>`, then `python tools\patch_cobrafix_v7.py <src> --check` (want "check OK (board, aim, noback, railtarget, railreport)"), then the same without --check.
Rows run with REACH_SURVIVAL_V67=off.

## Cloud (fold2 + v6 + v7.4, survival off; the rail fired with CL.fire, because a headless click doesn't fire)
- **Pick:** 440 m at +120°, the same as before, because nothing blocks that line.
- **Aim:** 460 m for 440, -0.001 rad off the line.
- **RAIL:** PASS, landed 459 m out in 0.50 s.
- **Patched file:** `godot --check-only` exits 0.
