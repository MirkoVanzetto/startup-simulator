class_name TechOpsInteractable
extends Interactable3D
## TechOpsInteractable - Interagibile 3D universale per le meccaniche Post-OGR (v1.5):
## - Nodi di estrazione materiali (Rame, Silicio, Alluminio/Terre Rare/Compositi)
## - Stazione di Raffinazione & Consegna Materiali (🔬 RC / € / Nastro Trasportatore)
## - Piazzole Mining Robot MK1 & MK2 (Costruzione fisica, raccolta hopper, manutenzione, upgrade)
## - Banco Assemblaggio Fisico TO-Drone MK1 (7 fasi progressive con modello 3D) e Piazzola H
## - Terminale Dipartimenti CEO presso l'Incubatore Startup Torino
## - NPC Specialisti (Ing. Dario Ferrero alla Miniera Alpina, Dr.ssa Chiara Conti al Lab Droni)
## - Mezzi di trasporto 3D (Bicicletta Tech, Auto Elettrica Aziendale, Fermate Autobus GTT)

@export var station_type: String = "extraction_node"
@export var node_id: String = "node_copper"
@export var station_title: String = ""
@export var robot_slot: int = 1
@export var vehicle_id: String = "bike"
@export var bus_stop_id: String = "bus_sancarlo"
@export var aula_id: int = 1
@export var seat_idx: int = 0
@export var billboard_id: String = ""
@export var visual_root_path: NodePath = NodePath("VisualRoot")
@export var ghost_root_path: NodePath = NodePath("GhostRoot")
@export var beacon_path: NodePath = NodePath("Beacon")

var _anim_time: float = 0.0
var _visual_node: Node3D = null
var _stored_col_layer: int = 1
var max_hits: int = 3
var hits_remaining: int = 3
var _respawn_timer: float = 0.0
var respawn_duration: float = 15.0
var _shake_t: float = 0.0
var _crystal_regrow_scale: float = 1.0

func _resolve_visual_node() -> Node3D:
	if not is_instance_valid(_visual_node):
		if not visual_root_path.is_empty():
			_visual_node = get_node_or_null(visual_root_path) as Node3D
		if not is_instance_valid(_visual_node):
			_visual_node = get_node_or_null("VisualRoot") as Node3D
	return _visual_node

func _ready() -> void:
	_stored_col_layer = collision_layer
	super._ready()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.connect(_refresh_visuals)
		EventBus.materials_changed.connect(_refresh_visuals)
		EventBus.vehicle_changed.connect(func(_v): _refresh_visuals())
		if EventBus.has_signal("takeaway_updated"):
			EventBus.takeaway_updated.connect(_refresh_visuals)
		if EventBus.has_signal("wheat_farm_updated"):
			EventBus.wheat_farm_updated.connect(_refresh_visuals)
		if EventBus.has_signal("held_tool_changed"):
			EventBus.held_tool_changed.connect(func(_t): _refresh_visuals())
		if EventBus.has_signal("timed_jobs_updated"):
			EventBus.timed_jobs_updated.connect(_refresh_visuals)
	call_deferred("_refresh_visuals")

func _process(delta: float) -> void:
	_anim_time += delta
	var vnode := _resolve_visual_node()
	if station_type == "robot_pad" and is_instance_valid(vnode) and vnode.visible:
		var head := vnode.get_node_or_null("DrillHead") as Node3D
		var boom := vnode.get_node_or_null("BoomArm") as Node3D
		var sparks := vnode.get_node_or_null("DrillSparks") as CPUParticles3D
		if is_instance_valid(TechOpsManager):
			var st := TechOpsManager.get_robot_state(robot_slot)
			var active := not bool(st.get("jammed", false)) and float(st.get("condition", 100.0)) > 15.0
			if sparks:
				sparks.emitting = active
			if head and active:
				head.rotation.y += delta * 6.5
				head.position.y = 0.56 + sin(_anim_time * 5.2) * 0.05
			if boom and active:
				boom.rotation.x = sin(_anim_time * 2.4) * 0.14
	elif station_type == "drone_bench" and is_instance_valid(vnode):
		if is_instance_valid(TechOpsManager) and TechOpsManager.drone_assembly_step >= 2 and not TechOpsManager.drone_built:
			var p2 := vnode.get_node_or_null("Part2") as Node3D
			if p2 and p2.visible:
				for ri in range(4):
					var r := p2.get_node_or_null("Rotor_%d" % ri) as Node3D
					if r:
						r.rotation.y += delta * 12.0 * (1.0 if ri % 2 == 0 else -1.0)
	elif station_type == "drone_helipad" and is_instance_valid(vnode) and vnode.visible:
		var p2_h := vnode.get_node_or_null("Part2") as Node3D
		if is_instance_valid(TechOpsManager) and not TechOpsManager.active_drone_mission.is_empty():
			var ang := _anim_time * 1.15
			var nx := cos(ang) * 2.8
			var nz := sin(ang) * 1.9
			vnode.position = Vector3(nx, 2.25 + sin(_anim_time * 3.0) * 0.24, nz)
			vnode.rotation.y = atan2(-sin(ang) * 2.8, cos(ang) * 1.9)
			vnode.rotation.x = -0.14
			if p2_h:
				for ri in range(4):
					var rh := p2_h.get_node_or_null("Rotor_%d" % ri) as Node3D
					if rh:
						rh.rotation.y += delta * 28.0 * (1.0 if ri % 2 == 0 else -1.0)
		else:
			vnode.position = Vector3(0, -0.77, 0)
			vnode.rotation = Vector3.ZERO
			if is_instance_valid(TechOpsManager) and TechOpsManager.drone_built and p2_h:
				for ri in range(4):
					var rs := p2_h.get_node_or_null("Rotor_%d" % ri) as Node3D
					if rs:
						rs.rotation.y += delta * 3.0 * (1.0 if ri % 2 == 0 else -1.0)
	elif station_type == "extraction_node":
		var crystals := get_node_or_null("CrystalsRoot") as Node3D
		if _respawn_timer > 0.0:
			_respawn_timer = maxf(0.0, _respawn_timer - maxf(delta, 0.0))
			if _respawn_timer <= 0.0:
				hits_remaining = max_hits
				_crystal_regrow_scale = 0.2
				_sync_crystal_clusters()
		if _crystal_regrow_scale < 1.0:
			_crystal_regrow_scale = minf(1.0, _crystal_regrow_scale + delta * 3.5)
			if crystals:
				crystals.scale = Vector3.ONE * _crystal_regrow_scale
		if _shake_t > 0.0:
			_shake_t = maxf(0.0, _shake_t - delta)
			if crystals:
				crystals.position = Vector3(sin(_anim_time * 55.0) * 0.04 * (_shake_t / 0.22), -0.9, cos(_anim_time * 48.0) * 0.04 * (_shake_t / 0.22))
		elif crystals:
			crystals.position = Vector3(0.0, -0.9, 0.0)

func get_prompt() -> String:
	if not is_interactable:
		return ""
	if not is_instance_valid(TechOpsManager):
		return prompt_message

	match station_type:
		"pickaxe_pickup":
			if not TechOpsManager.has_pickaxe:
				return "[E] ⛏ Prendi Piccone da Miniera (Impugna in mano)"
			if TechOpsManager.is_pickaxe_equipped():
				return "[E] ⛏ Riponi Piccone nella Rastrelliera ([Q]/[1] per alternare)"
			return "[E] ⛏ Impugna Piccone da Miniera ([Q]/[1])"

		"extraction_node":
			if not TechOpsManager.has_pickaxe:
				return "⛏ Prendi prima il Piccone alla rastrelliera vicino all'Ing. Ferrero!"
			if _respawn_timer > 0.0:
				return "⛏ %s · Cristalli in rigenerazione (%ds)" % [station_title if station_title != "" else "Filone", int(ceilf(_respawn_timer))]
			var cur := TechOpsManager.get_carried_total()
			var cap := TechOpsManager.get_max_carry_capacity()
			if cur >= cap:
				return "[Cassa Piena %d/%d] Consegna alla Raffineria Miniera Alpina" % [cur, cap]
			return "[Click Sx / E] ⛏ Spacca %s (%d/%d Cristalli · Cassa: %d/%d)" % [
				station_title if station_title != "" else "Filone Minerario", hits_remaining, max_hits, cur, cap
			]

		"processing_station":
			if TechOpsManager.active_incidents.has("inc_power_dip"):
				return "[E] ⚡ Riallinea Quadro Elettrico Raffineria Miniera (Risolvi Imprevisto)"
			var cur := TechOpsManager.get_carried_total()
			if cur > 0:
				return "[E] Raffina & Consegna %d Materiali (+🔬 Crediti di Ricerca / Stock)" % cur
			return "[E] Raffineria Miniera Alpina (Stock: %d · 🔬 %d RC · Nastro / Vendita)" % [
				TechOpsManager.get_stored_total(),
				TechOpsManager.research_credits
			]

		"robot_pad":
			var r_name := "Mining Robot MK1" if robot_slot == 1 else "Mining Robot MK2"
			if not TechOpsManager.is_robot_built(robot_slot):
				var rec: Dictionary = TechOpsManager.ROBOT_RECIPES.get(robot_slot, {})
				return "[E] Assembla %s (€ %.0f + Materiali)" % [r_name, float(rec.get("cost_eur", 450.0))]
			var st := TechOpsManager.get_robot_state(robot_slot)
			var cond := int(roundf(float(st.get("condition", 100.0))))
			if bool(st.get("jammed", false)) or cond <= 35:
				return "[E] 🔧 Ripara & Manutieni %s (Condizione: %d%%)" % [r_name, cond]
			var hop := TechOpsManager.get_robot_hopper_total(robot_slot)
			var hop_cap := int(st.get("hopper_cap", 18))
			if hop > 0:
				return "[E] Raccogli %d/%d Materiali da %s (Cond: %d%%)" % [hop, hop_cap, r_name, cond]
			return "[E] Gestisci / Potenzia %s (Lv.%d · Cond: %d%% · Hopper: 0/%d)" % [
				r_name, int(st.get("level", 1)), cond, hop_cap
			]

		"drone_bench":
			if TechOpsManager.drone_built:
				return "[E] Banco Assemblaggio TO-Drone MK1 (Completato 7/7 ✔ — Vai alla Piazzola H)"
			var step_info := TechOpsManager.get_current_drone_step_info()
			var req_mats: Dictionary = step_info.get("materials", {})
			var req_str := _format_reqs(req_mats)
			return "[E] %s%s" % [str(step_info.get("title", "Assembla Drone")), (" [" + req_str + "]") if req_str != "" else ""]

		"drone_helipad":
			if not TechOpsManager.drone_built:
				if TechOpsManager.drone_assembly_step == 6:
					return "[E] 🚁 Esegui Collaudo Finale di Volo TO-Drone MK1 (Fase 7/7)"
				return "[E] Piazzola H · Completa prima il TO-Drone MK1 sul Banco Assemblaggio (%d/7)" % TechOpsManager.drone_assembly_step
			if not TechOpsManager.active_drone_mission.is_empty():
				return "[E] 🚁 TO-Drone MK1 in Volo: %s (%d min rimasti)" % [
					str(TechOpsManager.active_drone_mission.get("title", "Missione")),
					int(TechOpsManager.active_drone_mission.get("remaining_mins", 0))
				]
			return "[E] 🚁 Centro Operativo Piazzola H · Lancia Missione TO-Drone MK1"

		"incubator_terminal":
			return "[E] 🏛 Direzione Incubatore Startup Torino (Dipartimenti CEO: %d/3)" % TechOpsManager.unlocked_departments.size()

		"npc_ferrero":
			return "[E] Parla con Ing. Dario Ferrero (Capo Cava · Miniera Alpina)"

		"npc_chiara":
			return "[E] Parla con Dr.ssa Chiara Conti (Capo Progetto Lab Droni Torino)"

		"vehicle":
			var vdef: Dictionary = TechOpsManager.VEHICLES.get(vehicle_id, {})
			var vname := str(vdef.get("name", vehicle_id))
			if vehicle_id == "scooter" and TechOpsManager.has_fuel_nozzle_in_hand:
				var pump_center := TechOpsManager.CITY_ORIGIN + Vector3(50.0, 0.0, 13.0)
				if global_position.distance_to(pump_center) > 24.0:
					return "[E] ⛽ Porta lo Scooter vicino alle Pompe TO-Oil per rifornire (Hai la pistola in mano)"
				if TechOpsManager.is_refueling_scooter:
					return "[E] ⛽ Erogazione: %.1f/%.0f L (€ %0.2f) · [E] Ferma quando vuoi" % [
						TechOpsManager.scooter_fuel_liters, TechOpsManager.SCOOTER_FUEL_MAX_LITERS, TechOpsManager.unpaid_fuel_eur
					]
				return "[E] ⛽ Inserisci Pistola & Fai Benzina (€ %.2f/L · %.1f/%.0f L)" % [
					TechOpsManager.FUEL_PRICE_PER_LITER, TechOpsManager.scooter_fuel_liters, TechOpsManager.SCOOTER_FUEL_MAX_LITERS
				]
			if not TechOpsManager.has_vehicle(vehicle_id):
				return "[E] Acquista & Usa %s (€ %.0f)" % [vname, float(vdef.get("cost", 240.0))]
			if TechOpsManager.active_vehicle == vehicle_id:
				return "[E] Scendi da %s (Torna a piedi)" % vname
			if vehicle_id == "bike":
				return "[E] 🚲 Sali su %s (Guida 3D · [F] Parcheggia · [G] Campanello)" % vname
			if vehicle_id == "scooter":
				return "[E] 🛵 Sali su %s (⛽ %.0f%% · %.1f/%.0fL)" % [vname, TechOpsManager.get_scooter_fuel_pct(), TechOpsManager.scooter_fuel_liters, TechOpsManager.SCOOTER_FUEL_MAX_LITERS]
			return "[E] Sali su %s (+%d%% Velocità)" % [vname, int(roundf((float(vdef.get("speed_mult", 1.0)) - 1.0) * 100.0))]

		"bus_stop":
			var sdef: Dictionary = TechOpsManager.BUS_STOPS.get(bus_stop_id, {})
			var pass_tag := "Abbonamento Attivo ✔" if TechOpsManager.has_vehicle("bus_pass") else "Corsa € 2,00"
			return "[E] 🚌 %s (%s)" % [str(sdef.get("name", "Fermata GTT")), pass_tag]

		"npc_poste":
			if not TechOpsManager.can_unlock_poste_career():
				return "[E] Parla con Direttore Poste Nord (Appalto post-Drone)"
			return "[E] Parla con Direttore Poste Nord (Flotta EV & Progetti)"

		"poste_terminal":
			if not TechOpsManager.can_unlock_poste_career():
				return "[E] Terminale Poste Nord (Completa prima il TO-Drone MK1!)"
			if not TechOpsManager.active_poste_route.is_empty():
				return "[E] Terminale Poste Nord · Spedizione in corso (%d min)" % int(TechOpsManager.active_poste_route.get("remaining_mins", 0))
			return "[E] Terminale Logistica Poste Nord (Furgone EV %d/6 · %d Progetti)" % [TechOpsManager.poste_van_step, TechOpsManager.poste_projects.size()]

		"poste_van_bay":
			if not TechOpsManager.can_unlock_poste_career():
				return "[E] Baia Furgone EV Poste (Sbloccata dopo TO-Drone MK1)"
			if TechOpsManager.poste_van_built:
				return "[E] TO-Posta Furgone EV (%d rotte · Pronto al servizio)" % TechOpsManager.completed_poste_routes
			var pstep := TechOpsManager.get_current_poste_van_step_info()
			var preqs := _format_reqs(pstep.get("materials", {}))
			var peuro := float(pstep.get("cost_eur", 0.0))
			var cost_tag := ""
			if preqs != "" and peuro > 0.0:
				cost_tag = " [%s, € %.0f]" % [preqs, peuro]
			elif preqs != "":
				cost_tag = " [%s]" % preqs
			elif peuro > 0.0:
				cost_tag = " [€ %.0f]" % peuro
			return "[E] 🚐 %s%s" % [str(pstep.get("title", "Costruisci Furgone Postale")), cost_tag]

		"campus_lectern":
			if not TechOpsManager.can_unlock_campus_career():
				return "[E] Cattedra Campus Einaudi (Sbloccata dopo TO-Drone MK1)"
			var ainfo: Dictionary = TechOpsManager.CAMPUS_AULE.get(aula_id, {})
			var ashort := String(ainfo.get("short", "Aula %d" % aula_id))
			if TechOpsManager.campus_invigilation_active:
				if TechOpsManager.campus_invigilation_aula == aula_id:
					return "📝 Esame in corso (%s · %ds rimasti) — Gira tra i banchi e premi [E] su chi copia!" % [ashort, int(ceilf(TechOpsManager.campus_invigilation_time_left))]
				return "📝 Esame attivo in Aula %d" % TechOpsManager.campus_invigilation_aula
			if TechOpsManager.active_campus_aula == aula_id:
				if TechOpsManager.is_exam_ready_today():
					return "[E] ★ %s · AVVIA ESAME DEL CORSO (+🧪 SP & Connessioni Uni)" % ashort
				if TechOpsManager.scheduled_exam_day > 0:
					var cur_d := CalendarSystem.current_day if is_instance_valid(CalendarSystem) else 1
					var rem_d := maxi(1, TechOpsManager.scheduled_exam_day - cur_d)
					return "[E] %s · Appello d'esame tra %d giorni (Giorno %d)" % [ashort, rem_d, TechOpsManager.scheduled_exam_day]
				return "[E] ★ %s · Fai Lezione & Presenta Invenzioni (+🧪 SP)" % ashort
			return "[E] Cattedra %s (Aula evidenziata: Aula %d)" % [ashort, TechOpsManager.active_campus_aula]

		"exam_student_desk":
			if TechOpsManager.campus_invigilation_active and TechOpsManager.campus_invigilation_aula == aula_id:
				return "[E] Controlla Banco #%d (Sorveglianza Esame)" % (seat_idx + 1)
			return "Banco #%d · Studente di Aula %d" % [seat_idx + 1, aula_id]

		"campus_networking":
			if not TechOpsManager.can_unlock_campus_career():
				return "[E] Sportello Rettorato Campus (Sbloccato dopo TO-Drone MK1)"
			return "[E] 🤝 Rettorato & Networking Campus (🧪 %d SP · %d Collegamenti · +€ %.0f/g)" % [
				TechOpsManager.science_points, TechOpsManager.uni_connections, TechOpsManager.get_campus_daily_revenue()
			]

		"npc_campus_dean":
			return "[E] Parla con Prof.ssa Giulia Marchetti (Referente Campus Einaudi)"

		"scythe_pickup":
			if not TechOpsManager.has_scythe:
				return "[E] 🌾 Prendi Falce Agricola [2] (Mieti il Grano)"
			if TechOpsManager.is_scythe_equipped():
				return "[E] 🌾 Riponi Falce nella Rastrelliera ([2] per alternare)"
			return "[E] 🌾 Impugna Falce Agricola ([2])"

		"wheat_plot":
			if not TechOpsManager.has_scythe:
				return "🌾 Campo Grano OGR (Maturo: %.0f/100 · Prendi prima la Falce alla rastrelliera!)" % TechOpsManager.wheat_ready
			if not TechOpsManager.is_scythe_equipped():
				return "[E] 🌾 Impugna Falce [2] e mieti grano (Maturo: %.0f/100 · Sacco: %d/%d)" % [
					TechOpsManager.wheat_ready, TechOpsManager.carried_grain, TechOpsManager.CARRIED_GRAIN_MAX
				]
			return "[Click Sx / E] 🌾 Mieti Grano con Falce (%.0f/100 pronto · Sacco: %d/%d)" % [
				TechOpsManager.wheat_ready, TechOpsManager.carried_grain, TechOpsManager.CARRIED_GRAIN_MAX
			]

		"wheat_harvester_pad":
			if TechOpsManager.is_timed_project_active("proj_harvester"):
				var rem_h := int(TechOpsManager.active_timed_jobs["proj_harvester"].get("remaining_mins", 0))
				return "⏳ Trebbiatrice Grano in costruzione (%d min / %0.1fh rimasti)" % [rem_h, float(rem_h) / 60.0]
			if TechOpsManager.is_timed_project_active("proj_drone_wheat"):
				var rem_dw := int(TechOpsManager.active_timed_jobs["proj_drone_wheat"].get("remaining_mins", 0))
				return "⏳ Rotta Aerea Drone Campo->Pizzeria in sviluppo (%d min)" % rem_dw
			if not TechOpsManager.wheat_harvester_built:
				return "[E] 🚜 Costruisci Macchinario Trebbiatrice Grano (4h · Metalli + RC + Ricambi)"
			if TechOpsManager.is_drone_held() and not TechOpsManager.drone_wheat_route_built:
				return "[E] 🚁 Collega TO-Drone (Auto-Raccolta -> Consegna Farina a Pizzeria d'Asporto)"
			if TechOpsManager.drone_wheat_route_built:
				return "[E] 🚁 Trebbiatrice + Rotta Drone Attiva ✔ (Silo: %.0f/%.0f)" % [TechOpsManager.field_silo_grain, TechOpsManager.WHEAT_SILO_MAX]
			return "[E] 🚜 Silo Trebbiatrice Automatica (%.0f/%.0f · [E] Preleva Farina)" % [TechOpsManager.field_silo_grain, TechOpsManager.WHEAT_SILO_MAX]

		"takeaway_counter":
			if not TechOpsManager.can_unlock_takeaway_and_farm():
				return "[E] Locale in Ristrutturazione Oltre-Po (Sbloccato dopo TO-Drone MK1)"
			if not TechOpsManager.takeaway_owned:
				return "[E] 🍕 Locale Pizzeria d'Asporto in Vendita (€ 20.000,00)"
			var pizz := "Senza Pizzaiolo!"
			if TechOpsManager.takeaway_pizzaiolo_id != "":
				pizz = str(TechOpsManager.TAKEAWAY_PIZZAIOLI[TechOpsManager.takeaway_pizzaiolo_id]["name"])
			if TechOpsManager.carried_grain > 0:
				return "[E] 🌾 Consegna +%d Farina & Gestisci Pizzeria (Stock: %.0f/500 · Fama %d/200)" % [
					TechOpsManager.carried_grain, TechOpsManager.takeaway_grain, TechOpsManager.get_takeaway_fame()
				]
			return "[E] 🍕 Pizzeria d'Asporto (%s · Stock: %.0f/500 · Fama %d/200 · €%.0f/h)" % [
				pizz, TechOpsManager.takeaway_grain, TechOpsManager.get_takeaway_fame(), TechOpsManager.get_takeaway_effective_hourly_income()
			]

		"takeaway_billboard":
			if TechOpsManager.is_billboard_active(billboard_id):
				var cur_d := CalendarSystem.current_day if is_instance_valid(CalendarSystem) else 1
				var rem_d := maxi(1, int(TechOpsManager.billboard_expiry_days.get(billboard_id, cur_d)) - cur_d)
				return "📢 Cartellone Pizzeria Attivo ✔ (+5 Fama · %d giorni residui)" % rem_d
			return "[E] 📢 Affiggi Cartellone Pizzeria d'Asporto (+5 Fama · 3 giorni · € 45)"

		"ogr_pavilion_project":
			var pdef: Dictionary = TechOpsManager.OGR_PAVILION_PROJECTS.get(node_id, {})
			var ptitle: String = str(pdef.get("title", station_title))
			var pcost: float = float(pdef.get("cost_eur", 50000.0))
			if not TechOpsManager.are_all_ogr_pavilions_unlocked():
				return "[E] 🔒 %s (Richiede Pizzeria €20k + 3/3 Skill Rettorato Uni)" % ptitle
			if TechOpsManager.is_ogr_project_unlocked(node_id):
				if node_id == "ogr_proj_auto":
					return "[E] 🚘 %s ATTIVO ✔ (Galleria & Bus Città Sbloccati!)" % ptitle
				return "[E] 🏛 %s ATTIVO ✔" % ptitle
			return "[E] 🏛 Sblocca %s (Costo d'entrata: € %.0f)" % [ptitle, pcost]

		"map_portal":
			if node_id == "to_city":
				if not TechOpsManager.is_map2_unlocked():
					return "[E] 🚧 Galleria Chiusa (Sblocca Auto a Guida Autonoma €50k alle OGR)"
				return "[E] 🛣 Attraversa Galleria del Moncenisio → Mappa 2: Città Direzionale"
			return "[E] 🏔 Attraversa Galleria → Rientra a Torino Borgo (Mappa 1)"

		"city_elevator":
			if node_id == "up":
				return "[E] 🛗 Prendi Ascensore → Salita all'Ufficio Panoramico (Vetrate Strada)"
			return "[E] 🛗 Prendi Ascensore → Scendi all'Atrio Strada & Garage"

		"city_garage_terminal":
			return "[E] 🚘 Terminale Garage · Auto a Guida Autonoma (In Circolazione in Città ✔)"

		"city_office_terminal":
			return "[E] 💻 Postazione Direzionale Ufficio Città (Apri TO-OS)"

		"moto_dealer":
			if not TechOpsManager.has_vehicle("scooter"):
				return "[E] 🏍 Diego · Concessionaria MotoShop GT (Acquista Scooter Nero € 15.000)"
			return "[E] 🏍 Diego · Concessionaria MotoShop GT (Assistenza & Officina Scooter)"

		"fuel_pump":
			if TechOpsManager.is_refueling_scooter:
				return "[E] ⛽ Ferma Erogazione & Riaggancia Pistola (€ %0.2f)" % TechOpsManager.unpaid_fuel_eur
			if TechOpsManager.has_fuel_nozzle_in_hand:
				return "[E] ⛽ Riaggancia Pistola Benzina alla Colonnina"
			return "[E] ⛽ Prendi Pistola Benzina (€ %.2f/L) · Rifornisci il tuo Scooter!" % TechOpsManager.FUEL_PRICE_PER_LITER

		"fuel_cashier":
			if TechOpsManager.unpaid_fuel_eur > 0.01:
				return "[E] 🏪 Cassa 7/11 · Paga Carburante (€ %0.2f · ⏱️ %ds alla multa!)" % [TechOpsManager.unpaid_fuel_eur, int(ceilf(TechOpsManager.fuel_payment_timer))]
			return "[E] 🏪 Cassa TO-Seven 24h (7/11) · Market & Pagamento Benzina"

		"city_apartment_elevator":
			if node_id == "up":
				return "[E] 🛗 Ascensore Residenza · Sali al 5° Piano Alto (Alloggio Loft)"
			return "[E] 🛗 Ascensore Residenza · Scendi all'Atrio Strada"

		"closed_gym":
			return "[E] 🏋️ Palestra Iron Gym · Chiusa per ora"

	return prompt_message

func _format_reqs(reqs: Dictionary) -> String:
	var parts: Array[String] = []
	for k in reqs:
		var need := int(reqs[k])
		var have := TechOpsManager.get_stored_count(str(k))
		parts.append("%s %d/%d" % [TechOpsManager.get_material_short(str(k)), have, need])
	return ", ".join(parts)

func _sync_crystal_clusters() -> void:
	var crystals := get_node_or_null("CrystalsRoot") as Node3D
	if crystals:
		crystals.visible = (hits_remaining > 0)
		for ci in range(3):
			var cl := crystals.get_node_or_null("CrystalCluster_%d" % ci) as Node3D
			if cl:
				cl.visible = (hits_remaining >= ci + 1)
	var yi := get_node_or_null("YieldIcon") as Node3D
	if yi:
		yi.visible = (hits_remaining > 0)

func strike_with_pickaxe(hit_pos: Vector3 = Vector3.ZERO, _hit_normal: Vector3 = Vector3.UP, _player: Node = null) -> bool:
	if station_type == "wheat_plot" and is_instance_valid(TechOpsManager):
		if not TechOpsManager.is_scythe_equipped():
			TechOpsManager.set_equipped_tool("scythe")
		if TechOpsManager.is_scythe_equipped():
			var res := TechOpsManager.harvest_wheat_manual(25)
			return bool(res.get("ok", false))
		return false
	if station_type != "extraction_node" or not is_instance_valid(TechOpsManager):
		return false
	if not TechOpsManager.has_pickaxe:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"Nessun Piccone",
				"Prendi prima il Piccone alla rastrelliera vicino all'Ing. Ferrero!",
				"warning"
			)
		return false
	if not TechOpsManager.is_pickaxe_equipped():
		return false
	if _respawn_timer > 0.0 or hits_remaining <= 0:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"Filone Esaurito",
				"I cristalli si rigenerano tra %d secondi." % maxi(1, int(ceilf(_respawn_timer))),
				"info"
			)
		return false

	var will_shatter := (hits_remaining <= 1)
	var res: Dictionary = TechOpsManager.extract_chip_from_node(node_id, will_shatter)
	if not bool(res.get("ok", false)):
		return false

	hits_remaining = maxi(0, hits_remaining - 1)
	_shake_t = 0.22
	if hits_remaining <= 0:
		_respawn_timer = respawn_duration
	_sync_crystal_clusters()

	var sparks := get_node_or_null("MiningSparks") as CPUParticles3D
	var debris := get_node_or_null("ChipDebris") as CPUParticles3D
	if hit_pos != Vector3.ZERO:
		var local_hit := to_local(hit_pos)
		if local_hit.length() <= 2.2:
			if sparks:
				sparks.position = local_hit
			if debris:
				debris.position = local_hit
	if sparks:
		sparks.emitting = false
		sparks.restart()
		sparks.emitting = true
	if debris:
		debris.emitting = false
		debris.restart()
		debris.emitting = true
	if is_instance_valid(SoundManager) and SoundManager.has_method("play_pickaxe_hit"):
		SoundManager.play_pickaxe_hit(will_shatter)

	_refresh_visuals()
	return true

func _on_interact(_player: Node) -> void:
	if not is_instance_valid(TechOpsManager):
		return

	match station_type:
		"pickaxe_pickup":
			if not TechOpsManager.has_pickaxe:
				TechOpsManager.acquire_pickaxe(true)
			else:
				TechOpsManager.toggle_pickaxe_equipped()
			_refresh_visuals()

		"extraction_node":
			if _player == null:
				var sparks := get_node_or_null("MiningSparks") as CPUParticles3D
				if sparks:
					sparks.emitting = false
					sparks.restart()
					sparks.emitting = true
				TechOpsManager.extract_from_node(node_id)
				_refresh_visuals()
				return
			if not TechOpsManager.has_pickaxe:
				if is_instance_valid(SoundManager):
					SoundManager.play_ui_error()
				if is_instance_valid(EventBus):
					EventBus.notification_posted.emit(
						"Piccone Richiesto",
						"Prendi prima il Piccone da Miniera alla rastrelliera vicino all'Ing. Ferrero!",
						"warning"
					)
				return
			if not TechOpsManager.is_pickaxe_equipped():
				TechOpsManager.set_pickaxe_equipped(true)
				if not TechOpsManager.is_pickaxe_equipped():
					return
			if _player.has_method("trigger_pickaxe_swing"):
				_player.call("trigger_pickaxe_swing")
			else:
				strike_with_pickaxe(global_position, Vector3.UP, _player)

		"processing_station":
			if TechOpsManager.active_incidents.has("inc_power_dip"):
				TechOpsManager.resolve_incident("inc_power_dip", true)
				_refresh_visuals()
				return
			if TechOpsManager.get_carried_total() > 0:
				TechOpsManager.deliver_carried_for_research()
				_refresh_visuals()
				return
			_open_processing_dialogue()

		"robot_pad":
			if not TechOpsManager.is_robot_built(robot_slot):
				TechOpsManager.build_mining_robot(robot_slot)
				_refresh_visuals()
				return
			var st := TechOpsManager.get_robot_state(robot_slot)
			if bool(st.get("jammed", false)) or float(st.get("condition", 100.0)) <= 35.0:
				TechOpsManager.maintain_mining_robot(robot_slot)
				_refresh_visuals()
				return
			if TechOpsManager.get_robot_hopper_total(robot_slot) > 0:
				TechOpsManager.collect_robot_hopper(robot_slot)
				_refresh_visuals()
				return
			_open_robot_dialogue()

		"drone_bench":
			if TechOpsManager.drone_built:
				_open_drone_helipad_dialogue()
				return
			TechOpsManager.advance_drone_assembly_step()
			_refresh_visuals()

		"drone_helipad":
			if not TechOpsManager.drone_built and TechOpsManager.drone_assembly_step == 6:
				TechOpsManager.advance_drone_assembly_step()
				_refresh_visuals()
				return
			_open_drone_helipad_dialogue()

		"incubator_terminal":
			_open_incubator_dialogue()

		"npc_ferrero":
			VillageCharacters.play_interact(self)
			FameManager.register_talk("dario_ferrero")
			TechOpsManager.start_post_ogr_expansion()
			_open_ferrero_dialogue()

		"npc_chiara":
			VillageCharacters.play_interact(self)
			FameManager.register_talk("chiara_conti")
			_open_chiara_dialogue()

		"vehicle":
			if vehicle_id == "scooter" and TechOpsManager.has_fuel_nozzle_in_hand:
				var pump_center := TechOpsManager.CITY_ORIGIN + Vector3(50.0, 0.0, 13.0)
				if global_position.distance_to(pump_center) > 24.0:
					if is_instance_valid(SoundManager):
						SoundManager.play_ui_error()
					if is_instance_valid(EventBus):
						EventBus.notification_posted.emit("Scooter Lontano dalla Pompa", "Parcheggia prima lo Scooter Nero vicino alle pompe TO-Oil (€ 1.90/L), poi prendi la pistola!", "warning")
				else:
					TechOpsManager.toggle_refueling_scooter()
				_refresh_visuals()
				return
			TechOpsManager.buy_or_toggle_vehicle(vehicle_id)
			_refresh_visuals()

		"bus_stop":
			_open_bus_stop_dialogue()

		"npc_poste":
			VillageCharacters.play_interact(self)
			_open_poste_npc_dialogue()

		"poste_terminal":
			_open_poste_terminal_dialogue()

		"poste_van_bay":
			if TechOpsManager.poste_van_built:
				_open_poste_terminal_dialogue()
				return
			TechOpsManager.advance_poste_van_step()
			_refresh_visuals()

		"campus_lectern":
			_open_campus_lectern_dialogue()

		"exam_student_desk":
			var dir := get_parent()
			if dir and dir.has_method("try_catch_student_desk"):
				dir.call("try_catch_student_desk", aula_id, seat_idx)
			_refresh_visuals()

		"campus_networking":
			_open_campus_networking_dialogue()

		"npc_campus_dean":
			VillageCharacters.play_interact(self)
			FameManager.register_talk("giulia_marchetti")
			_open_campus_dean_dialogue()

		"scythe_pickup":
			if not TechOpsManager.has_scythe:
				TechOpsManager.acquire_scythe(true)
			else:
				TechOpsManager.toggle_scythe_equipped()
			_refresh_visuals()

		"wheat_plot":
			if not TechOpsManager.has_scythe:
				if is_instance_valid(SoundManager):
					SoundManager.play_ui_error()
				if is_instance_valid(EventBus):
					EventBus.notification_posted.emit("Serve la Falce", "Raccogli prima la Falce [2] dalla rastrelliera del Campo Grano!", "warning")
				return
			if not TechOpsManager.is_scythe_equipped():
				TechOpsManager.set_equipped_tool("scythe")
			if _player and _player.has_method("trigger_pickaxe_swing"):
				_player.call("trigger_pickaxe_swing")
			else:
				TechOpsManager.harvest_wheat_manual(25)
			_refresh_visuals()

		"wheat_harvester_pad":
			_open_harvester_pad_dialogue()

		"takeaway_counter":
			_open_takeaway_dialogue()

		"takeaway_billboard":
			_open_billboard_dialogue()

		"ogr_pavilion_project":
			_open_ogr_pavilion_dialogue()

		"map_portal":
			if node_id == "to_city":
				TechOpsManager.travel_to_map2("tunnel")
			else:
				TechOpsManager.travel_to_map1("tunnel")
			_refresh_visuals()

		"city_elevator":
			_use_city_elevator()

		"city_garage_terminal":
			_open_city_garage_dialogue()

		"city_office_terminal":
			if is_instance_valid(EventBus):
				EventBus.computer_opened.emit()
			GameManager.change_state(GameManager.GameState.COMPUTER)

		"moto_dealer":
			VillageCharacters.play_interact(self)
			_open_moto_dealer_dialogue()

		"fuel_pump":
			TechOpsManager.pickup_fuel_nozzle(node_id)
			_refresh_visuals()

		"fuel_cashier":
			_open_seven_eleven_cashier_dialogue()

		"city_apartment_elevator":
			_use_city_apartment_elevator()

		"closed_gym":
			_open_closed_gym_dialogue()

func _open_processing_dialogue() -> void:
	var lines := [
		"Raffineria & Frantoio Miniera Alpina — Crediti di Ricerca: 🔬 %d RC | Materiali in magazzino: %d unità." % [
			TechOpsManager.research_credits, TechOpsManager.get_stored_total()
		],
		"Quando trasporti materiali nella cassa e premi [E] qui, vengono raffinati nel magazzino aziendale e generano subito 🔬 Crediti di Ricerca.",
		"Da questo pannello puoi vendere parte dello stock per liquidità immediata (€) o installare il Nastro Trasportatore Automatico verso i robot."
	]
	var choices: Array = []
	if not TechOpsManager.conveyor_installed:
		choices.append({"text": "Installa Nastro Trasportatore Miniera (4 Alluminio, 3 Rame, 2 Circuiti, € 600)", "action": "techops_build_conveyor"})
	if TechOpsManager.get_stored_total() > 0:
		choices.append({"text": "Vendi 1 lotto di materiali dal magazzino per denaro (€)", "action": "techops_sell_stock_batch"})
	choices.append({"text": "Chiudi pannello", "action": "close"})
	EventBus.dialogue_started.emit("Raffineria Miniera Alpina", lines, choices)

func _open_robot_dialogue() -> void:
	var r_name := "Mining Robot MK1" if robot_slot == 1 else "Mining Robot MK2"
	var st := TechOpsManager.get_robot_state(robot_slot)
	var lvl := int(st.get("level", 1))
	var cond := int(roundf(float(st.get("condition", 100.0))))
	var prod := int(st.get("total_produced", 0))
	var lines := [
		"%s — Livello %d/3 | Condizione meccanica: %d%% | Totale estratto: %d unità." % [r_name, lvl, cond, prod],
		"Il robot scava autonomamente nel tempo e mentre dormi. Per potenziare con Trivella Titanio (3h30 di cantiere) ritira prima gli Ingranaggi Titanio da Ing. Ferrero!"
	]
	var choices: Array = []
	if lvl < 3:
		choices.append({
			"text": "Potenzia %s a Lv.%d (€ %.0f + %d 🔬 RC)" % [r_name, lvl + 1, 320.0 * float(lvl), 8 * lvl],
			"action": "techops_upgrade_robot_%d" % robot_slot
		})
	if not TechOpsManager.is_timed_project_completed("proj_robot_turbo") and not TechOpsManager.is_timed_project_active("proj_robot_turbo"):
		choices.append({
			"text": "⏳ Avvia Cantiere Revisione Trivella Titanio (3h30 · Ingranaggi Ferrero + 3 Rame + 2 Circuiti + €500)",
			"action": "timed_proj_proj_robot_turbo"
		})
	if cond < 100:
		choices.append({"text": "Esegui manutenzione preventiva gratuita (riporta al 100%)", "action": "techops_maintain_robot_%d" % robot_slot})
	choices.append({"text": "Chiudi", "action": "close"})
	EventBus.dialogue_started.emit(r_name, lines, choices)

func _open_drone_helipad_dialogue() -> void:
	if not TechOpsManager.drone_built:
		var step_info := TechOpsManager.get_current_drone_step_info()
		var lines := [
			"Piazzola di Volo H — Il TO-Drone MK1 è ancora in fase di assemblaggio sul banco del laboratorio (%d/7 fasi completate)." % TechOpsManager.drone_assembly_step,
			"Prossimo passo richiesto sul Banco Assemblaggio: %s." % str(step_info.get("title", ""))
		]
		EventBus.dialogue_started.emit("Piazzola di Volo H · Lab Droni Torino", lines, [{"text": "Vado al Banco Assemblaggio", "action": "close"}])
		return

	var auto_str := "ATTIVA ✔" if TechOpsManager.drone_auto_logistics else "DISATTIVATA"
	var lines := [
		"Centro di Controllo Volo TO-Drone MK1 — Missioni completate: %d | Logistica Automatica Miniera: %s." % [
			TechOpsManager.completed_drone_missions_count, auto_str
		],
		"Seleziona un'operazione aerea industriale oppure potenzia il Drone in cantiere (5h) raccogliendo Ottica LiDAR (Davide) e Rotori Carbonio (Chiara). Premendo [3] puoi impugnare il Drone in mano!"
	]
	var choices: Array = [
		{"text": "Avvia Rilievo LiDAR & Mappatura 3D (90m · € 680 + 12 🔬 RC)", "action": "drone_mission_lidar"},
		{"text": "Avvia Ispezione Termografica Ponti Po (120m · € 920 + 16 🔬 RC)", "action": "drone_mission_inspect"},
		{"text": "Avvia Ponte Radio & Telemetria Val di Susa (150m · € 1.180 + 22 🔬 RC)", "action": "drone_mission_relay"},
		{"text": "Attiva/Disattiva Logistica Materiali Automatica", "action": "drone_toggle_logistics"}
	]
	if not TechOpsManager.drone_heavy_upgraded and not TechOpsManager.is_timed_project_active("proj_drone_heavy"):
		choices.append({"text": "⏳ Avvia Cantiere Upgrade Heavy-Lift & LiDAR (5h · Ottica Davide + Rotori Chiara + €750)", "action": "timed_proj_proj_drone_heavy"})
	choices.append({"text": "Chiudi", "action": "close"})
	EventBus.dialogue_started.emit("Piazzola di Volo H · TO-Drone MK1", lines, choices)

func _open_incubator_dialogue() -> void:
	var lines := [
		"Benvenuto al Terminale Direzionale dell'Incubatore Startup Torino (Fase 4 — Tech Company & CEO).",
		"Dipartimenti attivi: %d/3 | Rendita Giornaliera Dipartimenti: +€ %.0f/g & +%d 🔬 RC/g." % [
			TechOpsManager.unlocked_departments.size(),
			TechOpsManager.calculate_departments_daily_revenue(),
			TechOpsManager.calculate_departments_daily_rc()
		],
		"Fondando i dipartimenti specialistici deleghi la manutenzione dei robot, acceleri i dipendenti su Freelance Hub e potenzi le operazioni droni!"
	]
	var choices: Array = []
	if not TechOpsManager.is_department_unlocked("dept_hardware"):
		choices.append({"text": "Fonda Dipartimento Hardware & Robotica (€ 2.400 + 30 🔬 RC)", "action": "unlock_dept_hardware"})
	if not TechOpsManager.is_department_unlocked("dept_cloud_ai"):
		choices.append({"text": "Fonda Divisione Cloud, AI & Data Center (€ 3.200 + 40 🔬 RC)", "action": "unlock_dept_cloud_ai"})
	if not TechOpsManager.is_department_unlocked("dept_aerospace"):
		choices.append({"text": "Fonda Divisione Droni & Logistica Avanzata (€ 4.000 + 50 🔬 RC)", "action": "unlock_dept_aerospace"})
	choices.append({"text": "Chiudi terminale", "action": "close"})
	EventBus.dialogue_started.emit("Incubatore Startup Torino · Direzione CEO", lines, choices)

func _open_ferrero_dialogue() -> void:
	var st := TechOpsManager.get_post_ogr_stage()
	var lines := [
		"Ciao! Sono l'Ing. Dario Ferrero, responsabile della Miniera Alpina Val di Susa — il polo di estrazione e raffinazione della tua azienda ai piedi delle Alpi!",
		"Da questi filoni cristallini estratti nella cava e nella Galleria 01 recuperiamo Rame, Silicio, Alluminio, Circuiti, Terre Rare e Compositi.",
		"1) Estrai dai 3 filoni di cava con il Piccone [1] · 2) Raffina qui accanto · 3) Monta i Mining Robot!"
	]
	if st in ["assemble_drone", "expand_departments", "tech_giant", "torino_master"]:
		lines.append("Grandioso lavoro nella Miniera! Inoltre ho un Kit Ingranaggi & Lame Titanio utile per potenziamenti e Trebbiatrice!")
	var choices := []
	if TechOpsManager.can_offer_part("part_titanium_gears"):
		choices.append({"text": "🔧 Ritira Kit Ingranaggi & Lame Titanio (pezzo speciale Cava)", "action": "pickup_part_part_titanium_gears"})
	choices.append({"text": "Perfetto Ing. Ferrero, vado ai filoni della miniera!", "action": "close"})
	EventBus.dialogue_started.emit("Ing. Dario Ferrero (Miniera Alpina)", lines, choices)

func _open_chiara_dialogue() -> void:
	var lines := [
		"Benvenuto al Lab Droni Torino! Sono la Dr.ssa Chiara Conti, progettista capo di avionica e sistemi autonomi.",
		"Sul nostro Banco Assemblaggio 3D puoi costruire fisicamente il quadricottero industriale TO-Drone MK1 in 7 fasi: Telaio, 4 Motori Brushless, Cablaggi, Scheda Flight Controller, Batteria & LiDAR, Firmware e Collaudo Finale!",
		"Una volta pronto puoi anche prenderlo fisicamente in mano con [3] e portarlo al Campo Grano OGR per collegare le consegne di farina!"
	]
	var choices := []
	if TechOpsManager.can_offer_part("part_carbon_props"):
		choices.append({"text": "🔧 Ritira Rotori Carbonio Heavy-Lift (per Upgrade Drone)", "action": "pickup_part_part_carbon_props"})
	choices.append({"text": "Grazie Dr.ssa Conti, procedo al Lab Droni!", "action": "close"})
	EventBus.dialogue_started.emit("Dr.ssa Chiara Conti (Lab Droni Torino)", lines, choices)

func _open_bus_stop_dialogue() -> void:
	var has_pass := TechOpsManager.has_vehicle("bus_pass")
	var lines := [
		"Rete Elettrica GTT Smart Mobility Torino — Spostamento rapido tra quartieri, Miniera Alpina e Città Direzionale.",
		"Stato titolo di viaggio: %s." % ("Abbonamento GTT Illimitato Attivo ✔" if has_pass else "Biglietto corsa singola € 2,00 (oppure acquista l'Abbonamento a € 90)")
	]
	var stop_ids: Array[String] = ["bus_sancarlo", "bus_valdocco", "bus_ogr", "bus_borgopo", "bus_miniera", "bus_campus"]
	if TechOpsManager.is_map2_unlocked():
		stop_ids.append("bus_citta")
	var choices: Array = []
	for sid in stop_ids:
		if sid == bus_stop_id:
			continue
		var sdef: Dictionary = TechOpsManager.BUS_STOPS[sid]
		choices.append({"text": "Viaggia verso: %s" % str(sdef["name"]), "action": "bus_travel_" + sid})
	if not has_pass:
		choices.append({"text": "Acquista Abbonamento GTT Smart Mobility (€ 90,00)", "action": "bus_buy_pass"})
	choices.append({"text": "Resta a questa fermata", "action": "close"})
	EventBus.dialogue_started.emit("Fermata Autobus GTT Torino", lines, choices)

func _open_poste_npc_dialogue() -> void:
	if not TechOpsManager.can_unlock_poste_career():
		var lines_locked := [
			"Benvenuto all'Ufficio Postale Torino Nord! Sono il Direttore Logistico del polo postale.",
			"Al momento il nostro appalto di elettrificazione e consegne tech è riservato alle aziende che hanno già dimostrato sul campo capacità autonome collaudate.",
			"Completa l'assemblaggio e il collaudo del TO-Drone MK1 al Lab Droni Torino (Borgo Po): poi potrai lavorare sui nostri progetti, consegnare pacchi e costruire nella Baia Est il nuovo Furgone Elettrico TO-Posta EV!"
		]
		var ch_locked := [{"text": "Perfetto, torno appena pronto col Drone!", "action": "close"}]
		EventBus.dialogue_started.emit("Direttore Poste Torino Nord", lines_locked, ch_locked)
		return
	var lines := [
		"Ottimo lavoro con il TO-Drone MK1! Ora sei Partner Ufficiale dell'Ufficio Postale Torino Nord.",
		"Nella Baia Costruzione Furgone EV qui a destra puoi assemblare pezzo per pezzo il nuovo Furgone Elettrico Postale (%d/6 fasi completate)." % TechOpsManager.poste_van_step,
		"Al Terminale Logistico puoi avviare Spedizioni Multi-Tappa in città (+€ / +RC / +SP + contratti giornalieri!) o potenziare RFID & Smart-Charge!"
	]
	var ch_ok := []
	if TechOpsManager.can_offer_part("part_pos_modem"):
		ch_ok.append({"text": "🔧 Ritira Modem 5G Delivery & Dispatch (per App Asporto)", "action": "pickup_part_part_pos_modem"})
	ch_ok.append({"text": "Apri Terminale Gestione Poste & Furgone", "action": "close"})
	EventBus.dialogue_started.emit("Direttore Poste Torino Nord", lines, ch_ok)

func _open_poste_terminal_dialogue() -> void:
	if not TechOpsManager.can_unlock_poste_career():
		EventBus.dialogue_started.emit(
			"Terminale Logistica Poste Torino Nord",
			["Accesso Operativo Riservato — Completa prima il TO-Drone MK1 (7/7) al Lab Droni Torino per sbloccare questo secondo ramo professionale!"],
			[{"text": "Chiudi", "action": "close"}]
		)
		return
	var van_str := "OPERATIVO ✔ (%d rotte · %d giri pacchi)" % [TechOpsManager.completed_poste_routes, TechOpsManager.completed_poste_parcels] if TechOpsManager.poste_van_built else ("In costruzione nella Baia (%d/6 fasi)" % TechOpsManager.poste_van_step)
	var lines := [
		"Terminale Logistico Poste Torino Nord — Furgone EV: %s | Progetti IT: %d/4 | Rendita Flotta: +€ %.0f/g." % [van_str, TechOpsManager.poste_projects.size(), TechOpsManager.get_poste_daily_revenue()],
		"Lavora ai progetti postali, assembla il Furgone EV nella baia oppure avvia Consegne Multi-Tappa in città per alzare il canone giornaliero!"
	]
	var choices: Array = []
	if not TechOpsManager.poste_van_built:
		var sdef := TechOpsManager.get_current_poste_van_step_info()
		choices.append({"text": "🚐 Assembla %s" % str(sdef.get("title", "Fase Furgone")), "action": "poste_van_advance"})
	elif TechOpsManager.active_poste_route.is_empty():
		for rid in TechOpsManager.POSTE_ROUTE_ORDER:
			var rdef: Dictionary = TechOpsManager.POSTE_ROUTES[rid]
			choices.append({
				"text": "🚚 Avvia %s (+€ %.0f · +%d 🔬 RC)" % [str(rdef["title"]), float(rdef["reward_eur"]) * TechOpsManager.get_poste_route_payout_mult(), int(rdef["reward_rc"])],
				"action": "poste_route_" + rid
			})
	if TechOpsManager.active_poste_parcel.is_empty():
		for pm in TechOpsManager.POSTE_PARCEL_MISSIONS:
			var pm_eur: float = float(pm.get("eur", 460.0)) * TechOpsManager.get_poste_route_payout_mult()
			choices.append({
				"text": "📦 Giro Pacchi: %s (3 tappe · +€ %.0f · +%d RC · +%d SP)" % [str(pm["title"]), pm_eur, int(pm.get("rc", 10)), int(pm.get("sp", 6))],
				"action": "poste_parcel_" + str(pm["id"])
			})
	if TechOpsManager.active_poste_express.is_empty():
		choices.append({"text": "⚡ Avvia Corsa Espresso Pacco Prioritario (+€ 185 · 120s)", "action": "poste_express_start"})
	for pid in TechOpsManager.POSTE_PROJECT_ORDER:
		if not TechOpsManager.is_poste_project_done(pid):
			var pdef: Dictionary = TechOpsManager.POSTE_PROJECTS[pid]
			choices.append({
				"text": "⚙ Progetto %s (€ %.0f · %d 🔬 RC)" % [str(pdef["title"]), float(pdef["cost_eur"]), int(pdef["cost_rc"])],
				"action": "poste_proj_" + pid
			})
	choices.append({"text": "Chiudi Terminale", "action": "close"})
	EventBus.dialogue_started.emit("Terminale Poste Torino Nord", lines, choices)

func _open_campus_lectern_dialogue() -> void:
	if not TechOpsManager.can_unlock_campus_career():
		EventBus.dialogue_started.emit(
			"Campus Universitario Einaudi (Post-Drone)",
			["Le docenze e i laboratori Campus si sbloccano subito dopo aver completato e collaudato il TO-Drone MK1 al Lab Droni di Borgo Po!"],
			[{"text": "Vado a completare il Drone!", "action": "close"}]
		)
		return
	var ainfo: Dictionary = TechOpsManager.CAMPUS_AULE.get(aula_id, {})
	var aname := String(ainfo.get("name", "Aula %d" % aula_id))
	var topic := String(ainfo.get("topic", "Terza Missione Tech"))
	if TechOpsManager.campus_invigilation_active:
		EventBus.dialogue_started.emit(
			aname,
			[
				"Esame scritto in corso in Aula %d (%ds rimanenti)!" % [TechOpsManager.campus_invigilation_aula, int(ceilf(TechOpsManager.campus_invigilation_time_left))],
				"Gira tra i banchi degli studenti in questa aula: appena vedi il foglietto rosso o lo studente che sbircia, avvicinati e premi [E]!"
			],
			[{"text": "Torna a sorvegliare i banchi!", "action": "close"}]
		)
		return

	if TechOpsManager.active_campus_aula != aula_id:
		var act_info: Dictionary = TechOpsManager.CAMPUS_AULE.get(TechOpsManager.active_campus_aula, {})
		EventBus.dialogue_started.emit(
			aname,
			[
				"Questa aula (%s — Tema: %s) è attualmente occupata da un altro corso." % [aname, topic],
				"La tua aula evidenziata per lezione / esame è: ★ %s ★ (cerca il portale illuminato in corridoio)." % String(act_info.get("name", "Aula %d" % TechOpsManager.active_campus_aula))
			],
			[{"text": "Raggiungi l'Aula evidenziata", "action": "close"}]
		)
		return

	if TechOpsManager.scheduled_exam_day > 0:
		if TechOpsManager.is_exam_ready_today():
			EventBus.dialogue_started.emit(
				aname + " · Appello d'Esame",
				[
					"Gli studenti hanno studiato la tua invenzione (%s) e sono pronti in Aula %d!" % [
						String(TechOpsManager.CAMPUS_INVENTIONS.get(TechOpsManager.active_campus_showcase, {}).get("title", "Prototipo Tech")),
						aula_id
					],
					"Regole Esame (40s): sorveglia le file tra i 6 banchi! Ogni copiatore bloccato con [E] assegna bonus Punti Scienza e +1 Collegamento Uni."
				],
				[
					{"text": "📝 Avvia Esame Ufficiale & Sorveglia Aula %d!" % aula_id, "action": "campus_exam_start_%d" % aula_id},
					{"text": "Preparati prima (Chiudi)", "action": "close"}
				]
			)
			return
		var cur_d := CalendarSystem.current_day if is_instance_valid(CalendarSystem) else 1
		var wait_d := maxi(1, TechOpsManager.scheduled_exam_day - cur_d)
		EventBus.dialogue_started.emit(
			aname,
			[
				"Hai già tenuto lezione su %s!" % topic,
				"L'appello d'esame si aprirà tra %d giorni in gioco (Giorno %d). Puoi continuare le attività in città o riposare in casa." % [wait_d, TechOpsManager.scheduled_exam_day]
			],
			[{"text": "Inteso, a presto!", "action": "close"}]
		)
		return

	var lines := [
		"%s — Corso: %s | 🧪 Punti Scienza attuali: %d SP." % [aname, topic, TechOpsManager.science_points],
		"Scegli quale delle tue invenzioni reali proiettare e dimostrare agli studenti in aula (+🧪 Punti Scienza, +🔬 RC e prenotazione esame tra 2 giorni!):"
	]
	var choices: Array = []
	for idef in TechOpsManager.get_available_inventions():
		var inv_id := String(idef.get("id", "inv_webforge"))
		choices.append({
			"text": "🔬 Dimostra %s (+%d 🧪 SP · +%d 🔬 RC · +€ %.0f)" % [
				String(idef.get("title", inv_id)),
				int(idef.get("sp", 10)),
				int(idef.get("rc", 4)),
				float(idef.get("eur", 120.0))
			],
			"action": "campus_lecture_%d_%s" % [aula_id, inv_id]
		})
	choices.append({"text": "Rimanda lezione", "action": "close"})
	EventBus.dialogue_started.emit("Cattedra " + aname, lines, choices)

func _open_campus_networking_dialogue() -> void:
	if not TechOpsManager.can_unlock_campus_career():
		EventBus.dialogue_started.emit(
			"Sportello Rettorato Campus Einaudi",
			["Questo sportello Spin-Off & Networking accademico apre dopo aver completato e collaudato il TO-Drone MK1!"],
			[{"text": "Chiudi", "action": "close"}]
		)
		return
	var lines := [
		"Sportello Rettorato & Terza Missione Campus Einaudi — 🧪 %d Punti Scienza | 🤝 %d Connessioni Accademiche." % [TechOpsManager.science_points, TechOpsManager.uni_connections],
		"Rendita passiva Campus attiva: +€ %.0f / giorno & +%d 🧪 SP / giorno. I Punti Scienza e le Connessioni sbloccano i Tier 3 & 4 di TorinoTech!" % [
			TechOpsManager.get_campus_daily_revenue(),
			TechOpsManager.get_campus_daily_sp()
		]
	]
	var choices: Array = []
	for pid in TechOpsManager.CAMPUS_NETWORKING_ORDER:
		if pid in TechOpsManager.campus_networking_unlocked:
			continue
		var pdef: Dictionary = TechOpsManager.CAMPUS_NETWORKING_PROJECTS[pid]
		choices.append({
			"text": "🤝 %s (€ %.0f · Req %d Conn & %d SP)" % [
				String(pdef.get("title", pid)),
				float(pdef.get("cost_eur", 350.0)),
				int(pdef.get("req_conn", 1)),
				int(pdef.get("req_sp", 15))
			],
			"action": "campus_net_" + pid
		})
	choices.append({"text": "Chiudi Sportello", "action": "close"})
	EventBus.dialogue_started.emit("Networking Universitario & Spin-Off", lines, choices)

func _open_campus_dean_dialogue() -> void:
	var intro := "Siamo in attesa del tuo primo collaudo sul campo: completa prima il TO-Drone MK1 al Lab Droni, poi torna qui per mostrare le invenzioni e sbloccare Tier 3 & Spin-Off!" if not TechOpsManager.can_unlock_campus_career() else (
		"1) Raggiungi l'Aula evidenziata (%s) e mostra dal vivo le tue invenzioni agli studenti per guadagnare 🧪 Punti Scienza.\n" % String(TechOpsManager.CAMPUS_AULE.get(TechOpsManager.active_campus_aula, {}).get("short", "Aula 1")) +
		"2) Dopo 2 giorni torna in Aula per l'Esame: cammina tra i banchi e ferma con [E] gli studenti che copiano col telefono!"
	)
	var lines := [
		"Benvenuto al Campus Universitario Einaudi! Sono la Prof.ssa Giulia Marchetti, delegata alla Terza Missione Tech.",
		intro
	]
	EventBus.dialogue_started.emit("Prof.ssa Giulia Marchetti (Campus Einaudi)", lines, [
		{"text": "Ottimo Professoressa, a presto!", "action": "close"}
	])

func _open_harvester_pad_dialogue() -> void:
	if not TechOpsManager.can_unlock_takeaway_and_farm():
		EventBus.dialogue_started.emit("Campo Grano OGR (Post-Drone)", ["Questo lotto agricolo si sblocca dopo il collaudo del TO-Drone MK1!"], [{"text": "Chiudi", "action": "close"}])
		return
	if TechOpsManager.is_timed_project_active("proj_harvester"):
		var rem_h := int(TechOpsManager.active_timed_jobs["proj_harvester"].get("remaining_mins", 0))
		EventBus.dialogue_started.emit(
			"Cantiere Trebbiatrice Campo Grano",
			["Costruzione automatica della Trebbiatrice in corso (%d minuti di gioco rimanenti · ~%0.1fh)." % [rem_h, float(rem_h) / 60.0]],
			[{"text": "Tornerò a controllare più tardi!", "action": "close"}]
		)
		return
	if not TechOpsManager.wheat_harvester_built:
		TechOpsManager.set_tracked_sub_project("proj_harvester")
		var lines := [
			"Piazzola Trebbiatrice Campo Grano OGR — Capacità campo: 100 Grano ogni 24h.",
			"Per sviluppare l'impianto automatico (4h di cantiere) servono: 4 Alluminio, 4 Rame, 3 Circuiti, 10 RC, € 850 + Sensore Agro (da Viale OGR) + Ingranaggi Titanio (da Ing. Ferrero Miniera).",
			TechOpsManager.get_persistent_sub_objective_guidance("proj_harvester")
		]
		var choices := [
			{"text": "🔧 Avvia Cantiere Trebbiatrice Grano (4h · Metalli + RC + Ricambi + €850)", "action": "timed_proj_proj_harvester"},
			{"text": "Chiudi", "action": "close"}
		]
		EventBus.dialogue_started.emit("Progetto Trebbiatrice Automatica OGR", lines, choices)
		return

	if not TechOpsManager.drone_wheat_route_built:
		TechOpsManager.set_tracked_sub_project("proj_drone_wheat")
	var lines_op := [
		"Trebbiatrice Grano OGR Operativa! Grano nel Silo: %.0f / %.0f." % [TechOpsManager.field_silo_grain, TechOpsManager.WHEAT_SILO_MAX],
		"Rotta Aerea TO-Drone (Campo -> Pizzeria d'Asporto): %s." % ("ATTIVA ✔" if TechOpsManager.drone_wheat_route_built else TechOpsManager.get_persistent_sub_objective_guidance("proj_drone_wheat"))
	]
	var ch_op: Array = []
	if TechOpsManager.field_silo_grain >= 1.0 and TechOpsManager.carried_grain < TechOpsManager.CARRIED_GRAIN_MAX:
		ch_op.append({"text": "🌾 Preleva Farina dal Silo nello zaino", "action": "wheat_collect_silo"})
	if not TechOpsManager.drone_wheat_route_built:
		ch_op.append({"text": "🚁 Avvia Rotta Aerea Drone -> Pizzeria (3h · Centralina Bellini + Drone [3] + 2 Compositi + 10 RC + €600)", "action": "timed_proj_proj_drone_wheat"})
	ch_op.append({"text": "Chiudi", "action": "close"})
	EventBus.dialogue_started.emit("Silo & Logistica Campo Grano OGR", lines_op, ch_op)

func _open_takeaway_dialogue() -> void:
	if not TechOpsManager.can_unlock_takeaway_and_farm():
		EventBus.dialogue_started.emit(
			"Locale in Ristrutturazione Oltre-Po",
			["Questa Pizzeria d'Asporto sarà disponibile all'acquisto (€ 20.000) subito dopo aver completato e collaudato il TO-Drone MK1 al Lab Droni!"],
			[{"text": "Tornerò dopo il Drone!", "action": "close"}]
		)
		return
	if not TechOpsManager.takeaway_owned:
		var lines_buy := [
			"Locale Commerciale Pizzeria d'Asporto Oltre-Po (tra Campus Einaudi e la Mole Antonelliana).",
			"Investimento immobile & attrezzatura forno: € 20.000,00. Rendita passiva oraria in-game: € 24/h (Chef Lorenzo) fino a € 45/h (Mario Esposito), raddoppiabile fino a 2.0x con Fama 200!"
		]
		EventBus.dialogue_started.emit("Investimento: Pizzeria d'Asporto (€ 20.000)", lines_buy, [
			{"text": "🍕 Acquista Pizzeria d'Asporto Oltre-Po (€ 20.000,00)", "action": "takeaway_buy"},
			{"text": "Torno quando avrò i fondi (€ 20.000)", "action": "close"}
		])
		return

	var fb := TechOpsManager.get_takeaway_fame_breakdown()
	var pizz_name := "Nessuno (Assumere!)"
	if TechOpsManager.takeaway_pizzaiolo_id != "":
		pizz_name = str(TechOpsManager.TAKEAWAY_PIZZAIOLI[TechOpsManager.takeaway_pizzaiolo_id]["name"])
		if TechOpsManager.is_pizzaiolo_on_strike():
			pizz_name += " [IN SCIOPERO!]"
	var lines := [
		"Pizzeria d'Asporto Oltre-Po (TUA PROPRIETÀ) — Pizzaiolo: %s | Ricavo Orario: € %0.2f/h." % [pizz_name, TechOpsManager.get_takeaway_effective_hourly_income()],
		"Scorta Farina: %.0f / %.0f (consumo 80/giorno) | Fama Locale: %d / 200 (x%.2f) [Base %d · Cartelli +%d (%d/4) · Sito +%d · App +%d · Social +%d]." % [
			TechOpsManager.takeaway_grain, TechOpsManager.TAKEAWAY_GRAIN_MAX,
			int(fb["total"]), float(fb["mult"]),
			int(fb["base"]), int(fb["posters"]), int(fb["poster_count"]),
			int(fb["website"]), int(fb["app"]), int(fb["radio"])
		]
	]
	var choices: Array = []
	if TechOpsManager.takeaway_pizzaiolo_id != "" and not TechOpsManager.is_pizzaiolo_on_strike() and TechOpsManager.takeaway_grain >= 0.5:
		choices.append({"text": "🍕 Compra & Mangia Pizza Calda (€ 5,00 · +38 Fame · +16 Energia)", "action": "takeaway_eat_pizza"})
	if TechOpsManager.carried_grain > 0:
		choices.append({"text": "🌾 Scarica +%d Farina dal Campo OGR" % TechOpsManager.carried_grain, "action": "takeaway_deliver_grain"})
	if TechOpsManager.takeaway_pizzaiolo_id != "lorenzo":
		choices.append({"text": "👨‍🍳 Assumi Chef Lorenzo Rizzo (€ 160/g · € 24/h base)", "action": "hire_lorenzo_takeaway"})
	if TechOpsManager.takeaway_pizzaiolo_id != "mario":
		choices.append({"text": "★ Ingaggia Mario Esposito da Via Po (€ 400/g · € 45/h base)", "action": "hire_mario_takeaway"})
	if not TechOpsManager.takeaway_website_done and not TechOpsManager.is_timed_project_active("proj_takeaway_web"):
		choices.append({"text": "🌐 Sviluppa Sito Web Asporto (3h · +20 Fama Fissa · € 350 + 6 RC)", "action": "timed_proj_proj_takeaway_web"})
	if not TechOpsManager.takeaway_app_done and not TechOpsManager.is_timed_project_active("proj_takeaway_app"):
		choices.append({"text": "🛵 Sviluppa App Delivery & Rider Scooter (5h · +30 Fama Fissa · Modem Elena/Poste + € 900)", "action": "timed_proj_proj_takeaway_app"})
	if not TechOpsManager.takeaway_radio_done and not TechOpsManager.is_timed_project_active("proj_takeaway_radio"):
		choices.append({"text": "📻 Campagna Social & Radio Torino (4h · +30 Fama Fissa · € 650 + 8 RC)", "action": "timed_proj_proj_takeaway_radio"})
	choices.append({"text": "Chiudi Gestione", "action": "close"})
	EventBus.dialogue_started.emit("Gestione Pizzeria d'Asporto Oltre-Po", lines, choices)

func _open_billboard_dialogue() -> void:
	var active := TechOpsManager.is_billboard_active(billboard_id)
	if active:
		var cur_d := CalendarSystem.current_day if is_instance_valid(CalendarSystem) else 1
		var rem_d := maxi(1, int(TechOpsManager.billboard_expiry_days.get(billboard_id, cur_d)) - cur_d)
		EventBus.dialogue_started.emit(
			station_title if station_title != "" else "Cartellone Pubblicitario",
			["Manifesto Pizzeria d'Asporto attivo (+5 Fama)! Scade tra %d giorni." % rem_d],
			[{"text": "Ottimo!", "action": "close"}]
		)
		return
	EventBus.dialogue_started.emit(
		station_title if station_title != "" else "Postazione Cartellone Pubblicitario",
		[
			"Affiggi un cartellone pubblicitario per la tua Pizzeria d'Asporto Oltre-Po.",
			"Bonus Fama: +5 Fama per 3 giorni in-game (costo stampa & tassa affissione: € 45)."
		],
		[
			{"text": "📢 Affiggi Cartellone (+5 Fama · 3 giorni · € 45)", "action": "billboard_place_" + billboard_id},
			{"text": "Annulla", "action": "close"}
		]
	)

func _open_ogr_pavilion_dialogue() -> void:
	var pdef: Dictionary = TechOpsManager.OGR_PAVILION_PROJECTS.get(node_id, {})
	var ptitle: String = str(pdef.get("title", station_title))
	var pcost: float = float(pdef.get("cost_eur", 50000.0))
	var pdesc: String = str(pdef.get("desc", ""))
	if not TechOpsManager.are_all_ogr_pavilions_unlocked():
		EventBus.dialogue_started.emit(
			ptitle,
			[
				"Questo Padiglione Speciale OGR si sblocca dopo aver acquistato la Pizzeria d'Asporto Oltre-Po (€ 20.000) e aver sbloccato tutte e 3 le Skill del Rettorato al Campus Universitario Einaudi (%d/3 attive)!" % TechOpsManager.campus_networking_unlocked.size()
			],
			[{"text": "Tornerò appena completati i requisiti!", "action": "close"}]
		)
		return
	var unlocked: bool = TechOpsManager.is_ogr_project_unlocked(node_id)
	var lines := [
		"%s — Costo d'entrata: € %.0f | Stato: %s." % [ptitle, pcost, ("SBLOCCATO & ATTIVO ✔" if unlocked else "DISPONIBILE PER L'INGRESSO")],
		pdesc
	]
	var choices: Array = []
	if not unlocked:
		choices.append({"text": "🏛 Sblocca %s (€ %.0f)" % [ptitle, pcost], "action": "unlock_ogr_proj_" + node_id})
	elif node_id == "ogr_proj_auto":
		choices.append({"text": "🛣 Viaggia subito nella Città Direzionale (Mappa 2)", "action": "travel_map2_tunnel"})
	choices.append({"text": "Chiudi", "action": "close"})
	EventBus.dialogue_started.emit(str(pdef.get("pod_label", ptitle)), lines, choices)

func _use_city_elevator() -> void:
	if not is_instance_valid(GameManager.player_node):
		return
	if node_id == "up":
		if is_instance_valid(TechOpsManager) and (TechOpsManager.active_vehicle in ["bike", "scooter"]) and GameManager.player_node.has_method("dismount_and_park_bike"):
			GameManager.player_node.call("dismount_and_park_bike")
		GameManager.player_node.global_position = TechOpsManager.CITY_ORIGIN + Vector3(-16.2, 8.28, -14.0)
		GameManager.player_node.rotation.y = -PI * 0.5
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_success()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"🛗 Ascensore · Ufficio Panoramico",
				"Sei salito all'Ufficio Panoramico con vetrate sulla Città Direzionale!",
				"info"
			)
	else:
		GameManager.player_node.global_position = TechOpsManager.CITY_ORIGIN + Vector3(-11.4, 0.25, -14.0)
		GameManager.player_node.rotation.y = -PI * 0.5
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_click()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"🛗 Ascensore · Piano Strada",
				"Sei sceso nell'atrio del grattacielo vicino al Garage e a Corso Metropolitano.",
				"info"
			)

func _open_city_garage_dialogue() -> void:
	var lines := [
		"Garage Sperimentale Auto a Guida Autonoma (Retro Palazzo Ufficio · Città Direzionale).",
		"Il prototipo TO-Autonomous EV con sensori LiDAR ciano esce direttamente da questa rampa sul retro dell'Ufficio e percorre autonomamente le vie e gli incroci della Città!"
	]
	EventBus.dialogue_started.emit("Garage Auto a Guida Autonoma", lines, [
		{"text": "Ottimo, controllo la viabilità in città!", "action": "close"}
	])

func _open_moto_dealer_dialogue() -> void:
	var owned: bool = TechOpsManager.has_vehicle("scooter")
	var lines: Array = []
	var choices: Array = []
	if not owned:
		lines = [
			"Benvenuto da MotoShop GT, il concessionario ufficiale della Città Direzionale!",
			"Qui trovi il nuovo Scooter Nero GT (€ 15.000): guida fluida in prima persona con cupolino nero fumé, strumentazione digitale e serbatoio da 12 L (ricorda: con lo scooter non si salta e quando scende la riserva fai benzina al TO-Oil & 7/11!)."
		]
		choices.append({"text": "🛵 Acquista Scooter Nero GT (€ 15.000)", "action": "moto_buy_scooter"})
	else:
		lines = [
			"Bentornato da MotoShop GT! Il tuo Scooter Nero GT ha %.1f / %.0f L di carburante (%.0f%%)." % [
				TechOpsManager.scooter_fuel_liters, TechOpsManager.SCOOTER_FUEL_MAX_LITERS, TechOpsManager.get_scooter_fuel_pct()
			],
			"Per fare benzina guida fino alla Stazione TO-Oil 24h in Viale Industria Est, scendi accanto alle colonnine [F]/[E], prendi la pistola, eroga quanto desideri sullo scooter e poi paga dentro al 7/11 entro 2 minuti!"
		]
	choices.append({"text": "Chiudi", "action": "close"})
	EventBus.dialogue_started.emit("Diego · Concessionaria MotoShop GT", lines, choices)

func _open_seven_eleven_cashier_dialogue() -> void:
	var due: float = snappedf(TechOpsManager.unpaid_fuel_eur, 0.01)
	var liters: float = snappedf(TechOpsManager.unpaid_fuel_liters, 0.02)
	var secs: int = int(ceilf(TechOpsManager.fuel_payment_timer))
	var lines: Array = []
	var choices: Array = []
	if due > 0.01:
		lines = [
			"Benvenuto al TO-Seven 24h (7/11)!",
			"Risulta un rifornimento aperto di %.2f L per € %0.2f (€ %.2f/L). Tempo residuo prima della multa municipale da € %.0f: %d secondi!" % [
				liters, due, TechOpsManager.FUEL_PRICE_PER_LITER, TechOpsManager.FUEL_FINE_AMOUNT, maxi(0, secs)
			]
		]
		choices.append({"text": "💳 Paga Subito Benzina (€ %0.2f)" % due, "action": "seven_pay_fuel"})
	else:
		lines = [
			"Benvenuto al Market TO-Seven 24h (7/11) · Stazione Benzina TO-Oil!",
			"Aperto 24 ore su 24: nessuna pompa da saldare al momento. Puoi anche fare la spesa tra snack e bevande energizzanti!"
		]
	if TechOpsManager.has_fuel_nozzle_in_hand:
		choices.append({"text": "⛽ Riaggancia Pistola Carburante", "action": "seven_hangup_nozzle"})
	choices.append({"text": "🛒 Apri Market 7/11 (Caffè, Bibite & Snack)", "action": "open_seven_eleven_shop"})
	choices.append({"text": "Chiudi", "action": "close"})
	EventBus.dialogue_started.emit("Cassa TO-Seven 24h (7/11)", lines, choices)

func _use_city_apartment_elevator() -> void:
	if not is_instance_valid(GameManager.player_node):
		return
	if node_id == "up":
		if is_instance_valid(TechOpsManager) and (TechOpsManager.active_vehicle in ["bike", "scooter"]) and GameManager.player_node.has_method("dismount_and_park_bike"):
			GameManager.player_node.call("dismount_and_park_bike")
		GameManager.player_node.global_position = TechOpsManager.CITY_ORIGIN + Vector3(29.2, 12.28, -14.5)
		GameManager.player_node.rotation.y = PI * 0.5
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_success()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"🛗 Residenza Direzionale · 5° Piano Alto",
				"Benvenuto nel tuo Loft Panoramico al 5° piano con vista sulla Città 2!",
				"info"
			)
	else:
		GameManager.player_node.global_position = TechOpsManager.CITY_ORIGIN + Vector3(29.2, 0.25, -14.5)

		GameManager.player_node.rotation.y = PI * 0.5
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_click()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"🛗 Residenza Direzionale · Piano Strada",
				"Sei sceso nell'atrio del grattacielo davanti a Via Direzionale.",
				"info"
			)

func _open_closed_gym_dialogue() -> void:
	EventBus.dialogue_started.emit("Palestra Iron Gym", [
		"Palestra Iron Gym — Area Fitness & Pesistica (Città Direzionale).",
		"Attualmente CHIUSA per lavori di allestimento interni: presto apriranno gli abbonamenti e gli allenamenti Stamina/Energia in un prossimo aggiornamento!"
	], [
		{"text": "Capito, esploro il resto della Città!", "action": "close"}
	])

func _refresh_visuals() -> void:
	if not is_instance_valid(TechOpsManager):
		return
	if station_type == "takeaway_counter":
		var bcn := get_node_or_null("Beacon") as Node3D
		if bcn:
			bcn.visible = TechOpsManager.drone_built and not TechOpsManager.takeaway_owned
	if station_type == "extraction_node":
		_sync_crystal_clusters()
		return
	var vnode := _resolve_visual_node()
	if not is_instance_valid(vnode):
		return
	match station_type:
		"pickaxe_pickup":
			var rack_pick := vnode.get_node_or_null("RackPickaxeMesh") as Node3D
			if rack_pick:
				rack_pick.visible = not TechOpsManager.is_pickaxe_equipped()
		"scythe_pickup":
			vnode.visible = not TechOpsManager.is_scythe_equipped()
		"wheat_harvester_pad":
			var built_h := TechOpsManager.wheat_harvester_built
			vnode.visible = built_h
			var g_h := get_node_or_null(ghost_root_path) as Node3D if not ghost_root_path.is_empty() else (get_node_or_null("GhostRoot") as Node3D)
			if g_h:
				g_h.visible = not built_h
		"takeaway_billboard":
			vnode.visible = TechOpsManager.is_billboard_active(billboard_id)
		"robot_pad":
			var built := TechOpsManager.is_robot_built(robot_slot)
			vnode.visible = built
			var ghost := get_node_or_null(ghost_root_path) as Node3D if not ghost_root_path.is_empty() else (get_node_or_null("GhostRoot") as Node3D)
			if ghost:
				ghost.visible = not built
		"drone_bench":
			var step := TechOpsManager.drone_assembly_step
			for i in range(1, 7):
				var part := vnode.get_node_or_null("Part%d" % i) as Node3D
				if part:
					part.visible = (step >= i) and not TechOpsManager.drone_built
		"drone_helipad":
			vnode.visible = TechOpsManager.drone_built or TechOpsManager.drone_assembly_step >= 6
		"poste_van_bay":
			var pstep := TechOpsManager.poste_van_step
			for pi in range(1, 7):
				var ppart := vnode.get_node_or_null("Part%d" % pi) as Node3D
				if ppart:
					ppart.visible = (pstep >= pi)
			var ghost_van := get_node_or_null(ghost_root_path) as Node3D if not ghost_root_path.is_empty() else (get_node_or_null("GhostRoot") as Node3D)
			if ghost_van:
				ghost_van.visible = not TechOpsManager.poste_van_built
		"ogr_pavilion_project":
			var unl_p := TechOpsManager.is_ogr_project_unlocked(node_id)
			vnode.visible = true
			var g_p := get_node_or_null(ghost_root_path) as Node3D if not ghost_root_path.is_empty() else (get_node_or_null("GhostRoot") as Node3D)
			if g_p:
				g_p.visible = not unl_p
		"vehicle":
			if vehicle_id in ["bike", "scooter"]:
				var mounted := (TechOpsManager.active_vehicle == vehicle_id)
				visible = not mounted
				collision_layer = 0 if mounted else _stored_col_layer
		"fuel_pump":
			var hol := vnode.get_node_or_null("HolsteredNozzle") as Node3D
			if hol:
				hol.visible = not (TechOpsManager.has_fuel_nozzle_in_hand and TechOpsManager.active_fuel_pump_id == node_id)
