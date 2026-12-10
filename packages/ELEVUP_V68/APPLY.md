# ELEVUP_V68: MAD tanks aim about 22 degrees higher

Costa, 10 Dec ~12:00Z (V68_2 play): "the MAD tanks don't aim nearly high enough. I feel like they should aim up another 20 degrees, 25 degrees."

## Cause (V68 fold2 tree, confirmed in the cloud)
Two limits, and the lower one was the camera, not the gun:
- **Gun top:** every MAD tank's main gun stops at `pitch_max` 0.5 rad = **28.6 deg** (`data/v65/vehicles/{scorpion,rhino,grizzly,cobra,elephant,wolverine}.json`, weapons[0]).
- **Camera look-up:** the vehicle camera can't look higher than 0.3 rad = **17.2 deg** (the ROVER mouse clamp in `fps/systems/demo.gd`; the same 0.3 in the Bull's barrel view `tankcam.gd` and the rover cockpit view `aim_v58.gd`; the turret-seat sight in `bfcam` uses 0.5). The gun goes where the crosshair is, so in play the gun's real top was about 17 deg. Gauge with the switch off: the view stops at 17.2 deg and shells leave at ~17 deg.

## Fix (switch `elevup_v68`, data `data/v68/elevup.json`, **OFF** in data; env `REACH_ELEVUP_V68=on|off` wins)
For each listed row (degrees per row, all 22): the gun's top **and** each camera look-up cap go up by that much.
- Gun top 28.6 -> **50.6 deg**. Third-person and cockpit view look-up 17.2 -> **39.2 deg**. Turret sights (bfcam) up to 50.6.
- Rows: scorpion = **Bull**, rhino = **Bighorn**, grizzly = **Bison**, cobra = **Badger** (R5 now, R9 checked too), elephant = **Tortoise** (its M41 turret).
- **Left out: wolverine (Porcupine).** Its missile pod (TURRET_AA) already sinks into its own tracks and chassis at today's 28.6 deg top (pivot problem, see views/tortoise_porcupine.png). Raising it makes that worse; needs a pivot fix first. Add `"wolverine": 22.0` to `rows` to include it anyway.
- **AI gunners:** the crew's aim goes through the same gun clamp (`crew_v58.aim_point_for` -> `vehicle_v58._slew_turret`), so AI tanks get the full 50.6 deg with no other change (gauge EU-AI). The crew still fires only inside its 6 deg cone and 120 m range, unchanged.
- **Camera keeps its height** (`values.keep_height`, true): looking up swings the chase camera's arm down behind the tank; at 39 deg it sat 0.36 m above the sand. Past 17 deg the arm's origin is lifted by arm x (sin(pitch) - sin(17 deg)), so the camera stays at its 17-deg height and only comes in closer (gauge: 2.2-3.4 m above the ground). Camera only. Red `nolift` fails.
- Off = each hook returns its input unchanged (V68 exactly).

## Barrel clip check (tests/v68elevup/elevup_clip.gd + elevup_shots.gd, views/)
Shape contacts at rest / old top / new top, plus rendered side and 3/4 views:
- Bighorn, Bison, Tortoise: no new contact up to 50.6 deg.
- Bull, Badger R5, Badger R9: the gun housing (mantlet block) sinks further into the front of its own turret from ~32-34 deg up. In the views it reads as the cradle going into the turret; **nothing pokes out** of the turret or hull. If Costa sees it in play, trim that row's degrees in `rows`.
- Porcupine: pod hits tracks/chassis already at 28.6 deg (left out, above).

## Apply
`python tools/patch_elevup_v68.py <source_root> --check`, then without `--check` (copies the files from `files/` too). `--revert` puts every line back byte for byte.
- 7 one-line hooks in 6 files (each anchor must be found exactly once; LF/CRLF kept; idempotent):
  `fps/v58/vehicle_v58.gd` (_build_guns, before the coax block), `fps/systems/demo.gd` (ROVER look clamp), `fps/v67/tankcam/tankcam.gd` (barrel view clamp), `fps/v58/aim_v58.gd` (rover cockpit clamp), `fps/v66/bfflight/cam.gd` (turret sight clamp), `fps/systems/camera_director.gd` (arm_reset at the top of tick, keep_height at the end).
- New files: `fps/v68/elevup/elevup.gd`, `data/v68/elevup.json`, `tests/v68elevup/{elevup_gauge,elevup_clip,elevup_shots}.gd`.
- sha256 on the fold2 tree, before -> after (if the V68_2 cut's files differ, the anchors decide):
  - vehicle_v58.gd 5a86efc8...e339d -> a265c540...ed879 (note: fold2 is pre-BULLTRACK; on V68_1+ trees the before sha differs, anchor is unaffected)
  - demo.gd bfed82ac...a7e7a -> 078f3110...a526f
  - tankcam.gd e0af5717...4c01d -> 171d5939...90def
  - aim_v58.gd 611f2d0f...9410f -> dc122f58...f89
  - bfflight/cam.gd 61d28eed...e2a58 -> a2e84158...1ff65
  - camera_director.gd 7f9641c0...a754e -> 59697afe...23d1c
- No art, .glb, import or extension changes. To play it: `REACH_ELEVUP_V68=on` in the bat, or flip the flag at the fold.

## Gauge (tests/v68elevup/elevup_gauge.gd; real desert, real tank, the game's own input handler)
`ELEVUP_ACTOR` = scorpion | rhino | grizzly | cobra | elephant; `ELEVUP_MODE` on|off; reds `REACH_ELEVUP_CONTROL` = nocam | nogun | nolift. Clears the V67 drop-in first (its camera owns the view until it ends).
EU-GUN (gun top = old + add), EU-AI (unmanned aim 60 deg up settles at the new top), EU-CAM (mouse up: view stops at 17.2 + add), EU-SLEW (barrel reaches >= 17.2 + 0.8 x add at the view's top), EU-FIRE (the shell leaves that high), EU-VIEW (third person: camera >= 1.5 m above ground, arm >= 3 m), EU-SIGHT (V view look-up, and V returns to the seat's start view).

### Cloud (Linux headless, fold2 tree + V68_PLAY.bat env, survival off): 13/13 as expected
- On, all 5 tanks PASS: gun top 50.6, AI 50.6, view 39.2, barrel 39.5-39.7 deg, shells leave 39.5-39.6 deg (Tortoise starts in its turret sight: barrel and shell 50.6). Camera 2.2-3.4 m above the sand at the top.
- Off red: view 17.2, gun 28.6, barrel/shell ~17 deg (5-7 gates fail). nocam (gun raised, camera not): EU-CAM/SLEW/FIRE fail, shows the camera was the real limit. nogun: EU-GUN/AI fail. nolift: EU-VIEW fails.
- Logs: cloud_results/.

## PC rows
`PC_ROWS.bat` from the patched source folder (13 rows, ~1 min each, logic only).
