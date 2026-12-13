# CRV17 item 17: gm_password removed from data/v58/roles.json (Costa OK 15:14Z)
Base: main 8d973774 (applies with `git apply crv17_17_gm_password.diff`). Fiction: a video game.

Diagnosis: the plaintext "reach-dev" is read in one place (client/v58/roles_v58.gd password_ok) and two tests (test_gmpanel, smp1_stills).
Change: roles.json keeps no password; password_ok reads env REACH_GM_PASSWORD (unset = the GM panel stays locked; the panel is dev-build only anyway).
The two tests set their own test password in env when none is set. Doc lines updated (dev_panel_v58.gd header, roles.json _doc).
Not switchable / not OFF-identical by nature: removing the value is the fix. To use the GM panel on a dev machine: set REACH_GM_PASSWORD=<anything> in the bat.
(The tests menu "judge" text in data/ui/tests_menu_v58*.json still says "roles.json gm_password": wording only, left alone.)

Gauge: godot --headless --path . --script res://tests/crv17/g17_gm_password.gd
- 8d973774: G17 FAIL (gm_password in roles.json true; 'reach-dev' in roles.json; no env: not locked)  <- seen red, cloud
- patched:  G17 PASS (none in data/fps/client/sim; no env locked; only the env value unlocks)          <- cloud
tests/v58/test_gmpanel.gd needs a real window: it FAILS at setup headless in the cloud on 8d973774 too ("opened the board with a dev panel: view false"); run it on a windowed slot with the patch.
