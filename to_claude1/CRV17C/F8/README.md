# CRV17C F8: "brains.gd:149-153: worker pool results read unlocked during live play; determinism diverges under load"

**Verdict: REFUTED, with a repro. There is no game change; this delivery is a gauge only.**
- **The reads are locked.** brains.gd:149-153 calls `rec.pool.take()`. In C++ that is `Pool::take` (native/reach_soldier/src/brain_core.cpp:63), which copies `done_` under `m_`. After that the main thread reads only its own copy (`ans_`, `by_id_`) through near_ids and answer_tick.
- The workers write disjoint slices of `work_`. `done_.swap(work_)`, `cur_` and `next_` swaps all happen under the same mutex, and `cur_` is never swapped while a worker is thinking on it (busy_ and pending_). No GDScript calls the pool from a WorkerThreadPool task.
- **Determinism in live play is by design.** Costa, 27 Nov (brains.gd header): "a late brain = the soldier keeps his last order", so the game never waits. brainlockstep_v66 (checks only) waits for each tick's answers, so a seed replays exactly in the golden and soldier_trace rows. Divergence under load in a live game is the ruled behaviour, not a race.

## Gauge: tests/v70brainrace/ (measured in the cloud; plain C++, because brain_core is std-only by design)
`bash tests/v70brainrace/brainrace.sh` builds the shipped brain_core.cpp with ThreadSanitizer. It runs 3 workers against a main thread that publishes and takes on every pass (400 soldiers, 3,000 passes, about 3 s).
- **As shipped: PASS.** ThreadSanitizer reports 0 data races. 3,000 takes, 2,807 with answers, 0 torn or unpublished answer sets.
- **Red (`brainrace.sh red`, Pool::take's lock_guard removed in a temp copy): FAIL.** 9 ThreadSanitizer data-race reports, the first at brain_core.cpp:90, `done_.swap(work_)` against the unlocked copy. There were also 15 torn or unpublished answer sets. This is what the finding describes, and the shipped code does not do it.
- Exact output: gauge_on_lines.txt and red_off_lines.txt.

It needs only g++ with -fsanitize=thread (in the cloud image). It does not build the Godot extension.

## Files
F8_brainrace_gauge.patch (adds tests/v70brainrace/brainrace.cpp and brainrace.sh; APPLY CHECK OK), README.md, gauge_on_lines.txt, red_off_lines.txt, SHA256.txt.
