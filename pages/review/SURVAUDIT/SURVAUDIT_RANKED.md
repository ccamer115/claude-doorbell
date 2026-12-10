# Survival-fight draw audit v2 (Claude2, 10 Dec 2026; Claude1 01:55Z; v2 02:20Z: wrecks corrected, merges added)

Method:
- Laptop master, run headless with REACH_DESERTRIM_V67=on. Each item is built the way the game builds it, put in the tree, and counted after 2 frames. Main-pass draws are the visible surfaces; a MultiMesh counts as its mesh's surfaces.
- Ground units are built through vehicle_v58.new() + setup(row). Their counts equal the raw model counts.
- The Anvil is built by anvil_layout.gd setup(), including its own building bake and the kit MultiMeshes.
- The desert's runtime merges (desmerge_v66, movmerge_v66, livemerge_v66) all read OFF on this master. Nothing else merges the units at runtime.
- Tool: tests/c2_tmp/audit_surv.gd. Log: audit2.log.

## Ranked by what they can put on screen at once

| # | thing | per unit | how many at once | peak draws | live? |
|---|---|---|---|---|---|
| 1 | Titan Beetle (scarab, Type-47B R5c) | 91 (22 meshes, 7 mats, 107k tris) | 10 at 20:00, +3 per minute, up to 40 | 910 -> 3,640 | LIVE (endless) |
| 2 | Cicada (Phantom_AIR01_R5_lod20k) | 244 (221 meshes, 5 mats) | 1-3 per wave (3 at 11:30 and 15:30) | 732 | LIVE (survcicada_v67 ON) |
| 3 | Anvil layout, all of it | 115 (+10 shadow-only) | 1 | 115 | LIVE (survival only) |
|   | - Air Pad building | 45 | | | the worst building |
|   | - Vehicle Depot 13, Command 11, Supply 8, Research 7, Sensor 4, Barracks/Armory/Reactor/Shield 3 each | | | | |
|   | - wall kit (681 parts) | 15 (MultiMesh) | | | |
| 4 | AA base gun (unsc_pd) | 13 | 2 chairs | 26 | LIVE |
| 5 | Dragonfly (seraph.glb) | 1 | up to 40 | 40 | LIVE (endless) |
| - | Horntail / Spirit R10 | 6 | | | fallback only (survcicada OFF) |

Not spawned by survival (the vehicle rows are live, and the parked rows are cleared in survival):
- Locust / Tarantula 91, AA Wraith 62, Wraith 29, Ghost 25, Revenant 25, Chopper 21, Shadow 18, Spectre 16, Prowler 16.

Wrecks (corrected in v2; v1 read the desert loader by mistake):
- Craft: the crash lane's wreck_v66 is ON, along with hulldmg_v66 and airdmg_v66. A downed Cicada leaves a wreck.
  - The wreck is a FRESH copy of the craft's model (crash/mgr.gd _to_wreck), so it draws another 244 while it lies there.
  - At most 8 wrecks stay, then they sink into the sand.
  - A downed Dragonfly leaves a seraph.glb copy (1 draw).
- Vehicles: a downed Titan Beetle leaves NO copy. vehdmg_v58 _make_wreck turns the vehicle itself into the wreck (darkened, tilted, then the crash lane's fade), so it keeps drawing its own 91 (33 with scarab_merge_v68) until it fades.
- The Drawbridge crash site (pelsite_v66, desert loader) is OFF on this master.

Not counted: troops (cov_elite, grunt and jackal, up to the 80 / 40-laptop cap). The governor's draws_max is 950.
- At 91 a Beetle, the first 10 Beetles alone (910) fill the governor's budget. That matches the 3 Dec "governor starved the heavy wave" note.

## Merges done since v1
- Titan Beetle: VMERGE3, scarab_merge_v68 OFF. 91 -> 33 draws per Beetle. 10 Beetles: 910 -> 330.
- Cicada: CICMERGE in progress (see that handback).

## Merge pick (v1)
1. Titan Beetle first: the top live offender, with no shot-hull overlap.
   - Its collider boxes (beetlefit) and the walker rig read each part's own node and mesh box. So I merge per mesh node only: every node keeps exactly its own triangles. One flat atlas surface goes on each node, and emissives stay separate.
   - Expect about 30 draws (from 91). That saves 610-2,440 at 10-40 Beetles.
2. Cicada second, ASK FIRST.
   - hitshape_craft_v60 builds the Phantom/Spirit transport's shot body from the drawn meshes (small effect cards skipped).
   - The Cicada also carries the crash lane's 'phantom' hull row.
   - A group merge would change which meshes those read.
3. Air Pad (45): a small win, on the Anvil's own bake. Later.
