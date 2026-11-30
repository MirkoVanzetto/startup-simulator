class_name VillageCharacters
extends RefCounted
## VillageCharacters - Caricatore di personaggi MakeHuman CC0 (.glb) leggeri e riggati (~5.5k vertici, Skeleton3D).
## Preserva la gerarchia attesa da test e interazioni (Model -> Skeleton3D/BodyMesh, HeadPivot BoneAttachment3D, AnimationPlayer).

const ARCHETYPES := {
	"chef_mario": "res://assets/models/characters/mh_chef_mario.glb",
	"baker_bruno": "res://assets/models/characters/mh_baker_bruno.glb",
	"female_skirt_apron": "res://assets/models/characters/mh_female_skirt_apron.glb",
	"female_ponytail_apron": "res://assets/models/characters/mh_female_ponytail_apron.glb",
	"female_bob_vest": "res://assets/models/characters/mh_female_bob_vest.glb",
	"female_seated": "res://assets/models/characters/mh_female_seated.glb",
	"male_tech_vest": "res://assets/models/characters/mh_male_tech_vest.glb",
	"male_engineer_hardhat": "res://assets/models/characters/mh_male_engineer_hardhat.glb",
	"male_suit": "res://assets/models/characters/mh_male_suit.glb",
	"male_hoodie": "res://assets/models/characters/mh_male_hoodie.glb",
}

static var _scene_cache: Dictionary = {}
static var _cleaned_mesh_cache: Dictionary = {}

static func build(parent: Node3D, opts: Dictionary = {}) -> Node3D:
	var custom_glb := str(opts.get("custom_glb", ""))
	if custom_glb != "":
		return _build_custom_glb_character(parent, custom_glb, opts)

	var arch_key := _select_archetype(opts)
	var scene_path: String = str(ARCHETYPES.get(arch_key, ARCHETYPES["male_hoodie"]))
	var packed := _load_archetype_scene(scene_path)
	if packed == null:
		push_error("VillageCharacters: impossibile caricare archetipo %s (%s)" % [arch_key, scene_path])
		var fallback := Node3D.new()
		fallback.name = "Model"
		parent.add_child(fallback)
		return fallback

	var model := packed.instantiate() as Node3D
	model.name = "Model"
	parent.add_child(model)

	var skel := model.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel != null and skel.get_node_or_null("HeadPivot") == null:
		var head_idx := skel.find_bone("head")
		if head_idx >= 0:
			var head_pivot := BoneAttachment3D.new()
			head_pivot.name = "HeadPivot"
			head_pivot.bone_name = "head"
			skel.add_child(head_pivot)

	var body_mi := model.find_child("BodyMesh", true, false) as MeshInstance3D
	if body_mi != null and body_mi.mesh != null:
		body_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var base_clean := _get_cleaned_mesh(arch_key, body_mi.mesh)
		var mesh_dup := base_clean.duplicate(false) as ArrayMesh
		if mesh_dup != null:
			_apply_surface_materials(mesh_dup, opts)
			body_mi.mesh = mesh_dup

	var is_seated := bool(opts.get("seated", false))
	var is_typing := bool(opts.get("typing", false))
	var ap := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap != null:
		if ap.has_animation_library(""):
			var src_lib := ap.get_animation_library("")
			if src_lib != null:
				var dup_lib := src_lib.duplicate(true) as AnimationLibrary
				ap.remove_animation_library("")
				ap.add_animation_library("", dup_lib)
		if skel != null:
			_build_procedural_library(ap, skel, is_seated)
		for loop_anim in ["Idle", "Sit_Chair_Idle", "Sit_Typing", "Walk", "WalkHoldBox", "Talk"]:
			if ap.has_animation(loop_anim):
				var anim_res := ap.get_animation(loop_anim)
				if anim_res != null:
					anim_res.loop_mode = Animation.LOOP_LINEAR
		var default_anim := "Sit_Typing" if (is_seated and is_typing) else ("Sit_Chair_Idle" if is_seated else "Idle")
		ap.set_meta("base_loop_anim", default_anim)
		if ap.has_animation(default_anim):
			ap.assigned_animation = default_anim
			ap.play(default_anim)
			ap.advance(0.0)
			var cb := _on_anim_finished.bind(ap, default_anim)
			if not ap.animation_finished.is_connected(cb):
				ap.animation_finished.connect(cb)

	return model

static func _build_custom_glb_character(parent: Node3D, glb_path: String, opts: Dictionary) -> Node3D:
	var model := Node3D.new()
	model.name = "Model"
	parent.add_child(model)
	var packed := _load_archetype_scene(glb_path)
	if packed == null:
		push_error("VillageCharacters: impossibile caricare custom GLB %s" % glb_path)
		return model

	var custom_vis := Node3D.new()
	custom_vis.name = "CustomVisual"
	var target_h := float(opts.get("height", 1.74))
	# mario compresso_edited.glb: piedi a Y=-1.0 in unità locali, quindi +1.0 interno a CustomVisual li tiene a Y=0.0 anche se CustomVisual viene animato attorno a ZERO
	custom_vis.scale = Vector3.ONE * target_h
	custom_vis.position = Vector3.ZERO
	model.add_child(custom_vis)

	var vis := packed.instantiate() as Node3D
	vis.name = "GlbInstance"
	vis.position = Vector3(0.0, 1.0, 0.0)
	for nested_ap in vis.find_children("*", "AnimationPlayer", true, false):
		nested_ap.queue_free()
	custom_vis.add_child(vis)

	for child in vis.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if mi.mesh != null:
			var dup_m := mi.mesh.duplicate(false) as ArrayMesh
			for si in range(dup_m.get_surface_count()):
				var mat := dup_m.surface_get_material(si)
				if mat is StandardMaterial3D:
					var smat := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
					smat.roughness = maxf(smat.roughness, 0.78)
					smat.metallic = 0.0
					smat.cull_mode = BaseMaterial3D.CULL_DISABLED
					dup_m.surface_set_material(si, smat)
			mi.mesh = dup_m

	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	model.add_child(ap)
	var lib := AnimationLibrary.new()
	var base_sc := Vector3.ONE * target_h

	var reset_anim := Animation.new()
	reset_anim.length = 0.1
	var r_p := reset_anim.add_track(Animation.TYPE_POSITION_3D)
	reset_anim.track_set_path(r_p, "CustomVisual")
	reset_anim.position_track_insert_key(r_p, 0.0, Vector3.ZERO)
	var r_s := reset_anim.add_track(Animation.TYPE_SCALE_3D)
	reset_anim.track_set_path(r_s, "CustomVisual")
	reset_anim.scale_track_insert_key(r_s, 0.0, base_sc)
	lib.add_animation(&"RESET", reset_anim)

	var idle_anim := Animation.new()
	idle_anim.length = 2.6
	idle_anim.loop_mode = Animation.LOOP_LINEAR
	var tr_ip := idle_anim.add_track(Animation.TYPE_POSITION_3D)
	idle_anim.track_set_path(tr_ip, "CustomVisual")
	idle_anim.position_track_insert_key(tr_ip, 0.0, Vector3.ZERO)
	idle_anim.position_track_insert_key(tr_ip, 2.6, Vector3.ZERO)
	var tr_s := idle_anim.add_track(Animation.TYPE_SCALE_3D)
	idle_anim.track_set_path(tr_s, "CustomVisual")
	idle_anim.scale_track_insert_key(tr_s, 0.0, base_sc)
	idle_anim.scale_track_insert_key(tr_s, 1.3, base_sc * Vector3(1.012, 1.008, 1.012))
	idle_anim.scale_track_insert_key(tr_s, 2.6, base_sc)
	lib.add_animation(&"Idle", idle_anim)

	var int_anim := Animation.new()
	int_anim.length = 0.75
	int_anim.loop_mode = Animation.LOOP_NONE
	var tr_p := int_anim.add_track(Animation.TYPE_POSITION_3D)
	int_anim.track_set_path(tr_p, "CustomVisual")
	int_anim.position_track_insert_key(tr_p, 0.0, Vector3.ZERO)
	int_anim.position_track_insert_key(tr_p, 0.22, Vector3(0.0, 0.035, 0.03))
	int_anim.position_track_insert_key(tr_p, 0.75, Vector3.ZERO)
	var tr_is := int_anim.add_track(Animation.TYPE_SCALE_3D)
	int_anim.track_set_path(tr_is, "CustomVisual")
	int_anim.scale_track_insert_key(tr_is, 0.0, base_sc)
	int_anim.scale_track_insert_key(tr_is, 0.22, base_sc * Vector3(1.01, 1.015, 1.01))
	int_anim.scale_track_insert_key(tr_is, 0.75, base_sc)
	lib.add_animation(&"Interact", int_anim)

	var cheer_anim := Animation.new()
	cheer_anim.length = 0.85
	cheer_anim.loop_mode = Animation.LOOP_NONE
	var tr_cp := cheer_anim.add_track(Animation.TYPE_POSITION_3D)
	cheer_anim.track_set_path(tr_cp, "CustomVisual")
	cheer_anim.position_track_insert_key(tr_cp, 0.0, Vector3.ZERO)
	cheer_anim.position_track_insert_key(tr_cp, 0.25, Vector3(0.0, 0.08, 0.0))
	cheer_anim.position_track_insert_key(tr_cp, 0.85, Vector3.ZERO)
	var tr_cs := cheer_anim.add_track(Animation.TYPE_SCALE_3D)
	cheer_anim.track_set_path(tr_cs, "CustomVisual")
	cheer_anim.scale_track_insert_key(tr_cs, 0.0, base_sc)
	cheer_anim.scale_track_insert_key(tr_cs, 0.25, base_sc * Vector3(1.02, 1.02, 1.02))
	cheer_anim.scale_track_insert_key(tr_cs, 0.85, base_sc)
	lib.add_animation(&"Cheer", cheer_anim)

	ap.add_animation_library("", lib)
	ap.set_meta("base_loop_anim", "Idle")
	ap.play("Idle")
	var cb := _on_anim_finished.bind(ap, "Idle")
	if not ap.animation_finished.is_connected(cb):
		ap.animation_finished.connect(cb)
	return model

static func _get_cleaned_mesh(arch_key: String, src_mesh: Mesh) -> ArrayMesh:
	var arr_src := src_mesh as ArrayMesh
	if arr_src == null:
		return ArrayMesh.new()
	if _cleaned_mesh_cache.has(arch_key):
		return _cleaned_mesh_cache[arch_key] as ArrayMesh
	_cleaned_mesh_cache[arch_key] = arr_src
	return arr_src

static func play_interact(npc: Node) -> void:
	if npc == null or not is_instance_valid(npc):
		return
	var ap := npc.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap == null:
		return
	if ap.has_animation("Interact"):
		ap.play("Interact")
	elif ap.has_animation("Cheer"):
		ap.play("Cheer")

## Punto palmo (centro mano) in coordinate globali: polso + direzione avambraccio→mano * 7.5cm
static func palm_global(skel: Skeleton3D, side: String) -> Vector3:
	var hi := skel.find_bone("hand_" + side)
	var li := skel.find_bone("lowerarm_" + side)
	if hi < 0 or li < 0:
		return skel.global_position
	var hp := skel.global_transform * skel.get_bone_global_pose(hi).origin
	var lp := skel.global_transform * skel.get_bone_global_pose(li).origin
	var dir := hp - lp
	if dir.length_squared() < 1e-6:
		return hp
	return hp + dir.normalized() * 0.075

## Appoggia un oggetto tenuto con due mani (es. cartone pizza) esattamente sopra i palmi animati.
static func place_held_box(skel: Skeleton3D, box: Node3D, holder: Node3D, half_thickness: float = 0.025) -> void:
	if skel == null or box == null or not is_instance_valid(box):
		return
	var pl := palm_global(skel, "l")
	var pr := palm_global(skel, "r")
	var mid := (pl + pr) * 0.5
	var yaw := holder.global_rotation.y
	box.global_transform = Transform3D(Basis(Vector3.UP, yaw), mid + Vector3(0.0, half_thickness + 0.028, 0.0))

static func _on_anim_finished(finished_name: StringName, ap: AnimationPlayer, fallback_anim: String) -> void:
	if not is_instance_valid(ap):
		return
	var target_anim := str(ap.get_meta("base_loop_anim", fallback_anim))
	if str(finished_name) != target_anim and ap.has_animation(target_anim):
		ap.play(target_anim)

## ------------------------------------------------------------------ Animazioni procedurali con pose-solver delle braccia
## Le braccia sono risolte "a mira" (direzione gomito/polso + orientamento palmo nello spazio torso) invece che con
## angoli di Eulero ciechi: le mani pendono morbide lungo i fianchi coi palmi verso le cosce, il polso è leggermente
## flesso e i cartoni/oggetti tenuti in mano poggiano davvero sui palmi.

const REST_PALM_L := Vector3(-0.72, -0.69, 0.045)

static func _skel_rel_path(ap: AnimationPlayer, skel: Skeleton3D) -> String:
	var root_node := ap.get_node_or_null(ap.root_node)
	return String(root_node.get_path_to(skel)) if root_node != null else "CharacterRoot/Skeleton3D"

static func _mirror(v: Vector3) -> Vector3:
	return Vector3(-v.x, v.y, v.z)

static func _arc(a: Vector3, b: Vector3) -> Quaternion:
	var an := a.normalized()
	var bn := b.normalized()
	var d := an.dot(bn)
	if d > 0.99999:
		return Quaternion.IDENTITY
	if d < -0.99999:
		var ax := an.cross(Vector3.UP)
		if ax.length_squared() < 1e-6:
			ax = an.cross(Vector3.RIGHT)
		return Quaternion(ax.normalized(), PI)
	return Quaternion(an, bn)

static func _perp(v: Vector3, axis: Vector3) -> Vector3:
	return v - axis * v.dot(axis)

## Restituisce [upperarm, lowerarm, hand] come rotazioni locali. Le direzioni sono sempre espresse per il braccio
## SINISTRO (+X = esterno) e vengono specchiate automaticamente per il destro.
static func _solve_arm(skel: Skeleton3D, side: String, d_u_l: Vector3, d_l_l: Vector3, palm_l: Vector3, wrist_flex: float = 0.14, wrist_dev: float = 0.0) -> Array:
	var is_r := side == "r"
	var d_u := (_mirror(d_u_l) if is_r else d_u_l).normalized()
	var d_l := (_mirror(d_l_l) if is_r else d_l_l).normalized()
	var palm := (_mirror(palm_l) if is_r else palm_l).normalized()
	var s := skel.get_bone_global_rest(skel.find_bone("upperarm_" + side)).origin
	var e := skel.get_bone_global_rest(skel.find_bone("lowerarm_" + side)).origin
	var w := skel.get_bone_global_rest(skel.find_bone("hand_" + side)).origin
	var e0 := (e - s).normalized()
	var w0 := (w - e).normalized()
	var p0 := (_mirror(REST_PALM_L) if is_r else REST_PALM_L).normalized()
	# Avambraccio: direzione + prono-supinazione per orientare il palmo
	var gl := _arc(w0, d_l)
	var pc := _perp(gl * p0, d_l)
	var pd := _perp(palm, d_l)
	if pc.length_squared() > 1e-6 and pd.length_squared() > 1e-6:
		gl = Quaternion(d_l, pc.normalized().signed_angle_to(pd.normalized(), d_l)) * gl
	# Braccio: direzione + metà della torsione dell'avambraccio (gomito senza effetto "caramella")
	var gu := _arc(e0, d_u)
	var pu := _perp(gu * p0, d_u)
	var pl := _perp(gl * p0, d_u)
	if pu.length_squared() > 1e-6 and pl.length_squared() > 1e-6:
		gu = Quaternion(d_u, pu.normalized().signed_angle_to(pl.normalized(), d_u) * 0.5) * gu
	# Polso: flessione morbida verso il palmo + deviazione laterale
	var pf := (gl * p0).normalized()
	var flex_axis := d_l.cross(pf)
	var gh := gl
	if flex_axis.length_squared() > 1e-6:
		gh = Quaternion(flex_axis.normalized(), wrist_flex) * gh
	if absf(wrist_dev) > 1e-4:
		gh = Quaternion(pf, wrist_dev * (-1.0 if is_r else 1.0)) * gh
	return [gu.normalized(), (gu.inverse() * gl).normalized(), (gl.inverse() * gh).normalized()]

## Braccio rilassato pendente: fwd = oscillazione avanti (rad), bend = flessione gomito (rad)
static func _hang(fwd: float, bend: float, outward: float = 0.13, palm_back: float = 0.25, flex: float = 0.16) -> Dictionary:
	return {
		"u": Vector3(outward, -cos(fwd), sin(fwd)),
		"l": Vector3(outward * 0.55, -cos(fwd + bend), sin(fwd + bend)),
		"p": Vector3(-1.0, 0.0, -palm_back),
		"f": flex,
	}

static func _arm(u: Vector3, l: Vector3, p: Vector3, f: float = 0.12, dev: float = 0.0) -> Dictionary:
	return {"u": u, "l": l, "p": p, "f": f, "dev": dev}

static func _add_arm_tracks(anim: Animation, skel: Skeleton3D, skel_rel: String, times: Array, poses_l: Array, poses_r: Array) -> void:
	for side in ["l", "r"]:
		var poses: Array = poses_l if side == "l" else poses_r
		var tr_u := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(tr_u, "%s:upperarm_%s" % [skel_rel, side])
		var tr_l := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(tr_l, "%s:lowerarm_%s" % [skel_rel, side])
		var tr_h := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(tr_h, "%s:hand_%s" % [skel_rel, side])
		for i in range(times.size()):
			var p: Dictionary = poses[i]
			var q: Array = _solve_arm(skel, side, p["u"], p["l"], p["p"], float(p.get("f", 0.14)), float(p.get("dev", 0.0)))
			anim.rotation_track_insert_key(tr_u, float(times[i]), q[0])
			anim.rotation_track_insert_key(tr_l, float(times[i]), q[1])
			anim.rotation_track_insert_key(tr_h, float(times[i]), q[2])

static func _add_euler_tracks(anim: Animation, skel: Skeleton3D, skel_rel: String, times: Array, tracks: Dictionary) -> void:
	for bn in tracks:
		if skel.find_bone(bn) < 0:
			continue
		var tr := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(tr, "%s:%s" % [skel_rel, bn])
		var arr: Array = tracks[bn]
		for i in range(times.size()):
			anim.rotation_track_insert_key(tr, float(times[i]), Basis.from_euler(arr[i], EULER_ORDER_ZYX).get_rotation_quaternion())

static func _add_pelvis_track(anim: Animation, skel_rel: String, times: Array, positions: Array) -> void:
	var tr := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(tr, "%s:pelvis" % skel_rel)
	for i in range(times.size()):
		anim.position_track_insert_key(tr, float(times[i]), positions[i])

static func _pelvis_rest(skel: Skeleton3D) -> Vector3:
	var pi_idx := skel.find_bone("pelvis")
	return skel.get_bone_rest(pi_idx).origin if pi_idx >= 0 else Vector3(0.0, 0.90, 0.0)

static func _rep(v: Variant, n: int) -> Array:
	var a: Array = []
	for _i in range(n):
		a.append(v)
	return a

static func _set_anim(lib: AnimationLibrary, anim_name: String, anim: Animation) -> void:
	if lib.has_animation(StringName(anim_name)):
		lib.remove_animation(StringName(anim_name))
	lib.add_animation(StringName(anim_name), anim)

## Gambe/postura eretta di base (piedi paralleli, peso centrato) per n keyframe
static func _stand_legs(n: int) -> Dictionary:
	return {
		"thigh_l": _rep(Vector3(0.0, 0.0, -0.06), n),
		"thigh_r": _rep(Vector3(0.0, 0.0, 0.06), n),
		"foot_l": _rep(Vector3(0.0, -0.04, 0.0), n),
		"foot_r": _rep(Vector3(0.0, 0.04, 0.0), n),
	}

static func _build_procedural_library(ap: AnimationPlayer, skel: Skeleton3D, seated: bool) -> void:
	var lib := ap.get_animation_library("")
	if lib == null:
		return
	var sr := _skel_rel_path(ap, skel)
	var prest := _pelvis_rest(skel)
	_set_anim(lib, "Idle", _make_idle(skel, sr, prest))
	_set_anim(lib, "Interact", _make_interact(skel, sr, prest))
	_set_anim(lib, "Talk", _make_talk(skel, sr, prest))
	_set_anim(lib, "Cheer", _make_cheer(skel, sr, prest))
	if seated:
		_set_anim(lib, "Sit_Typing", _make_sit_typing(skel, sr, prest))
		_set_anim(lib, "Sit_Chair_Idle", _make_sit_idle(skel, sr, prest))
	else:
		var walk := _make_walk(skel, sr, prest, false)
		_set_anim(lib, "Walk", walk)
		_set_anim(lib, "WalkHoldBox", _make_walk(skel, sr, prest, true))

static func _make_idle(skel: Skeleton3D, sr: String, prest: Vector3) -> Animation:
	var anim := Animation.new()
	anim.length = 3.2
	anim.loop_mode = Animation.LOOP_LINEAR
	var times: Array = [0.0, 1.6, 3.2]
	_add_pelvis_track(anim, sr, times, [prest, prest + Vector3(0.004, -0.003, 0.0), prest])
	var tracks := _stand_legs(3)
	tracks["spine_02"] = [Vector3(0.0, 0.0, 0.0), Vector3(0.018, 0.0, 0.0), Vector3(0.0, 0.0, 0.0)]
	tracks["spine_03"] = [Vector3(0.0, 0.0, 0.0), Vector3(-0.012, 0.0, 0.0), Vector3(0.0, 0.0, 0.0)]
	tracks["head"] = [Vector3(0.0, -0.04, 0.0), Vector3(-0.015, 0.05, 0.01), Vector3(0.0, -0.04, 0.0)]
	_add_euler_tracks(anim, skel, sr, times, tracks)
	_add_arm_tracks(anim, skel, sr, times,
		[_hang(0.02, 0.20, 0.16), _hang(0.035, 0.25, 0.165), _hang(0.02, 0.20, 0.16)],
		[_hang(0.0, 0.17, 0.155, 0.32), _hang(0.012, 0.22, 0.16, 0.30), _hang(0.0, 0.17, 0.155, 0.32)])
	return anim

static func _make_walk(skel: Skeleton3D, sr: String, prest: Vector3, hold_box: bool) -> Animation:
	var anim := Animation.new()
	anim.length = 0.96
	anim.loop_mode = Animation.LOOP_LINEAR
	var times: Array = [0.0, 0.12, 0.24, 0.36, 0.48, 0.60, 0.72, 0.84, 0.96]
	var p_dy: Array = [-0.014, -0.004, 0.012, 0.002, -0.014, -0.004, 0.012, 0.002, -0.014]
	var pel: Array = []
	for i in range(times.size()):
		pel.append(prest + Vector3(0.0, float(p_dy[i]), 0.0))
	_add_pelvis_track(anim, sr, times, pel)
	var sw: Array = [-1.0, -0.6, 0.0, 0.6, 1.0, 0.6, 0.0, -0.6, -1.0]
	var tracks := {
		"pelvis": [], "spine_01": [], "spine_02": [], "head": [], "clavicle_l": [], "clavicle_r": [],
		"thigh_l": [Vector3(-0.32, 0.0, -0.095), Vector3(-0.22, 0.0, -0.095), Vector3(-0.02, 0.0, -0.095), Vector3(0.18, 0.0, -0.095), Vector3(0.28, 0.0, -0.095), Vector3(0.20, 0.0, -0.095), Vector3(-0.06, 0.0, -0.095), Vector3(-0.26, 0.0, -0.095), Vector3(-0.32, 0.0, -0.095)],
		"thigh_r": [Vector3(0.28, 0.0, 0.095), Vector3(0.20, 0.0, 0.095), Vector3(-0.06, 0.0, 0.095), Vector3(-0.26, 0.0, 0.095), Vector3(-0.32, 0.0, 0.095), Vector3(-0.22, 0.0, 0.095), Vector3(-0.02, 0.0, 0.095), Vector3(0.18, 0.0, 0.095), Vector3(0.28, 0.0, 0.095)],
		"calf_l": [Vector3(0.06, 0, 0), Vector3(0.24, 0, 0), Vector3(0.10, 0, 0), Vector3(0.14, 0, 0), Vector3(0.42, 0, 0), Vector3(0.82, 0, 0), Vector3(0.62, 0, 0), Vector3(0.24, 0, 0), Vector3(0.06, 0, 0)],
		"calf_r": [Vector3(0.42, 0, 0), Vector3(0.82, 0, 0), Vector3(0.62, 0, 0), Vector3(0.24, 0, 0), Vector3(0.06, 0, 0), Vector3(0.24, 0, 0), Vector3(0.10, 0, 0), Vector3(0.14, 0, 0), Vector3(0.42, 0, 0)],
		"foot_l": [Vector3(-0.14, -0.095, 0), Vector3(0.03, -0.095, 0), Vector3(0.02, -0.095, 0), Vector3(0.08, -0.095, 0), Vector3(0.24, -0.095, 0), Vector3(0.18, -0.095, 0), Vector3(-0.04, -0.095, 0), Vector3(-0.10, -0.095, 0), Vector3(-0.14, -0.095, 0)],
		"foot_r": [Vector3(0.24, 0.095, 0), Vector3(0.18, 0.095, 0), Vector3(-0.04, 0.095, 0), Vector3(-0.10, 0.095, 0), Vector3(-0.14, 0.095, 0), Vector3(0.03, 0.095, 0), Vector3(0.02, 0.095, 0), Vector3(0.08, 0.095, 0), Vector3(0.24, 0.095, 0)],
	}
	var arm_l: Array = []
	var arm_r: Array = []
	for i in range(times.size()):
		var s: float = float(sw[i])
		var torso_k := 0.45 if hold_box else 1.0
		tracks["pelvis"].append(Vector3(0.0, -0.042 * s * torso_k, 0.008 * s))
		tracks["spine_01"].append(Vector3(0.01, 0.040 * s * torso_k, 0.0))
		tracks["spine_02"].append(Vector3(0.01, 0.032 * s * torso_k, 0.0))
		tracks["head"].append(Vector3(0.01 * absf(s), -0.026 * s * torso_k, 0.0))
		if hold_box:
			tracks["clavicle_l"].append(Vector3.ZERO)
			tracks["clavicle_r"].append(Vector3.ZERO)
			var bob := 0.015 * absf(s)
			# Avambracci in avanti quasi orizzontali, palmi verso l'alto sotto i lati del cartone pizza
			arm_l.append(_arm(Vector3(0.07, -0.90, 0.42), Vector3(-0.24, 0.03 + bob, 1.0), Vector3(-0.30, 1.0, 0.0), -0.10))
			arm_r.append(_arm(Vector3(0.07, -0.90, 0.42), Vector3(-0.24, 0.03 + bob, 1.0), Vector3(-0.30, 1.0, 0.0), -0.10))
		else:
			tracks["clavicle_l"].append(Vector3(0.0, -0.05 * s, 0.015 * s))
			tracks["clavicle_r"].append(Vector3(0.0, -0.05 * s, -0.015 * s))
			# Braccio sinistro avanti quando la gamba destra avanza (s>0 => sinistro avanti)
			var a_l := 0.30 * s
			var a_r := -0.30 * s
			arm_l.append(_hang(a_l, 0.20 + 0.30 * maxf(0.0, s), 0.14, 0.20, 0.14 + 0.06 * maxf(0.0, s)))
			arm_r.append(_hang(a_r, 0.20 + 0.30 * maxf(0.0, -s), 0.14, 0.20, 0.14 + 0.06 * maxf(0.0, -s)))
	_add_euler_tracks(anim, skel, sr, times, tracks)
	_add_arm_tracks(anim, skel, sr, times, arm_l, arm_r)
	return anim

static func _make_sit_typing(skel: Skeleton3D, sr: String, prest: Vector3) -> Animation:
	var anim := Animation.new()
	anim.length = 0.80
	anim.loop_mode = Animation.LOOP_LINEAR
	var times: Array = [0.0, 0.20, 0.40, 0.60, 0.80]
	var seat := Vector3(prest.x, prest.y * 0.675, -0.02)
	_add_pelvis_track(anim, sr, times, _rep(seat, 5))
	var tracks := {
		"thigh_l": _rep(Vector3(-1.22, 0.0, -0.05), 5),
		"thigh_r": _rep(Vector3(-1.22, 0.0, 0.05), 5),
		"calf_l": _rep(Vector3(1.22, 0.0, 0.0), 5),
		"calf_r": _rep(Vector3(1.22, 0.0, 0.0), 5),
		"spine_01": [Vector3(0.08, 0.0, 0.0), Vector3(0.09, 0.01, 0.0), Vector3(0.08, 0.0, 0.0), Vector3(0.09, -0.01, 0.0), Vector3(0.08, 0.0, 0.0)],
		"head": [Vector3(0.10, -0.02, 0.0), Vector3(0.12, 0.01, 0.0), Vector3(0.10, 0.02, 0.0), Vector3(0.12, -0.01, 0.0), Vector3(0.10, -0.02, 0.0)],
	}
	_add_euler_tracks(anim, skel, sr, times, tracks)
	var ups: Array = [0.18, 0.24, 0.16, 0.23, 0.18]
	var arm_l: Array = []
	var arm_r: Array = []
	for i in range(5):
		var ul: float = float(ups[i])
		var ur: float = float(ups[(i + 2) % 5])
		arm_l.append(_arm(Vector3(0.10, -0.93, 0.36), Vector3(-0.34, ul, 0.94), Vector3(0.12, -1.0, 0.0), 0.06 + ul * 0.6))
		arm_r.append(_arm(Vector3(0.10, -0.93, 0.36), Vector3(-0.34, ur, 0.94), Vector3(0.12, -1.0, 0.0), 0.06 + ur * 0.6))
	_add_arm_tracks(anim, skel, sr, times, arm_l, arm_r)
	return anim

static func _make_sit_idle(skel: Skeleton3D, sr: String, prest: Vector3) -> Animation:
	var anim := Animation.new()
	anim.length = 3.0
	anim.loop_mode = Animation.LOOP_LINEAR
	var times: Array = [0.0, 0.75, 1.5, 2.25, 3.0]
	var seat := Vector3(prest.x, prest.y * 0.66, -0.02)
	_add_pelvis_track(anim, sr, times, _rep(seat, 5))
	var tracks := {
		"thigh_l": _rep(Vector3(-1.46, 0.0, -0.04), 5),
		"thigh_r": _rep(Vector3(-1.46, 0.0, 0.04), 5),
		"calf_l": _rep(Vector3(1.46, 0.0, 0.0), 5),
		"calf_r": _rep(Vector3(1.46, 0.0, 0.0), 5),
		"spine_01": [Vector3(0.05, 0, 0), Vector3(0.06, 0, 0), Vector3(0.05, 0, 0), Vector3(0.06, 0, 0), Vector3(0.05, 0, 0)],
		"head": [Vector3(0.08, -0.04, 0), Vector3(0.10, 0.0, 0), Vector3(0.08, 0.04, 0), Vector3(0.10, 0.0, 0), Vector3(0.08, -0.04, 0)],
	}
	_add_euler_tracks(anim, skel, sr, times, tracks)
	var pose := _arm(Vector3(0.08, -0.95, 0.30), Vector3(-0.12, -0.45, 0.88), Vector3(-0.20, -1.0, 0.0), 0.10)
	_add_arm_tracks(anim, skel, sr, times, _rep(pose, 5), _rep(pose, 5))
	return anim

static func _make_interact(skel: Skeleton3D, sr: String, prest: Vector3) -> Animation:
	var anim := Animation.new()
	anim.length = 0.9
	anim.loop_mode = Animation.LOOP_NONE
	var times: Array = [0.0, 0.25, 0.55, 0.9]
	_add_pelvis_track(anim, sr, times, _rep(prest, 4))
	var tracks := _stand_legs(4)
	tracks["spine_02"] = [Vector3.ZERO, Vector3(0.03, -0.04, 0.0), Vector3(0.02, -0.02, 0.0), Vector3.ZERO]
	tracks["head"] = [Vector3(0.0, 0.0, 0.0), Vector3(0.06, 0.03, 0.0), Vector3(-0.03, -0.02, 0.0), Vector3(0.0, 0.0, 0.0)]
	_add_euler_tracks(anim, skel, sr, times, tracks)
	var rest_l := _hang(0.02, 0.20)
	var rest_r := _hang(0.0, 0.17, 0.125, 0.32)
	# Gesto della mano destra: palmo in su verso l'interlocutore ("Ecco a lei!")
	var g1 := _arm(Vector3(0.12, -0.80, 0.55), Vector3(-0.05, 0.10, 1.0), Vector3(-0.35, 1.0, 0.0), -0.05)
	var g2 := _arm(Vector3(0.14, -0.82, 0.50), Vector3(0.05, 0.02, 1.0), Vector3(-0.20, 1.0, 0.1), 0.05)
	_add_arm_tracks(anim, skel, sr, times, [rest_l, _hang(0.04, 0.26), _hang(0.03, 0.24), rest_l], [rest_r, g1, g2, rest_r])
	return anim

static func _make_talk(skel: Skeleton3D, sr: String, prest: Vector3) -> Animation:
	var anim := Animation.new()
	anim.length = 3.2
	anim.loop_mode = Animation.LOOP_LINEAR
	var times: Array = [0.0, 0.8, 1.6, 2.4, 3.2]
	_add_pelvis_track(anim, sr, times, [prest, prest + Vector3(0.005, 0, 0), prest, prest + Vector3(-0.005, 0, 0), prest])
	var tracks := _stand_legs(5)
	tracks["spine_02"] = [Vector3(0.0, 0.02, 0.0), Vector3(0.02, -0.03, 0.0), Vector3(0.0, 0.03, 0.0), Vector3(0.02, -0.02, 0.0), Vector3(0.0, 0.02, 0.0)]
	tracks["head"] = [Vector3(0.0, 0.06, 0.0), Vector3(0.05, -0.04, 0.02), Vector3(-0.02, 0.08, 0.0), Vector3(0.06, -0.02, -0.02), Vector3(0.0, 0.06, 0.0)]
	_add_euler_tracks(anim, skel, sr, times, tracks)
	var low_l := _hang(0.03, 0.30)
	var low_r := _hang(0.02, 0.26, 0.125, 0.3)
	var gest_a := _arm(Vector3(0.14, -0.95, 0.28), Vector3(0.0, -0.15, 1.0), Vector3(-0.55, 0.85, 0.0), 0.0)
	var gest_b := _arm(Vector3(0.16, -0.93, 0.32), Vector3(0.22, 0.05, 1.0), Vector3(-0.25, 1.0, 0.0), -0.08)
	_add_arm_tracks(anim, skel, sr, times, [gest_a, gest_b, low_l, gest_a, gest_a], [low_r, gest_a, gest_b, low_r, low_r])
	return anim

static func _make_cheer(skel: Skeleton3D, sr: String, prest: Vector3) -> Animation:
	var anim := Animation.new()
	anim.length = 0.9
	anim.loop_mode = Animation.LOOP_NONE
	var times: Array = [0.0, 0.28, 0.55, 0.9]
	_add_pelvis_track(anim, sr, times, [prest, prest + Vector3(0, 0.03, 0), prest + Vector3(0, 0.01, 0), prest])
	var tracks := _stand_legs(4)
	tracks["head"] = [Vector3.ZERO, Vector3(-0.10, 0.0, 0.0), Vector3(-0.06, 0.0, 0.0), Vector3.ZERO]
	_add_euler_tracks(anim, skel, sr, times, tracks)
	var r_l := _hang(0.02, 0.20)
	var r_r := _hang(0.0, 0.17, 0.125, 0.32)
	var up1 := _arm(Vector3(0.45, 0.85, 0.15), Vector3(0.20, 1.0, 0.12), Vector3(0.0, 0.0, 1.0), 0.0)
	var up2 := _arm(Vector3(0.50, 0.80, 0.18), Vector3(0.30, 1.0, 0.10), Vector3(0.0, 0.0, 1.0), 0.1)
	_add_arm_tracks(anim, skel, sr, times, [r_l, up1, up2, r_l], [r_r, up1, up2, r_r])
	return anim

static func _load_archetype_scene(path: String) -> PackedScene:
	if not _scene_cache.has(path):
		_scene_cache[path] = load(path)
	return _scene_cache[path] as PackedScene

static func _select_archetype(opts: Dictionary) -> String:
	var explicit := str(opts.get("archetype", ""))
	if explicit != "" and ARCHETYPES.has(explicit):
		return explicit

	var hat := str(opts.get("hat", ""))
	var female := bool(opts.get("female", false))
	var seated := bool(opts.get("seated", false))
	var skirt := bool(opts.get("skirt", false))
	var apron := str(opts.get("apron", ""))
	var vest := str(opts.get("vest", ""))
	var tie := str(opts.get("tie", ""))

	if hat == "chef":
		return "chef_mario"
	if hat == "baker":
		return "baker_bruno"
	if hat == "hardhat":
		return "male_engineer_hardhat"
	if female:
		if skirt:
			return "female_skirt_apron"
		if seated:
			return "female_seated"
		if apron != "":
			return "female_ponytail_apron"
		return "female_bob_vest"
	if tie != "":
		return "male_suit"
	if vest != "":
		return "male_tech_vest"
	return "male_hoodie"

static func _apply_surface_materials(mesh: ArrayMesh, opts: Dictionary) -> void:
	var female := bool(opts.get("female", false))
	var seated := bool(opts.get("seated", false))
	var hat := str(opts.get("hat", ""))
	var apron := str(opts.get("apron", ""))
	var vest := str(opts.get("vest", ""))
	var tie := str(opts.get("tie", ""))
	var hair_k := str(opts.get("hair", "hair_brown"))

	var brow_k := "eyebrow_dark"
	if hair_k in ["hair_blonde", "hair_auburn", "hair_chestnut"]:
		brow_k = "hair_brown"
	elif hair_k == "hair_salt":
		brow_k = "hair_salt"

	var default_shirt := "hoodie_teal" if (seated and not female) else "shirt_white"

	for si in range(mesh.get_surface_count()):
		var sname := mesh.surface_get_name(si)
		var mat_key := "shirt_white"
		match sname:
			"skin":
				mat_key = str(opts.get("skin", "skin"))
			"lip":
				mat_key = str(opts.get("lip", "lip_rose" if female else "lip_warm"))
			"hair":
				mat_key = hair_k
			"eyebrow":
				mat_key = brow_k
			"eye_white":
				mat_key = "eye_white"
			"iris":
				mat_key = str(opts.get("iris", "iris_brown"))
			"limbal_dark":
				mat_key = "limbal_dark"
			"shirt":
				mat_key = str(opts.get("shirt", default_shirt))
			"pants":
				mat_key = str(opts.get("pants", "denim"))
			"apron":
				if apron == "" or apron == "white":
					mat_key = "apron_white"
				else:
					mat_key = apron
			"vest":
				mat_key = "vest_charcoal" if vest == "" else vest
			"tie":
				mat_key = "shirt_sky" if tie == "" else tie
			"shoes":
				mat_key = str(opts.get("shoes", "leather"))
			"hat":
				if hat == "chef":
					mat_key = "hat_chef"
				elif hat == "baker":
					mat_key = "hat_baker"
				elif hat == "hardhat":
					mat_key = "safety_yellow"
				else:
					mat_key = "hat_chef"
			"ribbon":
				mat_key = str(opts.get("ribbon", "ribbon_red"))
			"glass_frame":
				mat_key = "glass_frame"
			_:
				if sname != "":
					mat_key = sname

		mesh.surface_set_material(si, VillageMaterials.mat(mat_key))
