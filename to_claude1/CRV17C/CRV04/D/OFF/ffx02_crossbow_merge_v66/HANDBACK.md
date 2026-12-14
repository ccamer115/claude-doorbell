# ffx02_crossbow_merge_v66: STAYS OFF, with a written reason (14:19Z 14 Dec, date -u, cloud, main fec5a422)
- This is the Crossbow MODEL SWAP: models/falcon -> assets/v66/ffx02/crossbow/crossbow_fps.tscn, a skinned merge with 51 -> 12 draws. It is not just a merge toggle; the row's own flag is this switch.
- Turning it ON changes what Costa sees on the Crossbow (model, collision via collision_path, seats). The cloud has no art to check, and the swap was never shown to Costa as the live Crossbow.
- Deciding PC row: a PC look + boarding row. Spawn the Crossbow ON vs off: look clip, pilot seat enter/exit, collision walk-around, draws (expect about 12 vs 51). If he OKs it, turn this ON together with ffx02_crossbow_fx_v66 (gauge: copy tests/v70bombardfx with NACELLE_L/R + AIRFRAME sockets).

## Go-ON / decide date (Claude1 ask 14:21Z)
- Deciding PC row CROSSBOW_SWAP_LOOK on PC main, Tue 15 Dec by 14:00Z:
  - REACH_FFX02_CROSSBOW_MERGE_V66=on + REACH_FFX02_CROSSBOW_FX_V66=on vs off, in the desert.
  - Spawn the Crossbow at a pad; 10 s orbit clip; pilot seat enter/exit x3; walk into the hull from 4 sides; draws in view.
  - PASS = Costa OKs the look, seat works 3/3, nothing walks through, draws <= live.
- ON in data in the 15 Dec cut if it passes. If Costa says no, both flags plus models/falcon and craft/falcon rows are removed Wed 16 Dec.
