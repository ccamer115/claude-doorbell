# ffx02_crossbow_fx_v66: STAYS OFF for now, with a written reason (14:19Z 14 Dec, date -u, cloud, main fec5a422)
- Not dead: loader.craft('falcon') reads it through the row's "flag" field (fps/v66/ffx02/loader.gd:50).
- It can't work on the live Crossbow model. Its sockets json (assets/v66/ffx02/sockets/crossbow.json) hangs the FX under NACELLE_L/R and AIRFRAME. The live Falcon's collision json (assets/v66/craftw1/falcon-collision.json) names none of those, while the Longsword's does name its FX_THRUST_L/R. Only the FFX-02 Crossbow model (ffx02_crossbow_merge_v66) carries them. If turned ON alone, build() returns false and nothing is built.
- Deciding PC row: the same as ffx02_crossbow_merge_v66 (the look of the Crossbow model swap). Both go ON together once Costa OKs the FFX-02 Crossbow model.

## Go-ON / decide date (Claude1 ask 14:21Z)
- Same row and date as ffx02_crossbow_merge_v66: CROSSBOW_SWAP_LOOK, Tue 15 Dec by 14:00Z. ON together in the 15 Dec cut if it passes, removed together Wed 16 Dec if not.
- Before ON, also add a gauge: tests/v70bombardfx copied for falcon, sockets NACELLE_L/R + AIRFRAME.
