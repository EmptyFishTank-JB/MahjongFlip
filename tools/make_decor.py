"""Models the holiday pieces and renders each one to assets/decor/<name>.png, with
its own soft shadow, seen from the angle the table is. Needs Blender:

    blender -b --factory-startup --python tools/make_decor.py -- [name ...] [--quick]

The places that glow in the game are written to scripts/decor_lights.gd.
"""
import json
import math
import os
import random
import re
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Euler, Matrix, Vector
from bpy_extras.object_utils import world_to_camera_view

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "decor")
ELEVATION = math.radians(37)
LYING = {"coin", "coins", "cane"}  # seen as steeply as the tiles, which lie flat too
STEEP = math.pi / 2 - 0.4
TAU = math.tau
GLYPHS = "C:/Windows/Fonts/msjhbd.ttc"  # a bold Chinese font that comes with Windows
RED, GREEN, GOLD = "c3161c", "14713a", "f0b429"
lights = []  # glowing places in the piece being made: spot, radius, colour


# --- Paint ---

def rgb(code):
    """A hex colour in the linear light Blender works in."""
    def lin(v):
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    return tuple(lin(int(code[i:i + 2], 16) / 255) for i in (0, 2, 4)) + (1.0,)


class Paint:
    """One material, with small helpers for wiring patterns together."""

    def __init__(self, color, rough=0.5, metal=0.0, wax=0.0, coat=0.0, fuzz=0.0, bump=None, glow=0.0, mottle=0.0, wax_scale=0.12):
        self.made = bpy.data.materials.new("paint")
        self.made.use_nodes = True
        self.nodes = self.made.node_tree.nodes
        self.links = self.made.node_tree.links
        self.main = next(n for n in self.nodes if n.type == "BSDF_PRINCIPLED")
        self.color = rgb(color)
        put = {"Base Color": self.color, "Roughness": rough, "Metallic": metal, "Subsurface Weight": wax,
               "Subsurface Scale": wax_scale, "Coat Weight": coat, "Coat Roughness": 0.08, "Sheen Weight": fuzz,
               "Emission Color": self.color, "Emission Strength": glow}
        for name, value in put.items():
            self.main.inputs[name].default_value = value
        if wax:
            self.main.inputs["Subsurface Radius"].default_value = (1.0, 0.6, 0.4)
        self.place = self.node("ShaderNodeTexCoord").outputs["Object"]
        if mottle:
            cloud = self.noise(3.5, 5)
            self.shade(self.math("MULTIPLY_ADD", cloud, mottle * 2, 1 - mottle))
        if bump:
            self.bump(self.noise(bump[0], 6), bump[1])

    def node(self, kind, **settings):
        made = self.nodes.new(kind)
        for name, value in settings.items():
            setattr(made, name, value)
        return made

    def wire(self, into, value):
        if hasattr(value, "links"):
            self.links.new(value, into)
        else:
            into.default_value = value

    def math(self, how, a, b=0.0, c=0.0):
        made = self.node("ShaderNodeMath", operation=how)
        for slot, value in zip(made.inputs, (a, b, c)):
            self.wire(slot, value)
        return made.outputs[0]

    def noise(self, scale, detail=4):
        made = self.node("ShaderNodeTexNoise")
        self.wire(made.inputs["Vector"], self.place)
        made.inputs["Scale"].default_value = scale
        made.inputs["Detail"].default_value = detail
        return made.outputs[0]

    def uv(self):
        split = self.node("ShaderNodeSeparateXYZ")
        self.links.new(self.node("ShaderNodeTexCoord").outputs["UV"], split.inputs[0])
        return split.outputs[0], split.outputs[1]

    def xyz(self):
        split = self.node("ShaderNodeSeparateXYZ")
        self.links.new(self.place, split.inputs[0])
        return split.outputs

    def bump(self, height, strength, distance=0.03):
        made = self.node("ShaderNodeBump")
        made.inputs["Strength"].default_value = strength
        made.inputs["Distance"].default_value = distance
        self.wire(made.inputs["Height"], height)
        if self.main.inputs["Normal"].links:
            self.links.new(self.main.inputs["Normal"].links[0].from_socket, made.inputs["Normal"])
        self.links.new(made.outputs[0], self.main.inputs["Normal"])

    def base(self):
        slot = self.main.inputs["Base Color"]
        return slot.links[0].from_socket if slot.links else tuple(slot.default_value)

    def mix(self, amount, color, how="MIX"):
        """Paints `color` over what's there, where `amount` is 1."""
        made = self.node("ShaderNodeMix", data_type="RGBA", blend_type=how)
        self.wire(made.inputs[0], amount)
        self.wire(made.inputs[6], self.base())
        self.wire(made.inputs[7], rgb(color) if isinstance(color, str) else color)
        self.links.new(made.outputs[2], self.main.inputs["Base Color"])
        return self

    def shade(self, value):
        grey = self.node("ShaderNodeCombineColor")
        for slot in grey.inputs[:3]:
            self.wire(slot, value)
        return self.mix(1.0, grey.outputs[0], "MULTIPLY")

    def grooves(self, dark):
        """Darker where a turned shape dips in."""
        found = self.node("ShaderNodeAttribute", attribute_name="dip")
        return self.mix(self.math("MULTIPLY", found.outputs["Fac"], 1.0), dark)

    def stripes(self, color, along, around, share, soft=0.02, start=0.0):
        """Bands across UV: `along` per unit of length, `around` per turn."""
        u, v = self.uv()
        t = self.math("FRACT", self.math("ADD", self.math("MULTIPLY_ADD", u, along, start), self.math("MULTIPLY", v, around)))
        near = self.math("ABSOLUTE", self.math("SUBTRACT", t, 0.5))
        edge = self.node("ShaderNodeMapRange", interpolation_type="SMOOTHSTEP")
        self.wire(edge.inputs[0], near)
        edge.inputs[1].default_value = share / 2 - soft
        edge.inputs[2].default_value = share / 2 + soft
        edge.inputs[3].default_value = 1.0
        edge.inputs[4].default_value = 0.0
        return self.mix(edge.outputs[0], color)

    def dots(self, color, scale, radius, shift=0.0):
        u, v = self.uv()
        parts = []
        for side in (u, v):
            t = self.math("FRACT", self.math("MULTIPLY_ADD", side, scale, shift))
            parts.append(self.math("POWER", self.math("ABSOLUTE", self.math("SUBTRACT", t, 0.5)), 2.0))
        far = self.math("SQRT", self.math("ADD", *parts))
        return self.mix(self.math("LESS_THAN", far, radius), color)


SNOW = dict(color="dfe8f3", rough=0.75, wax=0.5, bump=(55, 0.35))
ICING = dict(color="fbf9f4", rough=0.35, wax=0.5, coat=0.3)
METAL = dict(color="e8b23a", rough=0.22, metal=1.0)


# --- Shapes ---

def spline(points, steps):
    """A smooth line through the points."""
    out = []
    p = [Vector(q) for q in points]
    p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
    for i in range(1, len(p) - 2):
        for s in range(steps):
            t = s / steps
            a, b, c, d = p[i - 1:i + 3]
            out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out + [p[-2]]


def shape(verts, faces, paint, uvs=None, at=(0, 0, 0), turn=(0, 0, 0), big=1.0, smooth=True, dips=None):
    mesh = bpy.data.meshes.new("shape")
    mesh.from_pydata([tuple(v) for v in verts], [], faces)
    if uvs:
        layer = mesh.uv_layers.new()
        for loop, uv in zip(layer.data, uvs):
            loop.uv = uv
    if dips:
        mesh.attributes.new("dip", "FLOAT", "POINT").data.foreach_set("value", dips)
    mesh.polygons.foreach_set("use_smooth", [smooth] * len(faces))
    mesh.update()
    return stand(mesh, paint, at, turn, big)


def stand(mesh, paint, at=(0, 0, 0), turn=(0, 0, 0), big=1.0):
    made = bpy.data.objects.new("part", mesh)
    if paint and hasattr(mesh, "materials") and not mesh.materials:
        mesh.materials.append(paint.made)
    made.location = at
    made.rotation_euler = turn
    made.scale = (big,) * 3 if isinstance(big, (int, float)) else big
    bpy.context.scene.collection.objects.link(made)
    return made


def grid(rows, around, paint, loop=True, **more):
    """Skins rows of points, each going round once. rows[i] = [(point, uv), ...]"""
    verts, uvs, faces = [], [], []
    wide = len(rows[0][0])
    for points, _ in rows:
        verts += points
    for i in range(len(rows) - 1):
        for j in range(wide if loop else wide - 1):
            k = (j + 1) % wide
            faces.append((i * wide + j, i * wide + k, (i + 1) * wide + k, (i + 1) * wide + j))
            a, b = rows[i][1], rows[i + 1][1]
            uvs += [(a, j / wide), (a, (j + 1) / wide), (b, (j + 1) / wide), (b, j / wide)]
    return shape(verts, faces, paint, uvs, **more)


def spin(side, paint, ripple=None, smooth_steps=6, around=96, wave=None, dip=None, **more):
    """Turns a side view of (radius, height) into a solid, like a pot on a wheel."""
    line = spline([(r, 0, z) for r, z in side], smooth_steps) if smooth_steps else [Vector((r, 0, z)) for r, z in side]
    rows, dips, long = [], [], 0.0
    for i, p in enumerate(line):
        if i:
            long += (p - line[i - 1]).length
        ring = []
        for j in range(around):
            angle = TAU * j / around
            r = max(p.x, 0.0) * (ripple(angle, p.z) if ripple else 1.0)
            ring.append(Vector((math.cos(angle) * r, math.sin(angle) * r, p.z + (wave(angle, r) if wave else 0.0))))
            dips.append(dip(angle, p.z) if dip else 0.0)
        rows.append((ring, long))
    return grid(rows, around, paint, dips=dips if dip else None, **more)


def tube(path, radius, paint, steps=8, around=24, lumps=None, **more):
    """A rod along a path. `radius` is a number, or a list along the path."""
    line = spline(path, steps) if steps else [Vector(p) for p in path]
    rows, long, side = [], 0.0, None
    for i, p in enumerate(line):
        ahead = (line[min(i + 1, len(line) - 1)] - line[max(i - 1, 0)]).normalized()
        if side is None:
            side = ahead.cross(Vector((0, 1, 0)) if abs(ahead.y) < 0.9 else Vector((1, 0, 0)))
        side = (side - ahead * side.dot(ahead)).normalized()
        up = ahead.cross(side)
        if i:
            long += (p - line[i - 1]).length
        t = i / (len(line) - 1)
        if isinstance(radius, (int, float)):
            r = radius
        else:
            k = min(int(t * (len(radius) - 1)), len(radius) - 2)
            r = radius[k] + (radius[k + 1] - radius[k]) * (t * (len(radius) - 1) - k)
        rows.append(([p + (side * math.cos(TAU * j / around) + up * math.sin(TAU * j / around)) * r * (lumps(TAU * j / around, long) if lumps else 1.0) for j in range(around)], long))
    # round both ends off
    for end, step in ((0, -1), (-1, 1)):
        ring, long_at = rows[end]
        middle = sum(ring, Vector()) / around
        r = (ring[0] - middle).length
        out = (line[0] - line[1]).normalized() if end == 0 else (line[-1] - line[-2]).normalized()
        for k in range(1, 6):
            a = k / 5 * math.pi / 2
            row = ([middle + (q - middle) * max(math.cos(a), 0.001) + out * r * math.sin(a) for q in ring], long_at + step * r * math.sin(a))
            rows.insert(0, row) if end == 0 else rows.append(row)
    return grid(rows, around, paint, **more)


def ball(at, radius, paint, stretch=(1, 1, 1), turn=(0, 0, 0), lumps=0.0, fine=48):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=fine, ring_count=fine // 2, radius=radius, location=at, rotation=turn)
    made = bpy.context.object
    made.scale = stretch
    made.data.materials.append(paint.made)
    made.data.polygons.foreach_set("use_smooth", [True] * len(made.data.polygons))
    if lumps:
        cloud = bpy.data.textures.new("lumps", "CLOUDS")
        cloud.noise_scale = radius * 0.75
        bend = made.modifiers.new("lumps", "DISPLACE")
        bend.texture = cloud
        bend.strength = lumps
        bend.texture_coords = "GLOBAL"
    return made


def bevel(made, width, segments=4):
    round_off = made.modifiers.new("bevel", "BEVEL")
    round_off.width = width
    round_off.segments = segments
    round_off.limit_method = "ANGLE"
    made.data.polygons.foreach_set("use_smooth", [True] * len(made.data.polygons))
    even = made.modifiers.new("even", "WEIGHTED_NORMAL")
    even.keep_sharp = True
    return made


def box(at, size, paint, turn=(0, 0, 0), round_by=0.02):
    x, y, z = (s / 2 for s in size)
    verts = [(a * x, b * y, c * z) for a in (-1, 1) for b in (-1, 1) for c in (-1, 1)]
    faces = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    uvs = []
    for face in faces:  # in real sizes, so patterns aren't stretched
        spots = [Vector(verts[i]) for i in face]
        flat = [k for k in range(3) if len({round(p[k], 5) for p in spots}) > 1]
        uvs += [(p[flat[0]], p[flat[1]]) for p in spots]
    made = shape(verts, faces, paint, uvs, at=at, turn=turn)
    return bevel(made, round_by) if round_by else made


def slab(outline, thick, paint, at=(0, 0, 0), turn=(0, 0, 0), round_by=0.02):
    """A cut-out of (x, z) points standing up, facing the front."""
    n = len(outline)
    verts = [(x, -thick / 2, z) for x, z in outline] + [(x, thick / 2, z) for x, z in outline]
    faces = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))]
    faces += [(i + n, (i + 1) % n + n, (i + 1) % n, i) for i in range(n)]
    made = shape(verts, faces, paint, at=at, turn=turn, smooth=False)
    return bevel(made, round_by) if round_by else made


def strip(path, wide, paint, at=(0, 0, 0), turn=(0, 0, 0), thick=0.012, across=(0, 1, 0), steps=8, big=1.0):
    """Ribbon along a path. `wide` can be a list, to pinch it."""
    line = spline(path, steps)
    rows, long = [], 0.0
    for i, p in enumerate(line):
        if i:
            long += (p - line[i - 1]).length
        t = i / (len(line) - 1) * (len(wide) - 1) if isinstance(wide, list) else 0
        w = wide if not isinstance(wide, list) else wide[int(min(t, len(wide) - 2))] * (1 - (t - int(min(t, len(wide) - 2)))) + wide[int(min(t, len(wide) - 2)) + 1] * (t - int(min(t, len(wide) - 2)))
        rows.append(([p + Vector(across) * w * (j / 6 - 0.5) for j in range(7)], long))
    made = grid(rows, 7, paint, loop=False, at=at, turn=turn, big=big)
    made.modifiers.new("thick", "SOLIDIFY").thickness = thick
    return made


def bow(at, big, paint, turn=(0, 0, 0)):
    """A tied ribbon bow, four loops and two tails."""
    base = Matrix.Translation(at) @ Euler(turn).to_matrix().to_4x4()
    parts = []
    for way, size, lift in ((0.35, 1.0, 0.0), (math.pi - 0.35, 1.0, 0.0), (-0.75, 0.8, 0.03), (math.pi + 0.75, 0.8, 0.03)):
        loop = [(0, 0, 0.02), (0.16, 0, 0.16), (0.36, 0, 0.22), (0.47, 0, 0.13), (0.38, 0, 0.03), (0.18, 0, 0.01), (0, 0, 0.0)]
        made = strip(loop, [0.05, 0.17, 0.21, 0.21, 0.20, 0.15, 0.05], paint)
        made.matrix_world = base @ Matrix.Translation((0, 0, lift)) @ Matrix.Rotation(way, 4, "Z") @ Matrix.Scale(size, 4)
        parts.append(made)
    for way in (-1.15, -2.0):
        made = strip([(0, 0, 0.03), (0.18, 0, 0.06), (0.36, 0, 0.0), (0.52, 0, 0.035)], [0.05, 0.13, 0.15, 0.16], paint)
        made.matrix_world = base @ Matrix.Rotation(way, 4, "Z")
        parts.append(made)
    knot = ball((0, 0, 0), 0.075, paint, (1.1, 1.0, 0.85))
    knot.matrix_world = base @ Matrix.Translation((0, 0, 0.06)) @ Matrix.Diagonal((1.1, 1.0, 0.85, 1.0))
    for made in parts + [knot]:
        made.matrix_world = made.matrix_world @ Matrix.Scale(1.0, 4)
        made.matrix_world = base @ Matrix.Scale(big, 4) @ base.inverted() @ made.matrix_world


def glow(at, radius, color):
    lights.append((Vector(at), radius, color))


def lamp(at, power, color, size=0.05):
    made = bpy.data.lights.new("lamp", "POINT")
    made.energy = power
    made.color = rgb(color)[:3]
    made.shadow_soft_size = size
    spot = bpy.data.objects.new("lamp", made)
    spot.location = at
    bpy.context.scene.collection.objects.link(spot)


def star(points, outer, inner):
    return [((outer if i % 2 == 0 else inner) * math.cos(math.pi / 2 + math.pi * i / points), (outer if i % 2 == 0 else inner) * math.sin(math.pi / 2 + math.pi * i / points)) for i in range(points * 2)]


# --- Christmas ---

def tree():
    random.seed(4)
    needle = Paint("2f9448", 0.5, wax=0.2)
    pick = needle.node("ShaderNodeAttribute", attribute_name="dip")
    needle.mix(needle.math("LESS_THAN", pick.outputs["Fac"], 0.35), "1a6a34")
    needle.mix(needle.math("GREATER_THAN", pick.outputs["Fac"], 0.86), "e6f0f5")
    branches = []
    for _ in range(4):  # a few different branches, used over and over
        verts, faces, dips = [], [], []
        twigs = [(Vector((0, 0, 0)), Vector((1, 0, 0)), 1.0)]
        for i in range(9):
            t = 0.18 + i * 0.085
            side = 1 if i % 2 else -1
            twigs.append((Vector((t, 0, 0)), Vector((0.8, side * 0.62, random.uniform(-0.05, 0.12))).normalized(), 0.50 * (1.08 - t)))
        for start, way, long in twigs:
            for i in range(int(130 * long) + 16):
                at = start + way * long * random.random()
                around = random.random() * TAU
                side = way.cross(Vector((0, 0, 1))).normalized()
                out = side * math.cos(around) + side.cross(way) * math.sin(around)
                tip = at + (way * random.uniform(0.6, 1.1) + out).normalized() * random.uniform(0.09, 0.14)
                wide = way.cross(tip - at).normalized() * 0.010
                n = len(verts)
                verts += [at - wide, at + wide, tip]
                faces.append((n, n + 1, n + 2))
                dips += [random.random() * 0.85 if math.sin(around) > -0.2 or random.random() < 0.7 else 0.9] * 3
                if tip.z > 0.075 and random.random() < 0.30:
                    dips[-3:] = [0.95] * 3
        made = shape(verts, faces, needle, smooth=False, dips=dips)
        branches.append(made.data)
        bpy.data.objects.remove(made)
    rows = 13
    for row in range(rows):
        t = row / (rows - 1)
        z = 0.62 + 1.62 * t
        reach = 0.74 * (1 - t) ** 0.92 + 0.09
        count = int(19 * (1 - t) + 6)
        for i in range(count):
            angle = TAU * (i + 0.5 * (row % 2)) / count + random.uniform(-0.1, 0.1)
            tip = 0.30 - 0.75 * t + random.uniform(-0.08, 0.08)
            stand(random.choice(branches), None, (0, 0, z), (random.uniform(-0.3, 0.3), tip, angle), reach * random.uniform(0.92, 1.06))
    for i in range(3):
        stand(branches[i], None, (0, 0, 2.22), (0, -1.35, TAU * i / 3), 0.20)
    spin([(0.0, 0.60), (0.38, 0.62), (0.0, 2.1)], Paint("0b2e18", 0.9), smooth_steps=0)
    tube([(0, 0, 0.1), (0, 0, 0.8)], 0.09, Paint("5a3a22", 0.8, bump=(20, 0.6)))
    spin([(0, 0.0), (0.23, 0.0), (0.25, 0.02), (0.31, 0.27), (0.335, 0.29), (0.335, 0.34), (0.30, 0.345), (0.28, 0.30), (0, 0.29)], Paint(RED, 0.3, coat=0.6), smooth_steps=0)
    spin([(0.275, 0.13), (0.285, 0.15), (0.291, 0.18), (0.284, 0.20)], Paint(**METAL), smooth_steps=0)

    def on_cone(t, angle, out=0.0):
        r = (0.74 * (1 - t) ** 0.92 + 0.09) * 0.95 + out
        return Vector((r * math.cos(angle), r * math.sin(angle), 0.60 + 1.62 * t - 0.16 * (1 - t)))
    beads = Paint(**METAL)
    for i in range(210):  # a string of gold beads winding up
        t = i / 209 * 0.93
        ball(on_cone(t, t * TAU * 4.6, 0.02) + Vector((0, 0, 0.018 * math.sin(i * 0.9))), 0.017, beads, fine=12)
    colors = [RED, "1c56b8", GOLD, "a01b7a", "c9d3dc"]
    paints = [Paint(c, 0.16, metal=0.55, coat=1.0) for c in colors]
    for i in range(42):
        t = 0.02 + 0.86 * (i / 41) ** 1.15
        angle = i * 2.39996 + 0.5
        at = on_cone(t, angle, 0.015) - Vector((0, 0, 0.055))
        size = 0.066 * (1 - 0.35 * t)
        ball(at, size, paints[i % 5], fine=28)
        spin([(0, 0), (0.018, 0), (0.018, 0.022), (0, 0.024)], beads, smooth_steps=0, around=16, at=at + Vector((0, 0, size * 0.95)))
    bulbs = ["ff5a3c", "ffd257", "5cff8a", "62b4ff", "ff7ad9"]
    shine = [Paint(c, 0.3, glow=5.0) for c in bulbs]
    for i in range(46):
        t = 0.93 * i / 45
        angle = i * 2.39996 + 1.9
        at = on_cone(t, angle, 0.045)
        ball(at, 0.021, shine[i % 5], (1, 1, 1.5), fine=14)
        if math.sin(angle) < -0.25 and i % 2 == 0:
            glow(at, 0.11, bulbs[i % 5])
    points = star(5, 0.20, 0.085)
    verts = [(x, 0, z) for x, z in points] + [(0, -0.055, 0), (0, 0.055, 0)]
    faces = [(i, (i + 1) % 10, 10) for i in range(10)] + [((i + 1) % 10, i, 11) for i in range(10)]
    shape(verts, faces, Paint("ffc93c", 0.3, metal=0.5, coat=0.5, glow=0.25), at=(0, 0, 2.44), smooth=False, turn=(0, 0, -0.1))
    glow((0, -0.05, 2.44), 0.32, "ffe08a")


def snowman():
    snow = Paint(**SNOW)
    ball((0, 0, 0.42), 0.50, snow, (1, 1, 0.92), lumps=0.10, fine=96)
    ball((0, 0, 1.06), 0.36, snow, lumps=0.07, fine=96)
    ball((0, 0, 1.55), 0.27, snow, lumps=0.025, fine=96)
    coal = Paint("15161a", 0.45, bump=(18, 0.9))
    for x in (-0.095, 0.095):
        ball((x, -0.243, 1.625), 0.036, coal, (1, 0.7, 1.1), lumps=0.008)
    for i in range(6):
        x = (i - 2.5) * 0.048
        ball((x, -0.262 + abs(x) * 0.25, 1.435 + x * x * 3.2), 0.019, coal, lumps=0.005)
    for z, y in ((1.20, -0.335), (1.06, -0.365), (0.92, -0.345)):
        ball((0, y, z), 0.037, coal, (1, 0.6, 1), lumps=0.008)
    carrot = Paint("ee6d12", 0.55, wax=0.3, bump=(14, 0.3))
    tube([(0, -0.22, 1.545), (0.004, -0.36, 1.54), (0.02, -0.56, 1.52)], [0.050, 0.047, 0.038, 0.026, 0.008], carrot, lumps=lambda a, l: 1 + 0.05 * math.sin(l * 95))
    # a knitted scarf
    wool = Paint(RED, 0.9, fuzz=0.7)
    path = [(0.262 * math.cos(TAU * i / 24), 0.262 * math.sin(TAU * i / 24), 1.335 + 0.015 * math.sin(TAU * i / 24)) for i in range(25)]
    wool.stripes("f1e7d4", 3.6, 0.0, 0.30)
    u, v = wool.uv()
    stitches = wool.math("MULTIPLY", wool.math("SINE", wool.math("MULTIPLY", u, 170.0)), wool.math("SINE", wool.math("MULTIPLY", v, TAU * 11)))
    wool.bump(stitches, 0.9, 0.02)
    tube(path, 0.085, wool, steps=5, around=32)
    ends = Paint(RED, 0.9, fuzz=0.7)
    ends.stripes("f1e7d4", 5.2, 0.0, 0.30)
    u, v = ends.uv()
    ends.bump(ends.math("MULTIPLY", ends.math("SINE", ends.math("MULTIPLY", u, 150.0)), ends.math("SINE", ends.math("MULTIPLY", v, 62.0))), 0.9, 0.02)
    ball((0.13, -0.27, 1.32), 0.085, wool, (1, 0.8, 0.95))
    for path, x in (([(0.13, -0.29, 1.32), (0.17, -0.37, 1.18), (0.20, -0.385, 1.0), (0.215, -0.385, 0.84)], 0.0), ([(0.12, -0.28, 1.31), (0.075, -0.365, 1.19), (0.055, -0.40, 1.06), (0.05, -0.405, 0.96)], 0.0)):
        strip(path, 0.135, ends, thick=0.035, across=(1, 0.18, 0))
        end = Vector(path[-1])
        for i in range(7):
            side = Vector((1, 0.18, 0)) * (i / 6 - 0.5) * 0.12
            tube([end + side, end + side + Vector((0.004 * (i - 3), -0.004, -0.075))], 0.009, wool, steps=2, around=8)
    # top hat, sitting a little crooked
    felt = Paint("1b1d24", 0.75, fuzz=0.5, bump=(90, 0.2))
    tilt = dict(at=(0.02, 0.02, 1.755), turn=(0.06, 0.13, 0))
    spin([(0, 0.0), (0.33, 0.0), (0.345, 0.012), (0.335, 0.028), (0.24, 0.032), (0.222, 0.05), (0.218, 0.20), (0.232, 0.38), (0.228, 0.402), (0.20, 0.41), (0, 0.41)], felt, smooth_steps=0, wave=lambda a, r: 0.035 * max(0, r - 0.2) / 0.14 * math.cos(2 * a), **tilt)
    spin([(0.226, 0.045), (0.230, 0.06), (0.228, 0.12), (0.224, 0.13)], Paint(RED, 0.35), smooth_steps=0, **tilt)
    leaf = Paint("1c7a3c", 0.35, coat=0.3)
    for turn in (0.5, 2.5):
        ball((0.14 + 0.05 * math.cos(turn), -0.185, 1.86 + 0.045 * math.sin(turn)), 0.055, leaf, (1.25, 0.3, 0.55), (0, -turn, 0.5))
    for x, z in ((0.125, 1.845), (0.155, 1.85), (0.138, 1.872)):
        ball((x, -0.212, z), 0.019, Paint("d8141c", 0.2, coat=1.0))
    bark = Paint("5b3b24", 0.9, bump=(24, 0.8))
    for side in (-1, 1):
        hand = Vector((side * 0.74, -0.10, 1.42 if side > 0 else 1.30))
        tube([(side * 0.30, -0.02, 1.13), (side * 0.52, -0.05, 1.22), hand], [0.030, 0.026, 0.018], bark, around=12)
        for a, long in ((0.7, 0.15), (0.05, 0.17), (-0.7, 0.13)):
            tube([hand - Vector((side * 0.03, 0, 0.01)), hand + Vector((side * math.cos(a) * long, -0.02, math.sin(a) * long + 0.03))], [0.015, 0.006], bark, steps=3, around=8)


def gift():
    paper = Paint(RED, 0.28, coat=0.4)
    paper.dots("f4e3bd", 5.2, 0.13).dots("8f0d14", 5.2, 0.15, 0.5)
    box((0, 0, 0.44), (1.10, 1.10, 0.88), paper, round_by=0.018)
    lid = Paint("a90f16", 0.28, coat=0.4)
    lid.dots("f4e3bd", 5.2, 0.13).dots("7a0a10", 5.2, 0.15, 0.5)
    box((0, 0, 0.90), (1.18, 1.18, 0.20), lid, round_by=0.022)
    satin = Paint("f2c14e", 0.26, metal=0.45, fuzz=0.3)
    u, v = satin.uv()
    satin.bump(satin.math("SINE", satin.math("MULTIPLY", v, 260.0)), 0.12, 0.01)
    for size in ((0.20, 1.116, 0.80), (1.116, 0.20, 0.80)):
        box((0, 0, 0.405), size, satin, round_by=0.006)
    for size in ((0.20, 1.20, 0.216), (1.20, 0.20, 0.216)):
        box((0, 0, 0.90), size, satin, round_by=0.008)
    bow((0, 0, 1.0), 1.08, satin, (0, 0, 0.45))


def cane():
    sugar = Paint("fbf7f2", 0.18, wax=0.35, coat=0.9)
    sugar.stripes("cf1320", 2.0, 1.0, 0.46, 0.012).stripes("cf1320", 2.0, 1.0, 0.07, 0.01, 0.5)
    path = [(0, y, 0) for y in (-0.95, -0.6, -0.2, 0.2, 0.52)]
    path += [(0.31 - 0.31 * math.cos(a), 0.52 + 0.33 * math.sin(a), 0) for a in [math.pi * i / 8 for i in range(1, 9)]] + [(0.62, 0.36, 0)]
    tilt = Matrix.Rotation(0.42, 4, "Z")
    tube([tilt @ Vector(p) + Vector((-0.12, 0.05, 0.115)) for p in path], 0.112, sugar, steps=10, around=40)
    middle = tilt @ Vector((0, -0.10, 0)) + Vector((-0.12, 0.05, 0.0))
    satin = Paint("14803f", 0.28, fuzz=0.3, coat=0.2)
    way = tilt @ Vector((0, 1, 0))
    out = tilt @ Vector((1, 0, 0))
    ring = [middle + out * 0.128 * math.cos(a) + Vector((0, 0, 0.115 + 0.128 * math.sin(a))) for a in [TAU * i / 16 for i in range(17)]]
    strip(ring, 0.13, satin, across=tuple(way), steps=4)
    bow(tuple(middle + Vector((0, 0, 0.235))), 0.92, satin, (0, 0, 0.42))


def bauble():
    glass = Paint("b80f1a", 0.08, metal=0.35, coat=1.0)
    x, y, z = glass.xyz()
    zig = glass.math("MULTIPLY", glass.math("PINGPONG", glass.math("MULTIPLY", glass.math("ARCTAN2", y, x), 12 / TAU), 0.5), 0.26)
    def band(middle, half, color, wavy=False):
        height = glass.math("SUBTRACT", glass.math("SUBTRACT", z, middle), zig if wavy else 0.0)
        glass.mix(glass.math("LESS_THAN", glass.math("ABSOLUTE", height), half), color)
    band(0.0, 0.225, "f6f1e6")
    band(-0.065, 0.026, "d9a02c", True)
    band(0.235, 0.022, "e8b23a")
    band(-0.235, 0.022, "e8b23a")
    base = Matrix.Translation((0, 0, 0.60)) @ Euler((0.32, 0.42, 0)).to_matrix().to_4x4()
    sphere = ball((0, 0, 0), 0.60, glass, fine=128)
    gold = Paint(**METAL)
    cap = spin([(0, 0.0), (0.135, 0.0), (0.14, 0.02), (0.135, 0.12), (0.12, 0.135), (0, 0.14)], gold, lambda a, h: 1 + 0.035 * math.cos(20 * a), smooth_steps=0, at=(0, 0, 0.575))
    hook = tube([(0.06 * math.cos(a), 0, 0.76 + 0.07 * math.sin(a)) for a in [TAU * i / 12 for i in range(13)]], 0.012, gold, steps=3, around=10)
    for part in (sphere, cap, hook):
        part.matrix_world = base @ Matrix.Translation(part.location)
    top = base @ Vector((0, 0, 0.78))
    satin = Paint("14803f", 0.28, fuzz=0.3, coat=0.2)
    bow(tuple(top + Vector((0, -0.02, -0.02))), 0.62, satin, (0.75, 0.35, 0.2))


def house():
    ginger = Paint("a9632a", 0.75, wax=0.1, bump=(38, 0.5), mottle=0.14)
    icing = Paint(**ICING)
    wall = [(-0.56, 0), (0.56, 0), (0.56, 0.62), (0, 1.18), (-0.56, 0.62)]
    slab(wall, 0.96, ginger, round_by=0.025)
    slope = math.atan2(0.56, 0.56)
    for side in (-1, 1):
        middle = Vector((side * 0.335, 0, 0.955))
        box(middle, (0.98, 1.20, 0.075), Paint("8a4a1e", 0.75, bump=(38, 0.5), mottle=0.14), (0, side * slope, 0), 0.02)
        up = Vector((side * math.sin(slope), 0, math.cos(slope)))
        # icing, with drips running off its edge
        down = Vector((side * math.cos(slope), 0, -math.sin(slope)))
        box(middle + up * 0.055 - down * 0.02, (0.92, 1.24, 0.06), icing, (0, side * slope, 0), 0.028)
        for i in range(9):
            start = middle + up * 0.052 + Vector((0, (i - 4) * 0.142 + 0.012 * math.sin(i * 4.1), 0))
            long = 0.475 + 0.05 * math.sin(i * 2.3 + side)
            tube([start + down * 0.38, start + down * long], [0.060, 0.046, 0.054], icing, steps=3, around=20)
        candy = ["d8202a", "f3b51f", "1f9a4c", "2a6fd0", "e056a0"]
        for r in range(3):
            for c in range(4):
                far = -0.27 + r * 0.22
                at = middle + up * 0.095 + down * far + Vector((0, (c - 1.5) * 0.29 + (0.07 if r % 2 else -0.07), 0))
                ball(at, 0.058, Paint(candy[(r * 2 + c + (side > 0)) % 5], 0.2, wax=0.3, coat=0.8), (1, 1, 0.75), (0, side * slope, 0), fine=28)
        for i in range(9):  # piped along the front of the roof
            t = (i + 0.4) / 9
            ball((side * (0.02 + t * 0.66), -0.615, 1.30 - t * 0.66), 0.058, icing, (1, 0.8, 1), fine=28)
        sugar = Paint("fbf7f2", 0.2, wax=0.3, coat=0.8)
        sugar.stripes("cf1320", 5.0, 1.0, 0.46, 0.012)
        tube([(side * 0.57, -0.52, 0.02), (side * 0.57, -0.52, 0.68)], 0.052, sugar, steps=8)
        window = Paint("ffc04a", 0.4, glow=2.6)
        box((side * 0.33, -0.483, 0.40), (0.24, 0.02, 0.26), window, round_by=0.004)
        glow((side * 0.33, -0.50, 0.40), 0.26, "ffb93a")
        for size, off in (((0.27, 0.03, 0.03), (0, 0)), ((0.03, 0.03, 0.28), (0, 0)), ((0.30, 0.035, 0.04), (0, 0.14)), ((0.32, 0.05, 0.045), (0, -0.145)), ((0.035, 0.035, 0.28), (0.135, 0)), ((0.035, 0.035, 0.28), (-0.135, 0))):
            box((side * 0.33 + off[0], -0.492, 0.40 + off[1]), size, icing, round_by=0.012)
    tube([(0, -0.58, 1.335), (0, 0, 1.345), (0, 0.6, 1.335)], 0.062, icing, lumps=lambda a, l: 1 + 0.10 * math.sin(l * 44))
    door = [(-0.13, 0), (0.13, 0), (0.13, 0.32)] + [(0.13 * math.cos(math.pi * i / 10), 0.32 + 0.13 * math.sin(math.pi * i / 10)) for i in range(1, 10)] + [(-0.13, 0.32)]
    slab(door, 0.05, Paint("6d2a18", 0.6, bump=(30, 0.4)), at=(0, -0.49, 0.01), round_by=0.012)
    tube([(x, -0.52, z + 0.01) for x, z in door[1:]] + [(-0.13, -0.52, 0.01)], 0.020, icing, steps=3, around=12)
    ball((0.075, -0.53, 0.22), 0.022, Paint(**METAL))
    heart = [(0.115 * math.sin(a) ** 3, 0.0072 * (13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a))) for a in [TAU * i / 40 for i in range(40)]]
    slab(heart, 0.05, Paint("d8202a", 0.2, wax=0.3, coat=0.8), at=(0, -0.49, 0.83), round_by=0.018)
    box((0.33, 0.16, 1.28), (0.20, 0.20, 0.42), ginger, round_by=0.02)
    ball((0.33, 0.16, 1.49), 0.145, icing, (1, 1, 0.42), lumps=0.02)
    for i in range(17):  # and along the ground
        x = (i - 8) * 0.07
        if abs(x) > 0.15:
            ball((x, -0.495, 0.025), 0.042, icing, (1, 0.9, 0.9), fine=24)


# --- Halloween ---

def pumpkin():
    ribs = 11
    def rib(a, z):
        return abs(math.sin(a * ribs / 2 + 0.35))
    def ripple(a, z):
        return 1 - 0.13 * (1 - rib(a, z)) ** 1.6 + 0.012 * math.sin(3 * a + 1)
    skin = Paint("e2620c", 0.46, wax=0.12, coat=0.12, mottle=0.13, bump=(26, 0.12))
    skin.grooves("a53a05")
    flesh = Paint("ffa32b", 0.6, wax=0.25, glow=0.10)
    side = [(0.02, 0.13), (0.18, 0.06), (0.42, 0.02), (0.66, 0.13), (0.79, 0.36), (0.80, 0.60), (0.70, 0.84), (0.48, 0.99), (0.24, 1.00), (0.10, 0.95), (0.02, 0.93)]
    body = spin(side, skin, ripple, around=264, dip=lambda a, z: (1 - rib(a, z)) ** 3 * 0.85)
    body.data.materials.append(flesh.made)
    body.data.materials.append(flesh.made)
    wall = body.modifiers.new("wall", "SOLIDIFY")
    wall.thickness = 0.10
    wall.offset = 1.0
    body.data.update()
    # which way is out depends on how the skin was wound
    if body.data.polygons[len(body.data.polygons) // 2].normal.dot(body.data.polygons[len(body.data.polygons) // 2].center - Vector((0, 0, 0.5))) > 0:
        wall.offset = -1.0
    wall.material_offset = 1
    wall.material_offset_rim = 1
    eye = [(0.09, 0.545), (0.36, 0.60), (0.40, 0.79), (0.24, 0.70)]
    cuts = [eye, [(-x, z) for x, z in reversed(eye)], [(-0.065, 0.45), (0.065, 0.45), (0.0, 0.56)]]
    mouth = [(-0.50, 0.45), (-0.42, 0.29), (-0.30, 0.20), (-0.235, 0.18), (-0.225, 0.255), (-0.125, 0.235), (-0.12, 0.15), (0.0, 0.135), (0.12, 0.15), (0.125, 0.235), (0.225, 0.255), (0.235, 0.18), (0.30, 0.20), (0.42, 0.29), (0.50, 0.45),
             (0.36, 0.365), (0.24, 0.335), (0.17, 0.32), (0.16, 0.245), (0.05, 0.235), (0.045, 0.305), (-0.045, 0.305), (-0.05, 0.235), (-0.16, 0.245), (-0.17, 0.32), (-0.24, 0.335), (-0.36, 0.365)]
    cuts.append(mouth)
    for cut in cuts:
        cut = [(x * 1.08, 0.5 + (z - 0.42) * 1.18) for x, z in cut]
        cutter = slab(cut, 0.9, flesh, at=(0, -0.75, 0), round_by=0)
        cutter.hide_render = True
        hole = body.modifiers.new("cut", "BOOLEAN")
        hole.operation = "DIFFERENCE"
        hole.object = cutter
        hole.solver = "EXACT"
    ball((0, 0, 0.2), 0.10, Paint("fff0b0", 0.4, glow=9.0), (1, 1, 1.5))
    lamp((0, 0.0, 0.40), 26, "ffb43c", 0.12)
    lamp((0, -0.35, 0.42), 7, "ff9a2a", 0.10)
    stem = Paint("6f7434", 0.7, bump=(22, 0.5), mottle=0.2)
    tube([(0, 0, 0.86), (0.0, 0.01, 1.05), (0.05, 0.02, 1.20), (0.17, 0.02, 1.30)], [0.15, 0.092, 0.075, 0.082, 0.088], stem, around=60, lumps=lambda a, l: 1 + 0.13 * math.cos(6 * a + l * 3))
    curl = [(0.05 + 0.012 * i + 0.075 * math.cos(i * 0.75), -0.12 - 0.028 * i, 1.03 - 0.0012 * i * i + 0.075 * math.sin(i * 0.75)) for i in range(17)]
    tube(curl, [0.016, 0.013, 0.008], Paint("5d8a34", 0.5), steps=5, around=10)
    leaf = Paint("3f7a2c", 0.5, wax=0.2, bump=(16, 0.4))
    outline = [(-0.02, 0), (-0.16, 0.02), (-0.24, 0.13), (-0.15, 0.17), (-0.17, 0.30), (-0.06, 0.27), (0.0, 0.40), (0.06, 0.27), (0.17, 0.30), (0.15, 0.17), (0.24, 0.13), (0.16, 0.02), (0.02, 0)]
    slab(outline, 0.014, leaf, at=(-0.09, -0.06, 0.99), turn=(1.25, 0.35, 1.5), round_by=0.005)
    lean = Matrix.Rotation(-0.20, 4, "X")
    for part in list(bpy.context.scene.objects):
        part.matrix_basis = Matrix.Translation((0, 0, -0.045)) @ lean @ part.matrix_basis
    glow((0, -0.7, 0.60), 0.95, "ff9a2a")


def ghost():
    sheet = Paint("eef1fa", 0.8, wax=0.35, fuzz=0.3, bump=(130, 0.12))
    sheet.main.inputs["Emission Color"].default_value = rgb("a9c0ff")
    sheet.main.inputs["Emission Strength"].default_value = 0.10
    front = -math.pi / 2
    def near(a, b):
        return (a - b + math.pi) % TAU - math.pi
    def ripple(a, z):
        low = max(0.0, 1 - z / 1.05)
        folds = low ** 1.1 * (0.17 * math.sin(7 * a + 0.6) + 0.07 * math.sin(13 * a + 2.0))
        arms = sum(0.80 * math.exp(-(near(a, front + s * 1.12) / 0.27) ** 2) * math.exp(-((z - 0.98 - 0.05 * s) / 0.155) ** 2) for s in (-1, 1))
        drape = sum(0.26 * math.exp(-(near(a, front + s * 1.12) / 0.24) ** 2) * max(0, min(1, (0.92 - z) / 0.2)) * max(0, z - 0.3) / 0.7 for s in (-1, 1))
        return 1 + folds + arms + drape
    side = [(0.60, 0.0), (0.545, 0.16), (0.48, 0.40), (0.43, 0.65), (0.405, 0.86), (0.395, 1.05), (0.375, 1.22), (0.325, 1.39), (0.22, 1.51), (0.09, 1.56), (0.0, 1.565)]
    spin(side, sheet, ripple, smooth_steps=12, around=300, wave=lambda a, r: 0.035 * math.sin(7 * a + 0.6) * max(0.0, min(1.0, (r - 0.44) / 0.15)))
    dark = Paint("16161f", 0.25, coat=0.5)
    for x in (-0.135, 0.135):
        ball((x, -0.352, 1.22), 0.068, dark, (0.86, 0.38, 1.35), (0.10, 0, x * 1.2))
        ball((x + 0.02, -0.378, 1.265), 0.017, Paint("ffffff", 0.3, glow=0.6), (1, 0.5, 1))
        ball((x * 1.85, -0.325, 1.085), 0.055, Paint("f3a0b4", 0.8, wax=0.3), (1.1, 0.22, 0.62), (0, 0, x * 2.6))
    ball((0, -0.392, 1.045), 0.062, dark, (0.85, 0.35, 1.25))
    glow((0, -0.3, 0.9), 0.95, "aebfff")


def cauldron():
    iron = Paint("3b3e47", 0.42, metal=0.65, bump=(9, 0.55))
    iron.bump(iron.noise(70, 3), 0.18)
    spin([(0, 0.16), (0.25, 0.18), (0.50, 0.29), (0.66, 0.50), (0.69, 0.72), (0.62, 0.92), (0.545, 1.02), (0.54, 1.06), (0.62, 1.10), (0.665, 1.13), (0.665, 1.18), (0.63, 1.205), (0.575, 1.19), (0.54, 1.12), (0.55, 0.95)], iron, smooth_steps=5)
    spin([(0.676, 0.60), (0.705, 0.615), (0.705, 0.655), (0.688, 0.675)], iron, smooth_steps=0)
    for i in range(3):
        a = -math.pi / 2 + 0.5 + TAU * i / 3
        way = Vector((math.cos(a), math.sin(a), 0))
        tube([way * 0.42 + Vector((0, 0, 0.32)), way * 0.50 + Vector((0, 0, 0.14)), way * 0.60 + Vector((0, 0, 0.045))], [0.10, 0.075, 0.055, 0.06], iron)
    for side in (-1, 1):
        ball((side * 0.665, 0, 0.93), 0.06, iron, (1, 1, 0.8))
        tube([(side * (0.72 + 0.05 * (1 - math.cos(a)) / 2), 0.13 * math.sin(a), 0.80 + 0.13 * math.cos(a)) for a in [TAU * i / 16 for i in range(17)]], 0.026, Paint("565a66", 0.35, metal=0.9), steps=3, around=14)
    brew = Paint("43c81c", 0.12, coat=1.0, glow=0.55)
    cloud = brew.noise(5, 4)
    brew.mix(brew.math("MULTIPLY", cloud, 0.7), "c4ff4a")
    spin([(0, 1.115), (0.20, 1.12), (0.45, 1.11), (0.56, 1.10)], brew, wave=lambda a, r: 0.012 * math.sin(5 * a + r * 14))
    bubble = Paint("7dea3a", 0.05, wax=0.4, coat=1.0, glow=0.30)
    random.seed(3)
    for x, y, r in ((-0.26, -0.10, 0.135), (0.03, 0.18, 0.17), (0.28, -0.06, 0.115), (0.05, -0.27, 0.085), (-0.12, -0.33, 0.055), (0.22, -0.30, 0.05), (-0.38, 0.12, 0.08), (0.40, 0.16, 0.06), (-0.02, -0.05, 0.075), (-0.19, 0.18, 0.09), (0.15, -0.16, 0.045), (-0.40, -0.15, 0.045)):
        ball((x, y, 1.12 + r * 0.25), r, bubble, fine=40)
    for x, y, z, r in ((-0.10, 0.0, 1.46, 0.045), (0.12, 0.05, 1.60, 0.032), (-0.02, 0.05, 1.72, 0.022)):
        ball((x, y, z), r, bubble, fine=24)
    for a, long in ((-2.15, 0.30), (-1.78, 0.17), (-0.85, 0.24)):  # boiled over
        way = Vector((math.cos(a), math.sin(a), 0))
        tube([way * 0.55 + Vector((0, 0, 1.15)), way * 0.64 + Vector((0, 0, 1.215)), way * 0.687 + Vector((0, 0, 1.15)), way * 0.652 + Vector((0, 0, 1.04)), way * 0.70 + Vector((0, 0, 1.03 - long))], [0.06, 0.055, 0.045, 0.036, 0.040, 0.050], brew, around=20)
    lamp((0, -0.1, 1.45), 9, "7dff4a", 0.2)
    wood = Paint("7b4a24", 0.6, bump=(16, 0.5), mottle=0.2)
    tube([(0.16, 0.10, 1.05), (0.40, 0.17, 1.52), (0.52, 0.20, 1.76)], [0.036, 0.034, 0.042], wood)
    glow((0, 0, 1.15), 0.85, "7be04a")


def hat():
    cloth = Paint("4b2688", 0.85, fuzz=0.9, bump=(120, 0.25), mottle=0.12)
    spin([(0, 0.035), (0.40, 0.04), (0.62, 0.05), (0.82, 0.03), (0.86, 0.045), (0.84, 0.065), (0.62, 0.085), (0.44, 0.10), (0.30, 0.13)], cloth, smooth_steps=5, around=160,
         wave=lambda a, r: (max(0, r - 0.42) / 0.44) ** 1.5 * (0.085 * math.sin(2 * a + 0.9) + 0.05 * math.sin(3 * a + 0.2) + 0.06))
    cone = [(0, 0, 0.09), (0.0, 0.02, 0.36), (-0.03, 0.04, 0.66), (0.02, 0.03, 0.96), (0.14, 0.0, 1.20), (0.34, -0.03, 1.33), (0.52, -0.05, 1.26)]
    def crumple(a, l):
        return 1 + 0.055 * math.sin(l * 17 + 1.2 * math.cos(a)) * min(1.0, max(0.0, (l - 0.36) * 3)) + 0.03 * math.sin(3 * a + l * 6)
    tube(cone, [0.445, 0.40, 0.325, 0.245, 0.17, 0.10, 0.035], cloth, steps=14, around=96, lumps=crumple)
    satin = Paint("f07c14", 0.35, fuzz=0.3)
    spin([(0.444, 0.10), (0.462, 0.115), (0.440, 0.28), (0.420, 0.295)], satin, smooth_steps=0, around=128)
    gold = Paint(**METAL)
    for size, at in (((0.30, 0.035, 0.045), (0, 0.115)), ((0.30, 0.035, 0.045), (0, -0.115)), ((0.045, 0.035, 0.27), (0.128, 0)), ((0.045, 0.035, 0.27), (-0.128, 0)), ((0.035, 0.03, 0.22), (0.01, 0))):
        box((at[0], -0.472 + (at[1] + 0.115) * 0.12, 0.205 + at[1]), size, gold, (-0.12, 0, 0), 0.012)
    glint = Paint("ffd45a", 0.3, metal=0.8, glow=0.1)
    for side, z, s, t in ((-0.62, 0.52, 1.0, 0.2), (0.30, 0.60, 0.8, -0.3), (-0.25, 0.80, 0.75, 0.1), (0.75, 0.86, 0.6, 0.4), (0.05, 0.42, 0.5, 0.5), (-0.75, 0.98, 0.5, 0.0), (0.25, 1.03, 0.45, 0.2)):
        r = 0.455 - 0.24 * z
        middle = Vector((-0.03 + max(0, z - 0.8) * 0.3, 0.035))
        slab([(px * s, pz * s) for px, pz in star(5, 0.085, 0.036)], 0.05, glint, at=(middle.x + r * math.sin(side), middle.y - r * math.cos(side), z), turn=(-0.24, t, side), round_by=0.004)


def stone():
    grey = Paint("8b8f96", 0.9, bump=(16, 0.8), mottle=0.22)
    grey.bump(grey.noise(70, 4), 0.35)
    x, y, z = grey.xyz()
    low = grey.math("SUBTRACT", 0.62, grey.math("MULTIPLY", z, 1.35))
    damp = grey.math("ADD", low, grey.math("MULTIPLY", grey.math("SUBTRACT", grey.noise(6, 5), 0.5), 2.4))
    grey.mix(grey.math("MULTIPLY", grey.math("SMOOTH_MIN", grey.math("MAXIMUM", damp, 0.0), 1.0, 0.1), 0.85), "46602a")
    outline = [(-0.46, 0.1), (0.46, 0.1), (0.46, 0.94)] + [(0.46 * math.cos(math.pi * i / 24), 0.94 + 0.44 * math.sin(math.pi * i / 24)) for i in range(1, 24)] + [(-0.46, 0.94)]
    outline[8:10] = [(0.30, 1.19), (0.25, 1.24)]  # a chip out of the corner
    body = slab(outline, 0.26, grey, round_by=0.0)
    def tidy(mesh):
        clean = bmesh.new()
        clean.from_mesh(mesh)
        bmesh.ops.remove_doubles(clean, verts=clean.verts, dist=0.0004)
        bmesh.ops.recalc_face_normals(clean, faces=clean.faces)
        clean.to_mesh(mesh)
        clean.free()
    tidy(body.data)
    def carve(text, size, spot):
        words = bpy.data.curves.new("words", "FONT")
        words.body = text
        words.size = size
        words.align_x = "CENTER"
        words.align_y = "CENTER"
        words.extrude = 0.045
        made = bpy.data.objects.new("words", words)
        bpy.context.scene.collection.objects.link(made)
        made.rotation_euler = (math.pi / 2, 0, 0)
        made.location = spot
        bpy.context.view_layer.update()
        solid = bpy.data.objects.new("cut", bpy.data.meshes.new_from_object(made.evaluated_get(bpy.context.evaluated_depsgraph_get())))
        solid.matrix_world = made.matrix_world
        bpy.context.scene.collection.objects.link(solid)
        bpy.data.objects.remove(made)
        cut(solid)
    def cut(solid):
        tidy(solid.data)
        solid.data.materials.clear()
        solid.data.materials.append(Paint("4a4d54", 0.95).made)
        solid.hide_render = True
        hole = body.modifiers.new("cut", "BOOLEAN")
        hole.operation = "DIFFERENCE"
        hole.object = solid
        hole.solver = "MANIFOLD"
        bpy.context.view_layer.update()
        left = body.evaluated_get(bpy.context.evaluated_depsgraph_get())
        print("carved: %d faces, bounds %s" % (len(left.data.polygons), [round(v, 2) for v in left.dimensions]))
    for z0, half in ((0.62, 0.26), (0.50, 0.18)):
        cut(box((0, -0.13, z0), (half * 2, 0.07, 0.030), grey, round_by=0))
    crack = [(0.46, 0.80), (0.36, 0.74), (0.33, 0.66), (0.25, 0.60), (0.24, 0.50), (0.255, 0.50), (0.27, 0.585), (0.35, 0.64), (0.385, 0.72), (0.47, 0.765)]
    cut(slab(crack, 0.08, grey, at=(0.0, -0.13, -0.08), round_by=0))
    carve("RIP", 0.36, (0, -0.13, 0.90))
    bevel(body, 0.028, 3)
    foot = box((0, 0, 0.075), (1.16, 0.52, 0.17), grey, round_by=0.035)
    random.seed(9)
    grass = [Paint(c, 0.6, wax=0.2) for c in ("4f7a2a", "6c9636", "3c6322")]
    for i in range(130):
        a = random.random() * TAU
        x = 0.60 * max(-1, min(1, 1.35 * math.cos(a)))
        y = 0.29 * max(-1, min(1, 1.35 * math.sin(a)))
        if random.random() < 0.35 and abs(x) < 0.4:
            continue
        lean = Vector((random.uniform(-0.09, 0.09), random.uniform(-0.09, 0.03), 0))
        tall = random.uniform(0.09, 0.25)
        base = Vector((x + random.uniform(-0.05, 0.05), y + random.uniform(-0.06, 0.02), 0))
        tube([base, base + lean * 0.4 + Vector((0, 0, tall * 0.6)), base + lean * 1.3 + Vector((0, 0, tall))], [0.013, 0.010, 0.002], random.choice(grass), steps=3, around=6)


def corn():
    wax = Paint("ffffff", 0.28, wax=0.45, coat=0.45, bump=(9, 0.10))
    x, y, z = wax.xyz()
    height = wax.math("ADD", z, wax.math("MULTIPLY", wax.math("SUBTRACT", wax.noise(4, 2), 0.5), 0.05))
    blend = wax.node("ShaderNodeValToRGB")
    wax.wire(blend.inputs[0], wax.math("DIVIDE", height, 1.5))
    blend.color_ramp.elements[0].position = 0.0
    blend.color_ramp.elements[0].color = rgb("ffb400")
    blend.color_ramp.elements[1].position = 1.0
    blend.color_ramp.elements[1].color = rgb("fff6e4")
    for spot, color in ((0.315, "ffb400"), (0.345, "f8590a"), (0.665, "f8590a"), (0.695, "fff6e4")):
        blend.color_ramp.elements.new(spot).color = rgb(color)
    wax.links.new(blend.outputs[0], wax.main.inputs["Base Color"])
    made = spin([(0, 0.0), (0.30, 0.0), (0.47, 0.03), (0.56, 0.13), (0.565, 0.26), (0.51, 0.46), (0.38, 0.80), (0.25, 1.13), (0.17, 1.32), (0.10, 1.41), (0.0, 1.44)], wax,
                lambda a, h: 1 / (abs(math.cos(a)) ** 2.6 + abs(math.sin(a)) ** 2.6) ** (1 / 2.6), smooth_steps=8, around=128)
    made.scale = (1.0, 0.56, 1.0)
    made.rotation_euler = (-0.10, 0.0, 0.0)


def hand():
    """A zombie's hand clawing its way out of the ground."""
    random.seed(12)
    skin = Paint("86a565", 0.55, wax=0.25, coat=0.08, bump=(22, 0.35))
    skin.bump(skin.noise(75, 3), 0.2)
    patches = skin.math("MULTIPLY", skin.math("SUBTRACT", skin.noise(4.5, 5), 0.52), 5.0)
    skin.mix(skin.math("MINIMUM", skin.math("MAXIMUM", patches, 0.0), 0.75), "5a5f45")
    spots = skin.math("MULTIPLY", skin.math("SUBTRACT", skin.noise(7.5, 3), 0.62), 9.0)
    skin.mix(skin.math("MINIMUM", skin.math("MAXIMUM", spots, 0.0), 0.6), "7a4358")
    parts = [tube([(0.05, 0.10, -0.1), (0.03, 0.06, 0.30), (0.0, 0.02, 0.62), (0.0, 0.0, 0.86)], [0.21, 0.20, 0.165, 0.155, 0.18], skin),
             ball((0.0, 0.0, 1.04), 0.29, skin, (1.0, 0.46, 1.0)),
             ball((-0.15, -0.07, 0.96), 0.15, skin, (0.9, 0.75, 1.2), (0, 0.4, 0))]
    fingers = [  # base, two knuckles, tip
        [(-0.215, 0.01, 1.20), (-0.315, 0.0, 1.47), (-0.365, -0.13, 1.67), (-0.37, -0.31, 1.66)],
        [(-0.075, 0.03, 1.26), (-0.105, 0.05, 1.58), (-0.12, -0.08, 1.83), (-0.12, -0.28, 1.86)],
        [(0.075, 0.03, 1.25), (0.115, 0.04, 1.54), (0.145, -0.12, 1.73), (0.15, -0.31, 1.67)],
        [(0.205, 0.01, 1.17), (0.315, 0.0, 1.38), (0.385, -0.13, 1.51), (0.40, -0.28, 1.46)],
        [(-0.20, -0.06, 0.92), (-0.395, -0.12, 1.02), (-0.50, -0.21, 1.17), (-0.50, -0.31, 1.31)],
    ]
    for i, f in enumerate(fingers):
        big = (0.92, 1.0, 0.95, 0.80, 1.05)[i]
        parts.append(tube(f, [v * big for v in (0.085, 0.072, 0.064, 0.084, 0.064, 0.058, 0.074, 0.058, 0.056, 0.044)], skin, around=20))
        root = Vector((0.0, 0.03, 0.80))
        if i < 4:  # sinews to each finger
            parts.append(tube([root + Vector((f[0][0] * 0.35, -0.10, 0)), Vector((f[0][0] * 0.8, -0.115, 1.04)), Vector(f[0]) + Vector((0, -0.05, 0))], 0.024, skin, around=10))
    for x in (-0.06, 0.05):
        parts.append(tube([(x + 0.03, -0.09, 0.30), (x, -0.125, 0.60), (x * 0.8, -0.10, 0.90)], 0.030, skin, around=10))
    bpy.ops.object.select_all(action="DESELECT")
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    body = bpy.context.object
    melt = body.modifiers.new("melt", "REMESH")
    melt.mode = "VOXEL"
    melt.voxel_size = 0.011
    melt.use_smooth_shade = True
    even = body.modifiers.new("even", "SMOOTH")
    even.factor = 0.5
    even.iterations = 9
    nail = Paint("4a4632", 0.35, coat=0.5, bump=(20, 0.4))
    for i, f in enumerate(fingers):  # long dirty nails
        tip, before = Vector(f[3]), Vector(f[2])
        way = (tip - before).normalized()
        up = (Vector((0, 0, 1)) - way * way.z).normalized() if i < 4 else Vector((0, -1, 0.2)).normalized()
        up = (up - way * up.dot(way)).normalized()
        side = way.cross(up)
        made = ball((0, 0, 0), 0.05, nail, fine=28)
        turn = Matrix((way, side, up)).transposed().to_4x4()
        made.matrix_world = Matrix.Translation(tip + way * 0.025 + up * 0.026) @ turn @ Matrix.Diagonal((1.75, 0.80, 0.42, 1.0))
    # stitches over an old cut on the wrist
    thread = Paint("2a2320", 0.8)
    tube([(-0.13, -0.095, 0.69), (-0.02, -0.158, 0.72), (0.11, -0.115, 0.76)], 0.011, thread, around=8)
    for i in range(5):
        t = (i + 0.5) / 5
        at = Vector((-0.12 + 0.225 * t, -0.112 - 0.052 * math.sin(math.pi * t), 0.692 + 0.066 * t))
        tube([at + Vector((-0.008, 0.012, -0.045)), at + Vector((0, -0.012, 0)), at + Vector((0.008, 0.012, 0.045))], 0.010, thread, steps=4, around=8)
    # what's left of a sleeve
    rag = Paint("5b4a63", 0.95, fuzz=0.5, bump=(60, 0.4), mottle=0.3)
    sleeve = spin([(0.30, -0.05), (0.28, 0.12), (0.255, 0.28), (0.262, 0.42)], rag, lambda a, z: 1 + 0.07 * math.sin(5 * a + z * 9) + 0.03 * math.sin(11 * a), smooth_steps=8, around=200)
    for v in sleeve.data.vertices:  # ragged along the top
        if v.co.z > 0.22:
            a = math.atan2(v.co.y, v.co.x)
            tear = abs((a * 7 / TAU * 1.0 + 0.3 * math.sin(3 * a)) % 1 - 0.5) * 2
            v.co.z = 0.22 + (v.co.z - 0.22) * (0.25 + 1.05 * tear)
    sleeve.location = (0.04, 0.075, 0)
    sleeve.modifiers.new("thick", "SOLIDIFY").thickness = 0.018
    # the ground it broke through
    soil = Paint("4a3020", 0.95, bump=(16, 1.0), mottle=0.35)
    soil.bump(soil.noise(60, 4), 0.6)
    mound = spin([(0.24, 0.02), (0.27, 0.17), (0.36, 0.215), (0.50, 0.15), (0.66, 0.06), (0.80, 0.0), (0.82, -0.05)], soil, lambda a, z: 1 + 0.06 * math.sin(4 * a + 1) + 0.045 * math.sin(9 * a) + 0.02 * math.sin(17 * a), around=220, smooth_steps=12, at=(0.03, 0.05, 0))
    cloud = bpy.data.textures.new("lumps", "CLOUDS")
    cloud.noise_scale = 0.11
    rough = mound.modifiers.new("rough", "DISPLACE")
    rough.texture = cloud
    rough.strength = 0.12
    for i in range(85):  # clods thrown up around it
        a = random.random() * TAU
        far = 0.27 + 0.62 * random.random() ** 0.8
        size = random.uniform(0.022, 0.085) * (1.15 - 0.5 * far)
        high = max(0.0, 0.21 - 0.42 * max(0, far - 0.36)) if far < 0.86 else 0.0
        ball((0.03 + far * math.cos(a), 0.05 + far * math.sin(a), high + size * 0.35), size, soil, (1, random.uniform(0.7, 1), random.uniform(0.6, 0.9)), (random.random() * 3, random.random() * 3, 0), lumps=size * 0.9, fine=20)
    pebble = Paint("8d8f92", 0.8, bump=(20, 0.5))
    for a, far, size in ((-2.3, 0.72, 0.06), (-0.9, 0.80, 0.045), (-1.4, 0.62, 0.035), (0.3, 0.74, 0.055)):
        ball((far * math.cos(a), far * math.sin(a), 0.06), size, pebble, (1, 0.8, 0.65), lumps=0.02, fine=24)
    grass = [Paint(c, 0.6, wax=0.2) for c in ("4f7a2a", "6c9636", "3c6322")]
    for i in range(70):
        a = random.choice((-2.6, -1.9, -0.6, 0.2, 2.9, 1.5)) + random.uniform(-0.22, 0.22)
        far = random.uniform(0.70, 0.86)
        base = Vector((0.03 + far * math.cos(a), 0.05 + far * math.sin(a), 0.0))
        lean = Vector((math.cos(a), math.sin(a), 0)) * random.uniform(0.0, 0.12) + Vector((random.uniform(-0.05, 0.05), 0, 0))
        tall = random.uniform(0.12, 0.25)
        tube([base, base + lean * 0.4 + Vector((0, 0, tall * 0.6)), base + lean * 1.3 + Vector((0, 0, tall))], [0.013, 0.010, 0.002], random.choice(grass), steps=3, around=6)


# --- All year ---

def bronze():
    """Old bronze: (the dark, tarnished ground, the parts polished by handling)."""
    ground = Paint("6b4a22", 0.55, metal=0.8, bump=(30, 0.16))
    cloud = ground.math("MULTIPLY", ground.math("SUBTRACT", ground.noise(6, 6), 0.47), 5.0)
    green = ground.math("MINIMUM", ground.math("MAXIMUM", cloud, 0.0), 0.8)
    ground.mix(green, "3d7a63")
    ground.wire(ground.main.inputs["Metallic"], ground.math("MULTIPLY_ADD", green, -0.8, 0.85))
    worn = Paint("dba546", 0.24, metal=1.0, bump=(14, 0.05))
    dull = worn.math("MULTIPLY", worn.math("SUBTRACT", worn.noise(5, 5), 0.50), 2.6)
    worn.mix(worn.math("MINIMUM", worn.math("MAXIMUM", dull, 0.0), 0.5), "8f6428")
    return ground, worn


def one_coin(paints, place):
    """An old coin, a unit across: round outside, square inside, with four characters."""
    ground, worn = paints
    hole, edge = 0.105, 0.5
    rows = []
    for t, z in ((0.0, 0.004), (0.0, 0.074), (0.012, 0.082), (0.075, 0.082), (0.09, 0.074), (0.10, 0.050), (0.78, 0.050), (0.80, 0.050), (0.815, 0.074), (0.835, 0.083), (0.93, 0.086), (0.965, 0.083), (0.99, 0.076), (1.0, 0.062), (1.0, 0.020), (0.985, 0.006), (0.96, 0.0), (0.05, 0.0)):
        ring = []
        for j in range(256):
            a = TAU * j / 256
            c, d = math.cos(a), math.sin(a)
            square = hole / max(abs(c), abs(d))
            inner = square + (t * 0.42 if t <= 0.10 else 0.042)
            # square near the hole, round by the rim
            far = inner if t <= 0.10 else edge * t
            ring.append(Vector((c * far, d * far, z)))
        rows.append((ring, t))
    body = grid(rows, 256, ground)
    body.data.materials.append(worn.made)
    for face in body.data.polygons:  # everything but the sunken ground is polished
        ring = face.index // 256
        face.material_index = 0 if rows[ring][0][0].z < 0.0501 and rows[ring + 1][0][0].z < 0.0501 and 0.09 < rows[ring][1] < 0.81 else 1
    even = body.modifiers.new("split", "EDGE_SPLIT")
    even.split_angle = math.radians(50)
    body.matrix_world = place
    font = bpy.data.fonts.load(GLYPHS)
    for text, x, y in (("招", 0, 0.274), ("財", 0, -0.274), ("進", 0.274, 0), ("寶", -0.274, 0)):  # top, bottom, right, left
        words = bpy.data.curves.new("words", "FONT")
        words.font = font
        words.body = text
        words.size = 0.232
        words.align_x = "CENTER"
        words.align_y = "CENTER"
        words.extrude = 0.016
        words.bevel_depth = 0.0025
        words.offset = 0.0
        words.materials.append(worn.made)
        made = bpy.data.objects.new("words", words)
        bpy.context.scene.collection.objects.link(made)
        bpy.context.view_layer.update()
        box_of = [Vector(c) for c in made.bound_box]  # centred by its ink, not by the line it sits on
        middle = sum(box_of, Vector()) / 8
        made.matrix_world = place @ Matrix.Translation((x - middle.x, y - middle.y, 0.062))


def coin():
    one_coin(bronze(), Matrix.Scale(1.7, 4))


def coins():
    paints = bronze()
    big = Matrix.Scale(0.98, 4)
    spots = []
    for i, (x, y, turn) in enumerate(((-0.03, 0.66, 0.12), (0.05, 0.02, -0.16), (-0.02, -0.62, 0.08))):
        lean = Matrix.Rotation(0.105 if i < 2 else 0.0, 4, "X")  # each rests on the one below it
        place = Matrix.Translation((x, y, 0.055 if i < 2 else 0.0)) @ lean @ Matrix.Rotation(turn, 4, "Z") @ big
        spots.append(place.translation.copy())
        one_coin(paints, place)
    cord = Paint("a80c14", 0.5, fuzz=0.08)
    u, v = cord.uv()
    cord.bump(cord.math("SINE", cord.math("ADD", cord.math("MULTIPLY", u, 150.0), cord.math("MULTIPLY", v, TAU * 2))), 0.6, 0.015)
    for side in (-0.034, 0.034):  # two strands, down through each hole and over the next coin
        path = [(side * 0.6, 1.34, 0.05), (side, 1.18, 0.13), (side, 0.95, 0.20), (side - 0.02, 0.72, 0.13), (side - 0.02, 0.62, 0.10),
                (side, 0.42, 0.20), (side + 0.03, 0.20, 0.20), (side + 0.04, 0.05, 0.12), (side + 0.04, -0.04, 0.10),
                (side + 0.02, -0.24, 0.20), (side, -0.42, 0.18), (side - 0.01, -0.58, 0.09), (side - 0.01, -0.68, 0.08),
                (side, -0.90, 0.14), (side, -1.12, 0.11), (side * 0.6, -1.24, 0.07)]
        tube(path, 0.030, cord, steps=8, around=16)
    # a knot of loops at the top
    middle = Vector((0, 1.40, 0.075))
    for a, long in ((0.35, 0.27), (math.pi - 0.35, 0.27), (1.15, 0.30), (math.pi - 1.15, 0.30)):
        way = Vector((math.cos(a), math.sin(a), 0))
        side = Vector((-way.y, way.x, 0))
        tube([middle, middle + way * long * 0.5 + side * 0.075, middle + way * long + side * 0.05, middle + way * long * 1.08, middle + way * long - side * 0.05, middle + way * long * 0.5 - side * 0.075, middle], 0.028, cord, steps=8, around=14)
    ball(tuple(middle + Vector((0, 0, 0.02))), 0.085, cord, (1, 1, 0.75))
    # and a tassel at the other end
    gold = Paint(**METAL)
    ball((0, -1.28, 0.075), 0.078, cord, (1, 1, 0.9))
    tube([(0, -1.33, 0.07), (0, -1.41, 0.065)], 0.066, cord, around=24)
    tube([(0.066 * math.cos(a), -1.385, 0.068 + 0.066 * math.sin(a)) for a in [TAU * i / 16 for i in range(17)]], 0.014, gold, steps=3, around=10)
    random.seed(5)
    silk = Paint("a80c14", 0.38, fuzz=0.08)
    for i in range(110):
        x = random.uniform(-1, 1)
        up = random.random() * math.sqrt(1 - x * x)
        end = Vector((x * 0.135 + random.uniform(-0.012, 0.012), -1.80 - random.uniform(-0.03, 0.03), 0.012 + up * 0.06))
        tube([(x * 0.05, -1.40, 0.03 + up * 0.08), (x * 0.085, -1.58, 0.02 + up * 0.09), end], 0.0085, silk, steps=4, around=6)


# name: (what makes it, turn to one side in degrees, middle height, half the width of the picture)
PIECES = {
    "tree": (tree, 14, 1.22, 1.46), "snowman": (snowman, 24, 1.0, 1.40), "house": (house, -27, 0.70, 1.28),
    "gift": (gift, 31, 0.62, 1.26), "cane": (cane, 0, 0.12, 1.20), "bauble": (bauble, 18, 0.66, 1.05),
    "pumpkin": (pumpkin, -20, 0.60, 1.20), "ghost": (ghost, 17, 0.76, 1.18), "cauldron": (cauldron, -16, 0.82, 1.28),
    "hat": (hat, 22, 0.55, 1.18), "stone": (stone, -24, 0.68, 1.12), "corn": (corn, 28, 0.68, 0.98),
    "hand": (hand, -18, 0.86, 1.26),
    "coin": (coin, 16, 0.05, 1.08), "coin_2": (coin, 118, 0.05, 1.08), "coin_3": (coin, -47, 0.05, 1.08), "coin_4": (coin, 201, 0.05, 1.08),
    "coins": (coins, 32, 0.05, 1.86), "coins_2": (coins, -63, 0.05, 1.86),
}


def studio(middle, half, quick, elevation):
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    try:
        cards = bpy.context.preferences.addons["cycles"].preferences
        cards.compute_device_type = "OPTIX"
        cards.get_devices()
        for card in cards.devices:
            card.use = card.type == "OPTIX"
        scene.cycles.device = "GPU"
    except Exception as problem:
        print("no graphics card:", problem)
    scene.cycles.samples = 48 if quick else 256
    scene.cycles.use_denoising = True
    scene.cycles.max_bounces = 8
    scene.cycles.sample_clamp_indirect = 4.0
    scene.render.film_transparent = True
    scene.render.resolution_x = scene.render.resolution_y = 512
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    world = bpy.data.worlds.new("room")
    scene.world = world
    world.use_nodes = True
    back = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    back.inputs[0].default_value = (0.78, 0.86, 1.0, 1)
    back.inputs[1].default_value = 0.30
    def panel(at, size, power, color):
        made = bpy.data.lights.new("panel", "AREA")
        made.size = size
        made.energy = power
        made.color = color
        spot = bpy.data.objects.new("panel", made)
        spot.location = at
        spot.rotation_euler = (Vector((0, 0, middle)) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
        scene.collection.objects.link(spot)
    panel((-3.2, -2.0, 4.2), 1.7, 240, (1.0, 0.95, 0.87))  # the lamp over the table, where the tiles have theirs
    panel((3.6, -2.6, 2.2), 2.6, 45, (0.85, 0.92, 1.0))
    panel((1.6, 3.4, 3.0), 1.6, 110, (1.0, 0.97, 0.92))  # picks the edges out from a dark table
    bpy.ops.mesh.primitive_plane_add(size=30)
    table = bpy.context.object
    table.is_shadow_catcher = True
    table.visible_glossy = False
    eye = bpy.data.cameras.new("eye")
    eye.type = "ORTHO"
    eye.ortho_scale = half * 2
    spot = bpy.data.objects.new("eye", eye)
    target = Vector((0, 0, middle))
    spot.location = target + Vector((0, -math.cos(elevation), math.sin(elevation))) * 10
    spot.rotation_euler = (math.pi / 2 - elevation, 0, 0)
    scene.collection.objects.link(spot)
    scene.camera = spot
    bpy.context.view_layer.update()
    return spot


def soften(path):
    """Fades the shadow out before the edge of the picture, so it never ends in a line."""
    picture = bpy.data.images.load(path)
    wide, tall = picture.size
    dots = np.array(picture.pixels[:], np.float32).reshape(tall, wide, 4)
    down, across = np.mgrid[0:tall, 0:wide]
    edge = np.minimum(np.minimum(across, wide - 1 - across), np.minimum(down, tall - 1 - down))
    fade = np.clip((edge - 2) / 70.0, 0, 1)
    fade = fade * fade * (3 - 2 * fade)
    shadow = dots[..., :3].max(axis=2) < 0.02  # the figures themselves are left alone
    faint = np.clip((dots[..., 3] - 0.03) / 0.97, 0, 1) * fade
    dots[..., 3] = np.where(shadow, faint, dots[..., 3])
    picture.pixels = dots.ravel()
    picture.filepath_raw = path
    picture.file_format = "PNG"
    picture.save()


def render(name, quick):
    make, turn, middle, half = PIECES[name]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    lights.clear()
    make()
    bpy.context.view_layer.update()
    spin_by = Matrix.Rotation(math.radians(turn), 4, "Z")
    for part in list(bpy.context.scene.objects):
        part.matrix_world = spin_by @ part.matrix_world
    eye = studio(middle, half, quick, STEEP if name.split("_")[0] in LYING else ELEVATION)
    bpy.context.scene.render.filepath = os.path.join(OUT, name + ".png")
    bpy.ops.render.render(write_still=True)
    soften(bpy.context.scene.render.filepath)
    found = []
    for at, radius, color in lights:
        seen = world_to_camera_view(bpy.context.scene, eye, spin_by @ at)
        found.append([round(seen.x * 2 - 1, 3), round(1 - seen.y * 2, 3), round(radius / half, 3), color])
    return found


def main():
    asked = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    quick = "--quick" in asked
    names = [a for a in asked if not a.startswith("--")] or list(PIECES)
    os.makedirs(OUT, exist_ok=True)
    where = os.path.join(ROOT, "scripts", "decor_lights.gd")
    made = {}
    for name in names:
        made[name] = render(name, quick)
        print("made", name, flush=True)
    known = {}
    if os.path.exists(where):
        for name, rest in re.findall(r'^\t"(\w+)": (\[.*\]),$', open(where, encoding="utf-8").read(), re.M):
            known[name] = json.loads(rest)
    known.update(made)
    with open(where, "w", encoding="utf-8", newline="\n") as file:
        file.write("extends Object\n## Where each holiday piece glows: across, down and radius, in halves of its picture.\n## Written by tools/make_decor.py.\n\nconst SPOTS := {\n")
        for name in PIECES:
            if known.get(name):
                file.write('\t"%s": %s,\n' % (name, json.dumps(known[name])))
        file.write("}\n")


main()
