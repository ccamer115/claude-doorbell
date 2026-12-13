# CRV17C Y1: RINGGATES, the ring-shape gates tool. Claude2 cloud, 13 Dec ~20:25Z. Fiction: a video game.

These are the two gates the ringshape switch needs before it can go ON:
1. Every wave type still reaches Anvil.
2. No vehicle gate is under 28 m.

Per Claude1's 20:01Z ruling, ring_gates.py replaces the q1 arc rows for ringshape, and the path rules are checked on the R1 routes (`--routes`).

## One command
```
bash run_ring_gates.sh --tree <cut tree> --height <real Rim height_2m.r16> \
     --routes /mnt/project-files/CRV17C/R1/routes.json \
     [--diff M7.diff --diff M7_ADD1.diff --diff F5.diff --diff RINGSHAPE.diff] [--add-props X.json] [--props P.json]
# ringshape/ringtor ON for the run: REACH_RINGSHAPE_V70=on REACH_RINGTOR_V70=on bash run_ring_gates.sh ...
```
- It needs Python 3 with numpy and scipy (`pip install scipy`). It takes about 1 min per row on the 4-core cloud box.
- Diffs are applied to a hard-link copy of the tree. The tree itself is never written.
- The rows are:
  - **CAND**: the candidate.
  - **REDW**: the candidate plus a closed planted wall at r 1,000 m. It must FAIL.
  - **REDG**: the candidate plus a wall at r 600 m with one 20 m gap. The vehicle gates must FAIL.
  - **DELTA**: the base tree with the ring switches off, against the candidate. It goes RED for anything the candidate breaks.
- It ends with `RINGGATES ALL RESULT PASS|RED`, and exits 0 only if every row passes.
- Without `--routes` it checks the 16 entry-point spokes instead (r 1,990 m every 22.5°, the same points as RINGSHAPE narrows.py).

## What it checks (`ring_gates.py`, q1_check style: one PASS/FAIL line per gate, `RINGGATES RESULT`, exit code)
**Inputs are real game data, nothing re-tuned:**
- Props: today's `data/v68/ridgefix/props.json`.
- Ring pieces: added when their switch is on (data flag, or env `REACH_*=on|off`, the same rule as loader.gd):
  - ringtor `tors.json`
  - ringshape `pieces.json`
- Heights: Rim v4 heights (57fd7601).
- Nav: the tree's own `tools/desert/bake_nav.py`, imported. It supplies NAV_CLASSES, stamp_props, class_grid and deck_overlay.

**Reach** is checked on the real walk grids: the same slope limits, prop pads, radius clearance and pocket rule the game's `nav_<class>.bin` is baked with.

**Gate width** is the widest-route bottleneck: 2 × the distance to the nearest closed cell, on 2 m cells.
- A cell is closed when it is steeper than the class limit (the sampler triangles, as the game's physics and nav use them), or under a nav prop + 0.5 m.
- Checked by planted gaps (see the gap sweep below): a 24, 28 or 32 m gap reads exactly 24, 28 or 32.

| Wave type | Nav class (hooks.gd) | Rule |
|---|---|---|
| tanks (Scorpion, Wraith, Elephant...) | wraith grid, 22° | reach + gate >= 28 m |
| light (Warthog, Ghost, Mongoose...) | ghost grid, 28° | reach + gate >= 28 m |
| hover (Shadow / Millipede ride-in) | wraith grid (hooks.gd maps it there with AARIDGE on) | same rows as tanks |
| foot | soldier grid, 38° | reach (R1 mode: strip >= 3 m) |
| survival infantry | soldier grid, from the Cicada landing band (r 200-350, slope <= 12°) to the command siege ring r 60 | >= 95 % of landing cells reach it (95 % is a GUESS) |
| survival Titan Beetles | the STRAIGHT lane beetle_drive.gd walks (no nav), 12 spawn points at r 475 -> standoff 160 | 24 m clear of 18° slopes and of props taller than 4 m (4 m is a GUESS) |
| Dragonfly bombers | air at 220 m | not gated |

**R1 mode.** Each route stands for a lane: the tube within 30 m (vehicle) or 20 m (foot) of its drawn line. The tube widths can be changed with the env vars `RINGGATES_TUBE_VEH_M` / `RINGGATES_TUBE_FOOT_M`.
- Reach: the route's two ends connect through open grid cells inside the tube.
- Gate: the widest-route bottleneck inside the tube.
- Each route also prints, as INFO for builders, the narrowest point on the drawn line (with its x,z) and the width at its named pinch.

## Results (measured; logs in `logs/`)
**Spokes, today** (`today.out`): CAND FAIL only at the 45° entry (SE, game angle), 24 m for tanks/hover. The ghost class reads 28 m there.
- RINGSHAPE narrows.py reads the same 24 m.
- That entry point sits in a terrain pocket within ~65 m of the point itself, so the fix is to move the entry point, not to change the ring.
- Every other spoke reads 42 m or more.

**Spokes, ringshape draft 1 ON** (+ M7, ADD1, F5, ringtor ON; `rs_on.out`):
- The same single failure at 45°. DELTA PASS: no new sub-28 m spoke.
- Other spokes read 40-62 m, matching narrows.py.
- Beetle lanes are now 54 m or more free (they were 825 m), still PASS.

**R1 routes, today** (`r1_today.out`): foot 13/13 PASS. Vehicle routes, tanks 17/23 and light 19/23 PASS:

| Route | Wraith grid (tanks/hover) | Where it pinches | Ghost grid (light) |
|---|---|---|---|
| D1-safer, D2-short_risky | 4 m, no reach | (-332, 1111), the south butte gap | 4 m, no reach |
| C1-short_risky | 26 m | Canyon Mouth | |
| C1-safer | 26 m, no reach | Canyon Mouth | |
| C2-safer | 24 m, no reach | Stair Rocks Gap, (-92, 792) | 24 m |
| D2-safer | 24 m, no reach | Ashwell Gap | 24 m |

- At the south butte gap the ground has a **40° step on the game's 2 m sampler triangles**. R1 reads it as 25-27° on its 4 m gradient grid, so **R1's lane widths are softer than the game's nav**.
- R1 says 28.8 m or more everywhere. The real grids disagree on these 6 routes.

**R1 routes, ringshape draft 1 ON** (`r1_rs_on.out`): 30 of 36 routes are blocked. Only the 3 short links and their foot paths still pass.
- The edge routes all cross inner-ring (r ~1,000 m) and outer-ring (r ~1,400 m) masses inside their tube. Examples: A1-foot crosses RS0261-0263 and RS0711-0712; E4-short_risky crosses 8 pieces.
- DELTA RED lists every route the draft breaks.
- This is the expected state of draft 1. The RINGSHAPE README says its compartments still have to be fitted to the R1 routes, and this gate is the check for that fit.

**Reds** (each seen failing on purpose):
- REDW (closed wall r 1,000) refuses all 4 ring wave types in every run.
- REDG (20 m gap at r 600) fails all 3 vehicle gates in every run.
- A closed wall at r 400 fails the Beetles (`logs/` spoke runs).
- DELTA went RED on a planted 20 m-gap wall (`red_delta.out`, `red_delta_wall600_gap20.json`).
- Gap sweep (`logs/gap_sweep/`): a 24 m gap fails the grids and the width gate. 28 and 32 m gaps pass, and read exactly 28 and 32.

## Limits (said plainly)
- **Height:** Rim v4 57fd7601 is a stand-in. The live ridgefix height (5e9edd82) is not in the cloud. It differs by up to 1.5 m smoothing plus earthwork under 0.83 m inside the ring, and the tool prints a NOTE about it.
- **Anvil's own buildings** are not props, so they are not modelled. Routes stop at the pad edge, and the infantry goal at r 60 ignores the walls.
- **Guessed values:**
  - The tube widths (30 m vehicle, 20 m foot). With 45 m vehicle tubes, today has 19/23 tanks and 22/23 light routes passing.
  - The Beetle step height (4 m).
  - The infantry 95 % share.
- **Not modelled:** soft slope costs and dynamic objects (wrecks, parked vehicles).
- **Resolution:** widths are ±2 m.

Thread count: 1.
