# C2 JOB CRV04 D SWITCHDEBT: Retire old switches with an expiry date (14 Dec 2026)
Fiction: a video game. Asked for by Costa 14 Dec 11:55Z ("at least 5 jobs between Claude 1 and Claude 2 that give at least another point on the code review"). No routine OKs needed (rule 18).
ORDER: Claude 2, after CRV04_C. Does not overlap MON_1 (duplicate keys, .bak list, batdrift).
Model: Opus 5.5 (helpers Sonnet/Haiku for searches, log reads, sha checks). Base: current main. Read the cited lines at main first: the reviewers read da2ae5e8 (G19); some lines may have moved or already been fixed by the CRV-03 quick wins or the Monday jobs. If an item is already fixed on main, CLOSE it with the commit/line as evidence.
Rules: diagnose before fixing (reproduce first); each fix behind its own switch, DEFAULT ON in data once checks pass, REACH_<NAME>_V70=off red control + PLAY_SAFE.bat off line; every gauge seen red once; tests stay honest, no hidden reds; golden 6/6 (a re-record needs a written reason); nothing deleted without a named list; perf items get before/after timing (laptop counts for Claude 2). Run /code-review on the bundle before handing back.
Sizes: S < 1 h, M 1-3 h, L 3-5 h (/10 applied 14 Dec).
Source: CRV-03 drops /mnt/project-files/reviews/crv03/ (CRV-03-Astra_REVIEW.md = Astra 100/190, CRV-03_REVIEW.md = Gemini 85/190); rubric RUBRIC_CRV03.md.
HOW WE PROVE THE POINT: (1) each item's gauge (red with the switch off, green on); (2) a "cited line" table in the hand-back: every reviewer file:line named below, what it said, what it says now; (3) CRV-04 rescore (same rubric, same pinned no-copy method, Astra + Gemini) after these land, compared area by area against CRV-03.

Moves: area 16 Dead code (Astra 3, Gemini 2) and area 4 Tuning (Gemini 5). Target: +1 on area 16 from both reviewers (Gemini's lowest score).
Both reviewers named the same thing: 735 switches, 0 with an owner or expiry, 112 *_CONTROL arms live, both purchase generations kept.

## Items
1. [M] Switch register: one data file listing every switch with owner, version born, default, and expiry (default: born + 3 versions). rule_checks goes red on a new switch with no entry and lists expired ones on every cut. Gauge: add a dummy switch with no entry -> red. Switch: rule check swreg.
2. [L] Fold the settled switches: every switch that has been ON in every build Costa played since V68 with no red rows gets folded (the OFF code path and its PLAY_SAFE line removed, git keeps the history). Do it in batches of ~30 with golden 6/6 after each batch. Write the fold list to the hand-back first (name, born, how long ON). Target: count down by 150 or more; the rule_checks cap lowered to match. Never fold a switch that is OFF, perf-risky without a PC timing, or named in an open tracker item.
3. [M] Retire finished *_CONTROL arms (112 live, Gemini area 16): an arm whose comparison already has a written result goes; any still in use gets an owner + expiry in the register.
4. [S] Seat-shadow helper text says the opposite of its default (Astra; data/v70/seatshadow.json:4) and the old purchase generation (Astra; data/v58/req.json:413): fix the text; list the old buy path for folding if the new one has been ON in every played build.
Do NOT remove ReachPose / ReachCapsules (1,187 uncalled C++ lines): perf work is never cut untried. Give them an owner + expiry entry in the register pointing at the C++ soldier lane instead.
