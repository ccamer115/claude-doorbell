# Liftoff hover tilt check (OPEN2 job 2, n09/n10), cloud, main ac57a0e2 (b0b31650 tracked zip + main_from_b0b31650.diff), 13 Dec ~16:40Z

liftoff10 is NOT in the tree (no file or row mentions it). Closest row: tests/v68moth/gauge_moth.gd hover arm, cloud lab (--lab: the real
dropship controller + flightdmg engines on flat ground; craft without art fly a stand-in model with the real mass/engine table).

Verdict: hovertrim_v68 + tiltsafe_v68 hold all four craft level in a healthy hover: 0 upsets, no crash, no touchdown; red notrim fails all four.

| craft | hover (trim ON) | red REACH_HOVERTRIM_CONTROL=notrim |
|---|---|---|
| banshee (Moth) | PASS, upsets 0 | FAIL, 550 upset ticks (pitch -71..-86 deg; tiltsafe kept it flying) |
| falcon (Crossbow) | PASS (--zhover), upsets 0 | FAIL, 546 |
| hawk (Ballista) | PASS (--zhover), upsets 0 | FAIL, 534 |
| vulture (Trebuchet) | PASS (--zhover), upsets 0 | FAIL, 515 |

Notes:
- The gauge had no tilt bar (notrim still printed PASS for the Moth). Test-only patch liftoff_hover_bar_test_only.diff adds: bar "upsets past the angle == 0"
  (TiltSafe stats), --zhover (a craft that leaves the pad in FLIGHT is put in HOVER with the player's Z), and the lab loads the craftw1 rows (falcon/hawk/vulture were missing).
- falcon, hawk, vulture leave the pad in FLIGHT (plane mode at 0 m/s) in the lab; the Moth stays in HOVER (banshee_nohandover). Lab only (bay_flight override); check in the desert.
- Not run: the desert (no art in the cloud), 30 Hz.
