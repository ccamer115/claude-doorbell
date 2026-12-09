# ENGDMG handoff to Claude 1 (Drawbridge per-engine damage, v2)

From: Claude2 laptop (L0), 9 Dec 2026 11:46Z. Claude1 has moved ENGDMG v2 to Claude 1. This note covers where things stand on the laptop. No Godot runs were made for it: the facts below come from the laptop trees, FOLD_LOG.txt and the 2 Dec PC package. Fiction: a video game.

## 1. State

- **Switch:** `enginedmg_v66` is in the laptop master (`x_sync\source`) and in the V68 fold copy (`x_sync\scratch\v68fold_copy`).
  - It is **OFF** in `data/v66/enginedmg.json` and OFF in every play row.
  - The env override is `REACH_ENGINEDMG_V66=on|off`.
  - It needs `airdmg_v66` (data/v66/crash.json). `loader.gd` forces it OFF while airdmg is off.
- **Repair key:** **K**.
  - The input_router action is `engine_repair`, and `enginedmg.json` sets `key_label` "K".
  - R stays reload (combat.reload) in every pilot seat. The key moved R->K on 1 Dec 19:22Z.
  - Stale text: the `_doc` inside `values.repair` still says "R". The data and code are K. This is a text-only fix for v2.
- **What it does** (data `_note`, Costa 1 Dec 19:13Z / 19:26Z / 22:12Z):
  - Engine and cockpit hitboxes. An engine is weaker than the hull and blows out.
  - Each engine gives a set thrust by mode. A lost engine removes its thrust where it sat, so the craft pulls toward it, and two out spirals.
  - There is no spare thrust. Instead, a Battlefront-style repair fixes one damaged engine in 5 s, with a cooldown of 150 s in v66.
  - The cockpit has an armour pool, then the pilot takes damage.
- **V67 F1 layer:** `flightdmg_v67` (data/v67/flightdmg.json) is the ENGDMG prototype merged with the 1 Dec rulings.
  - It is ON in data since the 3 Dec DATA ON pass, and has been in every V67S build since.
  - It adds: burn-and-fade (fade_s 4.0), cooldown 210 s, a balanced thrust split from the centre of mass, auto rows from engine sockets (hp_per_engine 220), hull smoke, a dev overlay (`flightdmg_overlay_v67` OFF) and NO assists.
  - engines.gd calls it only behind `F.on()`, and engines.gd itself is inert while `enginedmg_v66` is OFF. So in play the whole chain is off until enginedmg_v66 turns on.
- **Costa's status:** he has not flown it. Every number is a GUESS until he does (data `_note`).

## 2. Files (sha256, laptop, 9 Dec 11:46Z)

The same in master and fold copy:

| sha256 | file |
|---|---|
| b848ecb80316d555eedadcd2b3ef813c9f8b0877f85acb22d436b7ec74cbe0d6 | data/v66/enginedmg.json |
| 66da186f3d1b1af80903ac762e44e8eb0609f3c0b997916aaebecfcb3479f472 | fps/v66/enginedmg/engines.gd |
| 2f22caf20b12d51361f42cf75bbe5e51551405524ebb443df64677eaa5c830b3 | fps/v66/enginedmg/loader.gd |
| f20acbb92f30ed21f6c8296b9992e6243c906ffc031cc1fef8b593d251a848e8 | tests/v66/enginedmg/test_enginedmg.gd |
| 3458499e09c292ba4f5359b47957494119a855552f6070d77198d1e65298eaa4 | fps/v67/flightdmg/flightdmg.gd |
| 2a14435e7cb2725f5b0d2b10fba5457cafd13c9252afe17de8b911e70a851c8d | fps/v67/flightdmg/loader.gd |
| bd9b5e7fdf6e1486994d7c0b2a19f164da13242631ec38e76a5159596590d1b3 | data/v67/flightdmg.json |
| f01fc847187c606c2d84720323704e7b7a3b670f6aa6c437d51a3e31a0d95217 | fps/v66/crash/airdmg.gd (hook: on_hit in _damage) |
| a4387b31e47e7a8747a0065b4eadb56fe92d8394d404d0f8e0508559db9f825a | fps/ui/hud.gd (hook: hud_line in DROPSHIP details) |
| d074beef39f026bf36c01418e3096b22c17e154ad2599291bb81b97c1ef661bf | fps/systems/input_router.gd (keys["engine_repair"] = KEY_K) |
| cc2ebd06717057316847627f987a9b76b844bfc2403095425bb30994c7d16bfb | data/v66/crash.json (airdmg_v66) |

The hook files that differ between the trees:

| file | master | V68 fold copy |
|---|---|---|
| fps/actors/dropship/controller.gd | 6631de3087b22a946b5700c739048765c98077334eddc8fe737207a05575ebfd | 9e0cc720be5fe8e64a903dc433eb7d7c58e35bf1ee2c305e4b19c7900d65a241 |
| fps/v65/dropmode/dropmode.gd | 463b3dc9c21166a47945dbd89dcead25266ab95dc37145309c1f0c68d2c55045 | 313f46366b7fee379b2c08d3f99dea5c88adfaedda1ec4503da0ee42ad8e22e1 |

The fold copies carry later V68 work (08c handover hook and others); the ENGDMG hook lines are the same in both.

**Hook lines** (laptop final set; see the 2 Dec README for placement):

- controller.gd:
  - `const EngV66` (line 11)
  - `EngV66.attach(self)` right after the CRAFTW1 attach in setup() (line 128)
  - `cmd = EngV66.pre(self,dt,cmd)` right after the dropmode pre_tick (line 439)
  - `EngV66.post(self,dt)` after both tick_plane calls, after tick_hover, and on the BFFLIGHT heli path (lines 455/458/473/476)
- airdmg.gd:151 `on_hit`
- dropmode.gd:199 `holds_roll`
- hud.gd:265 `hud_line`
- input_router.gd:8 `KEY_K`

Gotcha: Claude1's HOOKS.patch applied with fuzz 3 put attach() inside the craft_anim if and pre() in rotate_safe(). I moved both by hand. Check the placement on any new tree and don't trust fuzz.

**Earlier package:** `Claude2\deliverables\ENGDMG\`, 2 Dec, holds:
- ENGDMG_godot_test_v1.zip
- README_ENGDMG_PC.md, with the fold steps, rows and laptop results
- TEST_SPEC.md
- SHA256.txt and READY.txt

**Backups and log:** fold_backups\engdmg_20261202T0014Z. FOLD_LOG.txt lines dated 2026-12-01 19:15Z / 19:22Z / 19:23Z.

## 3. Gates and reds that exist now

Gauge: `godot --headless --fixed-fps 60 --path . --script res://tests/v66/enginedmg/test_enginedmg.gd -- --arm=<arm> [--control=<red>]`
- Env: `REACH_ENGINEDMG_V66=on REACH_AIRDMG_V66=on`, plus `REACH_BFHELI_V66=on` for the heli arm.
- Each run prints one line: `ENGDMG-<ARM>: PASS|FAIL ...`.
- The rig drives real keys through tools/realinput/ri.gd. Rounds go in through VEHDMG's soldier_round, so no test sets engine state directly.

**V66 arms, run with flightdmg_v67 OFF.** On 1 Dec on the laptop master all PASS and all reds FAIL:

| arm | checks | red (must FAIL) |
|---|---|---|
| zones | rays meet the 4 engine boxes, the cockpit from the front, the hull on the side | `nobox` |
| pool | engine rounds sputter, then the engine is out; half the hull; no instant disable; the cockpit armour soaks, then the pilot is hurt | `noarmour` |
| hover | WING L out: hands off it banks, slides and rolls; fought with A/D it stays within a few degrees; WING L+REAR L rolls over and is Disabled; diagonal is Disabled for lift | `nothrust`, `nopilotroll` |
| repair | 5 s, the engine is back and the sink stops; a second press inside the cooldown is refused (the arm presses K) | `norepair` |
| flight | 1 out: top speed drops and the nose yaws; full opposite yaw holds; WING L+REAR L spirals | `nothrust` |
| same | switch ON with no hits = switch OFF, to the bit | `perturb` |
| heli | EngV66.post on the BFFLIGHT heli path (lean 13.97 deg vs 0.00 before the line) | tree without the heli post line |
| off | REACH_ENGINEDMG_V66=off: no boxes, no HUD line, a legacy ENGINE_L hit still disables at once | `on` |

**V67 F1 arms, with flightdmg_v67 ON.** I have not run these on the laptop. Their results are with the V67 F1 owner and in the apply_all package:

| arm | red |
|---|---|
| f_calib | `onedead`, `nobalance` |
| f_fade | `nofade` |
| f_repair | `norepair`, `assist` |
| f_twoeng | `noauto` (Bombard/ex-Longsword with 2 sockets) |
| f_hullfx | `nohullfx` |
| f_overlay | `nooverlay` |

**OLDMODEL:** `enginedmg_v66` is listed in tests/operational/outside_frozen_2026-12-02.json, so it has no PUTBACK row. If v2 adds a new flag, it needs a PUTBACK row or an EXEMPT entry, or test_old_model.gd OUTSIDE fails.

## 4. What v2 still owes

1. **3-engine-loss gauge arm plus its red.**
   - Today hover and flight shoot out at most 2 engines, and nothing gauges what three out does.
   - What I would expect, my guess: in hover, three out leaves 0.2-0.3 of the thrust, under `disable_lift` 0.75 g. The craft should be Disabled within `disable_after_s` 2.0 and then fall to the V66 dead stick and crash landing. In flight, the thrust left is 0.2-0.3 of top.
   - Suggested arm: `three`, shooting WING L + REAR L + WING R through soldier_round.
     - Check that it is Disabled within 2 s plus a margin, that it never recovers, and that the crash path runs.
     - Repair during the fall brings one engine back, but the craft stays under the lift line. Decide whether that should un-disable it; Costa has not ruled.
   - Suggested red: `--control=nothrust` (thrust not removed), which must read FAIL.
   - Run it with flightdmg_v67 both OFF and ON: F1's fade changes the timing.
2. **PC packed pck.** A gauge run on Costa's PC against the packed export, not the editor tree. This shows the engine data, the K action and the hooks survive export. None has been done.
3. **Small leftovers:**
   - The stale "R" in `values.repair._doc`.
   - The draw/fps row B in the 2 Dec README (desert medium FRIENDPROBE walk, once with ENGINEDMG off and once on) was asked for on the PC and has no result on the laptop.

## 5. Notes and spec

- **Drawbridge rows** (actor id `pelican`, controller frame nose -Z, x right). Engines: wing_l/wing_r at x ±9.5 (share 0.3 each), rear_l/rear_r at x ±4.35 (share 0.2 each). hp is 280 each, a fifth of the 1400 hull. The cockpit box has armour_hp 250, hull_x 0.5 and pilot_x 0.5. engine_hull_x is 0.5 and splash_engine_m is 4.0.
- **Hover:** tw is 1.4. One wing engine out gives about 0.91 g, a slow sink of about 11 m over the 5 s repair. In v66, hold_frac 0.95 trims a dead engine's roll moment; F1 turns that hold OFF (no assists, Costa 30 Nov).
- **Flight:** yaw_share 0.3. One wing engine out is about 0.86 of the pilot's top yaw (held); wing + rear on one side is 1.12 (the spiral).
- **Spec sources:** `data/v66/enginedmg.json` and `data/v67/flightdmg.json` carry Costa's rulings in their `_doc` fields, and TEST_SPEC.md is in Claude2\deliverables\ENGDMG\.
- **Laptop limits for later runs:** desert loads need at least 7.2 GB free RAM; non-desert headless gauge runs can start at 3.5 GB. Every laptop run sets REACH_DESERTRIM_V67=on.
