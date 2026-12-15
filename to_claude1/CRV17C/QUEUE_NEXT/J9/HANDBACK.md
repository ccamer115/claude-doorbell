# J9 (refill 20, RESCORE_v7b fix 8): brain miss by tick, survival preset from data not CPU name, per-run seed logged (15 Dec ~05:20Z, cloud)

Three switches, all ON, each with a PLAY_SAFE off line, a gauge and a red.
- Diff: j9_brainmisstick_profilepin_seedlog_on_11273cdc_v7a_jolt71.diff (sha256 d5049f3b9090), 13 files, +412/-5.
  - Base: 11273cdc+v7a with JOLT71 applied. It also applies clean on v7a+v7b+JOLT71 (checked).
  - The swreg hunk adds only the 3 new entries. The diff doesn't touch the JOLT71 files.
- PLAY_SAFE lines: PLAY_SAFE_add.txt.
- Laptop: add LAPTOP_BAT_add.txt to the laptop's bats (see 2).

## 1. brainmisstick_v70 (brains.gd:79-92, the 3 ms wall-clock miss)
- Before: on each publish tick the soldiers took the previous publish's answers, but waited at most 3 ms (brainmiss_v70). A slower machine "missed" and kept the old set, so which set a soldier acted on depended on machine speed.
- On: the set is decided by the tick alone, always exactly the previous publish (publish_every ticks, 50 ms old). The workers are long done, so the wait is about 0.
- Only a stuck pool, still not done after tick_fault_ms (100, data/v66/brains.json), counts as a miss. The soldiers then keep their set, as brainmiss did.
- No C++ change and no DLL rebuild.
- Gauge tests/v70brainmisstick/g_brainmisstick.gd, with stand-in pools for a quiet machine and a busy one (set done 8 ms into the wait):

  | check | ON | Red (REACH_BRAINMISSTICK_V70=off) |
  |---|---|---|
  | SAME: identical set sequence on both machines, always the previous publish | PASS | FAIL (busy machine missed every set) |
  | QUICK: quiet machine max wait | 0.01 ms | - |
  | STUCK: never-done set is a counted miss, nothing older taken | waited 100 ms | - |

- tests/v70brainmiss now pins REACH_BRAINMISSTICK_V70=off so it keeps checking the 3 ms path. Still PASS.
- Real worker pool: tests/v70replay/replay_gauge.py PASS ON (3 runs at once + 2 hogs, same fight sha 17112d9cfa0e, 16 kills).
  - Honest note: the off arm also PASSED, even with 4 runs + 8 hogs. In the cloud the 3 ms cap never actually missed, because the set is 50 ms old.
  - So the fix closes a speed-dependent path that only a badly overloaded host hits. The cost: on such a host a frame can now wait up to 100 ms (was 3 ms) before it gives up.
  - PC row owed: AIBUDGET 200, worst on_tick ms and fixlag_misses, ON vs off.

## 2. profilepin_v70 (surv.gd:944-952, the preset picked by CPU name)
- Before: surv.is_laptop() treated any CPU name containing "5900HX" as the laptop. That flips cap_alive 80/40, the wavebudget heavies and the survadmit ceiling, so the same build gave a different wave on another machine.
- On: the CPU name is never read. Env REACH_SURVIVAL_PROFILE=laptop|default still wins; otherwise data/v70/profilepin.json values.profile ("default" = the PC preset). This matches Costa's 01:22Z ruling, "Every game should get the same fixed waves", with a preset per machine.
- **Laptop effect:** without the env line the laptop now gets the PC preset (cap 80). Add LAPTOP_BAT_add.txt (`set "REACH_SURVIVAL_PROFILE=laptop"`) to the laptop's bats to keep its preset.
- Gauge tests/v70profilepin/g_profilepin.gd calls the real is_laptop() with stand-in CPU names. 4/4 PASS: SAME, NOCPU, ENV, DATA.
- Red =off: SAME and NOCPU FAIL (5900HX = laptop, desktop = default; 2 CPU reads).

## 3. seedlog_v70 (no per-run seed)
- On:
  - The soldier director prints one line on its first step: `RUNSEED_V70 seed=<seed_used> src=env|data|set|reset global=<fps3drec seed or unset>`.
  - Env REACH_RUN_SEED=<int> replays a seed without a data edit.
  - REACH_RUN_SEED is a new name, so REACH_SEED (base guns, fps3drec) and every existing run are unchanged.
  - Goldens scrub REACH_*, so goldens are untouched.
- Gauge tests/v70seedlog/g_seedlog.gd uses the real director (lib.gd world). PASS:
  - ENV: seed 4242 used and rng seeded.
  - LINE: `RUNSEED_V70 seed=4242 src=env global=unset`.
  - ONCE: one line in 6 steps.
- Red =off: ENV and LINE FAIL (data seed 20261104, no line).

## Gates (cloud, 11273cdc+v7a+JOLT71+J9)
- swreg GREEN, dupkeys GREEN, warnscan GREEN (0 new).
- playsafe GREEN: 245 switches, the 3 new ones OK, using the v7c bat plus PLAY_SAFE_add.txt.
- hdr GREEN after `v70hdr.py write`. That also refreshed the joltbody/goldenengine headers; those changes are not in this diff, so the stack's hdr write picks them up.
- Logs are in logs/: bmt/pp/sl on and red, rp_on/rp_off for the replay gauge.
