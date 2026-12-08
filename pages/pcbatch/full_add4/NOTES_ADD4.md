# EDGECAPS_V68 FULL ADDENDUM 4: notes (the reasons)

Claude2 (cloud), 8 Dec 2026. Fiction: a video game.

## 1. The bay-mouth set-down with unstickdepth_v68 ON (Claude1 review 6247090316)
**What it is: a real squeeze, not a touch misread.** Answer (b): the set-down is correct by the switch's own rule. The zone is now in row 16k as RESCUE EXPECTED.

Measured in the cloud replay on the PC's Rim-ON #95 dump with 95e caps (cloud/logs/mouth_setdown_trace_v3_on.log). This is ADD3's lab press order, with ptick's real path inlined so the depth is read between move_and_slide and unstick's own check:
- Where: a standing body walks up the ramp from hull (-0.25, z -11.8). It stalls at hull (-0.23, 1.15, -9.21), under the hull's underside at hull y 3.00-3.04 (z -9.2..-9.3). That leaves about 1.86 m of room for a 1.9 m body. Its feet are on the ramp lip (Rear95Ramp shape 4).
- The head is wedged up into the hull trimesh (hull_Body). Depth at unstick's checks, frame by frame: 0 → 2.83 → 4.23 → **5.01 mm** at the 20th stalled frame. There the 5 mm core overlaps (`core(r-5mm) overlaps: true`), so V68 sets the body down 5 cm.
- The same press goes on to wedge **30.9 mm** into the hull (frames 100-110). Then the body squeezes through into the bay on its own, which is Godot's depenetration. The ADD4 harness run measured up to 36.5 mm with no set-down at all, because the body creeps and the stall counter never reaches 20.
- So the capsule really is inside the hull, more than 5 mm. That is the case unstick exists for (HUNT-A1's pin was 3 cm). The body isn't pinned, though; it creeps through. How deep it goes depends on the press order (alone, the same press wedges without a set-down), so a set-down there can't be required. It can only be allowed.
- **Why it isn't "fixed":**
  - The room under the drawn hull is smaller than a standing body. Any fix needs a shape under the drawn underside, which NO INVISIBLE WALLS rules out.
  - A cylinder on the edge (4 cm at most, inside the drawn hull) doesn't add room. It only moves the wedge.
  - Claude1's 04:18Z ruling stands: standing is blocked by the hull; crouch to pass. The wedge is Godot letting a 1.9 m capsule press up to about 3.5 cm into a 1.86 m gap.

**In the row:** fbwalk.gd rear95k adds 18 standing presses under the mouth's lip (hull x -0.375/-0.25/-0.125 from z -11.8 and -12.0, headings 0 and ±5, 2 s each).
- Each set-down there is printed with how deep the capsule was at unstick's check. The test takes the pose now minus unstick's `last_nudge`, because the controller calls unstick right after move_and_slide.
- More than 5 mm = "rescue" (allowed). 5 mm or less = "TOUCH SET-DOWN", which FAILS the green: that would be a touch misread.
- The line also prints the deepest wedge. The verdict's own set-downs (lines + bulkhead) must still be 0 in the green.
- Cloud (harness, the shipped code):

| caps | switch on | switch off (red) |
|---|---|---|
| 95e | 0 set-downs at the mouth, deepest wedge 36.5 mm | 18 set-downs, every one a touch (0.00-2.82 mm) |
| 95d | 0 set-downs, deepest wedge 32.6 mm | 20, all touches |

So the zone also separates the arms. V61's set-downs there are touch misreads, the bug the switch fixes.

## 2. Row 28 (anvil_c on) FAIL with every count green (Claude1 review 6247154079)
- edgecaps.gd's `refused` is one list for the whole game. In the PC's row 28 it also held the Trebuchet E2's 3 expected refusals: vulture_v68:ceiling_pit_cap_0, ceiling_pit_cap_L_0 and e2_seat_nook_fill. These come from FULL's vulture_v68.json with anvilcollmerge_v67 false, and probe_e2_68.gd expects them. The Anvil probe required the whole list to be empty.
- Fix (test only): CAPS counts only the Anvil file's own entries, "anvil_v68" or "anvil_v68:<name>". It prints the others apart and doesn't count them.
- New red row 29r: row 28 + `--redrefuse`. After the Anvil is built, the probe applies the Anvil cap file once more with no places, as if the layout had lost its pieces. The loader's own code refuses the place-bound caps (47 "anvil_v68" refusals: the 2 "only" caps × their place indices) and adds nothing. CAPS must FAIL. The E2's refusals stay in the list and stay uncounted.
