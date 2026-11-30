#!/usr/bin/env python3
"""
tools/build_makehuman_characters.py

Generates lightweight (~5.5k-7.5k triangles), skeletal-rigged CC0 MakeHuman .glb
character archetypes for Startup Simulator (Torino v1.5):
  - Uses MakeHuman base mesh, female_young / male_young / male_old targets,
    helper-tights, helper-skirt, lowpoly eyes, and game_engine vertex weights.
  - Simplifies head/neck and each exposed forearm/hand independently via QEM with
    smooth anatomical importance weights so sculpted 5-finger hands, noses, chins
    and necks remain sharp while vertex counts stay lightweight for 60 FPS.
  - Computes every garment, collar, lapel, apron, skirt, hair cap and hat
    proportionally from morphed joint and surface queries so male and female
    archetypes fit cleanly with zero clipping or protruding polygons.
  - Exports GLTF 2.0 binary (.glb) with a 21-bone game rig, inverse bind matrices,
    and baked Idle, Sit_Chair_Idle, Interact & Cheer skeletal animations.
"""

from __future__ import annotations

import heapq
import json
import math
import os
from collections import defaultdict
from dataclasses import dataclass, field
from typing import Callable, Dict, List, Optional, Tuple

import numpy as np
import pygltflib

MH_ASSET_DIR = os.environ.get(
    "MH_ASSET_DIR",
    "/home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/"
    "b89bb094-b258-4fa1-9b02-087546b90da8/scratch/mh_assets",
)
OUT_DIR = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "..", "assets", "models", "characters")
)

STYLIZED_TARGETS = (
    "l-eye-scale-incr",
    "r-eye-scale-incr",
    "l-eye-height2-incr",
    "r-eye-height2-incr",
    "l-eye-bag-decr",
    "r-eye-bag-decr",
    "mouth-angles-up",
    "mouth-scale-horiz-incr",
    "l-cheek-volume-incr",
    "r-cheek-volume-incr",
    "head-round",
    "head-age-decr",
)

FINGER_CURL_SCALE: float = 1.25

FINGER_SEG_CHAINS: List[Tuple[str, List[Tuple[str, str, float]]]] = [
    ("l", [
        ("thumb_01_l", "joint-l-finger-1-1", 0.14),
        ("thumb_02_l", "joint-l-finger-1-2", 0.22),
        ("thumb_03_l", "joint-l-finger-1-3", 0.18),
        ("index_01_l", "joint-l-finger-2-1", 0.22),
        ("index_02_l", "joint-l-finger-2-2", 0.34),
        ("index_03_l", "joint-l-finger-2-3", 0.20),
        ("middle_01_l", "joint-l-finger-3-1", 0.25),
        ("middle_02_l", "joint-l-finger-3-2", 0.38),
        ("middle_03_l", "joint-l-finger-3-3", 0.22),
        ("ring_01_l", "joint-l-finger-4-1", 0.28),
        ("ring_02_l", "joint-l-finger-4-2", 0.42),
        ("ring_03_l", "joint-l-finger-4-3", 0.24),
        ("pinky_01_l", "joint-l-finger-5-1", 0.32),
        ("pinky_02_l", "joint-l-finger-5-2", 0.44),
        ("pinky_03_l", "joint-l-finger-5-3", 0.26),
    ]),
    ("r", [
        ("thumb_01_r", "joint-r-finger-1-1", 0.14),
        ("thumb_02_r", "joint-r-finger-1-2", 0.22),
        ("thumb_03_r", "joint-r-finger-1-3", 0.18),
        ("index_01_r", "joint-r-finger-2-1", 0.22),
        ("index_02_r", "joint-r-finger-2-2", 0.34),
        ("index_03_r", "joint-r-finger-2-3", 0.20),
        ("middle_01_r", "joint-r-finger-3-1", 0.25),
        ("middle_02_r", "joint-r-finger-3-2", 0.38),
        ("middle_03_r", "joint-r-finger-3-3", 0.22),
        ("ring_01_r", "joint-r-finger-4-1", 0.28),
        ("ring_02_r", "joint-r-finger-4-2", 0.42),
        ("ring_03_r", "joint-r-finger-4-3", 0.24),
        ("pinky_01_r", "joint-r-finger-5-1", 0.32),
        ("pinky_02_r", "joint-r-finger-5-2", 0.44),
        ("pinky_03_r", "joint-r-finger-5-3", 0.26),
    ]),
]

# 21-bone clean game skeleton collapsing MakeHuman's 53 game_engine bones (no 30 finger/toe micro-bones)
BONE_HIERARCHY: List[Tuple[str, Optional[str], str]] = [
    ("Root", None, "joint-ground"),
    ("pelvis", "Root", "joint-pelvis"),
    ("spine_01", "pelvis", "joint-spine-4"),
    ("spine_02", "spine_01", "joint-spine-3"),
    ("spine_03", "spine_02", "joint-spine-2"),
    ("neck_01", "spine_03", "joint-neck"),
    ("head", "neck_01", "joint-head"),
    ("clavicle_l", "spine_03", "joint-l-clavicle"),
    ("upperarm_l", "clavicle_l", "joint-l-shoulder"),
    ("lowerarm_l", "upperarm_l", "joint-l-elbow"),
    ("hand_l", "lowerarm_l", "joint-l-hand"),
    ("clavicle_r", "spine_03", "joint-r-clavicle"),
    ("upperarm_r", "clavicle_r", "joint-r-shoulder"),
    ("lowerarm_r", "upperarm_r", "joint-r-elbow"),
    ("hand_r", "lowerarm_r", "joint-r-hand"),
    ("thigh_l", "pelvis", "joint-l-upper-leg"),
    ("calf_l", "thigh_l", "joint-l-knee"),
    ("foot_l", "calf_l", "joint-l-ankle"),
    ("thigh_r", "pelvis", "joint-r-upper-leg"),
    ("calf_r", "thigh_r", "joint-r-knee"),
    ("foot_r", "calf_r", "joint-r-ankle"),
]

BONE_INDEX: Dict[str, int] = {name: i for i, (name, _, _) in enumerate(BONE_HIERARCHY)}

BONE_REMAP: Dict[str, str] = {name: name for name, _, _ in BONE_HIERARCHY}
for side in ("l", "r"):
    BONE_REMAP[f"ball_{side}"] = f"foot_{side}"
    for finger in ("thumb", "index", "middle", "ring", "pinky"):
        for seg in ("01", "02", "03"):
            BONE_REMAP[f"{finger}_{seg}_{side}"] = f"hand_{side}"


def quat_from_euler_xyz(rx: float, ry: float, rz: float) -> Tuple[float, float, float, float]:
    """Return quaternion (x, y, z, w) for Z*Y*X composition."""
    cx, sx = math.cos(rx * 0.5), math.sin(rx * 0.5)
    cy, sy = math.cos(ry * 0.5), math.sin(ry * 0.5)
    cz, sz = math.cos(rz * 0.5), math.sin(rz * 0.5)

    def mul(a, b):
        aw, ax, ay, az = a
        bw, bx, by, bz = b
        return (
            aw * bw - ax * bx - ay * by - az * bz,
            aw * bx + ax * bw + ay * bz - az * by,
            aw * by - ax * bz + ay * bw + az * bx,
            aw * bz + ax * by - ay * bx + az * bw,
        )

    w, x, y, z = mul((cz, 0.0, 0.0, sz), mul((cy, 0.0, sy, 0.0), (cx, sx, 0.0, 0.0)))
    return (x, y, z, w)


class MHBaseData:
    def __init__(self) -> None:
        verts: List[List[float]] = []
        faces_by_g: Dict[str, List[List[int]]] = defaultdict(list)
        cur_g = "default"
        with open(os.path.join(MH_ASSET_DIR, "mh_base.obj"), "r", encoding="utf-8") as f:
            for line in f:
                p = line.split()
                if not p:
                    continue
                if p[0] == "v":
                    verts.append([float(p[1]), float(p[2]), float(p[3])])
                elif p[0] in ("g", "o"):
                    cur_g = p[1] if len(p) > 1 else "default"
                elif p[0] == "f":
                    faces_by_g[cur_g].append([int(tok.split("/")[0]) - 1 for tok in p[1:]])

        self.base_verts = np.array(verts, dtype=np.float64)
        self.faces_by_g = dict(faces_by_g)

        self.targets: Dict[str, np.ndarray] = {}
        for tname in ("male_young", "female_young", "male_old") + STYLIZED_TARGETS:
            tpath = os.path.join(MH_ASSET_DIR, f"{tname}.target")
            if not os.path.exists(tpath):
                continue
            delta = np.zeros_like(self.base_verts)
            with open(tpath, "r", encoding="utf-8") as f:
                for line in f:
                    s = line.strip()
                    if not s or s.startswith("#"):
                        continue
                    sp = s.split()
                    delta[int(sp[0])] = [float(sp[1]), float(sp[2]), float(sp[3])]
            self.targets[tname] = delta

        # Load collapsed 21-bone weights aligned to base_verts index
        with open(os.path.join(MH_ASSET_DIR, "weights_ge.json"), "r", encoding="utf-8") as f:
            raw_w = json.load(f)["weights"]

        self.finger_weights: Dict[str, np.ndarray] = {}
        for side_c, chain in FINGER_SEG_CHAINS:
            for raw_b, _, _ in chain:
                arr = np.zeros(len(self.base_verts), dtype=np.float64)
                for vi, w_val in raw_w.get(raw_b, []):
                    arr[int(vi)] = max(arr[int(vi)], float(w_val))
                self.finger_weights[raw_b] = arr

        per_v: List[Dict[int, float]] = [defaultdict(float) for _ in range(len(self.base_verts))]
        for raw_b, pairs in raw_w.items():
            mapped = BONE_REMAP.get(raw_b)
            if mapped is None or mapped not in BONE_INDEX:
                continue
            bi = BONE_INDEX[mapped]
            for vi, w in pairs:
                per_v[int(vi)][bi] += float(w)

        n_v = len(self.base_verts)
        self.base_joints = np.zeros((n_v, 4), dtype=np.int32)
        self.base_weights = np.zeros((n_v, 4), dtype=np.float32)
        self.base_weights[:, 0] = 1.0
        for vi, d in enumerate(per_v):
            if not d:
                continue
            items = sorted(d.items(), key=lambda x: -x[1])[:4]
            tot = sum(w for _, w in items)
            if tot <= 1e-7:
                continue
            self.base_weights[vi, :] = 0.0
            for k, (bi, w) in enumerate(items):
                self.base_joints[vi, k] = bi
                self.base_weights[vi, k] = w / tot

    def _joint_mean(self, v: np.ndarray, cube_name: str) -> np.ndarray:
        ci = np.unique([i for q in self.faces_by_g[cube_name] for i in q])
        return v[ci].mean(axis=0)

    def _apply_natural_finger_curl(self, v: np.ndarray) -> None:
        """Gently relax rigid A-pose finger splay into a natural curved resting hand shape."""
        for side_c, chain in FINGER_SEG_CHAINS:
            side_s = 1.0 if side_c == "l" else -1.0
            idx_k = self._joint_mean(v, f"joint-{side_c}-finger-2-1")
            pink_k = self._joint_mean(v, f"joint-{side_c}-finger-5-1")
            idx_tip = self._joint_mean(v, f"joint-{side_c}-finger-2-4")
            wrist = self._joint_mean(v, f"joint-{side_c}-hand")

            f_axis = pink_k - idx_k
            f_len = float(np.linalg.norm(f_axis))
            if f_len < 1e-6:
                continue
            f_axis /= f_len
            finger_fwd = idx_tip - idx_k
            inward_ref = np.array([-side_s * 0.85, -0.42, -0.18], dtype=np.float64)
            if float(np.dot(np.cross(f_axis, finger_fwd), inward_ref)) < 0.0:
                f_axis = -f_axis

            # Propagate hierarchical curl cumulatively across segments 01 -> 02 -> 03 of each finger
            # Notice seg_03 weight only covers distal phalanx, while seg_01 weight covers whole finger?
            # Check cumulative influence: multiply each vertex's total angle smoothly from downstream weights!
            finger_names = ("thumb", "index", "middle", "ring", "pinky")

            # 0) ADDUZIONE: avvicina indice/anulare/mignolo al medio (mano rilassata, niente dita a ventaglio)
            palm_n = np.cross(idx_tip - wrist, pink_k - idx_k)
            pn_len = float(np.linalg.norm(palm_n))
            if pn_len > 1e-6:
                palm_n /= pn_len
                mid_k = self._joint_mean(v, f"joint-{side_c}-finger-3-1")
                mid_t = self._joint_mean(v, f"joint-{side_c}-finger-3-4")
                mid_dir = mid_t - mid_k
                mid_dir -= palm_n * float(np.dot(mid_dir, palm_n))
                mid_dir /= max(1e-6, float(np.linalg.norm(mid_dir)))
                for fi_a, (fname_a, keep) in enumerate((("index", 0.38), ("ring", 0.40), ("pinky", 0.42), ("thumb", 0.55))):
                    fnum = {"thumb": 1, "index": 2, "ring": 4, "pinky": 5}[fname_a]
                    k_pt = self._joint_mean(v, f"joint-{side_c}-finger-{fnum}-1")
                    t_pt = self._joint_mean(v, f"joint-{side_c}-finger-{fnum}-4")
                    f_dir = t_pt - k_pt
                    f_dir -= palm_n * float(np.dot(f_dir, palm_n))
                    fl = float(np.linalg.norm(f_dir))
                    if fl < 1e-6:
                        continue
                    f_dir /= fl
                    ang = math.atan2(float(np.dot(np.cross(f_dir, mid_dir), palm_n)), float(np.dot(f_dir, mid_dir)))
                    if fname_a == "thumb":
                        # Il pollice resta aperto di ~25° dal medio: chiudiamo solo l'eccesso
                        ang = math.copysign(max(0.0, abs(ang) - 0.62), ang)
                    rot_ang = ang * (1.0 - keep)
                    inf_w = np.zeros(len(v), dtype=np.float64)
                    for rb2, _, _ in [e for e in chain if e[0].startswith(fname_a)]:
                        inf_w += self.finger_weights.get(rb2, 0.0)
                    inf_w = np.clip(inf_w, 0.0, 1.0)
                    mask = inf_w > 1e-3
                    if not np.any(mask) or abs(rot_ang) < 1e-4:
                        continue
                    th = rot_ang * inf_w[mask]
                    rel = v[mask] - k_pt[None, :]
                    ct = np.cos(th)[:, None]
                    st = np.sin(th)[:, None]
                    dot_k = np.sum(rel * palm_n[None, :], axis=1, keepdims=True)
                    k_cross = np.cross(palm_n[None, :], rel)
                    v[mask] = k_pt[None, :] + rel * ct + k_cross * st + palm_n[None, :] * dot_k * (1.0 - ct)

            for fi, fname in enumerate(finger_names):
                seg_entries = [e for e in chain if e[0].startswith(fname)]
                # Compute thumb axis pointing slightly across palm toward pinky
                if fname == "thumb":
                    th_base = self._joint_mean(v, f"joint-{side_c}-finger-1-1")
                    th_tip = self._joint_mean(v, f"joint-{side_c}-finger-1-4")
                    ax_use = np.cross(th_tip - th_base, wrist - idx_k)
                    al = float(np.linalg.norm(ax_use))
                    if al < 1e-6:
                        continue
                    ax_use /= al
                    if float(np.dot(np.cross(ax_use, th_tip - th_base), inward_ref)) < 0.0:
                        ax_use = -ax_use
                else:
                    ax_use = f_axis

                # Rotate around each joint in base->tip order: compute suffix weight sum for downstream phalanges
                for si, (raw_b, j_name, base_ang) in enumerate(seg_entries):
                    j_pt = self._joint_mean(v, j_name)
                    inf_w = np.zeros(len(v), dtype=np.float64)
                    for rb2, _, _ in seg_entries[si:]:
                        inf_w += self.finger_weights.get(rb2, 0.0)
                    inf_w = np.clip(inf_w, 0.0, 1.0)
                    mask = inf_w > 1e-3
                    if not np.any(mask):
                        continue
                    th = base_ang * FINGER_CURL_SCALE * inf_w[mask]
                    rel = v[mask] - j_pt[None, :]
                    ct = np.cos(th)[:, None]
                    st = np.sin(th)[:, None]
                    dot_k = np.sum(rel * ax_use[None, :], axis=1, keepdims=True)
                    k_cross = np.cross(ax_use[None, :], rel)
                    rot_rel = rel * ct + k_cross * st + ax_use[None, :] * dot_k * (1.0 - ct)
                    v[mask] = j_pt[None, :] + rot_rel

    def build_morphed_state(self, morph_mix: Dict[str, float]) -> Tuple[np.ndarray, Dict[str, np.ndarray]]:
        v = self.base_verts.copy()
        stylized_cartoon = {
            "l-eye-scale-incr": 0.30,
            "r-eye-scale-incr": 0.30,
            "l-eye-height2-incr": 0.24,
            "r-eye-height2-incr": 0.24,
            "l-eye-bag-decr": 0.65,
            "r-eye-bag-decr": 0.65,
            "mouth-angles-up": 0.36,
            "mouth-scale-horiz-incr": 0.08,
            "l-cheek-volume-incr": 0.16,
            "r-cheek-volume-incr": 0.16,
            "head-round": 0.16,
            "head-age-decr": 0.24 if morph_mix.get("male_old", 0.0) < 0.5 else 0.12,
        }
        for tname, factor in morph_mix.items():
            if factor != 0.0 and tname in self.targets:
                v += self.targets[tname] * float(factor)
        for tname, factor in stylized_cartoon.items():
            if factor != 0.0 and tname in self.targets:
                v += self.targets[tname] * float(factor)
        v *= 0.1
        self._apply_natural_finger_curl(v)
        body_vi = np.unique([i for q in self.faces_by_g["body"] for i in q])
        min_y = v[body_vi, 1].min()
        v[:, 1] -= min_y

        joints_pos: Dict[str, np.ndarray] = {}
        for bname, _, cube_name in BONE_HIERARCHY:
            if cube_name == "joint-ground":
                joints_pos[bname] = np.array([0.0, 0.0, 0.0], dtype=np.float64)
            else:
                joints_pos[bname] = self._joint_mean(v, cube_name)
        return v, joints_pos


def compute_smooth_normals(verts: np.ndarray, tris: np.ndarray) -> np.ndarray:
    norms = np.zeros_like(verts, dtype=np.float64)
    if len(tris) == 0:
        return norms
    v0 = verts[tris[:, 0]]
    v1 = verts[tris[:, 1]]
    v2 = verts[tris[:, 2]]
    fn = np.cross(v1 - v0, v2 - v0)
    for k in range(3):
        np.add.at(norms, tris[:, k], fn)
    lens = np.linalg.norm(norms, axis=1, keepdims=True)
    norms = np.where(lens > 1e-10, norms / np.maximum(lens, 1e-10), np.array([0.0, 1.0, 0.0]))
    return norms


def decimate_surface(
    verts: np.ndarray,
    tris: np.ndarray,
    joints: np.ndarray,
    weights: np.ndarray,
    target_tris: int,
    vertex_importance: Optional[np.ndarray] = None,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """
    Smooth feature-preserving quadric-error edge collapse decimation.
    Uses balanced importance weights (never hardlocking cliffs) + edge length penalty
    so triangles remain uniform and needle spikes never form.
    """
    if len(tris) <= target_tris or target_tris < 12:
        used = np.unique(tris.reshape(-1))
        remap = np.full(len(verts), -1, dtype=np.int32)
        remap[used] = np.arange(len(used), dtype=np.int32)
        return (
            verts[used].copy(),
            remap[tris].astype(np.int32),
            joints[used].copy(),
            weights[used].copy(),
        )

    v = verts.astype(np.float64).copy()
    f = tris.astype(np.int32).copy()
    j = joints.copy()
    w = weights.copy()
    n_v = len(v)
    n_f = len(f)

    imp = np.ones(n_v, dtype=np.float64) if vertex_importance is None else vertex_importance.astype(np.float64)

    Q = np.zeros((n_v, 4, 4), dtype=np.float64)
    v0, v1, v2 = v[f[:, 0]], v[f[:, 1]], v[f[:, 2]]
    fn = np.cross(v1 - v0, v2 - v0)
    area = np.linalg.norm(fn, axis=1)
    valid = area > 1e-12
    nn = np.zeros_like(fn)
    nn[valid] = fn[valid] / area[valid, None]
    dd = -np.sum(nn * v0, axis=1)
    planes = np.concatenate([nn, dd[:, None]], axis=1)
    Kp = np.einsum("fi,fj->fij", planes, planes) * np.maximum(area, 1e-8)[:, None, None]
    for k in range(3):
        np.add.at(Q, f[:, k], Kp)
    Q *= imp[:, None, None]

    edge_counts: Dict[Tuple[int, int], int] = defaultdict(int)
    for fi in range(n_f):
        a, b, c = int(f[fi, 0]), int(f[fi, 1]), int(f[fi, 2])
        for p, q in ((a, b), (b, c), (c, a)):
            e = (p, q) if p < q else (q, p)
            edge_counts[e] += 1
    is_boundary = np.zeros(n_v, dtype=bool)
    for (p, q), cnt in edge_counts.items():
        if cnt == 1:
            is_boundary[p] = True
            is_boundary[q] = True
    Q[is_boundary] *= 18.0

    v_faces: List[set] = [set() for _ in range(n_v)]
    for fi in range(n_f):
        v_faces[f[fi, 0]].add(fi)
        v_faces[f[fi, 1]].add(fi)
        v_faces[f[fi, 2]].add(fi)

    alive_f = np.ones(n_f, dtype=bool)
    alive_v = np.ones(n_v, dtype=bool)
    v_ver = np.zeros(n_v, dtype=np.int32)

    def edge_cost(u: int, z: int) -> Tuple[float, np.ndarray]:
        qsum = Q[u] + Q[z]
        best_p = 0.5 * (v[u] + v[z])
        mat = qsum[:3, :3]
        det = np.linalg.det(mat)
        if abs(det) > 1e-10:
            try:
                cand = np.linalg.solve(mat, -qsum[:3, 3])
                if np.linalg.norm(cand - best_p) < max(np.linalg.norm(v[u] - v[z]) * 1.25, 0.025):
                    best_p = cand
            except np.linalg.LinAlgError:
                pass
        else:
            p4u = np.append(v[u], 1.0)
            p4z = np.append(v[z], 1.0)
            p4m = np.append(best_p, 1.0)
            eu = float(p4u @ qsum @ p4u)
            ez = float(p4z @ qsum @ p4z)
            em = float(p4m @ qsum @ p4m)
            if eu <= ez and eu <= em:
                best_p = v[u].copy()
            elif ez <= eu and ez <= em:
                best_p = v[z].copy()
        p4 = np.append(best_p, 1.0)
        err = max(0.0, float(p4 @ qsum @ p4))
        if is_boundary[u] != is_boundary[z]:
            err += 0.04
        elen = float(np.linalg.norm(v[u] - v[z]))
        # Strong length penalty prevents long stretched spikes across chin/neck/wrists
        err += (elen ** 3) * 1.6
        return err, best_p

    heap: List[Tuple[float, int, int, int, int, float, float, float]] = []
    for (p, q) in edge_counts.keys():
        cost, pos = edge_cost(p, q)
        heapq.heappush(heap, (cost, p, q, v_ver[p], v_ver[q], pos[0], pos[1], pos[2]))

    cur_tris = n_f
    while cur_tris > target_tris and heap:
        cost, u, z, vu, vz, px, py, pz = heapq.heappop(heap)
        if not alive_v[u] or not alive_v[z] or u == z:
            continue
        if v_ver[u] != vu or v_ver[z] != vz:
            continue
        if is_boundary[u] and is_boundary[z] and np.linalg.norm(v[u] - v[z]) > 0.032:
            continue

        new_pos = np.array([px, py, pz], dtype=np.float64)
        flip = False
        common = v_faces[u] & v_faces[z]
        for fi in (v_faces[u] | v_faces[z]):
            if not alive_f[fi] or fi in common:
                continue
            a, b, c = int(f[fi, 0]), int(f[fi, 1]), int(f[fi, 2])
            old_n = np.cross(v[b] - v[a], v[c] - v[a])
            ol = np.linalg.norm(old_n)
            if ol < 1e-12:
                continue
            pa = new_pos if (a == u or a == z) else v[a]
            pb = new_pos if (b == u or b == z) else v[b]
            pc = new_pos if (c == u or c == z) else v[c]
            new_n = np.cross(pb - pa, pc - pa)
            nl = np.linalg.norm(new_n)
            if nl < 1e-12 or float(np.dot(old_n, new_n)) <= 0.18 * ol * nl:
                flip = True
                break
        if flip:
            continue

        # Collapse z into u
        v[u] = new_pos
        Q[u] = Q[u] + Q[z]
        is_boundary[u] = is_boundary[u] or is_boundary[z]
        imp[u] = max(imp[u], imp[z])
        alive_v[z] = False
        v_ver[u] += 1

        for fi in list(common):
            if alive_f[fi]:
                alive_f[fi] = False
                cur_tris -= 1
            v_faces[f[fi, 0]].discard(fi)
            v_faces[f[fi, 1]].discard(fi)
            v_faces[f[fi, 2]].discard(fi)

        for fi in list(v_faces[z]):
            if not alive_f[fi]:
                continue
            for k in range(3):
                if f[fi, k] == z:
                    f[fi, k] = u
            if f[fi, 0] == f[fi, 1] or f[fi, 1] == f[fi, 2] or f[fi, 2] == f[fi, 0]:
                alive_f[fi] = False
                cur_tris -= 1
                v_faces[f[fi, 0]].discard(fi)
                v_faces[f[fi, 1]].discard(fi)
                v_faces[f[fi, 2]].discard(fi)
            else:
                v_faces[u].add(fi)
        v_faces[z].clear()

        nbrs = set()
        for fi in v_faces[u]:
            if alive_f[fi]:
                nbrs.update((int(f[fi, 0]), int(f[fi, 1]), int(f[fi, 2])))
        nbrs.discard(u)
        for nb in nbrs:
            if alive_v[nb]:
                p, q = (u, nb) if u < nb else (nb, u)
                c_val, c_pos = edge_cost(p, q)
                heapq.heappush(heap, (c_val, p, q, v_ver[p], v_ver[q], c_pos[0], c_pos[1], c_pos[2]))

    kept_f = f[alive_f]
    used = np.unique(kept_f.reshape(-1))
    remap = np.full(n_v, -1, dtype=np.int32)
    remap[used] = np.arange(len(used), dtype=np.int32)
    return v[used].copy(), remap[kept_f].astype(np.int32), j[used].copy(), w[used].copy()


@dataclass
class CharacterMeshBuilder:
    mh: MHBaseData
    verts: np.ndarray
    joints_pos: Dict[str, np.ndarray]
    surfaces: Dict[str, List[Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray, Optional[np.ndarray]]]] = field(
        default_factory=lambda: defaultdict(list)
    )

    def add_chunk(
        self,
        surface: str,
        v_arr: np.ndarray,
        tris: np.ndarray,
        j_arr: np.ndarray,
        w_arr: np.ndarray,
        col_arr: Optional[np.ndarray] = None,
        uv_arr: Optional[np.ndarray] = None,
    ) -> None:
        if len(tris) == 0 or len(v_arr) == 0:
            return
        if col_arr is None:
            ca = np.ones((len(v_arr), 4), dtype=np.float32)
        else:
            ca = np.asarray(col_arr, dtype=np.float32)
            if ca.ndim == 1:
                ca = np.broadcast_to(ca[None, :], (len(v_arr), 4)).copy()
        ua = None if uv_arr is None else np.asarray(uv_arr, dtype=np.float32)
        self.surfaces[surface].append(
            (v_arr.astype(np.float32), tris.astype(np.int32), j_arr.astype(np.int32), w_arr.astype(np.float32), ca, ua)
        )

    def prepare_quad_group(
        self,
        quads: List[List[int]],
        target_tris: Optional[int] = None,
        offset_normal: float = 0.0,
        verts_override: Optional[np.ndarray] = None,
        importance: Optional[np.ndarray] = None,
    ) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
        if not quads:
            empty_v = np.zeros((0, 3), dtype=np.float64)
            empty_t = np.zeros((0, 3), dtype=np.int32)
            return empty_v, empty_t, np.zeros((0, 4), dtype=np.int32), np.zeros((0, 4), dtype=np.float32)

        src_v = self.verts if verts_override is None else verts_override
        tris_raw: List[List[int]] = []
        for q in quads:
            if len(q) == 4:
                tris_raw.append([q[0], q[1], q[2]])
                tris_raw.append([q[0], q[2], q[3]])
            elif len(q) == 3:
                tris_raw.append([q[0], q[1], q[2]])
        t_arr = np.array(tris_raw, dtype=np.int32)
        used = np.unique(t_arr.reshape(-1))
        remap = np.full(len(src_v), -1, dtype=np.int32)
        remap[used] = np.arange(len(used), dtype=np.int32)
        lv = src_v[used].copy()
        lt = remap[t_arr].astype(np.int32)
        lj = self.mh.base_joints[used].copy()
        lw = self.mh.base_weights[used].copy()

        if abs(offset_normal) > 1e-6:
            ln = compute_smooth_normals(lv, lt)
            lv += ln * float(offset_normal)

        if target_tris is not None and len(lt) > target_tris:
            limp = None if importance is None else importance[used]
            lv, lt, lj, lw = decimate_surface(lv, lt, lj, lw, target_tris, limp)
        return lv, lt, lj, lw

    def add_quad_group_with_weights(
        self,
        surface: str,
        quads: List[List[int]],
        target_tris: Optional[int] = None,
        offset_normal: float = 0.0,
        verts_override: Optional[np.ndarray] = None,
        importance: Optional[np.ndarray] = None,
        col_fn: Optional[Callable[[np.ndarray, np.ndarray], np.ndarray]] = None,
        uv_fn: Optional[Callable[[np.ndarray], np.ndarray]] = None,
    ) -> None:
        lv, lt, lj, lw = self.prepare_quad_group(
            quads,
            target_tris=target_tris,
            offset_normal=offset_normal,
            verts_override=verts_override,
            importance=importance,
        )
        if len(lt) == 0:
            return
        ca = None if col_fn is None else col_fn(lv, compute_smooth_normals(lv, lt))
        ua = None if uv_fn is None else uv_fn(lv)
        self.add_chunk(surface, lv, lt, lj, lw, col_arr=ca, uv_arr=ua)

    def split_and_add_triangles(
        self,
        surface_true: str,
        surface_false: str,
        lv: np.ndarray,
        lt: np.ndarray,
        lj: np.ndarray,
        lw: np.ndarray,
        mask_fn: Callable[[np.ndarray, np.ndarray], np.ndarray],
        col_arr: Optional[np.ndarray] = None,
        uv_arr: Optional[np.ndarray] = None,
    ) -> None:
        if len(lt) == 0:
            return
        centroids = (lv[lt[:, 0]] + lv[lt[:, 1]] + lv[lt[:, 2]]) / 3.0
        fn = np.cross(lv[lt[:, 1]] - lv[lt[:, 0]], lv[lt[:, 2]] - lv[lt[:, 0]])
        fl = np.linalg.norm(fn, axis=1, keepdims=True)
        fn = np.where(fl > 1e-10, fn / np.maximum(fl, 1e-10), np.array([0.0, 0.0, 1.0]))
        m = mask_fn(centroids, fn)
        for sname, mask in ((surface_true, m), (surface_false, ~m)):
            idx = np.where(mask)[0]
            if len(idx) == 0:
                continue
            sub_t = lt[idx]
            used = np.unique(sub_t.reshape(-1))
            remap = np.full(len(lv), -1, dtype=np.int32)
            remap[used] = np.arange(len(used), dtype=np.int32)
            scol = None if col_arr is None else col_arr[used]
            suv = None if uv_arr is None else uv_arr[used]
            self.add_chunk(sname, lv[used], remap[sub_t], lj[used], lw[used], col_arr=scol, uv_arr=suv)

    def transfer_weights_nearest(self, pts: np.ndarray, ref_verts: Optional[np.ndarray] = None) -> Tuple[np.ndarray, np.ndarray]:
        if ref_verts is None:
            ref_idx = np.unique([i for q in self.mh.faces_by_g["body"] for i in q])
            ref_pts = self.verts[ref_idx]
        else:
            ref_idx = np.arange(len(ref_verts))
            ref_pts = ref_verts
        n = len(pts)
        j_out = np.zeros((n, 4), dtype=np.int32)
        w_out = np.zeros((n, 4), dtype=np.float32)
        chunk = 256
        for start in range(0, n, chunk):
            sub = pts[start : start + chunk]
            d2 = np.sum((sub[:, None, :] - ref_pts[None, :, :]) ** 2, axis=2)
            nearest = np.argmin(d2, axis=1)
            orig_i = ref_idx[nearest] if ref_verts is None else nearest
            j_out[start : start + chunk] = self.mh.base_joints[orig_i]
            w_out[start : start + chunk] = self.mh.base_weights[orig_i]
        return j_out, w_out

    def add_custom_rigid_bone_mesh(
        self,
        surface: str,
        pts: np.ndarray,
        tris: np.ndarray,
        bone_name: str,
        col_arr: Optional[np.ndarray] = None,
        uv_arr: Optional[np.ndarray] = None,
    ) -> None:
        bi = BONE_INDEX[bone_name]
        n = len(pts)
        j = np.zeros((n, 4), dtype=np.int32)
        j[:, 0] = bi
        w = np.zeros((n, 4), dtype=np.float32)
        w[:, 0] = 1.0
        self.add_chunk(surface, pts, tris, j, w, col_arr=col_arr, uv_arr=uv_arr)

    def add_tube(
        self,
        surface: str,
        path_pts: List[List[float]],
        radii: List[float],
        rings: int = 8,
        cap: bool = True,
        rigid_bone: Optional[str] = None,
        col_fn: Optional[Callable[[np.ndarray, np.ndarray], np.ndarray]] = None,
    ) -> None:
        pts_c = [np.array(p, dtype=np.float64) for p in path_pts]
        n_seg = len(pts_c)
        all_v: List[np.ndarray] = []
        all_t: List[List[int]] = []
        up_ref = np.array([0.0, 1.0, 0.0], dtype=np.float64)
        for i in range(n_seg):
            if i == 0:
                tang = pts_c[1] - pts_c[0]
            elif i == n_seg - 1:
                tang = pts_c[-1] - pts_c[-2]
            else:
                tang = pts_c[i + 1] - pts_c[i - 1]
            tlen = np.linalg.norm(tang)
            tang = tang / max(tlen, 1e-8)
            ref = up_ref if abs(np.dot(tang, up_ref)) < 0.92 else np.array([0.0, 0.0, 1.0])
            side = np.cross(tang, ref)
            side /= max(np.linalg.norm(side), 1e-8)
            norm = np.cross(side, tang)
            r = radii[i]
            for k in range(rings):
                ang = (2.0 * math.pi * k) / rings
                all_v.append(pts_c[i] + (side * math.cos(ang) + norm * math.sin(ang)) * r)
        for i in range(n_seg - 1):
            b0, b1 = i * rings, (i + 1) * rings
            for k in range(rings):
                kn = (k + 1) % rings
                all_t.append([b0 + k, b1 + k, b1 + kn])
                all_t.append([b0 + k, b1 + kn, b0 + kn])
        if cap:
            c0 = len(all_v)
            all_v.append(pts_c[0].copy())
            c1 = len(all_v)
            all_v.append(pts_c[-1].copy())
            for k in range(rings):
                kn = (k + 1) % rings
                all_t.append([c0, kn, k])
                all_t.append([c1, (n_seg - 1) * rings + k, (n_seg - 1) * rings + kn])

        va = np.array(all_v, dtype=np.float64)
        ta = np.array(all_t, dtype=np.int32)
        ca = None if col_fn is None else col_fn(va, compute_smooth_normals(va, ta))
        if rigid_bone:
            self.add_custom_rigid_bone_mesh(surface, va, ta, rigid_bone, col_arr=ca)
        else:
            j, w = self.transfer_weights_nearest(va)
            self.add_chunk(surface, va, ta, j, w, col_arr=ca)

    def add_lathe_pleated(
        self,
        surface: str,
        origin: np.ndarray,
        profile: List[Tuple[float, float, float]],
        sx: float = 1.0,
        sz: float = 1.0,
        segs: int = 32,
        pleat_count: int = 16,
        pleat_amp: float = 0.006,
        rot_xyz: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rigid_bone: Optional[str] = None,
        col_fn: Optional[Callable[[np.ndarray, np.ndarray], np.ndarray]] = None,
    ) -> None:
        all_v: List[np.ndarray] = []
        all_t: List[List[int]] = []
        rx, ry, rz = rot_xyz
        cx, srx = math.cos(rx), math.sin(rx)
        cy, sry = math.cos(ry), math.sin(ry)
        cz, srz = math.cos(rz), math.sin(rz)

        def rot_pt(p: np.ndarray) -> np.ndarray:
            x, y, z = p
            y, z = y * cx - z * srx, y * srx + z * cx
            x, z = x * cy + z * sry, -x * sry + z * cy
            x, y = x * cz - y * srz, x * srz + y * cz
            return np.array([x, y, z], dtype=np.float64)

        for r, yl, pw in profile:
            for s in range(segs):
                th = (2.0 * math.pi * s) / segs
                dr = math.cos(th * pleat_count) * pleat_amp * pw
                rr = max(0.001, r + dr)
                pt = rot_pt(np.array([math.cos(th) * rr * sx, yl, math.sin(th) * rr * sz])) + origin
                all_v.append(pt)
        for pi in range(len(profile) - 1):
            r0, r1 = pi * segs, (pi + 1) * segs
            for s in range(segs):
                sn = (s + 1) % segs
                all_t.append([r0 + s, r1 + sn, r0 + sn])
                all_t.append([r0 + s, r1 + s, r1 + sn])

        va = np.array(all_v, dtype=np.float64)
        ta = np.array(all_t, dtype=np.int32)
        ca = None if col_fn is None else col_fn(va, compute_smooth_normals(va, ta))
        if rigid_bone:
            self.add_custom_rigid_bone_mesh(surface, va, ta, rigid_bone, col_arr=ca)
        else:
            j, w = self.transfer_weights_nearest(va)
            self.add_chunk(surface, va, ta, j, w, col_arr=ca)

    def add_ellipsoid(
        self,
        surface: str,
        center: np.ndarray,
        radii: Tuple[float, float, float],
        rings: int = 8,
        segs: int = 16,
        rot_xyz: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rigid_bone: Optional[str] = None,
        col_fn: Optional[Callable[[np.ndarray, np.ndarray], np.ndarray]] = None,
    ) -> None:
        all_v: List[np.ndarray] = []
        all_t: List[List[int]] = []
        rx, ry, rz = radii
        arx, ary, arz = rot_xyz
        cx, sx_r = math.cos(arx), math.sin(arx)
        cy, sy_r = math.cos(ary), math.sin(ary)
        cz, sz_r = math.cos(arz), math.sin(arz)

        def rot_pt(p: np.ndarray) -> np.ndarray:
            x, y, z = p
            y, z = y * cx - z * sx_r, y * sx_r + z * cx
            x, z = x * cy + z * sy_r, -x * sy_r + z * cy
            x, y = x * cz - y * sz_r, x * sz_r + y * cz
            return np.array([x, y, z], dtype=np.float64)

        for i in range(rings + 1):
            phi = math.pi * float(i) / float(rings)
            sp, cp = math.sin(phi), math.cos(phi)
            for s in range(segs):
                th = 2.0 * math.pi * float(s) / float(segs)
                local = np.array([math.cos(th) * sp * rx, cp * ry, math.sin(th) * sp * rz], dtype=np.float64)
                all_v.append(center + rot_pt(local))
        for i in range(rings):
            r0, r1 = i * segs, (i + 1) * segs
            for s in range(segs):
                sn = (s + 1) % segs
                all_t.append([r0 + s, r0 + sn, r1 + sn])
                all_t.append([r0 + s, r1 + sn, r1 + s])

        va = np.array(all_v, dtype=np.float64)
        ta = np.array(all_t, dtype=np.int32)
        ca = None if col_fn is None else col_fn(va, compute_smooth_normals(va, ta))
        if rigid_bone:
            self.add_custom_rigid_bone_mesh(surface, va, ta, rigid_bone, col_arr=ca)
        else:
            j, w = self.transfer_weights_nearest(va)
            self.add_chunk(surface, va, ta, j, w, col_arr=ca)

    def add_quad_grid(
        self,
        surface: str,
        grid_pts: np.ndarray,
        thickness: float = 0.0,
        rigid_bone: Optional[str] = None,
        col_grid: Optional[np.ndarray] = None,
        uv_grid: Optional[np.ndarray] = None,
        col_fn: Optional[Callable[[np.ndarray, np.ndarray], np.ndarray]] = None,
    ) -> None:
        """Emit clean skinned rectangular/curved cloth grid (H x W x 3), optionally thickened slightly."""
        rows, cols, _ = grid_pts.shape
        pts_flat = grid_pts.reshape(-1, 3)
        tris: List[List[int]] = []
        for r in range(rows - 1):
            for c in range(cols - 1):
                i00 = r * cols + c
                i01 = r * cols + (c + 1)
                i10 = (r + 1) * cols + c
                i11 = (r + 1) * cols + (c + 1)
                tris.append([i00, i10, i11])
                tris.append([i00, i11, i01])
        ta = np.array(tris, dtype=np.int32)

        col_flat = None if col_grid is None else np.asarray(col_grid, dtype=np.float32).reshape(-1, 4)
        uv_flat = None if uv_grid is None else np.asarray(uv_grid, dtype=np.float32).reshape(-1, 2)

        if abs(thickness) > 1e-6:
            norms = compute_smooth_normals(pts_flat, ta)
            back_pts = pts_flat - norms * thickness
            n_front = len(pts_flat)
            all_v = np.concatenate([pts_flat, back_pts], axis=0)
            if col_flat is not None:
                col_flat = np.concatenate([col_flat, col_flat * np.array([0.92, 0.92, 0.92, 1.0], dtype=np.float32)], axis=0)
            if uv_flat is not None:
                uv_flat = np.concatenate([uv_flat, uv_flat], axis=0)
            back_t = ta[:, [0, 2, 1]] + n_front
            rim_t: List[List[int]] = []
            for c in range(cols - 1):
                for rr, rev in ((0, True), (rows - 1, False)):
                    a = rr * cols + c
                    b = rr * cols + c + 1
                    ba, bb = a + n_front, b + n_front
                    if rev:
                        rim_t.extend([[a, b, bb], [a, bb, ba]])
                    else:
                        rim_t.extend([[a, bb, b], [a, ba, bb]])
            for r in range(rows - 1):
                for cc, rev in ((0, False), (cols - 1, True)):
                    a = r * cols + cc
                    b = (r + 1) * cols + cc
                    ba, bb = a + n_front, b + n_front
                    if rev:
                        rim_t.extend([[a, b, bb], [a, bb, ba]])
                    else:
                        rim_t.extend([[a, bb, b], [a, ba, bb]])
            all_t = np.concatenate([ta, back_t, np.array(rim_t, dtype=np.int32)], axis=0)
        else:
            all_v = pts_flat
            all_t = ta

        if col_flat is None and col_fn is not None:
            col_flat = col_fn(all_v, compute_smooth_normals(all_v, all_t))

        if rigid_bone:
            self.add_custom_rigid_bone_mesh(surface, all_v, all_t, rigid_bone, col_arr=col_flat, uv_arr=uv_flat)
        else:
            j, w = self.transfer_weights_nearest(all_v)
            self.add_chunk(surface, all_v, all_t, j, w, col_arr=col_flat, uv_arr=uv_flat)


# ------------------------------------------------------------------------------ ARCHETYPE ASSEMBLY
def assemble_archetype(mh: MHBaseData, cfg: Dict) -> CharacterMeshBuilder:
    verts, joints_pos = mh.build_morphed_state(cfg["morph"])
    cb = CharacterMeshBuilder(mh=mh, verts=verts, joints_pos=joints_pos)

    is_female: bool = cfg["morph"].get("female_young", 0.0) > 0.4
    neck_style: str = cfg.get("neck_style", "collar")
    short_sleeves: bool = bool(cfg.get("short_sleeves", False))
    rolled_sleeves: bool = bool(cfg.get("rolled_sleeves", False))
    skirt: bool = bool(cfg.get("skirt", False))
    apron: bool = bool(cfg.get("apron", False))
    vest: bool = bool(cfg.get("vest", False))
    suit_jacket: bool = bool(cfg.get("suit_jacket", False))
    tie: bool = bool(cfg.get("tie", False))
    hat: str = cfg.get("hat", "")
    hair_style: str = cfg.get("hair_style", "short")
    mustache: bool = bool(cfg.get("mustache", False))
    glasses: bool = bool(cfg.get("glasses", False))
    shoe_style: str = cfg.get("shoe_style", "leather")

    # Proportionally measured anatomical joints (valid for male_old, male_young & female_young)
    pelvis_y = float(joints_pos["pelvis"][1])
    spine3_y = float(joints_pos["spine_03"][1])
    neck_y = float(joints_pos["neck_01"][1])
    head_c = joints_pos["head"].copy()
    head_y = float(head_c[1])
    knee_y = float(joints_pos["calf_l"][1])
    ankle_y = float(joints_pos["foot_l"][1])
    torso_h = max(neck_y - pelvis_y, 0.25)

    shoulder_x = abs(float(joints_pos["upperarm_l"][0]))
    elbow_x = abs(float(joints_pos["lowerarm_l"][0]))
    hand_x = abs(float(joints_pos["hand_l"][0]))

    l_eye_vi = np.unique([i for q in mh.faces_by_g["helper-l-eye"] for i in q])
    r_eye_vi = np.unique([i for q in mh.faces_by_g["helper-r-eye"] for i in q])
    l_eye_pts = verts[l_eye_vi]
    r_eye_pts = verts[r_eye_vi]
    l_eye_c = l_eye_pts.mean(axis=0)
    r_eye_c = r_eye_pts.mean(axis=0)
    eye_rad_l = (l_eye_pts.max(axis=0) - l_eye_pts.min(axis=0)) * 0.5
    eye_rad_r = (r_eye_pts.max(axis=0) - r_eye_pts.min(axis=0)) * 0.5

    body_vi = np.unique([i for q in mh.faces_by_g["body"] for i in q])
    body_pts = verts[body_vi]
    head_only = body_pts[body_pts[:, 1] > neck_y + 0.025]
    # Measure true cranial width ABOVE eye height so ears do not inflate hair crown / hat radii!
    skull_only = head_only[head_only[:, 1] > float(l_eye_c[1]) + 0.024]
    rx_skull = float(skull_only[:, 0].max() - skull_only[:, 0].min()) * 0.5 if len(skull_only) > 10 else 0.070
    rz_skull = float(skull_only[:, 2].max() - skull_only[:, 2].min()) * 0.5 if len(skull_only) > 10 else rx_skull * 1.18
    skull_z_mid = float((skull_only[:, 2].min() + skull_only[:, 2].max()) * 0.5) if len(skull_only) > 10 else float((head_only[:, 2].min() + head_only[:, 2].max()) * 0.5)
    rx_head = rx_skull
    head_top_y = float(head_only[:, 1].max())
    head_z_min = float(head_only[:, 2].min())
    head_z_mid = float((head_only[:, 2].min() + head_only[:, 2].max()) * 0.5)

    # Exact MakeHuman topological landmarks (constant vertex indices across all MakeHuman morphs!)
    # 302 = nose tip, 455 = upper lip peak, 520 = mouth slit center, 495 = lower lip peak
    nose_tip = verts[302].copy()
    upper_lip_y = float(verts[455, 1])
    lower_lip_y = float(verts[495, 1])
    mouth_y = float(verts[520, 1])
    mouth_slit_z = float(verts[520, 2])
    mouth_front_z = max(float(verts[455, 2]), float(verts[495, 2]))

    # Torso surface helper queries so all collars/lapels/straps/aprons hug actual chest/shoulders
    tights_q = mh.faces_by_g["helper-tights"]
    tights_vi = np.unique([i for q in tights_q for i in q])
    tights_pts = verts[tights_vi]
    front_torso_pts = tights_pts[(tights_pts[:, 1] >= pelvis_y - 0.14) & (tights_pts[:, 1] <= neck_y + 0.04) & (tights_pts[:, 2] > -0.02)]
    torso_core_pts = tights_pts[(tights_pts[:, 1] >= pelvis_y - 0.10) & (tights_pts[:, 1] <= neck_y + 0.03) & (np.abs(tights_pts[:, 0]) < shoulder_x + 0.02)]

    def query_front_z(qx: float, qy: float, z_bias: float = 0.008) -> float:
        sub = front_torso_pts[(np.abs(front_torso_pts[:, 0] - qx) < 0.028) & (np.abs(front_torso_pts[:, 1] - qy) < 0.028)]
        if len(sub) == 0:
            sub = front_torso_pts[(np.abs(front_torso_pts[:, 0] - qx) < 0.045) & (np.abs(front_torso_pts[:, 1] - qy) < 0.045)]
        if len(sub) == 0:
            sub = front_torso_pts[np.abs(front_torso_pts[:, 1] - qy) < 0.06]
        if len(sub) == 0:
            return 0.12 + z_bias
        return float(sub[:, 2].max()) + z_bias

    def query_back_z(qx: float, qy: float, z_bias: float = 0.008) -> float:
        sub = torso_core_pts[(np.abs(torso_core_pts[:, 0] - qx) < 0.030) & (np.abs(torso_core_pts[:, 1] - qy) < 0.030) & (torso_core_pts[:, 2] < 0.02)]
        if len(sub) == 0:
            return -0.095 - z_bias
        return float(sub[:, 2].min()) - z_bias

    def query_shoulder_pt(qx: float, qz: float, y_bias: float = 0.005) -> List[float]:
        sub = torso_core_pts[
            (np.abs(torso_core_pts[:, 0] - qx) < 0.015)
            & (np.abs(torso_core_pts[:, 2] - qz) < 0.020)
            & (torso_core_pts[:, 1] > spine3_y + 0.05)
        ]
        if len(sub) == 0:
            sub = torso_core_pts[
                (np.abs(torso_core_pts[:, 0] - qx) < 0.025)
                & (np.abs(torso_core_pts[:, 2] - qz) < 0.030)
                & (torso_core_pts[:, 1] > spine3_y + 0.05)
            ]
        if len(sub) == 0:
            return [qx, neck_y - 0.020 + y_bias, qz]
        return [qx, float(sub[:, 1].max()) + y_bias, qz]

    def project_outward_torso(target_pt: np.ndarray, offset: float = 0.007) -> np.ndarray:
        d2 = np.sum((torso_core_pts - target_pt[None, :]) ** 2, axis=1)
        idx = np.argsort(d2)[:6]
        surf_p = torso_core_pts[idx].mean(axis=0)
        center_spine = np.array([0.0, surf_p[1], 0.0], dtype=np.float64)
        out_dir = surf_p - center_spine
        if target_pt[1] > neck_y - 0.045 and abs(target_pt[0]) > 0.055 and abs(target_pt[2]) < 0.05:
            out_dir = np.array([surf_p[0] * 0.25, 1.0, surf_p[2] * 0.35], dtype=np.float64)
        nlen = np.linalg.norm(out_dir)
        out_dir = out_dir / max(nlen, 1e-6)
        return surf_p + out_dir * float(offset)

    def push_over_surface(
        pt: np.ndarray,
        ref_pts: np.ndarray,
        pad_f: float = 0.0055,
        pad_b: float = 0.0055,
        pad_top: float = 0.0055,
        exclude_collar: bool = False,
    ) -> np.ndarray:
        p = np.array(pt, dtype=np.float64)
        src = ref_pts[ref_pts[:, 1] <= neck_y + 0.002] if exclude_collar else ref_pts
        sub_fb = src[(np.abs(src[:, 0] - p[0]) < 0.024) & (np.abs(src[:, 1] - p[1]) < 0.024)]
        if len(sub_fb) > 0:
            if p[2] >= 0.015:
                sub_f = sub_fb[sub_fb[:, 2] >= 0.0]
                if len(sub_f) > 0:
                    p[2] = max(p[2], float(sub_f[:, 2].max()) + pad_f)
            elif p[2] <= -0.015:
                sub_b = sub_fb[sub_fb[:, 2] <= 0.0]
                if len(sub_b) > 0:
                    p[2] = min(p[2], float(sub_b[:, 2].min()) - pad_b)
        if p[1] > neck_y - 0.055 and abs(p[2]) < 0.060:
            sub_t = src[(np.abs(src[:, 0] - p[0]) < 0.014) & (np.abs(src[:, 2] - p[2]) < 0.018)]
            if len(sub_t) > 0:
                p[1] = max(p[1], float(sub_t[:, 1].max()) + pad_top)
        return p

    # 1. FULL-ORBIT STYLIZED CARTOON EYES + EYELASH ARCS (sclera AO, planar-UV textured iris, dark limbal ring)
    rings_e, segs_e = 12, 22
    for ec, erads, lash_grp in ((l_eye_c, eye_rad_l, "helper-l-eyelashes-2"), (r_eye_c, eye_rad_r, "helper-r-eyelashes-2")):
        erx = max(0.0132, float(erads[0]) * 1.03)
        ery = max(0.0132, float(erads[1]) * 1.03)
        erz = max(0.0140, float(erads[2]) * 1.04)
        e_center = np.array([ec[0], ec[1], ec[2] + 0.0010], dtype=np.float64)
        ev_list: List[np.ndarray] = []
        for ir in range(rings_e + 1):
            phi = math.pi * float(ir) / float(rings_e)
            cp, sp = math.cos(phi), math.sin(phi)
            for isg in range(segs_e):
                th = 2.0 * math.pi * float(isg) / float(segs_e)
                ev_list.append(e_center + np.array([
                    math.cos(th) * sp * erx,
                    math.sin(th) * sp * ery,
                    cp * erz,
                ], dtype=np.float64))
        ev = np.array(ev_list, dtype=np.float64)
        iris_r = erx * math.sin(math.acos(0.71))
        e_uv = np.zeros((len(ev), 2), dtype=np.float32)
        e_uv[:, 0] = np.clip(0.5 + 0.5 * (ev[:, 0] - e_center[0]) / max(iris_r, 1e-4), 0.01, 0.99)
        e_uv[:, 1] = np.clip(0.5 - 0.5 * (ev[:, 1] - e_center[1]) / max(iris_r, 1e-4), 0.01, 0.99)

        sclera_top = np.clip((ev[:, 1] - e_center[1]) / max(ery, 1e-4), 0.0, 1.0)
        sclera_sh = 1.0 - 0.22 * (sclera_top ** 1.25)
        e_col_sclera = np.stack([sclera_sh, sclera_sh * 0.99, sclera_sh * 0.98, np.ones_like(sclera_sh)], axis=1).astype(np.float32)
        e_col_iris = np.ones((len(ev), 4), dtype=np.float32)

        tris_sclera, tris_limbal, tris_iris = [], [], []
        for ir in range(rings_e):
            r0, r1 = ir * segs_e, (ir + 1) * segs_e
            for isg in range(segs_e):
                isn = (isg + 1) % segs_e
                t1 = [r0 + isg, r1 + isg, r1 + isn]
                t2 = [r0 + isg, r1 + isn, r0 + isn]
                for t in (t1, t2):
                    cz = (ev[t[0], 2] + ev[t[1], 2] + ev[t[2], 2]) / 3.0 - e_center[2]
                    fwd = cz / erz
                    if fwd > 0.71:
                        tris_iris.append(t)
                    elif fwd > 0.65:
                        tris_limbal.append(t)
                    else:
                        tris_sclera.append(t)
        cb.add_custom_rigid_bone_mesh("eye_white", ev, np.array(tris_sclera, dtype=np.int32), "head", col_arr=e_col_sclera)
        if tris_limbal:
            cb.add_custom_rigid_bone_mesh("limbal_dark", ev, np.array(tris_limbal, dtype=np.int32), "head", col_arr=e_col_iris)
        if tris_iris:
            cb.add_custom_rigid_bone_mesh("iris", ev, np.array(tris_iris, dtype=np.int32), "head", col_arr=e_col_iris, uv_arr=e_uv)

        # Delicate upper eyelash rim right along morphed MakeHuman upper eyelid helper
        if lash_grp in mh.faces_by_g:
            lvi = np.unique([i for q in mh.faces_by_g[lash_grp] for i in q])
            lpts = verts[lvi]
            lpts = lpts[lpts[:, 2] > ec[2] + 0.004]
            if len(lpts) >= 7:
                xmin, xmax = float(lpts[:, 0].min()), float(lpts[:, 0].max())
                nbins = 7
                edges_x = np.linspace(xmin, xmax, nbins + 1)
                arc_pts: List[np.ndarray] = []
                for bi in range(nbins):
                    sub_b = lpts[(lpts[:, 0] >= edges_x[bi] - 1e-4) & (lpts[:, 0] <= edges_x[bi + 1] + 1e-4)]
                    if len(sub_b) > 0:
                        top_k = sub_b[sub_b[:, 1] >= float(np.percentile(sub_b[:, 1], 45))]
                        p_avg = top_k.mean(axis=0)
                        p_avg[2] = max(p_avg[2], float(e_center[2] + erz * 0.55)) + 0.0005
                        p_avg[1] -= 0.0003
                        arc_pts.append(p_avg)
                if len(arc_pts) >= 4:
                    arc_arr = np.array(arc_pts, dtype=np.float64)
                    if arc_arr[0, 0] * (1.0 if ec[0] >= 0 else -1.0) > arc_arr[-1, 0] * (1.0 if ec[0] >= 0 else -1.0):
                        arc_arr = arc_arr[::-1]
                    for _ in range(2):
                        sm_a = arc_arr.copy()
                        sm_a[1:-1] = 0.25 * arc_arr[:-2] + 0.50 * arc_arr[1:-1] + 0.25 * arc_arr[2:]
                        arc_arr = sm_a
                    n_a = len(arc_arr)
                    lash_scale = 1.25 if is_female else 0.90
                    lash_rads = [
                        lash_scale * (0.00075 + 0.00090 * math.sin(math.pi * float(k) / float(max(n_a - 1, 1))))
                        for k in range(n_a)
                    ]
                    cb.add_tube(
                        "eyebrow",
                        arc_arr.tolist(),
                        lash_rads,
                        rings=6,
                        cap=True,
                        rigid_bone="head",
                        col_fn=lambda pts_l, _n: np.broadcast_to(
                            np.array([[0.76, 0.72, 0.70, 1.0]], dtype=np.float32), (len(pts_l), 4)
                        ).copy(),
                    )

    # 2. CONTINUOUS MAKEHUMAN SKIN & LIPS + WATERTIGHT MOUTH + EXACT 3D CAPSULE ARM MASK (ZERO LEG LEAK!)
    body_quads = mh.faces_by_g["body"]
    qv = np.array(body_quads, dtype=np.int32)
    qc = verts[qv].mean(axis=1)

    def dist_to_seg(pts_arr: np.ndarray, a: np.ndarray, b: np.ndarray) -> np.ndarray:
        ab = b - a
        ab2 = max(float(np.dot(ab, ab)), 1e-8)
        t = np.clip(np.sum((pts_arr - a[None, :]) * ab[None, :], axis=1) / ab2, 0.0, 1.0)
        closest = a[None, :] + t[:, None] * ab[None, :]
        return np.linalg.norm(pts_arr - closest, axis=1)

    # Exact skeletal cut planes & 3D arm capsules (fixes thigh/knee/calf skin poke-through forever!)
    arm_cut_planes: Dict[float, Tuple[np.ndarray, np.ndarray, str, Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]]] = {}
    for side_s, suf in ((1.0, "l"), (-1.0, "r")):
        j_sh = joints_pos[f"upperarm_{suf}"]
        j_el = joints_pos[f"lowerarm_{suf}"]
        j_ha = joints_pos[f"hand_{suf}"]
        d_fore = j_ha - j_el
        flen_f = max(float(np.linalg.norm(d_fore)), 1e-6)
        hand_tip = j_ha + (d_fore / flen_f) * 0.24
        if short_sleeves:
            d = j_el - j_sh
            d /= max(float(np.linalg.norm(d)), 1e-6)
            cut_o = j_sh + d * (0.46 * float(np.linalg.norm(j_el - j_sh)))
            bone_a = f"upperarm_{suf}"
        elif rolled_sleeves:
            d = d_fore / flen_f
            cut_o = j_el + d * (0.28 * flen_f)
            bone_a = f"lowerarm_{suf}"
        else:
            d = d_fore / flen_f
            cut_o = j_el + d * (0.83 * flen_f)
            bone_a = f"lowerarm_{suf}"
        arm_cut_planes[side_s] = (cut_o, d, bone_a, (j_sh, j_el, j_ha, hand_tip))

    def arm_signed_dist(pts_arr: np.ndarray, side_s: float) -> Tuple[np.ndarray, np.ndarray]:
        cut_o, cut_d, _, (j_sh, j_el, j_ha, hand_tip) = arm_cut_planes[side_s]
        s_dist = np.sum((pts_arr - cut_o[None, :]) * cut_d[None, :], axis=1)
        d_arm = np.minimum(
            dist_to_seg(pts_arr, j_sh, j_el),
            np.minimum(dist_to_seg(pts_arr, j_el, j_ha), dist_to_seg(pts_arr, j_ha, hand_tip)),
        )
        is_side_arm = (
            (pts_arr[:, 0] * side_s > shoulder_x - 0.015)
            & (pts_arr[:, 1] > pelvis_y - 0.22)
            & (pts_arr[:, 1] < neck_y + 0.03)
            & (d_arm < 0.095)
        )
        return s_dist, is_side_arm

    collar_top_y = neck_y - 0.012 if neck_style == "open_v" else neck_y + 0.010
    v_bot_y = neck_y - 0.064

    fn_body = np.cross(verts[qv[:, 1]] - verts[qv[:, 0]], verts[qv[:, 2]] - verts[qv[:, 0]])
    fn_blen = np.linalg.norm(fn_body, axis=1, keepdims=True)
    fn_body = np.where(fn_blen > 1e-10, fn_body / np.maximum(fn_blen, 1e-10), np.array([0.0, 0.0, 1.0]))

    lower_lip_front_z = float(verts[495, 2])
    mouth_inner_cut_z = min(float(verts[455, 2]), lower_lip_front_z) - 0.0022
    eye_z_ref = float(l_eye_c[2])
    ey_ref = 0.5 * (float(l_eye_c[1]) + float(r_eye_c[1]))
    eye_x_sep = 0.5 * (abs(float(l_eye_c[0])) + abs(float(r_eye_c[0])))

    is_deep_eye_bag = (qc[:, 1] > neck_y + 0.03) & (qc[:, 2] < eye_z_ref + 0.002) & (
        ((np.linalg.norm(qc[:, :2] - l_eye_c[:2], axis=1) < 0.0118))
        | ((np.linalg.norm(qc[:, :2] - r_eye_c[:2], axis=1) < 0.0118))
    )
    is_deep_mouth_pouch = (
        (np.abs(qc[:, 0]) < 0.032)
        & (qc[:, 1] >= lower_lip_y - 0.015)
        & (qc[:, 1] <= upper_lip_y + 0.015)
        & (qc[:, 2] > eye_z_ref - 0.025)
        & (
            (fn_body[:, 2] < -0.05)
            | ((qc[:, 2] < mouth_inner_cut_z) & (fn_body[:, 2] < 0.42))
        )
    )

    q_max_abs_x = np.max(np.abs(verts[qv][:, :, 0]), axis=1)
    is_ear_quad = (
        (q_max_abs_x > rx_skull * 0.94)
        & (qc[:, 1] >= ey_ref - 0.052)
        & (qc[:, 1] <= ey_ref + 0.0185)
        & (qc[:, 2] >= eye_z_ref - 0.116)
        & (qc[:, 2] <= eye_z_ref - 0.048)
    )
    forehead_hair_y = ey_ref + 0.032
    if hat != "":
        covered_scalp = qc[:, 1] > ey_ref + 0.044
    else:
        covered_scalp = (
            (qc[:, 1] > forehead_hair_y + 0.024)
            & (qc[:, 2] < head_z_mid + 0.015)
            & (~is_ear_quad)
        )

    in_v_chest = (
        (neck_style == "open_v")
        & (qc[:, 2] > 0.00)
        & (qc[:, 1] >= v_bot_y - 0.026)
        & (qc[:, 1] <= collar_top_y + 0.015)
        & (np.abs(qc[:, 0]) < 0.048)
    )
    in_head_neck = (
        (qc[:, 1] >= collar_top_y - 0.025)
        | ((qc[:, 1] >= neck_y - 0.075) & (np.abs(qc[:, 0]) < 0.095))
    ) & (np.abs(qc[:, 0]) < shoulder_x + 0.01)

    head_mask = (~is_deep_eye_bag) & (~is_deep_mouth_pouch) & (~covered_scalp) & (in_head_neck | in_v_chest)
    head_quads = [body_quads[k] for k in np.where(head_mask)[0]]

    head_verts_edit = verts.copy()
    inner_slit_mask = (
        (np.abs(head_verts_edit[:, 0]) < 0.024)
        & (head_verts_edit[:, 1] >= mouth_y - 0.0022)
        & (head_verts_edit[:, 1] <= upper_lip_y - 0.0010)
        & (head_verts_edit[:, 2] > mouth_slit_z - 0.012)
        & (head_verts_edit[:, 2] < lower_lip_front_z - 0.0010)
    )
    x_fade = np.clip(1.0 - (head_verts_edit[inner_slit_mask, 0] / 0.024) ** 2, 0.0, 1.0)
    head_verts_edit[inner_slit_mask, 1] = (
        head_verts_edit[inner_slit_mask, 1] * (1.0 - 0.55 * x_fade) + mouth_y * (0.55 * x_fade)
    )

    head_imp = np.full(len(verts), 1.8, dtype=np.float64)
    neck_band = (verts[:, 1] >= neck_y - 0.08) & (verts[:, 1] <= ey_ref + 0.05)
    head_imp[neck_band] = 5.5
    front_face = (verts[:, 1] > neck_y + 0.01) & (verts[:, 2] > eye_z_ref - 0.025)
    head_imp[front_face] = 16.0
    features_band = (
        (verts[:, 1] > lower_lip_y - 0.014)
        & (verts[:, 1] < ey_ref + 0.032)
        & (verts[:, 2] > eye_z_ref - 0.004)
        & (np.abs(verts[:, 0]) < 0.062)
    )
    head_imp[features_band] = 40.0
    eye_lid_imp = (
        (verts[:, 2] > eye_z_ref - 0.005)
        & (
            (np.linalg.norm(verts[:, :2] - l_eye_c[:2], axis=1) < 0.025)
            | (np.linalg.norm(verts[:, :2] - r_eye_c[:2], axis=1) < 0.025)
        )
    )
    head_imp[eye_lid_imp] = 130.0
    mouth_high_imp = (
        (verts[:, 1] >= lower_lip_y - 0.007)
        & (verts[:, 1] <= upper_lip_y + 0.007)
        & (verts[:, 2] > eye_z_ref + 0.006)
        & (np.abs(verts[:, 0]) < 0.034)
    )
    head_imp[mouth_high_imp] = 220.0

    # Decimate sealed watertight head+neck mesh preserving eyelid, lip & smooth cheek/jaw fidelity
    hv, ht, hj, hw = cb.prepare_quad_group(
        head_quads, target_tris=3250, verts_override=head_verts_edit, importance=head_imp
    )

    # Gentle smoothing pass strictly on lower cheek/jaw/neck (never touches eyes, nose, lips, ears!)
    h_nbrs: List[List[int]] = [[] for _ in range(len(hv))]
    for a, b, c in ht:
        h_nbrs[a].extend((b, c))
        h_nbrs[b].extend((a, c))
        h_nbrs[c].extend((a, b))
    jaw_smooth_mask = (
        (hv[:, 1] > neck_y - 0.02)
        & (hv[:, 1] < ey_ref - 0.018)
        & ((hv[:, 1] < lower_lip_y - 0.010) | (np.abs(hv[:, 0]) > 0.028))
        & (np.abs(hv[:, 0]) < rx_skull * 0.92)
        & (hv[:, 2] > head_z_min + 0.015)
    )
    hv_sm = hv.copy()
    for vi in np.where(jaw_smooth_mask)[0]:
        nb = h_nbrs[vi]
        if nb:
            hv_sm[vi] = hv[vi] * 0.78 + hv[nb].mean(axis=0) * 0.22
    hv = hv_sm

    # Face detail UV (aligns cheeks/brows/nose/dimples with char_face_detail.png; outside maps to white 0.03,0.03)
    h_uv = np.zeros((len(hv), 2), dtype=np.float32)
    u_face = np.clip(0.5 + 0.132 * hv[:, 0] / max(eye_x_sep, 0.020), 0.02, 0.98)
    v_face = np.clip(0.365 + 0.310 * (ey_ref - hv[:, 1]) / max(ey_ref - mouth_y, 0.030), 0.02, 0.98)
    back_push = np.clip((head_z_mid + 0.005 - hv[:, 2]) / 0.030, 0.0, 1.0)
    h_uv[:, 0] = u_face * (1.0 - back_push) + 0.03 * back_push
    h_uv[:, 1] = np.maximum(v_face, back_push * 0.96)

    # Gentle cartoon AO on head/neck (under chin, neck crease, behind ears)
    under_chin_t = (
        np.clip((lower_lip_y - 0.022 - hv[:, 1]) / 0.035, 0.0, 1.0)
        * np.clip((lower_lip_front_z - 0.008 - hv[:, 2]) / 0.035, 0.0, 1.0)
    )
    neck_ao_t = np.clip((neck_y + 0.012 - hv[:, 1]) / 0.055, 0.0, 1.0)
    ear_side_ao = np.clip((np.abs(hv[:, 0]) - rx_skull * 0.85) / 0.020, 0.0, 1.0) * np.clip(
        (head_z_mid - hv[:, 2]) / 0.03, 0.0, 1.0
    )
    ao_skin = 1.0 - np.clip(under_chin_t * 0.12 + neck_ao_t * 0.10 + ear_side_ao * 0.08, 0.0, 0.22)
    h_col = np.stack([ao_skin, ao_skin * 0.985, ao_skin * 0.975, np.ones_like(ao_skin)], axis=1).astype(np.float32)

    centroids_h = (hv[ht[:, 0]] + hv[ht[:, 1]] + hv[ht[:, 2]]) / 3.0
    fn_h = np.cross(hv[ht[:, 1]] - hv[ht[:, 0]], hv[ht[:, 2]] - hv[ht[:, 0]])
    fl_h = np.linalg.norm(fn_h, axis=1, keepdims=True)
    fn_h = np.where(fl_h > 1e-10, fn_h / np.maximum(fl_h, 1e-10), np.array([0.0, 0.0, 1.0]))

    lip_mid_y = 0.5 * (upper_lip_y + lower_lip_y)
    lip_half_h = max(0.45 * (upper_lip_y - lower_lip_y), 0.0038)
    lip_z_min = mouth_slit_z + 0.0006
    dy_l = (centroids_h[:, 1] - lip_mid_y) / lip_half_h
    dx_l = centroids_h[:, 0] / 0.0165
    is_outer_lip = (dy_l * dy_l + dx_l * dx_l <= 1.0) & (centroids_h[:, 2] > lip_z_min) & (fn_h[:, 2] > 0.35)
    is_skin_h = ~is_outer_lip
    for sname, mask in (("lip", is_outer_lip), ("skin", is_skin_h)):
        idx = np.where(mask)[0]
        if len(idx) == 0:
            continue
        sub_t = ht[idx]
        used_sub = np.unique(sub_t.reshape(-1))
        rmp = np.full(len(hv), -1, dtype=np.int32)
        rmp[used_sub] = np.arange(len(used_sub), dtype=np.int32)
        cb.add_chunk(sname, hv[used_sub], rmp[sub_t], hj[used_sub], hw[used_sub], col_arr=h_col[used_sub], uv_arr=h_uv[used_sub])

    # Recessed narrow +Z lip-seal backing safely behind closed mouth slit
    seal_rows, seal_cols = 5, 9
    seal_grid = np.zeros((seal_rows, seal_cols, 3), dtype=np.float64)
    seal_x_half = 0.0160
    seal_y0 = mouth_y - 0.0016
    seal_y1 = mouth_y + 0.0016
    for ri in range(seal_rows):
        vy = seal_y0 + (float(ri) / float(seal_rows - 1)) * (seal_y1 - seal_y0)
        for ci in range(seal_cols):
            ux = 1.0 - 2.0 * float(ci) / float(seal_cols - 1)
            vx = ux * seal_x_half
            curve = max(0.0, 1.0 - (ux * ux))
            vz = mouth_slit_z - 0.0022 + 0.0012 * curve
            seal_grid[ri, ci] = [vx, vy, vz]
    cb.add_quad_grid("skin_crevice", seal_grid, thickness=0.0, rigid_bone="head")

    # Per-arm / per-hand decimation cut perpendicular to arm bone (+4.5cm overlap proximal inside sleeve)
    arm_budget = 580 if (short_sleeves or rolled_sleeves) else 480
    arm_imp = np.full(len(verts), 2.5, dtype=np.float64)
    arm_imp[np.abs(verts[:, 0]) >= hand_x - 0.018] = 11.0
    for side_s in (1.0, -1.0):
        sd_arm, on_arm_side = arm_signed_dist(qc, side_s)
        arm_mask = (~is_deep_eye_bag) & on_arm_side & (sd_arm >= -0.045)
        arm_quads = [body_quads[k] for k in np.where(arm_mask)[0]]
        cb.add_quad_group_with_weights(
            "skin",
            arm_quads,
            target_tris=arm_budget,
            importance=arm_imp,
            col_fn=lambda pts_a, nrm_a, s_s=side_s: np.stack([
                np.clip(0.90 + 0.10 * np.clip((pts_a[:, 0] * s_s - hand_x) * 2.0 + 0.5, 0.0, 1.0), 0.86, 1.0),
                np.clip(0.89 + 0.11 * np.clip((pts_a[:, 0] * s_s - hand_x) * 2.0 + 0.5, 0.0, 1.0), 0.85, 1.0),
                np.clip(0.88 + 0.12 * np.clip((pts_a[:, 0] * s_s - hand_x) * 2.0 + 0.5, 0.0, 1.0), 0.84, 1.0),
                np.ones(len(pts_a), dtype=np.float32),
            ], axis=1).astype(np.float32),
            uv_fn=lambda pts_a: np.full((len(pts_a), 2), 0.03, dtype=np.float32),
        )

    if skirt:
        calf_min_y = ankle_y + 0.005
        calf_max_y = knee_y + 0.04
        calf_mask = (qc[:, 1] >= calf_min_y) & (qc[:, 1] <= calf_max_y) & (np.abs(qc[:, 0]) < shoulder_x)
        cb.add_quad_group_with_weights(
            "skin",
            [body_quads[k] for k in np.where(calf_mask)[0]],
            target_tris=340,
            uv_fn=lambda pts_c: np.full((len(pts_c), 2), 0.03, dtype=np.float32),
        )

    # 3. SHIRT / HOODIE / COLLARS / CLOSED ROLLED CUFFS
    tqv = np.array(tights_q, dtype=np.int32)
    tqc = verts[tqv].mean(axis=1)
    pelvis_cut_y = pelvis_y + 0.012
    j_bot_y = pelvis_y - (0.11 if suit_jacket else 0.03)
    v_open_bot_y = pelvis_y + 0.44 * torso_h

    tqc_over_cut = np.zeros(len(tqc), dtype=bool)
    for side_s in (1.0, -1.0):
        sd_q, on_arm_q = arm_signed_dist(tqc, side_s)
        tqc_over_cut |= on_arm_q & (sd_q > 0.002)

    shirt_v_cut = (neck_style == "open_v") & (tqc[:, 2] > 0.025) & (tqc[:, 1] >= v_bot_y + 0.008) & (
        np.abs(tqc[:, 0]) < 0.014 * (tqc[:, 1] - v_bot_y) / max(collar_top_y - v_bot_y, 0.01) + 0.001
    )
    shirt_top_max_y = (neck_y + 0.009) if suit_jacket else (neck_y + 0.006 if neck_style == "collar" else neck_y + 0.002)

    shirt_v = verts.copy()
    shirt_imp = np.ones(len(verts), dtype=np.float64)
    untucked_hem = (not suit_jacket) and (not apron) and (not skirt) and (not vest)
    shirt_bot_y = (pelvis_cut_y - 0.005) if (vest or apron or skirt) else (pelvis_cut_y - 0.015)
    if suit_jacket:
        v_open_bot_y_s = pelvis_y + 0.42 * torso_h
        is_shirt_front = (
            (tqc[:, 1] >= v_open_bot_y_s)
            & (tqc[:, 1] <= shirt_top_max_y)
            & (tqc[:, 2] > 0.025)
            & (np.abs(tqc[:, 0]) <= 0.056 * (tqc[:, 1] - (v_open_bot_y_s - 0.01)) / max(neck_y - v_open_bot_y_s + 0.01, 0.05) + 0.012)
        )
        is_shirt_q = is_shirt_front
        shirt_tris = 260
    else:
        q_all_below_shirt_hem = np.all((verts[tqv, 1] < shirt_bot_y + 0.012) & (np.abs(verts[tqv, 0]) < shoulder_x), axis=1)
        is_shirt_q = (
            (tqc[:, 1] >= shirt_bot_y - 0.010)
            & (~q_all_below_shirt_hem)
            & (tqc[:, 1] <= shirt_top_max_y)
            & (~tqc_over_cut)
            & (~shirt_v_cut)
        )
        if vest:
            # Strip shirt torso deeply buried behind vest chest/back (keep sleeves, shoulders, V-front, collar, lower hem!)
            in_vest_open = (tqc[:, 2] > 0.01) & (tqc[:, 1] >= v_open_bot_y - 0.02) & (
                np.abs(tqc[:, 0]) < 0.058 * (tqc[:, 1] - (v_open_bot_y - 0.03)) / max(neck_y - v_open_bot_y + 0.03, 0.05) + 0.016
            )
            deep_under_vest = (
                (~in_vest_open)
                & (np.abs(tqc[:, 0]) < shoulder_x - 0.032)
                & (tqc[:, 1] > j_bot_y + 0.014)
                & (tqc[:, 1] < neck_y - 0.045)
            )
            is_shirt_q = is_shirt_q & (~deep_under_vest)
            # Recess overlapping shirt margin slightly inward so zero vest poke-through occurs
            overlap_v = (
                (shirt_v[:, 1] > j_bot_y - 0.015)
                & (shirt_v[:, 1] < neck_y - 0.015)
                & (np.abs(shirt_v[:, 0]) < shoulder_x + 0.015)
                & (
                    (shirt_v[:, 2] < 0.02)
                    | (np.abs(shirt_v[:, 0]) > 0.055 * np.clip((shirt_v[:, 1] - (v_open_bot_y - 0.03)) / max(neck_y - v_open_bot_y, 0.05), 0.0, 1.0) + 0.015)
                )
            )
            xz_r = np.maximum(np.hypot(shirt_v[:, 0], shirt_v[:, 2]), 1e-5)
            shirt_v[overlap_v, 0] -= (shirt_v[overlap_v, 0] / xz_r[overlap_v]) * 0.0075
            shirt_v[overlap_v, 2] -= (shirt_v[overlap_v, 2] / xz_r[overlap_v]) * 0.0075
        shirt_hem_snap = (
            (shirt_v[:, 1] >= shirt_bot_y - 0.028)
            & (shirt_v[:, 1] < shirt_bot_y + 0.012)
            & (np.abs(shirt_v[:, 0]) < shoulder_x)
        )
        shirt_v[shirt_hem_snap, 1] = shirt_bot_y
        shirt_imp[shirt_hem_snap] = 32.0
        shirt_tris = 740

    if not suit_jacket:
        for side_s in (1.0, -1.0):
            cut_o, cut_d, _, _ = arm_cut_planes[side_s]
            sd_v, on_arm_v = arm_signed_dist(shirt_v, side_s)
            over_mask = on_arm_v & (sd_v > 0.0)
            if np.any(over_mask):
                shirt_v[over_mask] -= sd_v[over_mask, None] * cut_d[None, :]
            near_cut = on_arm_v & (np.abs(sd_v) < 0.030)
            shirt_imp[near_cut] = 32.0
    if untucked_hem:
        hem_band = (shirt_v[:, 1] <= shirt_bot_y + 0.030) & (shirt_v[:, 1] >= shirt_bot_y - 0.005) & (np.abs(shirt_v[:, 0]) < shoulder_x)
        hb_r = np.maximum(np.hypot(shirt_v[hem_band, 0], shirt_v[hem_band, 2]), 1e-4)
        hb_t = np.clip((shirt_bot_y + 0.030 - shirt_v[hem_band, 1]) / 0.035, 0.0, 1.0)
        shirt_v[hem_band, 0] += (shirt_v[hem_band, 0] / hb_r) * (0.005 * hb_t)
        shirt_v[hem_band, 2] += (shirt_v[hem_band, 2] / hb_r) * (0.005 * hb_t)

    shirt_imp[(verts[:, 1] >= v_bot_y - 0.01) & (verts[:, 1] <= neck_y + 0.02) & (np.abs(verts[:, 0]) < 0.09)] = 16.0
    shirt_ease = 0.010 if neck_style == "hoodie" else (0.003 if suit_jacket else 0.0065)

    def shirt_ao_fn(pts_s: np.ndarray, _nrm: np.ndarray) -> np.ndarray:
        armpit = np.clip(1.0 - np.abs(pts_s[:, 1] - (spine3_y + 0.02)) / 0.07, 0.0, 1.0) * np.clip(
            (np.abs(pts_s[:, 0]) - (shoulder_x - 0.045)) / 0.035, 0.0, 1.0
        ) * np.clip(1.0 - (pts_s[:, 2] + 0.02) / 0.08, 0.0, 1.0)
        hem_ao = np.clip((pelvis_cut_y + 0.008 - pts_s[:, 1]) / 0.032, 0.0, 1.0) * 0.10 if untucked_hem else 0.0
        sh = 1.0 - np.clip(armpit * 0.12 + hem_ao, 0.0, 0.18)
        return np.stack([sh, sh, sh, np.ones_like(sh)], axis=1).astype(np.float32)

    cb.add_quad_group_with_weights(
        "shirt",
        [tights_q[k] for k in np.where(is_shirt_q)[0]],
        target_tris=shirt_tris,
        offset_normal=shirt_ease,
        verts_override=shirt_v,
        importance=shirt_imp,
        col_fn=shirt_ao_fn,
    )

    if suit_jacket:
        for side_s, suf in ((1.0, "l"), (-1.0, "r")):
            j_el = joints_pos[f"lowerarm_{suf}"]
            j_ha = joints_pos[f"hand_{suf}"]
            ax = j_ha - j_el
            flen = float(np.linalg.norm(ax))
            ax /= max(flen, 1e-6)
            c0 = j_el + ax * (0.85 * flen)
            sd_pts = np.sum((tights_pts - c0[None, :]) * ax[None, :], axis=1)
            arm_c = tights_pts[(tights_pts[:, 0] * side_s > shoulder_x + 0.01) & (np.abs(sd_pts) < 0.024)]
            if len(arm_c) > 4:
                rel = arm_c - c0[None, :]
                axial = np.sum(rel * ax[None, :], axis=1)[:, None] * ax[None, :]
                perp = rel - axial
                cuff_r = float(np.max(np.linalg.norm(perp, axis=1))) * 1.12 + 0.004
                cuff_r = max(0.034, min(0.046, cuff_r))
                cb.add_tube("shirt", [
                    (c0 - ax * 0.024).tolist(),
                    (c0 + ax * 0.008).tolist(),
                ], [cuff_r, cuff_r * 0.96], rings=14, cap=False, rigid_bone=f"lowerarm_{suf}")

    baked_shirt_pts = (
        np.concatenate([c[0] for c in cb.surfaces["shirt"]], axis=0)
        if "shirt" in cb.surfaces
        else torso_core_pts
    )

    def sample_neck_ring_pt(th_rad: float, y_abs: float, radial_bias: float, neck_cz: float) -> np.ndarray:
        band = torso_core_pts[
            (np.abs(torso_core_pts[:, 1] - y_abs) < 0.014)
            & (np.hypot(torso_core_pts[:, 0], torso_core_pts[:, 2] - neck_cz) < 0.080)
        ]
        if len(band) < 6:
            band = body_pts[
                (np.abs(body_pts[:, 1] - y_abs) < 0.014)
                & (np.hypot(body_pts[:, 0], body_pts[:, 2] - neck_cz) < 0.080)
            ]
        dir_x, dir_z = math.sin(th_rad), math.cos(th_rad)
        r_surf = 0.062
        if len(band) > 0:
            dx_b = band[:, 0]
            dz_b = band[:, 2] - neck_cz
            ang_b = np.arctan2(dx_b, dz_b)
            d_ang = np.abs(np.arctan2(np.sin(ang_b - th_rad), np.cos(ang_b - th_rad)))
            sub_b = band[d_ang < 0.42]
            if len(sub_b) == 0:
                sub_b = band[d_ang < 0.78]
            if len(sub_b) > 0:
                proj = sub_b[:, 0] * dir_x + (sub_b[:, 2] - neck_cz) * dir_z
                r_surf = min(0.076, max(0.052, float(np.percentile(proj, 85))))
        r_tot = r_surf + radial_bias
        return np.array([dir_x * r_tot, y_abs, neck_cz + dir_z * r_tot], dtype=np.float64)

    if neck_style == "open_v":
        neck_cz = 0.5 * (query_front_z(0.0, neck_y + 0.012, 0.0) + query_back_z(0.0, neck_y + 0.012, 0.0))
        c_segs = 23
        th0, th1 = math.radians(10.0), math.radians(350.0)
        polo_grid = np.zeros((3, c_segs, 3), dtype=np.float64)
        for ci in range(c_segs):
            th = th0 + (float(ci) / float(c_segs - 1)) * (th1 - th0)
            frontness = max(0.0, math.cos(th))
            polo_grid[0, ci] = sample_neck_ring_pt(th, neck_y + 0.008, shirt_ease + 0.0005, neck_cz)
            polo_grid[1, ci] = sample_neck_ring_pt(th, neck_y + 0.021, shirt_ease + 0.0055, neck_cz)
            y_outer = (neck_y - 0.003) - 0.015 * frontness
            p_out = sample_neck_ring_pt(th, y_outer, shirt_ease + 0.0080 + 0.0015 * frontness, neck_cz)
            polo_grid[2, ci] = push_over_surface(p_out, baked_shirt_pts, pad_f=0.0036, pad_b=0.0036, pad_top=0.0040)
        cb.add_quad_grid("shirt", polo_grid, thickness=0.0028)

        for side_s in (-1.0, 1.0):
            lap_v = np.zeros((6, 3, 3), dtype=np.float64)
            tip_pt = polo_grid[2, 0 if side_s > 0.0 else (c_segs - 1)]
            top_x = float(abs(tip_pt[0]))
            top_y = float(tip_pt[1]) + 0.006
            for ri in range(6):
                u = float(ri) / 5.0
                yl = (v_bot_y - 0.012) + u * (top_y - (v_bot_y - 0.012))
                xl_in = side_s * (-0.005 + u * max(0.010, top_x))
                xl_out = xl_in + side_s * (0.016 + u * 0.008)
                p_i = push_over_surface(np.array([xl_in, yl, query_front_z(xl_in, yl, shirt_ease + 0.0046)]), baked_shirt_pts, pad_f=0.0044)
                p_o = push_over_surface(np.array([xl_out, yl, query_front_z(xl_out, yl, shirt_ease + 0.0038)]), baked_shirt_pts, pad_f=0.0036)
                lap_v[ri, 0] = p_i
                lap_v[ri, 1] = 0.5 * (p_i + p_o) + np.array([0.0, 0.0, 0.0014])
                lap_v[ri, 2] = p_o
            if side_s > 0.0:
                lap_v = lap_v[:, ::-1, :]
            cb.add_quad_grid("shirt", lap_v, thickness=0.0026)
    elif neck_style == "collar":
        neck_cz = 0.5 * (query_front_z(0.0, neck_y + 0.012, 0.0) + query_back_z(0.0, neck_y + 0.012, 0.0))
        c_segs = 21
        col_grid = np.zeros((3, c_segs, 3), dtype=np.float64)
        col_r_bias = 0.0010 if suit_jacket else shirt_ease + 0.0025
        col_y0 = (neck_y + 0.001) if suit_jacket else (neck_y - 0.006)
        for ci in range(c_segs):
            th = (2.0 * math.pi * float(ci)) / float(c_segs - 1)
            col_grid[0, ci] = sample_neck_ring_pt(th, col_y0, col_r_bias + (0.0010 if suit_jacket else 0.0035), neck_cz)
            col_grid[1, ci] = sample_neck_ring_pt(th, neck_y + 0.013, col_r_bias + 0.0020, neck_cz)
            col_grid[2, ci] = sample_neck_ring_pt(th, neck_y + 0.026, col_r_bias, neck_cz)
        cb.add_quad_grid("shirt", col_grid, thickness=0.0025)
    elif neck_style == "crew":
        cb.add_lathe_pleated("shirt", np.array([0.0, neck_y - 0.020, 0.012]), [
            (0.070, 0.0, 0.0), (0.064, 0.020, 0.0)
        ], sx=1.03, sz=1.05, segs=20, pleat_amp=0.0)
    elif neck_style == "hoodie":
        cb.add_ellipsoid("shirt", np.array([0.0, neck_y - 0.022, -0.030]), (0.110, 0.046, 0.076), rings=6, segs=16)
        hz = query_front_z(0.024, neck_y - 0.03, 0.016)
        for side_s in (-1.0, 1.0):
            cb.add_tube("hat", [
                [side_s * 0.024, neck_y - 0.022, hz],
                [side_s * 0.026, neck_y - 0.090, hz + 0.016],
                [side_s * 0.028, neck_y - 0.160, hz + 0.018],
            ], [0.0038, 0.0034, 0.0032], rings=6)

    # Flush directional elliptical sleeve cuffs with inner folded lip (ZERO hollow wrist gap!)
    if not suit_jacket:
        for side_s in (1.0, -1.0):
            cut_o, ax, bone_a, _ = arm_cut_planes[side_s]
            sd_pts = np.sum((tights_pts - cut_o[None, :]) * ax[None, :], axis=1)
            base_mask = (tights_pts[:, 0] * side_s > shoulder_x + 0.01) & (np.linalg.norm(tights_pts - cut_o[None, :], axis=1) < 0.082)
            arm_pts = tights_pts[base_mask & (np.abs(sd_pts) < 0.024)]
            if len(arm_pts) < 10:
                arm_pts = tights_pts[base_mask & (np.abs(sd_pts) < 0.036)]
            if len(arm_pts) > 4:
                rel = arm_pts - cut_o[None, :]
                axial = np.sum(rel * ax[None, :], axis=1)
                perp = rel - axial[:, None] * ax[None, :]
                ref_up = np.array([0.0, 0.0, 1.0], dtype=np.float64)
                if abs(float(np.dot(ax, ref_up))) > 0.9:
                    ref_up = np.array([0.0, 1.0, 0.0], dtype=np.float64)
                e1 = np.cross(ax, ref_up)
                e1 /= max(float(np.linalg.norm(e1)), 1e-6)
                e2 = np.cross(ax, e1)
                e2 /= max(float(np.linalg.norm(e2)), 1e-6)
                p1 = np.sum(perp * e1[None, :], axis=1)
                p2 = np.sum(perp * e2[None, :], axis=1)
                p_ang = np.arctan2(p2, p1)
                p_rad = np.hypot(p1, p2)
                med_r = float(np.median(p_rad))
                n_sec = 16
                raw_sec = np.empty(n_sec, dtype=np.float64)
                for si in range(n_sec):
                    th_s = (2.0 * math.pi * si) / n_sec
                    da = np.abs(np.arctan2(np.sin(p_ang - th_s), np.cos(p_ang - th_s)))
                    cand = p_rad[da < 0.65]
                    raw_sec[si] = float(np.percentile(cand, 75)) if len(cand) > 0 else med_r
                sm_sec = np.array([
                    0.25 * raw_sec[(si - 1) % n_sec] + 0.50 * raw_sec[si] + 0.25 * raw_sec[(si + 1) % n_sec]
                    for si in range(n_sec)
                ], dtype=np.float64)
                min_clamp = 0.038 if (short_sleeves or rolled_sleeves) else 0.031
                max_clamp = 0.062 if (short_sleeves or rolled_sleeves) else 0.046
                sm_sec = np.clip(sm_sec, min_clamp, max_clamp)

                roll_b = shirt_ease + (0.0055 if rolled_sleeves else 0.0032)
                cuff_rows = [
                    (-0.024, shirt_ease + 0.0018, 0.98),
                    (-0.011, roll_b, 1.00),
                    (0.003, roll_b * 0.72, 0.96),
                    (0.014, -0.0045, 0.84),  # Tucks smoothly inside skin forearm -> zero gap!
                ]
                cuff_grid = np.zeros((len(cuff_rows), n_sec + 1, 3), dtype=np.float64)
                cuff_col = np.ones((len(cuff_rows), n_sec + 1, 4), dtype=np.float32)
                for ri, (s_ax, r_add, col_sh) in enumerate(cuff_rows):
                    c_ctr = cut_o + ax * s_ax
                    cuff_col[ri, :, :3] = col_sh
                    for si in range(n_sec + 1):
                        si_w = si % n_sec
                        th_s = (2.0 * math.pi * si_w) / n_sec
                        dir_r = math.cos(th_s) * e1 + math.sin(th_s) * e2
                        rr = max(0.016, float(sm_sec[si_w]) + r_add)
                        cuff_grid[ri, si] = c_ctr + dir_r * rr
                v0, v1, v2 = cuff_grid[0, 0], cuff_grid[0, 1], cuff_grid[1, 0]
                if float(np.dot(np.cross(v2 - v0, v1 - v0), v0 - cut_o)) < 0.0:
                    cuff_grid = cuff_grid[::-1, :, :]
                    cuff_col = cuff_col[::-1, :, :]
                cb.add_quad_grid("shirt", cuff_grid, thickness=0.0, rigid_bone=None, col_grid=cuff_col)

    # Tie seated cleanly forward of white shirt + sculpted knot at collar
    if tie:
        tie_knot = push_over_surface(np.array([0.0, neck_y + 0.003, query_front_z(0.0, neck_y, 0.012)]), baked_shirt_pts, pad_f=0.008)
        cb.add_ellipsoid("tie", tie_knot, (0.014, 0.015, 0.009), rings=5, segs=10)
        tie_pts = [
            tie_knot - np.array([0.0, 0.010, 0.001]),
            push_over_surface(np.array([0.0, neck_y - 0.080, query_front_z(0.0, neck_y - 0.080, 0.013)]), baked_shirt_pts, pad_f=0.008),
            push_over_surface(np.array([0.0, neck_y - 0.195, query_front_z(0.0, neck_y - 0.195, 0.013)]), baked_shirt_pts, pad_f=0.008),
            push_over_surface(np.array([0.0, neck_y - 0.340, query_front_z(0.0, neck_y - 0.340, 0.013)]), baked_shirt_pts, pad_f=0.008),
        ]
        cb.add_tube("tie", [p.tolist() for p in tie_pts], [0.011, 0.013, 0.018, 0.007], rings=6)

    # 4. TAILORED PANTS OR SKIRT
    if skirt:
        sk_q = mh.faces_by_g["helper-skirt"]
        skqv = np.array(sk_q, dtype=np.int32)
        skqc = verts[skqv].mean(axis=1)
        sk_verts = verts.copy()
        sk_used = np.unique(skqv.reshape(-1))
        skirt_top_y = pelvis_y + 0.025
        skirt_bot_y = knee_y + 0.02
        skirt_span = max(skirt_top_y - skirt_bot_y, 0.25)
        for vi in sk_used:
            p = sk_verts[vi]
            th = math.atan2(p[2], p[0])
            t_down = max(0.0, (skirt_top_y - p[1]) / skirt_span)
            pleat = math.cos(th * 14.0) * 0.006 * t_down
            tuck = -0.008 * max(0.0, 1.0 - t_down * 5.0)
            rn = math.hypot(p[0], p[2])
            if rn > 1e-4:
                sk_verts[vi, 0] += (p[0] / rn) * (0.004 + pleat + tuck)
                sk_verts[vi, 2] += (p[2] / rn) * (0.004 + pleat + tuck)
            if skirt_bot_y - 0.020 <= sk_verts[vi, 1] < skirt_bot_y + 0.015:
                sk_verts[vi, 1] = skirt_bot_y
        sk_keep = [sk_q[k] for k in np.where((skqc[:, 1] >= skirt_bot_y - 0.008) & (skqc[:, 1] <= skirt_top_y))[0]]
        cb.add_quad_group_with_weights("pants", sk_keep, target_tris=460, verts_override=sk_verts)
    else:
        p_mask = (tqc[:, 1] >= ankle_y - 0.005) & (tqc[:, 1] <= pelvis_cut_y + 0.03)
        p_verts = verts.copy()
        if untucked_hem or vest or suit_jacket:
            tuck_bot_y = min(pelvis_cut_y - 0.045, j_bot_y - 0.045)
            cov_p = (p_verts[:, 1] >= tuck_bot_y) & (np.abs(p_verts[:, 0]) < shoulder_x + 0.02)
            pr = np.maximum(np.hypot(p_verts[cov_p, 0], p_verts[cov_p, 2]), 1e-4)
            pt = np.clip((p_verts[cov_p, 1] - tuck_bot_y) / 0.055, 0.0, 1.0)
            p_verts[cov_p, 0] -= (p_verts[cov_p, 0] / pr) * (0.015 * pt)
            p_verts[cov_p, 2] -= (p_verts[cov_p, 2] / pr) * (0.015 * pt)
        cb.add_quad_group_with_weights(
            "pants",
            [tights_q[k] for k in np.where(p_mask)[0]],
            target_tris=700,
            offset_normal=0.010,
            verts_override=p_verts,
            col_fn=lambda pts_p, _n: np.stack([
                np.clip(1.0 - np.clip((pelvis_cut_y + 0.01 - pts_p[:, 1]) / 0.14, 0.0, 1.0) * 0.06, 0.90, 1.0),
                np.clip(1.0 - np.clip((pelvis_cut_y + 0.01 - pts_p[:, 1]) / 0.14, 0.0, 1.0) * 0.06, 0.90, 1.0),
                np.clip(1.0 - np.clip((pelvis_cut_y + 0.01 - pts_p[:, 1]) / 0.14, 0.0, 1.0) * 0.06, 0.90, 1.0),
                np.ones(len(pts_p), dtype=np.float32),
            ], axis=1).astype(np.float32),
        )

    # 5. TAILORED VEST / SUIT BLAZER (curved smooth armhole & V-line, zero shoulder spikes or shirt clipping!)
    if vest or suit_jacket:
        v_open = (tqc[:, 2] > 0.02) & (tqc[:, 1] >= v_open_bot_y) & (
            np.abs(tqc[:, 0]) < 0.044 * (tqc[:, 1] - (v_open_bot_y - 0.03)) / max(neck_y - v_open_bot_y + 0.03, 0.05) + 0.010
        )
        jacket_v = verts.copy()
        jacket_imp = np.ones(len(verts), dtype=np.float64)
        jacket_over = np.zeros(len(tqc), dtype=bool)
        if suit_jacket:
            flare_idx = np.unique(tqv)
            for vi in flare_idx:
                p = jacket_v[vi]
                if p[1] < pelvis_y + 0.05 and abs(p[0]) < shoulder_x + 0.02:
                    t = min(1.0, max(0.0, (pelvis_y + 0.05 - p[1]) / 0.16))
                    rn = math.hypot(p[0], p[2])
                    if rn > 1e-4:
                        jacket_v[vi, 0] += (p[0] / rn) * (0.018 * t)
                        jacket_v[vi, 2] += (p[2] / rn) * (0.018 * t)
            for side_s, suf in ((1.0, "l"), (-1.0, "r")):
                j_el = joints_pos[f"lowerarm_{suf}"]
                j_ha = joints_pos[f"hand_{suf}"]
                jd = j_ha - j_el
                jlen = float(np.linalg.norm(jd))
                jd /= max(jlen, 1e-6)
                j_cut = j_el + jd * (0.78 * jlen)
                sd_jq = np.sum((tqc - j_cut[None, :]) * jd[None, :], axis=1)
                on_arm_jq = (tqc[:, 0] * side_s > shoulder_x + 0.01) & (tqc[:, 1] < neck_y + 0.02)
                jacket_over |= on_arm_jq & (sd_jq > 0.002)
                sd_jv = np.sum((jacket_v - j_cut[None, :]) * jd[None, :], axis=1)
                on_arm_jv = (jacket_v[:, 0] * side_s > shoulder_x + 0.01) & (jacket_v[:, 1] < neck_y + 0.02)
                over_jv = on_arm_jv & (sd_jv > 0.0)
                if np.any(over_jv):
                    jacket_v[over_jv] -= sd_jv[over_jv, None] * jd[None, :]
                jacket_imp[on_arm_jv & (np.abs(sd_jv) < 0.03)] = 28.0
        else:
            # Smooth curved vest armhole & flat straight bottom hem (zero shoulder wings or bottom sawteeth!)
            arm_mid_y = neck_y - 0.105
            def armhole_xlim(yv: np.ndarray) -> np.ndarray:
                t_a = np.clip((yv - arm_mid_y) / 0.115, -1.0, 1.0)
                return shoulder_x - 0.024 + 0.022 * (t_a * t_a)
            arm_lim_q = armhole_xlim(tqc[:, 1])
            jacket_over = np.abs(tqc[:, 0]) > arm_lim_q
            arm_lim_v = armhole_xlim(jacket_v[:, 1])
            over_arm_v = (np.abs(jacket_v[:, 0]) > arm_lim_v) & (jacket_v[:, 1] >= j_bot_y - 0.02) & (jacket_v[:, 1] <= neck_y + 0.02)
            jacket_v[over_arm_v, 0] = np.sign(jacket_v[over_arm_v, 0]) * arm_lim_v[over_arm_v]
            near_arm_v = (np.abs(np.abs(jacket_v[:, 0]) - arm_lim_v) < 0.025) & (jacket_v[:, 1] >= j_bot_y - 0.02)
            jacket_imp[near_arm_v] = 24.0

        q_all_below_vest = np.all((verts[tqv, 1] < j_bot_y + 0.014) & (np.abs(verts[tqv, 0]) < shoulder_x + 0.02), axis=1)
        bot_snap = (
            (jacket_v[:, 1] >= j_bot_y - 0.035)
            & (jacket_v[:, 1] < j_bot_y + 0.014)
            & (np.abs(jacket_v[:, 0]) < shoulder_x + 0.02)
        )
        jacket_v[bot_snap, 1] = j_bot_y
        jacket_imp[bot_snap] = 32.0

        # Clamp vest V-border vertices cleanly onto straight diagonal line
        v_border_v = (jacket_v[:, 2] > 0.02) & (jacket_v[:, 1] >= v_open_bot_y - 0.01) & (jacket_v[:, 1] <= neck_y + 0.01) & (np.abs(jacket_v[:, 0]) < 0.075)
        vx_edge = 0.010 + 0.044 * np.clip((jacket_v[v_border_v, 1] - (v_open_bot_y - 0.03)) / max(neck_y - v_open_bot_y + 0.03, 0.05), 0.0, 1.0)
        too_in = np.abs(jacket_v[v_border_v, 0]) < vx_edge
        idx_vb = np.where(v_border_v)[0][too_in]
        jacket_v[idx_vb, 0] = np.where(jacket_v[idx_vb, 0] >= 0.0, 1.0, -1.0) * vx_edge[too_in]
        jacket_imp[idx_vb] = 28.0

        vest_mask = (tqc[:, 1] >= j_bot_y - 0.008) & (~q_all_below_vest) & (tqc[:, 1] <= neck_y + 0.004) & (~jacket_over) & (~v_open)
        vv, vt, vj, vw = cb.prepare_quad_group(
            [tights_q[k] for k in np.where(vest_mask)[0]],
            target_tris=640 if suit_jacket else 410,
            offset_normal=0.018 if suit_jacket else 0.014,
            verts_override=jacket_v,
            importance=jacket_imp,
        )
        if len(vt) > 0:
            baked_pants_pts = np.concatenate([c[0] for c in cb.surfaces["pants"]], axis=0) if "pants" in cb.surfaces else torso_core_pts
            under_pts = np.concatenate([
                baked_shirt_pts[baked_shirt_pts[:, 1] <= neck_y + 0.002],
                baked_pants_pts[baked_pants_pts[:, 1] >= j_bot_y - 0.05],
            ], axis=0)
            if len(under_pts) > 0:
                vn = compute_smooth_normals(vv, vt)
                min_clear = 0.0155
                for vi in range(len(vv)):
                    p = vv[vi]
                    d2 = np.sum((under_pts - p[None, :]) ** 2, axis=1)
                    d_min = math.sqrt(float(d2.min()))
                    if d_min < min_clear:
                        c_dir = np.array([p[0], 0.0, p[2]], dtype=np.float64)
                        cn = np.linalg.norm(c_dir)
                        out = (c_dir / cn) if cn > 1e-4 else vn[vi]
                        if float(np.dot(out, vn[vi])) < 0.0:
                            out = vn[vi]
                        vv[vi] += out * (min_clear + 0.0005 - d_min)
            hem_s = np.clip((vv[:, 1] - j_bot_y) / 0.04, 0.0, 1.0)
            sh_v = 0.88 + 0.12 * hem_s
            v_col = np.stack([sh_v, sh_v, sh_v, np.ones_like(sh_v)], axis=1).astype(np.float32)
            cb.add_chunk("vest", vv, vt, vj, vw, col_arr=v_col)

        # Wide flat tailored blazer/vest lapel trims overlapping V-edge cleanly over shirt + vest
        baked_vest_pts = np.concatenate([c[0] for c in cb.surfaces["vest"]], axis=0) if "vest" in cb.surfaces else torso_core_pts
        lap_ref_pts = np.concatenate([baked_vest_pts, baked_shirt_pts[baked_shirt_pts[:, 1] <= neck_y + 0.002]], axis=0)
        for side_s in (-1.0, 1.0):
            lap_grid = np.zeros((6, 3, 3), dtype=np.float64)
            for ri in range(6):
                u = float(ri) / 5.0
                yl = (v_open_bot_y - 0.016) + u * (neck_y - v_open_bot_y + 0.016)
                xl_in = side_s * (-0.005 + u * 0.048)
                xl_out = xl_in + side_s * (0.018 + u * 0.022)
                p_in = push_over_surface(np.array([xl_in, yl, query_front_z(xl_in, yl, 0.022)], dtype=np.float64), lap_ref_pts, pad_f=0.0038, exclude_collar=True)
                p_out = push_over_surface(np.array([xl_out, yl, query_front_z(xl_out, yl, 0.021)], dtype=np.float64), lap_ref_pts, pad_f=0.0032, exclude_collar=True)
                lap_grid[ri, 0] = p_in
                lap_grid[ri, 1] = 0.5 * (p_in + p_out) + np.array([0.0, 0.0, 0.0020])
                lap_grid[ri, 2] = p_out
            if side_s > 0.0:
                lap_grid = lap_grid[:, ::-1, :]
            cb.add_quad_grid("vest", lap_grid, thickness=0.0038)

        if suit_jacket:
            neck_cz_s = 0.5 * (query_front_z(0.0, neck_y + 0.012, 0.0) + query_back_z(0.0, neck_y + 0.012, 0.0))
            sc_segs = 19
            sc_grid = np.zeros((2, sc_segs, 3), dtype=np.float64)
            for ci in range(sc_segs):
                th = math.radians(16.0 + (328.0 * float(ci) / float(sc_segs - 1)))
                sc_grid[0, ci] = sample_neck_ring_pt(th, neck_y - 0.008, 0.019, neck_cz_s)
                sc_grid[1, ci] = sample_neck_ring_pt(th, neck_y + 0.014, 0.010, neck_cz_s)
            cb.add_quad_grid("vest", sc_grid, thickness=0.0042)
            for by in (v_open_bot_y - 0.045, v_open_bot_y - 0.130):
                bz = push_over_surface(np.array([0.0, by, query_front_z(0.0, by, 0.023)]), baked_vest_pts, pad_f=0.0032, exclude_collar=True)
                cb.add_ellipsoid("shoes", bz, (0.0060, 0.0060, 0.0030), rings=4, segs=8)

    # Gather ALL actual baked torso clothing vertices (shirt + vest) so aprons never poke through decimated triangles!
    cloth_chunks: List[np.ndarray] = []
    for _ck in ("shirt", "vest"):
        if _ck in cb.surfaces:
            for chunk_t in cb.surfaces[_ck]:
                cloth_chunks.append(chunk_t[0])
    cloth_verts = np.concatenate(cloth_chunks, axis=0) if cloth_chunks else torso_core_pts

    # 6. SHOES FROM FOOT SILHOUETTE
    for foot_bone, sign_x in (("foot_l", 1.0), ("foot_r", -1.0)):
        fp = tights_pts[(tights_pts[:, 1] <= ankle_y + 0.025) & (tights_pts[:, 0] * sign_x > 0.04)]
        if len(fp) > 5:
            fmin, fmax = fp.min(axis=0), fp.max(axis=0)
            fc = (fmin + fmax) * 0.5
            rx_s = max(0.046, (fmax[0] - fmin[0]) * 0.52)
            rz_s = max(0.112, (fmax[2] - fmin[2]) * 0.52)
            cb.add_ellipsoid("shoes", np.array([fc[0], 0.042, fc[2] + 0.006]), (rx_s, 0.040, rz_s), rings=6, segs=14, rigid_bone=foot_bone)
            sole_mat = "hat" if shoe_style == "sneaker_white" else "shoes"
            cb.add_ellipsoid(sole_mat, np.array([fc[0], 0.014, fc[2] + 0.006]), (rx_s * 1.05, 0.014, rz_s * 1.04), rings=4, segs=12, rigid_bone=foot_bone)

    # 7. TAILORED BIB APRON (smooth parametric apron skirt, layered belt over skirt/bib, flush outward-normal pocket!)
    if apron:
        waist_y = pelvis_y + 0.065
        apron_bot_y = knee_y + (0.38 if skirt else 0.28) * (pelvis_y - knee_y)
        bib_top_y = waist_y + 0.53 * (neck_y - waist_y)
        bib_half_top = 0.090
        bib_half_waist = 0.145

        pants_verts_ap = (
            np.concatenate([c[0] for c in cb.surfaces["pants"]], axis=0)
            if "pants" in cb.surfaces
            else torso_core_pts
        )
        under_ap_pts = np.concatenate([cloth_verts, pants_verts_ap], axis=0)
        under_ap_pts = under_ap_pts[(under_ap_pts[:, 1] >= apron_bot_y - 0.05) & (under_ap_pts[:, 1] <= waist_y + 0.05)]

        # Parametric apron skirt grid (ri=bottom..top, ci=+110 deg .. -110 deg -> outward +Z winding!)
        sk_rows, sk_cols = 9, 17
        ap_skirt_grid = np.zeros((sk_rows, sk_cols, 3), dtype=np.float64)
        ap_skirt_col = np.ones((sk_rows, sk_cols, 4), dtype=np.float32)
        ap_base_clear = 0.0135 if skirt else 0.0120
        for ri in range(sk_rows):
            vr = float(ri) / float(sk_rows - 1)
            ys = apron_bot_y + vr * (waist_y + 0.002 - apron_bot_y)
            ring_pts = under_ap_pts[np.abs(under_ap_pts[:, 1] - ys) < 0.030]
            if len(ring_pts) < 12:
                ring_pts = tights_pts[np.abs(tights_pts[:, 1] - ys) < 0.035]
            flare_extra = (1.0 - vr) * (0.014 if skirt else 0.009)
            for ci in range(sk_cols):
                ur = 1.0 - 2.0 * float(ci) / float(sk_cols - 1)  # +1 -> -1 (+X -> -X) for +Z outward normal
                ang = math.radians(ur * 108.0)
                dir_x, dir_z = math.sin(ang), math.cos(ang)
                proj_r = ring_pts[:, 0] * dir_x + ring_pts[:, 2] * dir_z
                align = proj_r / np.maximum(np.hypot(ring_pts[:, 0], ring_pts[:, 2]), 1e-5)
                cand_r = proj_r[align > 0.80]
                rr_surf = float(np.percentile(cand_r, 94)) if len(cand_r) > 0 else 0.145
                fold = math.cos(ang * 5.0) * 0.0026 * (1.0 - 0.6 * vr)
                rr = rr_surf + ap_base_clear + flare_extra + fold
                ap_skirt_grid[ri, ci] = [dir_x * rr, ys, dir_z * rr]
                sh_fold = 0.96 + 0.04 * math.cos(ang * 5.0) - (0.04 * (1.0 - vr))
                ap_skirt_col[ri, ci, :3] = max(0.89, min(1.0, sh_fold))
        # Smooth skirt surface softly & verify clearance over pants/skirt underneath
        for _ in range(2):
            sm_sk = ap_skirt_grid.copy()
            sm_sk[:, 1:-1] = 0.24 * ap_skirt_grid[:, :-2] + 0.52 * ap_skirt_grid[:, 1:-1] + 0.24 * ap_skirt_grid[:, 2:]
            sm_sk[1:-1, :] = 0.20 * sm_sk[:-2, :] + 0.60 * sm_sk[1:-1, :] + 0.20 * sm_sk[2:, :]
            ap_skirt_grid = sm_sk
        for ri in range(sk_rows):
            for ci in range(sk_cols):
                p = ap_skirt_grid[ri, ci]
                d2 = np.sum((under_ap_pts - p[None, :]) ** 2, axis=1)
                d_min = math.sqrt(float(d2.min()))
                if d_min < 0.0095:
                    rn = max(math.hypot(p[0], p[2]), 1e-4)
                    ap_skirt_grid[ri, ci, 0] += (p[0] / rn) * (0.0105 - d_min)
                    ap_skirt_grid[ri, ci, 2] += (p[2] / rn) * (0.0105 - d_min)
        cb.add_quad_grid("apron", ap_skirt_grid, thickness=0.0030, col_grid=ap_skirt_col)
        ap_skirt_pts = ap_skirt_grid.reshape(-1, 3)

        # Smooth curved bib (+X -> -X col order for outward +Z winding!), tucked cleanly behind waist belt
        rows_b, cols_b = 8, 9
        bib_grid = np.zeros((rows_b, cols_b, 3), dtype=np.float64)
        bib_col = np.ones((rows_b, cols_b, 4), dtype=np.float32)
        bib_y_bot = waist_y - 0.008
        for ri in range(rows_b):
            vr = float(ri) / float(rows_b - 1)
            yb = bib_y_bot + vr * (bib_top_y - bib_y_bot)
            half_w = bib_half_waist + vr * (bib_half_top - bib_half_waist)
            bib_col[ri, :, :3] = 0.94 + 0.06 * math.sin(vr * math.pi)
            for ci in range(cols_b):
                ur = 1.0 - 2.0 * float(ci) / float(cols_b - 1)
                xb = ur * half_w
                zb = query_front_z(xb, yb, 0.0125)
                bib_grid[ri, ci] = push_over_surface(np.array([xb, yb, zb]), cloth_verts, pad_f=0.0068, exclude_collar=True)
        cb.add_quad_grid("apron", bib_grid, thickness=0.0036, col_grid=bib_col)
        bib_pts = bib_grid.reshape(-1, 3)

        # Waist tie belt strictly OUTSIDE cloth_verts + ap_skirt_pts + bib_pts (+back tie knot)
        belt_ref_pts = np.concatenate([cloth_verts, ap_skirt_pts, bib_pts], axis=0)
        w_cols = 23
        w_grid = np.zeros((2, w_cols, 3), dtype=np.float64)
        waist_ring = belt_ref_pts[np.abs(belt_ref_pts[:, 1] - waist_y) < 0.022]
        if len(waist_ring) < 12:
            waist_ring = torso_core_pts[np.abs(torso_core_pts[:, 1] - waist_y) < 0.020]
        for ci in range(w_cols):
            ang = math.radians(168.0 - 336.0 * float(ci) / float(w_cols - 1))  # +168 -> -168 (+X -> -X outward)
            dir_v = np.array([math.sin(ang), math.cos(ang)], dtype=np.float64)
            proj_r = waist_ring[:, 0] * dir_v[0] + waist_ring[:, 2] * dir_v[1]
            align = proj_r / np.maximum(np.hypot(waist_ring[:, 0], waist_ring[:, 2]), 1e-5)
            cand_r = proj_r[align > 0.85]
            rr = (float(np.percentile(cand_r, 96)) if len(cand_r) > 0 else 0.145) + 0.0045
            wx, wz = dir_v[0] * rr, dir_v[1] * rr
            w_grid[0, ci] = push_over_surface(np.array([wx, waist_y - 0.015, wz]), belt_ref_pts, pad_f=0.0050, pad_b=0.0050, exclude_collar=True)
            w_grid[1, ci] = push_over_surface(np.array([wx, waist_y + 0.015, wz]), belt_ref_pts, pad_f=0.0050, pad_b=0.0050, exclude_collar=True)
        w_col = np.ones((2, w_cols, 4), dtype=np.float32) * np.array([0.96, 0.96, 0.96, 1.0], dtype=np.float32)
        cb.add_quad_grid("apron", w_grid, thickness=0.0036, col_grid=w_col)
        back_knot_p = push_over_surface(np.array([0.0, waist_y, query_back_z(0.0, waist_y, 0.016)]), belt_ref_pts, pad_b=0.010, exclude_collar=True)
        cb.add_ellipsoid("apron", back_knot_p, (0.016, 0.013, 0.012), rings=4, segs=8)

        # Collarbone-routed flush shoulder straps (smooth spline centerline)
        strap_sh_x = min(0.115, max(0.104, shoulder_x * 0.62))
        for side_s in (-1.0, 1.0):
            top_x = side_s * (bib_half_top - 0.010)
            sh_top = query_shoulder_pt(side_s * strap_sh_x, 0.000, y_bias=0.0048)
            ctrl_pts = [
                push_over_surface(np.array([top_x, bib_top_y - 0.006, query_front_z(top_x, bib_top_y - 0.006, 0.010)], dtype=np.float64), cloth_verts, pad_f=0.0068, exclude_collar=True),
                push_over_surface(project_outward_torso(np.array([side_s * (strap_sh_x - 0.006), bib_top_y + 0.042, query_front_z(side_s * (strap_sh_x - 0.006), bib_top_y + 0.042, 0.010)], dtype=np.float64), offset=0.0080), cloth_verts, pad_f=0.0065, pad_top=0.0048, exclude_collar=True),
                push_over_surface(project_outward_torso(np.array([side_s * strap_sh_x, float(sh_top[1]) - 0.010, 0.044], dtype=np.float64), offset=0.0080), cloth_verts, pad_f=0.0065, pad_top=0.0048, exclude_collar=True),
                push_over_surface(np.array(sh_top, dtype=np.float64), cloth_verts, pad_top=0.0048, exclude_collar=True),
                push_over_surface(project_outward_torso(np.array([side_s * (strap_sh_x - 0.005), float(sh_top[1]) - 0.020, -0.052], dtype=np.float64), offset=0.0080), cloth_verts, pad_b=0.0065, pad_top=0.0048, exclude_collar=True),
                push_over_surface(np.array([side_s * 0.068, neck_y - 0.115, query_back_z(side_s * 0.068, neck_y - 0.115, 0.010)], dtype=np.float64), cloth_verts, pad_b=0.0068, exclude_collar=True),
                push_over_surface(np.array([0.0, neck_y - 0.155, query_back_z(0.0, neck_y - 0.155, 0.010)], dtype=np.float64), cloth_verts, pad_b=0.0068, exclude_collar=True),
            ]
            s_rows = 29
            n_ctrl = len(ctrl_pts)
            c_pts = np.zeros((s_rows, 3), dtype=np.float64)
            for ri in range(s_rows):
                u = float(ri) / float(s_rows - 1) * float(n_ctrl - 1)
                idx0 = min(int(u), n_ctrl - 2)
                frac = u - float(idx0)
                pt_c = ctrl_pts[idx0] * (1.0 - frac) + ctrl_pts[idx0 + 1] * frac
                if idx0 < n_ctrl - 2 and 0 < ri < s_rows - 1:
                    pt_c = project_outward_torso(pt_c, offset=0.0078)
                c_pts[ri] = push_over_surface(pt_c, cloth_verts, pad_f=0.0065, pad_b=0.0065, pad_top=0.0048, exclude_collar=True)
            for _ in range(4):
                sm_c = c_pts.copy()
                sm_c[1:-1] = 0.25 * c_pts[:-2] + 0.50 * c_pts[1:-1] + 0.25 * c_pts[2:]
                for ri in range(1, s_rows - 1):
                    sm_c[ri] = push_over_surface(sm_c[ri], cloth_verts, pad_f=0.0058, pad_b=0.0058, pad_top=0.0044, exclude_collar=True)
                c_pts = sm_c

            strap_grid = np.zeros((s_rows, 3, 3), dtype=np.float64)
            for ri in range(s_rows):
                pt_c = c_pts[ri]
                tang = c_pts[min(ri + 1, s_rows - 1)] - c_pts[max(ri - 1, 0)]
                lat_x = np.array([1.0, 0.0, 0.0], dtype=np.float64)
                smooth_top = max(0.0, 1.0 - abs(float(pt_c[2])) / 0.075)
                n_out = np.array([pt_c[0] * 0.25, 0.14 + 0.86 * smooth_top, pt_c[2]], dtype=np.float64)
                n_out /= max(np.linalg.norm(n_out), 1e-6)
                lat = np.cross(tang, n_out)
                llen = np.linalg.norm(lat)
                lat = lat_x if llen < 1e-6 else ((-lat if float(np.dot(lat, lat_x)) < 0.0 else lat) / llen)
                half_sw = 0.0110
                for ci, lat_m in ((0, -half_sw), (1, 0.0), (2, half_sw)):
                    strap_grid[ri, ci] = push_over_surface(pt_c + lat * lat_m, cloth_verts, pad_f=0.0060, pad_b=0.0060, pad_top=0.0046, exclude_collar=True)
            for _ in range(2):
                sg = strap_grid.copy()
                sg[1:-1] = 0.22 * strap_grid[:-2] + 0.56 * strap_grid[1:-1] + 0.22 * strap_grid[2:]
                strap_grid = sg
            cb.add_quad_grid("apron", strap_grid, thickness=0.0034)

        # Flush stitched pocket sampled directly from smooth ap_skirt_grid with outward +Z winding!
        pkt_rows, pkt_cols = 6, 9
        pkt_grid = np.zeros((pkt_rows, pkt_cols, 3), dtype=np.float64)
        pkt_col = np.ones((pkt_rows, pkt_cols, 4), dtype=np.float32)
        pkt_bot = waist_y - 0.195
        pkt_top = waist_y - 0.045
        for ri in range(pkt_rows):
            vr = float(ri) / float(pkt_rows - 1)
            yp = pkt_bot + vr * (pkt_top - pkt_bot)
            # Bilinearly sample exact apron skirt row height
            row_f = np.clip((yp - apron_bot_y) / max(waist_y + 0.002 - apron_bot_y, 0.05) * (sk_rows - 1), 0.0, float(sk_rows - 1))
            r0 = int(math.floor(row_f))
            r1 = min(r0 + 1, sk_rows - 1)
            rf = row_f - float(r0)
            for ci in range(pkt_cols):
                ur = 1.0 - 2.0 * float(ci) / float(pkt_cols - 1)  # +1 -> -1 (+X -> -X outward!)
                ang_p = ur * 38.0  # +/- 38 deg across front lap
                # Column index: col 0 is +108 deg, col sk_cols-1 is -108 deg
                col_f = np.clip((108.0 - ang_p) / 216.0 * (sk_cols - 1), 0.0, float(sk_cols - 1))
                c0 = int(math.floor(col_f))
                c1 = min(c0 + 1, sk_cols - 1)
                cf = col_f - float(c0)
                base_p = (
                    ap_skirt_grid[r0, c0] * (1.0 - rf) * (1.0 - cf)
                    + ap_skirt_grid[r0, c1] * (1.0 - rf) * cf
                    + ap_skirt_grid[r1, c0] * rf * (1.0 - cf)
                    + ap_skirt_grid[r1, c1] * rf * cf
                )
                n_out = np.array([base_p[0], 0.0, base_p[2]], dtype=np.float64)
                n_out /= max(np.linalg.norm(n_out), 1e-5)
                bulge = 0.0022 + (1.0 - ur * ur) * math.sin(vr * math.pi * 0.85) * 0.0036 + (0.0018 if ri >= pkt_rows - 2 else 0.0)
                pkt_grid[ri, ci] = base_p + n_out * bulge
                pkt_grid[ri, ci, 1] = yp
                shade = 0.92 if ri == pkt_rows - 1 else (0.95 if ri in (0, pkt_rows - 2) or ci in (0, pkt_cols - 1) else 1.00)
                pkt_col[ri, ci, :3] = shade
        cb.add_quad_grid("apron", pkt_grid, thickness=0.0022, col_grid=pkt_col)

    # 8. SURFACE-FITTED EYEBROWS, SCULPTED MUSTACHE & CURVED GLASSES
    front_head_pts = head_only[head_only[:, 2] > eye_z_ref - 0.01]
    def query_face_z(qx: float, qy: float, bias: float = 0.0015) -> float:
        sub = front_head_pts[(np.abs(front_head_pts[:, 0] - qx) < 0.009) & (np.abs(front_head_pts[:, 1] - qy) < 0.009)]
        if len(sub) == 0:
            sub = front_head_pts[(np.abs(front_head_pts[:, 0] - qx) < 0.018) & (np.abs(front_head_pts[:, 1] - qy) < 0.018)]
        if len(sub) == 0:
            return float(eye_z_ref + 0.025 + bias)
        return float(sub[:, 2].max()) + bias

    brow_y = ey_ref + (0.021 if is_female else 0.019)
    for side_s in (-1.0, 1.0):
        bx0 = abs(float(l_eye_c[0])) * side_s
        bx_coords = [
            bx0 - 0.016 * side_s,
            bx0 - 0.006 * side_s,
            bx0 + 0.003 * side_s,
            bx0 + 0.012 * side_s,
            bx0 + 0.020 * side_s,
        ]
        by_coords = [
            brow_y - 0.0012,
            brow_y + 0.0024,
            brow_y + 0.0032,
            brow_y + 0.0010,
            brow_y - 0.0030,
        ]
        b_pts = [[bx, by, query_face_z(bx, by, 0.0014)] for bx, by in zip(bx_coords, by_coords)]
        b_rads = [0.0021, 0.0025, 0.0024, 0.0019, 0.0011] if is_female else [0.0026, 0.0030, 0.0028, 0.0023, 0.0014]
        cb.add_tube("eyebrow", b_pts, b_rads, rings=6, rigid_bone="head")

    if mustache:
        must_y = float(nose_tip[1]) - 0.0130
        m_pts = [
            [-0.024, must_y - 0.007, query_face_z(-0.024, must_y - 0.007, 0.0020)],
            [-0.013, must_y - 0.001, query_face_z(-0.013, must_y - 0.001, 0.0024)],
            [-0.005, must_y + 0.001, query_face_z(-0.005, must_y + 0.001, 0.0024)],
            [0.0,    must_y + 0.0016, query_face_z(0.0, must_y + 0.0016, 0.0026)],
            [0.005,  must_y + 0.001, query_face_z(0.005, must_y + 0.001, 0.0024)],
            [0.013,  must_y - 0.001, query_face_z(0.013, must_y - 0.001, 0.0024)],
            [0.024,  must_y - 0.007, query_face_z(0.024, must_y - 0.007, 0.0020)],
        ]
        cb.add_tube("hair", m_pts, [0.0020, 0.0046, 0.0044, 0.0042, 0.0044, 0.0046, 0.0020], rings=8, cap=True, rigid_bone="head")

    if glasses:
        nose_br_z = query_face_z(0.0, ey_ref + 0.003, 0.0035)
        gz = max(eye_z_ref + 0.036, nose_br_z + 0.003)
        gy = ey_ref - 0.001
        gr = 0.0014
        for ec_g in (l_eye_c, r_eye_c):
            ex_s = float(ec_g[0])
            rx_g, ry_g = 0.0185, 0.0125
            loop_pts: List[List[float]] = []
            for ki in range(13):
                th = 2.0 * math.pi * float(ki) / 12.0
                # Soft rounded-rectangle superellipse rim
                ct_g, st_g = math.cos(th), math.sin(th)
                sx_g = math.copysign(abs(ct_g) ** 0.72, ct_g) * rx_g
                sy_g = math.copysign(abs(st_g) ** 0.72, st_g) * ry_g
                z_curve = gz - 0.0022 * abs(sx_g / rx_g)
                loop_pts.append([ex_s + sx_g, gy + sy_g, z_curve])
            cb.add_tube("glass_frame", loop_pts, [gr] * len(loop_pts), rings=5, cap=False, rigid_bone="head")
        cb.add_tube("glass_frame", [[-0.0115, gy + 0.003, gz], [0.0, gy + 0.0045, gz + 0.0015], [0.0115, gy + 0.003, gz]], [gr, gr, gr], rings=5, rigid_bone="head")
        for side_s in (-1.0, 1.0):
            ex_out = side_s * (abs(float(l_eye_c[0])) + 0.0185)
            cb.add_tube("glass_frame", [
                [ex_out, gy + 0.004, gz - 0.0022],
                [side_s * (rx_skull * 1.02), gy + 0.003, eye_z_ref - 0.012],
                [side_s * (rx_skull * 1.04), gy + 0.001, head_z_mid],
            ], [gr, gr, gr], rings=5, rigid_bone="head")

    # 9. VOLUMETRIC SCULPTED CARTOON HAIR & HATS (matching Rosa & Bruno references!)
    temple_back_z = eye_z_ref - 0.024
    jaw_line_y = ey_ref - (0.016 if hat != "" else 0.020)
    crown_band_y = ey_ref + 0.034

    is_crown_scalp = (
        (qc[:, 1] >= forehead_hair_y)
        & ((qc[:, 1] >= forehead_hair_y + 0.016) | (qc[:, 2] < eye_z_ref + 0.020))
    )
    is_nape_sideburns = (
        (qc[:, 1] >= jaw_line_y)
        & (qc[:, 1] < forehead_hair_y + 0.018)
        & (qc[:, 2] < eye_z_ref - 0.044)
        & ((qc[:, 2] < eye_z_ref - 0.088) | (np.abs(qc[:, 0]) > rx_skull * 0.86))
        & ((np.abs(qc[:, 0]) > rx_skull * 0.68) | (qc[:, 2] < head_z_mid - 0.020))
    )
    is_side_temple_band = (
        (qc[:, 1] >= ey_ref + 0.016)
        & (qc[:, 1] < forehead_hair_y + 0.016)
        & (qc[:, 2] < temple_back_z)
        & ((qc[:, 2] < eye_z_ref - 0.048) | (np.abs(qc[:, 0]) > rx_skull * 0.80))
    )
    is_sideburn_fill = (
        (qc[:, 1] >= ey_ref - 0.010)
        & (qc[:, 1] < forehead_hair_y + 0.020)
        & (qc[:, 2] >= eye_z_ref - 0.084)
        & (qc[:, 2] <= eye_z_ref - 0.016)
        & (np.abs(qc[:, 0]) > rx_skull * 0.72)
    )

    def hair_col_fn(pts_hr: np.ndarray, _nrm: np.ndarray) -> np.ndarray:
        t_crown = np.clip((pts_hr[:, 1] - (ey_ref - 0.02)) / max(head_top_y - ey_ref + 0.04, 0.06), 0.0, 1.0)
        t_fwd = np.clip((pts_hr[:, 2] - head_z_min) / max(eye_z_ref - head_z_min, 0.08), 0.0, 1.0)
        sh = 0.80 + 0.16 * (t_crown ** 0.9) + 0.04 * t_fwd
        return np.stack([sh, sh * 0.985, sh * 0.97, np.ones_like(sh)], axis=1).astype(np.float32)

    if hat != "":
        # Keep trimmed crown/temples/nape below hat rim + subtle natural hairline right under hat front (clearly above eyebrows!)
        hat_rim_y = (crown_band_y + 0.008) if hat in ("chef", "baker") else (crown_band_y + 0.002)
        hair_cap_mask = (
            (is_nape_sideburns | is_sideburn_fill | is_side_temple_band)
            & (~is_ear_quad)
            & (qc[:, 1] >= jaw_line_y)
            & (qc[:, 1] <= hat_rim_y - 0.004)
        )
        hair_verts = verts.copy()
        above_rim = hair_verts[:, 1] > hat_rim_y - 0.006
        if np.any(above_rim):
            dx_h = hair_verts[above_rim, 0]
            dz_h = hair_verts[above_rim, 2] - head_z_mid
            rh = np.maximum(np.hypot(dx_h, dz_h), 1e-4)
            hair_verts[above_rim, 0] -= (dx_h / rh) * 0.008
            hair_verts[above_rim, 2] -= (dz_h / rh) * 0.008
            hair_verts[above_rim, 1] = np.minimum(hair_verts[above_rim, 1], hat_rim_y - 0.004)
        cb.add_quad_group_with_weights(
            "hair",
            [body_quads[k] for k in np.where(hair_cap_mask)[0]],
            target_tris=300,
            offset_normal=0.0036,
            verts_override=hair_verts,
            col_fn=hair_col_fn,
        )
        # Soft parted under-hat temple waves: arches high above center forehead & sweeps naturally into sideburns (+X -> -X!)
        fringe_top_y = hat_rim_y + 0.004
        fringe_bot_mid = hat_rim_y - 0.006
        fringe_z_base = query_face_z(0.0, fringe_top_y, 0.001)
        b_rows, b_cols = 5, 17
        fringe_grid = np.zeros((b_rows, b_cols, 3), dtype=np.float64)
        fringe_col = np.ones((b_rows, b_cols, 4), dtype=np.float32)
        for ri in range(b_rows):
            vr = float(ri) / float(b_rows - 1)
            for ci in range(b_cols):
                ur = 1.0 - 2.0 * float(ci) / float(b_cols - 1)
                bx = ur * (rx_skull * 0.90)
                part_arch = math.exp(-((ur - 0.18) / 0.36) ** 2)
                temple_swoop = 0.011 * (abs(ur) ** 1.45) + 0.002 * math.sin(ur * 6.0 + 0.4)
                by_bot = fringe_bot_mid + 0.007 * part_arch - temple_swoop * (1.0 - vr * 0.6)
                by = by_bot + vr * max(0.007, fringe_top_y - by_bot)
                dome_curve = math.sin(vr * math.pi * 0.85)
                z_loft = 0.0003 + 0.0038 * dome_curve * (0.35 + 0.65 * abs(ur))
                bz_surf = query_face_z(bx, min(by, hat_rim_y - 0.002), z_loft)
                if vr > 0.72:
                    bz_surf = min(bz_surf, fringe_z_base + 0.0005)
                bz = bz_surf if abs(bx) < 0.058 else min(bz_surf, fringe_z_base + 0.001)
                fringe_grid[ri, ci] = [bx, by, bz]
                fringe_col[ri, ci, :3] = 0.86 + 0.12 * vr
        cb.add_quad_grid("hair", fringe_grid, thickness=0.0, rigid_bone="head", col_grid=fringe_col)
    else:
        # Volumetric crown shell (lifted smoothly +1.1..1.8cm above skull & tapered flush at hairline/nape)
        hair_cap_mask = (is_crown_scalp | is_nape_sideburns | is_side_temple_band | is_sideburn_fill) & (~is_ear_quad)
        hair_v = verts.copy()
        hq_all = [body_quads[k] for k in np.where(hair_cap_mask)[0]]
        used_hv = np.unique([i for q in hq_all for i in q])
        if len(used_hv) > 0:
            skull_ctr = np.array([0.0, ey_ref + 0.015, head_z_mid], dtype=np.float64)
            # Find hairline boundary height drop so edge vertices hug scalp cleanly
            y_base = ey_ref - 0.005
            for vi in used_hv:
                p = hair_v[vi]
                d_rad = p - skull_ctr
                rn = float(np.linalg.norm(d_rad))
                if rn < 1e-4:
                    continue
                n_r = d_rad / rn
                t_up = np.clip((p[1] - y_base) / max(head_top_y - y_base, 0.06), 0.0, 1.0)
                t_fwd_fade = np.clip((eye_z_ref + 0.022 - p[2]) / 0.035, 0.15, 1.0)
                t_ear_fade = 0.35 if (abs(p[0]) > rx_skull * 0.88 and p[1] < ey_ref + 0.025 and p[2] > head_z_mid - 0.03) else 1.0
                loft_extra = (0.0115 if hair_style == "updo_wavy" else 0.0095) * (t_up ** 0.7) * t_fwd_fade * t_ear_fade
                hair_v[vi] += n_r * loft_extra
        cb.add_quad_group_with_weights(
            "hair",
            hq_all,
            target_tris=460,
            offset_normal=0.0050,
            verts_override=hair_v,
            col_fn=hair_col_fn,
        )

    # Distinct sculpted silhouette details per hairstyle or hat
    toque_sz = max(1.19, (rz_skull / max(rx_skull, 0.05)) * 1.12)
    if hat == "chef":
        toque_o = np.array([0.0, crown_band_y + 0.010, skull_z_mid + 0.002])
        def toque_col_fn(pts_t: np.ndarray, _n: np.ndarray) -> np.ndarray:
            th = np.arctan2(pts_t[:, 2] - toque_o[2], pts_t[:, 0])
            pl = 0.90 + 0.09 * np.cos(th * 18.0)
            return np.stack([pl, pl, pl, np.ones_like(pl)], axis=1).astype(np.float32)
        cb.add_lathe_pleated("hat", toque_o, [
            (rx_skull * 1.20, -0.014, 0.0),
            (rx_skull * 1.22, 0.014, 0.0),
            (rx_skull * 1.22, 0.056, 0.0),
        ], sx=1.05, sz=toque_sz, segs=26, pleat_amp=0.0, rot_xyz=(-0.06, 0.0, 0.0), rigid_bone="head", col_fn=toque_col_fn)
        cb.add_lathe_pleated("hat", toque_o + np.array([0.0, 0.050, -0.003]), [
            (rx_skull * 1.20, 0.000, 0.25),
            (rx_skull * 1.44, 0.036, 0.85),
            (rx_skull * 1.56, 0.082, 1.00),
            (rx_skull * 1.44, 0.124, 0.65),
            (rx_skull * 0.90, 0.148, 0.25),
            (0.004, 0.158, 0.0),
        ], sx=1.05, sz=toque_sz * 0.98, segs=28, pleat_count=18, pleat_amp=0.008, rot_xyz=(-0.06, 0.0, 0.0), rigid_bone="head", col_fn=toque_col_fn)
    elif hat == "baker":
        b_o = np.array([0.0, crown_band_y + 0.010, skull_z_mid + 0.002])
        def baker_col_fn(pts_t: np.ndarray, _n: np.ndarray) -> np.ndarray:
            th = np.arctan2(pts_t[:, 2] - b_o[2], pts_t[:, 0])
            pl = 0.89 + 0.10 * np.cos(th * 14.0)
            return np.stack([pl, pl, pl, np.ones_like(pl)], axis=1).astype(np.float32)
        cb.add_lathe_pleated("hat", b_o, [
            (rx_skull * 1.20, -0.014, 0.0),
            (rx_skull * 1.22, 0.012, 0.0),
            (rx_skull * 1.22, 0.044, 0.0),
        ], sx=1.05, sz=toque_sz, segs=24, pleat_amp=0.0, rot_xyz=(-0.06, 0.0, -0.06), rigid_bone="head", col_fn=baker_col_fn)
        cb.add_lathe_pleated("hat", b_o + np.array([0.004, 0.038, -0.003]), [
            (rx_skull * 1.20, 0.000, 0.25),
            (rx_skull * 1.42, 0.028, 0.85),
            (rx_skull * 1.45, 0.056, 1.00),
            (rx_skull * 1.03, 0.080, 0.45),
            (0.004, 0.092, 0.0),
        ], sx=1.05, sz=toque_sz * 0.99, segs=26, pleat_count=14, pleat_amp=0.006, rot_xyz=(-0.06, 0.0, -0.06), rigid_bone="head", col_fn=baker_col_fn)
    elif hat == "hardhat":
        hh_o = np.array([0.0, crown_band_y + 0.003, skull_z_mid])
        hh_sx = 1.07
        hh_sz = max(1.18, (rz_skull / max(rx_skull, 0.05)) * 1.09)
        hh_tilt = -0.06
        ct_hh, st_hh = math.cos(hh_tilt), math.sin(hh_tilt)

        def hh_xform(local_p: np.ndarray) -> np.ndarray:
            x, y, z = local_p
            return hh_o + np.array([x, y * ct_hh - z * st_hh, y * st_hh + z * ct_hh], dtype=np.float64)

        cb.add_lathe_pleated("hat_hardhat", hh_o, [
            (rx_skull * 1.24, -0.011, 0.0),
            (rx_skull * 1.19,  0.003, 0.0),
            (rx_skull * 1.21,  0.022, 0.0),
            (rx_skull * 1.19,  0.046, 0.0),
            (rx_skull * 1.11,  0.068, 0.0),
            (rx_skull * 0.93,  0.088, 0.0),
            (rx_skull * 0.67,  0.104, 0.0),
            (rx_skull * 0.35,  0.114, 0.0),
            (0.004,            0.118, 0.0),
        ], sx=hh_sx, sz=hh_sz, segs=22, pleat_amp=0.0, rot_xyz=(hh_tilt, 0.0, 0.0), rigid_bone="head")

        brim_rows, brim_cols = 4, 15
        brim_grid = np.zeros((brim_rows, brim_cols, 3), dtype=np.float64)
        for ri in range(brim_rows):
            rt = float(ri) / float(brim_rows - 1)
            for ci in range(brim_cols):
                ang = math.radians(-58.0 + 116.0 * float(ci) / float(brim_cols - 1))
                taper = max(0.0, math.cos(ang * 1.25)) ** 1.15
                r_base = rx_skull * (1.20 + 0.04 * (1.0 - rt))
                proj = rt * (0.004 + 0.044 * taper)
                lx = math.sin(ang) * (r_base * hh_sx + proj * 0.35)
                lz = math.cos(ang) * (r_base * hh_sz) + proj * math.cos(ang * 0.45)
                ly = -0.009 - rt * (0.011 * (0.45 + 0.55 * taper))
                brim_grid[ri, ci] = hh_xform(np.array([lx, ly, lz], dtype=np.float64))
        cb.add_quad_grid("hat_hardhat", brim_grid, thickness=0.0065, rigid_bone="head")

        rib_specs = [(0.0, 0.011, 0.006), (-0.032, 0.006, 0.0045), (0.032, 0.006, 0.0045)]
        for rx_off, ry_lift, r_tube in rib_specs:
            rib_pts: List[List[float]] = []
            rib_rads: List[float] = []
            for ki in range(9):
                a = math.radians(-68.0 + 138.0 * float(ki) / 8.0)
                ca, sa = math.cos(a), math.sin(a)
                lx = rx_off * (0.55 + 0.45 * ca)
                lz = sa * (rx_skull * 1.10 * hh_sz) * (1.0 - 0.08 * (rx_off != 0.0))
                ly = 0.022 + ca * (0.095 + ry_lift)
                rib_pts.append(hh_xform(np.array([lx, ly, lz], dtype=np.float64)).tolist())
                rib_rads.append(r_tube * (0.65 + 0.35 * ca))
            cb.add_tube("hat_hardhat", rib_pts, rib_rads, rings=7, cap=True, rigid_bone="head")

        cb.add_lathe_pleated("hat_trim", hh_o, [
            (rx_skull * 1.245, -0.014, 0.0),
            (rx_skull * 1.265, -0.009, 0.0),
            (rx_skull * 1.255, -0.002, 0.0),
        ], sx=hh_sx, sz=hh_sz, segs=22, pleat_amp=0.0, rot_xyz=(hh_tilt, 0.0, 0.0), rigid_bone="head")
        cb.add_lathe_pleated("hat_trim", hh_o, [
            (rx_skull * 1.235, 0.012, 0.0),
            (rx_skull * 1.245, 0.020, 0.0),
            (rx_skull * 1.235, 0.028, 0.0),
        ], sx=hh_sx, sz=hh_sz, segs=22, pleat_amp=0.0, rot_xyz=(hh_tilt, 0.0, 0.0), rigid_bone="head")
        for side_s in (-1.0, 1.0):
            clip_c = hh_xform(np.array([side_s * rx_skull * 1.245 * hh_sx, 0.020, 0.0], dtype=np.float64))
            cb.add_ellipsoid("hat_bezel", clip_c, (0.005, 0.011, 0.014), rings=5, segs=8, rot_xyz=(hh_tilt, 0.0, 0.0), rigid_bone="head")

        lamp_z = rx_skull * 1.225 * hh_sz
        lamp_c = hh_xform(np.array([0.0, 0.022, lamp_z + 0.010], dtype=np.float64))
        cb.add_ellipsoid("hat_trim", lamp_c, (0.022, 0.016, 0.018), rings=6, segs=12, rot_xyz=(0.12, 0.0, 0.0), rigid_bone="head")
        bezel_c = hh_xform(np.array([0.0, 0.021, lamp_z + 0.022], dtype=np.float64))
        cb.add_ellipsoid("hat_bezel", bezel_c, (0.016, 0.014, 0.009), rings=6, segs=12, rot_xyz=(0.12, 0.0, 0.0), rigid_bone="head")
        lens_c = hh_xform(np.array([0.0, 0.020, lamp_z + 0.026], dtype=np.float64))
        cb.add_ellipsoid("hat_lamp", lens_c, (0.013, 0.011, 0.006), rings=6, segs=12, rot_xyz=(0.12, 0.0, 0.0), rigid_bone="head")
    else:
        crown_top_z = head_z_mid - 0.008
        crown_high_y = head_top_y - 0.022

        def add_parted_forehead_waves(part_u: float = 0.20, swoop_h: float = 0.011, extra_z: float = 0.0065) -> None:
            # Smooth spherically contoured parted hair curtain curving cleanly onto the cranial crown (zero boxy shelf!)
            rows_bw, cols_bw = 6, 17
            bw_g = np.zeros((rows_bw, cols_bw, 3), dtype=np.float64)
            bw_col = np.ones((rows_bw, cols_bw, 4), dtype=np.float32)
            y_span_head = max(head_top_y - forehead_hair_y, 0.028)
            for ri in range(rows_bw):
                vr = float(ri) / float(rows_bw - 1)
                for ci in range(cols_bw):
                    ur = 1.0 - 2.0 * float(ci) / float(cols_bw - 1)  # +1 -> -1 (+X -> -X outward!)
                    ang = ur * math.radians(78.0)
                    part_dip = math.exp(-((ur - part_u) / 0.28) ** 2)
                    wave_arch = math.sin(max(0.0, 1.0 - abs(ur - part_u) * 0.72) * math.pi)
                    y_bot = forehead_hair_y + 0.004 * part_dip - swoop_h * (1.0 - part_dip) * (1.0 - abs(ur) * 0.50)
                    y_top = head_top_y - 0.002 - 0.024 * (abs(ur) ** 1.55)
                    y_b = y_bot + vr * max(0.018, y_top - y_bot)
                    dome_t = min(1.0, max(0.0, (y_b - forehead_hair_y) / y_span_head))
                    dome_cos = math.sqrt(max(0.06, 1.0 - 0.84 * (dome_t ** 1.7)))
                    lat_fade = 1.0 - 0.45 * (ur * ur)
                    base_z = query_face_z(math.sin(ang) * rx_skull * 0.96, min(forehead_hair_y + 0.008, y_b), 0.0) if abs(ang) < 0.95 else (head_z_mid + math.cos(ang) * rz_skull)
                    z_sphere = head_z_mid + math.cos(ang) * (rz_skull * 0.98) * dome_cos
                    blend_d = max(0.0, min(1.0, dome_t * 1.45))
                    z_surf = (1.0 - blend_d) * max(base_z, z_sphere) + blend_d * z_sphere
                    loft = 0.0014 + (extra_z + 0.003 * wave_arch) * lat_fade * (math.sin(vr * math.pi) ** 0.85)
                    x_b = math.sin(ang) * rx_skull * (0.98 + 0.02 * math.sin(vr * math.pi)) * (0.42 + 0.58 * dome_cos)
                    bw_g[ri, ci] = [x_b * (1.0 + loft * 1.1), y_b, z_surf + math.cos(ang) * loft]
                    bw_col[ri, ci, :3] = 0.85 + 0.14 * (vr ** 0.7)
            cb.add_quad_grid("hair", bw_g, thickness=0.0016, rigid_bone="head", col_grid=bw_col)

        if hair_style == "updo_wavy":
            # Rosa style: smooth sleek parted crown dome + delicate cheek-framing waves + sculpted updo chignon!
            cb.add_ellipsoid("hair", np.array([0.0, crown_high_y, crown_top_z]), (rx_skull * 0.84, 0.017, 0.068), rings=7, segs=16, rigid_bone="head", col_fn=hair_col_fn)
            add_parted_forehead_waves(part_u=0.18, swoop_h=0.011, extra_z=0.0075)
            for side_s in (-1.0, 1.0):
                wave_rows, wave_cols = 7, 5
                wave_g = np.zeros((wave_rows, wave_cols, 3), dtype=np.float64)
                for ri in range(wave_rows):
                    vr = float(ri) / float(wave_rows - 1)
                    yw = (ey_ref - 0.022) + vr * (forehead_hair_y - ey_ref + 0.036)
                    z_fwd = eye_z_ref - 0.012 - 0.014 * (vr ** 0.7) - 0.014 * ((1.0 - vr) ** 1.4) + 0.006 * math.sin(vr * math.pi)
                    x_ctr = side_s * (rx_skull * (0.91 + 0.05 * math.sin(vr * math.pi)))
                    for ci in range(wave_cols):
                        ur = -1.0 + 2.0 * float(ci) / float(wave_cols - 1)
                        dz = ur * (0.010 + 0.013 * math.sin(vr * math.pi * 0.75 + 0.25))
                        dx = -side_s * (ur * ur) * 0.0055
                        wave_g[ri, ci] = [x_ctr + dx, yw, z_fwd + dz]
                if side_s < 0.0:
                    wave_g = wave_g[:, ::-1, :]
                cb.add_quad_grid("hair", wave_g, thickness=0.0055, rigid_bone="head", col_fn=hair_col_fn)
            cb.add_ellipsoid("hair", np.array([0.0, head_top_y - 0.026, head_z_min - 0.008]), (0.052, 0.042, 0.044), rings=8, segs=16, rigid_bone="head", col_fn=hair_col_fn)
            cb.add_ellipsoid("hair", np.array([0.0, head_c[1] + 0.028, head_z_min - 0.015]), (0.046, 0.038, 0.036), rings=7, segs=14, rigid_bone="head", col_fn=hair_col_fn)
        elif hair_style == "ponytail":
            cb.add_ellipsoid("hair", np.array([0.0, crown_high_y, crown_top_z]), (rx_skull * 0.84, 0.017, 0.068), rings=7, segs=16, rigid_bone="head", col_fn=hair_col_fn)
            add_parted_forehead_waves(part_u=0.28, swoop_h=0.009, extra_z=0.0055)
            tail_z = head_z_min - 0.012
            tail_y = ey_ref + 0.024
            cb.add_ellipsoid("ribbon", np.array([0.0, tail_y, tail_z]), (0.020, 0.018, 0.018), rings=5, segs=10, rigid_bone="head")
            cb.add_tube("hair", [
                [0.0, tail_y - 0.003, tail_z - 0.005],
                [0.005, tail_y - 0.045, tail_z - 0.028],
                [0.008, tail_y - 0.105, tail_z - 0.038],
                [0.005, tail_y - 0.170, tail_z - 0.036],
            ], [0.028, 0.029, 0.022, 0.011], rings=10, rigid_bone="head", col_fn=hair_col_fn)
        elif hair_style == "bob":
            bob_rows, bob_cols = 8, 25
            bob_grid = np.zeros((bob_rows, bob_cols, 3), dtype=np.float64)
            bob_bot_y = ey_ref - 0.092
            bob_top_y = head_top_y - 0.012
            for ri in range(bob_rows):
                vr = float(ri) / float(bob_rows - 1)
                yb = bob_bot_y + vr * (bob_top_y - bob_bot_y)
                arch = math.sin(vr * math.pi * 0.90)
                t_top_in = max(0.0, vr - 0.65) ** 1.35
                rx_b = rx_skull * (0.94 + 0.16 * arch - 0.34 * t_top_in)
                rz_b = rz_skull * (0.96 + 0.13 * arch - 0.30 * t_top_in)
                for ci in range(bob_cols):
                    ur = -1.0 + 2.0 * float(ci) / float(bob_cols - 1)
                    th_b = math.radians(180.0 - ur * 120.0)
                    px_b = math.sin(th_b) * rx_b
                    pz_b = head_z_mid - 0.012 + math.cos(th_b) * rz_b
                    bob_grid[ri, ci] = [px_b, min(head_top_y + 0.002, yb), pz_b]
            cb.add_quad_grid("hair", bob_grid, thickness=0.0065, rigid_bone="head", col_fn=hair_col_fn)
            cb.add_ellipsoid("hair", np.array([0.0, crown_high_y, crown_top_z]), (rx_skull * 0.84, 0.017, 0.068), rings=7, segs=16, rigid_bone="head", col_fn=hair_col_fn)
            add_parted_forehead_waves(part_u=0.26, swoop_h=0.010, extra_z=0.0065)
        elif hair_style == "quiff":
            cb.add_ellipsoid("hair", np.array([0.0, crown_high_y - 0.002, crown_top_z + 0.004]), (rx_skull * 0.84, 0.018, 0.068), rings=7, segs=16, rigid_bone="head", col_fn=hair_col_fn)
            add_parted_forehead_waves(part_u=-0.35, swoop_h=0.004, extra_z=0.0085)
        else:
            cb.add_ellipsoid("hair", np.array([0.0, crown_high_y - 0.002, crown_top_z + 0.004]), (rx_skull * 0.83, 0.017, 0.068), rings=7, segs=16, rigid_bone="head", col_fn=hair_col_fn)
            add_parted_forehead_waves(part_u=-0.30, swoop_h=0.004, extra_z=0.0050)

    # Sanity assertion: non-skirt archetypes NEVER contain skin below hip/arm reach (zero leg poke-through!)
    if not skirt and "skin" in cb.surfaces:
        min_skin_y = min(float(c[0][:, 1].min()) for c in cb.surfaces["skin"])
        if min_skin_y < pelvis_y - 0.25:
            raise RuntimeError(f"Leg skin leak detected (min_skin_y={min_skin_y:.3f} < pelvis-0.25={pelvis_y - 0.25:.3f})")

    return cb


# ------------------------------------------------------------------------------ GLTF EXPORT WITH SKIN + ANIMATIONS
def _pad4(b: bytes) -> bytes:
    rem = len(b) % 4
    return b if rem == 0 else b + b"\x00" * (4 - rem)


def export_character_glb(cb: CharacterMeshBuilder, out_path: str) -> Tuple[int, int]:
    """Pack merged surfaces into a multi-primitive skinned GLTF 2.0 binary (.glb) with animations."""
    bin_buf = bytearray()
    buffer_views: List[pygltflib.BufferView] = []
    accessors: List[pygltflib.Accessor] = []
    primitives: List[pygltflib.Primitive] = []
    materials: List[pygltflib.Material] = []

    def add_bv(data: bytes, target: Optional[int] = None) -> int:
        offset = len(bin_buf)
        bin_buf.extend(_pad4(data))
        bv = pygltflib.BufferView(buffer=0, byteOffset=offset, byteLength=len(data))
        if target is not None:
            bv.target = target
        idx = len(buffer_views)
        buffer_views.append(bv)
        return idx

    def add_acc(bv: int, comp_type: int, count: int, acc_type: str, vmin=None, vmax=None) -> int:
        acc = pygltflib.Accessor(bufferView=bv, componentType=comp_type, count=count, type=acc_type)
        if vmin is not None:
            acc.min = vmin
        if vmax is not None:
            acc.max = vmax
        idx = len(accessors)
        accessors.append(acc)
        return idx

    total_verts = 0
    total_tris = 0
    for sname in sorted(cb.surfaces.keys()):
        chunks = cb.surfaces[sname]
        v_list, t_list, j_list, w_list, c_list = [], [], [], [], []
        base = 0
        for cv, ct, cj, cw, cc, _cuv in chunks:
            v_list.append(cv)
            t_list.append(ct + base)
            j_list.append(cj)
            w_list.append(cw)
            c_list.append(cc)
            base += len(cv)
        va = np.concatenate(v_list, axis=0).astype(np.float32)
        ta_raw = np.concatenate(t_list, axis=0).astype(np.int32)
        e1 = va[ta_raw[:, 1]].astype(np.float64) - va[ta_raw[:, 0]].astype(np.float64)
        e2 = va[ta_raw[:, 2]].astype(np.float64) - va[ta_raw[:, 0]].astype(np.float64)
        tri_area = np.linalg.norm(np.cross(e1, e2), axis=1)
        ta_clean = ta_raw[tri_area > 1e-10]
        if len(ta_clean) == 0:
            continue
        ta = ta_clean.astype(np.uint16)
        ja = np.concatenate(j_list, axis=0).astype(np.uint16)
        wa = np.concatenate(w_list, axis=0).astype(np.float32)
        col_srgb = np.concatenate(c_list, axis=0).astype(np.float32)
        col_lin = np.empty_like(col_srgb)
        col_lin[:, :3] = np.clip(col_srgb[:, :3], 0.0, 1.0) ** 2.2
        col_lin[:, 3] = np.clip(col_srgb[:, 3], 0.0, 1.0)
        na = compute_smooth_normals(va.astype(np.float64), ta.astype(np.int32)).astype(np.float32)

        uv_scale = 10.0 if sname == "tie" else (7.5 if sname in ("pants", "apron") else 8.0)
        uva = np.stack([
            (va[:, 0] * 0.94 + va[:, 2] * 0.34) * uv_scale,
            va[:, 1] * uv_scale,
        ], axis=1).astype(np.float32)
        off_uv = 0
        for cv, _ct, _cj, _cw, _cc, cuv in chunks:
            if cuv is not None:
                uva[off_uv : off_uv + len(cv)] = cuv
            off_uv += len(cv)

        n64 = na.astype(np.float64)
        ref_x = np.array([1.0, 0.0, 0.0], dtype=np.float64)
        ref_z = np.array([0.0, 0.0, 1.0], dtype=np.float64)
        use_z = np.abs(n64[:, 0]) > 0.88
        ref = np.where(use_z[:, None], ref_z[None, :], ref_x[None, :])
        t_orth = ref - n64 * np.sum(ref * n64, axis=1, keepdims=True)
        t_len = np.linalg.norm(t_orth, axis=1, keepdims=True)
        t_orth = np.where(t_len > 1e-8, t_orth / np.maximum(t_len, 1e-8), np.array([1.0, 0.0, 0.0]))
        tan4 = np.concatenate([t_orth, np.ones((len(va), 1), dtype=np.float64)], axis=1).astype(np.float32)

        total_verts += len(va)
        total_tris += len(ta)

        bv_p = add_bv(va.tobytes(), pygltflib.ARRAY_BUFFER)
        bv_n = add_bv(na.tobytes(), pygltflib.ARRAY_BUFFER)
        bv_t = add_bv(tan4.tobytes(), pygltflib.ARRAY_BUFFER)
        bv_uv = add_bv(uva.tobytes(), pygltflib.ARRAY_BUFFER)
        bv_c = add_bv(col_lin.tobytes(), pygltflib.ARRAY_BUFFER)
        bv_j = add_bv(ja.tobytes(), pygltflib.ARRAY_BUFFER)
        bv_w = add_bv(wa.tobytes(), pygltflib.ARRAY_BUFFER)
        bv_i = add_bv(ta.reshape(-1).tobytes(), pygltflib.ELEMENT_ARRAY_BUFFER)

        acc_p = add_acc(bv_p, pygltflib.FLOAT, len(va), pygltflib.VEC3, va.min(axis=0).tolist(), va.max(axis=0).tolist())
        acc_n = add_acc(bv_n, pygltflib.FLOAT, len(na), pygltflib.VEC3)
        acc_t = add_acc(bv_t, pygltflib.FLOAT, len(tan4), pygltflib.VEC4)
        acc_uv = add_acc(bv_uv, pygltflib.FLOAT, len(uva), pygltflib.VEC2)
        acc_c = add_acc(bv_c, pygltflib.FLOAT, len(col_lin), pygltflib.VEC4)
        acc_j = add_acc(bv_j, pygltflib.UNSIGNED_SHORT, len(ja), pygltflib.VEC4)
        acc_w = add_acc(bv_w, pygltflib.FLOAT, len(wa), pygltflib.VEC4)
        acc_i = add_acc(bv_i, pygltflib.UNSIGNED_SHORT, len(ta) * 3, pygltflib.SCALAR)

        mat_idx = len(materials)
        materials.append(pygltflib.Material(
            name=sname,
            pbrMetallicRoughness=pygltflib.PbrMetallicRoughness(
                baseColorFactor=[0.85, 0.85, 0.85, 1.0],
                metallicFactor=0.0,
                roughnessFactor=0.75,
            ),
        ))
        primitives.append(pygltflib.Primitive(
            attributes=pygltflib.Attributes(
                POSITION=acc_p, NORMAL=acc_n, TANGENT=acc_t, TEXCOORD_0=acc_uv, COLOR_0=acc_c, JOINTS_0=acc_j, WEIGHTS_0=acc_w
            ),
            indices=acc_i,
            material=mat_idx,
            mode=pygltflib.TRIANGLES,
        ))

    n_bones = len(BONE_HIERARCHY)
    nodes: List[pygltflib.Node] = []
    bone_children: Dict[int, List[int]] = defaultdict(list)
    for bi, (bname, parent_name, _) in enumerate(BONE_HIERARCHY):
        if parent_name is not None:
            bone_children[BONE_INDEX[parent_name]].append(bi)

    for bi, (bname, parent_name, _) in enumerate(BONE_HIERARCHY):
        pos = cb.joints_pos[bname]
        local_t = pos if parent_name is None else pos - cb.joints_pos[parent_name]
        node = pygltflib.Node(
            name=bname,
            translation=[float(local_t[0]), float(local_t[1]), float(local_t[2])],
            rotation=[0.0, 0.0, 0.0, 1.0],
        )
        if bone_children[bi]:
            node.children = bone_children[bi]
        nodes.append(node)

    ibms = np.zeros((n_bones, 4, 4), dtype=np.float32)
    for bi, (bname, _, _) in enumerate(BONE_HIERARCHY):
        m = np.eye(4, dtype=np.float32)
        p = cb.joints_pos[bname]
        m[0, 3] = float(-p[0])
        m[1, 3] = float(-p[1])
        m[2, 3] = float(-p[2])
        ibms[bi] = m.T
    bv_ibm = add_bv(ibms.tobytes())
    acc_ibm = add_acc(bv_ibm, pygltflib.FLOAT, n_bones, pygltflib.MAT4)

    mesh_node_idx = len(nodes)
    nodes.append(pygltflib.Node(name="BodyMesh", mesh=0, skin=0))
    root_node_idx = len(nodes)
    nodes.append(pygltflib.Node(name="CharacterRoot", children=[0, mesh_node_idx]))

    skins = [pygltflib.Skin(name="Skeleton3D", joints=list(range(n_bones)), skeleton=0, inverseBindMatrices=acc_ibm)]

    pelvis_rest = cb.joints_pos["pelvis"]
    animations: List[pygltflib.Animation] = []

    def build_anim(name: str, times: List[float], rot_tracks: Dict[str, List[Tuple[float, float, float]]], trans_tracks: Optional[Dict[str, List[np.ndarray]]] = None) -> pygltflib.Animation:
        t_arr = np.array(times, dtype=np.float32)
        bv_t = add_bv(t_arr.tobytes())
        acc_t = add_acc(bv_t, pygltflib.FLOAT, len(times), pygltflib.SCALAR, [float(t_arr.min())], [float(t_arr.max())])
        samplers: List[pygltflib.AnimationSampler] = []
        channels: List[pygltflib.AnimationChannel] = []

        for bname, eulers in rot_tracks.items():
            q_arr = np.array([quat_from_euler_xyz(*e) for e in eulers], dtype=np.float32)
            bv_q = add_bv(q_arr.tobytes())
            acc_q = add_acc(bv_q, pygltflib.FLOAT, len(eulers), pygltflib.VEC4)
            s_idx = len(samplers)
            samplers.append(pygltflib.AnimationSampler(input=acc_t, output=acc_q, interpolation="LINEAR"))
            channels.append(pygltflib.AnimationChannel(sampler=s_idx, target=pygltflib.AnimationChannelTarget(node=BONE_INDEX[bname], path="rotation")))

        if trans_tracks:
            for bname, pos_list in trans_tracks.items():
                p_arr = np.array(pos_list, dtype=np.float32)
                bv_tp = add_bv(p_arr.tobytes())
                acc_tp = add_acc(bv_tp, pygltflib.FLOAT, len(pos_list), pygltflib.VEC3)
                s_idx = len(samplers)
                samplers.append(pygltflib.AnimationSampler(input=acc_t, output=acc_tp, interpolation="LINEAR"))
                channels.append(pygltflib.AnimationChannel(sampler=s_idx, target=pygltflib.AnimationChannelTarget(node=BONE_INDEX[bname], path="translation")))

        return pygltflib.Animation(name=name, samplers=samplers, channels=channels)

    animations.append(build_anim(
        "Idle",
        [0.0, 1.3, 2.6],
        {
            "upperarm_l": [(0.02, 0.04, -0.68), (0.02, 0.04, -0.65), (0.02, 0.04, -0.68)],
            "upperarm_r": [(0.02, -0.04, 0.68), (0.02, -0.04, 0.65), (0.02, -0.04, 0.68)],
            "lowerarm_l": [(-0.18, -0.14, 0.0), (-0.21, -0.14, 0.0), (-0.18, -0.14, 0.0)],
            "lowerarm_r": [(-0.18, 0.14, 0.0), (-0.21, 0.14, 0.0), (-0.18, 0.14, 0.0)],
            "hand_l": [(0.0, 0.0, 0.12), (0.0, 0.0, 0.10), (0.0, 0.0, 0.12)],
            "hand_r": [(0.0, 0.0, -0.12), (0.0, 0.0, -0.10), (0.0, 0.0, -0.12)],
            "thigh_l": [(0.0, 0.0, -0.05), (0.0, 0.0, -0.05), (0.0, 0.0, -0.05)],
            "thigh_r": [(0.0, 0.0, 0.05), (0.0, 0.0, 0.05), (0.0, 0.0, 0.05)],
            "spine_02": [(0.0, 0.0, 0.0), (0.015, 0.0, 0.0), (0.0, 0.0, 0.0)],
            "head": [(0.0, -0.04, 0.0), (-0.015, 0.05, 0.0), (0.0, -0.04, 0.0)],
        },
        {"pelvis": [pelvis_rest, pelvis_rest, pelvis_rest]},
    ))

    pelvis_seat = np.array([pelvis_rest[0], pelvis_rest[1] * 0.52, -0.04], dtype=np.float32)
    animations.append(build_anim(
        "Sit_Chair_Idle",
        [0.0, 0.65, 1.3, 1.95, 2.6],
        {
            "thigh_l": [(-1.46, 0.0, -0.04)] * 5,
            "thigh_r": [(-1.46, 0.0, 0.04)] * 5,
            "calf_l": [(1.46, 0.0, 0.0)] * 5,
            "calf_r": [(1.46, 0.0, 0.0)] * 5,
            "spine_01": [(0.05, 0.0, 0.0), (0.06, 0.0, 0.0), (0.05, 0.0, 0.0), (0.06, 0.0, 0.0), (0.05, 0.0, 0.0)],
            "upperarm_l": [(-0.28, -0.05, -0.64)] * 5,
            "upperarm_r": [(-0.28, 0.05, 0.64)] * 5,
            "lowerarm_l": [(-0.34, -0.78, -0.20), (-0.28, -0.78, -0.20), (-0.36, -0.78, -0.20), (-0.29, -0.78, -0.20), (-0.34, -0.78, -0.20)],
            "lowerarm_r": [(-0.28, 0.78, 0.20), (-0.36, 0.78, 0.20), (-0.29, 0.78, 0.20), (-0.34, 0.78, 0.20), (-0.28, 0.78, 0.20)],
            "hand_l": [(0.08, 0.05, 0.55)] * 5,
            "hand_r": [(0.08, -0.05, -0.55)] * 5,
            "head": [(0.08, -0.04, 0.0), (0.10, 0.0, 0.0), (0.08, 0.04, 0.0), (0.10, 0.0, 0.0), (0.08, -0.04, 0.0)],
        },
        {"pelvis": [pelvis_seat] * 5},
    ))

    animations.append(build_anim(
        "Interact",
        [0.0, 0.35, 0.65, 1.0],
        {
            "upperarm_l": [(0.02, 0.04, -0.68)] * 4,
            "upperarm_r": [(0.02, -0.04, 0.68), (-0.52, -0.15, 0.48), (-0.48, 0.05, 0.50), (0.02, -0.04, 0.68)],
            "lowerarm_r": [(-0.18, 0.14, 0.0), (-0.95, 0.0, 0.0), (-0.80, 0.0, 0.12), (-0.18, 0.14, 0.0)],
            "thigh_l": [(0.0, 0.0, -0.05)] * 4,
            "thigh_r": [(0.0, 0.0, 0.05)] * 4,
            "head": [(0.0, 0.0, 0.0), (-0.06, 0.03, 0.0), (-0.04, -0.02, 0.0), (0.0, 0.0, 0.0)],
        },
        {"pelvis": [pelvis_rest] * 4},
    ))

    animations.append(build_anim(
        "Cheer",
        [0.0, 0.35, 0.70, 1.0],
        {
            "upperarm_l": [(0.02, 0.04, -0.68), (-0.85, 0.0, -0.25), (-0.75, 0.0, -0.35), (0.02, 0.04, -0.68)],
            "upperarm_r": [(0.02, -0.04, 0.68), (-0.85, 0.0, 0.25), (-0.75, 0.0, 0.35), (0.02, -0.04, 0.68)],
            "lowerarm_l": [(-0.18, -0.14, 0.0), (-0.55, 0.0, 0.0), (-0.45, 0.0, 0.0), (-0.18, -0.14, 0.0)],
            "lowerarm_r": [(-0.18, 0.14, 0.0), (-0.55, 0.0, 0.0), (-0.45, 0.0, 0.0), (-0.18, 0.14, 0.0)],
            "thigh_l": [(0.0, 0.0, -0.05)] * 4,
            "thigh_r": [(0.0, 0.0, 0.05)] * 4,
            "head": [(0.0, 0.0, 0.0), (-0.08, 0.0, 0.0), (-0.06, 0.0, 0.0), (0.0, 0.0, 0.0)],
        },
        {"pelvis": [pelvis_rest] * 4},
    ))

    gltf = pygltflib.GLTF2(
        asset=pygltflib.Asset(version="2.0", generator="StartupSimulator-MakeHuman-Pipeline"),
        buffers=[pygltflib.Buffer(byteLength=len(bin_buf))],
        bufferViews=buffer_views,
        accessors=accessors,
        meshes=[pygltflib.Mesh(name="CharacterMesh", primitives=primitives)],
        materials=materials,
        nodes=nodes,
        skins=skins,
        animations=animations,
        scenes=[pygltflib.Scene(nodes=[root_node_idx])],
        scene=0,
    )
    gltf.set_binary_blob(bytes(bin_buf))
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    gltf.save_binary(out_path)
    return total_verts, total_tris


ARCHETYPES: Dict[str, Dict] = {
    "mh_chef_mario": {
        "morph": {"male_young": 0.60, "male_old": 0.40},
        "neck_style": "open_v",
        "short_sleeves": True,
        "apron": True,
        "hat": "chef",
        "mustache": True,
    },
    "mh_baker_bruno": {
        "morph": {"male_young": 0.30, "male_old": 0.70},
        "neck_style": "open_v",
        "rolled_sleeves": True,
        "apron": True,
        "hat": "baker",
        "mustache": True,
    },
    "mh_female_skirt_apron": {
        "morph": {"female_young": 1.0},
        "neck_style": "crew",
        "skirt": True,
        "apron": True,
        "hair_style": "updo_wavy",
    },
    "mh_female_ponytail_apron": {
        "morph": {"female_young": 1.0},
        "neck_style": "crew",
        "apron": True,
        "hair_style": "ponytail",
    },
    "mh_female_bob_vest": {
        "morph": {"female_young": 1.0},
        "neck_style": "collar",
        "vest": True,
        "hair_style": "bob",
        "glasses": True,
    },
    "mh_female_seated": {
        "morph": {"female_young": 1.0},
        "neck_style": "crew",
        "hair_style": "ponytail",
        "shoe_style": "sneaker_white",
    },
    "mh_male_tech_vest": {
        "morph": {"male_young": 1.0},
        "neck_style": "collar",
        "vest": True,
        "hair_style": "quiff",
        "glasses": True,
        "shoe_style": "sneaker_white",
    },
    "mh_male_engineer_hardhat": {
        "morph": {"male_young": 0.35, "male_old": 0.65},
        "neck_style": "collar",
        "rolled_sleeves": True,
        "vest": True,
        "hat": "hardhat",
        "mustache": True,
        "glasses": True,
    },
    "mh_male_suit": {
        "morph": {"male_young": 0.60, "male_old": 0.40},
        "neck_style": "collar",
        "suit_jacket": True,
        "tie": True,
        "hair_style": "short",
        "glasses": True,
    },
    "mh_male_hoodie": {
        "morph": {"male_young": 1.0},
        "neck_style": "hoodie",
        "hair_style": "quiff",
        "glasses": True,
        "shoe_style": "sneaker_white",
    },
}


def main() -> None:
    print("Loading MakeHuman CC0 base assets from:", MH_ASSET_DIR)
    mh = MHBaseData()
    for name, cfg in ARCHETYPES.items():
        cb = assemble_archetype(mh, cfg)
        out_path = os.path.join(OUT_DIR, f"{name}.glb")
        nv, nt = export_character_glb(cb, out_path)
        size_kb = os.path.getsize(out_path) / 1024.0
        min_skin = min(float(c[0][:, 1].min()) for c in cb.surfaces["skin"]) if "skin" in cb.surfaces else 9.9
        print(f"  Generated {name}.glb -> {nv} verts, {nt} tris ({nt*3} faces), {size_kb:.1f} KB, min_skin_y={min_skin:.3f}")
        assert 2500 <= nt < 11900, f"{name} tri count {nt} out of v1_4_overhaul bounds [2500, 11900)"


if __name__ == "__main__":
    main()
