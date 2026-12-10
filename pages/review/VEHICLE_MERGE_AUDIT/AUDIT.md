# Vehicle draw audit, laptop master (Claude2, 10 Dec 2026, corrected ~01:35Z)

Method: headless Godot. Each drivable or flyable vehicle's model is resolved the way the game does it today (ground: the v65 packages; air: the craft rows after the FFX02 row_over, every switch as it is on the master). The model goes into the tree and runs two frames, so its own root script builds; the Sabre merges itself to 17 draws in _ready. The tool then counts the visible surfaces, which are the draws per vehicle before shadows.
- **moving:** surfaces under a node the model's clips animate, or under a node the game moves by name.
- **floor:** the number of rigid groups, which is the best an atlas merge can reach. The group x material column is the floor without an atlas.
- **alt:** existing merged swaps that are OFF.
- **Correction:** the first list said the Sabre drew 418. That count was taken before its runtime merge ran.
- **Parked craft** in the desert are merged by drawmerge.gd. A craft someone is flying draws everything listed here.

| kind | id | vehicle | draws | moving | static | materials | rigid groups (atlas floor) | group x material (no-atlas floor) |
|---|---|---|---|---|---|---|---|---|
| air | lich | Lich / pilot | 416 | 193 | 223 | 7 | 133 | 169 |
| air | pelican | D77 Pelican / pilot | 383 | 266 | 117 | 2 | 137 | 138 |
| alt | pelican | Drawbridge R4b full (ffx02, OFF) | 383 | 266 | 117 | 2 | 139 | 140 |
| ground | rhino | M145D Rhino | 203 | 203 | 0 | 13 | 52 | 195 |
| ground | scorpion | Scorpion | 182 | 182 | 0 | 13 | 40 | 182 |
| ground | cobra | SP42 Cobra | 137 | 137 | 0 | 13 | 25 | 106 |
| ground | grizzly | M850 Grizzly | 130 | 130 | 0 | 12 | 39 | 126 |
| ground | elephant | M313 Elephant | 123 | 91 | 32 | 17 | 26 | 107 |
| ground | locust | Shua'ee Locust | 91 | 91 | 0 | 6 | 30 | 87 |
| ground | scarab | Type-47B Scarab | 91 | 91 | 0 | 7 | 18 | 79 |
| ground | wolverine | M9 Wolverine | 89 | 89 | 0 | 14 | 21 | 89 |
| ground | warthog_gauss | M12G1 Gauss Warthog | 76 | 47 | 29 | 15 | 13 | 61 |
| ground | warthog_lrv | M12 LRV Warthog | 74 | 45 | 29 | 15 | 13 | 59 |
| ground | warthog_rocket | M12R Rocket Warthog | 74 | 45 | 29 | 15 | 12 | 59 |
| ground | gungoose_r5 | M290-M Gungoose | 71 | 71 | 0 | 14 | 11 | 64 |
| ground | warthog_troop | M831 Troop Warthog | 66 | 32 | 34 | 15 | 10 | 46 |
| ground | aa_wraith | Ogab'd AA Wraith | 62 | 62 | 0 | 7 | 16 | 60 |
| air | gigas | Gigas / pilot | 59 | 15 | 44 | 6 | 12 | 21 |
| ground | siltback | Siltback | 57 | 44 | 13 | 14 | 17 | 57 |
| ground | mongoose_r5 | M274 Mongoose | 52 | 52 | 0 | 13 | 9 | 48 |
| air | falcon | Falcon / pilot | 51 | 29 | 22 | 12 | 11 | 41 |
| air | seraph | Seraph / pilot | 50 | 1 | 49 | 7 | 2 | 8 |
| air | vulture | Vulture / pilot | 34 | 21 | 13 | 13 | 8 | 34 |
| ground | wraith_r5 | Wraith | 29 | 29 | 0 | 7 | 6 | 27 |
| air | hawk | Hawk / pilot | 29 | 17 | 12 | 12 | 17 | 29 |
| ground | ghost_r3 | Karo'etba Ghost | 25 | 25 | 0 | 7 | 5 | 25 |
| ground | revenant | Revenant | 25 | 25 | 0 | 6 | 5 | 25 |
| ground | chopper | Barukaza Chopper | 21 | 21 | 0 | 7 | 5 | 21 |
| air | longsword | C709 Longsword / pilot | 21 | 9 | 12 | 12 | 6 | 21 |
| ground | shadow | Ruwaa Shadow | 18 | 18 | 0 | 6 | 4 | 18 |
| air | sabre | sabre | 17 | 12 | 5 | 3 | 12 | 14 |
| ground | prowler | Qavardu Prowler | 16 | 16 | 0 | 7 | 3 | 16 |
| ground | spectre | Wuzum Spectre | 16 | 16 | 0 | 6 | 3 | 16 |
| alt | pelican | Drawbridge R4b merged (ffx02, OFF) | 14 | 14 | 0 | 2 | 5 | 6 |
| alt | falcon | Crossbow merged (ffx02, OFF) | 12 | 11 | 1 | 12 | 2 | 12 |
| alt | vulture | Trebuchet T1 merged (ffx02, OFF) | 6 | 5 | 1 | 2 | 6 | 6 |
| air | banshee | Banshee | 1 | 0 | 1 | 1 | 1 | 1 |

Model paths are in audit_master.log (AUDIT rows). Tool: c2_work/vmerge/audit_draws.gd.
