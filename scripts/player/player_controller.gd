extends CharacterBody3D
## PlayerController - 3D First-Person controller with physics, interaction ray, and foley

@export var walk_speed: float = 3.6
@export var sprint_speed: float = 5.8
@export var jump_velocity: float = 4.2
@export var mouse_sensitivity: float = 0.0022
@export var gravity: float = 9.8

@onready var neck: Node3D = $Neck
@onready var camera: Camera3D = $Neck/Camera3D
@onready var interaction_ray: RayCast3D = $Neck/Camera3D/InteractionRay

var current_target: Interactable3D = null
var footstep_timer: float = 0.0
var step_interval: float = 0.45
var is_moving: bool = false
var ground_ray: RayCast3D = null

var _step_distance: float = 0.0
var _left_foot_next: bool = true
var _was_on_floor: bool = true
var _peak_fall_speed: float = 0.0

const VALID_SURFACES: Array[String] = ["grass", "stone", "wood", "tile", "asphalt", "metal"]
const WALK_STRIDE_METERS: float = 1.68
const SPRINT_STRIDE_METERS: float = 2.15
const MIN_LOOK_PITCH: float = -1.30899694 # -75 gradi verso il basso
const MAX_LOOK_PITCH: float = 1.30899694  # +75 gradi verso l'alto

var _look_pitch: float = 0.0
var _last_applied_pitch: float = 0.0

func _apply_level_look(reset_cam_yaw: bool = false) -> void:
	rotation.x = 0.0
	rotation.z = 0.0
	_look_pitch = clampf(_look_pitch, MIN_LOOK_PITCH, MAX_LOOK_PITCH)
	if is_instance_valid(neck):
		neck.rotation = Vector3(_look_pitch, 0.0, 0.0)
	_last_applied_pitch = _look_pitch
	if is_instance_valid(camera):
		if reset_cam_yaw:
			camera.rotation.y = 0.0
		camera.rotation.z = 0.0

func apply_look_delta(relative: Vector2) -> void:
	rotation.y = wrapf(rotation.y - relative.x * mouse_sensitivity, -PI, PI)
	_look_pitch = clampf(_look_pitch - relative.y * mouse_sensitivity, MIN_LOOK_PITCH, MAX_LOOK_PITCH)
	_apply_level_look(true)

func _ready() -> void:
	GameManager.player_node = self
	# Layer 1 (mondo) + layer 2 (interattivi): i muri bloccano il raggio di interazione
	interaction_ray.collision_mask = 3
	interaction_ray.enabled = true
	
	# Raggio verso il basso per riconoscere la superficie sotto i piedi (meta 'surface')
	ground_ray = RayCast3D.new()
	ground_ray.name = "GroundRay"
	ground_ray.position = Vector3(0, 0.5, 0)
	ground_ray.target_position = Vector3(0, -1.2, 0)
	ground_ray.collision_mask = 1 # Solo il mondo
	ground_ray.exclude_parent = true
	ground_ray.enabled = true
	add_child(ground_ray)
	_ensure_tool_rig()
	_ensure_phone_rig()
	if is_instance_valid(neck):
		_look_pitch = clampf(neck.rotation.x, MIN_LOOK_PITCH, MAX_LOOK_PITCH)
	_apply_level_look(true)

const PhoneUIScript := preload("res://scripts/ui/phone_ui.gd")
const RESPAWN_PLAZA_POS := Vector3(0.0, 0.25, 16.0)
const PHONE_HOLD_POS := Vector3(0.15, -0.055, -0.255)
const PHONE_HOLD_ROT := Vector3(-0.03, -0.16, 0.015)
const PHONE_HOLSTER_POS := Vector3(0.24, -0.46, -0.32)
const PHONE_HOLSTER_ROT := Vector3(0.65, -0.35, 0.20)

var _phone_rig: Node3D = null
var _phone_pivot: Node3D = null
var _phone_screen_mesh: MeshInstance3D = null
var _phone_viewport: SubViewport = null
var _phone_cam_vp: SubViewport = null
var _phone_lens_cam: Camera3D = null
var _phone_ui: PhoneUI = null
var _phone_open: bool = false
var _phone_anim: float = 0.0
var _phone_preview_accum: float = 0.0
var _rescue_cooldown: float = 0.0
var _sprint_course_cache: Node3D = null
var _sprint_pulse_t: float = 0.0

var _bike_cockpit: Node3D = null
var _bike_handlebar: Node3D = null
var _bike_front_wheel: Node3D = null
var _scooter_cockpit: Node3D = null
var _scooter_handlebar: Node3D = null
var _scooter_front_wheel: Node3D = null
var _bike_speed: float = 0.0
var _bike_steer: float = 0.0
var _bike_wheel_spin: float = 0.0
var _bike_cam_cache: Camera3D = null
var _bike_head_cache: Node3D = null
var _bike_signal_bound: bool = false

enum PickaxeSwingPhase { IDLE, WINDUP, STRIKE, RECOIL, RECOVER }
var _tool_rig: Node3D = null
var _arm_pivot: Node3D = null
var _scythe_rig: Node3D = null
var _scythe_arm_pivot: Node3D = null
var _drone_rig: Node3D = null
var _drone_pivot: Node3D = null
var _fuel_nozzle_rig: Node3D = null
var _drone_hover_t: float = 0.0
var _tool_signal_bound: bool = false
var _pickaxe_phase: int = PickaxeSwingPhase.IDLE
var _pickaxe_phase_t: float = 0.0
var _pickaxe_strike_fired: bool = false
var _pickaxe_bob_t: float = 0.0
var _pickaxe_cam_kick: float = 0.0
const PICKAXE_REST_POS := Vector3(0.32, -0.27, -0.45)
const PICKAXE_REST_ROT := Vector3(-0.12, 0.14, 0.06)
const SCYTHE_REST_ROT := Vector3(-0.16, 0.22, -0.18)

func _ensure_phone_rig() -> void:
	if _phone_rig == null or not is_instance_valid(_phone_rig):
		var cam_node: Node3D = camera if is_instance_valid(camera) else (get_node_or_null("Neck/Camera3D") as Node3D)
		if cam_node != null:
			_phone_rig = cam_node.get_node_or_null("FirstPersonPhoneRig") as Node3D
			if _phone_rig == null:
				_phone_rig = VillageProps.add_first_person_phone_rig(cam_node)
			_phone_pivot = _phone_rig.get_node_or_null("PhonePivot") as Node3D
			_phone_screen_mesh = _phone_rig.get_node_or_null("PhonePivot/ScreenMesh") as MeshInstance3D
			_phone_viewport = _phone_rig.get_node_or_null("PhoneViewport") as SubViewport
			_phone_cam_vp = _phone_rig.get_node_or_null("PhoneCameraViewport") as SubViewport
			_phone_lens_cam = _phone_rig.get_node_or_null("PhoneCameraViewport/PhoneLensCam") as Camera3D
	if _phone_viewport and is_instance_valid(_phone_viewport):
		_phone_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		_phone_ui = _phone_viewport.get_node_or_null("PhoneUI") as PhoneUI
		if _phone_ui == null:
			_phone_ui = PhoneUIScript.new()
			_phone_ui.name = "PhoneUI"
			_phone_viewport.add_child(_phone_ui)
			_phone_ui.close_requested.connect(func(): set_phone_open(false))
			_phone_ui.photo_snap_requested.connect(_on_phone_photo_snap)
		if _phone_cam_vp and is_instance_valid(_phone_cam_vp) and _phone_ui.has_method("set_camera_preview_texture"):
			_phone_ui.call("set_camera_preview_texture", _phone_cam_vp.get_texture())
		if _phone_screen_mesh and _phone_screen_mesh.material_override is StandardMaterial3D:
			var smat := _phone_screen_mesh.material_override as StandardMaterial3D
			if smat.albedo_texture == null:
				smat.albedo_texture = _phone_viewport.get_texture()
	if _phone_rig and is_instance_valid(_phone_rig):
		_phone_rig.visible = _phone_open or _phone_anim > 0.01

func is_phone_open() -> bool:
	return _phone_open

func toggle_phone() -> bool:
	return set_phone_open(not _phone_open)

func set_phone_open(open: bool) -> bool:
	_ensure_phone_rig()
	if _phone_open == open:
		return _phone_open
	_phone_open = open
	if _phone_open:
		if _phone_rig:
			_phone_rig.visible = true
		if _phone_ui:
			_phone_ui.refresh_all()
		# Nessun cursore libero: WASD+Mouse restano sempre attivi sul mondo, le frecce guidano il telefono!
		if GameManager.current_state == GameManager.GameState.FIRST_PERSON:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_click()
	else:
		if _phone_cam_vp and is_instance_valid(_phone_cam_vp):
			_phone_cam_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		if GameManager.current_state == GameManager.GameState.FIRST_PERSON:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_click()
	_sync_tool_rig_visibility()
	if is_instance_valid(EventBus) and EventBus.has_signal("tech_ops_updated"):
		EventBus.tech_ops_updated.emit()
	return _phone_open

func _on_phone_photo_snap() -> void:
	if is_instance_valid(TechOpsManager) and is_instance_valid(camera):
		var res := TechOpsManager.try_capture_torinogram_photo(camera, global_position)
		if _phone_ui:
			if _phone_ui.has_method("on_photo_captured_feedback"):
				_phone_ui.call("on_photo_captured_feedback", res)
			else:
				_phone_ui.refresh_all()

func _project_mouse_to_phone_viewport(mouse_pos: Vector2) -> Vector2:
	if not _phone_open or not is_instance_valid(camera) or not is_instance_valid(_phone_screen_mesh):
		return Vector2(-1.0, -1.0)
	var ray_origin := camera.project_ray_origin(mouse_pos)
	var ray_dir := camera.project_ray_normal(mouse_pos)
	var xform := _phone_screen_mesh.global_transform
	var plane_normal := xform.basis.z.normalized()
	var denom := ray_dir.dot(plane_normal)
	if absf(denom) < 0.0001:
		return Vector2(-1.0, -1.0)
	var t := (xform.origin - ray_origin).dot(plane_normal) / denom
	if t <= 0.0 or t > 1.5:
		return Vector2(-1.0, -1.0)
	var hit_world := ray_origin + ray_dir * t
	var local_hit := xform.affine_inverse() * hit_world
	var qm := _phone_screen_mesh.mesh as QuadMesh
	var qsize := qm.size if qm else Vector2(0.084, 0.154)
	var u := (local_hit.x / qsize.x) + 0.5
	var v := 0.5 - (local_hit.y / qsize.y)
	if u < -0.04 or u > 1.04 or v < -0.04 or v > 1.04:
		return Vector2(-1.0, -1.0)
	return Vector2(clampf(u, 0.0, 1.0) * 360.0, clampf(v, 0.0, 1.0) * 640.0)

func _forward_phone_pointer(vp_pos: Vector2, pressed: bool, is_button: bool) -> void:
	if not is_instance_valid(_phone_viewport) or vp_pos.x < 0.0:
		return
	var mv := InputEventMouseMotion.new()
	mv.position = vp_pos
	mv.global_position = vp_pos
	_phone_viewport.push_input(mv)
	if is_button:
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_LEFT
		mb.pressed = pressed
		mb.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		mb.position = vp_pos
		mb.global_position = vp_pos
		_phone_viewport.push_input(mb)

func _update_phone_pose(delta: float) -> void:
	if GameManager.current_state != GameManager.GameState.FIRST_PERSON and _phone_open:
		_phone_open = false
		_sync_tool_rig_visibility()
	var target_a := 1.0 if _phone_open else 0.0
	_phone_anim = move_toward(_phone_anim, target_a, delta * 6.5)
	if _phone_rig and is_instance_valid(_phone_rig):
		_phone_rig.visible = _phone_anim > 0.01
	if _phone_pivot and is_instance_valid(_phone_pivot):
		var s := _phone_anim * _phone_anim * (3.0 - 2.0 * _phone_anim)
		var horiz := Vector2(velocity.x, velocity.z).length()
		var bob_y := sin(_pickaxe_bob_t) * 0.003 * clampf(horiz / walk_speed, 0.0, 1.2)
		_phone_pivot.position = PHONE_HOLSTER_POS.lerp(PHONE_HOLD_POS + Vector3(0.0, bob_y, 0.0), s)
		_phone_pivot.rotation = PHONE_HOLSTER_ROT.lerp(PHONE_HOLD_ROT, s)

	var cam_app_active := _phone_open and _phone_ui != null and _phone_ui.current_page == "camera" and is_instance_valid(camera)
	if _phone_cam_vp and is_instance_valid(_phone_cam_vp):
		_phone_cam_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if cam_app_active else SubViewport.UPDATE_DISABLED
	if cam_app_active:
		if _phone_lens_cam and is_instance_valid(_phone_lens_cam):
			var fwd := -camera.global_transform.basis.z.normalized()
			_phone_lens_cam.global_transform = Transform3D(camera.global_transform.basis, camera.global_position + fwd * 0.48)
		_phone_preview_accum += delta
		if _phone_preview_accum >= 0.18:
			_phone_preview_accum = 0.0
			if is_instance_valid(TechOpsManager) and _phone_ui.has_method("update_framed_target_preview"):
				_phone_ui.call("update_framed_target_preview", TechOpsManager.preview_framed_landmark(camera, global_position))

func check_void_or_river_rescue() -> String:
	if _rescue_cooldown > 0.0:
		return ""
	# 1. Caduta nel Fiume Po -> salvataggio sui Murazzi con spruzzo d'acqua
	if global_position.z >= 65.5 and global_position.z <= 77.5 and global_position.x >= -112.0 and global_position.x <= 192.0:
		if global_position.y <= -0.36:
			_rescue_cooldown = 1.1
			var safe_x := clampf(global_position.x, -42.0, 74.0)
			global_position = Vector3(safe_x, 0.25, 64.2)
			velocity = Vector3.ZERO
			_peak_fall_speed = 0.0
			if is_instance_valid(SoundManager) and SoundManager.has_method("play_water_splash"):
				SoundManager.play_water_splash()
			if is_instance_valid(EventBus):
				EventBus.notification_posted.emit("Salvataggio dal Fiume Po", "Sei risalito sulla passeggiata in pietra dei Murazzi!", "info")
			return "river_po"
	# 2. Caduta sotto la mappa (vuoto) -> respawn automatico in Piazza San Carlo (o Piazza Città in Mappa 2)
	if global_position.y < -3.5:
		_rescue_cooldown = 1.1
		if global_position.x > 300.0 and is_instance_valid(TechOpsManager):
			global_position = TechOpsManager.CITY_ORIGIN + Vector3(0.0, 0.25, 0.0)
		else:
			global_position = RESPAWN_PLAZA_POS
		velocity = Vector3.ZERO
		rotation.y = 0.0
		_look_pitch = 0.0
		_apply_level_look(true)
		_peak_fall_speed = 0.0
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_click()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Respawn Piazza San Carlo", "Sei stato riportato in sicurezza nella piazza centrale di Torino.", "warning")
		return "void_plaza"
	# 3. Passaggio automatico Galleria del Moncenisio <-> Mappa 2 Città Direzionale
	if is_instance_valid(TechOpsManager) and TechOpsManager.is_map2_unlocked():
		if absf(global_position.x - 51.0) <= 3.6 and global_position.z <= -54.1:
			_rescue_cooldown = 1.5
			velocity = Vector3.ZERO
			TechOpsManager.travel_to_map2("tunnel")
			return "tunnel_to_city"
		if absf(global_position.x - TechOpsManager.CITY_ORIGIN.x) <= 4.5 and global_position.z <= -63.0:
			_rescue_cooldown = 1.5
			velocity = Vector3.ZERO
			TechOpsManager.travel_to_map1("tunnel")
			return "tunnel_to_village"
	return ""

func _update_bike_sprint_world(delta: float) -> void:
	if _sprint_course_cache == null or not is_instance_valid(_sprint_course_cache):
		_sprint_course_cache = get_tree().root.find_child("BikeSprintCourse", true, false) as Node3D
	var active := is_instance_valid(TechOpsManager) and TechOpsManager.bike_sprint_active
	if _sprint_course_cache and is_instance_valid(_sprint_course_cache):
		_sprint_course_cache.visible = active
		if active:
			_sprint_pulse_t += delta
			var cur_idx := TechOpsManager.bike_sprint_gate_idx
			for gi in range(TechOpsManager.BIKE_SPRINT_GATES.size()):
				var ring := _sprint_course_cache.get_node_or_null("BikeSprintRing_%d" % gi) as Node3D
				if ring:
					ring.visible = (gi >= cur_idx)
					ring.scale = Vector3.ONE * (1.0 + 0.07 * sin(_sprint_pulse_t * 5.0)) if gi == cur_idx else Vector3.ONE * 0.85
	if active and GameManager.current_state == GameManager.GameState.FIRST_PERSON:
		var idx := TechOpsManager.bike_sprint_gate_idx
		if idx >= 0 and idx < TechOpsManager.BIKE_SPRINT_GATES.size():
			var gp: Vector3 = TechOpsManager.BIKE_SPRINT_GATES[idx]
			if Vector2(global_position.x - gp.x, global_position.z - gp.z).length() <= 3.1:
				TechOpsManager.advance_bike_sprint_gate()

func _ensure_tool_rig() -> void:
	if _tool_rig == null or not is_instance_valid(_tool_rig):
		var cam_node: Node3D = camera if is_instance_valid(camera) else (get_node_or_null("Neck/Camera3D") as Node3D)
		if cam_node != null:
			_tool_rig = cam_node.get_node_or_null("FirstPersonToolRig") as Node3D
			if _tool_rig == null:
				_tool_rig = VillageProps.add_first_person_pickaxe_rig(cam_node)
			_arm_pivot = _tool_rig.get_node_or_null("ArmPivot") as Node3D
	if camera != null and (_scythe_rig == null or not is_instance_valid(_scythe_rig)):
		_scythe_rig = camera.get_node_or_null("FirstPersonScytheRig") as Node3D
		if _scythe_rig == null:
			_scythe_rig = VillageProps.add_first_person_scythe_rig(camera)
		_scythe_arm_pivot = _scythe_rig.get_node_or_null("ArmPivot") as Node3D
	if camera != null and (_drone_rig == null or not is_instance_valid(_drone_rig)):
		_drone_rig = camera.get_node_or_null("FirstPersonDroneRig") as Node3D
		if _drone_rig == null:
			_drone_rig = VillageProps.add_first_person_drone_rig(camera)
		_drone_pivot = _drone_rig.get_node_or_null("DronePivot") as Node3D
	if camera != null and (_fuel_nozzle_rig == null or not is_instance_valid(_fuel_nozzle_rig)):
		_fuel_nozzle_rig = camera.get_node_or_null("FirstPersonFuelNozzleRig") as Node3D
		if _fuel_nozzle_rig == null:
			_fuel_nozzle_rig = VillageProps.add_first_person_fuel_nozzle_rig(camera)
	if not _tool_signal_bound and is_instance_valid(EventBus):
		EventBus.tech_ops_updated.connect(_sync_tool_rig_visibility)
		EventBus.vehicle_changed.connect(func(_v): _sync_tool_rig_visibility())
		if EventBus.has_signal("held_tool_changed"):
			EventBus.held_tool_changed.connect(func(_tid): _sync_tool_rig_visibility())
		_tool_signal_bound = true
	_sync_tool_rig_visibility()

func _sync_tool_rig_visibility() -> void:
	var in_fp := (not _phone_open) and is_instance_valid(TechOpsManager) and GameManager.current_state == GameManager.GameState.FIRST_PERSON
	var hold_nozzle := in_fp and TechOpsManager.has_fuel_nozzle_in_hand and not TechOpsManager.is_refueling_scooter
	var show_rig := in_fp and (not hold_nozzle) and TechOpsManager.is_pickaxe_equipped()
	var show_scythe := in_fp and (not hold_nozzle) and TechOpsManager.is_scythe_equipped()
	var show_drone := in_fp and (not hold_nozzle) and TechOpsManager.is_drone_held()
	if _tool_rig and is_instance_valid(_tool_rig):
		_tool_rig.visible = show_rig
	if _scythe_rig and is_instance_valid(_scythe_rig):
		_scythe_rig.visible = show_scythe
	if _drone_rig and is_instance_valid(_drone_rig):
		_drone_rig.visible = show_drone
	if _fuel_nozzle_rig and is_instance_valid(_fuel_nozzle_rig):
		_fuel_nozzle_rig.visible = hold_nozzle
	if not (show_rig or show_scythe) and _pickaxe_phase != PickaxeSwingPhase.IDLE:
		_pickaxe_phase = PickaxeSwingPhase.IDLE
		_pickaxe_phase_t = 0.0
		_pickaxe_strike_fired = false
		_pickaxe_cam_kick = 0.0
		if _arm_pivot and is_instance_valid(_arm_pivot):
			_arm_pivot.position = PICKAXE_REST_POS
			_arm_pivot.rotation = PICKAXE_REST_ROT
		if is_instance_valid(camera):
			camera.rotation.x = 0.0
			camera.rotation.z = 0.0

func trigger_pickaxe_swing() -> bool:
	if GameManager.current_state != GameManager.GameState.FIRST_PERSON or _phone_open:
		return false
	if not is_instance_valid(TechOpsManager) or (not TechOpsManager.is_pickaxe_equipped() and not TechOpsManager.is_scythe_equipped()):
		return false
	if _pickaxe_phase != PickaxeSwingPhase.IDLE:
		return false
	_ensure_tool_rig()
	_pickaxe_phase = PickaxeSwingPhase.WINDUP
	_pickaxe_phase_t = 0.0
	_pickaxe_strike_fired = false
	return true

func _update_pickaxe_swing(delta: float) -> void:
	if _drone_rig and is_instance_valid(_drone_rig) and _drone_rig.visible and _drone_pivot and is_instance_valid(_drone_pivot):
		_drone_hover_t += delta * 2.8
		_drone_pivot.position = Vector3(0.24, -0.20 + sin(_drone_hover_t) * 0.012, -0.42)
		_drone_pivot.rotation = Vector3(0.18 + sin(_drone_hover_t * 0.7) * 0.03, -0.35, -0.05 + cos(_drone_hover_t * 0.85) * 0.03)
	var tool_vis := _tool_rig != null and is_instance_valid(_tool_rig) and _tool_rig.visible
	var scythe_vis := _scythe_rig != null and is_instance_valid(_scythe_rig) and _scythe_rig.visible
	if not tool_vis and not scythe_vis:
		return
	if _arm_pivot == null or not is_instance_valid(_arm_pivot):
		return

	var windup_pos := PICKAXE_REST_POS + Vector3(0.04, 0.11, 0.07)
	var windup_rot := PICKAXE_REST_ROT + Vector3(0.62, -0.10, -0.18)
	var strike_pos := PICKAXE_REST_POS + Vector3(-0.15, -0.09, -0.20)
	var strike_rot := PICKAXE_REST_ROT + Vector3(-1.05, 0.24, 0.26)
	var recoil_pos := PICKAXE_REST_POS + Vector3(-0.08, -0.03, -0.11)
	var recoil_rot := PICKAXE_REST_ROT + Vector3(-0.62, 0.16, 0.18)

	match _pickaxe_phase:
		PickaxeSwingPhase.IDLE:
			var horiz_spd := Vector2(velocity.x, velocity.z).length()
			var move_ratio := clampf(horiz_spd / walk_speed, 0.0, 1.4) if is_on_floor() else 0.0
			_pickaxe_bob_t += delta * (1.8 + move_ratio * 6.8)
			var bob_x := cos(_pickaxe_bob_t * 0.5) * (0.005 + 0.018 * move_ratio)
			var bob_y := sin(_pickaxe_bob_t) * (0.004 + 0.016 * move_ratio)
			_arm_pivot.position = PICKAXE_REST_POS + Vector3(bob_x, bob_y, 0.0)
			_arm_pivot.rotation = PICKAXE_REST_ROT + Vector3(sin(_pickaxe_bob_t) * 0.02 * (1.0 + move_ratio), 0.0, cos(_pickaxe_bob_t * 0.5) * 0.025 * move_ratio)
			_pickaxe_cam_kick = move_toward(_pickaxe_cam_kick, 0.0, delta * 10.0)

		PickaxeSwingPhase.WINDUP:
			_pickaxe_phase_t += delta
			var u := clampf(_pickaxe_phase_t / 0.09, 0.0, 1.0)
			var p := 1.0 - pow(1.0 - u, 2.0)
			_arm_pivot.position = PICKAXE_REST_POS.lerp(windup_pos, p)
			_arm_pivot.rotation = PICKAXE_REST_ROT.lerp(windup_rot, p)
			_pickaxe_cam_kick = lerpf(0.0, 0.022, p)
			if _pickaxe_phase_t >= 0.09:
				_pickaxe_phase = PickaxeSwingPhase.STRIKE
				_pickaxe_phase_t = 0.0

		PickaxeSwingPhase.STRIKE:
			_pickaxe_phase_t += delta
			var u := clampf(_pickaxe_phase_t / 0.10, 0.0, 1.0)
			var p := u * u
			_arm_pivot.position = windup_pos.lerp(strike_pos, p)
			_arm_pivot.rotation = windup_rot.lerp(strike_rot, p)
			_pickaxe_cam_kick = lerpf(0.022, -0.038, p)
			if u >= 0.85 and not _pickaxe_strike_fired:
				_pickaxe_strike_fired = true
				_perform_pickaxe_strike_raycast()
			if _pickaxe_phase_t >= 0.10:
				if not _pickaxe_strike_fired:
					_pickaxe_strike_fired = true
					_perform_pickaxe_strike_raycast()
				_pickaxe_phase = PickaxeSwingPhase.RECOIL
				_pickaxe_phase_t = 0.0

		PickaxeSwingPhase.RECOIL:
			_pickaxe_phase_t += delta
			var u := clampf(_pickaxe_phase_t / 0.07, 0.0, 1.0)
			_arm_pivot.position = strike_pos.lerp(recoil_pos, u)
			_arm_pivot.rotation = strike_rot.lerp(recoil_rot, u)
			_pickaxe_cam_kick = lerpf(-0.038, -0.015, u)
			if _pickaxe_phase_t >= 0.07:
				_pickaxe_phase = PickaxeSwingPhase.RECOVER
				_pickaxe_phase_t = 0.0

		PickaxeSwingPhase.RECOVER:
			_pickaxe_phase_t += delta
			var u := clampf(_pickaxe_phase_t / 0.20, 0.0, 1.0)
			var s := u * u * (3.0 - 2.0 * u)
			_arm_pivot.position = recoil_pos.lerp(PICKAXE_REST_POS, s)
			_arm_pivot.rotation = recoil_rot.lerp(PICKAXE_REST_ROT, s)
			_pickaxe_cam_kick = lerpf(-0.015, 0.0, s)
			if _pickaxe_phase_t >= 0.20:
				_pickaxe_phase = PickaxeSwingPhase.IDLE
				_pickaxe_phase_t = 0.0

	if is_instance_valid(camera):
		camera.rotation.x = _pickaxe_cam_kick
		camera.rotation.z = 0.0
	if scythe_vis and _scythe_arm_pivot and is_instance_valid(_scythe_arm_pivot):
		_scythe_arm_pivot.position = _arm_pivot.position
		_scythe_arm_pivot.rotation = _arm_pivot.rotation

func _perform_pickaxe_strike_raycast() -> void:
	if not is_instance_valid(camera):
		return
	var reach := 3.4 + (UpgradeManager.get_interaction_reach_bonus() if is_instance_valid(UpgradeManager) else 0.0)
	var origin := camera.global_position
	var forward := -camera.global_transform.basis.z
	var space_state := get_world_3d().direct_space_state
	if space_state == null:
		return
	var query := PhysicsRayQueryParameters3D.create(origin, origin + forward * reach, 3)
	query.exclude = [get_rid()]
	var hit := space_state.intersect_ray(query)
	if not hit.is_empty():
		var col: Object = hit.get("collider")
		if col != null and col.has_method("strike_with_pickaxe"):
			col.call("strike_with_pickaxe", hit.get("position", Vector3.ZERO), hit.get("normal", Vector3.UP), self)
			if col is Interactable3D and current_target == col and is_instance_valid(EventBus):
				EventBus.prompt_changed.emit((col as Interactable3D).get_prompt())
			return
	if current_target != null and is_instance_valid(current_target) and current_target.has_method("strike_with_pickaxe"):
		var target_pos: Vector3 = hit.get("position", current_target.global_position) if not hit.is_empty() else current_target.global_position
		var target_norm: Vector3 = hit.get("normal", Vector3.UP) if not hit.is_empty() else Vector3.UP
		current_target.call("strike_with_pickaxe", target_pos, target_norm, self)
		if is_instance_valid(EventBus):
			EventBus.prompt_changed.emit(current_target.get_prompt())

func _ensure_bike_cockpit() -> void:
	if _bike_cockpit == null or not is_instance_valid(_bike_cockpit):
		_bike_cockpit = get_node_or_null("BikeCockpit") as Node3D
		if _bike_cockpit == null:
			_bike_cockpit = VillageProps.add_bicycle_cockpit(self)
		_bike_handlebar = _bike_cockpit.get_node_or_null("HandlebarPivot") as Node3D
		_bike_front_wheel = _bike_cockpit.get_node_or_null("HandlebarPivot/FrontWheelPivot") as Node3D
		_bike_head_cache = get_node_or_null("Neck") as Node3D
		if _bike_head_cache == null:
			_bike_head_cache = get_node_or_null("Head") as Node3D
		_bike_cam_cache = get_node_or_null("Neck/Camera3D") as Camera3D
		if _bike_cam_cache == null:
			_bike_cam_cache = get_node_or_null("Head/Camera3D") as Camera3D
		if _bike_cam_cache == null:
			_bike_cam_cache = find_child("Camera3D", true, false) as Camera3D
	if _scooter_cockpit == null or not is_instance_valid(_scooter_cockpit):
		_scooter_cockpit = get_node_or_null("ScooterCockpit") as Node3D
		if _scooter_cockpit == null:
			_scooter_cockpit = VillageProps.add_scooter_cockpit(self)
		_scooter_handlebar = _scooter_cockpit.get_node_or_null("HandlebarPivot") as Node3D
		_scooter_front_wheel = _scooter_cockpit.get_node_or_null("HandlebarPivot/FrontWheelPivot") as Node3D
	if not _bike_signal_bound and is_instance_valid(EventBus) and EventBus.has_signal("vehicle_changed"):
		EventBus.vehicle_changed.connect(_on_vehicle_changed_bike)
		_bike_signal_bound = true
	if is_instance_valid(TechOpsManager):
		if _bike_cockpit and is_instance_valid(_bike_cockpit):
			_bike_cockpit.visible = (TechOpsManager.active_vehicle == "bike")
		if _scooter_cockpit and is_instance_valid(_scooter_cockpit):
			_scooter_cockpit.visible = (TechOpsManager.active_vehicle == "scooter")

func _on_vehicle_changed_bike(v_id: String) -> void:
	var on_bike := (v_id == "bike")
	var on_scooter := (v_id == "scooter")
	if _bike_cockpit and is_instance_valid(_bike_cockpit):
		_bike_cockpit.visible = on_bike
	if _scooter_cockpit and is_instance_valid(_scooter_cockpit):
		_scooter_cockpit.visible = on_scooter
	if not (on_bike or on_scooter):
		_bike_speed = 0.0
		_bike_steer = 0.0
		if _bike_head_cache and is_instance_valid(_bike_head_cache):
			_bike_head_cache.rotation.z = 0.0
		if _bike_cam_cache and is_instance_valid(_bike_cam_cache):
			_bike_cam_cache.fov = 75.0

func dismount_and_park_bike() -> bool:
	if not is_instance_valid(TechOpsManager) or not (TechOpsManager.active_vehicle in ["bike", "scooter"]):
		return false
	var was_scooter := (TechOpsManager.active_vehicle == "scooter")
	var world_root := get_tree().root
	var st_name := "ScooterStation_City" if was_scooter else "BikeStation_Studio"
	var bike_sb := world_root.find_child(st_name, true, false) as Node3D
	if bike_sb:
		var cand_offsets: Array[Vector3] = [
			transform.basis.x * 1.20 - transform.basis.z * 0.35,
			-transform.basis.x * 1.20 - transform.basis.z * 0.35,
			-transform.basis.z * 1.40,
			Vector3.ZERO
		]
		var chosen: Vector3 = global_position + cand_offsets[0]
		var space := get_world_3d().direct_space_state if get_world_3d() else null
		var found_ground_y: float = -999.0
		var excl_rids: Array[RID] = [get_rid()]
		if bike_sb is CollisionObject3D:
			excl_rids.append((bike_sb as CollisionObject3D).get_rid())
		for off in cand_offsets:
			var test_p: Vector3 = global_position + off
			if space == null:
				chosen = test_p
				break
			var blocked := false
			if off != Vector3.ZERO:
				var rq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 0.75, 0), test_p + Vector3(0, 0.75, 0), 1)
				rq.exclude = excl_rids
				if not space.intersect_ray(rq).is_empty():
					blocked = true
			if blocked:
				continue
			var dq := PhysicsRayQueryParameters3D.create(
				Vector3(test_p.x, global_position.y + 1.4, test_p.z),
				Vector3(test_p.x, global_position.y - 3.5, test_p.z),
				1
			)
			dq.exclude = excl_rids
			var dhit := space.intersect_ray(dq)
			if not dhit.is_empty():
				var col_obj: Object = dhit.get("collider")
				var hit_y: float = (dhit["position"] as Vector3).y
				if col_obj is Node and str((col_obj as Node).name) == "CarSolidBody" and off != Vector3.ZERO:
					continue
				if hit_y > global_position.y + 0.42 and off != Vector3.ZERO:
					continue
				chosen = test_p
				found_ground_y = hit_y
				break
			elif off == Vector3.ZERO:
				chosen = test_p
				break
		var ground_y := found_ground_y
		if ground_y < -100.0:
			ground_y = 0.02 if global_position.y < 1.5 else global_position.y
		var y_offset := 0.0 if was_scooter else 0.85
		bike_sb.global_position = Vector3(chosen.x, ground_y + y_offset, chosen.z)
		bike_sb.rotation.y = rotation.y + (PI if was_scooter else PI * 0.5)
	TechOpsManager.active_vehicle = "foot"
	_bike_speed = 0.0
	_bike_steer = 0.0
	if is_instance_valid(EventBus):
		EventBus.vehicle_changed.emit("foot")
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"🏍 Scooter Nero Parcheggiato" if was_scooter else "Bicicletta Parcheggiata",
			"Premi [E] vicino al mezzo per risalire (o usa la Pompa al Benzinaio).",
			"info"
		)
	return true


func _apply_bike_physics(delta: float, input_dir: Vector2) -> void:
	var forward_in := -input_dir.y
	var steer_in := -input_dir.x
	var on_scooter := is_instance_valid(TechOpsManager) and TechOpsManager.active_vehicle == "scooter"
	var out_of_fuel := on_scooter and TechOpsManager.scooter_fuel_liters <= 0.005
	var is_boosting := Input.is_action_pressed("sprint") and is_instance_valid(NeedsManager) and NeedsManager.get_energy() > 0.0
	var max_fwd := 0.0 if out_of_fuel else ((14.6 if is_boosting else 12.2) if on_scooter else (9.1 if is_boosting else 7.8))
	var accel := 11.2 if on_scooter else 6.8
	if forward_in > 0.05 and not out_of_fuel:
		_bike_speed = move_toward(_bike_speed, max_fwd * forward_in, accel * delta)
		if is_boosting and is_on_floor():
			var drain_mult: float = UpgradeManager.get_sprint_drain_mult() if is_instance_valid(UpgradeManager) else 1.0
			var veh_drain: float = TechOpsManager.get_vehicle_sprint_drain_mult() if is_instance_valid(TechOpsManager) else 1.0
			NeedsManager.consume_sprint(delta * drain_mult * veh_drain * 0.65)
	elif forward_in < -0.05:
		if _bike_speed > 0.2:
			_bike_speed = move_toward(_bike_speed, 0.0, 14.5 * delta)
		elif not out_of_fuel:
			_bike_speed = move_toward(_bike_speed, -2.5 if on_scooter else -2.2, 4.5 * delta)
		else:
			_bike_speed = move_toward(_bike_speed, 0.0, 4.0 * delta)
	else:
		_bike_speed = move_toward(_bike_speed, 0.0, (4.5 if out_of_fuel else 2.2) * delta)

	if on_scooter and absf(_bike_speed) > 0.35 and not out_of_fuel:
		TechOpsManager.consume_scooter_fuel(delta, absf(_bike_speed))

	_bike_steer = lerpf(_bike_steer, steer_in, clampf(delta * 8.0, 0.0, 1.0))
	if absf(_bike_speed) > 0.35 and absf(steer_in) > 0.05:
		var turn_sign := 1.0 if _bike_speed >= 0.0 else -1.0
		rotate_y(steer_in * turn_sign * 1.45 * delta)

	var fwd_vec := (-transform.basis.z).normalized()
	var strafe_vec := (transform.basis.x).normalized()
	var side_slip := -steer_in * 1.35 if absf(_bike_speed) < 0.8 else 0.0
	velocity.x = fwd_vec.x * _bike_speed + strafe_vec.x * side_slip
	velocity.z = fwd_vec.z * _bike_speed + strafe_vec.z * side_slip
	is_moving = absf(_bike_speed) > 0.35

	_bike_wheel_spin -= (_bike_speed * delta) / (0.26 if on_scooter else 0.33)
	if on_scooter:
		if _scooter_handlebar and is_instance_valid(_scooter_handlebar):
			_scooter_handlebar.rotation.y = _bike_steer * 0.26
		if _scooter_front_wheel and is_instance_valid(_scooter_front_wheel):
			_scooter_front_wheel.rotation.x = _bike_wheel_spin
		if _scooter_cockpit and is_instance_valid(_scooter_cockpit):
			_scooter_cockpit.rotation.z = -_bike_steer * clampf(absf(_bike_speed) / 12.2, 0.0, 1.0) * 0.065
	else:
		if _bike_handlebar and is_instance_valid(_bike_handlebar):
			_bike_handlebar.rotation.y = _bike_steer * 0.30
		if _bike_front_wheel and is_instance_valid(_bike_front_wheel):
			_bike_front_wheel.rotation.x = _bike_wheel_spin
		if _bike_cockpit and is_instance_valid(_bike_cockpit):
			_bike_cockpit.rotation.z = -_bike_steer * clampf(absf(_bike_speed) / 7.8, 0.0, 1.0) * 0.055
	if _bike_head_cache and is_instance_valid(_bike_head_cache):
		_bike_head_cache.rotation.z = 0.0
	if _bike_cam_cache and is_instance_valid(_bike_cam_cache):
		var target_fov := 75.0 + clampf(absf(_bike_speed) / (13.0 if on_scooter else 9.0), 0.0, 1.0) * 6.5
		_bike_cam_cache.fov = lerpf(_bike_cam_cache.fov, target_fov, clampf(delta * 6.0, 0.0, 1.0))

func _unhandled_input(event: InputEvent) -> void:
	if GameManager.current_state != GameManager.GameState.FIRST_PERSON:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kev := event as InputEventKey
		if kev.keycode == KEY_UP or event.is_action_pressed("toggle_phone"):
			if not _phone_open:
				set_phone_open(true)
			elif _phone_ui and _phone_ui.current_page == "home":
				if _phone_ui.home_cursor < 2:
					set_phone_open(false)
				else:
					_phone_ui.nav_dir(0, -1)
			elif _phone_ui:
				_phone_ui.nav_dir(0, -1)
			return
		if _phone_open and _phone_ui:
			if kev.keycode == KEY_DOWN:
				_phone_ui.nav_dir(0, 1)
				return
			elif kev.keycode == KEY_LEFT:
				_phone_ui.nav_dir(-1, 0)
				return
			elif kev.keycode == KEY_RIGHT:
				_phone_ui.nav_dir(1, 0)
				return
			elif kev.keycode == KEY_ENTER or kev.keycode == KEY_KP_ENTER:
				_phone_ui.activate_selected()
				return
			elif kev.keycode == KEY_BACKSPACE:
				_phone_ui.go_back()
				return
		if kev.keycode == KEY_F and is_instance_valid(TechOpsManager) and (TechOpsManager.active_vehicle in ["bike", "scooter"]):
			if dismount_and_park_bike():
				return
		elif kev.keycode == KEY_G and is_instance_valid(TechOpsManager) and TechOpsManager.active_vehicle == "bike":
			if is_instance_valid(SoundManager) and SoundManager.has_method("play_bike_bell"):
				SoundManager.play_bike_bell()
		elif (kev.keycode == KEY_Q or kev.keycode == KEY_1) and is_instance_valid(TechOpsManager):
			if TechOpsManager.has_pickaxe:
				TechOpsManager.toggle_pickaxe_equipped()
				_sync_tool_rig_visibility()
				return
		elif kev.keycode == KEY_2 and is_instance_valid(TechOpsManager):
			if TechOpsManager.has_scythe:
				TechOpsManager.toggle_scythe_equipped()
				_sync_tool_rig_visibility()
				return
		elif kev.keycode == KEY_3 and is_instance_valid(TechOpsManager):
			if TechOpsManager.can_hold_drone():
				TechOpsManager.toggle_drone_held()
				_sync_tool_rig_visibility()
				return

	# Mouse sempre libero per guardare in giro anche con telefono in mano; Click Sx conferma/scatta, Click Dx torna indietro
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		apply_look_delta((event as InputEventMouseMotion).relative)
		return

	if _phone_open and _phone_ui and event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_LEFT:
				_phone_ui.activate_selected()
				return
			elif mb.button_index == MOUSE_BUTTON_RIGHT:
				_phone_ui.go_back()
				return

	if event.is_action_pressed("interact"):
		if _phone_open and (event is InputEventMouseButton):
			return
		if not _phone_open and event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			if is_instance_valid(TechOpsManager) and (TechOpsManager.is_pickaxe_equipped() or TechOpsManager.is_scythe_equipped()):
				var st_val = current_target.get("station_type") if current_target != null else null
				if current_target == null or str(st_val) in ["extraction_node", "wheat_plot"]:
					trigger_pickaxe_swing()
					return
		if current_target != null:
			current_target.interact(self)
			if is_instance_valid(current_target):
				EventBus.prompt_changed.emit(current_target.get_prompt())

func _physics_process(delta: float) -> void:
	if _rescue_cooldown > 0.0:
		_rescue_cooldown = maxf(0.0, _rescue_cooldown - delta)
	_update_phone_pose(delta)
	_update_bike_sprint_world(delta)

	if is_instance_valid(TechOpsManager):
		TechOpsManager.sync_player_map_location(global_position.x)

	if GameManager.current_state != GameManager.GameState.FIRST_PERSON:
		_sync_tool_rig_visibility()
		_apply_level_look()
		velocity.x = move_toward(velocity.x, 0.0, walk_speed)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed)
		move_and_slide()
		return
		
	var on_scooter_now := is_instance_valid(TechOpsManager) and TechOpsManager.active_vehicle == "scooter"
	# Gravity & jump (MAI salto mentre si guida lo Scooter!)
	if not is_on_floor():
		velocity.y -= gravity * delta
		_peak_fall_speed = maxf(_peak_fall_speed, -velocity.y)
	else:
		if Input.is_action_just_pressed("jump") and not on_scooter_now:
			velocity.y = jump_velocity
			SoundManager.play_jump()
			_was_on_floor = false
			_peak_fall_speed = 0.0
			
	# Movement input
	_ensure_bike_cockpit()
	_ensure_tool_rig()
	_ensure_phone_rig()
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var riding_bike := is_instance_valid(TechOpsManager) and (TechOpsManager.active_vehicle in ["bike", "scooter"]) and GameManager.current_state == GameManager.GameState.FIRST_PERSON
	var is_sprinting = Input.is_action_pressed("sprint") and NeedsManager.get_energy() > 0.0

	if riding_bike:
		_apply_bike_physics(delta, input_dir)
	else:
		var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		var gadget_mult: float = 1.18 if ShopManager.has_gadget("gadget_scarpe_pro") else 1.0
		var skill_mult: float = UpgradeManager.get_speed_mult() if is_instance_valid(UpgradeManager) else 1.0
		var vehicle_mult: float = TechOpsManager.get_vehicle_speed_mult() if is_instance_valid(TechOpsManager) else 1.0
		var speed = (sprint_speed if is_sprinting else walk_speed) * NeedsManager.get_speed_multiplier() * gadget_mult * skill_mult * vehicle_mult

		if direction:
			if is_sprinting and is_on_floor():
				var drain_mult: float = UpgradeManager.get_sprint_drain_mult() if is_instance_valid(UpgradeManager) else 1.0
				var veh_drain: float = TechOpsManager.get_vehicle_sprint_drain_mult() if is_instance_valid(TechOpsManager) else 1.0
				NeedsManager.consume_sprint(delta * drain_mult * veh_drain) # lo scatto consuma un po' di energia
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
			is_moving = true
		else:
			velocity.x = move_toward(velocity.x, 0, speed * 8.0 * delta)
			velocity.z = move_toward(velocity.z, 0, speed * 8.0 * delta)
			is_moving = false

	move_and_slide()
	check_void_or_river_rescue()

	var grounded_now := is_on_floor()
	if grounded_now and not _was_on_floor and _peak_fall_speed > 2.2:
		SoundManager.play_land(_detect_surface(), _peak_fall_speed)
		_step_distance = 0.0
	_peak_fall_speed = 0.0 if grounded_now else maxf(_peak_fall_speed, -velocity.y)
	_was_on_floor = grounded_now

	if not riding_bike:
		_handle_footsteps(delta, is_sprinting)
	_handle_interaction_ray()
	if is_instance_valid(neck):
		var y_clean := absf(wrapf(neck.rotation.y, -PI, PI)) < 0.01
		var z_clean := absf(wrapf(neck.rotation.z, -PI, PI)) < 0.01
		if y_clean and z_clean and absf(neck.rotation.x - _last_applied_pitch) > 0.0005:
			_look_pitch = clampf(neck.rotation.x, MIN_LOOK_PITCH, MAX_LOOK_PITCH)
	_apply_level_look()
	_update_pickaxe_swing(delta)

func _handle_footsteps(delta: float, is_sprinting: bool) -> void:
	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and is_moving and horiz_speed > 0.8:
		var stride := SPRINT_STRIDE_METERS if is_sprinting else WALK_STRIDE_METERS
		_step_distance += horiz_speed * delta
		if _step_distance >= stride:
			_step_distance = fmod(_step_distance, stride)
			var surface := _detect_surface()
			SoundManager.play_footstep(surface, is_sprinting, _left_foot_next)
			_left_foot_next = not _left_foot_next
	else:
		# Precarica 65% della falcata così appena ricominci a camminare il primo passo è reattivo
		_step_distance = WALK_STRIDE_METERS * 0.65

func _detect_surface() -> String:
	# 1) Meta-tag 'surface' sul collider sotto i piedi (o su un suo antenato diretto)
	if ground_ray != null and ground_ray.is_inside_tree():
		ground_ray.force_raycast_update()
		if ground_ray.is_colliding():
			var node: Node = ground_ray.get_collider() as Node
			var depth = 0
			while node != null and depth < 4:
				if node.has_meta("surface"):
					var tagged = str(node.get_meta("surface"))
					if tagged in VALID_SURFACES:
						return tagged
				node = node.get_parent()
				depth += 1
	# 2) Fallback spaziale accurato (Studio legno, Officina piastrelle, OGR cemento/tile, Viale Est asfalto, Borghi/Parco/Mercato pietra)
	if global_position.z < 2.3 and absf(global_position.x) < 4.0:
		return "wood"
	if global_position.x > 79.0 and global_position.x < 91.5 and absf(global_position.z - 27.5) < 6.0:
		return "tile"
	if global_position.x > 96.0 and absf(global_position.z - 2.8) < 12.5:
		return "tile"
	if global_position.x > 24.0 and global_position.x < 62.0 and absf(global_position.z - 28.0) < 2.8:
		return "asphalt"
	if global_position.x < -24.0 and global_position.z < 33.5 and global_position.x > -42.0:
		return "stone"
	return "stone"

func _handle_interaction_ray() -> void:
	var reach := 3.4 + (UpgradeManager.get_interaction_reach_bonus() if is_instance_valid(UpgradeManager) else 0.0)
	if interaction_ray:
		interaction_ray.target_position = Vector3(0, 0, -reach)

	if interaction_ray.is_colliding():
		var collider = interaction_ray.get_collider()
		# Il primo collider colpito deve essere un interagibile: i muri azzerano target e prompt
		if collider is Interactable3D and collider.is_interactable:
			if current_target != collider:
				current_target = collider
				EventBus.prompt_changed.emit(current_target.get_prompt())
			return

	# Cono visivo ravvicinato con controllo muri (aiuta stazione Wi-Fi a parete e pannelli)
	var fallback := _find_cone_interactable(reach)
	if fallback != null:
		if current_target != fallback:
			current_target = fallback
			EventBus.prompt_changed.emit(current_target.get_prompt())
		return
			
	if current_target != null:
		current_target = null
		EventBus.prompt_changed.emit("")

func _find_cone_interactable(reach: float) -> Interactable3D:
	if camera == null or not is_inside_tree():
		return null
	var origin := camera.global_position
	var forward := -camera.global_transform.basis.z.normalized()
	var space := get_world_3d().direct_space_state if get_world_3d() else null
	if space == null:
		return null

	var best: Interactable3D = null
	var best_score := -1.0
	var max_dist := reach + 0.35
	for cand in get_tree().get_nodes_in_group("interactable"):
		if not (cand is Interactable3D):
			continue
		var ic := cand as Interactable3D
		if not ic.is_interactable or not ic.is_inside_tree():
			continue
		var tgt_pos := ic.global_position
		var to_tgt := tgt_pos - origin
		var dist := to_tgt.length()
		if dist < 0.15 or dist > max_dist:
			continue
		var dir := to_tgt / dist
		var align := forward.dot(dir)
		if align < 0.87:
			continue
		# Verifica linea visiva non bloccata da pareti/muri (collision layer 1)
		var q := PhysicsRayQueryParameters3D.create(origin, origin + dir * maxf(dist - 0.35, 0.1), 1)
		q.exclude = [get_rid(), ic.get_rid()]
		var hit := space.intersect_ray(q)
		if not hit.is_empty():
			continue
		var score := align * 2.0 - (dist / max_dist) * 0.6
		if score > best_score:
			best_score = score
			best = ic
	return best
