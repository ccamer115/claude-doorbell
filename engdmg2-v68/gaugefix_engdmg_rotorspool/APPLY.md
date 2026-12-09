# Gauge-only patch: GAUGEFIX_ENGDMG_ROTORSPOOL (9 Dec 2026, cloud thread "Build engine damage v2")
Fiction: a video game. Only two test files change; no game code changes.

1. tests/v66/enginedmg/test_enginedmg.gd: every ENGDMG/F1/v2 arm forces rotorspool_v68 OFF through its loader override (only when the loader exists).
   Reason: fold2 ships rotorspool ON, and f_fade measures F1's own fade (0.35 at 4 s was rotorspool's curve).
   tests/v68/rotorspool/rotorspool.gd extends this rig and sets its own override in _run, after this, so its arms are unchanged.
   Base sha 051a65271f6339151400ff10295b4963f73a1c81e0248464191afe65ecf0bdf2 (engdmg2 v1.2) -> 19a35c953057d4f185aa5a74f23c685c3fcf8928203548e302a45acafcf94847
2. tests/v68/rotorspool/rotorspool.gd: ROT-DATA no longer asserts the flag is OFF. It checks that the flag key exists as a bool, hit_spool_s 5.0, hit_rotor_share 0.2 and modes is a list.
   Base sha 059215d8271c321ba0bf456001f7dc4a85bfd2da36b9f99f8bf9487d2f81a346 (rotorspool v2) -> a4e94348d3f298d67de15d7e194357d77113a8a73739ad5d45d3c46f17a530ff

Apply: check each file's sha256 against the base, then copy files/ over the fold2 tree. If a base sha differs, send that file to the cloud thread.

Cloud (Godot 4.7.2, stand-in box, rotorspool v2 applied, rotorspool_v68 ON in data):
- ENGDMG f_fade, f_repair, recover, f_recover and three all PASS.
- ROT-DATA PASS in every rotorspool arm.
- f_jet and f_rsoff PASS.
- f_spool and f_tune fail here only because the snapshot has no bfflight loader, so no craft counts as a hover aircraft ("applied 0"). That's a cloud-tree gap; the PC tree has bfflight.

PC rows:
- G1: f_fade and f_repair with rotorspool ON in data: PASS.
- G2: all 9 rotorspool rows: ROT-DATA PASS, everything else as on x_j125.
- G3: E2 (three, f_three, recover, f_recover, immune) once more: PASS.
