# CRV17C N01/N02 v2: the fly-in Costa played at 09:59 ET (Claude2 cloud, 13 Dec 18:43Z). Fiction: a video game.
Tree: 8d973774 + main 895bbfae + I5 v3. Cloud: flat ground, no art, no GPU. The fog numbers below are worked out from the game's live fog setting, not seen on screen.
The PC's refused seat entry is forced with a test-only hook (tools/scratch_force_direct_hook.diff, env C2_FORCE_DIRECT=1). It is not for the build.

## Short answers
1. **Far: yes, that's the data. Not high: it's the fog, not the height.** "8150 m from the pad" is start_dist_m 9,000, pulled in to stay 300 m inside the battle line (data/v69/flyin.json, v1.2). The start really is 6,929-7,000 m up.
   The desert fog (deslight_v66, exponential, density 0.00042/m, also covers the sky) leaves **95% fog straight down and 99% toward the pad** at the start. From 7 km you see sand-coloured haze with no ground in it, so nothing tells you that you're high.
   The ground below gets under 80% fog only once the camera is below about 3,800 m. The PC needs to confirm that with a screenshot at t=0 s and t=20 s.
2. **The refused seat entry changes nothing in the flight.** It happens on the pad, before the craft is moved to its start. Forced fallback vs normal entry gives **identical samples** in both the hands-off and the aimed-dive runs: same start, same seat, same camera, same times.
   Cause on the PC: "supports 3". Boarding (can_exit) needs all 4 gear rays to hit ground, and on the PC's real heights one foot misses at pad A-1. The fly-in then takes the seat directly, as designed (flyin.gd:160-175).
   The only differences: the hint line reads "Seat secured" without the E part, and the squad-boarding hook isn't called. Survival riders wait at the base anyway. **Not a bug. No patch.**
3. **No.** The 7,200 m box top only sets the start at 7,000 m. A higher box would mean more fog, not a higher feel.
4. **Time to base, refused entry in the path (C2_FORCE_DIRECT=1):**
   - Aimed dive (W + boost, nose on the line to the pad, at most -60°, level out under 600 m AGL): **38.5 s** to the base (within 400 m, under 500 m AGL). The pad comes out of the fog (<80%) at 27.7 s.
   - **The base drop starts at 32.8 s** (drop_trigger_m 1,600). That is **5.7 s before arrival**, which is most likely the "5-7 s" he felt: the base appears and he's there. This is a guess from the numbers.
   - Hands-off: passes over the pad 4,081 m up at 37 s, never comes down near it, and hits the ground 12 km past at 91 s.

## Check B options for Costa (same pilot; all measured with the refused entry path; numbers are cloud flat ground)
| option | start | aimed: at base | hands-off | pad out of fog | base drop |
|---|---|---|---|---|---|
| A now | 8.15 km, 7,000 m, nose -20 | 38.5 s | over the pad at 4.1 km up, never lands | 27.7 s | 32.8 s |
| B 2 km, nose -60 | 2 km, 7,000 m | **fails**: at -60 he overshoots (over the pad 3.4 km up at 13 s) | dives into the base, **crash at 30.5 s** | 14.7 s | 3.9 s |
| C ★ 3.5 km, nose -45 | 3.5 km, 7,000 m | **27.5 s** | (not run) | 16.4 s | 15.1 s |
| D 4 km, 2.5 km up, nose -30 | 4 km, 2,500 m AGL | **17.6 s** | 19.4 s (lands near it) | 4.6 s | 12.3 s |
★ C keeps "coming from high up" and is 11 s shorter than now. D is the quick one, and the ground shows from the start (65% fog below vs 95%).
B as asked doesn't work: 7 km up and 2 km out needs about -74° of nose, and a hands-off dive hits the base.
A look-only option: keep the 7 km start and thin the fog with height (Godot fog height) so the ground shows from up high. That's an art call that needs the PC to look at; not measured.
Each option is a data change in data/v69/flyin.json (start_dist_m, start_pitch_deg, start_alt_mode/start_agl_m). It isn't a fix, so no switch was made; Costa picks.

## Files
logs/n2_{hands,aim}_d{0,1}.log (normal vs forced refused entry), logs/n2o_<option>_<arm>.log, tools/trace_n2.gd (extends tests/v69flyin/ri_flyin.gd; C2_ARM, C2_OVR json override), tools/n2run.sh, n2opt.sh, n2opts.txt, tools/scratch_force_direct_hook.diff (test-only).
