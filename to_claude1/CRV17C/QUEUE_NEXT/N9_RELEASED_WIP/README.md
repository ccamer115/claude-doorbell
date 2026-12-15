N9 was claimed then released at 05:53Z 15 Dec (refill 25 re-batched). Not a claim folder.
Finding: controller.gd:755 `g.get("desert_v66") == gap < reach` parses as (desert_v66 == gap) < reach; bool == float is a SCRIPT ERROR (measured, Godot 4.7.2), so cp66_clear returns false on every call when bombardlag_v67 is off (it is ON in data and PLAY_SAFE, so the path is dev-only).
WIP diff (untested, no gauge yet): dropcmp_wip_on_v7c.diff (reader + data + controller hook). Whoever takes N9 can start from it.
