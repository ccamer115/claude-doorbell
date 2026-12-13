# WRECKDIG_V70: shot-down craft dig in, no bounce (switch `wreckdig_v70`, ON in data)

Costa, 13 Dec 2026 (G16 play): "the enemy dropships and stuff still bounce around after they hit the ground." Fiction: a video game.

## Cause (diagnosed on main ed0cec89 code, fps/v66/crash/mgr.gd)
- The Crash Lab feel Costa signed off on 5 Dec (rev 15) only reached the game as the **fall** (freefall_v68, ON). The lab's ground half (real-physics contact clips) never did: `crashbake_v66` is OFF and only the Vulture has a bake file.
- So every destroyed hull (AI or player) runs the 27 Nov scripted roll (`data/v66/crash.json` "roll", marked unratified): each ground slam throws it back up at `hop_k` 0.35 of the fall speed, medium/large hulls tumble end over end or cartwheel, and it can run 16 s. A nose-down hull easing onto its side also lifts its low corner and drops ~2 m again and again (a staircase of slams).
- Measured in the cloud with the switch OFF (flat hard slab, game controller + crash manager): enemy dropship (spirit row) shot down at 60 m: 2 bounces up to 7.3 m; fatal touchdown: **7 bounces up to 16.4 m**; a disabled AI dropship's hard skid: 1 skip of 7.2 m.
- AI survival ships (fps/v67/survival/ship_pilot.gd `_let_go`) hand the craft to the same crash manager, so this is the path enemy craft take.

## Fix (behind `wreckdig_v70`, env `REACH_WRECKDIG_V70=on|off` wins; data `data/v70/wreckdig.json` flag true)
Per size class (crash.json craft rows: small / medium / large), with the switch on:
- destroyed hull: no hop for medium/large (small 0.12), more speed and spin lost per slam, no end-over-end tumble (any class), cartwheel only for small past 60 deg bank, heavier friction, stops in 7-10 s;
- the hull is pivoted on the ground while it turns onto its resting side (no staircase drops);
- the settled hull sits into the ground by its hardest slam (0.3 / 0.6 / 0.9 m caps, shallow so it stays crouch-enterable);
- disabled AI craft skid (nobody aboard): no skips for medium/large, smaller nose slam and side rock (the old 12 deg slam lifted a 20 m hull ~4 m). **Player-flown belly-ins are unchanged** (`skid_player` false).
- Still keeps Costa's 27 Nov "no sticking": heavy hulls plough on, they just never leave the ground.

OFF = today exactly: every edit wraps an existing number read in `WD.n` / `WD.nc` (returns the same number when off) or adds one call that returns at once when off.

## Files
- `files/fps/v70/wreckdig/wreckdig.gd` (new, the one reader), `files/data/v70/wreckdig.json` (new, numbers + flag)
- `files/tests/v70wreckdig/test_wreckdig.gd` + `stub_model.tscn` (gauge)
- `tools/patch_wreckdig_v70.py`: 24 anchored edits in `fps/v66/crash/mgr.gd` (+1 const, 4 inserted calls, the rest number wraps). `--check` / apply / `--revert` (byte-identical restore from .bak).

## Apply (lane tree, never the integration tree)
```
python tools/patch_wreckdig_v70.py <lane tree>/source --check
python tools/patch_wreckdig_v70.py <lane tree>/source
```
Then PLAY_SAFE.bat gets `set "REACH_WRECKDIG_V70=off"`. Switch count +1 (new work behind a switch, rule 8): re-cut switch_count.json at the cut.

## Cloud proof (13 Dec, Godot 4.7.2 headless, tree src_3369a934 + main's mgr.gd/vehnet.gd, results/)
- `test_wreckdig.gd --want=on` (switch on): **WRECKDIG: PASS**. Spirit: air 0 bounces (rebound 0.26 m), ploughs 160 m, rest 6.4 s, dug 0.6 m; fatal 0 bounces, 81 m, 4.2 s; AI skid 0 skips, 139 m. Lich: air 0 / 110 m / 4.7 s / 0.9 m; fatal 0 / 35 m / 2.1 s; skid 0 skips. Sabre (small): air 1 small bounce 0.8 m, fatal 0, skid unchanged.
- `--want=off` (switch off, the red): **WRECKDIG-RED: PASS** (old bounces seen: spirit fatal 7 bounces / 16.4 m).
- OFF identity: old crash gauge `test_crash.gd --arm=momentum` output byte-identical unpatched vs patched-OFF (md5 8be27ac7...). wreck + nav arms: same PASS/FAIL set as unpatched (the reds there, PAD-WAIT, SINKS, CRASHED-KIND/60, RECOVER, and skid's SKID-HARD/SAND, are pre-existing on unpatched main with this cloud tree).
- Switch ON changes two old unratified gauges on purpose: `MOMENTUM-FATAL` (a 69 deg nose-in Drawbridge now digs in after 10 m with 0 hops; the gauge wants >40 m: the 27 Nov "keep sliding" rule vs Costa's 3 Dec "wrecks dig in and stay") and `WRECK-FALLS` (the hull ends at y -0.60, dug in 0.6 m; the gauge wants exactly 0). Neither is in the golden set.
- The cloud tree has no art: the gauge uses a plain box model; collision is the controller's own (built in code).

## PC rows owed
1. `--check`, apply in a lane tree, parse, golden 6/6 (expected unchanged: no golden reads crash wrecks).
2. `test_wreckdig.gd --want=on` and `REACH_WRECKDIG_V70=off ... --want=off` with real models.
3. Look (desert, survival on, after Costa's play window): shoot down 2-3 Cicadas/Spirits, film one wreck landing; confirm no bounce, hull dug in, still crouch-enterable, no floating over dunes.
4. No timing row needed: same per-tick work as today (one extra ray query per tick only while a slow hull eases onto its side).
