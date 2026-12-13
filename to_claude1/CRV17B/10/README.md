# CRV17B item 10 / CRV17C I10: warm the pooled survival craft's own shaders at load (poolwarm_v70) (Claude2, cloud, 13 Dec 2026 ~18:10Z)
Fiction: a video game.

## Status: patch + wiring gauge delivered, switch OFF in data. The shader count is NOT re-measured: the laptop's job (steps below).
- **I10 rule:** "patch only if the count is exact and the load cost is under 0.3 s". I could not get an exact count in the cloud, so the switch ships **OFF** (data/v70/crv17b_c2.json `poolwarm_v70: false`; the I5 v3 stack had it `true` with no code behind it). Turn it ON after the laptop rows below pass.
- **Cloud attempt (measured):** the death_01 method (Xvfb + Mesa `MESA_GLSL=dump`, probe_ship_death `cicada fatal base`) on 8d973774 plus the stack, with the Cicada R5 art copied in. Three runs (A, A2 with Cicada art, A3 alone with no other load) all ended `A19 INVALID ... watchdog` at 25 min: **WFXWARM never reported done**. The death_01 runs, made on a tree with the full art, finished WFXWARM in 220-250 s. Here each run logs about 1,500 `light_energy on Nil` and about 500 `position on Nil` script errors from missing art nodes. With those, the warm queue never drains, so the probe never reaches the arrival. PROGRAMS_TOTAL before the watchdog: 263 / 297 (death_01 with art: 749-761). Notes in logs/cloud_baseline_A3_notes.txt.

## The patch (`10_poolwarm_v70_on_v3.diff`, on top of I5 v3; J6 is not needed)
- Cause (death_01, not re-measured): pooled survival craft sit hidden at their pool slots until their first launch. WfxWarm `_bury69` draws one copy of each survival craft model, but with the wreck-fade's alpha copies of its materials, which is a different program. The Compatibility renderer keys a program on the shader AND on the lights touching the object: none, omni, spot, or omni+spot. So the first arrival in the lit firebase builds the craft's own programs in-frame (Cicada 14, Dragonfly 17).
- `fps/v70/c2b/poolwarm.gd` (new): `warm()` is called from `_bury69` (behind the load screen, 25 m under the sand, in view). It draws each survival craft model again with its OWN materials, in 4 copies 40 m apart: unlit, beside a black zero-energy omni light, beside a black zero-energy spot, and beside both. The copies and lights go into WfxWarm's `buried69` list and are freed with it. The materials are the model's own resources, so the built programs stay.
- `fps/v66/wfxwarm/warm.gd`: one line after the fade-copy loop. Off: `warm()` returns [] and nothing is drawn (OFF-identical).
- Load cost: 4 x (number of survival craft types) model instances for the length of the bury window. Not measured.

## Checks (cloud)
- Wiring gauge `tests/v70poolwarm/g_poolwarm.gd` (headless; it draws but builds no shader): with REACH_POOLWARM_V70=on, **PASS**: 2 models give 8 copies, 4 omni and 4 spot lights, all black, own opaque materials (logs/gauge_on.log). **Red: data default OFF -> FAIL**, 0 copies, rc 1 (logs/gauge_default_off_red.log).
- `--check-only`: both changed .gd files OK.

## Owed on the laptop (art + GPU), before turning it ON
1. **Exact count**, where Mesa is available (the cloud with a full-art tree, as death_01 did): `xraw.sh <tree> A 'SURVIVAL .*LAUNCH' res://tests/v66crash/probe_ship_death.gd cicada fatal base`, then the same with `REACH_POOLWARM_V70=on`. Compare the PROGRAMS lines between the first Cicada LAUNCH and its arrival (A19 FIRE): the base should be about 14; ON should be 0. Repeat with `dragonfly` (about 17 to 0).
2. **On the laptop/PC GPU** (no Mesa counter): the same probe windowed, ON vs OFF. Compare the A19 LONG frame at the first arrival, plus the load cost: WFXWARM `done in N ms` ON minus OFF must be **under 300 ms**.
3. If both pass: set `poolwarm_v70` true in data/v70/crv17b_c2.json (one line).
