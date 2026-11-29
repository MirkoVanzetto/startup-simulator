#!/usr/bin/env python3
"""
tools/generate_character_textures.py

Generates ultra-lightweight (~15 KB total) shared character detail textures:
  - assets/textures/characters/char_face_detail.png (256x256):
      Neutral white canvas with subtle warm cheek blush, upper eyelid fold,
      under-brow softness, nose warmth/nostril shading, and smile dimples.
      Multiplies cleanly with any skin albedo_color in StandardMaterial3D.
  - assets/textures/characters/char_iris_detail.png (128x128):
      Expressive cartoon iris with outer limbal ring, radial iris fibers,
      crisp central pupil, and white catchlight glint.
  - Also upgrades Mario's eye overlay (assets/characters/mario compresso_edited_2.png
      + embedded image #2 inside mario compresso_edited.glb) from black void squares
      to warm expressive cartoon eyes.
"""

import io
import math
import os
import numpy as np
from PIL import Image
import pygltflib

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT_DIR = os.path.join(REPO_ROOT, "assets", "textures", "characters")


def generate_face_detail(out_path: str) -> None:
    sz = 256
    yy, xx = np.mgrid[0:sz, 0:sz].astype(np.float64)
    u = xx / float(sz - 1)
    v = yy / float(sz - 1)

    # Start pure white (neutral multiplier for arms/neck/forehead)
    r = np.ones((sz, sz), dtype=np.float64)
    g = np.ones((sz, sz), dtype=np.float64)
    b = np.ones((sz, sz), dtype=np.float64)

    def add_gauss(cx: float, cy: float, sx: float, sy: float, dr: float, dg: float, db: float) -> None:
        nonlocal r, g, b
        d2 = ((u - cx) / sx) ** 2 + ((v - cy) / sy) ** 2
        w = np.exp(-0.5 * d2)
        r += w * dr
        g += w * dg
        b += w * db

    # 1. Warm rosy cheek blush (left & right cheekbones)
    for sign in (-1.0, 1.0):
        add_gauss(0.5 + sign * 0.175, 0.56, 0.088, 0.068, 0.02, -0.095, -0.115)
        add_gauss(0.5 + sign * 0.155, 0.54, 0.052, 0.040, 0.01, -0.045, -0.055)

    # 2. Soft upper eyelid crease & gentle eye socket warmth
    for sign in (-1.0, 1.0):
        # Upper eyelid crease arc right above eye
        ex = 0.5 + sign * 0.132
        ey = 0.365
        add_gauss(ex, ey - 0.036, 0.055, 0.014, -0.11, -0.15, -0.17)
        # Soft under-brow warmth
        add_gauss(ex, ey - 0.055, 0.068, 0.022, -0.04, -0.07, -0.08)
        # Subtle lower-eye warmth (no harsh bags)
        add_gauss(ex, ey + 0.044, 0.052, 0.018, -0.02, -0.05, -0.06)

    # 3. Nose bridge highlight + warm tip + subtle nostril wing shadow
    add_gauss(0.5, 0.46, 0.024, 0.075, 0.02, 0.01, 0.0)
    add_gauss(0.5, 0.545, 0.036, 0.026, 0.01, -0.045, -0.055)
    for sign in (-1.0, 1.0):
        add_gauss(0.5 + sign * 0.040, 0.565, 0.020, 0.014, -0.09, -0.13, -0.14)

    # 4. Subtle philtrum, smile corner dimples, and under-lip chin shadow
    add_gauss(0.5, 0.625, 0.016, 0.022, -0.05, -0.07, -0.08)
    for sign in (-1.0, 1.0):
        add_gauss(0.5 + sign * 0.075, 0.675, 0.024, 0.022, -0.06, -0.09, -0.10)
    add_gauss(0.5, 0.745, 0.045, 0.018, -0.07, -0.09, -0.10)

    # 5. Subtle chin warmth
    add_gauss(0.5, 0.805, 0.055, 0.035, 0.01, -0.025, -0.035)

    rgb = np.stack([
        np.clip(r * 255.0, 0, 255),
        np.clip(g * 255.0, 0, 255),
        np.clip(b * 255.0, 0, 255),
    ], axis=-1).astype(np.uint8)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    Image.fromarray(rgb, mode="RGB").save(out_path, optimize=True)
    print(f"Saved {out_path} ({os.path.getsize(out_path) / 1024.0:.1f} KB)")


def generate_iris_detail(out_path: str) -> None:
    sz = 128
    yy, xx = np.mgrid[0:sz, 0:sz].astype(np.float64)
    nx = (xx - (sz - 1) * 0.5) / ((sz - 1) * 0.5)
    ny = (yy - (sz - 1) * 0.5) / ((sz - 1) * 0.5)
    rr = np.hypot(nx, ny)
    ang = np.arctan2(ny, nx)

    # Radial iris fiber modulation (smooth harmonic streaks)
    fibers = (
        0.55 * np.sin(ang * 18.0 + 0.4)
        + 0.30 * np.cos(ang * 31.0 - 1.1)
        + 0.15 * np.sin(ang * 47.0 + rr * 8.0)
    )
    # Bright inner iris ring fading toward dark outer limbal border
    iris_val = 1.0 - 0.38 * np.clip((rr - 0.35) / 0.58, 0.0, 1.0) ** 1.35
    iris_val += fibers * 0.10 * np.clip(1.0 - np.abs(rr - 0.58) / 0.30, 0.0, 1.0)
    # Dark outer limbal ring
    limbal = 1.0 - 0.72 * np.clip((rr - 0.78) / 0.18, 0.0, 1.0)
    iris_val *= limbal

    # Crisp central dark pupil (r < 0.38)
    pupil_mask = np.clip((0.40 - rr) / 0.045, 0.0, 1.0)
    r = iris_val * (1.0 - pupil_mask) + 0.05 * pupil_mask
    g = iris_val * (1.0 - pupil_mask) + 0.05 * pupil_mask
    b = iris_val * (1.0 - pupil_mask) + 0.07 * pupil_mask

    # Crisp primary & secondary cartoon specular catchlights (in upper-right quadrant)
    d_glint1 = np.hypot(nx - 0.23, ny + 0.23)
    w_glint1 = np.clip((0.19 - d_glint1) / 0.040, 0.0, 1.0)
    d_glint2 = np.hypot(nx + 0.22, ny - 0.22)
    w_glint2 = 0.70 * np.clip((0.10 - d_glint2) / 0.032, 0.0, 1.0)
    w_tot = np.clip(w_glint1 + w_glint2, 0.0, 1.0)

    r = r * (1.0 - w_tot) + 1.0 * w_tot
    g = g * (1.0 - w_tot) + 1.0 * w_tot
    b = b * (1.0 - w_tot) + 1.0 * w_tot

    rgb = np.stack([
        np.clip(r * 255.0, 0, 255),
        np.clip(g * 255.0, 0, 255),
        np.clip(b * 255.0, 0, 255),
    ], axis=-1).astype(np.uint8)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    Image.fromarray(rgb, mode="RGB").save(out_path, optimize=True)
    print(f"Saved {out_path} ({os.path.getsize(out_path) / 1024.0:.1f} KB)")


def upgrade_mario_eyes() -> None:
    tex_path = os.path.join(REPO_ROOT, "assets", "characters", "mario compresso_edited_2.png")
    glb_path = os.path.join(REPO_ROOT, "assets", "characters", "mario compresso_edited.glb")
    if not os.path.exists(glb_path):
        return

    w, h = 1024, 512
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float64)
    rgba = np.zeros((h, w, 4), dtype=np.float64)

    for cx_norm in (239.0 / 512.0, 272.5 / 512.0):
        cx = cx_norm * w
        cy = (113.5 / 256.0) * h
        rx = 11.2
        ry = 11.2
        dx = (xx - cx) / rx
        dy = (yy - cy) / ry
        rr = np.hypot(dx, dy)

        eye_mask = np.clip((1.0 - rr) / 0.14, 0.0, 1.0)
        # Warm relaxed upper eyelid hood (dy < 0 is LOWER side because Mario UV flips Y; dy > 0 is TOP lid!)
        upper_shade = np.clip((dy + 0.18) / 0.55, 0.0, 1.0) * 0.28
        er = np.full((h, w), 0.94) - upper_shade
        eg = np.full((h, w), 0.93) - upper_shade
        eb = np.full((h, w), 0.90) - upper_shade * 0.85

        # Rich larger chestnut-brown iris (r < 0.78) so Mario has warm expression
        iris_m = np.clip((0.79 - rr) / 0.08, 0.0, 1.0)
        er = er * (1.0 - iris_m) + 0.34 * iris_m
        eg = eg * (1.0 - iris_m) + 0.20 * iris_m
        eb = eb * (1.0 - iris_m) + 0.11 * iris_m

        pupil_m = np.clip((0.42 - rr) / 0.07, 0.0, 1.0)
        er = er * (1.0 - pupil_m) + 0.07 * pupil_m
        eg = eg * (1.0 - pupil_m) + 0.06 * pupil_m
        eb = eb * (1.0 - pupil_m) + 0.08 * pupil_m

        # Dark relaxed upper eyelid hood & lash rim along upper arc (dy > 0.35 in flipped UV space)
        lash_m = np.clip((dy - 0.32) / 0.22, 0.0, 1.0) * eye_mask
        er = er * (1.0 - lash_m) + 0.16 * lash_m
        eg = eg * (1.0 - lash_m) + 0.11 * lash_m
        eb = eb * (1.0 - lash_m) + 0.09 * lash_m
        alpha_m = eye_mask

        glint_d = np.hypot(dx - 0.26, dy - 0.14)
        glint_m = np.clip((0.20 - glint_d) / 0.05, 0.0, 1.0)
        er = er * (1.0 - glint_m) + 1.0 * glint_m
        eg = eg * (1.0 - glint_m) + 1.0 * glint_m
        eb = eb * (1.0 - glint_m) + 1.0 * glint_m

        rgba[:, :, 0] = rgba[:, :, 0] * (1.0 - alpha_m) + er * 255.0 * alpha_m
        rgba[:, :, 1] = rgba[:, :, 1] * (1.0 - alpha_m) + eg * 255.0 * alpha_m
        rgba[:, :, 2] = rgba[:, :, 2] * (1.0 - alpha_m) + eb * 255.0 * alpha_m
        rgba[:, :, 3] = np.maximum(rgba[:, :, 3], alpha_m * 255.0)

    out_img = Image.fromarray(np.clip(rgba, 0, 255).astype(np.uint8), mode="RGBA")
    out_img.save(tex_path, optimize=True)
    buf = io.BytesIO()
    out_img.save(buf, format="PNG", optimize=True)
    new_png_bytes = buf.getvalue()
    print(f"Saved {tex_path} ({len(new_png_bytes) / 1024.0:.1f} KB)")

    # Replace image #2 inside mario compresso_edited.glb cleanly
    gltf = pygltflib.GLTF2().load(glb_path)
    old_blob = bytearray(gltf.binary_blob())
    new_blob = bytearray()
    for bvi, bv in enumerate(gltf.bufferViews):
        off = bv.byteOffset or 0
        ln = bv.byteLength
        chunk = new_png_bytes if bvi == gltf.images[2].bufferView else bytes(old_blob[off : off + ln])
        pad = (4 - (len(new_blob) % 4)) % 4
        if pad:
            new_blob.extend(b"\x00" * pad)
        bv.byteOffset = len(new_blob)
        bv.byteLength = len(chunk)
        new_blob.extend(chunk)
    pad = (4 - (len(new_blob) % 4)) % 4
    if pad:
        new_blob.extend(b"\x00" * pad)
    gltf.buffers[0].byteLength = len(new_blob)
    gltf.set_binary_blob(bytes(new_blob))
    gltf.save_binary(glb_path)
    print(f"Updated embedded eye texture in {glb_path}")


def main() -> None:
    generate_face_detail(os.path.join(OUT_DIR, "char_face_detail.png"))
    generate_iris_detail(os.path.join(OUT_DIR, "char_iris_detail.png"))
    upgrade_mario_eyes()


if __name__ == "__main__":
    main()
