# U5 (refill 30): tier honesty. A crashing red is a FAIL; NOTRUN is its own colour (Claude2 cloud, FF3 thread, 08:35Z 15 Dec)

Base v7d (plain 40c89b29 + REVIEW_STACK_v7d_on_40c89b29.diff). Diff U5_tierhonesty_on_v7d.diff (sha 1c42fb0f; ci/v70_tier.py, ci/v70_tier.tsv, ci/verify.sh, 7 fixtures). Tools only, no switch.

## Before (P1 finding, confirmed)
- v70_tier.py:174 took the red run's judge() "fail" as the bite; judge() calls any SCRIPT ERROR / rc != 0 a FAIL, so a red that CRASHES counted as a red that bites.
- RESULT was GREEN whenever no row was bad, even with rows NOTRUN (needs not met), exit 0; verify.sh --v70 then said PASS.

## Now
- judge_red(): BITES only when the gauge itself judged FAIL (its summary FAIL/RED, or the row's red_match) and ended normally (rc 0/1). SCRIPT ERROR / Parse Error / any other rc / signal / TIMEOUT = CRASH -> row state "RED CRASH" (bad).
  A row whose off arm IS the guarded crash declares it: needs word 'redcrash' (2 rows, reasons in the tsv header: poseguard_v70 rc -6 native abort; saveblobsha_v70 prints RESULT FAIL, then restoring its damaged saves throws the errors the check prevents).
- result_colour(): GREEN only when every row ran and is OK; any NOTRUN and no bad row = "V70TIER RESULT NOTRUN", exit 3; any bad row = RED, exit 1. verify.sh --v70 prints "VERIFY: NOTRUN (...)" and exits 3 for it.

## Reds (seen failing)
- selftest: 20 fixtures GREEN (7 new red-run fixtures: clean bite, SCRIPT ERROR crash, rc 139, TIMEOUT, inert, red_match bite, declared redcrash; 4 run-colour cases).
- V70TIER_CONTROL=crashbites (pre-U5 bite rule): selftest RED (the 3 crash fixtures judged BITES). V70TIER_CONTROL=notrungreen (pre-U5 colour): selftest RED and a real run with six_hold NOTRUN prints RESULT GREEN.
- Real runs on v7d: --only rings,six_hold -> RESULT NOTRUN rc 3; --only rings -> GREEN rc 0; poseguard/saveblobsha with redcrash -> OK.

## What the new rule finds (re-judged the saved full v7d run, tier_v7d_oldrule_run.txt: 120 rows)
16 reds that "bit" only by crashing under the old rule: poseguard + saveblobsha (declared, now OK), and 14 rows whose ON arm also failed in THIS cloud rig
(SCRIPT ERROR from art missing here: instantiate on null for absent glbs; aitells, basegunsnd, craftgunsnd, deathsnd, desert_nospirit, drivetop, engoff, engoffsand,
fogdark, hawkfix, heatmap, hovernoboost, mothfx, tackey). They were already ON FAIL in this rig, so the rule does not change their colour here; in a full-art rig
(the stack tree or the PC) run the tier once with this diff: any row that turns RED CRASH there has a red that only crashes and needs a gauge fix (or a declared redcrash with a reason).
Expected cloud result from now on: NOTRUN (six_hold_v69 needs pc), never GREEN, unless run with --with pc.
