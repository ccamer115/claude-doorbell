# CRV17C M2: rocket salvo vs the E2 heavy-claim limit (salvoclaim_v70)

Monday diff, NOT for the 5 pm cut. Base: I5 v3 (61f92b37) + main 895bbfae. Cloud, headless. No Windows binaries.

## Finding: confirmed (gauge red below)
A joiner's rocket makes one `heavy` claim per craft caught in its burst (gunlook/salvo.gd -> vehdmg shell_hit -> AirDmg -> survnet claim_air).
CRV17C E2 caps heavy claims at 8 per second per joiner, and every claim also counts against the general 30/s limit. Measured with the switch off:
- salvo_12 (12 rockets 0.11 s apart) on one craft: 2 of 12 dropped.
- salvo_12 with two craft in every burst: 12 of 24 dropped.
- salvo_6_heavy (Costa's pick) with three craft in every burst: 10 of 18 dropped. With one craft it is fine (6 is under 8).
- salvo_12 x2 craft plus coax at 20/s: 17 of 50 dropped (the 30/s general limit bites too).
Salvo binding is empty in data today (gunlook.json "bind"), so this only shows up once a launcher is bound.

## Fix (switch salvoclaim_v70, ON in data/v70/salvoclaim.json; env REACH_SALVOCLAIM_V70=off is the red)
- survnet.gd: the claim-rate checks move into `_airhit_rate_why(from, cls, i)` (off path is the old code line for line).
- With E2 on and the switch on, `heavy` claims count per craft (the most tubes of any gunlook salvo profile = 12, floor 8) and per joiner (12 x craft_per_burst 3 = 36), and no longer against the 30/s general limit. blast/missile keep 8/s.
- Reload wait is at least 1.6 s, so one launcher can't land more than its tubes on one craft inside 1 s.
- New reader fps/v70/salvoclaim/salvoclaim.gd.

## Gauge: tests/v70salvoclaim/g_salvoclaim.gd (fake clock, drives the real function)
`godot --headless --path . -s res://tests/v70salvoclaim/g_salvoclaim.gd`
- ON: PASS 0 bad (S12_ONE 12/12, S12_TWO 24/24, S6_THREE 18/18, S12_MIX 50/50; forged FLOOD 30/s on one craft: 36 of 60 refused; FLOODALL 6 craft x 12: 36 of 72 refused; BLAST still 8/s). Exit 0. Log gauge_on.log.
- RED `REACH_SALVOCLAIM_V70=off`: FAIL 4 bad, exit 1. Log gauge_red_off.log.

## Apply
`git apply M2_salvoclaim_v70_on_v3_main895bbfae.diff` on v3 + main 895bbfae (checked clean). Then `godot --headless --import` once (new class files).
Not run in a real LAN pair (the cloud has no art and survival needs it); a laptop pair row with a bound salvo is owed if wanted.
