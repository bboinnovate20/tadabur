"""Tadabr's guide in 3D: builds, rigs, animates and renders him in Blender.

    blender -b -P tool/guide3d/guide3d.py -- <out_dir> [frames]

frames: "all" (default) or a comma list like "1,40,84" for test renders.
Original character (no outside assets): a toy-style young man in a white kufi
with a gold band, a short dark beard and a purple thobe. He walks in from the
left, turns to face you at the centre, smiles and blinks, then folds his arms.
Rendered with Cycles on a transparent background with a soft floor shadow.
"""

import math
import sys

import bmesh
import bpy
from mathutils import Vector

ARGS = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
OUT = ARGS[0] if ARGS else "/tmp/guide"
FRAMES = ARGS[1] if len(ARGS) > 1 else "all"
FPS, LAST = 24, 84

# ---------------------------------------------------------------- scene
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = "CYCLES"
scene.cycles.device = "CPU"
# Use the GPU when there is one (OptiX, then CUDA, then HIP); CPU otherwise.
try:
    prefs = bpy.context.preferences.addons["cycles"].preferences
    for kind in ("OPTIX", "CUDA", "HIP", "ONEAPI"):
        try:
            prefs.compute_device_type = kind
        except TypeError:
            continue
        prefs.get_devices()
        gpus = [d for d in prefs.devices if d.type == kind]
        if gpus:
            for d in prefs.devices:
                d.use = d.type == kind
            scene.cycles.device = "GPU"
            print(f"render device: {kind} {[d.name for d in gpus]}")
            break
except Exception as e:  # noqa: BLE001
    print(f"render device: CPU ({e})")
scene.cycles.samples = 48
scene.cycles.use_denoising = True
scene.render.film_transparent = True
scene.render.resolution_x, scene.render.resolution_y = 900, 700
scene.render.fps = FPS
scene.frame_start, scene.frame_end = 1, LAST
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"
scene.view_settings.view_transform = "Standard"
scene.view_settings.look = "None"


def mat(name, rgb, rough=0.55, sss=0.0, emit=0.0, sheen=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Roughness"].default_value = rough
    if sss:
        b.inputs["Subsurface Weight"].default_value = sss
        b.inputs["Subsurface Radius"].default_value = (1.0, 0.45, 0.3)
        b.inputs["Subsurface Scale"].default_value = 0.08
    if emit:
        b.inputs["Emission Color"].default_value = (*rgb, 1)
        b.inputs["Emission Strength"].default_value = emit
    if sheen:
        b.inputs["Sheen Weight"].default_value = sheen
    return m


def srgb(h):
    """Hex sRGB to linear RGB."""
    c = [int(h[i : i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)


SKIN = mat("skin", srgb("D9A07A"), 0.5, sss=0.25)
SKIN_DARK = mat("skin_dark", srgb("C78660"), 0.55, sss=0.2)
THOBE = mat("thobe", srgb("5B4BB4"), 0.72)
THOBE_DARK = mat("thobe_dark", srgb("43358F"), 0.7)
KUFI = mat("kufi", srgb("F4F2FB"), 0.6, sheen=0.3)
GOLD = mat("gold", srgb("D4AE52"), 0.35)
GOLD_INK = mat("gold_ink", srgb("8A6A1E"), 0.45)
HAIR = mat("hair", srgb("2B2530"), 0.85, sheen=0.5)
WHITE = mat("white", srgb("FFFFFF"), 0.25)
IRIS = mat("iris", srgb("6B3E22"), 0.2)
PUPIL = mat("pupil", srgb("140D09"), 0.1)
MOUTH = mat("mouth", srgb("5A2238"), 0.6)
TONGUE = mat("tongue", srgb("E0707F"), 0.5)
SHOE = mat("shoe", srgb("2F2A3A"), 0.5)
SPARK = mat("spark", srgb("FFFFFF"), 0.1, emit=4)


def smooth(o, level=2):
    for p in o.data.polygons:
        p.use_smooth = True
    if level:
        m = o.modifiers.new("sub", "SUBSURF")
        m.levels = m.render_levels = level
    return o


def add(o, material, parent=None):
    o.data.materials.append(material)
    if parent:
        o.parent = parent
    return o


def sphere(name, r, loc, scale=(1, 1, 1), material=SKIN, parent=None, seg=32):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, location=loc, segments=seg, ring_count=seg // 2)
    o = bpy.context.object
    o.name, o.scale = name, scale
    return add(smooth(o, 1), material, parent)


def empty(name, loc, parent=None):
    o = bpy.data.objects.new(name, None)
    scene.collection.objects.link(o)
    o.parent, o.location = parent, loc
    return o


def capsule(name, r, length, material, parent):
    """A rounded limb hanging down from its parent's origin."""
    bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=length, location=(0, 0, -length / 2), vertices=24)
    o = bpy.context.object
    o.name = name
    for v in o.data.vertices:  # round the ends
        if abs(v.co.z) > length / 2 - 1e-4:
            v.co.z *= 1.0 + r / length
    smooth(o, 2)
    add(o, material, parent)
    return o


def cut_sphere(name, r, keep, material, parent, loc=(0, 0, 0), solid=0.0):
    """A UV sphere keeping only vertices for which keep(co) is true."""
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, segments=48, ring_count=24, location=(0, 0, 0))
    o = bpy.context.object
    o.name = name
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not keep(v.co)], context="VERTS")
    bm.to_mesh(o.data)
    bm.free()
    if solid:
        s = o.modifiers.new("solid", "SOLIDIFY")
        s.thickness = solid
        s.offset = 1
    smooth(o, 2)
    add(o, material, parent)
    o.location = loc
    return o


# ---------------------------------------------------------------- character
root = empty("root", (0, 0, 0))
body = empty("body", (0, 0, 0), root)  # bobs while walking

# Thobe: a soft bell from the ankles to the shoulders.
bpy.ops.mesh.primitive_cone_add(
    radius1=0.66, radius2=0.46, depth=1.18, location=(0, 0, 0.71), vertices=48, end_fill_type="NOTHING"
)
thobe = smooth(bpy.context.object, 2)
thobe.name = "thobe"
add(thobe, THOBE, body)
chest = sphere("chest", 0.5, (0, 0, 1.3), (1.08, 0.86, 0.62), THOBE, body)
sphere("collar", 0.2, (0, 0, 1.56), (1.0, 1.0, 0.45), THOBE_DARK, body)
bpy.ops.mesh.primitive_cube_add(size=1, location=(0, -0.53, 1.0))
placket = smooth(bpy.context.object, 1)
placket.scale = (0.05, 0.02, 0.62)
placket.rotation_euler.x = math.radians(-9)
add(placket, THOBE_DARK, body)
for z in (1.28, 1.06, 0.84):
    sphere("button", 0.032, (0, -0.565 + (1.28 - z) * 0.08, z), material=GOLD, parent=body, seg=16)

# Feet (peeking out under the thobe).
feet = []
for side in (-1, 1):
    f = empty(f"foot_{side}", (0.2 * side, 0, 0.07), root)
    sphere("shoe", 0.13, (0, -0.06, 0), (0.85, 1.45, 0.6), SHOE, f)
    feet.append(f)

# Neck and head.
sphere("neck", 0.15, (0, 0, 1.62), (1, 1, 1.0), SKIN_DARK, body)
head = empty("head", (0, 0, 2.08), body)
sphere("face", 0.56, (0, 0, 0), (1.0, 0.96, 1.04), SKIN, head, seg=48)
for side in (-1, 1):
    sphere("ear", 0.12, (0.55 * side, 0.02, -0.02), (0.55, 0.45, 0.8), SKIN, head)
    sphere("cheek", 0.11, (0.3 * side, -0.43, -0.14), (1, 0.4, 0.8), mat("blush", srgb("E89A8A"), 0.6, sss=0.2), head)

# Kufi: white dome with a gold embroidered band.
cut_sphere("kufi", 0.585, lambda c: c.z > 0.17, KUFI, head, loc=(0, 0.01, 0.0))
bpy.ops.mesh.primitive_cylinder_add(radius=0.578, depth=0.13, location=(0, 0.01, 0.2), vertices=64)
band = smooth(bpy.context.object, 1)
band.name = "band"
add(band, GOLD, head)
for i in range(14):
    a = math.radians(-90 - 65 + i * (130 / 13))
    bpy.ops.mesh.primitive_cube_add(size=0.05, location=(0.585 * math.cos(a), 0.585 * math.sin(a) + 0.01, 0.2))
    d = bpy.context.object
    d.rotation_euler = (math.radians(45), 0, a + math.pi / 2)
    d.scale = (1, 0.3, 1)
    add(d, GOLD_INK, head)

# Beard: a shell along the jaw with a window for the mouth.
def beard_keep(c):
    # Jaw and chin, with short sideburns; the cheeks stay clear.
    if c.z > (0.0 if abs(c.x) > 0.44 else -0.27 if abs(c.x) < 0.3 else -0.12):
        return False
    if c.y > 0.25:  # not behind the head
        return False
    mouth = c.y < -0.3 and -0.33 < c.z < -0.12 and abs(c.x) < 0.2
    return not mouth


cut_sphere("beard", 0.562, beard_keep, HAIR, head, solid=0.035).scale = (1.0, 0.97, 1.04)
sphere("goatee", 0.13, (0, -0.47, -0.42), (0.9, 0.7, 0.9), HAIR, head)
moustache = sphere("moustache", 0.1, (0, -0.545, -0.12), (1.7, 0.45, 0.42), HAIR, head)

# Mouth: a smile bowl (open smile) that widens.
mouth = empty("mouth", (0, -0.535, -0.2), head)
cut_sphere("mouth_inner", 0.11, lambda c: c.z < 0.012, MOUTH, mouth)
mouth.children[-1].scale = (1.2, 0.45, 1.0)
bpy.ops.mesh.primitive_cube_add(size=1, location=(0, -0.02, -0.012))
teeth = smooth(bpy.context.object, 1)
teeth.scale = (0.2, 0.03, 0.03)
add(teeth, WHITE, mouth)
sphere("tongue", 0.05, (0, -0.02, -0.075), (1.2, 0.5, 0.5), TONGUE, mouth)

# Eyes, brows, nose.
eyes = []
for side in (-1, 1):
    e = empty(f"eye_{side}", (0.2 * side, -0.47, 0.06), head)
    sphere("eye_white", 0.105, (0, 0, 0), (1, 0.55, 1.08), WHITE, e)
    sphere("iris", 0.065, (0, -0.045, -0.005), (1, 0.4, 1), IRIS, e)
    sphere("pupil", 0.034, (0, -0.06, -0.005), (1, 0.4, 1), PUPIL, e)
    sphere("shine", 0.016, (-0.025, -0.075, 0.03), material=SPARK, parent=e, seg=12)
    eyes.append(e)
brows = []
for side in (-1, 1):
    b = empty(f"brow_{side}", (0.2 * side, -0.5, 0.24), head)
    o = sphere("brow", 0.1, (0, 0, 0), (1.25, 0.35, 0.3), HAIR, b)
    o.rotation_euler.y = math.radians(10 * side)  # arched, kind
    brows.append(b)
sphere("nose", 0.075, (0, -0.565, -0.06), (1, 0.9, 0.85), SKIN_DARK, head)

# Arms: shoulder -> upper arm (sleeve) -> elbow -> forearm (sleeve) -> hand.
arms = {}
for side in (-1, 1):
    sh = empty(f"shoulder_{side}", (0.5 * side, 0, 1.42), body)
    capsule("upper", 0.13, 0.42, THOBE, sh)
    el = empty(f"elbow_{side}", (0, 0, -0.42), sh)
    capsule("fore", 0.12, 0.36, THOBE, el)
    sphere("cuff", 0.12, (0, 0, -0.37), (1, 1, 0.35), THOBE_DARK, el)
    sphere("hand", 0.115, (0, 0, -0.46), (1, 0.85, 1.05), SKIN, el)
    arms[side] = (sh, el)

# (No floor: the app draws a soft ground shadow under him.)

# ---------------------------------------------------------------- light and camera
def area(name, loc, energy, size, rgb=(1, 1, 1)):
    d = bpy.data.lights.new(name, "AREA")
    d.energy, d.size, d.color = energy, size, rgb
    o = bpy.data.objects.new(name, d)
    scene.collection.objects.link(o)
    o.location = loc
    o.rotation_euler = (Vector((0, 0, 1.3)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()


area("key", (-3.5, -5, 5), 560, 5, (1.0, 0.96, 0.9))
area("fill", (4, -4, 2.5), 300, 5, (0.85, 0.88, 1.0))
area("rim", (1.5, 4, 4), 500, 3, (0.9, 0.85, 1.0))
world = bpy.data.worlds.new("world")
world.use_nodes = True
world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.75, 0.74, 0.85, 1)
world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.6
scene.world = world

cam_data = bpy.data.cameras.new("cam")
cam_data.lens = 88
cam = bpy.data.objects.new("cam", cam_data)
scene.collection.objects.link(cam)
cam.location = (0, -9, 1.5)
cam.rotation_euler = (math.radians(90), 0, 0)
scene.camera = cam

# ---------------------------------------------------------------- animation
def key(o, path, frame, value):
    setattr(o, path, value)
    o.keyframe_insert(data_path=path, frame=frame)


WALK_END, TURN_END, SMILE, FOLD_START, FOLD_END = 40, 50, 54, 58, 76

# Walk in from the left at a three-quarter angle, then turn to face you.
for f in range(1, WALK_END + 1):
    t = (f - 1) / (WALK_END - 1)
    ease = 1 - (1 - t) ** 2
    phase = (f - 1) / 10 * math.pi  # one step per 10 frames
    key(root, "location", f, (-3.2 + 3.2 * ease, 0.25 * (1 - ease), 0))
    key(body, "location", f, (0, 0, 0.045 * abs(math.sin(phase)) * (1 - t * 0.8)))
    key(body, "rotation_euler", f, (0, math.radians(2.5 * math.sin(phase)) * (1 - t), 0))
    for i, foot in enumerate(feet):
        s = math.sin(phase + i * math.pi) * (1 - t * 0.85)
        key(foot, "location", f, (foot.location.x, -0.16 * s, 0.07 + max(0, 0.05 * s)))
    for side, (sh, el) in arms.items():
        swing = math.sin(phase + (0 if side < 0 else math.pi)) * (1 - t * 0.7)
        key(sh, "rotation_euler", f, (math.radians(22 * swing), 0, math.radians(6 * side)))
        key(el, "rotation_euler", f, (math.radians(-12 - 8 * abs(swing)), 0, 0))
key(root, "rotation_euler", 1, (0, 0, math.radians(55)))
key(root, "rotation_euler", WALK_END - 8, (0, 0, math.radians(45)))
key(root, "rotation_euler", TURN_END, (0, 0, 0))
key(head, "rotation_euler", WALK_END, (0, 0, 0))
key(head, "rotation_euler", TURN_END + 2, (math.radians(-4), 0, math.radians(-6)))  # a friendly tilt
key(head, "rotation_euler", LAST, (math.radians(-3), 0, math.radians(-4)))
for foot in feet:
    key(foot, "location", TURN_END, (foot.location.x, 0, 0.07))
key(body, "location", TURN_END, (0, 0, 0))

# Smile: the mouth opens wider and the brows lift.
key(mouth, "scale", 1, (0.75, 1, 0.55))
key(mouth, "scale", TURN_END - 2, (0.75, 1, 0.55))
key(mouth, "scale", SMILE + 2, (1.12, 1, 1.0))
for b in brows:
    key(b, "location", TURN_END - 2, b.location.copy())
    key(b, "location", SMILE + 2, b.location + Vector((0, 0, 0.035)))
# Blink.
for e in eyes:
    for f, z in ((1, 1.0), (60, 1.0), (62, 0.1), (64, 1.0), (LAST, 1.0)):
        key(e, "scale", f, (1, 1, z))

# Fold the arms: upper arms come forward, forearms cross over the chest.
for side, (sh, el) in arms.items():
    key(sh, "rotation_euler", FOLD_START, (math.radians(-4), 0, math.radians(6 * side)))
    key(el, "rotation_euler", FOLD_START, (math.radians(-14), 0, 0))
    # Solved so each forearm lies across the chest, pointing (-0.85, -0.5, 0.1)
    # for the right arm (mirrored for the left): upper arm 45 deg forward, then
    # the elbow bends 25 deg down and 71 deg in. The right forearm rests over.
    over = side > 0
    key(sh, "rotation_euler", FOLD_END, (math.radians(-45), 0, 0))
    key(el, "rotation_euler", FOLD_END, (math.radians(-25), math.radians(71 * side), 0))
    key(sh, "location", FOLD_END, sh.location + Vector((0, -0.05 if over else 0.0, 0.05 if over else 0.0)))

# ---------------------------------------------------------------- render
frames = range(1, LAST + 1) if FRAMES == "all" else [int(x) for x in FRAMES.split(",")]
for f in frames:
    scene.frame_set(f)
    scene.render.filepath = f"{OUT}/frame_{f:03d}.png"
    bpy.ops.render.render(write_still=True)
    print(f"rendered {f}")
