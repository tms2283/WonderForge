#!/usr/bin/env python3
"""Deterministic Blender 5.3 PBR asset pipeline for WonderForge: Genesis (Gate P1).

Run via Blender 5.3:
    blender --background --factory-startup --python art_pipeline/generate_blender_assets.py

Produces:
  - Master .blend files in godot-genesis/art/source/
  - Tiered Y-up PBR .glb exports (*_creator.glb, *_explorer.glb) in godot-genesis/assets/models/
  - Updated assets/models/asset_manifest.json (4 primary workshop & observatory tiers)
  - Updated assets/models/hero_props_manifest.json (Ribbon Bridge, Waterwheel Mill, Copperglass Foundry)

Coordinate convention:
  Public helper P(x, y_up, z_godot) maps Godot Y-up (x, y_up, z_godot) into
  Blender Z-up (x, -z_godot, y_up), so `export_yup=True` outputs exact Godot
  Y-up / -Z-forward coordinates with zero runtime rotation hacks.
"""
from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path

import bmesh
import bpy
import numpy as np
from mathutils import Euler, Matrix, Vector

HERE = Path(__file__).resolve().parents[1]
MODELS_DIR = HERE / "assets" / "models"
SOURCE_DIR = HERE / "art" / "source"
MODELS_DIR.mkdir(parents=True, exist_ok=True)
SOURCE_DIR.mkdir(parents=True, exist_ok=True)


def P(x: float, y_up: float, z_godot: float) -> Vector:
    return Vector((float(x), -float(z_godot), float(y_up)))


def _fbm_grid(size: int, seed: int, octaves: int = 4) -> np.ndarray:
    rng = np.random.default_rng(seed)
    acc = np.zeros((size, size), dtype=np.float32)
    amp = 1.0
    norm = 0.0
    for oct_idx in range(octaves):
        freq = max(2, 4 * (1 << oct_idx))
        coarse = rng.random((freq, freq), dtype=np.float32)
        # Tileable bilinear upsample
        coords = np.linspace(0, freq, size, endpoint=False, dtype=np.float32)
        x0 = np.floor(coords).astype(np.int32) % freq
        x1 = (x0 + 1) % freq
        fx = (coords - np.floor(coords)).astype(np.float32)
        y0 = x0[:, None]
        y1 = x1[:, None]
        fy = fx[:, None]
        c00 = coarse[y0, x0[None, :]]
        c10 = coarse[y0, x1[None, :]]
        c01 = coarse[y1, x0[None, :]]
        c11 = coarse[y1, x1[None, :]]
        interp = (c00 * (1 - fx[None, :]) + c10 * fx[None, :]) * (1 - fy) + (
            c01 * (1 - fx[None, :]) + c11 * fx[None, :]
        ) * fy
        acc += interp * amp
        norm += amp
        amp *= 0.5
    return acc / max(norm, 1e-6)


def _height_to_normal(height: np.ndarray, strength: float = 2.0) -> np.ndarray:
    dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * strength
    dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * strength
    nz = np.ones_like(height)
    length = np.sqrt(dx * dx + dy * dy + nz * nz)
    nx = (-dx / length) * 0.5 + 0.5
    ny = (-dy / length) * 0.5 + 0.5
    nzz = (nz / length) * 0.5 + 0.5
    return np.stack([nx, ny, nzz, np.ones_like(height)], axis=-1)


def _make_image(name: str, rgba: np.ndarray, colorspace: str = "sRGB") -> bpy.types.Image:
    h, w, _ = rgba.shape
    img = bpy.data.images.new(name, width=w, height=h, alpha=False)
    img.colorspace_settings.name = colorspace
    clipped = np.clip(rgba, 0.0, 1.0).astype(np.float32)
    img.pixels.foreach_set(clipped.ravel())
    img.pack()
    return img


def _build_texture_maps(tex_size: int) -> dict[str, dict[str, bpy.types.Image]]:
    maps: dict[str, dict[str, bpy.types.Image]] = {}
    u = np.linspace(0.0, 1.0, tex_size, endpoint=False, dtype=np.float32)[None, :]
    v = np.linspace(0.0, 1.0, tex_size, endpoint=False, dtype=np.float32)[:, None]

    # 1. Pale limestone masonry (ashlar courses + pores)
    noise_stone = _fbm_grid(tex_size, 101, 4)
    rows = 6
    cols = 3
    row_idx = np.floor(v * rows)
    u_shift = (u + (row_idx % 2) * (0.5 / cols)) % 1.0
    fy = (v * rows) % 1.0
    fx = (u_shift * cols) % 1.0
    mortar = np.minimum(np.minimum(fy, 1.0 - fy) * rows, np.minimum(fx, 1.0 - fx) * cols)
    mortar_mask = np.clip((mortar - 0.03) / 0.05, 0.0, 1.0)
    block_tone = 0.90 + 0.14 * ((np.floor(u_shift * cols) * 17 + row_idx * 31) % 7) / 6.0
    stone_h = mortar_mask * (0.65 + 0.35 * noise_stone)
    base_col = np.array([216 / 255, 201 / 255, 173 / 255], dtype=np.float32)
    mortar_col = np.array([148 / 255, 141 / 255, 126 / 255], dtype=np.float32)
    stone_rgb = (
        mortar_col[None, None, :] * (1.0 - mortar_mask[..., None])
        + base_col[None, None, :] * block_tone[..., None] * (0.86 + 0.22 * noise_stone[..., None]) * mortar_mask[..., None]
    )
    stone_rgba = np.concatenate([stone_rgb, np.ones((tex_size, tex_size, 1), dtype=np.float32)], axis=-1)
    stone_rough = np.clip(0.82 + 0.14 * (1.0 - stone_h), 0.72, 0.98)
    stone_r_rgba = np.stack([stone_rough, stone_rough, stone_rough, np.ones_like(stone_rough)], axis=-1)
    maps["limestone"] = {
        "albedo": _make_image("WF_Limestone_Alb", stone_rgba, "sRGB"),
        "rough": _make_image("WF_Limestone_Rgh", stone_r_rgba, "Non-Color"),
        "normal": _make_image("WF_Limestone_Nrm", _height_to_normal(stone_h, 2.4), "Non-Color"),
    }

    # 2. Brushed aged copper with subtle patina
    noise_cu = _fbm_grid(tex_size, 202, 4)
    brush = 0.5 + 0.5 * np.sin(u * 140.0 + noise_cu * 6.0)
    patina = np.clip((noise_cu - 0.60) * 2.8, 0.0, 1.0)
    cu_warm = np.array([174 / 255, 121 / 255, 84 / 255], dtype=np.float32)
    cu_pat = np.array([103 / 255, 185 / 255, 179 / 255], dtype=np.float32)
    cu_rgb = cu_warm[None, None, :] * (0.88 + 0.18 * brush[..., None]) * (1.0 - 0.45 * patina[..., None]) + cu_pat[None, None, :] * (0.45 * patina[..., None])
    cu_r = np.clip(0.28 + 0.20 * patina + 0.10 * (1.0 - brush), 0.20, 0.65)
    maps["copper"] = {
        "albedo": _make_image("WF_Copper_Alb", np.concatenate([cu_rgb, np.ones((tex_size, tex_size, 1), dtype=np.float32)], axis=-1), "sRGB"),
        "rough": _make_image("WF_Copper_Rgh", np.stack([cu_r, cu_r, cu_r, np.ones_like(cu_r)], axis=-1), "Non-Color"),
        "normal": _make_image("WF_Copper_Nrm", _height_to_normal(0.5 * brush + 0.5 * noise_cu, 1.1), "Non-Color"),
    }

    # 3. Oak timber planks & grain
    noise_w = _fbm_grid(tex_size, 303, 4)
    planks = 4
    py = (v * planks) % 1.0
    plank_seam = np.clip(np.minimum(py, 1.0 - py) * planks / 0.06, 0.0, 1.0)
    grain = 0.5 + 0.5 * np.sin((v * 52.0 + noise_w * 5.0) * math.pi)
    wood_col = np.array([138 / 255, 96 / 255, 62 / 255], dtype=np.float32)
    wood_dark = np.array([86 / 255, 58 / 255, 38 / 255], dtype=np.float32)
    wood_rgb = wood_dark[None, None, :] * (1.0 - plank_seam[..., None]) + wood_col[None, None, :] * (0.76 + 0.28 * grain[..., None]) * plank_seam[..., None]
    wood_r = np.clip(0.74 + 0.16 * (1.0 - grain), 0.65, 0.94)
    maps["oak"] = {
        "albedo": _make_image("WF_Oak_Alb", np.concatenate([wood_rgb, np.ones((tex_size, tex_size, 1), dtype=np.float32)], axis=-1), "sRGB"),
        "rough": _make_image("WF_Oak_Rgh", np.stack([wood_r, wood_r, wood_r, np.ones_like(wood_r)], axis=-1), "Non-Color"),
        "normal": _make_image("WF_Oak_Nrm", _height_to_normal(plank_seam * (0.6 + 0.4 * grain), 1.8), "Non-Color"),
    }

    # 4. Woven workshop canvas awning (limestone cream + copper/teal stripes)
    stripe = ((np.floor(u * 8.0) % 2) == 0).astype(np.float32)
    weave = 0.5 + 0.25 * np.sin(u * 180.0) + 0.25 * np.sin(v * 180.0)
    c_cream = np.array([222 / 255, 206 / 255, 174 / 255], dtype=np.float32)
    c_terra = np.array([174 / 255, 108 / 255, 76 / 255], dtype=np.float32)
    canv_rgb = (c_cream[None, None, :] * stripe[..., None] + c_terra[None, None, :] * (1.0 - stripe[..., None])) * (0.90 + 0.10 * weave[..., None])
    canv_r = np.full((tex_size, tex_size), 0.88, dtype=np.float32)
    maps["canvas"] = {
        "albedo": _make_image("WF_Canvas_Alb", np.concatenate([canv_rgb, np.ones((tex_size, tex_size, 1), dtype=np.float32)], axis=-1), "sRGB"),
        "rough": _make_image("WF_Canvas_Rgh", np.stack([canv_r, canv_r, canv_r, np.ones_like(canv_r)], axis=-1), "Non-Color"),
        "normal": _make_image("WF_Canvas_Nrm", _height_to_normal(weave, 0.9), "Non-Color"),
    }

    return maps


def _make_pbr_material(
    name: str,
    base_rgba: tuple[float, float, float, float],
    metallic: float,
    roughness: float,
    tex_bundle: dict[str, bpy.types.Image] | None = None,
    emission_rgba: tuple[float, float, float, float] | None = None,
    emission_strength: float = 0.0,
    alpha: float = 1.0,
) -> bpy.types.Material:
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nodes = nt.nodes
    links = nt.links
    bsdf = nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = base_rgba
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Alpha"].default_value = alpha
    if alpha < 0.99:
        mat.blend_method = "BLEND" if hasattr(mat, "blend_method") else "OPAQUE"
    if emission_rgba is not None and emission_strength > 0.0:
        bsdf.inputs["Emission Color"].default_value = emission_rgba
        bsdf.inputs["Emission Strength"].default_value = emission_strength

    if tex_bundle is not None:
        tex_coord = nodes.new("ShaderNodeTexCoord")
        alb_node = nodes.new("ShaderNodeTexImage")
        alb_node.image = tex_bundle["albedo"]
        links.new(tex_coord.outputs["UV"], alb_node.inputs["Vector"])
        # Multiply tint slightly with base_rgba
        mix = nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        mix.blend_type = "MULTIPLY"
        mix.inputs["Factor"].default_value = 0.35
        mix.inputs[7].default_value = base_rgba
        links.new(alb_node.outputs["Color"], mix.inputs[6])
        links.new(mix.outputs[2], bsdf.inputs["Base Color"])

        rgh_node = nodes.new("ShaderNodeTexImage")
        rgh_node.image = tex_bundle["rough"]
        links.new(tex_coord.outputs["UV"], rgh_node.inputs["Vector"])
        links.new(rgh_node.outputs["Color"], bsdf.inputs["Roughness"])

        nrm_tex = nodes.new("ShaderNodeTexImage")
        nrm_tex.image = tex_bundle["normal"]
        links.new(tex_coord.outputs["UV"], nrm_tex.inputs["Vector"])
        nrm_map = nodes.new("ShaderNodeNormalMap")
        nrm_map.inputs["Strength"].default_value = 0.65
        links.new(nrm_tex.outputs["Color"], nrm_map.inputs["Color"])
        links.new(nrm_map.outputs["Normal"], bsdf.inputs["Normal"])

    return mat


def _apply_box_uvs(bm: bmesh.types.BMesh, uv_scale: float = 0.38) -> None:
    uv_layer = bm.loops.layers.uv.verify()
    for face in bm.faces:
        n = face.normal
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        for loop in face.loops:
            co = loop.vert.co
            if az >= ax and az >= ay:
                u, v = co.x * uv_scale, co.y * uv_scale
            elif ax >= ay and ax >= az:
                u, v = co.y * uv_scale, co.z * uv_scale
            else:
                u, v = co.x * uv_scale, co.z * uv_scale
            loop[uv_layer].uv = (u, v)


class BlenderBuilder:
    def __init__(self, scene_name: str, low: bool = False):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.scene = bpy.context.scene
        self.scene.name = scene_name
        self.low = low
        self.tex_size = 192 if low else 384
        self.maps = _build_texture_maps(self.tex_size)
        self.materials = self._create_materials()
        self.root = bpy.data.objects.new(scene_name, None)
        self.scene.collection.objects.link(self.root)
        self.groups: dict[str, tuple[bpy.types.Object, bmesh.types.BMesh]] = {}
        self.node_count = 0

    def _create_materials(self) -> dict[str, bpy.types.Material]:
        return {
            "limestone": _make_pbr_material("WF_Limestone", (0.94, 0.89, 0.80, 1.0), 0.02, 0.88, self.maps["limestone"]),
            "limestone_light": _make_pbr_material("WF_LimestoneLight", (1.0, 0.96, 0.88, 1.0), 0.02, 0.85, self.maps["limestone"]),
            "limestone_dark": _make_pbr_material("WF_LimestoneDark", (0.64, 0.62, 0.56, 1.0), 0.04, 0.92, self.maps["limestone"]),
            "copper": _make_pbr_material("WF_Copper", (0.76, 0.48, 0.32, 1.0), 0.82, 0.34, self.maps["copper"]),
            "copper_patina": _make_pbr_material("WF_CopperPatina", (0.40, 0.72, 0.70, 1.0), 0.52, 0.46, self.maps["copper"]),
            "brass": _make_pbr_material("WF_Brass", (0.86, 0.66, 0.34, 1.0), 0.84, 0.28),
            "steel": _make_pbr_material("WF_Steel", (0.38, 0.46, 0.50, 1.0), 0.78, 0.38),
            "dark_steel": _make_pbr_material("WF_DarkSteel", (0.14, 0.21, 0.26, 1.0), 0.74, 0.46),
            "oak": _make_pbr_material("WF_Oak", (0.78, 0.58, 0.38, 1.0), 0.02, 0.78, self.maps["oak"]),
            "timber": _make_pbr_material("WF_Timber", (0.56, 0.40, 0.28, 1.0), 0.02, 0.84, self.maps["oak"]),
            "canvas": _make_pbr_material("WF_Canvas", (0.95, 0.91, 0.83, 1.0), 0.0, 0.88, self.maps["canvas"]),
            "glass": _make_pbr_material("WF_Glass", (0.38, 0.72, 0.76, 0.62), 0.15, 0.14, alpha=0.68),
            "amber_glow": _make_pbr_material("WF_AmberGlow", (0.96, 0.72, 0.36, 1.0), 0.10, 0.22, emission_rgba=(0.95, 0.62, 0.24, 1.0), emission_strength=1.35),
            "violet_crystal": _make_pbr_material("WF_VioletCrystal", (0.55, 0.51, 0.72, 1.0), 0.25, 0.18, emission_rgba=(0.56, 0.52, 0.78, 1.0), emission_strength=1.4),
            "turquoise_gem": _make_pbr_material("WF_TurquoiseGem", (0.40, 0.73, 0.70, 1.0), 0.20, 0.16, emission_rgba=(0.40, 0.75, 0.72, 1.0), emission_strength=1.2),
            "safety_amber": _make_pbr_material("WF_SafetyAmber", (0.93, 0.67, 0.32, 1.0), 0.15, 0.45),
        }

    def _get_bm(self, group_key: str, mat_name: str, parent: bpy.types.Object | None = None, origin: Vector | None = None) -> bmesh.types.BMesh:
        if group_key not in self.groups:
            mesh = bpy.data.meshes.new(f"{group_key}_Mesh")
            obj = bpy.data.objects.new(group_key, mesh)
            obj.data.materials.append(self.materials[mat_name])
            obj.parent = parent if parent is not None else self.root
            if origin is not None:
                obj.location = origin
            self.scene.collection.objects.link(obj)
            self.groups[group_key] = (obj, bmesh.new())
            self.node_count += 1
        return self.groups[group_key][1]

    def _append_bm(self, dst: bmesh.types.BMesh, src: bmesh.types.BMesh, mat_xform: Matrix) -> None:
        bmesh.ops.transform(src, matrix=mat_xform, verts=src.verts)
        vert_map = {}
        for v in src.verts:
            vert_map[v.index] = dst.verts.new(v.co)
        dst.verts.ensure_lookup_table()
        for f in src.faces:
            try:
                nf = dst.faces.new([vert_map[v.index] for v in f.verts])
                nf.smooth = f.smooth
            except ValueError:
                pass
        src.free()

    def add_box(
        self,
        group: str,
        mat: str,
        at: tuple[float, float, float],
        size: tuple[float, float, float],
        rot_euler_godot: tuple[float, float, float] = (0.0, 0.0, 0.0),
        bevel_w: float = 0.0,
        parent: bpy.types.Object | None = None,
        local: bool = False,
    ) -> None:
        w, h, d = size
        src = bmesh.new()
        bmesh.ops.create_cube(src, size=1.0)
        bmesh.ops.scale(src, vec=(w, d, h), verts=src.verts)
        if bevel_w > 0.0 and not self.low:
            bmesh.ops.bevel(
                src,
                geom=list(src.edges),
                offset=min(bevel_w, min(w, h, d) * 0.18),
                segments=1,
                affect="EDGES",
            )
        rx, ry, rz = rot_euler_godot
        # Godot Euler (rx, ry, rz) -> Blender rotation: X=rx, Y=-rz, Z=ry
        rot_m = Euler((rx, -rz, ry), "XYZ").to_matrix().to_4x4()
        pos = Vector(at) if local else P(*at)
        xform = Matrix.Translation(pos) @ rot_m
        self._append_bm(self._get_bm(f"{group}_{mat}", mat, parent), src, xform)

    def add_cylinder(
        self,
        group: str,
        mat: str,
        at: tuple[float, float, float],
        r_bottom: float,
        r_top: float,
        height: float,
        sides: int = 16,
        rot_euler_godot: tuple[float, float, float] = (0.0, 0.0, 0.0),
        parent: bpy.types.Object | None = None,
        local: bool = False,
    ) -> None:
        src = bmesh.new()
        seg = max(8, sides // 2) if self.low else sides
        bmesh.ops.create_cone(
            src,
            cap_ends=True,
            cap_tris=False,
            segments=seg,
            radius1=r_bottom,
            radius2=r_top,
            depth=height,
        )
        for f in src.faces:
            if abs(f.normal.z) < 0.7:
                f.smooth = True
        rx, ry, rz = rot_euler_godot
        rot_m = Euler((rx, -rz, ry), "XYZ").to_matrix().to_4x4()
        pos = Vector(at) if local else P(*at)
        self._append_bm(self._get_bm(f"{group}_{mat}", mat, parent), src, Matrix.Translation(pos) @ rot_m)

    def add_beam(
        self,
        group: str,
        mat: str,
        a: tuple[float, float, float],
        b: tuple[float, float, float],
        rad: float,
        sides: int = 10,
        parent: bpy.types.Object | None = None,
    ) -> None:
        pa, pb = P(*a), P(*b)
        v = pb - pa
        length = v.length
        if length < 1e-4:
            return
        src = bmesh.new()
        seg = max(6, sides // 2) if self.low else sides
        bmesh.ops.create_cone(src, cap_ends=True, cap_tris=False, segments=seg, radius1=rad, radius2=rad, depth=length)
        for f in src.faces:
            if abs(f.normal.z) < 0.7:
                f.smooth = True
        quat = Vector((0.0, 0.0, 1.0)).rotation_difference(v.normalized())
        xform = Matrix.Translation((pa + pb) * 0.5) @ quat.to_matrix().to_4x4()
        self._append_bm(self._get_bm(f"{group}_{mat}", mat, parent), src, xform)

    def add_torus(
        self,
        group: str,
        mat: str,
        at: tuple[float, float, float],
        major_r: float,
        minor_r: float,
        major_seg: int = 28,
        minor_seg: int = 10,
        rot_euler_godot: tuple[float, float, float] = (0.0, 0.0, 0.0),
        parent: bpy.types.Object | None = None,
        local: bool = False,
    ) -> None:
        maj = max(12, major_seg // 2) if self.low else major_seg
        min_s = max(6, minor_seg // 2) if self.low else minor_seg
        src = bmesh.new()
        ring_verts = []
        for i in range(maj):
            theta = i * math.tau / maj
            ct, st = math.cos(theta), math.sin(theta)
            loop_v = []
            for j in range(min_s):
                phi = j * math.tau / min_s
                cp, sp = math.cos(phi), math.sin(phi)
                r = major_r + minor_r * cp
                loop_v.append(src.verts.new((r * ct, r * st, minor_r * sp)))
            ring_verts.append(loop_v)
        for i in range(maj):
            ni = (i + 1) % maj
            for j in range(min_s):
                nj = (j + 1) % min_s
                f = src.faces.new([ring_verts[i][j], ring_verts[ni][j], ring_verts[ni][nj], ring_verts[i][nj]])
                f.smooth = True
        rx, ry, rz = rot_euler_godot
        rot_m = Euler((rx, -rz, ry), "XYZ").to_matrix().to_4x4()
        pos = Vector(at) if local else P(*at)
        self._append_bm(self._get_bm(f"{group}_{mat}", mat, parent), src, Matrix.Translation(pos) @ rot_m)

    def add_sphere(
        self,
        group: str,
        mat: str,
        at: tuple[float, float, float],
        radius: float,
        subdiv: int = 2,
        parent: bpy.types.Object | None = None,
        local: bool = False,
    ) -> None:
        src = bmesh.new()
        bmesh.ops.create_icosphere(src, subdivisions=(1 if self.low else subdiv), radius=radius)
        for f in src.faces:
            f.smooth = True
        pos = Vector(at) if local else P(*at)
        self._append_bm(self._get_bm(f"{group}_{mat}", mat, parent), src, Matrix.Translation(pos))

    def add_gear_pivot(
        self,
        pivot_name: str,
        at: tuple[float, float, float],
        radius: float,
        thick: float,
        teeth: int,
        mat: str,
        axis: str = "z",
    ) -> bpy.types.Object:
        pivot = bpy.data.objects.new(pivot_name, None)
        pivot.parent = self.root
        pivot.location = P(*at)
        self.scene.collection.objects.link(pivot)
        self.node_count += 1

        t_count = max(10, (teeth * 2) // 3) if self.low else teeth
        n = t_count * 4
        src = bmesh.new()
        half_t = thick * 0.5
        inner_r = radius * 0.42
        outer_pts = []
        inner_pts = []
        for i in range(n):
            ang = i * math.tau / n
            r = radius * (1.10 if i % 4 in (1, 2) else 0.90)
            outer_pts.append((math.cos(ang) * r, math.sin(ang) * r))
            inner_pts.append((math.cos(ang) * inner_r, math.sin(ang) * inner_r))

        v_out_f = [src.verts.new((x, y, -half_t)) for x, y in outer_pts]
        v_out_b = [src.verts.new((x, y, half_t)) for x, y in outer_pts]
        v_in_f = [src.verts.new((x, y, -half_t)) for x, y in inner_pts]
        v_in_b = [src.verts.new((x, y, half_t)) for x, y in inner_pts]

        for i in range(n):
            k = (i + 1) % n
            src.faces.new([v_in_f[i], v_out_f[i], v_out_f[k], v_in_f[k]])
            src.faces.new([v_in_b[k], v_out_b[k], v_out_b[i], v_in_b[i]])
            src.faces.new([v_out_f[i], v_out_b[i], v_out_b[k], v_out_f[k]])
            src.faces.new([v_in_b[i], v_in_f[i], v_in_f[k], v_in_b[k]])

        rot_m = Matrix.Identity(4)
        if axis == "z":
            rot_m = Euler((math.pi * 0.5, 0.0, 0.0), "XYZ").to_matrix().to_4x4()
        elif axis == "x":
            rot_m = Euler((0.0, math.pi * 0.5, 0.0), "XYZ").to_matrix().to_4x4()
        self._append_bm(self._get_bm(f"{pivot_name}_Rim_{mat}", mat, pivot), src, rot_m)

        # Hub + spokes inside pivot local coordinates
        spokes = 6
        for i in range(spokes):
            ang = i * math.tau / spokes
            if axis == "z":
                end = (math.cos(ang) * radius * 0.45, 0.0, math.sin(ang) * radius * 0.45)
            elif axis == "x":
                end = (0.0, math.cos(ang) * radius * 0.45, math.sin(ang) * radius * 0.45)
            else:
                end = (math.cos(ang) * radius * 0.45, math.sin(ang) * radius * 0.45, 0.0)
            src_s = bmesh.new()
            bmesh.ops.create_cone(src_s, cap_ends=True, cap_tris=False, segments=6, radius1=radius * 0.055, radius2=radius * 0.055, depth=radius * 0.48)
            v_dir = Vector(end).normalized()
            q = Vector((0.0, 0.0, 1.0)).rotation_difference(v_dir)
            self._append_bm(self._get_bm(f"{pivot_name}_Spoke_dark_steel", "dark_steel", pivot), src_s, Matrix.Translation(Vector(end) * 0.5) @ q.to_matrix().to_4x4())

        self.add_cylinder(
            f"{pivot_name}_Hub",
            "dark_steel",
            (0.0, 0.0, 0.0),
            radius * 0.16,
            radius * 0.16,
            thick * 1.45,
            sides=12,
            rot_euler_godot=(math.pi * 0.5, 0.0, 0.0) if axis == "z" else ((0.0, 0.0, math.pi * 0.5) if axis == "x" else (0.0, 0.0, 0.0)),
            parent=pivot,
            local=True,
        )
        return pivot

    def finalize_and_export(self, stem: str, blend_name: str | None = None, master_blend: str | None = None) -> dict:
        for group_key, (obj, bm) in self.groups.items():
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            _apply_box_uvs(bm, uv_scale=0.35)
            bm.to_mesh(obj.data)
            bm.free()
            obj.data.update()

        if blend_name is not None:
            blend_path = SOURCE_DIR / f"{blend_name}.blend"
            bpy.ops.wm.save_as_mainfile(filepath=str(blend_path))

        glb_path = MODELS_DIR / f"{stem}.glb"
        bpy.ops.export_scene.gltf(
            filepath=str(glb_path),
            export_format="GLB",
            export_yup=True,
            export_apply=True,
            export_normals=True,
            export_texcoords=True,
            export_materials="EXPORT",
            export_image_format="AUTO",
            export_animations=False,
        )

        tri_count = 0
        for obj in bpy.data.objects:
            if obj.type == "MESH" and obj.data is not None:
                obj.data.calc_loop_triangles()
                tri_count += len(obj.data.loop_triangles)

        raw = glb_path.read_bytes()
        src_blend = master_blend or blend_name or stem
        return {
            "asset": stem,
            "source": f"Blender 5.3.0 procedural PBR asset (art/source/{src_blend}.blend)",
            "preview_status": "gate-p1 Blender 5.3 PBR hero asset",
            "quality": "explorer" if self.low else "creator_ultra",
            "nodes": self.node_count,
            "triangles": tri_count,
            "bytes": len(raw),
            "sha256": hashlib.sha256(raw).hexdigest(),
        }


# ---------------------------------------------------------------------------
# 1. FOUNDERS' WORKSHOP (Hero Building)
# ---------------------------------------------------------------------------
def build_founders_workshop(low: bool = False) -> dict:
    b = BlenderBuilder("FoundersWorkshop", low=low)

    # Terraced stone plinth & courtyard pavers (matches collider: size (13, 0.42, 11) top y=0.54)
    b.add_box("Plinth", "limestone_dark", (0, 0.17, 0), (14.4, 0.34, 12.2), bevel_w=0.04)
    b.add_box("Courtyard", "limestone", (0, 0.44, 0), (13.1, 0.20, 11.1), bevel_w=0.03)
    # Front stone entry steps (z = +5.6 to +6.75)
    b.add_box("EntryStep", "limestone_dark", (0, 0.14, 6.25), (6.4, 0.28, 1.3), bevel_w=0.03)
    b.add_box("EntryStep", "limestone_light", (0, 0.34, 5.75), (5.8, 0.22, 0.85), bevel_w=0.025)

    # Subtle inset ashlar stone pavers flush on courtyard
    if not low:
        for ix in range(-5, 6):
            for iz in range(-4, 5):
                mat = "limestone_light" if (ix + iz) % 3 == 0 else "limestone"
                b.add_box("CourtyardPaver", mat, (ix * 1.08, 0.545, iz * 1.12), (1.02, 0.03, 1.06), bevel_w=0.01)

    # 6 Buttress Piers (matches WorkshopPillarCollider at x=+/-6.0, z=-4.6, 0, +4.6)
    for x in (-6.0, 6.0):
        for z in (-4.65, 0.0, 4.65):
            b.add_box("PierBase", "limestone_dark", (x, 0.72, z), (1.04, 0.44, 1.04), bevel_w=0.03)
            b.add_box("PierShaft", "limestone", (x, 3.35, z), (0.76, 4.9, 0.76), bevel_w=0.03)
            b.add_box("PierBand", "limestone_light", (x, 3.10, z), (0.88, 0.22, 0.88), bevel_w=0.02)
            b.add_box("PierCap", "limestone_light", (x, 5.98, z), (1.12, 0.38, 1.12), bevel_w=0.03)

    # Rear Masonry Wall (matches WorkshopRearWallCollider at z=-5.1)
    b.add_box("RearWall", "limestone", (0, 3.30, -5.10), (11.6, 5.6, 0.42), bevel_w=0.02)
    b.add_box("RearWallBase", "limestone_dark", (0, 0.86, -5.10), (11.8, 0.65, 0.54), bevel_w=0.02)
    b.add_box("RearWallCornice", "limestone_light", (0, 6.18, -5.06), (12.2, 0.34, 0.60), bevel_w=0.03)
    # Rear wall oak timber pilasters & copper bracing (zero z-fighting offsets)
    for x in (-3.6, 0.0, 3.6):
        b.add_box("RearTimber", "timber", (x, 3.30, -4.84), (0.28, 5.2, 0.16), bevel_w=0.015)
    b.add_box("RearTimberBelt", "timber", (0, 3.95, -4.84), (11.2, 0.24, 0.16), bevel_w=0.015)

    # Side Clerestory Glazed Bays with Stone Sills & Oak Mullions
    for side in (-1, 1):
        for z in (-2.4, 2.35):
            b.add_box("WindowSill", "limestone_light", (side * 6.02, 2.15, z), (0.52, 0.22, 3.35), bevel_w=0.02)
            b.add_box("WindowGlass", "glass", (side * 6.02, 3.72, z), (0.08, 2.85, 3.05))
            b.add_box("WindowHeader", "limestone_light", (side * 6.02, 5.25, z), (0.52, 0.24, 3.35), bevel_w=0.02)
            for zz in (-1.0, 0.0, 1.0):
                b.add_box("WindowMullion", "oak", (side * 6.02, 3.72, z + zz), (0.18, 2.88, 0.14), bevel_w=0.01)

    # Grand Front Radial Voussoir Arch (z = +5.45)
    for side in (-1, 1):
        b.add_box("EntryPierPlinth", "limestone_dark", (side * 5.25, 0.80, 5.45), (1.18, 0.62, 1.06), bevel_w=0.03)
        b.add_box("EntryPierShaft", "limestone", (side * 5.25, 2.95, 5.45), (0.86, 3.75, 0.82), bevel_w=0.03)
        b.add_box("EntryPierCap", "limestone_light", (side * 5.25, 4.95, 5.45), (1.06, 0.34, 0.98), bevel_w=0.025)

    voussoirs = 9 if low else 15
    arch_rx = 4.90
    arch_ry = 2.05
    arch_cy = 4.90
    for i in range(voussoirs):
        t = (i + 0.5) / voussoirs
        theta = math.pi * (1.0 - t)
        vx = arch_rx * math.cos(theta)
        vy = arch_cy + arch_ry * math.sin(theta)
        # Tangent angle in XY plane
        tx = -arch_rx * math.sin(theta)
        ty = arch_ry * math.cos(theta)
        tilt = math.atan2(ty, tx)
        is_key = i == voussoirs // 2
        mat = "limestone_light" if (is_key or i % 2 == 0) else "limestone"
        w_v = 1.02 if is_key else 0.96
        h_v = 0.86 if is_key else 0.64
        d_v = 0.88 if is_key else 0.78
        b.add_box("ArchVoussoir", mat, (vx, vy, 5.45), (w_v, h_v, d_v), rot_euler_godot=(0.0, 0.0, tilt), bevel_w=0.02)

    # Spandrel triangular stone fill between arch and roof eaves
    for side in (-1, 1):
        b.add_box("ArchSpandrel", "limestone", (side * 4.45, 6.18, 5.42), (1.95, 0.95, 0.50), rot_euler_godot=(0.0, 0.0, -side * 0.25), bevel_w=0.02)

    # Sloped Standing-Seam Copper Roof (smooth angled planes + ribs + timber rafters)
    eave_x = 6.75
    eave_y = 6.52
    ridge_y = 8.55
    slope_len = math.hypot(eave_x, ridge_y - eave_y)
    slope_angle = math.atan2(ridge_y - eave_y, eave_x)
    roof_len_z = 11.8

    for side in (-1, 1):
        mid_x = side * eave_x * 0.5
        mid_y = (eave_y + ridge_y) * 0.5
        # Solid pitched roof deck
        b.add_box(
            "CopperRoofDeck",
            "copper_patina",
            (mid_x, mid_y, 0.15),
            (slope_len, 0.14, roof_len_z),
            rot_euler_godot=(0.0, 0.0, -side * slope_angle),
            bevel_w=0.02,
        )
        # Standing seam copper ribs along the slope
        ribs = 6 if low else 11
        for i in range(ribs):
            rz = -5.4 + i * (10.8 / max(1, ribs - 1))
            b.add_box(
                "RoofStandingSeam",
                "copper",
                (mid_x, mid_y + 0.09, rz),
                (slope_len + 0.04, 0.10, 0.09),
                rot_euler_godot=(0.0, 0.0, -side * slope_angle),
            )
        # Exposed oak rafters & cross collar beams
        rafters = 4 if low else 7
        for i in range(rafters):
            rz = -4.9 + i * (9.8 / max(1, rafters - 1))
            b.add_beam("RoofRafter", "oak", (0.0, ridge_y - 0.16, rz), (side * 6.35, eave_y - 0.14, rz), 0.11, sides=8)
            if i in (0, rafters // 2, rafters - 1):
                b.add_beam("TrussTieBeam", "timber", (-5.7, 6.22, rz), (5.7, 6.22, rz), 0.11, sides=8)
                b.add_beam("TrussKingPost", "oak", (0.0, 6.22, rz), (0.0, ridge_y - 0.22, rz), 0.10, sides=8)
        # Eave copper gutters
        b.add_beam("EaveGutter", "copper", (side * 6.65, eave_y - 0.08, -5.75), (side * 6.65, eave_y - 0.08, 5.95), 0.12, sides=10)

    # Brass Ridge Cap & Finials
    b.add_box("RoofRidgeCap", "brass", (0.0, ridge_y + 0.10, 0.15), (0.38, 0.24, roof_len_z + 0.2), bevel_w=0.03)
    for fz in (-5.2, 5.4):
        b.add_cylinder("RidgeFinial", "brass", (0.0, ridge_y + 0.65, fz), 0.14, 0.03, 0.90, sides=12)
        b.add_sphere("RidgeFinialOrb", "copper", (0.0, ridge_y + 1.15, fz), 0.14, subdiv=1)

    # Woven Canvas Awning on West Side (human-scale shelter)
    b.add_box("SideAwning", "canvas", (-7.45, 3.85, 0.8), (2.75, 0.08, 5.2), rot_euler_godot=(0.0, 0.0, 0.34), bevel_w=0.02)
    for az in (-1.5, 0.8, 3.1):
        b.add_beam("AwningStrut", "oak", (-6.05, 4.30, az), (-8.65, 3.35, az), 0.07, sides=8)
        b.add_beam("AwningSupportPost", "timber", (-8.55, 0.36, az), (-8.55, 3.35, az), 0.09, sides=8)

    # Warm Entry Lanterns flanking the arch
    for side in (-1, 1):
        lx = side * 5.25
        b.add_beam("LanternBracket", "dark_steel", (lx, 3.55, 5.88), (lx, 3.55, 6.42), 0.055, sides=8)
        b.add_cylinder("LanternCap", "copper", (lx, 3.45, 6.38), 0.24, 0.06, 0.22, sides=8)
        b.add_cylinder("LanternGlass", "amber_glow", (lx, 3.18, 6.38), 0.16, 0.14, 0.34, sides=8)
        b.add_cylinder("LanternBase", "dark_steel", (lx, 2.98, 6.38), 0.12, 0.16, 0.08, sides=8)

    # Interior Stations: Oak Workbench, Lathe, Overhead Crane, Boiler & Smokestack
    b.add_box("WorkbenchTop", "oak", (-3.1, 1.48, -1.5), (4.2, 0.20, 1.85), bevel_w=0.025)
    for lx in (-4.8, -1.4):
        for lz in (-2.2, -0.8):
            b.add_box("WorkbenchLeg", "timber", (lx, 0.96, lz), (0.18, 0.96, 0.18), bevel_w=0.015)
    b.add_box("WorkbenchStretcher", "timber", (-3.1, 0.72, -1.5), (3.6, 0.12, 0.14))
    # Blueprint scroll & brass caliper prop on workbench
    b.add_cylinder("BlueprintScroll", "limestone_light", (-3.9, 1.66, -1.2), 0.08, 0.08, 0.95, sides=10, rot_euler_godot=(0.0, 0.35, math.pi * 0.5))
    b.add_box("ViseBody", "dark_steel", (-1.45, 1.66, -0.78), (0.28, 0.20, 0.32), bevel_w=0.02)

    # Lathe & Gear Drive
    b.add_box("LatheBed", "dark_steel", (2.6, 1.25, -2.1), (3.1, 0.32, 0.95), bevel_w=0.02)
    for lx in (1.35, 3.85):
        b.add_box("LatheLeg", "dark_steel", (lx, 0.80, -2.1), (0.26, 0.62, 0.82), bevel_w=0.015)
    b.add_beam("LatheShaft", "steel", (1.2, 1.88, -2.1), (4.1, 1.88, -2.1), 0.11, sides=10)
    b.add_cylinder("LatheChuck", "brass", (1.65, 1.88, -2.1), 0.28, 0.28, 0.35, sides=14, rot_euler_godot=(0.0, 0.0, math.pi * 0.5))

    # Animated rotating interior gears mounted on a bolted steel & oak stanchion frame
    b.add_box("GearFrameBase", "dark_steel", (3.35, 0.72, -2.85), (3.4, 0.36, 0.65), bevel_w=0.02)
    for gx in (1.85, 3.35, 4.85):
        b.add_beam("GearFramePost", "dark_steel", (gx, 0.85, -2.85), (gx, 4.15, -2.85), 0.10, sides=8)
    b.add_box("GearFrameRail", "steel", (3.35, 4.18, -2.85), (3.25, 0.22, 0.28), bevel_w=0.015)
    b.add_beam("GearWallTie", "oak", (2.65, 3.85, -2.85), (2.65, 3.85, -4.90), 0.09, sides=8)
    b.add_beam("GearWallTie", "oak", (4.05, 3.85, -2.85), (4.05, 3.85, -4.90), 0.09, sides=8)
    b.add_beam("GearAxleMain", "steel", (2.65, 2.75, -2.55), (2.65, 2.75, -3.30), 0.11, sides=10)
    b.add_beam("GearAxlePinion", "steel", (4.05, 3.45, -2.55), (4.05, 3.45, -3.30), 0.08, sides=10)
    b.add_gear_pivot("AnimGear_Main", (2.65, 2.75, -2.85), 1.10, 0.22, 24, "brass", axis="z")
    b.add_gear_pivot("AnimGear_Pinion", (4.05, 3.45, -2.85), 0.68, 0.20, 16, "copper", axis="z")

    # Overhead Brass Gantry Crane
    for cx in (-2.9, 2.9):
        b.add_beam("CraneColumn", "dark_steel", (cx, 0.54, 3.1), (cx, 5.75, 3.1), 0.14, sides=10)
    b.add_box("CraneBeam", "steel", (0.0, 5.78, 3.1), (7.6, 0.30, 0.34), bevel_w=0.02)
    b.add_box("CraneTrolley", "brass", (0.0, 5.55, 3.1), (0.68, 0.24, 0.48), bevel_w=0.02)
    b.add_beam("CraneCable", "steel", (0.0, 5.45, 3.1), (0.0, 2.95, 3.1), 0.045, sides=8)
    b.add_cylinder("CraneWeight", "copper", (0.0, 2.65, 3.1), 0.42, 0.36, 0.62, sides=14)

    # Copper Boiler & Tall Smokestack
    b.add_cylinder("BoilerTank", "dark_steel", (4.15, 2.05, 0.85), 0.92, 0.92, 2.7, sides=20)
    b.add_cylinder("BoilerDome", "brass", (4.15, 3.48, 0.85), 0.95, 0.55, 0.42, sides=20)
    b.add_torus("BoilerBand", "copper", (4.15, 2.25, 0.85), 0.94, 0.05, major_seg=20, minor_seg=8)
    b.add_cylinder("SmokeStack", "copper", (4.15, 6.25, 0.85), 0.34, 0.30, 5.4, sides=14)
    b.add_cylinder("SmokeStackRim", "dark_steel", (4.15, 8.95, 0.85), 0.44, 0.44, 0.26, sides=14)

    # Animated Maker Guild Sigil above entrance arch (open brass ring + slender spokes so interior reads clearly)
    sigil = bpy.data.objects.new("AnimSigil_Wheel", None)
    sigil.parent = b.root
    sigil.location = P(0.0, 5.95, 5.92)
    b.scene.collection.objects.link(sigil)
    b.node_count += 1
    b.add_torus("AnimSigil_Ring", "brass", (0.0, 0.0, 0.0), 0.92, 0.085, major_seg=24, minor_seg=8, rot_euler_godot=(math.pi * 0.5, 0.0, 0.0), parent=sigil, local=True)
    for i in range(8):
        ang = i * math.tau / 8.0
        sx, sy = math.cos(ang) * 0.45, math.sin(ang) * 0.45
        b.add_box("AnimSigil_Spoke", "copper", (sx, sy, 0.0), (0.86, 0.05, 0.05), rot_euler_godot=(0.0, 0.0, ang), parent=sigil, local=True)
    b.add_sphere("AnimSigil_Core", "turquoise_gem", (0.0, 0.0, 0.0), 0.22, subdiv=1, parent=sigil, local=True)

    stem = "founders_workshop_explorer" if low else "founders_workshop_creator"
    return b.finalize_and_export(stem, blend_name=None if low else "founders_workshop", master_blend="founders_workshop")


# ---------------------------------------------------------------------------
# 2. ASTRAL OBSERVATORY (Hero Rotunda + Orrery)
# ---------------------------------------------------------------------------
def build_astral_observatory(low: bool = False) -> dict:
    b = BlenderBuilder("AstralObservatory", low=low)

    # Stepped Rotunda Plinth (matches ObservatoryWalkableFloor: 11.1 x 0.7 x 11.1 at y=0.65 -> top 1.0)
    b.add_cylinder("OuterPlinth", "limestone_dark", (0, 0.35, 0), 6.8, 6.6, 0.70, sides=24)
    b.add_cylinder("InnerPlinth", "limestone", (0, 0.82, 0), 5.9, 5.85, 0.36, sides=24)
    b.add_cylinder("DeckInlay", "limestone_light", (0, 1.01, 0), 3.6, 3.6, 0.05, sides=24)
    # Front ceremonial stair
    b.add_box("ObsStair1", "limestone_dark", (0, 0.22, 6.75), (3.8, 0.44, 1.3), bevel_w=0.03)
    b.add_box("ObsStair2", "limestone_light", (0, 0.56, 6.10), (3.4, 0.34, 0.95), bevel_w=0.025)

    # 8 Columns offset by half-step (22.5 deg) so the front stair opens cleanly between framing columns
    cols = 8
    for i in range(cols):
        th = (i + 0.5) * math.tau / cols
        cx, cz = 5.45 * math.cos(th), 5.45 * math.sin(th)
        b.add_cylinder("ColBase", "limestone_dark", (cx, 1.18, cz), 0.54, 0.46, 0.36, sides=14)
        b.add_cylinder("ColShaft", "limestone_light", (cx, 3.55, cz), 0.38, 0.34, 4.45, sides=14)
        b.add_cylinder("ColCap", "brass", (cx, 5.92, cz), 0.38, 0.56, 0.36, sides=14)

    # Rotunda Entablature & Upper Observation Deck
    b.add_torus("RotundaCornice", "limestone", (0, 6.22, 0), 5.48, 0.36, major_seg=28, minor_seg=10)
    b.add_torus("RotundaBrassTrim", "brass", (0, 6.52, 0), 5.55, 0.14, major_seg=28, minor_seg=8)
    b.add_cylinder("ObsDeck", "limestone", (0, 6.55, 0), 3.65, 3.65, 0.34, sides=24)
    b.add_cylinder("CentralPedestal", "dark_steel", (0, 4.25, 0), 0.55, 0.38, 6.7, sides=14)
    # Brass & iron gimbal cradle connecting CentralPedestal (top y=7.6) up to Orrery pivot (y=10.65)
    b.add_cylinder("OrreryCollar", "brass", (0, 7.65, 0), 0.58, 0.44, 0.42, sides=14)
    b.add_cylinder("OrreryNeck", "dark_steel", (0, 8.85, 0), 0.22, 0.16, 2.2, sides=12)
    for side in (-1, 1):
        b.add_beam("OrreryCradleArm", "brass", (side * 0.28, 7.80, 0.0), (side * 2.15, 9.10, 0.0), 0.09, sides=8)
        b.add_beam("OrreryCradleUpper", "brass", (side * 2.15, 9.10, 0.0), (side * 4.45, 10.65, 0.0), 0.08, sides=8)

    # Parapet balusters
    posts = 6 if low else 12
    for i in range(posts):
        th = i * math.tau / posts
        px, pz = 3.35 * math.cos(th), 3.35 * math.sin(th)
        b.add_box("ParapetPost", "limestone_light", (px, 7.12, pz), (0.36, 0.85, 0.36), rot_euler_godot=(0.0, th, 0.0), bevel_w=0.02)
    b.add_torus("ParapetRail", "copper", (0, 7.55, 0), 3.35, 0.08, major_seg=24, minor_seg=8)

    # Animated Celestial Orrery Rings (tilted & multi-axis)
    outer_piv = bpy.data.objects.new("AnimOrrery_Outer", None)
    outer_piv.parent = b.root
    outer_piv.location = P(0.0, 10.65, 0.0)
    b.scene.collection.objects.link(outer_piv)
    b.node_count += 1
    b.add_torus("OrreryOuter", "brass", (0, 0, 0), 4.55, 0.16, major_seg=32, minor_seg=10, rot_euler_godot=(0.25, 0.0, 0.35), parent=outer_piv, local=True)
    b.add_sphere("OrreryPlanetA", "turquoise_gem", (4.55, 0.0, 0.0), 0.34, subdiv=1, parent=outer_piv, local=True)

    inner_piv = bpy.data.objects.new("AnimOrrery_Inner", None)
    inner_piv.parent = b.root
    inner_piv.location = P(0.0, 10.65, 0.0)
    b.scene.collection.objects.link(inner_piv)
    b.node_count += 1
    b.add_torus("OrreryInner", "copper", (0, 0, 0), 3.25, 0.13, major_seg=28, minor_seg=8, rot_euler_godot=(1.15, 0.4, 0.0), parent=inner_piv, local=True)
    b.add_torus("OrreryMeridian", "copper_patina", (0, 0, 0), 2.15, 0.10, major_seg=24, minor_seg=8, rot_euler_godot=(0.0, 0.0, 0.0), parent=inner_piv, local=True)
    # Brass Telescope Barrel mounted on inner ring
    b.add_cylinder("OrreryScope", "brass", (0.0, 0.45, 0.0), 0.24, 0.18, 4.4, sides=12, rot_euler_godot=(0.95, 0.0, 0.0), parent=inner_piv, local=True)

    # Violet Wonder Mineral Core + Golden Solar Jewel
    b.add_sphere("OrreryCrystalCore", "violet_crystal", (0, 10.65, 0), 0.88, subdiv=2)
    b.add_sphere("OrrerySunCore", "amber_glow", (0, 10.65, 0), 0.36, subdiv=1)

    stem = "astral_observatory_explorer" if low else "astral_observatory_creator"
    return b.finalize_and_export(stem, blend_name=None if low else "astral_observatory", master_blend="astral_observatory")


# ---------------------------------------------------------------------------
# 3. RIBBON BRIDGE (Scenic Gorge Suspension Landmark)
# ---------------------------------------------------------------------------
def build_ribbon_bridge(low: bool = False) -> dict:
    """Span along local X: [-13.5, +13.5], deck top at y=0.0, width z in [-2.4, +2.4]."""
    b = BlenderBuilder("RibbonBridge", low=low)

    # Stone Abutments at both ends (x = -12.5 and +12.5)
    for side in (-1, 1):
        b.add_box("Abutment", "limestone_dark", (side * 12.2, -1.75, 0.0), (3.4, 3.5, 5.4), bevel_w=0.04)
        b.add_box("AbutmentCap", "limestone_light", (side * 12.2, 0.08, 0.0), (3.7, 0.24, 5.7), bevel_w=0.03)
        # Anchor cable blocks
        for sz in (-2.1, 2.1):
            b.add_box("CableAnchor", "limestone", (side * 13.1, 0.75, sz), (1.3, 1.3, 0.95), bevel_w=0.03)

    # Twin Monumental Limestone Suspension Towers at x = -8.6 and +8.6 (4.2m wide clear portal!)
    for side in (-1, 1):
        tx = side * 8.6
        for sz in (-2.25, 2.25):
            b.add_box("TowerPierLower", "limestone_dark", (tx, -1.8, sz), (1.65, 4.2, 1.15), bevel_w=0.03)
            b.add_box("TowerPierUpper", "limestone", (tx, 4.6, sz), (1.35, 8.8, 0.98), bevel_w=0.03)
            b.add_box("TowerCap", "copper_patina", (tx, 9.35, sz), (1.65, 0.65, 1.28), bevel_w=0.03)
            b.add_cylinder("TowerFinial", "brass", (tx, 10.1, sz), 0.22, 0.04, 0.95, sides=10)
            # Warm bridge lantern on inner face
            b.add_cylinder("BridgeLantern", "amber_glow", (tx - side * 0.72, 3.4, sz), 0.16, 0.14, 0.34, sides=8)
        # Overhead Stone Cross-Arch & Brass Tie Beam at y=5.4..6.4
        b.add_box("TowerLintel", "limestone_light", (tx, 5.7, 0.0), (1.20, 0.95, 5.3), bevel_w=0.03)
        b.add_box("TowerUpperTie", "limestone", (tx, 8.2, 0.0), (1.05, 0.65, 5.1), bevel_w=0.025)
        b.add_beam("TowerCopperBrace", "copper", (tx, 6.8, -2.0), (tx, 8.0, 0.0), 0.09, sides=8)
        b.add_beam("TowerCopperBrace", "copper", (tx, 6.8, 2.0), (tx, 8.0, 0.0), 0.09, sides=8)

    # Sweeping Wrought-Copper Main Suspension Cables (catenary curves)
    segs = 10 if low else 18
    for sz in (-2.25, 2.25):
        # Main center span between towers (-8.6 .. +8.6)
        prev = None
        for i in range(segs + 1):
            t = i / segs
            cx = -8.6 + t * 17.2
            # Parabolic sag from y=8.9 at towers to y=2.6 at midspan
            u = (t - 0.5) * 2.0
            cy = 2.6 + 6.3 * (u * u)
            if prev is not None:
                b.add_beam("MainCable", "copper", prev, (cx, cy, sz), 0.085, sides=8)
            prev = (cx, cy, sz)
            # Vertical copper suspender hangers (omit a couple over the damaged gap at x in [-3.5, 0.5])
            if 0 < i < segs and (cx > 0.8 or cx < -3.8):
                b.add_beam("SuspenderRod", "brass", (cx, cy, sz), (cx, 0.15, sz), 0.035, sides=6)
        # Backstay anchor cables from towers to abutments
        b.add_beam("BackstayCable", "copper", (-8.6, 8.9, sz), (-13.1, 1.1, sz), 0.08, sides=8)
        b.add_beam("BackstayCable", "copper", (8.6, 8.9, sz), (13.1, 1.1, sz), 0.08, sides=8)

    # Main Steel/Copper Under-Deck Girders (continuous structural side stringers)
    for sz in (-2.05, 2.05):
        b.add_box("DeckStringer", "dark_steel", (0.0, -0.25, sz), (23.6, 0.34, 0.24), bevel_w=0.015)

    # Bridge Deck Planks:
    # Near approach & center-right intact: x in [+0.8, +11.6]
    # Far approach intact: x in [-11.6, -4.2]
    # Intentional damaged gap at x in [-4.0, +0.6] with a safe emergency timber catwalk along z in [+0.8, +2.0]
    plank_xs = [x * 0.65 for x in range(-17, 18)]
    for px in plank_xs:
        in_gap = -3.9 <= px <= 0.6
        if not in_gap:
            b.add_box("DeckPlank", "oak", (px, -0.05, 0.0), (0.56, 0.14, 4.1), bevel_w=0.01)
        else:
            # Emergency repair timber plankway on one lane (+z side) + tilted broken stub on -z
            b.add_box("EmergencyPlank", "safety_amber" if int(round(px * 2)) % 3 == 0 else "timber", (px, -0.04, 1.15), (0.56, 0.14, 1.85), bevel_w=0.01)

    # Side Copper & Timber Guardrails (leave warning post at gap edge)
    for sz in (-2.05, 2.05):
        for px in (-10.5, -7.0, -4.2, 0.9, 3.8, 7.0, 10.5):
            b.add_box("RailPost", "timber", (px, 0.55, sz), (0.16, 1.1, 0.16), bevel_w=0.01)
        b.add_beam("HandRailRight", "copper", (0.9, 1.02, sz), (11.2, 1.02, sz), 0.055, sides=8)
        b.add_beam("HandRailLeft", "copper", (-11.2, 1.02, sz), (-4.2, 1.02, sz), 0.055, sides=8)
    # Emergency rail along catwalk
    b.add_beam("CatwalkRail", "safety_amber", (-4.2, 0.95, 2.05), (0.9, 0.95, 2.05), 0.05, sides=6)

    stem = "ribbon_bridge_explorer" if low else "ribbon_bridge_creator"
    return b.finalize_and_export(stem, blend_name=None if low else "ribbon_bridge", master_blend="ribbon_bridge")


# ---------------------------------------------------------------------------
# 4. RIVERSIDE WATERWHEEL MILL
# ---------------------------------------------------------------------------
def build_waterwheel_mill(low: bool = False) -> dict:
    b = BlenderBuilder("WaterwheelMill", low=low)

    # Deep stone foundation plunging cleanly into riverbank slope + millhouse walls
    b.add_box("MillFoundation", "limestone_dark", (0, -0.35, 0), (6.6, 2.9, 5.8), bevel_w=0.03)
    b.add_box("MillWalls", "limestone", (0, 2.8, 0), (5.8, 3.6, 5.0), bevel_w=0.03)
    # Timber framing & doorway
    b.add_box("MillDoor", "oak", (0.0, 2.2, 2.52), (1.4, 2.2, 0.18), bevel_w=0.02)
    b.add_cylinder("MillLantern", "amber_glow", (1.05, 3.1, 2.68), 0.14, 0.12, 0.28, sides=8)

    # Pitched Copper Roof
    for side in (-1, 1):
        b.add_box(
            "MillRoof",
            "copper_patina",
            (side * 1.65, 5.35, 0.0),
            (3.75, 0.14, 5.7),
            rot_euler_godot=(0.0, 0.0, -side * 0.44),
            bevel_w=0.02,
        )
    b.add_box("MillRidge", "copper", (0, 6.18, 0), (0.30, 0.22, 5.8), bevel_w=0.02)

    # Stone Sluice Flume feeding wheel on -X side, supported by timber trestle bents
    b.add_box("SluiceTrough", "limestone_dark", (-4.2, 4.1, -0.4), (2.4, 0.5, 1.3), bevel_w=0.02)
    b.add_box("SluiceBed", "copper_patina", (-4.2, 4.38, -0.4), (2.2, 0.08, 0.95))
    for tx in (-5.1, -3.5):
        for tz in (-0.95, 0.15):
            b.add_beam("SluicePost", "oak", (tx, -0.4, tz), (tx, 3.9, tz), 0.10, sides=8)
        b.add_beam("SluiceCrossBrace", "timber", (tx, 2.1, -0.95), (tx, 3.6, 0.15), 0.07, sides=6)

    # Animated Overshot Waterwheel (radius 2.2m, axle along X at x = -3.8, y = 2.35, z = 0)
    wheel = bpy.data.objects.new("AnimWaterwheel", None)
    wheel.parent = b.root
    wheel.location = P(-3.8, 2.35, 0.0)
    b.scene.collection.objects.link(wheel)
    b.node_count += 1

    for rx in (-0.52, 0.52):
        b.add_torus("WheelRim", "oak", (rx, 0, 0), 2.15, 0.12, major_seg=24, minor_seg=8, rot_euler_godot=(0.0, math.pi * 0.5, 0.0), parent=wheel, local=True)
        b.add_torus("WheelCopperBand", "copper", (rx, 0, 0), 2.26, 0.04, major_seg=24, minor_seg=6, rot_euler_godot=(0.0, math.pi * 0.5, 0.0), parent=wheel, local=True)
        b.add_cylinder("WheelHubFlange", "dark_steel", (rx, 0, 0), 0.42, 0.42, 0.14, sides=12, rot_euler_godot=(0.0, 0.0, math.pi * 0.5), parent=wheel, local=True)
    b.add_cylinder("WheelAxle", "brass", (0.2, 0, 0), 0.22, 0.22, 2.8, sides=12, rot_euler_godot=(0.0, 0.0, math.pi * 0.5), parent=wheel, local=True)

    paddles = 14 if low else 16
    for i in range(paddles):
        ang = i * math.tau / paddles
        py = math.sin(ang) * 2.05
        pz = math.cos(ang) * 2.05
        b.add_box("WheelPaddle", "timber", (0.0, py, pz), (1.15, 0.10, 0.42), rot_euler_godot=(ang, 0.0, 0.0), parent=wheel, local=True)
        b.add_box("WheelSpoke", "oak", (0.0, py * 0.5, pz * 0.5), (0.14, 2.1, 0.12), rot_euler_godot=(ang + math.pi * 0.5, 0.0, 0.0), parent=wheel, local=True)

    stem = "waterwheel_mill_explorer" if low else "waterwheel_mill_creator"
    return b.finalize_and_export(stem, blend_name=None if low else "waterwheel_mill", master_blend="waterwheel_mill")


# ---------------------------------------------------------------------------
# 5. COPPERGLASS FOUNDRY (Industrial Landmark)
# ---------------------------------------------------------------------------
def build_copperglass_foundry(low: bool = False) -> dict:
    b = BlenderBuilder("CopperglassFoundry", low=low)

    # Terraced Stone & Iron Base
    b.add_box("FoundryPlinth", "limestone_dark", (0, 0.45, 0), (14.2, 0.90, 11.4), bevel_w=0.04)
    # 3 Arched Industrial Furnace Bays with forged iron grates
    for ix in (-4.0, 0.0, 4.0):
        b.add_box("FurnaceBay", "dark_steel", (ix, 3.2, -0.5), (3.4, 4.8, 7.6), bevel_w=0.03)
        b.add_box("FurnaceTrim", "copper", (ix, 5.75, -0.5), (3.65, 0.35, 7.85), bevel_w=0.025)
        b.add_box("FurnaceGlow", "amber_glow", (ix, 1.85, 3.30), (1.6, 1.35, 0.12))
        b.add_box("FurnaceHood", "copper", (ix, 2.68, 3.45), (2.1, 0.28, 0.42), bevel_w=0.02)
        for gx in (-0.52, -0.17, 0.17, 0.52):
            b.add_box("FurnaceGrateBar", "dark_steel", (ix + gx, 1.85, 3.40), (0.10, 1.45, 0.12))
        # Tall twin copper smokestacks
        b.add_cylinder("FoundryStack", "copper", (ix, 7.6, -1.6), 0.55, 0.45, 4.2, sides=14)
        b.add_cylinder("FoundryStackCap", "dark_steel", (ix, 9.75, -1.6), 0.68, 0.68, 0.32, sides=14)

    # Copper Pressure Vats on East Flank
    for vz in (-1.5, 1.8):
        b.add_cylinder("PressureVat", "copper_patina", (6.2, 2.4, vz), 1.05, 1.05, 3.2, sides=16)
        b.add_sphere("VatDome", "brass", (6.2, 4.05, vz), 1.02, subdiv=1)

    # Monumental Animated Flywheel mounted on heavy A-frame bearing stand + drive shaft into furnace bay
    b.add_box("FlywheelPlinthExt", "limestone_dark", (-6.0, 0.45, 3.8), (2.2, 0.90, 2.2), bevel_w=0.03)
    b.add_beam("FlywheelStandLegL", "dark_steel", (-6.5, 0.90, 4.55), (-5.8, 3.3, 4.30), 0.14, sides=8)
    b.add_beam("FlywheelStandLegR", "dark_steel", (-5.1, 0.90, 4.55), (-5.8, 3.3, 4.30), 0.14, sides=8)
    b.add_box("FlywheelBearingCap", "brass", (-5.8, 3.3, 4.30), (0.62, 0.46, 0.44), bevel_w=0.02)
    b.add_beam("FlywheelDriveShaft", "steel", (-5.8, 3.3, 4.45), (-5.8, 3.3, 1.40), 0.16, sides=12)
    b.add_box("FlywheelWallHousing", "copper", (-5.75, 3.3, 1.40), (0.55, 0.88, 0.88), bevel_w=0.02)
    b.add_gear_pivot("AnimFlywheel", (-5.8, 3.3, 3.8), 2.4, 0.36, 24, "brass", axis="z")

    stem = "copperglass_foundry_explorer" if low else "copperglass_foundry_creator"
    return b.finalize_and_export(stem, blend_name=None if low else "copperglass_foundry", master_blend="copperglass_foundry")


def main() -> None:
    primary_assets = []
    hero_props = []

    for low in (False, True):
        primary_assets.append(build_founders_workshop(low=low))
        primary_assets.append(build_astral_observatory(low=low))
        hero_props.append(build_ribbon_bridge(low=low))
        hero_props.append(build_waterwheel_mill(low=low))
        hero_props.append(build_copperglass_foundry(low=low))

    primary_manifest = {
        "generator": "art_pipeline/generate_blender_assets.py (Blender 5.3.0)",
        "runtime_dependencies": [],
        "asset_license": "original WonderForge MIT design meshes",
        "assets": primary_assets,
    }
    (MODELS_DIR / "asset_manifest.json").write_text(json.dumps(primary_manifest, indent=2) + "\n")

    hero_manifest = {
        "generator": "art_pipeline/generate_blender_assets.py (Blender 5.3.0)",
        "runtime_dependencies": [],
        "asset_license": "original WonderForge MIT design meshes",
        "assets": hero_props,
    }
    (MODELS_DIR / "hero_props_manifest.json").write_text(json.dumps(hero_manifest, indent=2) + "\n")

    print("=== PRIMARY MANIFEST ===")
    print(json.dumps(primary_manifest, indent=2))
    print("=== HERO PROPS MANIFEST ===")
    print(json.dumps(hero_manifest, indent=2))


if __name__ == "__main__":
    main()
