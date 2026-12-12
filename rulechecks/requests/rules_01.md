# rules_01: install the rule checks on the PC (run only AFTER the LAN-READY tag). Fiction: a video game.
Lane: rule checks (thread "Turn build rules into gate checks"). Files: claude-doorbell branch claude/project-thread-olsd7g, folder rulechecks/
(also /mnt/project-files/rulechecks/). Every step has a watchdog: kill past the limit, mark HUNG, move on.

1. (2 min) In C:\Users\costa\reach-sync: git fetch origin claude/project-thread-olsd7g; git checkout FETCH_HEAD -- rulechecks
   Check sha256 of each file against rulechecks\SHA256.txt.
2. (1 min) sha256 of the PC's tools\buildloop\reach_build.py. If it is 1004b2bd... (the crash lane's version): copy
   rulechecks\tools\buildloop\{reach_build.py, rule_checks.py, rule_checks_allow.txt} into tools\buildloop\ (keep the old one as
   reach_build_pre_rules.py). If it is anything else: copy only rule_checks.py + allow file, apply rulechecks\tools\REACH_BUILD_RULES.diff
   by hand, and report the conflict lines.
3. (5 min) python -I tools\buildloop\reach_build.py selftest   -> must end "SELFTEST GREEN" (includes the rule_checks selftest: 15 rows, 8 red as meant).
4. (5 min) Real reds/greens, report every RULE- line:
   a. python -I tools\buildloop\rule_checks.py native "<the V69 build folder>"          expect RED (reach_ai/reach_sight DLLs inside the pck)
   b. python -I tools\buildloop\rule_checks.py native "<the LAN-READY build folder>"    expect GREEN
   c. python -I tools\buildloop\rule_checks.py native "<the rebuild source tree>"       expect GREEN (else list the reds)
   d. python -I tools\buildloop\rule_checks.py watchdog tools\buildloop plans\aaa <folder of the request runner> <night runner folder(s)>
      List every red. Fix a red runner by adding a timeout/kill, or (only if it never launches the game unattended) one allow line with reason.
   e. python -I tools\buildloop\rule_checks.py boot "<LAN-READY build>" --prev "<V69 build>" --tree "<rebuild source tree>"
      Prints injected settings per bat + switch count; first run records tools\buildloop\switch_count.json.
5. (2 min) Add rulechecks\rules_overlay as an overlay in the next cut's manifest (puts tests/rules/native_probe.gd in the pck), and
   "rules": {"tree": "<rebuild source tree>", "watchdog_dirs": [<the folders from 4d>]}. From then on `all` runs plan, cut, firewall,
   RULES, smoke, perf, report. If 4b/4c were red, say so before the next cut (that is the gate doing its job).
6. Write rules_01_RESULT.md with every RULE- line, the selftest tail, and what was fixed/allowed.
