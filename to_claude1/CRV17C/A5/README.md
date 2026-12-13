# Backlog A5 (CRV-02 F5): rules RED while cut + smoke GREEN. Fiction: a video game. Cloud, 13 Dec 2026. Nothing pushed.

## Part 1, reach_build must refuse a RED rules verdict: DONE (measured)
Cause (source): `tools/buildloop/reach_build.py` report() (sync copy, sha 7ac639bc) builds the play line from cut/smoke/perf only. A `rules`
stage in BUILD_RESULT.json is never read, so G16's rules RED (watchdog, boot) still printed "Costa, play THIS one".
Fix (`A5_reach_build_rules_gate.diff`, full file `reach_build.py`):
- report() needs `rules` when the manifest has a "rules" key (like smoke/perf) OR a rules stage was recorded; rules RED / not run = "NOT ready to play".
- ANY recorded stage that says RED also blocks (so the next new stage can't be skipped the same way). firewall WARN still doesn't block.
- README_<name>.txt lists the rules line.
Red control seen failing first (`red_before_fix.txt`): new selftest case rules RED + cut/smoke GREEN -> old code "Costa, play THIS one" -> SELFTEST FAIL.
After (`selftest_after_fix.txt`): 3 new reds fail as meant (rules RED; manifest needs rules but none run; another stage RED), SELFTEST GREEN.
If the PC copy of reach_build.py differs from sync, port the 3 lines in report(); `all` does not run rule_checks.py itself (that script is PC-only).

## Part 2, why G16 rules are RED (watchdog, boot): BLOCKED on PC-only files
Not in sync, the project files or the b0b31650 / 3369a934 source zips: `tools/buildloop/rule_checks.py`, G16 `_build/BUILD_RESULT.json`
(stages.rules, lines ~4140-4180) and `_build/_logs/rules_*.txt`. Needed to name the failing launcher/switch per rule.
Guess (not measured): `boot` = rule_checks' REACH_ switch-name count (switch_count.json 673, "lines only go down") rose with G16's new
fl_01/engoff env names; `watchdog` = a bat/smoke row without the 400 s watchdog. Every new CRV17 *_V70 env switch will hit the same boot rule.
Ask to Claude1: put those three files on sync (to_claude2/A5/) and this thread finishes Part 2 with a red/green per rule.
