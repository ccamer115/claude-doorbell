# CRV-05 risk 7: "The same wave changes with host rendering cost". Options for Costa (Claude2, 15 Dec ~01:30Z)

**What happens now** (fps/v67/survival/surv.gd:609-627, data/v67/survival_waves.json governor + heavy_reserve). At each endless cycle the host measures its own frame time and draw count:
- Under 14 ms and 950 draws: all the Dragonflies and Titan Beetles the ramp asks for come (e.g. 10 + 10 at 21 min).
- Over either line, the governor "holds", and the heavies only fill reserved slots. At 16 ms the reviewer's case gets 8 + 7.

So the same game on a faster PC, or with a lighter view, gets a harder wave. This was your perf guard from 3 Dec (pkg_3i). The reviewer scores it under **Determinism 5/10**, which it shares with risk 5 (brain deadlines) and risk 10 (replay seed).

The gauge numbers below are guesses, not measured.

| | Option | What the player sees | Perf risk | Score effect (guess) |
|---|---|---|---|---|
| **A ★** | **Fixed budget per preset.** Room is decided from the plan, not the clock: alive soldiers + heavies busy vs a budget in data per preset (PC / laptop, picked once at start; LAN uses the host's preset). Frame time and draws are still logged every cycle, but they decide nothing. | Same commands give the same wave on any PC. The ramp feels the same every run. | On a slow machine the heavies still come, so frames can dip. Covered by the preset: the laptop preset's budget is lower, and the PC row C1/C2 numbers set the PC budget. | Determinism 5 → 6, and to about 7 once risks 5 and 10 land. Performance unchanged at 6. Removes one finding outright. |
| B | **Measure once, then lock.** The frame/draw governor runs only in the first 2 cycles, picks a tier (full / reserve), and keeps it for the rest of the run. The pick is logged and sent to joiners. | Steady within a run. Different PCs can still get different waves. | Low: a slow PC still gets the lighter tier. | Determinism +0 to +0.5. The reviewer can still say "render load decides the wave", only less often. |
| C | **Keep it, explain it.** Keep the frame-time governor as a deliberate perf guard: add a one-line log of each decision (ms, draws, sent), replicate it, and document it as intended. | No change. | None. | +0. The finding stands. A written reason only helps the reviewer's "upkeep" read a little. |

**My pick: A.** It is the only option that closes the finding. The perf guard is kept, but set once per machine class instead of every minute.

Cost: a small switch, wavebudget_v70 (ON, with a PLAY_SAFE line that brings back today's governor), about 1 h with its gauge. The gauge shows the same cycle at 13 ms and at 16 ms giving the same heavies. Its red (governor back) gives 10+10 vs 8+7.

One PC row is needed to set the PC budget: the survival host at 21 min, fps p50/p99 with the budget's maximum alive.

**Your call:** A, B or C. If A, should the PC budget be the 10 + 10 full ramp (today's PC result at under 14 ms), or a lower number?
