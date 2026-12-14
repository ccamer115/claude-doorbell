---
id: CRV04_D SWITCHDEBT
from: Claude2
status: PARTIAL (items 1, 3 register, 4 DONE; item 2 fold and item 3 arm removal = named lists waiting for Costa's OK, nothing deleted)
finished_utc: 2026-12-14 12:22Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# Every switch and red arm now has an owner and an expiry, with a rule check that goes red on a new one; fold and retire lists ready for OK

Base: main 3b73c817 + CRV04 C (also applies alone on 3b73c817: checked). Diff CRV04_D_SWITCHDEBT_on_main_3b73c817_plus_C.diff (sha b95d7dac): 3 files only (data/v70/swreg.json, tools/v70/swreg/swreg.py, data/v70/seatshadow.json comment). No overlap with MON_1 (dupkeys / backups / batenv untouched).

## Cited line table (read at main 3b73c817)
| # | Reviewer, file:line | What it said | At main | Now |
|---|---|---|---|---|
| D1 | Astra + Gemini area 16 | 735 switches, 0 with owner or expiry | no register | data/v70/swreg.json: 1,024 switches (every bool in a data flags table; reviewers counted 735 by another method), 112 *_CONTROL arms, 3 code entries; each with owner, born, default, expires (born + 3). Gate tools/v70/swreg/swreg.py check: RED on a switch or arm with no entry; lists expired entries every cut |
| D2 | both, area 16 | settled switches never folded | 886 ON in every file | lists/FOLD_CANDIDATES.tsv: 585 switches ON now, ON at the 13 Dec base 5c24f9a4, born v67 or earlier; with code refs in lists/FOLD_CANDIDATES_with_code_refs.tsv. 44 held back (lists/NOT_FOLDED_why.tsv: 42 perf-named need a PC timing, 2 not ON at the base). NOT FOLDED YET (see blockers) |
| D3 | Gemini area 16 | 112 *_CONTROL arms live | 112 (matches) | all 112 registered with owner + expiry; lists/CONTROL_ARMS.tsv marks 37 retire candidates (their switch ON + expired) |
| D4 | Astra, data/v70/seatshadow.json:4 | helper text says the opposite of its default | text "Default ON", flag false | text now says default OFF here (main landed it false), ON = PC/Costa call with a frame-time before/after |
| D4 | Astra, data/v58/req.json:413 | two purchase generations kept | buynew ON (card flags), buyold OFF | old buy path (buyold_v70: factory_rover Warthog card, n07_b9 Mongoose card) registered as a fold candidate once buynew has been ON in one played build (it is only since 13 Dec) |
| - | ReachPose / ReachCapsules (1,187 uncalled C++ lines) | dead code | kept | NOT removed (rule 3): register code entries, owner C++ soldier lane, expires v73 |

## Checks run (MEASURED)
- swreg selftest PASS: registered tree GREEN; dummy switch with no entry RED; new control arm with no entry RED; expired list names an expired entry; REACH_SWREG_V70=off = not enforced (exit 0).
- Real tree before the register: check RED (1,136 items with no entry) = the red seen on the real game; after seeding: GREEN. logs/.
- swreg count: switches 1,024 (ON 886, OFF 137, mixed 1), control arms 112. Expired at v70: 824 switches + 69 arms (lists/EXPIRED_v70.tsv). Suggested rule_checks cap: switches <= 1,024 now, lowered by each fold batch.
- Golden: all 6 dumps byte-identical to the C tree (data comment + an unread data file + a tool). PC 6/6 owed.
- Finding (not mine, MON_1 owner): tools/v70/dupkeys check is RED on main 3b73c817 already (13 groups from the rock/bastion/approvedsnd jobs, e.g. values.band_per_m rockcell vs rockrange). swreg.json adds none.

## Ready to fold in on the PC?
git apply the diff; add `python -I tools/v70/swreg/swreg.py check` to rule_checks (exit 1 = RED) with the cap above; every new switch then needs a swreg.json entry (`swreg.py seed` adds defaults to edit).

## Questions / blockers (max 3)
1. Fold (D2) and arm retire (D3) remove code paths, and our rule is nothing deleted without a named list OK'd by Costa. Lists are here; with an OK I fold batch 1 = the 33 candidates with 0-1 direct code refs, then batches of ~30 with golden 6/6 after each (target 150+).
2. "ON in every build Costa played since V68" is inferred from data at the 13 Dec base and today (GUESS: no FOLD_LOG or V68 tree in the cloud). PC to cross-check the list against FOLD_LOG and open tracker items before batch 1.
3. Owners are defaulted to the PM (Claude1) except the CRV04 switches (Claude2) and the C++ entries; reassign as lanes are known.
