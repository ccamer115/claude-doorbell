#!/bin/bash
# $1 = arm (on|off), $2 = log name
cd /tmp/w/src
REACH_STORMWARM_V70=$1 MESA_SHADER_CACHE_DISABLE=true MESA_GLSL=dump HOME=/tmp/run/home timeout 300 xvfb-run -a -s "-screen 0 1280x720x24" /tmp/gd/Godot_v4.7.2-stable_linux.x86_64 --path . --rendering-driver opengl3 --audio-driver Dummy --resolution 640x360 --script res://tests/v70stormwarm/ri_stormwarm.gd > /tmp/run/$2.raw 2>&1
python3 - "$2" <<'PY'
import sys,re
n=sys.argv[1]; L=open(f"/tmp/run/{n}.raw",errors="replace").read().split("\n")
inwin=False; progs=set(); keep=[]
for l in L:
    if l.startswith("STRIKE_BEGIN"): inwin=True
    if l.startswith("STRIKE_END"): inwin=False
    m=re.match(r"name: GLSL(\d+)",l)
    if m and inwin: progs.add(m.group(1))
    if l.startswith(("STORM","DESSTORM","STRIKE","SCRIPT ERROR","ERROR","Parse")) or "SCRIPT ERROR" in l: keep.append(l)
keep.append(f"GLSL_PROGRAMS_BUILT_IN_STRIKE_WINDOW {len(progs)} (Mesa GLSL dump; each id = one shader object)")
open(f"/tmp/run/{n}.log","w").write("\n".join(keep)+"\n")
print("\n".join(keep))
PY
