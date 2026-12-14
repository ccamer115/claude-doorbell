# feelrange_v64: STAYS OFF in play by design, it is a demo/test mode (2026-12-14T15:35:24Z, Claude2 cloud thread "Harden network play")
- What it is: V64 FEEL1 firing range. When ON, the Kerel garrison board drops its defending posts (fps/v62/kerel_garrison/garrison.gd:51 control_no_posts = true) and spawns the range targets (garrison.gd:117 feel_range.gd). feel_director.gd:468 also changes the incoming fire for the range summary. data/v64/feel/feel.json labels it "demo firing range ... (default OFF)".
- Why it must not be ON in data: it would replace a real Kerel garrison fight with a target range, for every player. It is a tuning tool (the FEEL1 range reads hit feel without return fire), not a feature.
- Not dead: 3 code reads and the FEEL1 passive gauge (tests/v64/feel1/feelpassive.py sets REACH_FEELRANGE_V64).
- Decision: data stays false; env REACH_FEELRANGE_V64=on is the range. No PLAY_SAFE line is needed (OFF is the play value). No ON date: test mode.
- Suggested follow-up (not done here): mark it test-only in swreg so the OFF scan stops listing it (same as brainlockstep_v66).
