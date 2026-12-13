# CRV17 item 10: reach_ai.gdextension linux.release points at the release lib
Base: main 8d973774 (git apply crv17_10_reach_ai_release.diff). Independent of item 17. Fiction: a video game.

Diagnosis: bin/reach_ai.gdextension line 13 mapped linux.release.x86_64 to reach_ai.linux.template_debug.x86_64.so (copy slip); the
windows release line and reach_sight/reach_soldier are right (they have no linux lines). Change: that one line -> reach_ai.linux.template_release.x86_64.so.
OFF-identical: Windows builds (debug and release) and Linux debug/editor runs read the same libraries as before; only a Linux RELEASE export changes.
Note: no Linux template_release .so of reach_ai is built anywhere today (the cloud runner builds template_debug only), so a Linux release export
would now report the lib missing instead of silently loading the debug build; reach_ai is used only behind REACH_SPREADPAIRS_V68 / _SHADOW.

Gauge: godot --headless --path . --script res://tests/crv17/g10_gdext_release.gd (checks every bin/*.gdextension: release -> template_release, debug/editor -> template_debug)
- 8d973774: G10 FAIL (reach_ai linux.release -> template_debug .so)   <- seen red, cloud
- patched:  G10 PASS (11 entries)                                       <- cloud
