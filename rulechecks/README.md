# Rule checks (12 Dec 2026): written build rules as gate checks. Fiction: a video game.
Thread "Turn build rules into gate checks". Every check was seen red once (selftest + real data, below).

| # | Rule (where it was written) | Check | Seen red on real data |
|---|---|---|---|
| 1 | New .gdextension needs its extension_list.cfg line and must load (rule 8, memory "NEW GDEXTENSION RULE") | `rule_checks.py native` (static: listed, library exists where the game looks, not inside the pck, every non-Windows DLL import beside it) + `tests/rules/native_probe.gd` (load proof: GDExtensionManager.is_extension_loaded per listed extension). reach_build `rules` stage runs both. Builds on the crash lane's smoke red on "Can't open dynamic library". | Probe: real Godot 4.7.2 + reach_soldier .so, PASS with the library, FAIL without it. Static: V69 build expected RED on the PC (rules_01 step 4a). |
| 2 | Every runner has a watchdog (rule 7, memory WATCHDOG) | `rule_checks.py watchdog <dirs>`: any script that launches the game must have a time limit that kills it (timeout / timeout= / run_one.sh / v38_godot.sh / kill-past-limit). Allow list with reasons. | V68 tools folder: 204 launchers, 7 with no limit (mini_m3_flak_sweep.sh, run_j50_gate.py, v42_baselinewrite.sh, v42_redlist.sh, v66/skin/run_pc_bench.py, run_pc_stills.py, run_units_stills.py). Linux runner: green. |
| 3+4 | PLAY_SAFE + off-identity, replaced (Costa's card 12 Dec 06:42Z) by: desert boots with no injected settings (R-T30-28) | `rule_checks.py boot`: red if any bat injects more REACH_ settings than the previous build's, or the source reads more REACH_ switches than the last count. Count only goes down. | Selftest only until the PC run (rules_01 step 4e). |
| 5 | No thread older than 24 h (rule 2), no note over 16 KB (rule 10) | `hourly/hourly_rules.py` for the coordinator's hourly check | 12 Dec 06:50Z: 7 open "blocked" threads 29-158 h old, MEMORY.md 27.8 KB. |

Install on the PC: requests/rules_01.md (after LAN-READY). Diff against the crash lane's reach_build.py: tools/REACH_BUILD_RULES.diff.

Hourly use (coordinator, cloud): save list_threads output (state working, blocked, review_ready, stopped; one file per call) and
memory_list output to files, then
  python3 -I /mnt/project-files/rulechecks/hourly/hourly_rules.py --threads t1.txt --threads t2.txt --notes notes.txt
Every RULE-RED line says what to do.
