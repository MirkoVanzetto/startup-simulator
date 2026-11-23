class_name PhoneUI
extends Control
## PhoneUI - Interfaccia Smartphone GTA-Style 360x640 leggibile, snella e navigabile a frecce (senza cursore)
## App incluse: Mail, Fotocamera Live con auto-acquisizione missioni, Campus Einaudi (SP), Contatti, Poste EV, Bike Sprint & Stato.

signal close_requested
signal photo_snap_requested

const PHONE_W := 360.0
const PHONE_H := 640.0
const MapData = preload("res://scripts/world/world_map_data.gd")

var current_page: String = "home"
var home_cursor: int = 0
var list_cursor: int = 0
var selected_mail_id: String = ""
var contact_call_status: String = ""
var last_photo_feedback: String = ""

var _clock_lbl: Label = null
var _status_right_lbl: Label = null
var _page_title_lbl: Label = null
var _content_box: VBoxContainer = null
var _scroll: ScrollContainer = null
var _home_buttons: Array[Button] = []
var _list_buttons: Array[Button] = []
var _refresh_accum: float = 0.0

var _cam_tex: Texture2D = null
var _cam_view_rect: TextureRect = null
var _cam_target_lbl: Label = null
var _cam_flash_rect: ColorRect = null

const CONTACTS: Array[Dictionary] = [
	{
		"id": "giulia_marchetti",
		"name": "Prof.ssa Marchetti (Uni)",
		"role": "Campus Einaudi · Oltre-Po",
		"pos": Vector3(54.8, 0.0, 98.4),
		"quote": "Mostra le tue invenzioni nell'Aula evidenziata per ottenere Punti Scienza e gestire gli esami!"
	},
	{
		"id": "davide_et",
		"name": "Davide (Elettronica TO)",
		"role": "Hardware · Via del Borgo",
		"pos": Vector3(8.0, 0.0, 4.0),
		"quote": "Passa in negozio per router, server tower e workstation!"
	},
	{
		"id": "marco_bellini",
		"name": "Marco Bellini (Officina)",
		"role": "Officina Bellini · Viale Est",
		"pos": Vector3(82.0, 0.0, 27.5),
		"quote": "L'impianto dell'officina apre gli appalti industriali delle OGR."
	},
	{
		"id": "andrea_viale",
		"name": "Ing. Andrea Viale (OGR)",
		"role": "OGR Tech Hub Torino",
		"pos": Vector3(106.0, 0.0, 2.5),
		"quote": "Controlla il PC per i bandi Tier I-IV e l'espansione in Miniera e Campus!"
	},
	{
		"id": "dario_ferrero",
		"name": "Ing. Dario Ferrero",
		"role": "Miniera Alpina Val di Susa",
		"pos": Vector3(-51.5, 0.0, -12.8),
		"quote": "Piccone sui filoni, robot estrattori e Nastro verso la Raffineria!"
	},
	{
		"id": "chiara_conti",
		"name": "Dr.ssa Chiara Conti",
		"role": "Lab Droni Torino · Borgo Po",
		"pos": Vector3(24.0, 0.0, 48.0),
		"quote": "Assembla il TO-Drone MK1 in 7 fasi: sbloccherai anche Poste Nord!"
	},
	{
		"id": "poste_director",
		"name": "Direttore Poste Nord",
		"role": "Ufficio Postale Torino Nord",
		"pos": Vector3(64.8, 0.0, 9.8),
		"quote": "Costruisci il Furgone Elettrico TO-Posta EV e gestisci le rotte!"
	},
	{
		"id": "mario_pizza",
		"name": "Mario (Pizzeria da Mario)",
		"role": "Piazzetta San Carlo",
		"pos": Vector3(9.5, 0.0, 12.2),
		"quote": "Pizza calda e caffè per ricaricare subito energia!"
	},
	{
		"id": "bruno_forno",
		"name": "Bruno (Forno & Alimentari)",
		"role": "Piazzetta San Carlo Ovest",
		"pos": Vector3(-9.5, 0.0, 12.2),
		"quote": "Focacce e provviste aperte dalle 06:30 alle 21:30!"
	}
]

func _ready() -> void:
	custom_minimum_size = Vector2(PHONE_W, PHONE_H)
	size = Vector2(PHONE_W, PHONE_H)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_connect_signals()
	refresh_all()

func _connect_signals() -> void:
	if is_instance_valid(EventBus):
		EventBus.time_tick.connect(func(_h, _m, _d): _update_status_bar())
		EventBus.funds_changed.connect(func(_b, _d, _r): _update_status_bar())
		EventBus.needs_changed.connect(func(_h, _e): _update_status_bar())
		EventBus.tech_ops_updated.connect(refresh_all)
		if EventBus.has_signal("campus_updated"):
			EventBus.campus_updated.connect(refresh_all)
		if EventBus.has_signal("science_points_changed"):
			EventBus.science_points_changed.connect(func(_sp, _d, _r): refresh_all())
		if EventBus.has_signal("takeaway_updated"):
			EventBus.takeaway_updated.connect(refresh_all)
		if EventBus.has_signal("wheat_farm_updated"):
			EventBus.wheat_farm_updated.connect(refresh_all)
		if EventBus.has_signal("timed_jobs_updated"):
			EventBus.timed_jobs_updated.connect(refresh_all)
		if EventBus.has_signal("held_tool_changed"):
			EventBus.held_tool_changed.connect(func(_tid): refresh_all())
		if EventBus.has_signal("operational_alert"):
			EventBus.operational_alert.connect(func(_id, _t, _d, _sev): refresh_all())
		if EventBus.has_signal("phone_messages_updated"):
			EventBus.phone_messages_updated.connect(refresh_all)
		if EventBus.has_signal("phone_app_installed"):
			EventBus.phone_app_installed.connect(func(_app_id): refresh_all())
		if EventBus.has_signal("chapter_changed"):
			EventBus.chapter_changed.connect(func(_cidx, _ct): refresh_all())
		EventBus.contract_updated.connect(func(_id, _st): refresh_all())
		EventBus.contract_completed.connect(func(_id, _r, _rep): refresh_all())

func set_camera_preview_texture(tex: Texture2D) -> void:
	_cam_tex = tex
	if _cam_view_rect and is_instance_valid(_cam_view_rect):
		_cam_view_rect.texture = tex

func update_framed_target_preview(info: Dictionary) -> void:
	if not _cam_target_lbl or not is_instance_valid(_cam_target_lbl):
		return
	if not info.is_empty():
		var lid := String(info.get("id", ""))
		var title := String(info.get("title", "Luogo"))
		var mission := String(info.get("mission", ""))
		var sp := 0
		if is_instance_valid(TechOpsManager) and TechOpsManager.PHOTO_LANDMARKS.has(lid):
			sp = int(TechOpsManager.PHOTO_LANDMARKS[lid].get("sp", 0))
		if bool(info.get("album_done", false)) and (mission == "" or bool(info.get("mission_done", false))):
			_cam_target_lbl.text = "✔ %s (Già acquisito)" % title
			_cam_target_lbl.add_theme_color_override("font_color", Color(0.55, 1.0, 0.72))
		else:
			var tag := " · +%d SP" % sp if sp > 0 else ""
			if mission != "":
				_cam_target_lbl.text = "🎯 %s%s · [Click/Invio] SCATTA!" % [title, tag]
			else:
				_cam_target_lbl.text = "🎯 %s · [Click/Invio] SCATTA!" % title
			_cam_target_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.25))
	else:
		_cam_target_lbl.text = "🔍 Inquadra un monumento o edificio di Torino"
		_cam_target_lbl.add_theme_color_override("font_color", Color(0.82, 0.90, 0.98))

func on_photo_captured_feedback(res: Dictionary) -> void:
	if bool(res.get("ok", false)):
		var title := String(res.get("title", "Foto"))
		var m := String(res.get("mission_title", res.get("mission", "")))
		var sp := int(res.get("sp", 0))
		if m != "":
			last_photo_feedback = "✅ %s\n🎯 Missione: %s%s" % [title, m, (" (+%d SP)" % sp if sp > 0 else "")]
		else:
			last_photo_feedback = "✅ Scatto salvato: %s" % title
	elif String(res.get("reason", "")) == "already":
		last_photo_feedback = "ℹ Soggetto già presente nell'album."
	else:
		last_photo_feedback = "❌ Inquadra meglio il soggetto prima di scattare."

	refresh_all()
	if _cam_flash_rect and is_instance_valid(_cam_flash_rect):
		_cam_flash_rect.visible = true
		_cam_flash_rect.color = Color(1.0, 1.0, 1.0, 0.85)
		var tw := create_tween()
		tw.tween_property(_cam_flash_rect, "color:a", 0.0, 0.24)
		tw.tween_callback(func():
			if is_instance_valid(_cam_flash_rect):
				_cam_flash_rect.visible = false
		)

func _process(delta: float) -> void:
	_refresh_accum += delta
	if _refresh_accum >= 0.50:
		_refresh_accum = 0.0
		_update_status_bar()
		var live_sprint := current_page == "sprint" and is_instance_valid(TechOpsManager) and TechOpsManager.bike_sprint_active
		var live_poste := current_page == "poste" and is_instance_valid(TechOpsManager) and (not TechOpsManager.active_poste_express.is_empty() or not TechOpsManager.active_poste_parcel.is_empty())
		var live_jobs := current_page == "takeaway_farm" and is_instance_valid(TechOpsManager) and not TechOpsManager.active_timed_jobs.is_empty()
		if live_sprint or live_poste or live_jobs:
			_rebuild_page()

func _build_ui() -> void:
	var bg := Panel.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bgs := StyleBoxFlat.new()
	bgs.bg_color = Color(0.035, 0.055, 0.105, 0.99)
	bgs.border_color = Color(0.26, 0.62, 0.92, 0.68)
	bgs.set_border_width_all(2)
	bgs.set_corner_radius_all(18)
	bg.add_theme_stylebox_override("panel", bgs)
	add_child(bg)

	var root_v := VBoxContainer.new()
	root_v.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_v.add_theme_constant_override("separation", 0)
	add_child(root_v)

	# 1. Status bar (Orologio chiaro e grande + € + Energia)
	var status_panel := PanelContainer.new()
	var ssb := StyleBoxFlat.new()
	ssb.bg_color = Color(0.02, 0.035, 0.075, 0.99)
	ssb.corner_radius_top_left = 18
	ssb.corner_radius_top_right = 18
	ssb.content_margin_left = 14
	ssb.content_margin_right = 14
	ssb.content_margin_top = 8
	ssb.content_margin_bottom = 7
	status_panel.add_theme_stylebox_override("panel", ssb)
	root_v.add_child(status_panel)

	var status_h := HBoxContainer.new()
	status_panel.add_child(status_h)

	_clock_lbl = Label.new()
	_clock_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_clock_lbl.add_theme_font_size_override("font_size", 15)
	_clock_lbl.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	status_h.add_child(_clock_lbl)

	_status_right_lbl = Label.new()
	_status_right_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_right_lbl.add_theme_font_size_override("font_size", 14)
	_status_right_lbl.add_theme_color_override("font_color", Color(0.42, 0.98, 0.72))
	status_h.add_child(_status_right_lbl)

	# 2. Header pagina attiva ben leggibile
	var hdr_panel := PanelContainer.new()
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color(0.065, 0.105, 0.195, 0.98)
	hsb.border_color = Color(0.28, 0.72, 1.0, 0.55)
	hsb.border_width_bottom = 2
	hsb.content_margin_left = 14
	hsb.content_margin_right = 14
	hsb.content_margin_top = 9
	hsb.content_margin_bottom = 9
	hdr_panel.add_theme_stylebox_override("panel", hsb)
	root_v.add_child(hdr_panel)

	_page_title_lbl = Label.new()
	_page_title_lbl.text = "TO-PHONE OS"
	_page_title_lbl.add_theme_font_size_override("font_size", 17)
	_page_title_lbl.add_theme_color_override("font_color", Color(0.60, 0.94, 1.0))
	hdr_panel.add_child(_page_title_lbl)

	# 3. Area Contenuto pulita e spaziosa
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_v.add_child(_scroll)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	_scroll.add_child(margin)

	_content_box = VBoxContainer.new()
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 9)
	margin.add_child(_content_box)

	# 4. Barra dock inferiore arrotondata
	var nav_panel := PanelContainer.new()
	var nsb := StyleBoxFlat.new()
	nsb.bg_color = Color(0.02, 0.035, 0.075, 0.99)
	nsb.border_color = Color(0.24, 0.58, 0.88, 0.45)
	nsb.border_width_top = 2
	nsb.corner_radius_bottom_left = 18
	nsb.corner_radius_bottom_right = 18
	nsb.content_margin_left = 10
	nsb.content_margin_right = 10
	nsb.content_margin_top = 8
	nsb.content_margin_bottom = 9
	nav_panel.add_theme_stylebox_override("panel", nsb)
	root_v.add_child(nav_panel)

	var nav_h := HBoxContainer.new()
	nav_h.add_theme_constant_override("separation", 8)
	nav_panel.add_child(nav_h)

	var back_btn := _make_footer_btn("◀ Indietro", go_back)
	var home_btn := _make_footer_btn("⌂ Home", func(): open_page("home"))
	var close_btn := _make_footer_btn("✕ Riponi", func(): close_requested.emit())
	nav_h.add_child(back_btn)
	nav_h.add_child(home_btn)
	nav_h.add_child(close_btn)

func _make_footer_btn(txt: String, cb: Callable) -> Button:
	var b := Button.new()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 36)
	b.text = txt
	b.add_theme_font_size_override("font_size", 13)
	_apply_button_styles(b, Color(0.08, 0.13, 0.24), Color(0.16, 0.28, 0.48), Color(0.32, 0.62, 0.92, 0.45), 10)
	b.pressed.connect(cb)
	return b

func _update_status_bar() -> void:
	if _clock_lbl and is_instance_valid(CalendarSystem):
		_clock_lbl.text = "🕒 %02d:%02d · G%d" % [CalendarSystem.current_hour, CalendarSystem.current_minute, CalendarSystem.current_day]
	if _status_right_lbl and is_instance_valid(EconomyManager) and is_instance_valid(NeedsManager):
		_status_right_lbl.text = "€ %0.0f · ⚡%d%%" % [EconomyManager.balance, int(roundf(NeedsManager.get_energy()))]

func refresh_all() -> void:
	_update_status_bar()
	_rebuild_page()

func open_page(page_id: String) -> void:
	current_page = page_id
	list_cursor = 0
	if page_id != "contacts":
		contact_call_status = ""
	if page_id != "mail":
		selected_mail_id = ""
	if page_id == "objectives" and is_instance_valid(TechOpsManager):
		TechOpsManager.mark_phone_messages_read()
	_rebuild_page()
	if _scroll:
		_scroll.scroll_vertical = 0

func go_back() -> void:
	if current_page == "mail" and selected_mail_id != "":
		selected_mail_id = ""
		_rebuild_page()
		return
	if current_page != "home":
		open_page("home")
		return
	close_requested.emit()

func nav_dir(dx: int, dy: int) -> void:
	if current_page == "home" and _home_buttons.size() > 0:
		var cols := 3
		var cur_col := home_cursor % cols
		var cur_row := home_cursor / cols
		if dx != 0:
			cur_col = posmod(cur_col + dx, cols)
		if dy != 0:
			var rows := ceili(float(_home_buttons.size()) / float(cols))
			cur_row = posmod(cur_row + dy, rows)
		home_cursor = clampi(cur_row * cols + cur_col, 0, _home_buttons.size() - 1)
		_highlight_focus()
		return
	if _list_buttons.size() > 0:
		list_cursor = posmod(list_cursor + dy + dx, _list_buttons.size())
		_highlight_focus()

func activate_selected() -> void:
	if current_page == "home" and home_cursor >= 0 and home_cursor < _home_buttons.size():
		_home_buttons[home_cursor].emit_signal("pressed")
		return
	if list_cursor >= 0 and list_cursor < _list_buttons.size():
		_list_buttons[list_cursor].emit_signal("pressed")

func _apply_button_styles(btn: Button, norm_bg: Color, foc_bg: Color, norm_border: Color = Color(0.45, 0.65, 0.90, 0.45), corner: int = 10) -> void:
	var ns := StyleBoxFlat.new()
	ns.bg_color = norm_bg
	ns.border_color = norm_border
	ns.set_border_width_all(2)
	ns.set_corner_radius_all(corner)
	ns.content_margin_left = 10
	ns.content_margin_right = 10
	ns.content_margin_top = 8
	ns.content_margin_bottom = 8

	var fs := StyleBoxFlat.new()
	fs.bg_color = foc_bg
	fs.border_color = Color(0.32, 0.96, 1.0, 1.0)
	fs.set_border_width_all(4)
	fs.set_corner_radius_all(corner)
	fs.content_margin_left = 10
	fs.content_margin_right = 10
	fs.content_margin_top = 8
	fs.content_margin_bottom = 8

	btn.set_meta("_norm_sb", ns)
	btn.set_meta("_foc_sb", fs)
	btn.add_theme_stylebox_override("normal", ns)
	btn.add_theme_stylebox_override("hover", fs)
	btn.add_theme_stylebox_override("pressed", fs)
	btn.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))

func _highlight_focus() -> void:
	var pool := _home_buttons if current_page == "home" else _list_buttons
	var idx := home_cursor if current_page == "home" else list_cursor
	for i in range(pool.size()):
		var b := pool[i]
		if not is_instance_valid(b):
			continue
		var is_foc := (i == idx)
		if b.has_meta("_foc_sb") and b.has_meta("_norm_sb"):
			b.add_theme_stylebox_override("normal", b.get_meta("_foc_sb") if is_foc else b.get_meta("_norm_sb"))
		b.modulate = Color(1.08, 1.08, 1.12) if is_foc else Color.WHITE
		if is_foc and _scroll and is_instance_valid(_scroll) and b.is_inside_tree():
			if idx == 0:
				_scroll.set_deferred("scroll_vertical", 0)
			else:
				_scroll.call_deferred("ensure_control_visible", b)

func _clear_content() -> void:
	_home_buttons.clear()
	_list_buttons.clear()
	_cam_view_rect = null
	_cam_target_lbl = null
	_cam_flash_rect = null
	if not _content_box:
		return
	for ch in _content_box.get_children():
		ch.queue_free()

func _make_card(bg_col: Color, border_col: Color) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(11)
	pc.add_theme_stylebox_override("panel", sb)
	return pc

func _make_lbl(txt: String, font_sz: int = 16, col: Color = Color(0.95, 0.97, 1.0)) -> Label:
	var l := Label.new()
	l.text = txt
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", font_sz)
	l.add_theme_color_override("font_color", col)
	return l

func _rebuild_page() -> void:
	if not _content_box:
		return
	_clear_content()
	match current_page:
		"home":
			_build_home_page()
		"objectives":
			_build_objectives_page()
		"store":
			_build_store_page()
		"bank":
			_build_bank_page()
		"mail":
			_build_mail_page()
		"contacts":
			_build_contacts_page()
		"camera":
			_build_camera_page()
		"campus":
			_build_campus_page()
		"poste":
			_build_poste_page()
		"sprint":
			_build_sprint_page()
		"stats":
			_build_stats_page()
		"takeaway_farm":
			_build_takeaway_farm_page()
		"external_staff":
			_build_external_staff_page()
	_highlight_focus()

func _collect_phone_mails() -> Array[Dictionary]:
	var mails: Array[Dictionary] = []
	if is_instance_valid(ContractManager):
		for cid in ContractManager.active_contracts:
			var c = ContractManager.active_contracts[cid]
			if not (c is Dictionary):
				continue
			var st := str(c.get("status", ""))
			if st == "completed":
				continue
			mails.append({
				"id": "active_" + str(cid),
				"cid": str(cid),
				"sender": str(c.get("client", "Cliente")),
				"subject": "[%s] %s" % [("PRONTO ✔" if st == "built" else "IN CORSO"), str(c.get("title", cid))],
				"body": "Compenso: € %0.2f (+%d★)\n%s\n\n%s" % [
					float(c.get("budget", 0.0)),
					int(c.get("star_reward", 1)),
					str(c.get("objective_text", c.get("category", "Sviluppo digitale"))),
					("Pronto! Premi Consegna sotto." if st == "built" else "Completa sul PC o dal cliente.")
				],
				"can_deliver": (st == "built"),
				"can_accept": false
			})
		for fc in ContractManager.marketplace_contracts:
			if not (fc is Dictionary):
				continue
			var fcid := str(fc.get("id", ""))
			mails.append({
				"id": "lead_" + fcid,
				"cid": fcid,
				"sender": str(fc.get("client", "Lead Web")),
				"subject": "[NUOVO] %s (€ %0.0f)" % [str(fc.get("title", fcid)), float(fc.get("budget", 0.0))],
				"body": "Nuovo incarico da %s\nCompenso: € %0.2f (+%d★)\nSettore: %s" % [
					str(fc.get("client", "")), float(fc.get("budget", 0.0)), int(fc.get("star_reward", 1)), str(fc.get("category", "Web"))
				],
				"can_deliver": false,
				"can_accept": true
			})
	mails.append({
		"id": "sys_campus",
		"cid": "",
		"sender": "Campus Universitario Einaudi",
		"subject": "Terza Missione · Punti Scienza & Esami",
		"body": "Attraversa il Ponte del Po: 5 Aule ti aspettano!\nMostra le tue invenzioni per fare 🧪 Punti Scienza, poi dopo 2 giorni sorveglia l'esame contro i copiatori!",
		"can_deliver": false,
		"can_accept": false
	})
	mails.append({
		"id": "sys_poste",
		"cid": "",
		"sender": "Poste Torino Nord",
		"subject": "Appalto Furgone Elettrico TO-Posta EV",
		"body": "Completa il TO-Drone MK1, poi all'Ufficio Postale Torino Nord costruisci il Furgone EV (6 fasi) e gestisci rotte e pacchi!",
		"can_deliver": false,
		"can_accept": false
	})
	mails.append({
		"id": "sys_torino",
		"cid": "",
		"sender": "TorinoGram Missioni Foto",
		"subject": "Scatta Foto Monumenti -> Auto Missione",
		"body": "Apri l'app Foto per vedere in diretta dall'obiettivo! Appena scatti la foto di Mole, Campus, Galleria, Po, Poste o OGR acquisisci subito la missione!",
		"can_deliver": false,
		"can_accept": false
	})
	return mails

func _build_home_page() -> void:
	_page_title_lbl.text = "TO-PHONE OS · TORINO"
	var sp := TechOpsManager.science_points if is_instance_valid(TechOpsManager) else 0
	var rc := TechOpsManager.research_credits if is_instance_valid(TechOpsManager) else 0
	var bal := EconomyManager.balance if is_instance_valid(EconomyManager) else 0.0
	var alerts: Array[Dictionary] = TechOpsManager.get_operational_alerts() if is_instance_valid(TechOpsManager) else []
	var mc: Dictionary = TechOpsManager.get_macro_chapter_info() if is_instance_valid(TechOpsManager) else {}
	var unread_sms: int = TechOpsManager.get_unread_phone_messages_count() if is_instance_valid(TechOpsManager) else 0

	var summary := _make_card(Color(0.065, 0.11, 0.21), Color(0.98, 0.42, 0.30, 0.92) if alerts.size() > 0 else (Color(1.0, 0.84, 0.25, 0.95) if unread_sms > 0 else Color(0.28, 0.72, 1.0, 0.85)))
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 4)
	summary.add_child(sv)
	sv.add_child(_make_lbl("💰 € %0.0f   🔬 %d RC   🧪 %d SP" % [bal, rc, sp], 16, Color(1.0, 0.96, 0.75)))
	if not mc.is_empty():
		var pct := int(roundf(float(mc.get("progress", 0.0)) * 100.0))
		sv.add_child(_make_lbl("🎯 %s (%d%%)\n▶ %s" % [str(mc.get("title", "")), pct, str(mc.get("step_text", ""))], 12, Color(0.74, 0.94, 1.0)))
	if unread_sms > 0:
		sv.add_child(_make_lbl("📩 %d nuovi SMS · Apri app 🎯 Obiettivi!" % unread_sms, 12, Color(1.0, 0.90, 0.32)))
	elif alerts.size() > 0:
		sv.add_child(_make_lbl("⚠ %d ALLERT%s: %s" % [alerts.size(), "A" if alerts.size() == 1 else "E", str(alerts[0].get("title", "Controlla Pizzeria/Staff"))], 12, Color(1.0, 0.62, 0.48)))
	elif is_instance_valid(TechOpsManager) and TechOpsManager.active_timed_jobs.size() > 0:
		sv.add_child(_make_lbl("⏱ %d lavor%s in corso (3–6h)" % [TechOpsManager.active_timed_jobs.size(), "o" if TechOpsManager.active_timed_jobs.size() == 1 else "i"], 12, Color(0.62, 0.95, 0.82)))
	_content_box.add_child(summary)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_content_box.add_child(grid)

	var mail_cnt := _collect_phone_mails().size()
	var photo_cnt := TechOpsManager.photo_album.size() if is_instance_valid(TechOpsManager) else 0
	var photo_tot := TechOpsManager.PHOTO_LANDMARK_ORDER.size() if is_instance_valid(TechOpsManager) else 9
	var van_step := TechOpsManager.poste_van_step if is_instance_valid(TechOpsManager) else 0
	var ch_idx := int(mc.get("chapter_idx", 1))
	var avail_store := 0
	if is_instance_valid(TechOpsManager):
		for sc in TechOpsManager.get_store_app_catalog():
			if bool(sc.get("unlocked", false)) and not bool(sc.get("installed", false)):
				avail_store += 1

	var pizz_sub := "€20k"
	if is_instance_valid(TechOpsManager) and TechOpsManager.takeaway_owned:
		pizz_sub = "Fama %d" % TechOpsManager.get_takeaway_fame()
	var ext_rows: Array[Dictionary] = TechOpsManager.get_external_staff_rows() if is_instance_valid(TechOpsManager) else []
	var ext_hired := 0
	var ext_strike := 0
	for r in ext_rows:
		if bool(r.get("hired", false)):
			ext_hired += 1
		if bool(r.get("on_strike", false)):
			ext_strike += 1
	var ext_sub := ("%d · ✊%d" % [ext_hired, ext_strike]) if ext_strike > 0 else ("%d attivi" % ext_hired)

	var obj_sub := ("📩 %d SMS" % unread_sms) if unread_sms > 0 else ("Cap.%d/8" % ch_idx)
	var store_sub := ("%d Nuove!" % avail_store) if avail_store > 0 else "App OS"

	var all_apps := [
		{"id": "mail", "label": "✉\nMAIL\n%d" % mail_cnt, "bg": Color(0.14, 0.32, 0.64), "fbg": Color(0.22, 0.46, 0.86)},
		{"id": "camera", "label": "📷\nFOTO\n%d/%d" % [photo_cnt, photo_tot], "bg": Color(0.52, 0.20, 0.44), "fbg": Color(0.72, 0.28, 0.60)},
		{"id": "objectives", "label": "🎯\nOBIETTIVI\n%s" % obj_sub, "bg": Color(0.16, 0.36, 0.58) if unread_sms == 0 else Color(0.56, 0.36, 0.08), "fbg": Color(0.24, 0.52, 0.82) if unread_sms == 0 else Color(0.78, 0.52, 0.14)},
		{"id": "contacts", "label": "👥\nCONTATTI\n%d" % CONTACTS.size(), "bg": Color(0.14, 0.44, 0.34), "fbg": Color(0.20, 0.64, 0.48)},
		{"id": "sprint", "label": "🚲\nBICI\nSprint", "bg": Color(0.26, 0.22, 0.52), "fbg": Color(0.38, 0.34, 0.74)},
		{"id": "store", "label": "🛒\nSTORE\n%s" % store_sub, "bg": Color(0.12, 0.40, 0.46) if avail_store == 0 else Color(0.14, 0.52, 0.32), "fbg": Color(0.18, 0.58, 0.66) if avail_store == 0 else Color(0.20, 0.74, 0.46)},
		{"id": "bank", "label": "💳\nBANCA\n€%0.0f" % bal, "bg": Color(0.14, 0.38, 0.26), "fbg": Color(0.20, 0.56, 0.38)},
		{"id": "campus", "label": "🎓\nCAMPUS\n🧪 %d" % sp, "bg": Color(0.14, 0.42, 0.60), "fbg": Color(0.20, 0.60, 0.82)},
		{"id": "poste", "label": "📮\nPOSTE EV\nVan %d/6" % van_step, "bg": Color(0.56, 0.40, 0.12), "fbg": Color(0.76, 0.56, 0.18)},
		{"id": "takeaway_farm", "label": "🍕\nPIZZERIA\n%s" % pizz_sub, "bg": Color(0.58, 0.26, 0.14), "fbg": Color(0.80, 0.38, 0.20)},
		{"id": "external_staff", "label": "🧑‍🍳\nSTAFF EST\n%s" % ext_sub, "bg": Color(0.42, 0.24, 0.14) if ext_strike == 0 else Color(0.62, 0.14, 0.14), "fbg": Color(0.60, 0.36, 0.20) if ext_strike == 0 else Color(0.82, 0.20, 0.20)}
	]
	for app in all_apps:
		var aid := str(app["id"])
		if is_instance_valid(TechOpsManager) and not TechOpsManager.is_phone_app_installed(aid):
			continue
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(102, 86)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.text = str(app["label"])
		btn.add_theme_font_size_override("font_size", 13)
		_apply_button_styles(btn, app["bg"], app["fbg"], Color(1, 1, 1, 0.26), 14)
		btn.pressed.connect(func():
			if is_instance_valid(SoundManager):
				SoundManager.play_ui_click()
			open_page(aid)
		)
		grid.add_child(btn)
		_home_buttons.append(btn)

func _build_objectives_page() -> void:
	_page_title_lbl.text = "🎯 OBIETTIVI & SMS"
	if not is_instance_valid(TechOpsManager):
		return
	var mc: Dictionary = TechOpsManager.get_macro_chapter_info()
	var pct := int(roundf(float(mc.get("progress", 0.0)) * 100.0))
	var ch_card := _make_card(Color(0.08, 0.14, 0.24), Color(0.32, 0.88, 1.0))
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 5)
	ch_card.add_child(cv)
	cv.add_child(_make_lbl("🏁 %s · %d%%" % [str(mc.get("title", "")), pct], 16, Color(0.55, 0.94, 1.0)))
	cv.add_child(_make_lbl("Cosa fare ora:\n%s" % str(mc.get("step_text", "")), 14, Color(0.95, 0.98, 1.0)))
	cv.add_child(_make_lbl("🎁 Sblocca: %s" % str(mc.get("reward_hint", "")), 12, Color(0.62, 0.96, 0.72)))
	_content_box.add_child(ch_card)

	var poi_id := str(mc.get("target_poi", "studio"))
	var poi: Dictionary = MapData.get_poi(poi_id)
	if not poi.is_empty():
		var gps_b := Button.new()
		gps_b.custom_minimum_size = Vector2(0, 44)
		gps_b.text = "⚑ GPS → %s" % str(poi.get("name", poi_id))
		gps_b.add_theme_font_size_override("font_size", 15)
		_apply_button_styles(gps_b, Color(0.14, 0.36, 0.56), Color(0.22, 0.54, 0.82))
		gps_b.pressed.connect(func():
			if is_instance_valid(GameManager):
				GameManager.set_waypoint(str(poi["id"]), str(poi["name"]), poi["pos"])
			if is_instance_valid(SoundManager):
				SoundManager.play_ui_success()
		)
		_content_box.add_child(gps_b)
		_list_buttons.append(gps_b)

	if TechOpsManager.drone_built and TechOpsManager.current_map_id == 1:
		var sub_g: String = TechOpsManager.get_persistent_sub_objective_guidance()
		var p_rows: Array[Dictionary] = TechOpsManager.get_active_parts_checklist()
		var p_card := _make_card(Color(0.08, 0.16, 0.16), Color(0.28, 0.94, 0.78))
		var pv := VBoxContainer.new()
		pv.add_theme_constant_override("separation", 4)
		p_card.add_child(pv)
		pv.add_child(_make_lbl("🔧 DA CHI PASSARE (PEZZI & STEP ATTIVI)", 14, Color(0.45, 0.98, 0.85)))
		if sub_g != "":
			pv.add_child(_make_lbl(sub_g, 13, Color(0.95, 0.98, 1.0)))
		for pr in p_rows:
			var got_p: bool = bool(pr.get("collected", false))
			var st_ic: String = "✔" if got_p else "👉"
			var col_p: Color = Color(0.55, 0.96, 0.68) if got_p else Color(1.0, 0.88, 0.42)
			pv.add_child(_make_lbl("%s %s → %s (%s)" % [st_ic, str(pr.get("part_title", "")), str(pr.get("npc", "")), str(pr.get("proj_title", ""))], 12, col_p))
		_content_box.add_child(p_card)

	var rec: Dictionary = TechOpsManager.get_recommended_skill_info()
	if not rec.is_empty():
		var sk_card := _make_card(Color(0.14, 0.12, 0.07), Color(1.0, 0.84, 0.25))
		var sv := VBoxContainer.new()
		sv.add_theme_constant_override("separation", 3)
		sk_card.add_child(sv)
		sv.add_child(_make_lbl("💡 SKILL UTILE: %s %s (%s)" % [str(rec.get("icon", "⭐")), str(rec.get("title", "")), str(rec.get("cost_label", ""))], 14, Color(1.0, 0.90, 0.38)))
		sv.add_child(_make_lbl(str(rec.get("reason", "")), 12, Color(0.92, 0.94, 0.98)))
		_content_box.add_child(sk_card)

	var road_card := _make_card(Color(0.08, 0.12, 0.20), Color(0.42, 0.62, 0.88, 0.65))
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 3)
	road_card.add_child(rv)
	rv.add_child(_make_lbl("🗺 ROADMAP STARTUP TORINO", 14, Color(0.68, 0.90, 1.0)))
	for chk in (mc.get("checklist", []) as Array):
		var done := bool(chk.get("done", false))
		rv.add_child(_make_lbl("%s %s" % [("✔" if done else "○"), str(chk.get("label", ""))], 12, Color(0.50, 0.96, 0.68) if done else Color(0.84, 0.88, 0.95)))
	_content_box.add_child(road_card)

	var msgs: Array[Dictionary] = TechOpsManager.get_phone_messages()
	var sms_hdr := _make_lbl("📩 MESSAGGI SMS GUIDA (%d)" % msgs.size(), 15, Color(1.0, 0.90, 0.42))
	_content_box.add_child(sms_hdr)
	for m in msgs:
		var mc_card := _make_card(Color(0.09, 0.14, 0.22), Color(0.35, 0.72, 1.0, 0.65))
		var mv := VBoxContainer.new()
		mv.add_theme_constant_override("separation", 3)
		mc_card.add_child(mv)
		mv.add_child(_make_lbl("%s · G%d %02d:00" % [str(m.get("sender", "")), int(m.get("day", 1)), int(m.get("hour", 9))], 12, Color(0.55, 0.90, 1.0)))
		mv.add_child(_make_lbl(str(m.get("title", "")), 14, Color(1.0, 0.92, 0.45)))
		mv.add_child(_make_lbl(str(m.get("body", "")), 13, Color(0.90, 0.95, 1.0)))
		_content_box.add_child(mc_card)

func _build_store_page() -> void:
	_page_title_lbl.text = "🛒 APP STORE TORINO"
	if not is_instance_valid(TechOpsManager):
		return
	var intro := _make_card(Color(0.07, 0.13, 0.22), Color(0.30, 0.86, 1.0))
	intro.add_child(_make_lbl("Scarica nuove app gestionali man mano che la tua startup cresce a Torino!", 13, Color(0.86, 0.95, 1.0)))
	_content_box.add_child(intro)

	for item in TechOpsManager.get_store_app_catalog():
		var aid := str(item["id"])
		var unlocked := bool(item.get("unlocked", false))
		var installed := bool(item.get("installed", false))
		var bg := Color(0.08, 0.18, 0.14) if installed else (Color(0.09, 0.15, 0.26) if unlocked else Color(0.08, 0.10, 0.15))
		var br := Color(0.35, 0.94, 0.60) if installed else (Color(1.0, 0.84, 0.28) if unlocked else Color(0.35, 0.42, 0.54, 0.60))
		var card := _make_card(bg, br)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 5)
		card.add_child(v)
		v.add_child(_make_lbl("%s %s" % [str(item["icon"]), str(item["title"])], 15, Color(1.0, 0.94, 0.55) if not installed else Color(0.55, 0.98, 0.72)))
		v.add_child(_make_lbl(str(item["desc"]), 13, Color(0.86, 0.92, 0.98)))
		if installed:
			var open_b := Button.new()
			open_b.custom_minimum_size = Vector2(0, 40)
			open_b.text = "✔ INSTALLATA · Apri App"
			open_b.add_theme_font_size_override("font_size", 14)
			_apply_button_styles(open_b, Color(0.14, 0.36, 0.24), Color(0.22, 0.54, 0.36))
			open_b.pressed.connect(func(): open_page(aid))
			v.add_child(open_b)
			_list_buttons.append(open_b)
		elif unlocked:
			var dl_b := Button.new()
			dl_b.custom_minimum_size = Vector2(0, 42)
			dl_b.text = "⬇ SCARICA GRATIS"
			dl_b.add_theme_font_size_override("font_size", 15)
			_apply_button_styles(dl_b, Color(0.16, 0.44, 0.28), Color(0.24, 0.64, 0.42))
			dl_b.pressed.connect(func():
				if TechOpsManager.install_phone_app(aid):
					refresh_all()
			)
			v.add_child(dl_b)
			_list_buttons.append(dl_b)
		else:
			v.add_child(_make_lbl("🔒 Sblocco: %s" % str(item.get("unlock_hint", "")), 12, Color(1.0, 0.72, 0.40)))
		_content_box.add_child(card)

func _build_bank_page() -> void:
	_page_title_lbl.text = "💳 BANCA & FINANZE"
	if not is_instance_valid(TechOpsManager):
		return
	var fb: Dictionary = TechOpsManager.get_finance_breakdown()
	var bal := float(fb.get("balance", 0.0))
	var tot_in := float(fb.get("total_daily_income", 0.0))
	var tot_out := float(fb.get("total_daily_expense", 0.0))
	var net := float(fb.get("net_daily", 0.0))
	var net_sign := "+" if net >= 0.0 else "-"

	var top_card := _make_card(Color(0.07, 0.14, 0.22), Color(0.32, 0.92, 0.65) if net >= 0.0 else Color(1.0, 0.42, 0.36))
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 4)
	top_card.add_child(tv)
	tv.add_child(_make_lbl("💰 Saldo: € %.2f" % bal, 18, Color(0.55, 0.98, 0.75)))
	tv.add_child(_make_lbl("📈 Entrate: +€ %.0f/g   |   📉 Costi: -€ %.0f/g\n⚖ Bilancio Netto: %s€ %.0f/giorno" % [tot_in, tot_out, net_sign, absf(net)], 14, Color(0.92, 0.96, 1.0)))
	_content_box.add_child(top_card)

	var inc_rows: Array = fb.get("income_rows", [])
	var in_card := _make_card(Color(0.07, 0.16, 0.13), Color(0.34, 0.88, 0.56))
	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 4)
	in_card.add_child(iv)
	iv.add_child(_make_lbl("📈 ENTRATE AUTOMATICHE (+€ %.0f/g)" % tot_in, 15, Color(0.60, 0.98, 0.74)))
	if inc_rows.is_empty():
		iv.add_child(_make_lbl("Nessuna entrata passiva ancora attiva (Rack, Team, Pizzeria, Poste EV).", 12, Color(0.80, 0.88, 0.92)))
	else:
		for ir in inc_rows:
			iv.add_child(_make_lbl("• %s: +€%.0f/g\n  %s" % [str(ir.get("label", "")), float(ir.get("daily_eur", 0.0)), str(ir.get("detail", ""))], 12, Color(0.88, 0.98, 0.92)))
	_content_box.add_child(in_card)

	var exp_rows: Array = fb.get("expense_rows", [])
	var ex_card := _make_card(Color(0.18, 0.09, 0.10), Color(0.96, 0.44, 0.38))
	var ev := VBoxContainer.new()
	ev.add_theme_constant_override("separation", 4)
	ex_card.add_child(ev)
	ev.add_child(_make_lbl("📉 COSTI FISSI & PERSONALE (-€ %.0f/g)" % tot_out, 15, Color(1.0, 0.72, 0.65)))
	for er in exp_rows:
		ev.add_child(_make_lbl("• %s: -€%.0f/g (%s)" % [str(er.get("label", "")), float(er.get("daily_eur", 0.0)), str(er.get("detail", ""))], 12, Color(0.98, 0.86, 0.84)))
	_content_box.add_child(ex_card)

	if TechOpsManager.is_phone_app_installed("external_staff"):
		var st_b := Button.new()
		st_b.custom_minimum_size = Vector2(0, 42)
		st_b.text = "🧑‍🍳 Apri Stipendi Staff Esterno"
		st_b.add_theme_font_size_override("font_size", 14)
		_apply_button_styles(st_b, Color(0.28, 0.20, 0.14), Color(0.46, 0.32, 0.20))
		st_b.pressed.connect(func(): open_page("external_staff"))
		_content_box.add_child(st_b)
		_list_buttons.append(st_b)

func _build_mail_page() -> void:
	var mails := _collect_phone_mails()
	if selected_mail_id != "":
		for m in mails:
			if str(m["id"]) == selected_mail_id:
				_page_title_lbl.text = "✉ " + str(m["sender"])
				var card := _make_card(Color(0.09, 0.14, 0.24), Color(0.35, 0.72, 1.0))
				var v := VBoxContainer.new()
				v.add_theme_constant_override("separation", 10)
				card.add_child(v)
				v.add_child(_make_lbl(str(m["subject"]), 17, Color(1.0, 0.90, 0.38)))
				v.add_child(_make_lbl(str(m["body"]), 16, Color(0.92, 0.96, 1.0)))
				_content_box.add_child(card)
				if bool(m["can_accept"]):
					var cid_a := str(m["cid"])
					var acc := Button.new()
					acc.custom_minimum_size = Vector2(0, 48)
					acc.text = "✓ Accetta Incarico"
					acc.add_theme_font_size_override("font_size", 17)
					_apply_button_styles(acc, Color(0.15, 0.45, 0.26), Color(0.22, 0.65, 0.36))
					acc.pressed.connect(func():
						ContractManager.accept_marketplace_contract(cid_a)
						selected_mail_id = ""
						refresh_all()
					)
					_content_box.add_child(acc)
					_list_buttons.append(acc)
				elif bool(m["can_deliver"]):
					var cid_d := str(m["cid"])
					var del := Button.new()
					del.custom_minimum_size = Vector2(0, 48)
					del.text = "★ Consegna & Incassa"
					del.add_theme_font_size_override("font_size", 17)
					_apply_button_styles(del, Color(0.55, 0.40, 0.12), Color(0.75, 0.56, 0.18))
					del.pressed.connect(func():
						if cid_d in ["pizzeria_da_mario", "caffe_san_carlo", "elettronica_to"]:
							ContractManager.complete_story_contract(cid_d)
						else:
							ContractManager.complete_marketplace_contract(cid_d)
						selected_mail_id = ""
						refresh_all()
					)
					_content_box.add_child(del)
					_list_buttons.append(del)
				var b_back := Button.new()
				b_back.custom_minimum_size = Vector2(0, 46)
				b_back.text = "◀ Tutte le Mail"
				b_back.add_theme_font_size_override("font_size", 16)
				_apply_button_styles(b_back, Color(0.14, 0.20, 0.32), Color(0.22, 0.34, 0.52))
				b_back.pressed.connect(func():
					selected_mail_id = ""
					_rebuild_page()
				)
				_content_box.add_child(b_back)
				_list_buttons.append(b_back)
				return
		selected_mail_id = ""

	_page_title_lbl.text = "✉ MAIL (%d)" % mails.size()
	for m in mails:
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 68)
		btn.text = "%s\n%s" % [str(m["sender"]), str(m["subject"])]
		btn.add_theme_font_size_override("font_size", 15)
		_apply_button_styles(btn, Color(0.11, 0.16, 0.26), Color(0.18, 0.30, 0.50))
		var mid_c := str(m["id"])
		btn.pressed.connect(func():
			if is_instance_valid(SoundManager):
				SoundManager.play_ui_click()
			selected_mail_id = mid_c
			_rebuild_page()
		)
		_content_box.add_child(btn)
		_list_buttons.append(btn)

func _build_contacts_page() -> void:
	_page_title_lbl.text = "👥 CONTATTI (%d)" % CONTACTS.size()
	if contact_call_status != "":
		var call_box := _make_card(Color(0.10, 0.24, 0.18), Color(0.35, 0.95, 0.60))
		call_box.add_child(_make_lbl(contact_call_status, 16, Color(0.88, 1.0, 0.92)))
		_content_box.add_child(call_box)

	for ct in CONTACTS:
		var card := _make_card(Color(0.09, 0.14, 0.23), Color(0.28, 0.52, 0.84, 0.65))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 6)
		card.add_child(v)
		v.add_child(_make_lbl(str(ct["name"]), 17, Color(1.0, 0.92, 0.42)))
		v.add_child(_make_lbl(str(ct["role"]), 14, Color(0.74, 0.86, 0.98)))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		v.add_child(row)

		var c_copy := ct
		var call_b := Button.new()
		call_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		call_b.custom_minimum_size = Vector2(0, 42)
		call_b.text = "📞 Chiama"
		call_b.add_theme_font_size_override("font_size", 15)
		_apply_button_styles(call_b, Color(0.14, 0.32, 0.24), Color(0.20, 0.48, 0.36))
		call_b.pressed.connect(func():
			if is_instance_valid(SoundManager):
				SoundManager.play_ui_click()
			contact_call_status = "📞 %s:\n\"%s\"" % [str(c_copy["name"]), str(c_copy["quote"])]
			_rebuild_page()
		)
		row.add_child(call_b)
		_list_buttons.append(call_b)

		var gps_b := Button.new()
		gps_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gps_b.custom_minimum_size = Vector2(0, 42)
		gps_b.text = "⚑ GPS"
		gps_b.add_theme_font_size_override("font_size", 15)
		_apply_button_styles(gps_b, Color(0.14, 0.28, 0.46), Color(0.20, 0.42, 0.70))
		gps_b.pressed.connect(func():
			if is_instance_valid(GameManager):
				GameManager.set_waypoint(str(c_copy["id"]), str(c_copy["name"]), c_copy["pos"])
			if is_instance_valid(SoundManager):
				SoundManager.play_ui_success()
		)
		row.add_child(gps_b)
		_list_buttons.append(gps_b)
		_content_box.add_child(card)

func _build_camera_page() -> void:
	var done_cnt := TechOpsManager.photo_album.size() if is_instance_valid(TechOpsManager) else 0
	var total_cnt := TechOpsManager.PHOTO_LANDMARK_ORDER.size() if is_instance_valid(TechOpsManager) else 9
	_page_title_lbl.text = "📷 FOTOCAMERA · %d/%d" % [done_cnt, total_cnt]

	# 1. Mirino Live reale (obiettivo Camera3D del telefono) + overlay flash
	var vf_frame := _make_card(Color(0.02, 0.03, 0.06), Color(0.32, 0.88, 1.0))
	var vf_box := VBoxContainer.new()
	vf_box.add_theme_constant_override("separation", 6)
	vf_frame.add_child(vf_box)

	var preview_wrap := Control.new()
	preview_wrap.custom_minimum_size = Vector2(316, 178)
	vf_box.add_child(preview_wrap)

	_cam_view_rect = TextureRect.new()
	_cam_view_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cam_view_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cam_view_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_cam_view_rect.texture = _cam_tex
	preview_wrap.add_child(_cam_view_rect)

	# Mirino centrale
	var reticle := Label.new()
	reticle.text = "[  +  ]"
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.set_anchors_preset(Control.PRESET_FULL_RECT)
	reticle.add_theme_font_size_override("font_size", 24)
	reticle.add_theme_color_override("font_color", Color(0.35, 0.96, 1.0, 0.78))
	preview_wrap.add_child(reticle)

	_cam_flash_rect = ColorRect.new()
	_cam_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cam_flash_rect.visible = false
	_cam_flash_rect.color = Color(1, 1, 1, 0)
	_cam_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_wrap.add_child(_cam_flash_rect)

	_cam_target_lbl = _make_lbl("🔍 Inquadra un monumento di Torino", 15, Color(1.0, 0.92, 0.35))
	vf_box.add_child(_cam_target_lbl)
	_content_box.add_child(vf_frame)

	# 2. Pulsante Scatta grande (Invio o Click Sx scattano subito!)
	var snap_btn := Button.new()
	snap_btn.custom_minimum_size = Vector2(0, 56)
	snap_btn.text = "📸 SCATTA FOTO (Auto-Missione)"
	snap_btn.add_theme_font_size_override("font_size", 17)
	_apply_button_styles(snap_btn, Color(0.62, 0.20, 0.45), Color(0.84, 0.28, 0.62))
	snap_btn.pressed.connect(func(): photo_snap_requested.emit())
	_content_box.add_child(snap_btn)
	_list_buttons.append(snap_btn)

	if last_photo_feedback != "":
		var fb_card := _make_card(Color(0.09, 0.22, 0.16), Color(0.35, 0.95, 0.58))
		fb_card.add_child(_make_lbl(last_photo_feedback, 15, Color(0.88, 1.0, 0.90)))
		_content_box.add_child(fb_card)

	if is_instance_valid(TechOpsManager):
		for lid in TechOpsManager.PHOTO_LANDMARK_ORDER:
			var ldef: Dictionary = TechOpsManager.PHOTO_LANDMARKS[lid]
			var captured := TechOpsManager.photo_album.has(lid)
			var l_copy := ldef
			var lid_s := str(lid)
			var b := Button.new()
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.custom_minimum_size = Vector2(0, 48)
			var sp_tag := " · +%d SP" % int(ldef.get("sp", 0)) if int(ldef.get("sp", 0)) > 0 else ""
			b.text = "%s %s (+€%.0f%s)" % [("✔" if captured else "⚑"), str(ldef["title"]), float(ldef["eur"]), sp_tag]
			b.add_theme_font_size_override("font_size", 15)
			_apply_button_styles(b, Color(0.11, 0.22, 0.18) if captured else Color(0.10, 0.15, 0.24), Color(0.18, 0.34, 0.48))
			b.pressed.connect(func():
				if is_instance_valid(GameManager):
					GameManager.set_waypoint("photo_" + lid_s, str(l_copy["title"]), l_copy["pos"])
				if is_instance_valid(SoundManager):
					SoundManager.play_ui_success()
			)
			_content_box.add_child(b)
			_list_buttons.append(b)

func _build_takeaway_farm_page() -> void:
	_page_title_lbl.text = "🍕 PIZZERIA & CAMPO GRANO"
	if not is_instance_valid(TechOpsManager):
		return

	var alerts := TechOpsManager.get_operational_alerts()
	if alerts.size() > 0:
		var al_card := _make_card(Color(0.24, 0.08, 0.08), Color(1.0, 0.36, 0.28))
		var av := VBoxContainer.new()
		av.add_theme_constant_override("separation", 4)
		al_card.add_child(av)
		av.add_child(_make_lbl("⚠ ALLERTE OPERATIVE (%d)" % alerts.size(), 16, Color(1.0, 0.65, 0.45)))
		for al in alerts:
			av.add_child(_make_lbl("• %s: %s" % [str(al.get("title", "")), str(al.get("detail", ""))], 13, Color(1.0, 0.90, 0.88)))
		_content_box.add_child(al_card)

	var p_card := _make_card(Color(0.14, 0.11, 0.08), Color(0.96, 0.60, 0.22))
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 5)
	p_card.add_child(pv)
	if not TechOpsManager.takeaway_owned:
		pv.add_child(_make_lbl("🍕 Pizzeria d'Asporto Oltre-Po (In Vendita)", 16, Color(1.0, 0.90, 0.50)))
		pv.add_child(_make_lbl("Prezzo: € 20.000 · Rendita passiva € 24–45/h (scalata Fama 0–200) tra Campus Einaudi e Mole.", 14, Color(0.90, 0.92, 0.96)))
		_content_box.add_child(p_card)

		var buy_b := Button.new()
		buy_b.custom_minimum_size = Vector2(0, 48)
		buy_b.text = "💰 Acquista Pizzeria (€ 20.000)"
		buy_b.add_theme_font_size_override("font_size", 16)
		_apply_button_styles(buy_b, Color(0.56, 0.30, 0.10), Color(0.78, 0.42, 0.14))
		buy_b.pressed.connect(func():
			if TechOpsManager.buy_takeaway_pizzeria():
				_rebuild_page()
		)
		_content_box.add_child(buy_b)
		_list_buttons.append(buy_b)
	else:
		var fbd := TechOpsManager.get_takeaway_fame_breakdown()
		var chef_lbl := "Nessun pizzaiolo"
		if TechOpsManager.takeaway_pizzaiolo_id == "mario":
			chef_lbl = "Mario Esposito (€45/h)"
		elif TechOpsManager.takeaway_pizzaiolo_id == "lorenzo":
			chef_lbl = "Lorenzo (€24/h)"
		if TechOpsManager.is_pizzaiolo_on_strike():
			chef_lbl += " ✊ SCIOPERO!"
		pv.add_child(_make_lbl("🍕 Pizzeria d'Asporto · Fama %d/200 (x%.2f)" % [int(fbd["total"]), float(fbd["mult"])], 16, Color(1.0, 0.90, 0.45)))
		pv.add_child(_make_lbl("👨‍🍳 Chef: %s · Incasso: € %.2f/h\n🌾 Farina: %.0f / %.0f (80/giorno)\n📦 Cartelli: %d/4 (+%d) · Web +%d · App +%d · Spot +%d\n💰 Incassato: € %.0f · Serviti: %d · Persi: %d" % [
			chef_lbl,
			TechOpsManager.get_takeaway_effective_hourly_income(),
			TechOpsManager.takeaway_grain,
			TechOpsManager.TAKEAWAY_GRAIN_MAX,
			int(fbd["poster_count"]),
			int(fbd["posters"]),
			int(fbd["website"]),
			int(fbd["app"]),
			int(fbd["radio"]),
			TechOpsManager.total_takeaway_earned,
			TechOpsManager.takeaway_customers_served,
			TechOpsManager.takeaway_customers_unsatisfied
		], 13, Color(0.92, 0.95, 1.0)))
		_content_box.add_child(p_card)

	var gps_pizz := Button.new()
	gps_pizz.custom_minimum_size = Vector2(0, 44)
	gps_pizz.text = "⚑ GPS → Pizzeria d'Asporto Oltre-Po"
	gps_pizz.add_theme_font_size_override("font_size", 15)
	_apply_button_styles(gps_pizz, Color(0.42, 0.24, 0.12), Color(0.62, 0.36, 0.18))
	gps_pizz.pressed.connect(func():
		if is_instance_valid(GameManager):
			GameManager.set_waypoint("pizzeria_asporto", "Pizzeria d'Asporto Oltre-Po", Vector3(58.0, 0.0, 124.0))
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_success()
	)
	_content_box.add_child(gps_pizz)
	_list_buttons.append(gps_pizz)

	var staff_jump := Button.new()
	staff_jump.custom_minimum_size = Vector2(0, 44)
	staff_jump.text = "🧑‍🍳 Apri App Staff Esterno (Pizzaiolo / Rider)"
	staff_jump.add_theme_font_size_override("font_size", 15)
	_apply_button_styles(staff_jump, Color(0.28, 0.20, 0.14), Color(0.46, 0.32, 0.20))
	staff_jump.pressed.connect(func(): open_page("external_staff"))
	_content_box.add_child(staff_jump)
	_list_buttons.append(staff_jump)

	# Campo Grano OGR & Strumenti in mano
	var f_card := _make_card(Color(0.08, 0.16, 0.11), Color(0.55, 0.88, 0.32))
	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 4)
	f_card.add_child(fv)
	fv.add_child(_make_lbl("🌾 Campo Grano OGR (dietro Mercato)", 16, Color(0.84, 1.0, 0.56)))
	fv.add_child(_make_lbl("Maturo: %.0f/100 (100/24h) · In mano: %d/%d\nSilo Campo: %.0f · Trebbiatrice: %s · Rotta Drone: %s" % [
		TechOpsManager.wheat_ready,
		TechOpsManager.carried_grain,
		TechOpsManager.CARRIED_GRAIN_MAX,
		TechOpsManager.field_silo_grain,
		("✔" if TechOpsManager.wheat_harvester_built else "Da sviluppare"),
		("✔" if TechOpsManager.drone_wheat_route_built else "Prendi Drone [3] al campo!")
	], 13, Color(0.90, 0.96, 0.90)))
	_content_box.add_child(f_card)

	var gps_field := Button.new()
	gps_field.custom_minimum_size = Vector2(0, 44)
	gps_field.text = "⚑ GPS → Campo Grano (Dietro Mercato OGR)"
	gps_field.add_theme_font_size_override("font_size", 15)
	_apply_button_styles(gps_field, Color(0.14, 0.34, 0.18), Color(0.22, 0.52, 0.28))
	gps_field.pressed.connect(func():
		if is_instance_valid(GameManager):
			GameManager.set_waypoint("campo_grano", "Campo Grano OGR", Vector3(82.0, 0.0, -23.0))
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_success()
	)
	_content_box.add_child(gps_field)
	_list_buttons.append(gps_field)

	if TechOpsManager.has_scythe:
		var sc_b := Button.new()
		sc_b.custom_minimum_size = Vector2(0, 42)
		sc_b.text = "🌾 Falce [2]: " + ("IN MANO ✔ (Riponi)" if TechOpsManager.is_scythe_equipped() else "Riposta (Impugna)")
		sc_b.add_theme_font_size_override("font_size", 14)
		_apply_button_styles(sc_b, Color(0.18, 0.30, 0.16), Color(0.28, 0.48, 0.24))
		sc_b.pressed.connect(func(): TechOpsManager.toggle_scythe_equipped())
		_content_box.add_child(sc_b)
		_list_buttons.append(sc_b)

	if TechOpsManager.can_hold_drone():
		var dr_b := Button.new()
		dr_b.custom_minimum_size = Vector2(0, 42)
		dr_b.text = "🚁 Drone TO-MK1 [3]: " + ("IN MANO ✔ (Riponi)" if TechOpsManager.is_drone_held() else "Nello zaino (Impugna)")
		dr_b.add_theme_font_size_override("font_size", 14)
		_apply_button_styles(dr_b, Color(0.14, 0.28, 0.42), Color(0.22, 0.44, 0.68))
		dr_b.pressed.connect(func(): TechOpsManager.toggle_drone_held())
		_content_box.add_child(dr_b)
		_list_buttons.append(dr_b)

	# Progetti a Tempo (3-6h) & Ricambi raccolti da NPC
	var jobs_card := _make_card(Color(0.08, 0.13, 0.22), Color(0.32, 0.78, 1.0))
	var jv := VBoxContainer.new()
	jv.add_theme_constant_override("separation", 4)
	jobs_card.add_child(jv)
	jv.add_child(_make_lbl("⏱ PROGETTI A TEMPO (3–6h) & RICAMBI (%d/%d)" % [TechOpsManager.collected_parts.size(), TechOpsManager.FIELD_PARTS.size()], 15, Color(0.65, 0.92, 1.0)))
	for pid_k in TechOpsManager.FIELD_PARTS.keys():
		var pinfo: Dictionary = TechOpsManager.FIELD_PARTS[pid_k]
		var got := TechOpsManager.has_part(str(pid_k))
		var p_from := str(pinfo.get("source", pinfo.get("npc", "Torino")))
		jv.add_child(_make_lbl("%s %s (%s)" % [("✔" if got else "☐"), str(pinfo.get("name", pid_k)), p_from], 12, Color(0.55, 0.96, 0.72) if got else Color(0.84, 0.88, 0.96)))
	_content_box.add_child(jobs_card)

	for job in TechOpsManager.get_timed_jobs_list():
		var jid := str(job["id"])
		var jb := Button.new()
		jb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		jb.custom_minimum_size = Vector2(0, 44)
		jb.add_theme_font_size_override("font_size", 13)
		if bool(job["done"]):
			jb.text = "✔ %s (Completato)" % str(job["title"])
			_apply_button_styles(jb, Color(0.10, 0.24, 0.18), Color(0.16, 0.36, 0.26))
		elif bool(job["active"]):
			var rem_m := int(job["remaining_mins"])
			jb.text = "⏳ %s (%dh %02dm · %d%%)" % [str(job["title"]), rem_m / 60, rem_m % 60, int(roundf(float(job["progress"]) * 100.0))]
			_apply_button_styles(jb, Color(0.18, 0.26, 0.42), Color(0.26, 0.38, 0.60))
		else:
			var tot_h := float(job["total_mins"]) / 60.0
			jb.text = "▶ Avvia %s (%.1fh)" % [str(job["title"]), tot_h]
			_apply_button_styles(jb, Color(0.12, 0.20, 0.34), Color(0.20, 0.34, 0.56))
		jb.pressed.connect(func():
			if TechOpsManager.start_timed_project(jid):
				_rebuild_page()
		)
		_content_box.add_child(jb)
		_list_buttons.append(jb)

func _build_external_staff_page() -> void:
	_page_title_lbl.text = "🧑‍🍳 STAFF ESTERNO (OPERATIVO)"
	if not is_instance_valid(TechOpsManager):
		return

	var info_card := _make_card(Color(0.10, 0.14, 0.22), Color(0.88, 0.62, 0.28))
	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 4)
	info_card.add_child(iv)
	iv.add_child(_make_lbl("Gestione Personale Esterno (Separato dal Team Tech)", 15, Color(1.0, 0.90, 0.55)))
	iv.add_child(_make_lbl("Se gli stipendi restano non pagati per >2 giorni il dipendente entra in sciopero e la Fama cala!", 13, Color(0.86, 0.92, 0.98)))
	_content_box.add_child(info_card)

	var alerts := TechOpsManager.get_operational_alerts()
	if alerts.size() > 0:
		var al_card := _make_card(Color(0.24, 0.08, 0.08), Color(1.0, 0.35, 0.30))
		var av := VBoxContainer.new()
		av.add_theme_constant_override("separation", 3)
		al_card.add_child(av)
		for al in alerts:
			av.add_child(_make_lbl("⚠ %s: %s" % [str(al.get("title", "")), str(al.get("detail", ""))], 12, Color(1.0, 0.88, 0.85)))
		_content_box.add_child(al_card)

	var rows := TechOpsManager.get_external_staff_rows()
	var total_unpaid := 0
	for r in rows:
		if bool(r.get("hired", false)):
			total_unpaid += int(r.get("unpaid_days", 0))
	if total_unpaid > 0:
		var pay_all := Button.new()
		pay_all.custom_minimum_size = Vector2(0, 48)
		pay_all.text = "💶 SALDA TUTTI GLI ARRETRATI"
		pay_all.add_theme_font_size_override("font_size", 16)
		_apply_button_styles(pay_all, Color(0.68, 0.16, 0.16), Color(0.88, 0.24, 0.24))
		pay_all.pressed.connect(func():
			TechOpsManager.pay_all_external_arrears()
			_rebuild_page()
		)
		_content_box.add_child(pay_all)
		_list_buttons.append(pay_all)

	for row in rows:
		var sid := str(row["id"])
		var hired := bool(row["hired"])
		var strike := bool(row["on_strike"])
		var unpaid := int(row["unpaid_days"])
		var wage := float(row["wage"])

		var card_bg := Color(0.24, 0.09, 0.09) if strike else (Color(0.09, 0.20, 0.15) if hired else Color(0.10, 0.14, 0.22))
		var card_br := Color(1.0, 0.30, 0.26) if strike else (Color(0.34, 0.92, 0.56) if hired else Color(0.45, 0.62, 0.85, 0.55))
		var c := _make_card(card_bg, card_br)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 5)
		c.add_child(v)

		var status_tag := "NON ASSUNTO"
		if strike:
			status_tag = "✊ IN SCIOPERO! (%d gg scoperti)" % unpaid
		elif hired and unpaid > 0:
			status_tag = "⚠ ARRETRATO %d gg (sciopero a 3gg)" % unpaid
		elif hired:
			status_tag = "✔ OPERATIVO"

		v.add_child(_make_lbl("%s · € %0.0f/giorno" % [str(row["name"]), wage], 16, Color(1.0, 0.92, 0.55)))
		v.add_child(_make_lbl("%s\nStato: %s" % [str(row["role"]), status_tag], 13, Color(0.86, 0.94, 1.0)))

		var btn_row := HBoxContainer.new()
		btn_row.add_theme_constant_override("separation", 8)
		v.add_child(btn_row)

		if not hired:
			var hb := Button.new()
			hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hb.custom_minimum_size = Vector2(0, 42)
			hb.text = "✓ Assumi (€ %0.0f/g)" % wage
			hb.add_theme_font_size_override("font_size", 14)
			_apply_button_styles(hb, Color(0.14, 0.42, 0.24), Color(0.22, 0.62, 0.36))
			hb.pressed.connect(func():
				TechOpsManager.hire_external_staff(sid)
				_rebuild_page()
			)
			btn_row.add_child(hb)
			_list_buttons.append(hb)
		else:
			if unpaid > 0:
				var pb := Button.new()
				pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				pb.custom_minimum_size = Vector2(0, 42)
				pb.text = "💶 Salda (€ %0.0f)" % (wage * float(unpaid))
				pb.add_theme_font_size_override("font_size", 14)
				_apply_button_styles(pb, Color(0.62, 0.26, 0.12), Color(0.86, 0.38, 0.18))
				pb.pressed.connect(func():
					TechOpsManager.pay_external_staff_arrear(sid)
					_rebuild_page()
				)
				btn_row.add_child(pb)
				_list_buttons.append(pb)

			var fb := Button.new()
			fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			fb.custom_minimum_size = Vector2(0, 42)
			fb.text = "✕ Licenzia"
			fb.add_theme_font_size_override("font_size", 14)
			_apply_button_styles(fb, Color(0.32, 0.16, 0.18), Color(0.52, 0.24, 0.28))
			fb.pressed.connect(func():
				TechOpsManager.fire_external_staff(sid)
				_rebuild_page()
			)
			btn_row.add_child(fb)
			_list_buttons.append(fb)

		_content_box.add_child(c)

func _build_campus_page() -> void:
	_page_title_lbl.text = "🎓 CAMPUS EINAUDI (5 AULE)"
	if not is_instance_valid(TechOpsManager):
		return
	var aid := TechOpsManager.active_campus_aula
	var ainfo: Dictionary = TechOpsManager.CAMPUS_AULE.get(aid, {})
	var lpos: Vector3 = ainfo.get("lectern_pos", Vector3(62.8, 0.0, 87.8))

	var status_txt := "🔬 Prossima Lezione in %s" % String(ainfo.get("short", "Aula %d" % aid))
	if TechOpsManager.campus_invigilation_active:
		status_txt = "📝 ESAME IN CORSO (%s · %ds)\nFermati vicino ai banchi di chi copia e premi [E]!" % [String(ainfo.get("short", "Aula")), int(ceilf(TechOpsManager.campus_invigilation_time_left))]
	elif TechOpsManager.is_exam_ready_today():
		status_txt = "📝 APPELLO PRONTO IN %s!\nVai in cattedra, avvia l'esame e controlla gli studenti!" % String(ainfo.get("short", "Aula"))
	elif TechOpsManager.scheduled_exam_day > 0:
		var cur_d := CalendarSystem.current_day if is_instance_valid(CalendarSystem) else 1
		var wait_d := maxi(1, TechOpsManager.scheduled_exam_day - cur_d)
		status_txt = "⏳ Esame tra %d giorni in %s" % [wait_d, String(ainfo.get("short", "Aula"))]

	var c := _make_card(Color(0.08, 0.16, 0.26), Color(0.28, 0.90, 1.0))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	c.add_child(v)
	v.add_child(_make_lbl("🧪 Punti Scienza: %d SP   |   🤝 Reti Uni: %d" % [TechOpsManager.science_points, TechOpsManager.uni_connections], 17, Color(1.0, 0.92, 0.42)))
	v.add_child(_make_lbl(status_txt, 16, Color(0.84, 0.96, 1.0)))
	v.add_child(_make_lbl("Rendita Spin-Off: +€%.0f/g & +%d SP/g" % [TechOpsManager.get_campus_daily_revenue(), TechOpsManager.get_campus_daily_sp()], 14, Color(0.55, 0.96, 0.72)))
	_content_box.add_child(c)

	var gps_aula := Button.new()
	gps_aula.custom_minimum_size = Vector2(0, 52)
	gps_aula.text = "⚑ GPS → %s (Campus)" % String(ainfo.get("short", "Aula %d" % aid))
	gps_aula.add_theme_font_size_override("font_size", 17)
	_apply_button_styles(gps_aula, Color(0.14, 0.38, 0.56), Color(0.22, 0.56, 0.82))
	gps_aula.pressed.connect(func():
		if is_instance_valid(GameManager):
			GameManager.set_waypoint("campus_aula_%d" % aid, String(ainfo.get("name", "Campus Einaudi")), lpos)
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_success()
	)
	_content_box.add_child(gps_aula)
	_list_buttons.append(gps_aula)

	var gps_uni := Button.new()
	gps_uni.custom_minimum_size = Vector2(0, 48)
	gps_uni.text = "🤝 GPS → Sportello Networking Campus"
	gps_uni.add_theme_font_size_override("font_size", 16)
	_apply_button_styles(gps_uni, Color(0.14, 0.28, 0.42), Color(0.20, 0.44, 0.68))
	gps_uni.pressed.connect(func():
		if is_instance_valid(GameManager):
			GameManager.set_waypoint("campus_networking", "Sportello Networking Campus Einaudi", Vector3(76.2, 0.0, 100.0))
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_success()
	)
	_content_box.add_child(gps_uni)
	_list_buttons.append(gps_uni)

	var req_card := _make_card(Color(0.10, 0.14, 0.22), Color(0.45, 0.65, 0.90, 0.65))
	req_card.add_child(_make_lbl("Progressione Azienda:\n• Tier 3 OGR: 25 🧪 SP + 1 Rete Uni\n• Tier 4 Holding: 60 🧪 SP + 3 Reti Uni", 15, Color(0.88, 0.94, 1.0)))
	_content_box.add_child(req_card)

func _build_poste_page() -> void:
	_page_title_lbl.text = "📮 POSTE TORINO NORD"
	if not is_instance_valid(TechOpsManager):
		return
	var card := _make_card(Color(0.12, 0.16, 0.28), Color(1.0, 0.85, 0.25))
	var txt := "🔒 Sblocca prima il TO-Drone MK1 (7/7) al Lab Droni di Borgo Po."
	if TechOpsManager.can_unlock_poste_career():
		txt = "🚐 Furgone EV: %d/6 fasi\n⚙ Progetti IT: %d/4   |   📦 Giri Pacchi: %d\n🚚 Rotte: %d (+€%.0f/g)" % [
			TechOpsManager.poste_van_step,
			TechOpsManager.poste_projects.size(),
			TechOpsManager.completed_poste_parcels,
			TechOpsManager.completed_poste_routes,
			TechOpsManager.get_poste_daily_revenue()
		]
	card.add_child(_make_lbl(txt, 15, Color(0.95, 0.96, 1.0)))
	_content_box.add_child(card)

	var gps_btn := Button.new()
	gps_btn.custom_minimum_size = Vector2(0, 48)
	gps_btn.text = "⚑ GPS → Ufficio Postale Nord"
	gps_btn.add_theme_font_size_override("font_size", 15)
	_apply_button_styles(gps_btn, Color(0.16, 0.30, 0.48), Color(0.24, 0.46, 0.72))
	gps_btn.pressed.connect(func():
		if is_instance_valid(GameManager):
			GameManager.set_waypoint("poste_nord", "Ufficio Postale Torino Nord", Vector3(64.8, 0.0, 10.5))
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_success()
	)
	_content_box.add_child(gps_btn)
	_list_buttons.append(gps_btn)

	if TechOpsManager.can_unlock_poste_career() and TechOpsManager.active_poste_express.is_empty():
		var exp_btn := Button.new()
		exp_btn.custom_minimum_size = Vector2(0, 48)
		exp_btn.text = "⚡ Corsa Espresso (+€185)"
		exp_btn.add_theme_font_size_override("font_size", 15)
		_apply_button_styles(exp_btn, Color(0.54, 0.38, 0.10), Color(0.78, 0.54, 0.16))
		exp_btn.pressed.connect(func():
			TechOpsManager.start_poste_express()
			refresh_all()
		)
		_content_box.add_child(exp_btn)
		_list_buttons.append(exp_btn)
	elif not TechOpsManager.active_poste_express.is_empty():
		var ec := _make_card(Color(0.18, 0.16, 0.08), Color(1.0, 0.86, 0.28))
		ec.add_child(_make_lbl("⚡ ESPRESSO IN CORSO: %s (%ds)" % [str(TechOpsManager.active_poste_express.get("title", "")), int(ceilf(float(TechOpsManager.active_poste_express.get("time_left", 0.0))))], 15, Color(1.0, 0.90, 0.36)))
		_content_box.add_child(ec)

	if TechOpsManager.can_unlock_poste_career():
		if not TechOpsManager.active_poste_parcel.is_empty():
			var ap: Dictionary = TechOpsManager.active_poste_parcel
			var stops: Array = ap.get("stops", [])
			var sidx: int = int(ap.get("stop_idx", 0))
			var cur_stop: Dictionary = stops[sidx] if sidx < stops.size() else {}
			var pc := _make_card(Color(0.10, 0.20, 0.14), Color(0.38, 0.94, 0.60))
			pc.add_child(_make_lbl("📦 GIRO PACCHI ATTIVO: %s\nTappa %d/%d: %s (+€%.0f)" % [
				str(ap.get("title", "")), sidx + 1, maxi(1, stops.size()), str(cur_stop.get("name", "")), float(ap.get("eur", 0.0))
			], 14, Color(0.78, 1.0, 0.84)))
			_content_box.add_child(pc)
		else:
			for pm in TechOpsManager.POSTE_PARCEL_MISSIONS:
				var pmid := str(pm["id"])
				var pb := Button.new()
				pb.alignment = HORIZONTAL_ALIGNMENT_LEFT
				pb.custom_minimum_size = Vector2(0, 52)
				pb.text = "📦 %s\n+€%.0f · +%d RC · +€35/g flotta" % [str(pm["title"]), float(pm["eur"]), int(pm["rc"])]
				pb.add_theme_font_size_override("font_size", 13)
				_apply_button_styles(pb, Color(0.14, 0.32, 0.24), Color(0.22, 0.48, 0.36))
				pb.pressed.connect(func():
					TechOpsManager.start_poste_parcel_mission(pmid)
					refresh_all()
				)
				_content_box.add_child(pb)
				_list_buttons.append(pb)

func _build_sprint_page() -> void:
	_page_title_lbl.text = "🚲 BIKE SPRINT & STARTUP"
	if not is_instance_valid(TechOpsManager):
		return
	var info := _make_card(Color(0.10, 0.17, 0.25), Color(0.28, 0.88, 1.0))
	var itxt := ""
	if TechOpsManager.bike_sprint_active:
		itxt = "🏁 SPRINT ATTIVO · Varco %d/%d · %.1fs" % [TechOpsManager.bike_sprint_gate_idx + 1, TechOpsManager.BIKE_SPRINT_GATES.size(), TechOpsManager.bike_sprint_elapsed_sec]
	else:
		var rec := ("%.1fs" % TechOpsManager.bike_sprint_best_sec) if TechOpsManager.bike_sprint_best_sec > 0.0 else "--"
		itxt = "5 portali olografici ai Murazzi!\nPremio <%.0fs: €220 + 5 RC | Record: %s" % [TechOpsManager.BIKE_SPRINT_PAR_SEC, rec]
	info.add_child(_make_lbl(itxt, 16, Color(0.90, 0.96, 1.0)))
	_content_box.add_child(info)

	var sbtn := Button.new()
	sbtn.custom_minimum_size = Vector2(0, 52)
	sbtn.add_theme_font_size_override("font_size", 17)
	if TechOpsManager.bike_sprint_active:
		sbtn.text = "✕ Annulla Bike Sprint"
		_apply_button_styles(sbtn, Color(0.46, 0.18, 0.18), Color(0.68, 0.25, 0.25))
		sbtn.pressed.connect(func():
			TechOpsManager.cancel_bike_sprint()
			refresh_all()
		)
	else:
		sbtn.text = "🏁 Avvia Bike Sprint Adesso"
		_apply_button_styles(sbtn, Color(0.16, 0.42, 0.56), Color(0.22, 0.60, 0.80))
		sbtn.pressed.connect(func():
			TechOpsManager.start_bike_sprint()
			refresh_all()
		)
	_content_box.add_child(sbtn)
	_list_buttons.append(sbtn)

	_append_startup_summary_card()

func _build_stats_page() -> void:
	_page_title_lbl.text = "📊 STATO STARTUP"
	_append_startup_summary_card()

func _append_startup_summary_card() -> void:
	if not is_instance_valid(TechOpsManager):
		return
	var c := _make_card(Color(0.09, 0.14, 0.24), Color(0.45, 0.68, 1.0))
	var bal := EconomyManager.balance if is_instance_valid(EconomyManager) else 0.0
	var stxt := "💰 € %0.0f  |  🔬 %d RC  |  🧪 %d SP\n★ %s\n📦 Magazzino: %d  |  ⚙ Nastro: %s\n🚁 Drone: %s  |  🎓 Lezioni: %d  |  📷 %d/%d" % [
		bal,
		TechOpsManager.research_credits,
		TechOpsManager.science_points,
		FameManager.get_hud_label() if is_instance_valid(FameManager) else "Startup",
		TechOpsManager.get_stored_total(),
		("ON" if TechOpsManager.conveyor_installed else "OFF"),
		("OK" if TechOpsManager.drone_built else "%d/7" % TechOpsManager.drone_assembly_step),
		TechOpsManager.campus_lectures_completed,
		TechOpsManager.photo_album.size(),
		TechOpsManager.PHOTO_LANDMARK_ORDER.size()
	]
	c.add_child(_make_lbl(stxt, 15, Color(0.90, 0.95, 1.0)))
	_content_box.add_child(c)
