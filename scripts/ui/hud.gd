extends Control
## HUD - First-person overlay displaying crosshair, prompts, balance, objectives, and notifications

@onready var reticle: CenterContainer = $Reticle
@onready var prompt_container: CenterContainer = $PromptContainer
@onready var prompt_label: Label = $PromptContainer/PromptPanel/PromptLabel
@onready var balance_label: Label = $TopRight/HBox/BalancePanel/BalanceLabel
@onready var reputation_label: Label = $TopRight/HBox/ReputationPanel/ReputationLabel
@onready var objective_header: Label = $TopLeft/TopLeftVBox/ObjectivePanel/VBox/ObjectiveHeader
@onready var objective_label: Label = $TopLeft/TopLeftVBox/ObjectivePanel/VBox/ObjectiveText
@onready var waypoint_panel: PanelContainer = $TopLeft/TopLeftVBox/WaypointPanel
@onready var waypoint_label: Label = $TopLeft/TopLeftVBox/WaypointPanel/VBox/WaypointText
@onready var side_job_panel: PanelContainer = $TopLeft/TopLeftVBox/SideJobPanel
@onready var side_job_header: Label = $TopLeft/TopLeftVBox/SideJobPanel/VBox/SideJobHeader
@onready var side_job_label: Label = $TopLeft/TopLeftVBox/SideJobPanel/VBox/SideJobText
@onready var toast_container: VBoxContainer = $BottomLeft/ToastContainer
@onready var hints_label: Label = $BottomRight/HintsPanel/HintsLabel
@onready var hunger_bar: ProgressBar = $NeedsPanelMargin/NeedsPanel/VBox/HungerRow/HungerBar
@onready var hunger_value: Label = $NeedsPanelMargin/NeedsPanel/VBox/HungerRow/HungerValue
@onready var energy_bar: ProgressBar = $NeedsPanelMargin/NeedsPanel/VBox/EnergyRow/EnergyBar
@onready var energy_value: Label = $NeedsPanelMargin/NeedsPanel/VBox/EnergyRow/EnergyValue

var _rep_refresh_accum: float = 0.0
var _last_rep_text: String = ""
var _chapter_bar: ProgressBar = null
var _skill_hint_lbl: Label = null

const QuestManagerClass = preload("res://scripts/core/quest_manager.gd")
const COMPASS_ARROWS := ["↑", "↗", "→", "↘", "↓", "↙", "←", "↖"]
const WAYPOINT_ARRIVAL_METERS := 3.5

var quest_manager: Node = null

func _ready() -> void:
	quest_manager = QuestManagerClass.new()
	add_child(quest_manager)
	quest_manager.objective_updated.connect(_on_quest_objective_updated)

	var obj_vbox := $TopLeft/TopLeftVBox/ObjectivePanel/VBox
	if is_instance_valid(obj_vbox):
		_chapter_bar = ProgressBar.new()
		_chapter_bar.custom_minimum_size = Vector2(276, 6)
		_chapter_bar.max_value = 100.0
		_chapter_bar.show_percentage = false
		_chapter_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_setup_need_bar(_chapter_bar, Color(0.28, 0.90, 1.0))
		obj_vbox.add_child(_chapter_bar)
		obj_vbox.move_child(_chapter_bar, 1)

		_skill_hint_lbl = Label.new()
		_skill_hint_lbl.custom_minimum_size = Vector2(276, 0)
		_skill_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_skill_hint_lbl.add_theme_font_size_override("font_size", 11)
		_skill_hint_lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.36))
		obj_vbox.add_child(_skill_hint_lbl)

	if objective_label:
		objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		
	EventBus.prompt_changed.connect(_on_prompt_changed)
	EventBus.funds_changed.connect(_on_funds_changed)
	EventBus.contract_updated.connect(_on_contract_updated)
	EventBus.contract_completed.connect(_on_contract_completed)
	EventBus.item_purchased.connect(_on_item_purchased)
	EventBus.notification_posted.connect(_on_notification_posted)
	EventBus.game_state_changed.connect(_on_game_state_changed)
	EventBus.needs_changed.connect(_on_needs_changed)
	EventBus.fame_tier_changed.connect(func(_i, _n): _update_reputation_label(); _update_objective_display())
	EventBus.waypoint_changed.connect(_on_waypoint_changed)
	EventBus.backpack_updated.connect(_update_hints_label)
	EventBus.side_job_started.connect(func(_j, _d): _update_side_job_panel())
	EventBus.side_job_progressed.connect(func(_j, _s, _t, _d): _update_side_job_panel())
	EventBus.side_job_completed.connect(func(_j, _r, _rep): _update_side_job_panel())
	EventBus.side_job_cancelled.connect(func(_j): _update_side_job_panel())
	if ShopManager.has_signal("hardware_changed"):
		ShopManager.hardware_changed.connect(_update_hints_label)
	if EventBus.has_signal("materials_changed"):
		EventBus.materials_changed.connect(_update_hints_label)
	if EventBus.has_signal("vehicle_changed"):
		EventBus.vehicle_changed.connect(func(_v): _update_hints_label())
	if EventBus.has_signal("tech_ops_updated"):
		EventBus.tech_ops_updated.connect(_on_v21_hud_changed)
	if EventBus.has_signal("science_points_changed"):
		EventBus.science_points_changed.connect(func(_sp, _d, _r): _update_reputation_label(); _update_objective_display())
	if EventBus.has_signal("campus_updated"):
		EventBus.campus_updated.connect(func():
			_update_reputation_label()
			_update_waypoint_tracker()
			_update_objective_display()
		)
	if EventBus.has_signal("extraction_progress_changed"):
		EventBus.extraction_progress_changed.connect(_on_extraction_progress_changed)
	get_viewport().size_changed.connect(_update_hints_label)
	
	if reputation_label:
		reputation_label.add_theme_font_size_override("font_size", 14)
	_setup_need_bar(hunger_bar, Color(1.0, 0.65, 0.25))
	_setup_need_bar(energy_bar, Color(0.4, 0.75, 1.0))
	_update_hud_display()

func _process(delta: float) -> void:
	# La reputazione cambia anche fuori dai contratti (negozi, chiacchierate): aggiorna in modo leggero
	_rep_refresh_accum += delta
	if _rep_refresh_accum >= 0.4:
		_rep_refresh_accum = 0.0
		_update_reputation_label()
	if not GameManager.active_waypoint.is_empty() or (is_instance_valid(TechOpsManager) and (TechOpsManager.campus_invigilation_active or TechOpsManager.is_refueling_scooter or TechOpsManager.unpaid_fuel_eur > 0.01 or TechOpsManager.active_vehicle == "scooter")):
		_update_waypoint_tracker()
		_update_hints_label()
		if TechOpsManager.unpaid_fuel_eur > 0.01:
			_update_objective_display()

func _setup_need_bar(bar: ProgressBar, color: Color) -> void:
	var bg = StyleBoxFlat.new()
	bg.bg_color = Color(0.2, 0.22, 0.28, 0.9)
	bg.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg)
	_set_bar_fill(bar, color)

func _set_bar_fill(bar: ProgressBar, color: Color) -> void:
	var fill = StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("fill", fill)

func _on_needs_changed(hunger: float, energy: float) -> void:
	_update_needs_display(hunger, energy)

func _update_needs_display(hunger: float, energy: float) -> void:
	hunger_bar.value = hunger
	energy_bar.value = energy
	hunger_value.text = str(int(roundf(hunger)))
	energy_value.text = str(int(roundf(energy)))
	_set_bar_fill(hunger_bar, Color(0.95, 0.3, 0.25) if hunger < 30.0 else Color(1.0, 0.65, 0.25))
	_set_bar_fill(energy_bar, Color(0.95, 0.85, 0.3) if energy < 25.0 else Color(0.4, 0.75, 1.0))

func _update_reputation_label() -> void:
	var txt = FameManager.get_hud_label()
	if is_instance_valid(TechOpsManager):
		if TechOpsManager.research_credits > 0 or TechOpsManager.ogr_tech_mission_started:
			txt += " · 🔬 %d RC" % TechOpsManager.research_credits
		if TechOpsManager.science_points > 0 or TechOpsManager.uni_connections > 0 or TechOpsManager.ogr_tech_mission_started:
			txt += " · 🧪 %d SP" % TechOpsManager.science_points
		if TechOpsManager.takeaway_owned:
			txt += " · 🍕 Fama %d/200" % TechOpsManager.get_takeaway_fame()
		var al_cnt := TechOpsManager.get_operational_alerts().size()
		if al_cnt > 0:
			txt += " · ⚠ %d Allert%s" % [al_cnt, "a" if al_cnt == 1 else "e"]
	if txt != _last_rep_text:
		_last_rep_text = txt
		reputation_label.text = txt

func _on_prompt_changed(text: String) -> void:
	prompt_container.visible = (text != "")
	prompt_label.text = text

func _on_funds_changed(new_balance: float, _delta: float, _reason: String) -> void:
	balance_label.text = "€ %0.2f" % new_balance

func _on_contract_updated(_contract_id: String, _status: String) -> void:
	_update_objective_display()

func _on_contract_completed(_id: String, _reward: float, _rep: int) -> void:
	_update_reputation_label()
	_update_objective_display()

func _on_item_purchased(_item_id: String, _cost: float) -> void:
	_update_objective_display()

func _on_quest_objective_updated(text: String, _category: String, _is_complete: bool) -> void:
	_update_objective_display(text)

func _on_waypoint_changed(_wp: Dictionary) -> void:
	_update_waypoint_tracker()

func _update_waypoint_tracker() -> void:
	if not is_instance_valid(waypoint_panel) or not is_instance_valid(waypoint_label):
		return
	var exam_active := is_instance_valid(TechOpsManager) and TechOpsManager.campus_invigilation_active
	var fuel_refueling := is_instance_valid(TechOpsManager) and TechOpsManager.is_refueling_scooter
	var fuel_debt := is_instance_valid(TechOpsManager) and TechOpsManager.unpaid_fuel_eur > 0.01
	var wp := GameManager.active_waypoint
	if wp.is_empty():
		if exam_active:
			waypoint_panel.visible = true
			_trim_toasts_to_budget()
			waypoint_label.text = "📝 ESAME AULA %d · %ds · Presi: %d | Persi: %d (Premi [E] su chi copia!)" % [
				TechOpsManager.campus_invigilation_aula,
				int(ceilf(TechOpsManager.campus_invigilation_time_left)),
				TechOpsManager.campus_invigilation_caught,
				TechOpsManager.campus_invigilation_escaped
			]
			return
		if fuel_refueling:
			waypoint_panel.visible = true
			_trim_toasts_to_budget()
			waypoint_label.text = "⛽ EROGAZIONE BENZINA: %.1f / %.1f L · € %0.2f — [E] Ferma quando vuoi!" % [
				TechOpsManager.scooter_fuel_liters,
				TechOpsManager.SCOOTER_FUEL_MAX_LITERS,
				TechOpsManager.unpaid_fuel_eur
			]
			return
		if fuel_debt:
			waypoint_panel.visible = true
			_trim_toasts_to_budget()
			var secs := int(ceilf(TechOpsManager.fuel_payment_timer))
			waypoint_label.text = "⛽ PAGA BENZINA € %0.2f al 7/11 entro %d:%02d o MULTA € %.0f!" % [
				TechOpsManager.unpaid_fuel_eur,
				secs / 60,
				secs % 60,
				TechOpsManager.FUEL_FINE_AMOUNT
			]
			return
		waypoint_panel.visible = false
		return

	waypoint_panel.visible = true
	_trim_toasts_to_budget()
	var wp_name := str(wp.get("name", "Destinazione"))
	var wp_pos: Vector3 = wp.get("pos", Vector3.ZERO)

	if not is_instance_valid(GameManager.player_node):
		waypoint_label.text = "⚑ %s" % wp_name
		return

	var pl: Node3D = GameManager.player_node
	var flat_to := Vector2(wp_pos.x - pl.global_position.x, wp_pos.z - pl.global_position.z)
	var dist := flat_to.length()

	if visible and GameManager.current_state == GameManager.GameState.FIRST_PERSON and dist <= WAYPOINT_ARRIVAL_METERS:
		SoundManager.play_ui_success()
		EventBus.notification_posted.emit("Destinazione Raggiunta!", "Sei arrivato a: %s" % wp_name, "success")
		GameManager.clear_waypoint()
		return

	var arrow := "↑"
	if dist > 0.05:
		var dir := flat_to / dist
		var fwd3 := -pl.global_transform.basis.z
		var right3 := pl.global_transform.basis.x
		var fwd := Vector2(fwd3.x, fwd3.z).normalized()
		var right := Vector2(right3.x, right3.z).normalized()
		var forward_amt := fwd.dot(dir)
		var right_amt := right.dot(dir)
		var rel_angle := atan2(right_amt, forward_amt)
		var sector := posmod(int(roundf(rel_angle / (PI / 4.0))), 8)
		arrow = COMPASS_ARROWS[sector]

	var extra_timer := ""
	if is_instance_valid(TechOpsManager):
		if exam_active:
			extra_timer = " · 📝 Esame %ds (Presi:%d)" % [int(ceilf(TechOpsManager.campus_invigilation_time_left)), TechOpsManager.campus_invigilation_caught]
		elif TechOpsManager.bike_sprint_active:
			extra_timer = " · 🏁 %.1fs" % TechOpsManager.bike_sprint_elapsed_sec
		elif not TechOpsManager.active_poste_express.is_empty():
			extra_timer = " · ⚡ %ds" % int(ceilf(float(TechOpsManager.active_poste_express.get("time_left", 0.0))))
		elif not TechOpsManager.active_poste_parcel.is_empty():
			var st_i: int = int(TechOpsManager.active_poste_parcel.get("stop_idx", 0)) + 1
			var st_tot: int = (TechOpsManager.active_poste_parcel.get("stops", []) as Array).size()
			extra_timer = " · 📦 Tappa %d/%d" % [st_i, maxi(1, st_tot)]
	waypoint_label.text = "⚑ %s · %d m  %s%s" % [wp_name, int(roundf(dist)), arrow, extra_timer]

func _update_hints_label() -> void:
	if not is_instance_valid(hints_label):
		return
	var phone_open_now := is_instance_valid(GameManager.player_node) and GameManager.player_node.has_method("is_phone_open") and bool(GameManager.player_node.call("is_phone_open"))
	var vp := get_viewport_rect().size
	if phone_open_now:
		if vp.x > 0 and vp.x < 780.0:
			hints_label.text = "[↑↓←→] Naviga Tel · [Invio] OK · [Bksp] Indietro · [WASD+Mouse] Muoviti"
		else:
			hints_label.text = "📱 [↑↓←→] Naviga · [Invio / Click Sx] Conferma/Scatta · [Backspace / Click Dx] Indietro · [WASD + Mouse] Muoviti & Mira"
		return
	var total := ShopManager.get_total_inventory_count()
	var extra := ""
	var on_bike := false
	var on_scooter := false
	if is_instance_valid(TechOpsManager):
		var c_tot := TechOpsManager.get_carried_total()
		if c_tot > 0:
			extra += " · 📦 %d/%d" % [c_tot, TechOpsManager.get_carry_capacity()]
		if TechOpsManager.active_vehicle == "scooter":
			on_scooter = true
		elif TechOpsManager.active_vehicle == "bike":
			on_bike = true
		elif TechOpsManager.active_vehicle != "foot":
			extra += " · " + TechOpsManager.get_active_vehicle_name()
		if TechOpsManager.has_fuel_nozzle_in_hand:
			extra += " · ⛽ Pistola in mano"
		if TechOpsManager.has_pickaxe and not on_bike and not on_scooter:
			extra += " · [Q]/[1] Piccone"
		if TechOpsManager.has_scythe and not on_bike and not on_scooter:
			extra += " · [2] Falce" + (" ✔" if TechOpsManager.is_scythe_equipped() else "")
		if TechOpsManager.can_hold_drone() and not on_bike and not on_scooter:
			extra += " · [3] Drone" + (" ✔" if TechOpsManager.is_drone_held() else "")
		if TechOpsManager.carried_grain > 0:
			extra += " · 🌾 %d/%d Grano" % [TechOpsManager.carried_grain, TechOpsManager.CARRIED_GRAIN_MAX]
		if TechOpsManager.active_timed_jobs.size() > 0:
			extra += " · ⏱ %d lavor%s" % [TechOpsManager.active_timed_jobs.size(), "o" if TechOpsManager.active_timed_jobs.size() == 1 else "i"]
		var unread_sms := TechOpsManager.get_unread_phone_messages_count()
		if unread_sms > 0 and (vp.x <= 0.0 or vp.x >= 960.0):
			extra += " · 📩 %d SMS" % unread_sms
	if on_scooter:
		var f_pct := int(roundf(TechOpsManager.get_scooter_fuel_pct()))
		if vp.x > 0 and vp.x < 960.0:
			hints_label.text = "[W/S] Moto · ⛽ %d%% · [F] Parcheggia · [↑] Tel · [M]" % f_pct
		else:
			hints_label.text = "🏍 SCOOTER NERO GT · [W/S] Gas/Freno · ⛽ Benzina %d%% (%.1fL) · [F] Parcheggia · [↑] Tel · [M] Mappa%s" % [
				f_pct, TechOpsManager.scooter_fuel_liters, extra
			]
		return
	if on_bike:
		if vp.x > 0 and vp.x < 960.0:
			hints_label.text = "[W/S] Pedala · [F] Parcheggia · [↑] Tel · [M]"
		else:
			hints_label.text = "[W/S] Pedala/Frena · [F] Parcheggia · [G] Campanello · [↑] Telefono · [M] Mappa%s" % extra
		return
	if vp.x > 0 and vp.x < 960.0:
		hints_label.text = "[TAB] Zaino (%d)%s · [↑] Tel · [M] Mappa · [ESC]" % [total, extra]
	else:
		hints_label.text = "[TAB] Zaino (%d)%s · [↑] Telefono · [CAPS/M] Mappa · [B] Arreda · [ESC] Pausa" % [total, extra]


var _mining_panel: PanelContainer = null
var _mining_title_lbl: Label = null
var _mining_info_lbl: Label = null
var _mining_fill_rect: ColorRect = null
var _mining_sweet_rect: ColorRect = null

func _ensure_mining_progress_ui() -> void:
	if _mining_panel and is_instance_valid(_mining_panel):
		return
	_mining_panel = PanelContainer.new()
	_mining_panel.name = "MiningProgressPanel"
	_mining_panel.visible = false
	_mining_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mining_panel.anchor_left = 0.5
	_mining_panel.anchor_right = 0.5
	_mining_panel.anchor_top = 0.72
	_mining_panel.anchor_bottom = 0.72
	_mining_panel.offset_left = -155.0
	_mining_panel.offset_right = 155.0
	_mining_panel.offset_top = -36.0
	_mining_panel.offset_bottom = 36.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.11, 0.16, 0.90)
	sb.border_color = Color(0.28, 0.78, 0.95, 0.85)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(10)
	_mining_panel.add_theme_stylebox_override("panel", sb)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	_mining_panel.add_child(vbox)

	_mining_title_lbl = Label.new()
	_mining_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mining_title_lbl.add_theme_font_size_override("font_size", 13)
	_mining_title_lbl.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	vbox.add_child(_mining_title_lbl)

	var track := ColorRect.new()
	track.name = "Track"
	track.custom_minimum_size = Vector2(280.0, 14.0)
	track.color = Color(0.16, 0.20, 0.28, 1.0)
	vbox.add_child(track)

	_mining_sweet_rect = ColorRect.new()
	_mining_sweet_rect.name = "SweetSpot"
	_mining_sweet_rect.color = Color(1.0, 0.78, 0.15, 0.38)
	_mining_sweet_rect.anchor_left = 0.55
	_mining_sweet_rect.anchor_right = 0.88
	_mining_sweet_rect.anchor_top = 0.0
	_mining_sweet_rect.anchor_bottom = 1.0
	track.add_child(_mining_sweet_rect)

	_mining_fill_rect = ColorRect.new()
	_mining_fill_rect.name = "Fill"
	_mining_fill_rect.color = Color(0.22, 0.82, 0.96, 0.95)
	_mining_fill_rect.anchor_left = 0.0
	_mining_fill_rect.anchor_right = 0.0
	_mining_fill_rect.anchor_top = 0.0
	_mining_fill_rect.anchor_bottom = 1.0
	track.add_child(_mining_fill_rect)

	_mining_info_lbl = Label.new()
	_mining_info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mining_info_lbl.add_theme_font_size_override("font_size", 12)
	_mining_info_lbl.add_theme_color_override("font_color", Color(0.75, 0.88, 1.0))
	vbox.add_child(_mining_info_lbl)

	add_child(_mining_panel)

func _on_extraction_progress_changed(active: bool, title: String, progress: float, in_sweet_spot: bool, info: String) -> void:
	_ensure_mining_progress_ui()
	if not is_instance_valid(_mining_panel):
		return
	_mining_panel.visible = active
	if not active:
		return
	_mining_title_lbl.text = "⛏ %s · %d%%" % [title, int(roundf(clampf(progress, 0.0, 1.0) * 100.0))]
	_mining_fill_rect.anchor_right = clampf(progress, 0.0, 1.0)
	if "CRITICO" in info:
		_mining_fill_rect.color = Color(0.25, 0.95, 0.55, 0.98)
		_mining_info_lbl.add_theme_color_override("font_color", Color(0.45, 1.0, 0.65))
	elif in_sweet_spot:
		_mining_fill_rect.color = Color(1.0, 0.82, 0.22, 0.98)
		_mining_info_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
	else:
		_mining_fill_rect.color = Color(0.25, 0.80, 0.96, 0.95)
		_mining_info_lbl.add_theme_color_override("font_color", Color(0.76, 0.88, 1.0))
	_mining_info_lbl.text = info

const MAX_TOASTS := 3

func _get_max_visible_toasts() -> int:
	var vp_h := get_viewport_rect().size.y
	if vp_h <= 0.0:
		return MAX_TOASTS
	var sj_vis := is_instance_valid(side_job_panel) and side_job_panel.visible
	var wp_vis := is_instance_valid(waypoint_panel) and waypoint_panel.visible
	if vp_h < 560.0:
		return 1 if (sj_vis or wp_vis) else 2
	if vp_h < 650.0:
		return 2
	return MAX_TOASTS

func _trim_toasts_to_budget() -> void:
	if not is_instance_valid(toast_container):
		return
	var limit := _get_max_visible_toasts()
	while toast_container.get_child_count() > limit:
		var oldest := toast_container.get_child(0)
		toast_container.remove_child(oldest)
		oldest.queue_free()

func _on_notification_posted(title: String, message: String, _icon_type: String) -> void:
	var max_visible := _get_max_visible_toasts()
	while toast_container.get_child_count() >= max_visible:
		var oldest := toast_container.get_child(0)
		toast_container.remove_child(oldest)
		oldest.queue_free()

	var toast = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.15, 0.20, 0.92)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	toast.add_theme_stylebox_override("panel", style)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 1)
	var title_lbl = Label.new()
	title_lbl.text = "▶ " + title
	title_lbl.add_theme_font_size_override("font_size", 11)
	title_lbl.add_theme_color_override("font_color", Color(0.2, 0.9, 0.6))
	var msg_lbl = Label.new()
	msg_lbl.text = message
	msg_lbl.add_theme_font_size_override("font_size", 10)
	msg_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg_lbl.custom_minimum_size = Vector2(270, 0)
	
	vbox.add_child(title_lbl)
	vbox.add_child(msg_lbl)
	toast.add_child(vbox)
	toast_container.add_child(toast)
	
	# Auto remove after 5 seconds (bound to toast lifetime to avoid freed-target warnings on eviction)
	var tween = toast.create_tween()
	tween.tween_interval(4.5)
	tween.tween_property(toast, "modulate:a", 0.0, 0.5)
	tween.tween_callback(toast.queue_free)

func _on_game_state_changed(new_state: int, _old_state: int) -> void:
	visible = (new_state == GameManager.GameState.FIRST_PERSON)
	if visible:
		_update_hints_label()
		_update_waypoint_tracker()
		_update_side_job_panel()

func _update_side_job_panel() -> void:
	if not is_instance_valid(side_job_panel):
		return
	if SideJobManager == null or not SideJobManager.has_active_job():
		side_job_panel.visible = false
		return
	var aj: Dictionary = SideJobManager.active_job
	side_job_panel.visible = true
	_trim_toasts_to_budget()
	var step := int(aj.get("step", 0))
	var total := int(aj.get("total", 1))
	side_job_header.text = "⚡ %s (%d/%d)" % [str(aj.get("title", "Lavoretto")).to_upper(), step, total]
	side_job_label.text = SideJobManager.get_active_step_instruction()

func _update_objective_display(override_text: String = "") -> void:
	var q_txt := override_text
	if q_txt == "" and quest_manager and quest_manager.has_method("get_current_objective"):
		q_txt = quest_manager.get_current_objective()
	if objective_label and q_txt != "":
		objective_label.text = q_txt
	if not is_instance_valid(TechOpsManager):
		return
	var mc: Dictionary = TechOpsManager.get_macro_chapter_info()
	var pct: int = int(roundf(float(mc.get("progress", 0.0)) * 100.0))
	if is_instance_valid(objective_header):
		objective_header.text = "🎯 %s (%d%%)" % [str(mc.get("title", "OBIETTIVO ATTUALE")), pct]
		objective_header.add_theme_color_override("font_color", Color(0.45, 0.94, 1.0))
	if is_instance_valid(_chapter_bar):
		_chapter_bar.value = float(pct)
	if is_instance_valid(_skill_hint_lbl):
		var rec: Dictionary = TechOpsManager.get_recommended_skill_info()
		var rid := str(rec.get("id", ""))
		if rid != "":
			_skill_hint_lbl.text = "💡 Skill utile: %s %s (%s) · App [↑]" % [str(rec.get("icon", "⭐")), str(rec.get("title", "")), str(rec.get("cost_label", ""))]
		else:
			_skill_hint_lbl.text = "🎁 %s · [↑] Obiettivi" % str(mc.get("reward_hint", ""))

func _update_hud_display() -> void:
	_ensure_v21_signals()
	balance_label.text = "€ %0.2f" % EconomyManager.balance
	_update_reputation_label()
	_update_needs_display(NeedsManager.get_hunger(), NeedsManager.get_energy())
	_update_objective_display()
	_update_hints_label()
	_update_waypoint_tracker()
	_update_side_job_panel()
	prompt_container.visible = false

func _ensure_v21_signals() -> void:
	if has_meta("_v21_hud_sig") or not is_instance_valid(EventBus):
		return
	set_meta("_v21_hud_sig", true)
	if EventBus.has_signal("takeaway_updated"):
		EventBus.takeaway_updated.connect(_on_v21_hud_changed)
	if EventBus.has_signal("wheat_farm_updated"):
		EventBus.wheat_farm_updated.connect(_on_v21_hud_changed)
	if EventBus.has_signal("timed_jobs_updated"):
		EventBus.timed_jobs_updated.connect(_on_v21_hud_changed)
	if EventBus.has_signal("phone_messages_updated"):
		EventBus.phone_messages_updated.connect(_on_v21_hud_changed)
	if EventBus.has_signal("phone_app_installed"):
		EventBus.phone_app_installed.connect(func(_app): _on_v21_hud_changed())
	if EventBus.has_signal("chapter_changed"):
		EventBus.chapter_changed.connect(func(_idx, _t): _on_v21_hud_changed())
	if EventBus.has_signal("held_tool_changed"):
		EventBus.held_tool_changed.connect(func(_tid):
			_update_hints_label()
		)
	if EventBus.has_signal("operational_alert"):
		EventBus.operational_alert.connect(_on_operational_alert)

func _on_v21_hud_changed() -> void:
	_update_reputation_label()
	_update_hints_label()
	_update_objective_display()

func _on_operational_alert(_alert_id: String, title: String, detail: String, severity: String) -> void:
	_update_reputation_label()
	var icon := "warning"
	if severity == "critical" or severity == "error":
		icon = "error"
	elif severity == "info":
		icon = "info"
	_on_notification_posted("⚠ " + title, detail, icon)

