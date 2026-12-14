# Q28 craftgunsnd: craft gun shots heard at full level from any distance (cg, 14 Dec 2026)
This follows up n60 (Costa G19: "Flying a Moth very far from the base, I can hear the base guns fire like I'm next to the base."). n60/basegunsnd_v70 fixed the base guns and listed the craft guns as having the same bug, left out of scope.

## Verdict: DONE. Reproduced and fixed behind craftgunsnd_v70 (default ON). PC owed: a listen row.
Stacked ON TOP of basegunsnd_v70: main fec5a422 + n60's basegunsnd_v70_on_3b73c817.diff (applies clean) + this diff. The switch does not depend on basegunsnd (it has its own pool and its own switch).

## Cause (read in code, measured in the gauge)
Every craft gun sound went through `combat.play_sound(id)`. That is a 2D `AudioStreamPlayer` at -18 dB with no position, so an AI craft or a LAN-ghost craft firing 5 km away sounded exactly as loud as one at 0 m.

Owner check at each call site:
- `fps/v66/l2feel/craftguns.gd _round` (:125). The brief assumed this was player-only. It is NOT: these call it too:
  - the player (combat.gd:368 tick on `possession.seat`; drbc12 rear_tick; chingun player paths; doorgun player_tick);
  - the AI chin gunner (`fps/v70/chingun/chingun.gd:438` ai_tick);
  - the AI door gunner (`fps/v66/doorgun/doorgun.gd:236` ai_tick -> _fire -> CG._round).
- `fps/v66/vulghost/vulguns.gd _round` (:379). Same case: the player (combat.gd:357) AND the AI chin gunner (`chingun.gd:428`).
- `fps/v66/lance/guns.gd _round` (:191). Player only (combat.gd:364-365 tick on `possession.seat`).
- The `net_ghost` functions (craftguns:153, vulguns:408, lance:224). These are other machines' shots (vehnet.gd:1386-1390).
- `combat.gd spawn_projectile` "shot" (was :550):
  - `fire_turret` is called by the player (TURRET mode, :384) AND by the AI chair gunner (`fps/v59/feelb1/chairgun.gd:73`);
  - `fire_aircraft` is player only (:387/:397);
  - `net_ghost_aircraft_bolt` is a LAN ghost.
- `combat.gd impact` "hit" (was :587/:608) follows the projectile's owner.
- "nuke" (:639) comes only from the player's Longsword. Unchanged.

So the rule cannot be per-site. It is per shot: `own` = the craft is `game.possession.seat`, the craft the player sits in as pilot, gunner or passenger.

## Fix: craftgunsnd_v70 (default ON; env REACH_CRAFTGUNSND_V70=off restores the old 2D sound everywhere)
- New `combat.play_craft_sound(id, where, own)`:
  - own, or switch off: `play_sound(id)`, the old path byte for byte;
  - otherwise: the same stream on an AudioStreamPlayer3D at the muzzle or hit point. The law is the same as basegunsnd: inverse distance, unit 25 m, max_distance 1500 m, volume -18, max_db -18 (never louder than today). It uses its own pool of 8 (WfxVoices pick/grow).
- Module: `fps/v70/craftgunsnd/craftgunsnd.gd` (switch, `own(combat, craft)`, pool). Data: `data/v70/craftgunsnd.json`. The numbers are UNRATIFIED and await Costa's ear.
- Sites changed:
  - craftguns/vulguns/lance `_round`: own is decided by `own(combat, craft)`. Fallback to play_sound when combat lacks the method (test stubs).
  - the three `net_ghost`s.
  - combat: `spawn_projectile` shot uses `_cgs_own`; `fire_turret(turret, ai := false)` with chairgun passing `true`; `net_ghost_aircraft_bolt` uses `own()`; `impact` hit sounds are positional for a non-own projectile (`cgs_other` tag).
- The player's own craft guns, his own Spirit turret, and the impacts of his own shots keep the 2D -18 dB sound, as today.
- No new audio. The approved combat "shot"/"hit" streams are used as before.
- Diff: `craftgunsnd_v70_on_basegunsnd_fec5a422.diff` (9 files: data, module, combat.gd, chairgun.gd, craftguns.gd, lance/guns.gd, vulguns.gd, gauge, run script). No assets or manifests. Checked: it applies clean on fec5a422 + basegunsnd diff.
- PLAY_SAFE line: `set REACH_CRAFTGUNSND_V70=off`

## Gauge + red (measured, cloud, Godot 4.7.2 headless --audio-driver Dummy)
Run with `tests/v70craftgunsnd/run_gauge.sh <tree>`. It has 5 rows:
- **CGS-SITES**
- **CGS-AI**: an AI gunner shot through `craftguns._round`
- **CGS-VUL**: an AI gunner Vulture cannon through `vulguns._round`
- **CGS-GHOST**: shots through craftguns/lance `net_ghost` and `combat.net_ghost_aircraft_bolt`
- **CGS-OWN**: the same `_round` with the craft set as `possession.seat`

The game's real pelican from `game.aircraft` was used, moved to (3000, 400, 3000).

| listener distance | AI/ghost shot, switch OFF (old) | AI/ghost shot, switch ON | player's own shot (ON and OFF) |
|---|---|---|---|
| 0 m | -18.0 dB (2D) | -18.0 dB (3D, max_db cap) | -18.0 dB (2D) |
| 500 m | -18.0 dB | -44.0 dB | -18.0 dB |
| 2000 m | -18.0 dB | SILENT (past 1500 m) | -18.0 dB |
| 5000 m | -18.0 dB | SILENT | -18.0 dB |

- ON: PASS 5/5 (gauge_on.log).
- RED (REACH_CRAFTGUNSND_V70=off): FAIL 3 rows (CGS-AI, CGS-VUL, CGS-GHOST: 2D -18 dB at 5000 m = the bug). CGS-OWN still passes (gauge_red.log).
- basegunsnd gauge re-run on the stacked tree: ON 5/5 PASS, red 2 FAIL, as n60 reported (no regression).

Cloud stand-ins, stated plainly:
- The approved "shot"/"hit" files are missing in the cloud tree, so blank in-memory AudioStreamWAVs stand in so the voice path runs.
- The gauge calls the real fire functions directly. The AI brains were not driven to fire in a full match.
- The dB values are computed from the voice's real properties with Godot's attenuation formula. Nobody listened to them.
- The Spirit turret fire_turret(ai) path is covered by code reading plus CGS-SITES (the chairgun flag), not by a fired row: there is no hangar scene in the gauge.

## Left / PC owed
PC listen row: PLAY_DESERT.bat (survival).
1. Fly a Moth or Falcon about 2 km from AI craft (a Pelican or Vulture with an AI chin or door gunner firing). Expect their shots to fade out and go silent past about 1.5 km.
2. Fire your own craft gun. Expect the same level as before.
3. LAN (SURVIVAL_JOIN): the other player's craft shots should fade with distance.

Then repeat with `set REACH_CRAFTGUNSND_V70=off`: the old behaviour is the same level everywhere.

Costa to judge the unit 25 m / 1500 m / -18 dB values.

Not changed (seen, out of scope):
- The VFX2 package cues (`fps/v65/vfx2/host.gd _play_cue69`, a 2D AudioStreamPlayer). They play a bound Banshee/Seraph package's own fire/impact sound, including on LAN ghost bolts when a package is bound. When that happens, combat's shot is muted, so a far LAN ghost Banshee with a package bound is still 2D. Candidate follow-up if heard on PC.
- An AI gunner firing from the player's own craft counts as "own" (2D, beside the listener anyway).
