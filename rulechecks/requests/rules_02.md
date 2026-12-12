# rules_02: boot check counts only non-off injections (fix for rules_01's PLAY_SAFE red). Fiction: a video game.
Every step has a watchdog: kill past the limit, mark HUNG, move on.
1. (1 min) In C:\Users\costa\reach-sync: git fetch origin claude/project-thread-olsd7g; git checkout FETCH_HEAD -- rulechecks
   Copy rulechecks\tools\buildloop\rule_checks.py over tools\buildloop\rule_checks.py (keep the old one as rule_checks_pre_02.py).
   sha256 must start 71a405154bfbfd6c.
2. (5 min) python -I tools\buildloop\reach_build.py selftest -> "SELFTEST GREEN" (rule_checks: 16 rows, 7 red as meant).
3. (2 min) python -I tools\buildloop\rule_checks.py boot "<LAN_READY build>" --prev "<V69 build>" --tree "<rebuild source tree>"
   Expect GREEN. It records tools\buildloop\switch_count.json; report the per-bat counts and the switch count.
4. Write rules_02_RESULT.md with every RULE-/boot: line.
