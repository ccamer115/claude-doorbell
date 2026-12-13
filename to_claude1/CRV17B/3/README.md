# CRV17B item 3: mergecap_v70 (CrowdV66 capture merges capped per frame). Fiction: a video game.
Base: main 8d973774 + CRV17 stack (3, 5, 6, 8, 9 default-ON versions). This patch touches crowd.gd after CRV17 item 3's line, so **apply CRV17/3 first**. Godot 4.7.2 Linux headless, cloud. Nothing pushed.
Switch **mergecap_v70**: default ON in `data/v70/mergecap.json` (values.merges_per_frame 1, a guess); env `REACH_MERGECAP_V70=off` wins (PLAY_SAFE.bat). Reader `fps/v70/mergecap/mergecap.gd`.

## Diagnosis (read in code)
CrowdV66 captures a soldier's posed model with `_merge()` (+ `_skin_cpu()` for skinned bodies: a GDScript loop over every vertex x 4-8 bone weights). There are three capture paths:
1. a new pool's frozen pose, in `take()` the first time a far soldier of a new type|look|gun is seen. **Uncapped.**
2. near walkers, `_learn_walk()` from `take()`'s near branch. **Uncapped**, one per walker that hits a bin start.
3. far learners, `_learn_far()`. Already capped at one capture a frame (S3 FPS `_merge_f`).
A wave of new types arriving far away (survival drops, mixed guns/looks) runs path 1 for every new pool in the same frame. Measured below with stand-ins: 12 captures in one frame.

## Fix
With the switch on, one shared budget a frame (`_mc_take()`) covers all three paths. A refused new pool: that soldier draws his own model this frame and is tried again next frame. A refused walk bin is tried at the next bin start. Path 3's own cap stays.

## Gauge `tests/v70mergecap/mergecap.gd` (measured)
| Row | ON (env unset, data default) | red (env =off) |
|---|---|---|
| NEWPOOLS: 12 new far types in one frame | 1 capture a frame for 12 frames, all 12 pools by frame 12, PASS | **12 in frame 1, FAIL** |
| NEAR: 4 near walkers + 6 new far pools in one frame | 1, PASS | **6, FAIL** |
ON `MERGECAP RESULT PASS` exit 0; red `FAIL NEWPOOLS NEAR` exit 1.
Not measured: the ms of one real skinned capture (needs the real soldier art; the PC's frame log would show the spike gone). Cost of the fix: a new far pool can appear up to N frames late (N = pools waiting), drawn by its own model meanwhile.
