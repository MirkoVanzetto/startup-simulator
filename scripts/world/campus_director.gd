extends Node3D
## Gestore runtime Campus Universitario Einaudi:
## - Evidenzia l'Aula attiva (lezione/esame in corso) con faro e cartello visibile
## - Mostra l'ologramma 3D dell'invenzione sulla cattedra dell'aula attiva
## - Gestisce la sorveglianza anti-copiatura in tempo reale tra i banchi durante l'esame

var _highlight_nodes: Dictionary = {} # aula_id -> Node3D
var _highlight_labels: Dictionary = {} # aula_id -> Label3D
var _hologram_anchors: Dictionary = {} # aula_id -> Node3D
var _hologram_invs: Dictionary = {} # aula_id -> Dictionary(inv_id -> Node3D)

var _desks_by_aula: Dictionary = {} # aula_id -> Array[Dictionary]
var _active_cheaters: Dictionary = {} # seat_idx -> {"timer": float, "max_t": float}
var _spawn_cooldown: float = 1.6
var _pulse_t: float = 0.0
var _last_invigilation: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	if EventBus.has_signal("campus_updated") and not EventBus.campus_updated.is_connected(_refresh_visuals):
		EventBus.campus_updated.connect(_refresh_visuals)
	if EventBus.has_signal("day_changed") and not EventBus.day_changed.is_connected(_on_day_changed):
		EventBus.day_changed.connect(_on_day_changed)
	_refresh_visuals()


func _on_day_changed(_day: int) -> void:
	_refresh_visuals()


func register_aula_visuals(aula_id: int, highlight_node: Node3D, label_node: Label3D, holo_anchor: Node3D) -> void:
	_highlight_nodes[aula_id] = highlight_node
	_highlight_labels[aula_id] = label_node
	_hologram_anchors[aula_id] = holo_anchor
	_hologram_invs[aula_id] = {}
	for inv_id in TechOpsManager.CAMPUS_INVENTIONS_ORDER:
		if holo_anchor.has_node("Holo_" + inv_id):
			_hologram_invs[aula_id][inv_id] = holo_anchor.get_node("Holo_" + inv_id) as Node3D
	_refresh_visuals()


func register_aula_desk(aula_id: int, seat_idx: int, student_node: Node3D, cheat_cue: Node3D, alert_label: Label3D, desk_trig: Node3D) -> void:
	if not _desks_by_aula.has(aula_id):
		_desks_by_aula[aula_id] = []
	var arr: Array = _desks_by_aula[aula_id]
	arr.append({
		"seat_idx": seat_idx,
		"student": student_node,
		"cue": cheat_cue,
		"alert": alert_label,
		"trig": desk_trig,
		"base_rot_y": student_node.rotation.y if student_node != null else 0.0
	})
	if cheat_cue != null:
		cheat_cue.visible = false
	if alert_label != null:
		alert_label.visible = false


func is_seat_cheating(aula_id: int, seat_idx: int) -> bool:
	if not TechOpsManager.campus_invigilation_active:
		return false
	if TechOpsManager.campus_invigilation_aula != aula_id:
		return false
	return _active_cheaters.has(seat_idx)


func try_catch_student_desk(aula_id: int, seat_idx: int) -> bool:
	if not TechOpsManager.campus_invigilation_active or TechOpsManager.campus_invigilation_aula != aula_id:
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Nessun Esame Attivo", "Nessun esame in corso in questa aula.", "info")
		return false
	if not _active_cheaters.has(seat_idx):
		SoundManager.play_ui_click()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Banco Regolare", "Studente regolare: nessuna anomalia sul banco #%d." % (seat_idx + 1), "info")
		return false

	_active_cheaters.erase(seat_idx)
	_set_seat_cheat_visual(aula_id, seat_idx, false)
	TechOpsManager.catch_cheating_student()
	SoundManager.play_ui_success()
	return true


func _process(delta: float) -> void:
	_pulse_t += delta
	_animate_active_aula_and_holograms(delta)

	var inv_active: bool = TechOpsManager.campus_invigilation_active
	if inv_active != _last_invigilation:
		_last_invigilation = inv_active
		if inv_active:
			_clear_all_cheaters()
			_spawn_cooldown = 1.1
		else:
			_clear_all_cheaters()
		_refresh_visuals()

	if inv_active:
		_process_exam_invigilation(delta)


func _animate_active_aula_and_holograms(delta: float) -> void:
	var active_id: int = TechOpsManager.active_campus_aula
	for aula_id_var in _highlight_nodes.keys():
		var aid: int = int(aula_id_var)
		var hl: Node3D = _highlight_nodes[aid]
		var lbl: Label3D = _highlight_labels.get(aid, null)
		var is_target: bool = (aid == active_id) or (TechOpsManager.campus_invigilation_active and aid == TechOpsManager.campus_invigilation_aula)
		if hl != null:
			var sc: float = 1.0 + 0.05 * sin(_pulse_t * 3.4) if is_target else 1.0
			hl.scale = Vector3(sc, 1.0 + (0.04 * sin(_pulse_t * 3.4) if is_target else 0.0), sc)
		if lbl != null and is_target:
			lbl.position.y = 3.05 + 0.12 * sin(_pulse_t * 2.8)

	for aid_var in _hologram_anchors.keys():
		var aid: int = int(aid_var)
		var anchor: Node3D = _hologram_anchors[aid]
		if anchor != null and anchor.visible:
			anchor.rotation.y += delta * 1.15
			anchor.position.y = 1.48 + 0.07 * sin(_pulse_t * 2.4)


func _process_exam_invigilation(delta: float) -> void:
	var aula_id: int = TechOpsManager.campus_invigilation_aula
	var expired: Array[int] = []
	for seat_var in _active_cheaters.keys():
		var sidx: int = int(seat_var)
		var st: Dictionary = _active_cheaters[sidx]
		st["timer"] = float(st.get("timer", 0.0)) + delta
		_animate_cheating_seat(aula_id, sidx)
		if float(st["timer"]) >= float(st.get("max_t", 8.5)):
			expired.append(sidx)

	for sidx in expired:
		_active_cheaters.erase(sidx)
		_set_seat_cheat_visual(aula_id, sidx, false)
		TechOpsManager.record_cheater_escaped()
		SoundManager.play_ui_error()

	_spawn_cooldown -= delta
	if _spawn_cooldown <= 0.0:
		_spawn_cooldown = _rng.randf_range(2.6, 4.2)
		if _active_cheaters.size() < 2:
			_try_spawn_cheater(aula_id)


func _try_spawn_cheater(aula_id: int) -> void:
	var arr: Array = _desks_by_aula.get(aula_id, [])
	if arr.is_empty():
		return
	var candidates: Array[int] = []
	for entry in arr:
		var sidx: int = int(entry.get("seat_idx", -1))
		if sidx >= 0 and not _active_cheaters.has(sidx):
			candidates.append(sidx)
	if candidates.is_empty():
		return
	var chosen: int = candidates[_rng.randi_range(0, candidates.size() - 1)]
	_active_cheaters[chosen] = {"timer": 0.0, "max_t": _rng.randf_range(8.5, 11.0)}
	_set_seat_cheat_visual(aula_id, chosen, true)


func _set_seat_cheat_visual(aula_id: int, seat_idx: int, active: bool) -> void:
	var arr: Array = _desks_by_aula.get(aula_id, [])
	for entry in arr:
		if int(entry.get("seat_idx", -1)) == seat_idx:
			var cue: Node3D = entry.get("cue", null)
			var alert: Label3D = entry.get("alert", null)
			var student: Node3D = entry.get("student", null)
			if cue != null:
				cue.visible = active
			if alert != null:
				# Mantieni sempre invisibile il cartellone gigante: il giocatore osserva lo smartphone in mano
				alert.visible = false
			if student != null:
				student.rotation.y = float(entry.get("base_rot_y", 0.0))
				student.rotation.x = 0.0
				student.rotation.z = 0.0
			break


func _animate_cheating_seat(aula_id: int, seat_idx: int) -> void:
	var arr: Array = _desks_by_aula.get(aula_id, [])
	for entry in arr:
		if int(entry.get("seat_idx", -1)) == seat_idx:
			var student: Node3D = entry.get("student", null)
			var cue: Node3D = entry.get("cue", null)
			if student != null:
				var base_y: float = float(entry.get("base_rot_y", 0.0))
				student.rotation.x = 0.14
				student.rotation.y = base_y + 0.24 * sin(_pulse_t * 3.8 + float(seat_idx))
				student.rotation.z = 0.04 * sin(_pulse_t * 3.1)
			if cue != null:
				cue.rotation.z = 0.06 * sin(_pulse_t * 6.0 + float(seat_idx))
			break


func _clear_all_cheaters() -> void:
	for aid_var in _desks_by_aula.keys():
		var aid: int = int(aid_var)
		for entry in _desks_by_aula[aid]:
			_set_seat_cheat_visual(aid, int(entry.get("seat_idx", -1)), false)
	_active_cheaters.clear()


func _refresh_visuals() -> void:
	var target_aula: int = TechOpsManager.active_campus_aula
	var exam_invig: bool = TechOpsManager.campus_invigilation_active
	if exam_invig:
		target_aula = TechOpsManager.campus_invigilation_aula
	var exam_ready: bool = TechOpsManager.is_exam_ready_today()
	var shown_inv: String = TechOpsManager.active_campus_showcase
	if shown_inv.is_empty():
		shown_inv = "inv_webforge"

	for aid_var in _highlight_nodes.keys():
		var aid: int = int(aid_var)
		var hl: Node3D = _highlight_nodes[aid]
		var lbl: Label3D = _highlight_labels.get(aid, null)
		var active: bool = (aid == target_aula)
		if hl != null:
			hl.visible = active
		if lbl != null:
			if active:
				if exam_invig:
					lbl.text = "📝 ESAME IN CORSO · SORVEGLIA BANCHI!"
					lbl.modulate = Color(1.0, 0.38, 0.35, 1.0)
				elif exam_ready:
					lbl.text = "★ AULA %d · ESAME PRONTO QUI! ★" % aid
					lbl.modulate = Color(1.0, 0.85, 0.25, 1.0)
				else:
					lbl.text = "★ AULA %d · LEZIONE EVIDENZIATA ★" % aid
					lbl.modulate = Color(0.28, 0.92, 1.0, 1.0)
			else:
				var info: Dictionary = TechOpsManager.CAMPUS_AULE.get(aid, {})
				lbl.text = String(info.get("short", "Aula %d" % aid))
				lbl.modulate = Color(0.84, 0.90, 0.96, 0.82)

	for aid_var in _hologram_anchors.keys():
		var aid: int = int(aid_var)
		var anchor: Node3D = _hologram_anchors[aid]
		if anchor == null:
			continue
		anchor.visible = (aid == target_aula)
		var inv_map: Dictionary = _hologram_invs.get(aid, {})
		for iid_var in inv_map.keys():
			var node: Node3D = inv_map[iid_var]
			if node != null:
				node.visible = (String(iid_var) == shown_inv)
