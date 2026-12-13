# CRV17C B7 (n29): enemy wrecks bounce instead of settling: wreckdig_v70 checked on EVERY craft type, gauge per type

Base: the 5 pm stack (wreckdig_v70 = stack-check step M6 / STACK_CHECK/wreckdig_v70, on ac57a0e2 -> tip d245499c). Cloud, headless, --fixed-fps 60.

## Coverage (source)
wreckdig_v70 replaces crash.json numbers per SIZE CLASS (small / medium / large). Every crash.json craft row has a class: pelican, phantom, spirit,
longsword, gigas = medium; lich, vulture = large; sabre, seraph, banshee (+ every *banshee* id), falcon, hawk = small; any other id = _default medium.
So every craft type a wreck can be is covered by one of the three class tables. Survival's enemies: Cicada = phantom/spirit rows, Dragonfly = seraph row.

## Gauge per type (B7_wreckdig_pertype_gauge.diff: test_wreckdig.gd takes --ids=<ids>|all; run.sh + fn.sh run one process per craft row, on and red)
Why one process each: 12 craft x 3 cases in ONE process degrades after ~13 wrecks (cases stop resolving: rest -1); every row alone resolves.
Result (table.md, logs/): ON: WRECKDIG PASS on all 12 types (medium/large: 0 bounces, 0 skips, rest 2-7 s, dug 0.1-0.9 m; small <= 1 bounce).
RED (REACH_WRECKDIG_V70=off): the old bounce is seen on all 7 medium/large types (2-7 bounces, rebounds up to 16-20 m); WRECKDIG-RED PASS.
Small types: the red line says "FAIL" only because the gauge's red rule counts medium/large; the table shows the small red too (air 2 bounces / 7.3 m,
fatal 7 bounces / 16.4 m vs ON 1 / 0.8 m and 0 / 0.25 m).

## What is LEFT (measured): small craft, disabled skid (nobody aboard): 1 bounce with an 8.5 m rebound and 1 skip, ON and OFF alike
(banshee, falcon, hawk, sabre, seraph). wreckdig's small table leaves crash.json's skid skips in place. That is the "enemy Banshee/Seraph
hops when it lands disabled" case.
OPTION (B7_OPTION_small_skid_noskip.diff, data only, wreckdig.json small.skid: skip_k 0, skip_k2 0, skips_max 0): measured on sabre:
skid 0 bounces, 0.05 m, 0 skips, rest 8.75 s, slid 194 m (still ploughs on, no stick). Not applied by default: a feel call on small craft
(the gauge allows 1 small bounce by design). Recommend ON (Costa 3 Dec: wrecks dig in and stay).
