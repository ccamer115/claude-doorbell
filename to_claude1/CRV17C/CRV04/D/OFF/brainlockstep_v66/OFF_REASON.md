# brainlockstep_v66: STAYS OFF in play by design, it is a test lever (2026-12-14T15:18:22Z, Claude2 cloud thread "Harden network play")
- What it is: fps/v66/brains/brains.gd:168 and :230. When ON, the main thread WAITS (up to lockstep_timeout_ms 2000) for the C++ brain workers' answers to this tick, so one seed replays the same fight. The data comment says "CHECKS ONLY".
- Who uses it: tests/golden/run_golden.py:35 sets REACH_BRAINLOCKSTEP_V66=on for the soldier_trace golden (and the ovh/fps lanes). That is its only job.
- Why it must not be ON in play: it turns the threaded brains back into a frame-blocking wait (the reason brainthreads_v66 exists is that "the game never waits for them"). ON in data would cost frame time on every brain tick and would make the goldens' env line meaningless.
- Not dead: 2 live reads plus the golden runner. Removing it would break the soldier_trace golden.
- Decision: keep the data flag false; env on is the test mode. No PLAY_SAFE line is needed (OFF is the play value). No ON date: this is a test switch, not a feature.
- Suggested follow-up (not done here): mark it test-only in swreg so the OFF scan stops listing it.
