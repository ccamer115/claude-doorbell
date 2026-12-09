"""ADD3 E2 fix: probe_shellopen_68.gd (ADD2b 0228eaba, LF src) + ZONETAIL row (Claude1 08:36Z: deck hits must not damage the engine). Claude2 9 Dec 2026.
usage: python3 -I patch_probe_e2tail.py <in .gd> <out .gd>"""
import sys
t = open(sys.argv[1], newline='').read().replace('\r\n', '\n')
def rep(a, b):
    global t
    assert t.count(a) == 1, a[:70]; t = t.replace(a, b)
rep("##   the convex shell) / zoneshift (each shape gets the next shape's zone: ZONES), one hook removed (SHOTPATHS n-1 of n), every hook out (tools/hook_shottri_v68.py --remove).\n",
    "##   the convex shell) / zoneshift (each shape gets the next shape's zone: ZONES), one hook removed (SHOTPATHS n-1 of n), every hook out (tools/hook_shottri_v68.py --remove).\n"
    "## ADD3 E2 fix (Claude1 08:36Z 9 Dec: \"deck hits must not damage the engine\"): the engine shapes' triangles that reached past their engine part were cut\n"
    "##   at the part's planes. ZONETAIL (gated with the shot body built): the 4 ADD2b ZONE DIFF rounds that met the tail deck must read hull (no engine), and\n"
    "##   841 rounds straight down on the top deck (x -3.5..3.5 every 0.25 m, z 2..16 every 0.5 m): a hit on the deck (craft y <= 7.85, the deck top 7.75\n"
    "##   + 10 cm) more than 3 cm outside both engine parts (planes) must not read engine_l / engine_r. Red: REACH_SHOTTRI_CONTROL=tailold (ADD2b's shapes).\n")
rep("## ADD2b MOVING: the craft moved 0.5 m a tick",
    "## ADD3 ZONETAIL (E2 fix): [fixed rounds read hull, of 4; deck hits that read an engine zone; deck hits; engine-zone hits elsewhere (the nacelles), examples]\n"
    "func _zonetail() -> Array:\n"
    "\tvar ss: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state\n"
    "\tvar AD = load(\"res://fps/v66/crash/airdmg.gd\")\n"
    "\tvar fixed := [[Vector3(0.0, 10.0, 30.0), Vector3(0.0, 6.47, 7.34)], [Vector3(9.058666, 10.0, 28.8074), Vector3(-9.7, 3.43, -11.49)],\n"
    "\t\t[Vector3(-9.058666, 10.0, 28.8074), Vector3(4.35, 5.43, 2.49)], [Vector3(9.058666, 10.0, 28.8074), Vector3(-4.35, 5.43, 2.49)]]   # ADD2b st01's 4 hull>engine_l rounds (from, at)\n"
    "\tvar r := [0, 0, 0, 0, []]\n"
    "\tfor f in fixed:\n"
    "\t\tvar o: Vector3 = X * (f[0] as Vector3)\n"
    "\t\tvar h := _ray(ss, o, o + (X * (f[1] as Vector3) - o).normalized() * 80.0, mask_shot, [game.player.get_rid()] as Array[RID])\n"
    "\t\tvar z := String(AD.zone_of(craft, int(h.shape))) if not h.is_empty() and h.collider == craft else \"none\"\n"
    "\t\tif z != \"none\" and not z.begins_with(\"engine\"):\n"
    "\t\t\tr[0] += 1\n"
    "\t\telif (r[4] as Array).size() < 6:\n"
    "\t\t\t(r[4] as Array).append(\"fixed %s: %s at %s\" % [str(f[0]), z, str(_l3(h.get(\"position\", Vector3.INF)))])\n"
    "\tfor ix in 29:\n"
    "\t\tfor iz in 29:\n"
    "\t\t\tvar a := Vector3(-3.5 + 0.25 * ix, 15.0, 2.0 + 0.5 * iz)\n"
    "\t\t\tvar h := _ray(ss, X * a, X * (a + Vector3(0.0, -15.0, 0.0)), mask_shot, [game.player.get_rid()] as Array[RID])\n"
    "\t\t\tif h.is_empty() or h.collider != craft:\n"
    "\t\t\t\tcontinue\n"
    "\t\t\tvar z := String(AD.zone_of(craft, int(h.shape)))\n"
    "\t\t\tvar lp := _l3(h.position as Vector3)\n"
    "\t\t\tvar in_eng := _inzone(h.position as Vector3, \"engine_l\") or _inzone(h.position as Vector3, \"engine_r\")\n"
    "\t\t\tif lp.y <= 7.85 and not in_eng:\n"
    "\t\t\t\tr[2] += 1\n"
    "\t\t\t\tif z.begins_with(\"engine\"):\n"
    "\t\t\t\t\tr[1] += 1\n"
    "\t\t\t\t\tif (r[4] as Array).size() < 6:\n"
    "\t\t\t\t\t\t(r[4] as Array).append(\"deck %s at %s\" % [z, str(lp)])\n"
    "\t\t\telif z.begins_with(\"engine\") and not in_eng:\n"
    "\t\t\t\tr[3] += 1\n"
    "\treturn r\n\n\n"
    "## ADD2b MOVING: the craft moved 0.5 m a tick")
rep("\tif tri_built:\n\t\tzt = await _zones()   # ADD2b: zones with the shot body (ramp up)\n",
    "\tvar zx: Array = [0, 0, 0, 0, []]\n\tif tri_built:\n\t\tzt = await _zones()   # ADD2b: zones with the shot body (ramp up)\n\t\tzx = await _zonetail()   # ADD3 E2 fix: the tail deck\n")
rep("\tif not zones_ok:\n\t\tverdict_ok = false\n",
    "\tif not zones_ok:\n\t\tverdict_ok = false\n"
    "\tvar tail_ok: bool = not want_tri or (int(zx[0]) == 4 and int(zx[1]) == 0 and int(zx[2]) > 0)\n"
    "\tprint(\"SHELLOPEN68 ZONETAIL: %s (ADD3 E2 fix, gate: the 4 tail-deck rounds read hull, no deck hit reads an engine zone); fixed rounds read hull %d of 4; 841 rounds down on the top deck: deck hits (y <= 7.85, > 3 cm outside both engine parts) %d, reading engine_l / engine_r %d; engine-zone hits > 3 cm outside the engine parts elsewhere (the drawn nacelles: report) %d; %s\" % [\n"
    "\t\t(\"ok\" if tail_ok else \"FAIL\") if want_tri else \"n/a\", int(zx[0]), int(zx[2]), int(zx[1]), int(zx[3]), \"; \".join(PackedStringArray(zx[4]))])\n"
    "\tif not tail_ok:\n\t\tverdict_ok = false\n")
open(sys.argv[2], 'w', newline='').write(t)
