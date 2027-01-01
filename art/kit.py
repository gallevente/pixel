"""Small modelling helpers shared by the build scripts. Runs inside Blender."""
import math
import os
import bpy

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
_mats = {}


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _mats.clear()


def mat(name, color, rough=0.8, metal=0.0, glow=0.0):
    """color is sRGB 0-255, the way a palette lists it."""
    if name in _mats:
        return _mats[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    lin = [((c / 255 + 0.055) / 1.055) ** 2.4 if c > 10 else c / 255 / 12.92 for c in color] + [1.0]
    bsdf.inputs["Base Color"].default_value = lin
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if glow:
        bsdf.inputs["Emission Color"].default_value = lin
        bsdf.inputs["Emission Strength"].default_value = glow
    _mats[name] = m
    return m


def mesh(name, verts, faces, material, parent=None, loc=(0, 0, 0)):
    """faces: index tuples, or (index tuple, material slot) when material is a list."""
    me = bpy.data.meshes.new(name)
    plain = [f if isinstance(f[0], int) else f[0] for f in faces]
    me.from_pydata(verts, [], plain)
    for m in material if isinstance(material, list) else [material]:
        me.materials.append(m)
    for poly, f in zip(me.polygons, faces):
        if not isinstance(f[0], int):
            poly.material_index = f[1]
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    ob.location = loc
    ob.parent = parent
    # Point every face outwards
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    return ob


def loft(name, rings, material, parent=None):
    """Skin a list of equal-length closed rings and cap both ends."""
    n = len(rings[0])
    verts = [v for r in rings for v in r]
    faces = []
    for i in range(len(rings) - 1):
        for k in range(n):
            a, b = i * n + k, i * n + (k + 1) % n
            faces.append((a, b, b + n, a + n))
    faces.append(tuple(range(n)))
    faces.append(tuple(range((len(rings) - 1) * n, len(rings) * n)))
    return mesh(name, verts, faces, material, parent)


BOX = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]


class Batch:
    """Collects many boxes, quads and cylinders into one object."""

    def __init__(self):
        self.v, self.f, self.m = [], [], []

    def _slot(self, material):
        if material not in self.m:
            self.m.append(material)
        return self.m.index(material)

    def box(self, center, size, material, taper=1.0):
        o, s = len(self.v), self._slot(material)
        for x in (-1, 1):
            for y in (-1, 1):
                for z in (-1, 1):
                    t = taper if z > 0 else 1.0
                    self.v.append((center[0] + x * size[0] / 2 * t, center[1] + y * size[1] / 2 * t, center[2] + z * size[2] / 2))
        self.f += [(tuple(o + i for i in q), s) for q in BOX]
        return self

    def quad(self, pts, material):
        o = len(self.v)
        self.v += pts
        self.f.append((tuple(range(o, o + len(pts))), self._slot(material)))
        return self

    def cyl(self, a, b, r1, r2, material, sides=6, caps=True):
        """Tapered cylinder between two points along any axis."""
        from mathutils import Vector
        a, b = Vector(a), Vector(b)
        d = (b - a).normalized()
        u = d.orthogonal().normalized()
        w = d.cross(u)
        o, s = len(self.v), self._slot(material)
        for p, r in ((a, r1), (b, r2)):
            for k in range(sides):
                t = math.tau * k / sides
                self.v.append(tuple(p + (u * math.cos(t) + w * math.sin(t)) * r))
        for k in range(sides):
            j = (k + 1) % sides
            self.f.append(((o + k, o + j, o + sides + j, o + sides + k), s))
        if caps:
            self.f.append((tuple(o + k for k in range(sides)), s))
            self.f.append((tuple(o + sides + k for k in range(sides)), s))
        return self

    def build(self, name, parent=None, loc=(0, 0, 0)):
        return mesh(name, self.v, self.f, self.m, parent, loc)


def empty(name, loc, parent=None):
    e = bpy.data.objects.new(name, None)
    bpy.context.scene.collection.objects.link(e)
    e.location = loc
    e.parent = parent
    return e


def save(name, skip=None):
    """Keep the .blend in art/ and export the .glb into the game, without objects whose name starts with skip."""
    tris = {}
    for o in bpy.data.objects:
        if o.type == "MESH":
            tris[o.name] = sum(len(p.vertices) - 2 for p in o.data.polygons)
    print(f"{name}: {sum(tris.values())} triangles", tris)
    for space in (s for screen in bpy.data.screens for area in screen.areas for s in area.spaces if s.type == "FILE_BROWSER" and s.params):
        space.params.directory = b"/" * 1000  # or the name of whoever is at this computer ends up in the file
        space.params.directory = b"//"  # a short text alone leaves the rest of the long one behind it
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, "art", name + ".blend"))
    for o in [o for o in bpy.data.objects if skip and o.name.startswith(skip)]:
        bpy.data.objects.remove(o)
    out = os.path.join(ROOT, "game", "models")
    os.makedirs(out, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, name + ".glb"), export_format="GLB", export_apply=True)
