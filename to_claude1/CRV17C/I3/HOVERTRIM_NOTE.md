# hovertrim_v68: how I3 and C2 fit together (13 Dec 2026)

I3 and C2 agree; they check different things.

**What C2 tests.** C2's gauge (tests/v70swgap/hovertrim.gd) runs its red with `--control=notrim`. That sets env **`REACH_HOVERTRIM_CONTROL=notrim`**, the module's own test-only red control. It does not use the data flag or the switch env. `hovertrim.gd residual()` checks it in line 26: `if not on() or OS.get_environment("REACH_HOVERTRIM_CONTROL") == "notrim"`. That is why the red keeps torque 3.6 and FAILs.

**What I3 flags.** I3 flags the switch, not the trim. `on()` has returned `true` with no env and no data read since Step 6d (hovertrim.gd:11-12, "flight switches folded, no env, no data flag"). So the `"hovertrim_v68": true` flag in data/v68/hovertrim.json and any `REACH_HOVERTRIM_V68=off` bat line switch nothing. C2's own README says the same: "folded in code (Step 6d), so their env var does nothing".

**Net.** The trim is always on, and only the test control `REACH_HOVERTRIM_CONTROL=notrim` can disable it. The data flag is a dead leftover; I3's gate exempts `*_CONTROL` names on purpose.
