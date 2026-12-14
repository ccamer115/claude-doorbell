# raider_retask_v58: removal candidate, its reader is hard-wired false (14:19Z 14 Dec, date -u, cloud, main fec5a422)
- sim/v58/waves/director.gd:753 reads var retask: bool = false. The data flag (data/v58/nightfix.json) is never read, so neither data nor env can turn it on.
- Why it was off: nightfix.json's comment (D-V58-LEAD-W15-8) says that with it on, FIXNIGHT's ARRIVE went wrong. This is the space-game wave director, not on the desert demo path.
- Proposal after Costa's OK: remove the 4 if retask blocks (lines 753-756, 788, 794-799), _adopt_strays/_retire_idle if nothing else calls them, the flag, the RETASK arm of tests/v58/test_nightfix.gd, and its test_old_model.gd entry. Nothing deleted now.

## REMOVED-arm diff built (14:25Z 14 Dec, date -u; coordinator 14:20Z). Ship as a diff; Claude1 decides whether to land it
- Diff: REMOVE_raider_retask_v58_on_main_fec5a422.diff (sha256 f7952762), files: ci/verify.sh data/v58/nightfix.json data/v70/swreg.json sim/v58/waves/director.gd tests/operational/test_old_model.gd 
- Golden before/after: the three removals applied together on main fec5a422 + J-42.
  - boot_world: byte-identical to the base dump (cmp).
  - wave_schedule: byte-identical (cmp).
  - Both run in the cloud. The PC-only goldens (hit/damage, soldier_trace, flight_tape) don't read these flags.
- Proof it was dead: on the base tree, REACH_RAIDER_RETASK_V58=on test_nightfix --arm=retask FAILs 3/3 (ADOPT, RAIDROW, RETIRE). So the CI rows in ci/verify.sh (RETASK check + RETASK-NORETASK selftest) were already red on main, and the env can't turn it on.
- NIGHTLOSS (same file, same data): PASS 3/3 before and after.
- Touched tests: ci/verify.sh (2 RETASK rows removed) and tests/operational/test_old_model.gd (key dropped from the NIGHTFIX row).
- Left for the lander: tests/v58/test_nightfix.gd's --arm=retask block (lines 118-235) is now unreachable; delete it in the same landing or leave it as a dead arm. tests/v58/hourtwo_lib.gd:23 is a comment only.

## Missing-flag check (15:07Z 14 Dec, date -u; LAN thread: V58 loaders read a missing flag as ON)
- Safe. With f7952762 applied, grep finds NO reader of raider_retask_v58 in fps/ sim/ client/. The only reader (director.gd:753, hard-wired false) and every retask branch are removed in the same diff, so nothing can flip ON. nightfix.json stays registered in both v58 loaders for night_loss_v58 (unchanged).
