# CRV17B item 15 (L0 laptop, 13 Dec 2026): side-by-side review MP4 from the movie-writer AVIs. Fiction: a video game.
# blender -b --factory-startup -P compose_boost.py -- <out.mp4> <spec.json>
# spec: [{"label": "...", "now": "a.avi"|null, "new": "b.avi", "start": [now_start, new_start], "len": frames}, ...]
# A pair: left half NOW (REACH_BOOSTFX_V70=off), right half NEW (default), each the centre 640x720 of its 1280x720 frame. A single: full frame.
import bpy, sys, json

argv = sys.argv[sys.argv.index("--") + 1:]
out, spec = argv[0], json.load(open(argv[1], encoding="utf-8"))
sc = bpy.context.scene
sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = 1280, 720, 100
sc.render.fps = 30
se = sc.sequence_editor_create()
t = 1
ch = 1


def text(s, at, n, x, y, size=34):
    tx = se.strips.new_effect(name="t%d_%s" % (at, s[:8]), type="TEXT", channel=6, frame_start=at, frame_end=at + n)
    tx.text = s
    tx.font_size = size
    tx.location = (x, y)
    tx.anchor_x = "LEFT"
    tx.anchor_y = "BOTTOM"
    tx.use_shadow = True
    tx.use_box = True
    tx.box_color = (0, 0, 0, 0.55)
    return tx


def movie(path, at, src_start, n, chan, half):
    m = se.strips.new_movie(name="m%d_%d" % (at, chan), filepath=path, channel=chan, frame_start=at - src_start)
    m.frame_offset_start = src_start
    m.frame_final_duration = n
    m.frame_final_start = at
    if half is not None:
        m.crop.min_x = 320
        m.crop.max_x = 320
        m.transform.offset_x = -320 if half == "left" else 320
    return m


for row in spec:
    n = int(row["len"])
    if row.get("now"):
        movie(row["now"], t, int(row["start"][0]), n, 2, "left")
        movie(row["new"], t, int(row["start"][1]), n, 3, "right")
        text("NOW (boost FX off)", t, n, 0.03, 0.93, 30)
        text("NEW (CRV17B 15 boostfx)", t, n, 0.53, 0.93, 30)
    else:
        movie(row["new"], t, int(row["start"][1]), n, 3, None)
        text("REFERENCE (as built)", t, n, 0.03, 0.93, 30)
    text(row["label"], t, n, 0.03, 0.04, 30)
    t += n

sc.frame_start, sc.frame_end = 1, t - 1
r = sc.render
r.image_settings.file_format = "FFMPEG"
r.ffmpeg.format = "MPEG4"
r.ffmpeg.codec = "H264"
r.ffmpeg.constant_rate_factor = "MEDIUM"
r.ffmpeg.ffmpeg_preset = "GOOD"
r.ffmpeg.audio_codec = "NONE"
r.filepath = out
bpy.ops.render.render(animation=True)
print("COMPOSE done", out, t - 1, "frames")
