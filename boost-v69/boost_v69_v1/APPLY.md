# boost_v69 v1.1 (10 Dec 2026): the Shift boost back in FLIGHT mode, a kind and length per craft

Fiction: a video game. Costa 10 Dec 11:09Z: "Let's add the boost back. Maybe that will decrease takeoff time. Could give almost every vehicle in
flight mode a boost. They'll just have different types of boost, or different lengths of boost." Table picked on the card 11:11Z ("Build this table").
Thread "Add flight-mode boost to all craft". Switch `boost_v69` (OFF; env REACH_BOOST_V69=on|off wins). Needs `stallflight_v69` ON.

## What it does
- While the game's own boost burns (Shift held, lever above 10 %, bar not empty), the craft gets extra push along its nose. Thrust only: nothing
  steers, levels or holds the craft; the stall speed is untouched (gauge arm `stall`: a boosted craft pulled hard still stalls).
- Per craft (data/v69/boost.json `values.craft.<actor id>`): add_g, duration_s, recharge_s, ground, label. The burn and refill seconds are written
  into the craft's live tuning (boostDuration / boostRecharge), so the controller's own Shift rule and the HUD boost bar run them.

| craft (id) | HUD word | push | burn | refill | on the runway |
|---|---|---|---|---|---|
| Sabre (sabre) | AFTERBURNER | +2.0 g (Costa's card 10 Dec 11:29Z, "Stronger burst"; was 1.2 in v1.0) | 4 s | 12 s | yes |
| Bombard (longsword) | LONG BURN | +0.5 g | 12 s | 30 s | yes |
| Drawbridge (pelican) | BOOST | none extra: STALLFLIGHT's kick to 80 % of stall (Costa 9 Dec), the old boost top once flying | 6 s | 15 s | no |
| Trebuchet (vulture) | HEAVY PUSH | kick 1.2 g to 80 % of stall, no top speed gain | 10 s | 30 s | no |
| Moth (banshee) | DASH | +2.5 g | 1.5 s | 5 s | no |

- The push fades with speed squared to nothing at the craft's boost top speed, so the top speed while boosting stays the 29 Nov air table's boost top
  (Sabre x1.25, Bombard x1.2, Drawbridge x1.4, Moth x1.15). DIFFERENT FROM THE CARD: the card said Sabre +15 %, Bombard +8 %; the air table's own
  numbers were kept (top_frac -1). Set top_frac 0.15 / 0.08 in the rows to use the card's.
- Fighters: the push fades with height on the craft's own STALLFLIGHT height-fade rows (whole to 1 km, gone at 4 km), so the boost does not bring
  back the endless power climb Costa ruled out 10 Dec 00:59Z.
- A craft with a HOVER mode under its stall speed gets only STALLFLIGHT's own kick, never this push.
- TREBUCHET: in the V68 tree it has no FLIGHT mode (HOVER only), so its row does nothing yet. It waits for a fast-flight mode.

## Apply (order matters)
1. stallflight_v69 **v1.4f or later** (it reads the craft meta `sf69_extra_g`; the patcher refuses older ones), freefall_v68 in the tree.
2. rolltakeoff_v69 (v1.5). Without it the patcher skips the runway hooks and says so.
3. `python -I tools/patch_boost_v69.py <source_dir>` (`--check`, `--revert`). Rerun (after --revert) whenever stallflight or rolltakeoff is re-applied.
Hooks: controller.gd (preload; `BoostV69.flight` before `StallV69.travel`), the INSTALLED fps/v69/rolltakeoff/rolltakeoff.gd (preload; `BoostV69.roll`
after `_air` in `_roll`; `BoostV69.roll_done` after its boost_active line), data/v69/stallflight.json (`craft.vulture.boost_g` 1.2).
OLDMODEL put-back: `BoostV69.force_off()`; the tuning rows keep their old numbers under `_bo69` and get them back on the next flight tick.

## Gauge
`godot --headless --audio-driver Dummy --fixed-fps 60 --path . --script res://tests/v69boost/boost.gd -- --arm=<arm> [--craft=sabre|bombard|pelican] [--control=<red>] [--bset=k=v]`
It EXTENDS tests/v69rolltakeoff/rolltakeoff.gd (its flat-slab rig, the game's own controller). Arms and reds: unit (unitred), off (on), nokey (autoburn),
takeoff (nopush), handsoff (autorotate), burn (freeburn), stall (nopull), height (noheight). Rows: ROWS_CLOUD_2026-12-10.txt.

## Measured (cloud, flat slab, robot pilot pulling at 1.05 x lift-off speed; fighters at thrust_static_g 1.6)
- Sabre (+2.0 g, as shipped): 542 m / 10.1 s without Shift, 344 m / 5.5 s with Shift held from the start (37 % shorter). At v1.0's +1.2 g: 445 m.
- Bombard: 487 m / 9.8 s without, 398 m / 7.7 s with (18 % shorter).
- Sabre variants (`--bset`): +1.2 g with a 7 s burn 357 m; +2.0 g and 7 s 303 m.
- In level flight at 600 m, lever full: Sabre 153 -> 259 m/s over its 4 s; Bombard 142 -> 303 m/s over its 12 s.
- The desert strip adds length (rolltakeoff measured 708-913 m there against 542 m on the slab), so expect the same share, not the same metres.

## Not done / unchecked
- Not on the PC, not flown by Costa. No frame-time row (the hooks are a few lines per craft tick).
- In-game desert rows (real craft, real Shift key): none yet. Moth: no row could run in the flat rig (its tuning row needs the game's loader).
- Drawbridge: only the burn length and refill were checked (6 s / 15 s); its kick is STALLFLIGHT's own arm `boost`.
- ENGDMG: with an engine hurt the boost top is left to ENGDMG; the push itself is not scaled by engine damage.
- No new sound or effect for the burn; the HUD line shows "<WORD> · speed · seconds left". The roll's own HUD line may overwrite it on the runway.
- NPC pilots and the network are untouched.

## v1.1 (10 Dec 11:35Z)
Sabre add_g 2.0 (Costa's card). Rerun on the real stallflight v1.4f (c5ca73e): every arm PASS, every red FAIL, Trebuchet SKIP (no FLIGHT mode). Rows: ROWS_CLOUD_2026-12-10.txt.
