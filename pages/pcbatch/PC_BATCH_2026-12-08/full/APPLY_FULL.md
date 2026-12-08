# APPLY EDGECAPS_V68 FULL: the whole job as one fold (laptop master V68 fold, or a PC tree)

Claude2, 8 Dec 2026. Fiction: a video game. Two switches, both default OFF:
- `edgecaps_v68`: data/v68/edgecaps/edgecaps.json `"flags"`, env `REACH_EDGECAPS_V68=on|off` wins. Covers #95, Anvil, the Trebuchet E2 and the Elephant.
- `unstickdepth_v68`: data/v61/veh.json `"flags"`, env `REACH_UNSTICKDEPTH_V68`. Unstick ignores touches of 5 mm or less.
Off = the game builds exactly as today. No model, .glb or collision file is touched. Every added shape is walk-only (layer 512), except
unstick.gd, which changes no collision.

## The final files (this folder = PC_BATCH_2026-12-08\full\; sha256 of every file: SHA256.txt)
| file | sha256 (first 8) | from | replaces |
|---|---|---|---|
| tree/data/v68/edgecaps/edgecaps.json | 6f4917ab | #95 (first package) | (keep yours if the switch is already set) |
| tree/data/v68/edgecaps/pelsite95.json | 744225e1 | 95e | 95d's 07ad3eaa (95b/95c before it) |
| tree/data/v68/edgecaps/anvil_v68.json | 104e1fc3 | ANVIL_c | ANVIL / ANVIL_b's |
| tree/data/v68/edgecaps/vulture_v68.json | 28a4a2c7 | e2c | e2's a402e79a, e2b's 4dce377d |
| tree/data/v68/edgecaps/vehicles_v68.json | cfd203d5 | ELEPHANT | new |
| tree/fps/v68/edgecaps/edgecaps.gd | a16110be (CRLF) | ELEPHANT | E2's 7382a40e and every earlier one (each step only added lines) |
| tree/fps/v61/veh/unstick.gd | 9d6da3a2 (CRLF) | 95d | V61's (diff: patches/fps__v61__veh__unstick.gd.diff, 21 added lines) |
| tree/tests/v68/edgecaps/probe_loader95.gd | ac2b50c0 (CRLF) | **this package** | #95's (check B now wants 95e's 13 caps) |
| tree/tests/v68/edgecaps/probe_anvil68.gd | 2e1eac57 (CRLF) | ANVIL_c | |
| tree/tests/v68/edgecaps/probe_e2_68.gd, e2_bare_game.gd, e2_fakecraft.gd | be40ef36, 9e358b7c, d10306a6 | e2c, e2, e2 | e2/e2b's probe |
| tree/tests/v68/edgecaps/ptick.gd, ptbody.gd | 1ca06d19, 0356f03c | e2 | |
| tree/tests/v68/edgecaps/probe_eleph_68.gd, eleph_standin.gd, eleph_lockposes.json | 4738b11c, b1669c7d, 24073ef7 | ELEPHANT | |
| tree/tests/v68/unstick/fbwalk.gd | 29f433fc (CRLF) | 95e (08f) | 08d/08e's |
| tree/tests/v68/unstick/rescue_r7.gd | a0acf574 (CRLF) | 95d | |
The #95 package's lab scripts (edge_dump, edge_sweep, edge_world, site95, trace95, walk95) are cloud tools. They are not needed in the tree; no row uses them.

## The 4 hooks (tools/, each refuses if its anchor is not found exactly once; each keeps the file's line endings)
| file | hook | tool | from |
|---|---|---|---|
| fps/v66/desert/pelsite.gd | 1 line after `_add_ramp95(REAR95_RAMP, "Rear95Ramp")`: `edgecaps.gd.apply(self, "pelsite95")` | `python -I tools\apply_edgecaps95.py <tree>` (idempotent; copies nothing from this folder; no remove: delete the one tagged line) | #95 |
| fps/v66/desert/anvil_layout.gd | 5 lines tagged `# EDGECAPS_V68 anvil` | `python -I tools\patch_anvil_edgecaps68.py <tree> --check / --apply / --remove` | ANVIL |
| fps/v66/craftw1/aboard.gd | 2 lines tagged `# EDGECAPS_V68 e2` (walk_fix, walk_caps) | `python -I tools\patch_aboard_edgecaps68.py <tree> --check / --apply / --remove` | E2 |
| fps/v58/vehicle_v58.gd | 1 line after toewedge_v66's build line: `edgecaps.gd.vehicle_caps(self)` | `python -I tools\hook_vehicle_v58.py <tree>\fps\v58\vehicle_v58.gd --check / --apply / --remove` | ELEPHANT |
The diffs are in patches/ (pelsite_hook_95, anvil_layout_edgecaps68, aboard_hook_e2, vehicle_v58_hook_eleph).
Cloud: all 4 applied in sequence to the laptop master's copies (LF and CRLF): apply twice changes nothing, --check passes.
--remove gives back byte-identical files (pelsite.gd has no remove).

## Fold steps
**A. A tree with none of EDGECAPS_V68 yet:**
1. Copy tree/ into the tree. If data/v68/edgecaps/edgecaps.json is already there, keep it: it holds the switch state.
2. Run the 4 hook tools (`--apply`).
3. Check the inputs the caps are matched to. A changed one makes the loader refuse those caps (a warning names the file), so send it for a rebuild:
   - data/v68/pelsite_rear95_ramp.json c0a79f1d... and data/v66/desert/pelsite_walk56.json 36ec29cb... (#95 stamp);
   - data/v66/desert/anvil_layout.json a4dabf79... (Anvil);
   - assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json 69eb44ca... (E2);
   - the Elephant collision glb M313_Elephant_R5d_COLLISION.glb (box-matched; row 36h's REFUSE/CAPS lines show it).
4. `bat\00_preflight_full.bat`, then the rows (ROWS_FULL.md).
5. Switch ON when the rows say so (ROWS_FULL.md "Switch ON").

**B. A tree that has some of the site packages folded:** copy tree/ over (the files above replace their earlier versions), run each hook
tool with `--check` and `--apply` only where it says absent, then steps 3-5.
Older cap files you kept must stay OUTSIDE data/v68/edgecaps/ (the loader reads that folder).

## FOLD_LOG lines (suggested)
- `edgecaps_v68 ON (EDGECAPS_V68 FULL): walk-only caps (layer 512) made by fps/v68/edgecaps/edgecaps.gd from data/v68/edgecaps/{pelsite95,anvil_v68,vulture_v68,vehicles_v68}.json through 4 hook lines (pelsite.gd, anvil_layout.gd, aboard.gd, vehicle_v58.gd); models untouched; each cap file matched to the data/collision it was built on (stale caps refused). #95 bay lip + floor creases (95e), Anvil stairs/decks/corners/rail-end posts (ANVIL_c), Trebuchet E2 door/stair/console/cockpit (e2c), Elephant tracks/track ends/middle recess/ramp sides (ELEPHANT; ramp-side panels TEMP until the art fix). Rows 01g, 28, 30, 31c, 33c, 34c, 36h PASS; reds 02g, 29, 32c, 35c, 37h FAIL.`
- `unstickdepth_v68 ON (EDGECAPS_V68 95d): unstick_v61 ignores touches <= 5 mm (no set-down for leaning on a wall); rows 16, 18, 20e PASS; reds 17, 19, 21e.`
