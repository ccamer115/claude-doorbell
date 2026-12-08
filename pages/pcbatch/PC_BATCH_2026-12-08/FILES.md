# PC_BATCH 2026-12-08: files (from the laptop V68 fold copy, 8 Dec 04:30Z)

Copy a file into your V68 fold tree only if `bat\00_preflight.bat` says MISSING. For DIFF, your tree has another version:
read the patch (fold copy vs the laptop master) and take only the hunks named for that row, or ask. Fiction: a video game.

| file (game path) | rows | sha256 (first 16) | vs laptop master (x_sync/source, D12 + folds to 7 Dec) |
|---|---|---|---|
| assets/candidates/astra/n12_banshee/space_banshee_C.glb | engmodel | d4e48a42624530f6 | CHANGED (binary; master sha d8cf6b99bee9a64f) |
| assets/candidates/astra/n12_banshee/space_banshee_C.glb.import | engmodel | ddfc4654ae4fb1c4 | same as the laptop master |
| assets/v66/ffx02/trebuchet_e2/screens/cockpit_screens.gd | e2screens | 114ddd92d461d2b8 | NEW (not in the laptop master) |
| assets/v66/ffx02/trebuchet_e2/screens/cockpit_screens.gd.uid | e2screens | a14039220455c266 | NEW (not in the laptop master) |
| assets/v66/ffx02/trebuchet_e2/screens/cockpit_screens.gdshader | e2screens | 008063ced413eb13 | NEW (not in the laptop master) |
| assets/v66/ffx02/trebuchet_e2/screens/cockpit_screens.gdshader.uid | e2screens | 29afbda49302e00b | NEW (not in the laptop master) |
| assets/v66/ffx02/trebuchet_e2/screens/cockpit_screens_layout.json | e2screens | e0c0afe1b2733ece | NEW (not in the laptop master) |
| data/v59/banshee.json | engmodel | d33c44bf858d9e12 | CHANGED: patches/data__v59__banshee.json.diff |
| data/v66/bfflight.json | dive | 6669155e864d9df6 | CHANGED: patches/data__v66__bfflight.json.diff |
| data/v68/edgecaps/edgecaps.json | rear95 | 6f4917abdfd91d8f | NEW (not in the laptop master) |
| data/v68/edgecaps/pelsite95.json | rear95 | 07ad3eaa37ddcff0 | NEW (not in the laptop master) |
| data/v68/engglow.json | engmodel | 62cca09f72810df1 | NEW (not in the laptop master) |
| data/v68/engsock_models.json | engmodel | 8847fad9d8656cbe | NEW (not in the laptop master) |
| data/v68/nohandover.json | handover | dd1ea3e44eaf7262 | NEW (not in the laptop master) |
| fps/actors/dropship/controller.gd | dive, e2screens, handover | 9e0cc720be5fe8e6 | CHANGED: patches/fps__actors__dropship__controller.gd.diff |
| fps/actors/dropship/controller.gd.uid | dive, e2screens, handover | 959c8aceec05523a | same as the laptop master |
| fps/systems/effects.gd | engmodel | 63f6dad94a74d99b | CHANGED: patches/fps__systems__effects.gd.diff |
| fps/systems/effects.gd.uid | engmodel | 996a86d54c10ab52 | same as the laptop master |
| fps/v65/dropmode/dropmode.gd | handover | aa9700c7ae3516ec | CHANGED: patches/fps__v65__dropmode__dropmode.gd.diff |
| fps/v65/dropmode/dropmode.gd.uid | handover | a555515fc01ee757 | same as the laptop master |
| fps/v65/friendprobe.gd | common | 29391ea00396f6a2 | CHANGED: patches/fps__v65__friendprobe.gd.diff |
| fps/v65/friendprobe.gd.uid | common | fbeddeedd312e1a0 | same as the laptop master |
| fps/v66/bfflight/flight.gd | dive, handover | d505de52a11b42ec | CHANGED: patches/fps__v66__bfflight__flight.gd.diff |
| fps/v66/bfflight/flight.gd.uid | dive, handover | a0d8bfc93e195d45 | same as the laptop master |
| fps/v66/bfflight/jetstall.gd | dive, handover | 2f102db9679540e9 | CHANGED: patches/fps__v66__bfflight__jetstall.gd.diff |
| fps/v66/bfflight/jetstall.gd.uid | dive, handover | 7a1150bc87841635 | same as the laptop master |
| fps/v66/desert/pelsite.gd | rear95 | 19eaf3cd1d21ebf2 | CHANGED: patches/fps__v66__desert__pelsite.gd.diff |
| fps/v66/desert/pelsite.gd.uid | rear95 | afe00b6531251b54 | same as the laptop master |
| fps/v66/vehsweep/torch.gd | engmodel | c486edbd1a1a75e7 | CHANGED: patches/fps__v66__vehsweep__torch.gd.diff |
| fps/v66/vehsweep/torch.gd.uid | engmodel | 93b472bee5255f0d | same as the laptop master |
| fps/v66/vulghost/vulengines.gd | engmodel | fdf3aaee5fcde933 | CHANGED: patches/fps__v66__vulghost__vulengines.gd.diff |
| fps/v66/vulghost/vulengines.gd.uid | engmodel | 25cc220a74f37220 | same as the laptop master |
| fps/v66/vulghost/vulguns.gd | e2screens | 1a4639f43f9eca18 | CHANGED: patches/fps__v66__vulghost__vulguns.gd.diff |
| fps/v66/vulghost/vulguns.gd.uid | e2screens | 383ada8a88c34e6f | same as the laptop master |
| fps/v68/edgecaps/edgecaps.gd | rear95 | 01e6a431d331db5b | NEW (not in the laptop master) |
| fps/v68/engglow/engglow.gd | engmodel | edf677048504378c | NEW (not in the laptop master) |
| fps/v68/engglow/engglow.gd.uid | engmodel | 26339aa7a8bca84e | NEW (not in the laptop master) |
| fps/v68/nohandover/nohandover.gd | handover | da0b39769d10e4fd | NEW (not in the laptop master) |
| fps/v68/nohandover/nohandover.gd.uid | handover | ffeada315e45afc6 | NEW (not in the laptop master) |
| fps/v68/trbscreens/trbscreens.gd | e2screens | aa4b6342e4cb79dd | NEW (not in the laptop master) |
| tests/engsock/modelrow.gd | engmodel | 2124b961c7c99ddf | NEW (not in the laptop master) |
| tests/engsock/modelrow.gd.uid | engmodel | 63b74a3fc3500b35 | NEW (not in the laptop master) |
| tests/engsock/red_old_pinned.json | engmodel | 1218d58616e8108d | NEW (not in the laptop master) |
| tests/trbe2_smoke/smoke.gd | e2screens | 07a8684fc516a2fd | NEW (not in the laptop master) |
| tests/trbe2_smoke/smoke.gd.uid | e2screens | 8035965dee52c73f | NEW (not in the laptop master) |
| tests/v66desert/anvil_coll_gate.gd | anvil | c7f1a160559e3532 | CHANGED: patches/tests__v66desert__anvil_coll_gate.gd.diff |
| tests/v66desert/anvil_coll_gate.gd.uid | anvil | 8c905d5c487d0c3d | same as the laptop master |
| tests/v68/edgecaps/edge_dump.gd | common | e2fac2292a09f401 | NEW (not in the laptop master) |
| tests/v68jetstall/gauge_dive.gd | dive | b3823a386cf782a3 | NEW (not in the laptop master) |
| tests/v68jetstall/gauge_dive.gd.uid | dive | a0806956949565fb | NEW (not in the laptop master) |
| tests/v68jetstall/gauge_handover.gd | handover | a004fd25139b8332 | NEW (not in the laptop master) |
| tests/v68jetstall/gauge_handover.gd.uid | handover | b17a783aa3904829 | NEW (not in the laptop master) |
| tests/v68trbscreens/check_trbscreens.gd | e2screens | 4bcd6f388a93e023 | NEW (not in the laptop master) |
| tests/v68wreck/probe_rear95.gd | rear95 | 2fac57cada4619a0 | CHANGED: patches/tests__v68wreck__probe_rear95.gd.diff |
| tests/v68wreck/probe_rear95.gd.uid | rear95 | 63f9921501024051 | same as the laptop master |
