#!/usr/bin/env python3
"""V69 TACMAPREAL (tacmapreal_v69) hook installer. Fiction: a video game.

Usage (from the package folder, pointing at a build's source folder):
  python -I tools/patch_tacmapreal_v69.py <source_dir>            # check every anchor, then apply
  python -I tools/patch_tacmapreal_v69.py <source_dir> --check    # check only, write nothing
  python -I tools/patch_tacmapreal_v69.py <source_dir> --revert   # put back the .tacmapreal_v69.bak copies, remove the copied files

Copies files/ (module, data file, gauge) into <source_dir> and adds 8 anchored edits in 2 files (the 3D map's terrain shader and tacmap3d.gd).
Every edit is a pass-through while tacmapreal_v69 is OFF (the shader blocks run only when real_on, which only the switch sets). Applies with or
without hexgrid_v69 (different anchors; either order). Anchors read from the V68 fold2 tree (Linux runner cache, 10 Dec 2026). Each anchor must be
found exactly once or nothing is written. Line endings are kept (LF or CRLF).
"""
import shutil
import sys
from pathlib import Path

MARK = "V69 TACMAPREAL"
TAG = "tacmapreal_v69"
HERE = Path(__file__).resolve().parent.parent
SH = "fps/v66/desert/tacmap3d_terrain.gdshader"
T3 = "fps/v66/desert/tacmap3d.gd"

UNIFORMS = """uniform bool real_on = false;       // V69 TACMAPREAL (tacmapreal_v69): the map draws the real ground from the world terrain's own textures (set by fps/v69/tacmapreal/tacmapreal.gd)
uniform sampler2D real_hmap : filter_nearest, repeat_disable;     // V69 TACMAPREAL: the world's 2 m height codes (RG8 = uint16), the same texture the world draws with
uniform sampler2D real_splat0 : filter_linear, repeat_disable;    // V69 TACMAPREAL: the world's 4 m splat: sand, packed (gravel roads/ramps/strip), rock, strata
uniform sampler2D real_splat1 : filter_linear, repeat_disable;    // V69 TACMAPREAL: glass, rubble
uniform float real_n = 6001.0;
uniform float real_step = 2.0;
uniform float real_half = 6000.0;
uniform float real_splat_n = 3001.0;
uniform float real_splat_step = 4.0;
uniform vec2 real_detail = vec2(3.0, 10.0);                 // V69 TACMAPREAL: per-pixel detail full under x m/px, gone past y m/px
uniform vec4 real_road = vec4(0.35, 0.85, 0.35, 0.25);      // V69 TACMAPREAL: road threshold, road / glass / rock strength
uniform float real_pad_m = 45.0;                            // V69 TACMAPREAL: packed ground this far out on every side = a pad, not a road
uniform float real_pad_fade = 0.75;                         // V69 TACMAPREAL: how much a pad's inside is faded (its edge stays bold)
uniform vec3 real_cols[3];                                  // V69 TACMAPREAL: road, glass, rock colours (by style)"""

FUNCS = """float real_code(ivec2 p) {   // V69 TACMAPREAL: one 2 m node of the world's own height texture
	p = clamp(p, ivec2(0), ivec2(int(real_n) - 1));
	vec2 rg = texelFetch(real_hmap, p, 0).rg;
	return floor(rg.r * 255.0 + 0.5) + floor(rg.g * 255.0 + 0.5) * 256.0;
}

float real_h(vec2 w) {   // V69 TACMAPREAL: the world's ground height at w (bilinear over 2 m nodes, as the world's terrain)
	vec2 g = (clamp(w, vec2(-real_half), vec2(real_half)) + vec2(real_half)) / real_step;
	ivec2 i = ivec2(floor(g));
	vec2 f = g - vec2(i);
	float a = real_code(i), b = real_code(i + ivec2(1, 0)), c = real_code(i + ivec2(0, 1)), d = real_code(i + ivec2(1, 1));
	return offset_m + mix(mix(a, b, f.x), mix(c, d, f.x), f.y) * code_m;
}
"""

FRAG_TOP = """	float tmr_h = v_h;   // V69 TACMAPREAL (tacmapreal_v69): per-pixel relief + ground marks from the world's own textures (off: the old 16 m relief)
	vec3 tmr_n = v_n;
	float tmr_k = 0.0, tmr_road = 0.0, tmr_rock = 0.0, tmr_glass = 0.0;
	if (real_on && v_skirt < 0.5) {
		float px = max(max(fwidth(v_w.x), fwidth(v_w.y)), 1e-3);
		tmr_k = 1.0 - smoothstep(real_detail.x, real_detail.y, px);
		vec2 suv = ((v_w + vec2(real_half)) / real_splat_step + 0.5) / real_splat_n;
		vec2 du = vec2(0.35 * px / real_splat_step / real_splat_n, 0.0);
		vec4 s0 = texture(real_splat0, suv);
		// zoomed out a 26 m road is thinner than a pixel: keep the strongest of 4 more taps across the pixel
		tmr_road = max(s0.g, max(max(texture(real_splat0, suv + du).g, texture(real_splat0, suv - du).g), max(texture(real_splat0, suv + du.yx).g, texture(real_splat0, suv - du.yx).g)));
		// a road is packed ground with open ground real_pad_m to a side; a base pad is packed all round: drawn as a faint tint with a bold edge
		vec2 dp = vec2(real_pad_m / real_splat_step / real_splat_n, 0.0);
		float wide = min(min(texture(real_splat0, suv + dp).g, texture(real_splat0, suv - dp).g), min(texture(real_splat0, suv + dp.yx).g, texture(real_splat0, suv - dp.yx).g));
		tmr_road *= 1.0 - real_pad_fade * smoothstep(real_road.x, real_road.x + 0.25, wide);
		tmr_rock = s0.b + s0.a * 0.6;
		tmr_glass = texture(real_splat1, suv).r;
		if (tmr_k > 0.001) {
			float st = max(real_step, px);
			float hx = real_h(v_w + vec2(st, 0.0)) - real_h(v_w - vec2(st, 0.0));
			float hz = real_h(v_w + vec2(0.0, st)) - real_h(v_w - vec2(0.0, st));
			tmr_n = normalize(mix(v_n, normalize(vec3(-hx * vex / (2.0 * st), 1.0, -hz * vex / (2.0 * st))), tmr_k));
			tmr_h = mix(v_h, real_h(v_w), tmr_k);
		}
	}
#define v_h tmr_h
#define v_n tmr_n"""

MARKS = """	if (real_on && v_skirt < 0.5) {   // V69 TACMAPREAL (tacmapreal_v69): rock and cliff faces, glassed ground, then gravel roads/ramps/the strip on top
		col = mix(col, real_cols[2], clamp(tmr_rock, 0.0, 1.0) * real_road.w * tmr_k);
		col = mix(col, real_cols[1], clamp(tmr_glass, 0.0, 1.0) * real_road.z);
		col = mix(col, real_cols[0], smoothstep(real_road.x, real_road.x + 0.25, tmr_road) * real_road.y);
	}"""

TM = 'load("res://fps/v69/tacmapreal/tacmapreal.gd")'
# (file, name, anchor, how, text). how: after = text goes on new line(s) after the anchor line; before = before the anchor line; between = between 2 anchor lines.
EDITS = [
    (SH, "uniforms", "uniform int zone_n = 0;", "before", UNIFORMS),
    (SH, "funcs", "void vertex() {", "before", FUNCS),
    (SH, "frag_top", "void fragment() {", "after", FRAG_TOP),
    (SH, "marks", "\tif (places) {   // each site's pad ring", "before", MARKS),
    (T3, "const", 'const TERRAIN_SHADER := preload("res://fps/v66/desert/tacmap3d_terrain.gdshader")', "after",
     'const TmrV69 := preload("res://fps/v69/tacmapreal/tacmapreal.gd")   # V69 TACMAPREAL (tacmapreal_v69): the map draws the real ground + buildings (off: nothing)'),
    (T3, "setup", "\tterrain_mi.material_override = tmat", "after",
     "\tTmrV69.map_setup(self)   # V69 TACMAPREAL (tacmapreal_v69): bind the world terrain's textures, start copying the world's buildings (off: nothing)"),
    (T3, "restyle", '\ttmat.set_shader_parameter("vex", vex)', "after",
     "\tTmrV69.restyle(self)   # V69 TACMAPREAL (tacmapreal_v69): road/building colours + height exaggeration follow (off: nothing)"),
    (T3, "open", '\t\tdrag = ""\n\t\tfor iid in vinfo.keys():', "between",
     "\t\tTmrV69.opened(self)   # V69 TACMAPREAL (tacmapreal_v69): copies follow their world pieces (moved, hidden, destroyed) (off: nothing)"),
]


def _read(p):
    b = p.read_bytes().decode("utf-8")
    crlf = "\r\n" in b
    return b.replace("\r\n", "\n"), crlf


def plan(src):
    errs, out = [], {}
    for rel in sorted({e[0] for e in EDITS}):
        p = src / rel
        if not p.exists():
            errs.append(f"missing {rel}")
            continue
        out[rel] = list(_read(p))
        if MARK in out[rel][0]:
            errs.append(f"{rel}: already has {MARK} hooks (applied before?)")
    if errs:
        return None, errs
    for rel, name, anchor, how, text in EDITS:
        t = out[rel][0]
        n = t.count(anchor)
        if n != 1:
            errs.append(f"{rel} [{name}]: anchor found {n} times (want 1): {anchor[:70]!r}")
            continue
        i = t.index(anchor)
        if how == "after":
            j = t.index("\n", i + len(anchor)) + 1 if "\n" in t[i + len(anchor):] else len(t)
            t = t[:j] + text + "\n" + t[j:]
        elif how == "before":
            j = t.rfind("\n", 0, i) + 1
            t = t[:j] + text + "\n" + t[j:]
        elif how == "between":   # anchor is two lines: put text between them
            a, b = anchor.split("\n", 1)
            t = t.replace(anchor, a + "\n" + text + "\n" + b, 1)
        out[rel][0] = t
    return (None, errs) if errs else (out, [])


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    src = Path(sys.argv[1]).resolve()
    mode = sys.argv[2] if len(sys.argv) > 2 else ""
    files = [p for p in (HERE / "files").rglob("*") if p.is_file()]
    if mode == "--revert":
        for rel in sorted({e[0] for e in EDITS}):
            bak = src / (rel + "." + TAG + ".bak")
            if bak.exists():
                shutil.copy2(bak, src / rel)
                bak.unlink()
                print("put back", rel)
        for f in files:
            d = src / f.relative_to(HERE / "files")
            if d.exists():
                d.unlink()
                print("removed", d.relative_to(src))
        return 0
    out, errs = plan(src)
    if errs:
        print("TACMAPREAL PATCH: NOT APPLIED")
        for e in errs:
            print("  -", e)
        return 1
    print(f"TACMAPREAL PATCH: all {len(EDITS)} anchors found exactly once")
    if mode == "--check":
        return 0
    for rel, (t, crlf) in out.items():
        p = src / rel
        shutil.copy2(p, src / (rel + "." + TAG + ".bak"))
        p.write_bytes((t.replace("\n", "\r\n") if crlf else t).encode("utf-8"))
        print("hooked", rel)
    for f in files:
        d = src / f.relative_to(HERE / "files")
        d.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(f, d)
        print("copied", d.relative_to(src))
    return 0


if __name__ == "__main__":
    sys.exit(main())
