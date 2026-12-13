# CRV17B item 13: boot RAM vs the 2 GB MEMGATE, with one safe cut and a census for the PC

Base: main 8d973774 plus CRV17 `00_switches` (it can sit on top of item 11, or go without it).
Apply with `git apply crv17b_13_hangarstrip.diff`. It touches no F1-F4 file.

## Diagnosis (code read plus cloud census; the cloud has no art, so the 2.9 GB is NOT reproduced here)
- **Buried hangar.** `desert_game_node._hide_ship` hides the Spirit hangar (game.world, game.exterior, presentation) and lowers it 6 km.
  It is never shown again; nothing in the desert un-hides it.
  All its meshes, materials and label text stay loaded. In the cloud boot it is **5,997 of 25,311 nodes**: 166 MeshInstance3D,
  133 Label3D and 5,045 collision shapes. The systems still read these nodes (doors, markers, positions), so the nodes must stay.
  Its drawn resources can go.
- **527 pinned wfxwarm materials** (`WfxWarm.mats`). These are pinned on purpose. Measured 28 Nov: Compatibility frees a shader program with
  its last material, so the Scorpion paid 0.4-0.5 s on EVERY shot. They are `duplicate()` copies, which share their textures and shaders,
  so each one is a small material object, not a texture copy.
  **Not a safe cut:** freeing them brings the per-shot hitch back for little RAM. This is a GUESS until the PC census below gives the "wfxwarm_only" MB.
  In the cloud the warm-up does not run headless, so it shows 0.
- **Not cut (risk):** the hangar's 5,045 collision shapes. shipcoll and door bodies use some of them. That is a possible next cut, once each user is found.

## Cut: fps/v70/crv/hangarstrip13.gd (1 hook line after shipcoll.sync in _hide_ship)
- Right after the hide, it lets go of the hangar's MeshInstance3D meshes and surface overrides, MultiMeshes, material_override/overlay,
  and Label3D text. Nodes and collision are kept.
- A resource shared with the desert stays alive through its other user.
- Switch `crv13_hangarstrip`: data default ON in data/v70/crv17.json. `REACH_CRV13_HANGARSTRIP=off` gives the old behaviour and is the red.
- Under `-s/--script` (goldens and gauges) the data default is inert; only an explicit `=on` strips there. This is the same rule as CRV17 item 14,
  so **golden boot_world does not move** (checked: no CRV13 line in a g_boot_world run).
- Also in this diff: the `_crv11_safecfg_doc` text in crv17.json now names the real path (fps/systems/safe_cfg.gd via cfg11.gd). That line is doc only.

## Gauge: tests/crv17b/g13_hangarstrip.gd (exit 0 = PASS)
It boots like golden boot_world: 4 soldiers, Esc, then 480 frames. To pass, the hangar must be hidden, with **0** hangar meshes still held,
its collision shapes still there (>0), and its nodes kept.
The cloud run needs a stand-in `data/v66/desert/height_2m.r16`: a flat file of 72,024,002 zero bytes. It is gitignored and not shipped.

| Run | Result |
|---|---|
| ON (env unset; the gauge asks for on) | **PASS**: still_with_mesh 0/166, shapes 5045, nodes 5997 (`g13_on.txt`) |
| red `REACH_CRV13_HANGARSTRIP=off` | **FAIL**: still_with_mesh 166 (`g13_red_off.txt`) |
| Errors ON vs OFF | identical sets and counts: 615 SCRIPT ERRORs each, all from missing cloud art. The strip adds none (`errors_on_vs_off_identical.txt`) |

Parse check: 0 errors.

## Census: tests/crv17b/p13_bootmem.gd (for the PC, windowed, Rim ON, with art)
It prints BOOTMEM static/peak MB and Godot's texture/buffer/video MB. For each group (hangar, wfxwarm, rest) it prints nodes, meshes,
vertices, materials, textures and texture MB (w*h*4*1.33 is a GUESS for compressed textures). It also prints what only the hangar or only wfxwarm holds.
In the cloud, ON vs OFF gave static **623.4 -> 608.2 MB**, peak **697.5 -> 682.3 MB** (-15 MB), and hangar meshes 166 -> 0.
These are stand-in numbers: the cloud hangar has no textures.

**PC ask:**
1. `godot --path . -s tests/crv17b/p13_bootmem.gd` with REACH_CRV13_HANGARSTRIP=on, then with =off. The two runs give the real MB this cut saves,
   and the real MB held only by wfxwarm.
2. Run MEMGATE (tools/memgate/memgate.py) on PLAY with the switch on and off.
3. Look at the hangar once in play. It must stay invisible and unwalkable, as before.

## Not done
- No real RAM number for the 2.9 GB.
- The MEMGATE run was not repeated here: memgate.py and the PC boot log are not in the cloud.
- No windowed play run.
