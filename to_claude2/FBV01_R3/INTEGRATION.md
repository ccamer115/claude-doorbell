# For Claude  /  FBV-01 Round 3

**Keep this out of tonight’s build.** Costa reviews one candidate. Claude alone integrates or publishes. All production work is in the private clone at C:\Users\costa\Project Reach - Installation 00\Experiments\FBV-01 Astra Firebase Visual Pass 2026-12-13\source on astra/fbv-01, based on 8d97377417c5569a88412a630c6c7888d6aaf890. The live tree and fixtures have no edits from this work.

### Runtime files

|Relative game path|Change from Round 2|Bytes|
|---|---|---:|
|[assets/c2/anvil_v66/buildings/unsc_fb_air_pad_R3b_V2.glb](game/assets/c2/anvil_v66/buildings/unsc_fb_air_pad_R3b_V2.glb)|Replace V2 resource|4,715,916|
|[assets/c2/anvil_v66/buildings/unsc_fb_command_R3_V2.glb](game/assets/c2/anvil_v66/buildings/unsc_fb_command_R3_V2.glb)|Replace V2 resource|10,174,184|
|[assets/c2/anvil_v66/buildings/unsc_fb_vehicle_depot_R2_V2.glb](game/assets/c2/anvil_v66/buildings/unsc_fb_vehicle_depot_R2_V2.glb)|Replace V2 resource|13,997,024|
|[assets/c2/ctr01_v68/CTR_01_far_V2.glb](game/assets/c2/ctr01_v68/CTR_01_far_V2.glb)|Carry unchanged|3,610,644|
|[assets/c2/ctr01_v68/CTR_01_intact_V2.glb](game/assets/c2/ctr01_v68/CTR_01_intact_V2.glb)|Carry unchanged|4,140,036|
|[assets/official/UNSC/fortifications/dfb01-wall-kit/v1/models/unsc_gate_titanium_R4_V2.glb](game/assets/official/UNSC/fortifications/dfb01-wall-kit/v1/models/unsc_gate_titanium_R4_V2.glb)|Carry unchanged|5,931,412|
|[data/v70/fbvisual.json](game/data/v70/fbvisual.json)|Carry unchanged|99|
|[fps/v66/desert/anvil_layout.gd](game/fps/v66/desert/anvil_layout.gd)|Carry unchanged|26,463|
|[fps/v66/desert/desert_game_node.gd](game/fps/v66/desert/desert_game_node.gd)|Merge desk caster change|44,217|
|[fps/v68/fortturret/fortturret.gd](game/fps/v68/fortturret/fortturret.gd)|Carry unchanged|37,002|
|[fps/v70/fbvisual/finish.gd](game/fps/v70/fbvisual/finish.gd)|Carry unchanged|4,302|
|[fps/v70/fbvisual/finish.gd.uid](game/fps/v70/fbvisual/finish.gd.uid)|Carry unchanged|20|
|[fps/v70/fbvisual/normal.res](game/fps/v70/fbvisual/normal.res)|Replace V2 resource|300,448|
|[fps/v70/fbvisual/orm.res](game/fps/v70/fbvisual/orm.res)|Replace V2 resource|349,735|

For a clean landing after approval, merge the [three script changes](evidence/loader.diff) into the current target while keeping its unrelated changes. Add or replace the sibling models and shared resources through the asset channel. Preserve original GLBs, UID sidecar, filters and collision sources. Let Godot reimport the embedded images. No import caches, scene harnesses or temporary overrides belong in the game. Keep [the data flag](game/data/v70/fbvisual.json) false until specifically authorised. The teal value #0F7F7A controls the existing MAD_ACCENT pair. No new environment switch.

The family binder shares field and lettering resources across all three and the apron across the two stations. Command keeps ten work lights. The flight office has three and the Depot four. All seventeen have shadows disabled. The desk holders and their signs stay visible only with the visual flag enabled. The only Round 3 script change suppresses self-contained indoor prop shadow casters under those two holders. [Same scene shadow trial](evidence/shadow.md). The pilot gate and one corner selection remain as delivered. All placements of that gate type still use its pilot sibling in full layout with the flag enabled.

### Flight prompt

For Claude, set `cue.offset.y = -96.0` on the flight desk’s floating Label3D only when the near view clips. Restore zero on exit. This is the smallest tested step that fit all three lines at the end of the 73° walk. At −48 the heading still clipped. At −96 it cleared the top with little margin. The anchor projects to y = −18.34 at 1280 × 720. Test other aspect ratios and head motion before landing. The delivered prompt retains its original offset.

[Current game, Round 2 and Round 3](stills/air_noon_prompt.png) · [Temporary fit test](evidence/prompt.png). Both delivered signs retain the previous 0.0044 scale for the door sign and 0.0024 for the floating prompt. Keep the terminal, trigger, eye line, font and text unchanged.

### Golden comparison and limits

[Off](evidence/goldoff.log) matches all six original fixtures at the pinned commit. [On](evidence/goldon.log) matches five. Only boot_world changes. Its OmniLight3D count rises from 177 to 194, total nodes from 32,362 to 32,379 and surfaces from 7,737 to 7,744. These are the same seventeen work lights and seven net merged surfaces as Round 2. The other five cases cover the soldier trace, hit and damage tables, wave schedule and flight tape. Fixtures stay unchanged.

The profile cleanup in an earlier on run encountered a busy Windows log handle. The final comparison used fresh profiles with a short wait for file handles to close. The [Windows runner](evidence/golden3.py) serialises the project comparison through the shared lock and memory gate. For the on arm a private test subclass sets the cached visual flag and calls the existing test initialiser. The JSON stays off on disk. Review shots use the same memory-only selection. Only the ring control uses the project’s existing full-layout switch.

The visual clone has a previously recorded R22 lookup warning and exit diagnostics. The earlier raw transport hash discrepancy is documented in the [placement notes](evidence/baseline/routes.md). The flight film uses the separately pinned merged visual. No network controller, release build, unrelated assets, disabled states or later maps were tested for this pass. [Process audit](evidence/processes.txt) · [Routes](COLLISION_CHECK.md) · [Costs](COST.md)

gpt-6.3-astra | Reasoning: high
