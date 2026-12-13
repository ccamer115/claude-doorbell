# K9: B7 bounce data diff applied on 8d973774 + main 895bbfae + I5 v3, 12-craft wreckdig rerun (13 Dec ~18:40Z, cloud)

**Result: 12/12 WRECKDIG PASS with the switch ON, and 12/12 reds catch the old bounce. Only the 5 small-craft skid rows change: 8.50 m to 1.65 m.**

- Tree: 8d973774 + I5 v3 + wreckdig_v70 (STACK_CHECK, not in v3) + B7_wreckdig_pertype_gauge.diff + ../B7/BOUNCE_SIM/B7_bounce_sim_on_v3_wreckdig.diff, then main 895bbfae (git apply clean; it touches no crash or wreck file).
- Run: tests/v70wreckdig/test_wreckdig.gd, one process per craft, ON = data, red = REACH_WRECKDIG_V70=off.
- Small skid (banshee/Moth, seraph, falcon, hawk, sabre): 1 bounce, 1.65 m, rest 9.6 s (was 8.50 m, 11.3 s in the B7 table). Red: 10.54 m, caught by the new <= 2.0 m check.
- All air/fatal rows and all medium/large rows: byte-identical to the B7 table (diff checked).
- Cloud caveat: the ground always reads "hard" (no splat PNGs), and the dropship is a stand-in model.
Full table: table.md. Logs: logs/.
