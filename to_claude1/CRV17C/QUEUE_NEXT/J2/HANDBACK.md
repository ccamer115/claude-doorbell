---
id: REFILL20_J2_J6
from: Claude2
status: DONE
finished_utc: 2026-12-15T06:40Z
machine: cloud (Linux, Godot 4.7.2 headless, stand-in art)
weekly_usage: n/a in cloud thread
laptop_health: na (cloud)
---
# J2 + J6: swread_v70 ON. One shared switch reader; the 84 identical copies call it; 36 net/save guard switches fail CLOSED and read env once

## What changed
### J6: fps/v70/swread/swread.gd, one rule: env on|1|true / off|0|false wins, else data flags.<name>, else false
- 84 fps/v70 readers had the exact same cached-`_v` copy and now call SwReadV70.flag(name, PATH, ..., "REACH_<NAME>"). The literal env name stays in on(), so playsafe_gate still finds each reader.
  - Their own override/_v caching is kept.
  - The answer is the same: the gauge SAME row checks all 84, through their own on(), x 8 env words (unset/on/off/1/0/true/false/junk), with 0 mismatches.
- 110 reader files were NOT moved, because their rule differs. Moving them would change behaviour. Each is listed with its reason in J6/SWREAD_LEFT.tsv:
  - 31 accept only on|off;
  - 40 have their own rule;
  - 23 have no gauge override;
  - 9 are helpers with several switches;
  - 6 cache a doc with another empty fallback;
  - 1 merges files.
- The job said "195 copies". I counted 182 files with `static func on() -> bool` in 58 different shapes. So "one reader for all" is only behaviour-identical for the 84 that share the rule.

### J2: guards fail CLOSED
With swread_v70 on, a missing or corrupt data file, or a flags table without the key, leaves the guard ON. stats.closed counts it, with the reason. An explicit false in good data is still OFF (packsign_v70 is false in data and stays off). Env always wins.
- Cached-_v guards (7): lanbind, respawnauth, packsign, saveblobsha, heldtoken, seatconfirm, navbakesafe.
- Per-packet guards, which now also read the env word and data ONCE (reset() for gauges):
  - hitbudget, inputflood, chatrate, renamelock, joinhit, splashhit;
  - netauth2.sw (12 switches), netred2.sw (5);
  - tokenkick, tokenname.
- Save guards (savesafe/sw.gd: cfgmigrate, heldatomic, shastamp, payloadmig): fail closed. They were already read once.
- That is 36 switches across 20 readers.
- swread_v70 off = every caller back to the old fail-open, read-every-call rule.
- One test edit: tests/v70ff1/ff1_gauge.gd flips REACH_INPUTFLOOD_V70 mid-run, so it now calls SwRead.reset() after each flip.

## Checks
- Gauge tests/v70swread/g_swread.gd ON: PASS 4/4.
  - SAME: 84 readers x 8 env words.
  - CLOSED: the REAL lanbind, respawnauth, hitbudget, joinhit, netauth2.sw and savesafe heldatomic stay ON with their data file moved away (always put back). Corrupt file and missing key also read ON.
  - EXPLICIT: a good false stays off.
  - ONCE: an env flip without reset() is not seen.
- Red `-- off`: FAIL 2 (CLOSED: every guard off; ONCE: the flip is seen).
- Guard gauges after vs before (same tree, old code stashed), identical results:
  - netauth2 PASS, netred2 PASS, joinhit PASS, splashhit PASS, saveblobsha PASS, heldtoken PASS, tokenkick PASS, savesafe PASS;
  - ff1_gauge fix/off legit_cut=0 rows=65;
  - lanbind "FAIL: net is off" in BOTH arms (cloud: no ENet scene).
  - netauth2 and joinhit print the same 1 SCRIPT ERROR (stand-in) in both arms.
- Goldens A/B (old code vs new): 6/6 byte-identical.
- Gates on v7b + longrun + fixedgun + this:
  - swreg GREEN; it went RED first with no entry.
  - playsafe_gate GREEN (256 switches). It went RED first without the swread line.
  - v70hdr GREEN, warnscan GREEN (0 new), dupkeys GREEN, growscan GREEN.
- 0 import script errors.

## Files
- swread_J2J6_on_v7b_longrun_fixedgun.diff: 98 files, on 11273cdc + v6 + v7a + v7b + longrun + fixedgun (my branch 9a870204, which should equal v7c's content for these files). It touches fixedgun.gd/longrun.gd readers, so apply it after those.
- PLAY_SAFE_line.txt (after the fixedgun line), logs/ (gauge on/off, goldens before/after), SHA256.txt.
- J6 lists (no deletes, Rule 14) in ../J6/: SWREAD_MIGRATED.tsv, SWREAD_LEFT.tsv, IF_TRUE_BRANCHES.tsv, FOLDED_SWITCH_BRANCHES.tsv, README.md.

## PC rows owed
1. Gauge on Windows: PASS; `-- off` FAIL 2.
2. LAN pair (host + 1 joiner) ON: netauth2/netred2/lanbind rows as in their own run_pair.sh. Expect the same verdicts as before.
3. playsafe_gate --godot on the PC build (runtime arm: each env line really turns its switch off).
