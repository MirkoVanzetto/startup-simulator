class_name PhoneUI
extends Control
## PhoneUI - Interfaccia Smartphone GTA-Style 360x640 renderizzata nello schermo 3D del telefono
## Include Orologio dal vivo, Mail (lettura, accettazione e consegna), Contatti (chiamate & GPS),
## TorinoGram (caccia monumenti fotografica), Gestione Poste EV, Bike Sprint e Riepilogo Azienda.

signal close_requested
signal photo_snap_requested

const PHONE_W := 360.0
const PHONE_H := 640.0

var current_page: String = "home"
var home_cursor: int = 0
var list_cursor: int = 0
var selected_mail_id: String = ""
var contact_call_status: String = ""

var _clock_lbl: Label = null
var _status_right_lbl: Label = null
var _page_title_lbl: Label = null
var _content_box: VBoxContainer = null
var _scroll: ScrollContainer = null
var _home_buttons: Array[Button] = []
var _list_buttons: Array[Button] = []
var _refresh_accum: float = 0.0

const CONTACTS: Array[Dictionary] = [
	{
		"id": "davide_et",
		"name": "Davide (Elettronica TO)",
		"role": "Fornitore Hardware · Via del Borgo",
		"pos": Vector3(8.0, 0.0, 4.0),
		"quote": "Passa in negozio per router, server tower e workstation! Partner fisso -20% dopo il contratto."
	},
	{
		"id": "marco_bellini",
		"name": "Marco Bellini (Officina)",
		"role": "Officina Bellini · Viale Est",
		"pos": Vector3(82.0, 0.0, 27.5),
		"quote": "L'impianto di rete dell'officina è il ponte verso gli appalti industriali delle OGR."
	},
	{
		"id": "andrea_viale",
		"name": "Ing. Andrea Viale (OGR)",
		"role": "Direttore OGR Tech Hub Torino",
		"pos": Vector3(106.0, 0.0, 2.5),
		"quote": "Controlla il tuo PC per bandi Tier I-IV e avvia l'espansione robotica in Miniera!"
	},
	{
		"id": "dario_ferrero",
		"name": "Ing. Dario Ferrero",
		"role": "Capo Cava · Miniera Alpina Val di Susa",
		"pos": Vector3(-51.5, 0.0, -12.8),
		"quote": "Piccone alla mano sui filoni e Nastro Trasportatore con Silo verso la Raffineria!"
	},
	{
		"id": "chiara_conti",
		"name": "Dr.ssa Chiara Conti",
		"role": "Lab Droni Torino · Borgo Po",
		"pos": Vector3(24.0, 0.0, 48.0),
		"quote": "Assembla il TO-Drone MK1 in 7 fasi: una volta in volo sbloccherai anche l'appalto Poste Nord!"
	},
	{
		"id": "poste_director",
		"name": "Direttore Poste Nord",
		"role": "Ufficio Postale Torino Nord",
		"pos": Vector3(64.8, 0.0, 9.8),
		"quote": "Dopo il Drone ti aspetta il nostro Furgone Elettrico TO-Posta EV (6 fasi), i progetti RFID e le rotte!"
	},
	{
		"id": "mario_pizza",
		"name": "Mario (Pizzeria da Mario)",
		"role": "Piazzetta San Carlo",
		"pos": Vector3(9.5, 0.0, 12.2),
		"quote": "Pizza calda, caffè espresso e panini per ricaricare energia dopo i lavori al PC!"
	},
	{
		"id": "bruno_forno",
		"name": "Bruno (Forno & Alimentari)",
		"role": "Piazzetta San Carlo Ovest",
		"pos": Vector3(-9.5, 0.0, 12.2),
		"quote": "Focacce fresche e provviste aperte dalle 06:30 alle 21:30!"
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
		EventBus.contract_updated.connect(func(_id, _st): refresh_all())
		EventBus.contract_completed.connect(func(_id, _r, _rep): refresh_all())

func _process(delta: float) -> void:
	_refresh_accum += delta
	if _refresh_accum >= 0.45:
		_refresh_accum = 0.0
		_update_status_bar()
		if current_page in ["sprint", "poste"]:
			_rebuild_page()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.08, 0.14, 1.0)
	add_child(bg)

	var grad_top := ColorRect.new()
	grad_top.anchor_right = 1.0
	grad_top.offset_bottom = 175.0
	grad_top.color = Color(0.10, 0.16, 0.30, 0.65)
	grad_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(grad_top)

	var root_v := VBoxContainer.new()
	root_v.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_v.add_theme_constant_override("separation", 0)
	add_child(root_v)

	# 1. Status bar (Orologio live + € + Batteria/Energia)
	var status_panel := PanelContainer.new()
	var ssb := StyleBoxFlat.new()
	ssb.bg_color = Color(0.04, 0.06, 0.11, 0.96)
	ssb.content_margin_left = 10
	ssb.content_margin_right = 10
	ssb.content_margin_top = 8
	ssb.content_margin_bottom = 8
	status_panel.add_theme_stylebox_override("panel", ssb)
	root_v.add_child(status_panel)

	var status_h := HBoxContainer.new()
	status_panel.add_child(status_h)

	_clock_lbl = Label.new()
	_clock_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_clock_lbl.add_theme_font_size_override("font_size", 15)
	_clock_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.85))
	status_h.add_child(_clock_lbl)

	_status_right_lbl = Label.new()
	_status_right_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_right_lbl.add_theme_font_size_override("font_size", 13)
	_status_right_lbl.add_theme_color_override("font_color", Color(0.45, 0.96, 0.68))
	status_h.add_child(_status_right_lbl)

	# 2. Header bar pagina attiva
	var hdr_panel := PanelContainer.new()
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color(0.09, 0.13, 0.22, 0.95)
	hsb.content_margin_left = 12
	hsb.content_margin_right = 12
	hsb.content_margin_top = 8
	hsb.content_margin_bottom = 8
	hdr_panel.add_theme_stylebox_override("panel", hsb)
	root_v.add_child(hdr_panel)

	_page_title_lbl = Label.new()
	_page_title_lbl.text = "TO-PHONE 19 · TORINO"
	_page_title_lbl.add_theme_font_size_override("font_size", 16)
	_page_title_lbl.add_theme_color_override("font_color", Color(0.48, 0.88, 1.0))
	hdr_panel.add_child(_page_title_lbl)

	# 3. Scrollable Content Area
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
	_content_box.add_theme_constant_override("separation", 8)
	margin.add_child(_content_box)

	# 4. Bottom Navigation Bar
	var nav_panel := PanelContainer.new()
	var nsb := StyleBoxFlat.new()
	nsb.bg_color = Color(0.04, 0.06, 0.11, 0.98)
	nsb.content_margin_left = 8
	nsb.content_margin_right = 8
	nsb.content_margin_top = 7
	nsb.content_margin_bottom = 7
	nav_panel.add_theme_stylebox_override("panel", nsb)
	root_v.add_child(nav_panel)

	var nav_h := HBoxContainer.new()
	nav_h.add_theme_constant_override("separation", 6)
	nav_panel.add_child(nav_h)

	var back_btn := Button.new()
	back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_btn.custom_minimum_size = Vector2(0, 34)
	back_btn.text = "◀ Indietro"
	back_btn.pressed.connect(go_back)
	nav_h.add_child(back_btn)

	var home_btn := Button.new()
	home_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_btn.custom_minimum_size = Vector2(0, 34)
	home_btn.text = "⌂ Home"
	home_btn.pressed.connect(func(): open_page("home"))
	nav_h.add_child(home_btn)

	var close_btn := Button.new()
	close_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_btn.custom_minimum_size = Vector2(0, 34)
	close_btn.text = "✕ Riponi"
	close_btn.pressed.connect(func(): close_requested.emit())
	nav_h.add_child(close_btn)

func _update_status_bar() -> void:
	if _clock_lbl and is_instance_valid(CalendarSystem):
		_clock_lbl.text = "🕒 %02d:%02d · Giorno %d" % [CalendarSystem.current_hour, CalendarSystem.current_minute, CalendarSystem.current_day]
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
		var cols := 2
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

func _highlight_focus() -> void:
	var pool := _home_buttons if current_page == "home" else _list_buttons
	var idx := home_cursor if current_page == "home" else list_cursor
	for i in range(pool.size()):
		var b := pool[i]
		if not is_instance_valid(b):
			continue
		b.modulate = Color(1.22, 1.22, 1.35) if i == idx else Color.WHITE

func _clear_content() -> void:
	_home_buttons.clear()
	_list_buttons.clear()
	if not _content_box:
		return
	for ch in _content_box.get_children():
		ch.queue_free()

func _make_card(bg_col: Color, border_col: Color) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(8)
	pc.add_theme_stylebox_override("panel", sb)
	return pc

func _rebuild_page() -> void:
	if not _content_box:
		return
	_clear_content()
	match current_page:
		"home":
			_build_home_page()
		"mail":
			_build_mail_page()
		"contacts":
			_build_contacts_page()
		"camera":
			_build_camera_page()
		"poste":
			_build_poste_page()
		"sprint":
			_build_sprint_page()
		"stats":
			_build_stats_page()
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
				"body": "Compenso: € %0.2f (+%d★)\n%s\n\nStato: %s" % [
					float(c.get("budget", 0.0)),
					int(c.get("star_reward", 1)),
					str(c.get("objective_text", c.get("category", "Sviluppo digitale"))),
					("Compilato su WebForge/NetShield! Premi Consegna sotto per incassare subito!" if st == "built" else "Apri il PC in Studio o vai dal cliente per completare.")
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
				"body": "Proposta commerciale da %s\nCompenso: € %0.2f (+%d★)\nCategoria: %s" % [
					str(fc.get("client", "")), float(fc.get("budget", 0.0)), int(fc.get("star_reward", 1)), str(fc.get("category", "Web"))
				],
				"can_deliver": false,
				"can_accept": true
			})
	mails.append({
		"id": "sys_poste",
		"cid": "",
		"sender": "Poste Torino Nord Logistics",
		"subject": "Appalto Furgone Elettrico TO-Posta EV",
		"body": "Dopo aver completato il TO-Drone MK1 al Lab Droni di Borgo Po, recati all'Ufficio Postale Torino Nord (Piazza Mercato Nord) per costruire il Furgone Postale EV in 6 fasi e gestire i trasporti della città.",
		"can_deliver": false,
		"can_accept": false
	})
	mails.append({
		"id": "sys_torino",
		"cid": "",
		"sender": "Comune di Torino · Turismo",
		"subject": "Concorso Fotografico TorinoGram & Bike Sprint",
		"body": "Usa l'app Fotocamera TorinoGram per fotografare la Mole Oltre-Po, il Fiume Po, i Toret, l'Ufficio Postale, la Miniera e le OGR: premi in € e Crediti di Ricerca!\nOppure lancia il Bike Sprint dai 5 portali olografici.",
		"can_deliver": false,
		"can_accept": false
	})
	return mails

func _build_home_page() -> void:
	_page_title_lbl.text = "TO-PHONE 19 · TORINO SMART"
	var greet := _make_card(Color(0.11, 0.18, 0.30, 0.92), Color(0.32, 0.72, 1.0, 0.65))
	var gv := VBoxContainer.new()
	greet.add_child(gv)
	var gl1 := Label.new()
	var t_name := "Torino Centro"
	if is_instance_valid(CalendarSystem):
		gl1.text = "📅 Giorno %d · Ore %02d:%02d" % [CalendarSystem.current_day, CalendarSystem.current_hour, CalendarSystem.current_minute]
	gv.add_child(gl1)
	var gl2 := Label.new()
	if is_instance_valid(GameManager):
		gl2.text = "%s · € %0.2f · 🔬 %d RC" % [t_name, EconomyManager.balance if is_instance_valid(EconomyManager) else 0.0, TechOpsManager.research_credits if is_instance_valid(TechOpsManager) else 0]
	gl2.add_theme_font_size_override("font_size", 12)
	gl2.add_theme_color_override("font_color", Color(0.75, 0.88, 1.0))
	gv.add_child(gl2)
	_content_box.add_child(greet)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_content_box.add_child(grid)

	var mail_cnt := _collect_phone_mails().size()
	var photo_cnt := TechOpsManager.photo_album.size() if is_instance_valid(TechOpsManager) else 0
	var apps := [
		{"id": "mail", "label": "✉ MAIL\n(%d messaggi)" % mail_cnt, "col": Color(0.16, 0.42, 0.78)},
		{"id": "contacts", "label": "👥 CONTATTI\n(%d numeri)" % CONTACTS.size(), "col": Color(0.16, 0.56, 0.42)},
		{"id": "camera", "label": "📷 TORINOGRAM\n(%d/7 foto)" % photo_cnt, "col": Color(0.68, 0.28, 0.56)},
		{"id": "poste", "label": "📮 POSTE EV\n(Flotta & Van)", "col": Color(0.72, 0.54, 0.14)},
		{"id": "sprint", "label": "🚲 BIKE SPRINT\n(5 Portali)", "col": Color(0.14, 0.54, 0.68)},
		{"id": "stats", "label": "📊 STARTUP\n(Stock & R&D)", "col": Color(0.32, 0.28, 0.64)}
	]
	for app in apps:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(154, 92)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.text = str(app["label"])
		var absb := StyleBoxFlat.new()
		absb.bg_color = app["col"]
		absb.set_corner_radius_all(12)
		absb.border_color = Color(1, 1, 1, 0.25)
		absb.set_border_width_all(1)
		btn.add_theme_stylebox_override("normal", absb)
		var aid := str(app["id"])
		btn.pressed.connect(func():
			if is_instance_valid(SoundManager):
				SoundManager.play_ui_click()
			open_page(aid)
		)
		grid.add_child(btn)
		_home_buttons.append(btn)

func _build_mail_page() -> void:
	var mails := _collect_phone_mails()
	if selected_mail_id != "":
		for m in mails:
			if str(m["id"]) == selected_mail_id:
				_page_title_lbl.text = "✉ " + str(m["sender"])
				var card := _make_card(Color(0.10, 0.15, 0.24), Color(0.35, 0.72, 1.0))
				var v := VBoxContainer.new()
				v.add_theme_constant_override("separation", 8)
				card.add_child(v)
				var s_lbl := Label.new()
				s_lbl.text = str(m["subject"])
				s_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				s_lbl.add_theme_font_size_override("font_size", 14)
				s_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.42))
				v.add_child(s_lbl)
				var b_lbl := Label.new()
				b_lbl.text = str(m["body"])
				b_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				b_lbl.add_theme_font_size_override("font_size", 13)
				v.add_child(b_lbl)
				_content_box.add_child(card)
				if bool(m["can_accept"]):
					var cid_a := str(m["cid"])
					var acc := Button.new()
					acc.custom_minimum_size = Vector2(0, 40)
					acc.text = "✓ Accetta Contratto dal Telefono"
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
					del.custom_minimum_size = Vector2(0, 40)
					del.text = "★ Consegna & Incassa (€)"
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
				b_back.custom_minimum_size = Vector2(0, 36)
				b_back.text = "◀ Tutte le Mail"
				b_back.pressed.connect(func():
					selected_mail_id = ""
					_rebuild_page()
				)
				_content_box.add_child(b_back)
				_list_buttons.append(b_back)
				return
		selected_mail_id = ""

	_page_title_lbl.text = "✉ POSTA IN ARRIVO (%d)" % mails.size()
	for m in mails:
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 56)
		btn.text = "%s\n%s" % [str(m["sender"]), str(m["subject"])]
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
	_page_title_lbl.text = "👥 RUBRICA TORINO (%d)" % CONTACTS.size()
	if contact_call_status != "":
		var call_box := _make_card(Color(0.10, 0.24, 0.18), Color(0.35, 0.95, 0.60))
		var clbl := Label.new()
		clbl.text = contact_call_status
		clbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		clbl.add_theme_font_size_override("font_size", 12)
		call_box.add_child(clbl)
		_content_box.add_child(call_box)

	for ct in CONTACTS:
		var card := _make_card(Color(0.11, 0.16, 0.25), Color(0.28, 0.55, 0.85, 0.55))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		card.add_child(v)
		var nl := Label.new()
		nl.text = str(ct["name"])
		nl.add_theme_font_size_override("font_size", 13)
		nl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45))
		v.add_child(nl)
		var rl := Label.new()
		rl.text = str(ct["role"])
		rl.add_theme_font_size_override("font_size", 11)
		rl.add_theme_color_override("font_color", Color(0.72, 0.82, 0.95))
		v.add_child(rl)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		v.add_child(row)
		var call_b := Button.new()
		call_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		call_b.text = "📞 Chiama"
		var c_copy := ct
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
		gps_b.text = "⚑ GPS"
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
	var total_cnt := TechOpsManager.PHOTO_LANDMARK_ORDER.size() if is_instance_valid(TechOpsManager) else 7
	_page_title_lbl.text = "📷 TORINOGRAM (%d/%d MONUMENTI)" % [done_cnt, total_cnt]

	var snap_btn := Button.new()
	snap_btn.custom_minimum_size = Vector2(0, 52)
	snap_btn.text = "📸 SCATTA FOTO MONUMENTO INQUADRATO"
	snap_btn.pressed.connect(func(): photo_snap_requested.emit())
	_content_box.add_child(snap_btn)
	_list_buttons.append(snap_btn)

	var hint := Label.new()
	hint.text = "Inquadra con il telefono un luogo storico di Torino e scatta (€ + 🔬 RC + ★!). Usa Tasto Dx + mouse o chiudi per orientare la visuale."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.80, 0.88, 0.98))
	_content_box.add_child(hint)

	if is_instance_valid(TechOpsManager):
		for lid in TechOpsManager.PHOTO_LANDMARK_ORDER:
			var ldef: Dictionary = TechOpsManager.PHOTO_LANDMARKS[lid]
			var captured := TechOpsManager.photo_album.has(lid)
			var card := _make_card(Color(0.11, 0.16, 0.24), Color(0.32, 0.92, 0.56) if captured else Color(0.35, 0.45, 0.65, 0.5))
			var hl := Label.new()
			hl.text = "%s %s (+€ %.0f · +%d RC)" % [("✔" if captured else "○"), str(ldef["title"]), float(ldef["eur"]), int(ldef["rc"])]
			hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			hl.add_theme_font_size_override("font_size", 12)
			hl.add_theme_color_override("font_color", Color(0.45, 1.0, 0.62) if captured else Color(0.90, 0.94, 1.0))
			card.add_child(hl)
			_content_box.add_child(card)

func _build_poste_page() -> void:
	_page_title_lbl.text = "📮 UFFICIO POSTALE TORINO NORD"
	if not is_instance_valid(TechOpsManager):
		return
	var card := _make_card(Color(0.12, 0.16, 0.28), Color(1.0, 0.85, 0.25))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	card.add_child(v)
	var status_l := Label.new()
	if not TechOpsManager.can_unlock_poste_career():
		status_l.text = "🔒 Appalto Postale bloccato.\nCompleta prima il TO-Drone MK1 (7/7) al Lab Droni di Borgo Po!"
	else:
		status_l.text = "🚐 Furgone EV: %d/6 fasi %s\n⚙ Progetti IT: %d/4\n🚚 Rotte completate: %d (+€ %0.0f/g)" % [
			TechOpsManager.poste_van_step,
			"(OPERATIVO ✔)" if TechOpsManager.poste_van_built else "(in baia)",
			TechOpsManager.poste_projects.size(),
			TechOpsManager.completed_poste_routes,
			TechOpsManager.get_poste_daily_revenue()
		]
	status_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_l.add_theme_font_size_override("font_size", 13)
	v.add_child(status_l)
	_content_box.add_child(card)

	var gps_btn := Button.new()
	gps_btn.custom_minimum_size = Vector2(0, 42)
	gps_btn.text = "⚑ Imposta GPS per Poste Nord (Mercato Nord)"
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
		exp_btn.custom_minimum_size = Vector2(0, 42)
		exp_btn.text = "⚡ Avvia Corsa Espresso Poste (+€ 185)"
		exp_btn.pressed.connect(func():
			TechOpsManager.start_poste_express()
			refresh_all()
		)
		_content_box.add_child(exp_btn)
		_list_buttons.append(exp_btn)
	elif not TechOpsManager.active_poste_express.is_empty():
		var el := Label.new()
		el.text = "⚡ ESPRESSO IN CORSO: %s (%.0fs rimasti)" % [str(TechOpsManager.active_poste_express.get("title", "")), float(TechOpsManager.active_poste_express.get("time_left", 0.0))]
		el.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		el.add_theme_color_override("font_color", Color(1.0, 0.88, 0.30))
		_content_box.add_child(el)

func _build_sprint_page() -> void:
	_page_title_lbl.text = "🚲 TORINO TECH BIKE SPRINT"
	if not is_instance_valid(TechOpsManager):
		return
	var info := _make_card(Color(0.10, 0.17, 0.25), Color(0.28, 0.88, 1.0))
	var ilbl := Label.new()
	if TechOpsManager.bike_sprint_active:
		ilbl.text = "🏁 SPRINT ATTIVO!\nVarco: %d/%d\nTempo: %.1fs (Par %.0fs)" % [
			TechOpsManager.bike_sprint_gate_idx + 1,
			TechOpsManager.BIKE_SPRINT_GATES.size(),
			TechOpsManager.bike_sprint_elapsed_sec,
			TechOpsManager.BIKE_SPRINT_PAR_SEC
		]
	else:
		var rec := ("%.1fs" % TechOpsManager.bike_sprint_best_sec) if TechOpsManager.bike_sprint_best_sec > 0.0 else "Nessuno"
		ilbl.text = "Gara cittadina attraverso 5 portali olografici da Via Roma ai Murazzi del Po!\nPremio Par (<%.0fs): € 220 + 5 🔬 RC + 12 Rep.\nRecord Personale: %s" % [TechOpsManager.BIKE_SPRINT_PAR_SEC, rec]
	ilbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ilbl.add_theme_font_size_override("font_size", 13)
	info.add_child(ilbl)
	_content_box.add_child(info)

	var sbtn := Button.new()
	sbtn.custom_minimum_size = Vector2(0, 46)
	if TechOpsManager.bike_sprint_active:
		sbtn.text = "✕ Annulla Bike Sprint"
		sbtn.pressed.connect(func():
			TechOpsManager.cancel_bike_sprint()
			refresh_all()
		)
	else:
		sbtn.text = "🏁 Avvia Bike Sprint Adesso!"
		sbtn.pressed.connect(func():
			TechOpsManager.start_bike_sprint()
			refresh_all()
		)
	_content_box.add_child(sbtn)
	_list_buttons.append(sbtn)

func _build_stats_page() -> void:
	_page_title_lbl.text = "📊 STATO STARTUP & MINIERA"
	if not is_instance_valid(TechOpsManager):
		return
	var c := _make_card(Color(0.11, 0.16, 0.26), Color(0.45, 0.65, 1.0))
	var l := Label.new()
	var bal := EconomyManager.balance if is_instance_valid(EconomyManager) else 0.0
	l.text = "💰 Saldo: € %0.2f\n★ %s\n🔬 Crediti R&D: %d RC\n📦 Magazzino: %d unità\n⚙ Nastro Miniera: %s (%d auto · %.1fs/u)\n🚁 TO-Drone MK1: %s (%d missioni)\n📷 TorinoGram: %d/%d" % [
		bal,
		FameManager.get_hud_label() if is_instance_valid(FameManager) else "Startup",
		TechOpsManager.research_credits,
		TechOpsManager.get_stored_total(),
		("ATTIVO" if TechOpsManager.conveyor_installed else "Off"),
		TechOpsManager.conveyor_total_collected,
		TechOpsManager.get_conveyor_interval_seconds(),
		("OPERATIVO" if TechOpsManager.drone_built else "%d/7" % TechOpsManager.drone_assembly_step),
		TechOpsManager.completed_drone_missions_count,
		TechOpsManager.photo_album.size(),
		TechOpsManager.PHOTO_LANDMARK_ORDER.size()
	]
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 12)
	c.add_child(l)
	_content_box.add_child(c)
