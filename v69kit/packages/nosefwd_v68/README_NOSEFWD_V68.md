# V68 NOSEFWD: Amalgam dropships fly nose first again (switch nosefwd_v68, pkg 1)

Made 10 Dec 2026 ~01:15-01:45Z, cloud thread "Fix Amalgam dropships flying backwards" (Costa playing V68 survival: "most of these dropships are flying backwards").
Standing rule: nose-forward. Fiction: a video game.

## Cause (read in the code, then reproduced in the real game headless)
- fps/v67/survival/ship_pilot.gd `_build` turns the Cicada's model 180 deg ONCE when the pool craft is made (`c.model.rotation.y += turn`; glTF bow is +Z, craft flies -Z).
- fps/actors/dropship/controller.gd sets `model.rotation = Vector3.ZERO` at the end of tick_hover / tick_plane and in safe_reset.
- The survival pilot keeps its craft frozen while flying it, so a FRESH Cicada keeps its turn. When one is shot down, `_let_go` unfreezes it for the crash lane, and the crash lane's pad replacement (crash/mgr.gd `_respawn`) unfreezes it again; the controller ticks and wipes the turn.
- Pool = 4 craft and every one gets shot down early, so from about wave 2 on nearly every Cicada is a relaunched one flying tail first ("most").
- Hit boxes were baked with the turn, so they stayed right; only the drawn model was backwards.

## Fix (switch on)
Turn remembered at build; put back on the model on every pose the pilot draws (launch + every flying tick). Off = V68 byte-for-byte behaviour.
Cost: one meta read + compare per Cicada per tick (4 craft max). Not timed; a guess that it is nothing.

## Files (4 new, 1 file patched with 2 lines). NO art, NO .glb/texture, NO import changes.
- source/data/v68/nosefwd.json            flag nosefwd_v68 = false (switch goes ON in the bats)
- source/fps/v68/nosefwd/nosefwd.gd       remember() / keep()
- source/tools/patch_nosefwd_v68.py       adds the 2 hooks (--check, --putback; idempotent; keeps line endings)
- source/tests/v68nosefwd/probe_nosefwd.gd  the gauge
- patched: fps/v67/survival/ship_pilot.gd  expects sha256 96913d9bbd2d18a5aa17c89647b37a49274dc897a7ac516c77cadb493ceb4790 (fold2 tree), gives 3c513fbbfad2117e89b26045c61f514505a41f8ee5f310ba7699454fc3edffc0

## Fold (V68_1)
1. Copy `source\` over the tree (4 new files, nothing overwritten).
2. `python tools\patch_nosefwd_v68.py . --check` then without --check -> `PATCHED ... x2`, `PATCH_NOSEFWD: OK`. If the anchor moved it exits 1 and changes nothing.
3. Add `set "REACH_NOSEFWD_V68=on"` to PLAY.bat, PLAY_NOISE_OFF.bat, SURVIVAL_HOST.bat, SURVIVAL_JOIN.bat, MENU.bat.
FOLD_LOG: `V68 NOSEFWD pkg_1: 4 files + patcher (fps/v67/survival/ship_pilot.gd, 2 lines); nosefwd_v68 ON in bats`.

## Gauge rows (one Godot each, headless, ~4.5 min, ~3.4 GB)
    godot --headless --fixed-fps 60 --path <tree> --script res://tests/v68nosefwd/probe_nosefwd.gd     (env: the PLAY.bat env + REACH_S4GTURRETS_V67=off)
    N1  REACH_NOSEFWD_V68=on                                -> NOSEFWD: PASS
    N2  REACH_NOSEFWD_V68=off   (red: V68 as played)        -> NOSEFWD: FAIL, B worst ~180 deg
    N3  REACH_NOSEFWD_V68=on REACH_NOSEFWD_CONTROL=flip     -> NOSEFWD: FAIL, A and B ~180 deg
The gauge: A = first wave's Cicadas in cruise, angle between the drawn nose (bow parts minus tail parts on the live model, level) and velocity, every tick for 25 s; B = one shot down, back through the crash lane's pad replacement, relaunched with the same orders, angle over its whole cruise. PASS = 30+ samples each, worst < 25 deg.
LOOK (in game): REACH_SURVIVAL_START_S=170, shoot down a wave-1 Cicada, wait ~2 min for the next waves: every Cicada flies canopy first.

## Cloud results (Linux runner, V68 fold2 tree, 10 Dec 01:40Z): 3/3 OK (cloud_results/)
- N1 PASS: A 2640 samples / 2 Cicadas worst 12.1 deg mean 3.2; B relaunch 4264 samples worst 13.2 mean 3.8 (model yaw 180 at launch, wiped to 0 by the replacement, put back).
- N2 FAIL as wanted: A ok (12.1), B worst 180.0 mean 176.3 = the bug Costa saw.
- N3 FAIL as wanted: A and B 180.

## Put back
REACH_NOSEFWD_V68=off in the bats, or `python tools\patch_nosefwd_v68.py . --putback` (byte for byte, checked).

## Limits
Not run on the PC or in a windowed game. Network clients (SURVIVAL_JOIN) draw what the net sync sends; not checked.
