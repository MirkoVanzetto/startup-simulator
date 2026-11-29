extends Node
## Multi-screen capture utility for Visual QA (fast cadence for Mesa llvmpipe)
## Covers: Borgo San Carlo, Parco Valentino Ovest, Viale Est, Borgo Valdocco,
## Mercato Nord / OGR / Poste, Borgo Po / Viale Lungo Po / Molo sul Po / Incubatore / Lab Droni,
## Officina Bellini 3D Holograms vs Installed Hardware, MakeHuman CC0 NPCs + light PBR,
## Pizzeria oven CPUParticles3D smoke, SideJob HUD + Beacon, WorldMap 19 POIs,
## TO-OS Conoscenza R&D & WebForge 5.0.

var frame_count: int = 0
var player = null

func _cap(filename: String, label: String) -> void:
	var image = get_viewport().get_texture().get_image()
	if image:
		image.save_png("/home/antigravity/" + filename)
		print("✔ " + label + " (" + filename + ")")

func _set_cam(pos: Vector3, rot_deg: Vector3, neck_deg: Vector3) -> void:
	if player:
		player.global_position = pos
		player.rotation_degrees = rot_deg
		var neck = player.get_node_or_null("Neck")
		if neck:
			neck.rotation_degrees = neck_deg

func _look_at_flat(from_pos: Vector3, target_pos: Vector3, pitch_deg: float = -6.0) -> void:
	var dir := target_pos - from_pos
	dir.y = 0.0
	if dir.length_squared() < 0.01:
		_set_cam(from_pos, Vector3.ZERO, Vector3(pitch_deg, 0, 0))
		return
	var yaw_rad := atan2(-dir.x, -dir.z)
	_set_cam(from_pos, Vector3(0, rad_to_deg(yaw_rad), 0), Vector3(pitch_deg, 0, 0))

func _process(_delta: float) -> void:
	frame_count += 1

	if "--v16-only" in OS.get_cmdline_user_args():
		_process_v16_only()
		return
	if "--v16-part2" in OS.get_cmdline_user_args():
		_process_v16_part2()
		return
	if "--v17-visual" in OS.get_cmdline_user_args():
		_process_v17_visual()
		return
	if "--v24-visual" in OS.get_cmdline_user_args():
		_process_v24_visual()
		return
	if "--press-kit" in OS.get_cmdline_user_args():
		_process_press_kit()
		return

	if frame_count == 4:
		var menu = get_tree().root.find_child("MainMenu", true, false)
		if menu:
			menu.visible = false
		GameManager.start_new_game()

		GameManager.studio_upgrades_installed.append("monitor_upgrade")
		GameManager.studio_upgrades_installed.append("plant_aloe")
		GameManager.studio_upgrades_installed.append("server_rack_upgrade")
		ServerRackManager.unlock_server_rack()
		GameManager.company_tier = 2
		GameManager.reputation_points = 110
		EconomyManager.balance = 4500.0
		EmployeeManager.hire_employee("emp_luca")

		var studio_mgr = get_tree().root.find_child("Studio", true, false)
		if studio_mgr and studio_mgr.has_method("update_installed_upgrades"):
			studio_mgr.update_installed_upgrades()
			studio_mgr.update_employee_workstation()

		player = get_tree().root.find_child("PlayerCharacter", true, false)
		_set_cam(Vector3(2.1, 0.12, 1.45), Vector3(0, 44, 0), Vector3(-11, 0, 0))

	if frame_count == 10:
		_cap("startup_simulator_studio_3d.png", "Studio 3D Interior")
		_set_cam(Vector3(0.0, 1.45, 7.2), Vector3(0, 0, 0), Vector3(-2, 0, 0))

	if frame_count == 16:
		_cap("startup_simulator_studio_facade.png", "Studio Front Door Facade")
		_set_cam(Vector3(0.0, 0.16, 5.0), Vector3(0, 180, 0), Vector3(-4, 0, 0))

	if frame_count == 22:
		_cap("startup_simulator_street_3d.png", "Via del Borgo San Carlo")
		_set_cam(Vector3(-2.6, 0.25, 13.8), Vector3(0, -148, 0), Vector3(-6, 0, 0))

	if frame_count == 28:
		_cap("startup_simulator_piazza_san_carlo.png", "Piazza San Carlo & Bacheca Lavori")
		_look_at_flat(Vector3(-48.5, 0.35, 36.4), Vector3(-40.5, 0.0, 21.0), -6.0)

	if frame_count == 34:
		_cap("startup_simulator_parco_valentino.png", "Parco Valentino Ovest (Laghetto & Gazebo)")
		_look_at_flat(Vector3(56.5, 0.35, 30.2), Vector3(37.5, 0.0, 22.8), -3.5)

	if frame_count == 40:
		_cap("startup_simulator_east_road.png", "East Road & Archway to Borgo Valdocco")
		_set_cam(Vector3(62.2, 1.85, 27.5), Vector3(0, -86, 0), Vector3(-6, 0, 0))

	if frame_count == 46:
		_cap("startup_simulator_valdocco_plaza.png", "Borgo Valdocco Plaza & Officina Exterior")
		_set_cam(Vector3(78.6, 1.25, 15.6), Vector3(0, 2, 0), Vector3(-5, 0, 0))

	if frame_count == 52:
		_cap("startup_simulator_mercato_ogr.png", "Mercato Nord, Poste & OGR Facade")
		# OGR Gate Locked shot BEFORE unlocking Via Po & Officina Bellini
		_look_at_flat(Vector3(90.5, 0.08, 3.65), Vector3(96.3, 1.5, 2.75), -2.0)

	if frame_count == 58:
		_cap("startup_simulator_ogr_locked_gate.png", "OGR Locked Physical Gate Barrier")
		# Officina Bellini Stage 1: Accept + 4/4 Scouting complete -> CYAN 3D Hologram Blueprints Ready!
		ContractManager.accept_factory_commission()
		for zid in ContractManager.FACTORY_SCOUT_ZONES:
			ContractManager.scout_factory_zone(zid, zid)
		_set_cam(Vector3(80.8, 1.75, 29.6), Vector3(0, -74, 0), Vector3(-8, 0, 0))

	if frame_count == 64:
		_cap("startup_simulator_factory_holograms.png", "Officina Bellini 3D Cyan Hologram Blueprints (Before Install)")
		# Officina Bellini Stage 2: Install solid hardware replacing holograms
		ShopManager.buy_hardware("hw_wifi_router", 1)
		ShopManager.buy_hardware("hw_server_tower", 1)
		ShopManager.buy_hardware("hw_workstation_pc", 2)
		ContractManager.mount_factory_wifi_hardware()
		ContractManager.install_factory_server()
		ContractManager.install_factory_pcs()
		_set_cam(Vector3(80.8, 1.75, 29.6), Vector3(0, -74, 0), Vector3(-8, 0, 0))

	if frame_count == 70:
		_cap("startup_simulator_factory_interior.png", "Officina Bellini Interior & Hardware Installed")
		# Complete all 4 initial missions so OGR physical gate & Conoscenza R&D unlock!
		ContractManager.advance_tutorial_to_in_progress()
		ContractManager.complete_tutorial_contract()
		ContractManager.advance_contract_to_in_progress("caffe_san_carlo")
		ContractManager.complete_story_contract("caffe_san_carlo")
		ContractManager.advance_contract_to_in_progress("elettronica_to")
		ContractManager.complete_story_contract("elettronica_to")
		ContractManager.complete_factory_wifi_netshield()
		ContractManager.mark_contract_built("factory_bellini_web", {"score": 98})
		ContractManager.complete_marketplace_contract("factory_bellini_web")
		# Inside Unlocked OGR Tech Hub Torino (27.5m x 24.5m hall, Bay 01, Closed Pods, Coworkers & Ing. Andrea Viale)
		_look_at_flat(Vector3(97.8, 0.08, 1.8), Vector3(111.0, 1.5, 3.4), -2.5)

	if frame_count == 78:
		_cap("startup_simulator_ogr_hall_3d.png", "OGR Tech Hub Unlocked Interior & Bay 01")
		# MakeHuman Character Closeup: Ing. Andrea Viale inside sunlit OGR hall
		_look_at_flat(Vector3(103.35, -0.14, 2.52), Vector3(104.8, 1.45, 2.2), -5.0)

	if frame_count == 85:
		_cap("startup_simulator_character_closeup.png", "MakeHuman CC0 NPC & Light PBR Closeup (Ing. Andrea Viale)")
		# Pizzeria Da Mario interior: domed wood-fired brick oven with CPUParticles3D smoke & Mario MakeHuman rig
		_look_at_flat(Vector3(-0.65, 0.06, 27.95), Vector3(1.55, 1.48, 32.65), -1.0)

	if frame_count == 93:
		_cap("startup_simulator_pizzeria_3d.png", "Pizzeria Da Mario Interior (Oven CPUParticles3D Smoke)")
		# Alimentari Rosa interior: loaded jar/fruit shelves, crates, kraft bags & tile_bw floor
		_look_at_flat(Vector3(5.95, 0.05, 7.8), Vector3(10.2, 0.95, 7.8), -10.0)

	if frame_count == 100:
		_cap("startup_simulator_alimentari_3d.png", "Alimentari Rosa Interior (Shelves, Crates & B/W Tiles)")
		# Borgo Po / Viale Lungo Po / Molo sul Po / Fiume Po panoramic view
		_look_at_flat(Vector3(11.8, 0.90, 61.6), Vector3(17.8, 0.15, 69.2), -7.0)

	if frame_count == 107:
		_cap("startup_simulator_borgopo_3d.png", "Borgo Po, Viale Lungo Po, Lab Droni & Molo sul Fiume Po")
		# Night Sky & Streetlamps across Borgo San Carlo (22:30 starry Torino night + moon)
		var dnc = get_tree().root.find_child("DayNightController", true, false)
		if dnc:
			dnc.set_debug_hour(22.5)
		_look_at_flat(Vector3(2.8, 0.08, 25.5), Vector3(-5.0, 2.0, 8.0), 11.5)

	if frame_count == 114:
		_cap("startup_simulator_night_3d.png", "Borgo San Carlo Night Cycle (22:30 Stars, Moon & Streetlamps)")
		var dnc = get_tree().root.find_child("DayNightController", true, false)
		if dnc:
			dnc.clear_debug_hour()
		# Active SideJob HUD + BachecaSanCarlo + glowing 3D Beacon
		SideJobManager.start_job("volantinaggio")
		SideJobManager.active_job["targets"][0] = "mailbox_sancarlo_est"
		SideJobManager._sync_active_waypoint()
		EventBus.side_job_started.emit("volantinaggio", SideJobManager.active_job.duplicate(true))
		_look_at_flat(Vector3(6.8, 1.45, 24.8), Vector3(8.5, 0.85, 16.5), -6.0)

	if frame_count == 121:
		_cap("startup_simulator_sidejob_hud.png", "Active SideJob HUD + Waypoint + 3D Beacon")
		SideJobManager.cancel_active_job()
		# Elettronica TO facing Davide
		_set_cam(Vector3(11.6, 0.1, 20.5), Vector3(0, -90, 0), Vector3(-6, 0, 0))

	if frame_count == 127:
		_cap("startup_simulator_tech_shop_3d.png", "Elettronica TO Interior")
		# Caffe San Carlo facing Elena
		_set_cam(Vector3(-11.8, 0.1, 20.5), Vector3(0, 90, 0), Vector3(-5, 0, 0))

	if frame_count == 133:
		_cap("startup_simulator_cafe_3d.png", "Caffe San Carlo Interior")
		# Forno Bruno facing marble counter, scored loaves, wicker baskets & flour sack
		_look_at_flat(Vector3(-5.80, 0.12, 7.72), Vector3(-9.60, 0.0, 7.82), -10.5)

	if frame_count == 139:
		_cap("startup_simulator_forno_3d.png", "Forno Bruno Interior")
		EventBus.shop_opened.emit("alimentari")

	if frame_count == 145:
		_cap("startup_simulator_shop_menu.png", "Borgo ShopMenu Alimentari (+ Zaino)")
		ShopManager.buy_to_backpack("cafe", "thermos_bicerin")
		ShopManager.buy_to_backpack("edicola", "barretta_tech")
		ShopManager.buy_hardware("hw_wifi_router", 1)
		ShopManager.buy_gadget("elettronica_componenti", "gadget_scarpe_pro")
		ShopManager.buy_gadget("elettronica_componenti", "gadget_scanner_wifi")
		var inv = get_tree().root.find_child("InventoryMenu", true, false)
		if inv:
			inv.open_inventory()

	if frame_count == 151:
		_cap("startup_simulator_inventory.png", "Zaino & Dotazioni Startup [Tab]")
		var inv = get_tree().root.find_child("InventoryMenu", true, false)
		if inv:
			inv.visible = false
		_set_cam(Vector3(15.5, 1.85, 28.0), Vector3(0, -90, 0), Vector3(-5, 0, 0))
		var wmap = get_tree().root.find_child("WorldMapMenu", true, false)
		if wmap:
			wmap.open_map()
			wmap._set_view("all")
			wmap.select_poi("miniera_alpina")

	if frame_count == 157:
		_cap("startup_simulator_world_map.png", "World Map All 20 POIs (Miniera Alpina, Parco, San Carlo, Valdocco, OGR, Borgo Po)")
		var wmap = get_tree().root.find_child("WorldMapMenu", true, false)
		if wmap:
			wmap.close_map()
		EventBus.shop_opened.emit("elettronica_componenti")

	if frame_count == 163:
		_cap("startup_simulator_shop_hardware.png", "Borgo Hardware Component ShopMenu")
		EconomyManager.balance = 6000.0
		GameManager.reputation_points = 120
		KnowledgeManager.study("web_architecture")
		KnowledgeManager.study("cloud_devops")
		ContractManager.discover_new_lead(false)
		ContractManager.discover_new_lead(false)
		UpgradeManager.add_stars(4, "")
		EventBus.computer_opened.emit()

	if frame_count == 169:
		_cap("startup_simulator_to_os_desktop.png", "TO-OS 26.4 Desktop Workspace & 11-App Grid")
		var comp = get_tree().root.find_child("ComputerScreen", true, false)
		if comp:
			UpgradeManager.purchase("agility")
			comp.open_app("upgrades")

	if frame_count == 175:
		_cap("startup_simulator_upgrades.png", "TO-OS Potenziamenti ★ Skill Tree")
		var comp = get_tree().root.find_child("ComputerScreen", true, false)
		if comp:
			comp.open_app("knowledge")

	if frame_count == 181:
		_cap("startup_simulator_knowledge.png", "TO-OS Conoscenza R&D Unlocked (4 Tracks)")
		var comp = get_tree().root.find_child("ComputerScreen", true, false)
		if comp:
			comp.open_app("ogr")

	if frame_count == 187:
		_cap("startup_simulator_ogr_enterprise.png", "TO-OS OGR Enterprise Tenders")
		var comp = get_tree().root.find_child("ComputerScreen", true, false)
		if comp:
			comp.open_app("freelance")

	if frame_count == 193:
		_cap("startup_simulator_freelance_hub.png", "TO-OS Freelance Hub Cards (+ R&D Specialty)")
		var comp = get_tree().root.find_child("ComputerScreen", true, false)
		if comp:
			comp.open_app("rack")

	if frame_count == 199:
		_cap("startup_simulator_rack_manager.png", "TO-OS Rack Manager (+ Cloud R&D)")
		var comp = get_tree().root.find_child("ComputerScreen", true, false)
		if comp:
			comp.open_app("mail")

	if frame_count == 205:
		_cap("startup_simulator_to_os.png", "TO-OS Mail Over Wallpaper")
		var web_cid := ""
		for mc in ContractManager.marketplace_contracts:
			if mc is Dictionary and str(mc.get("execution_type", "webforge")) == "webforge":
				web_cid = str(mc.get("id", ""))
				ContractManager.accept_marketplace_contract(web_cid)
				break
		if web_cid == "":
			for ec in ContractManager.enterprise_contracts:
				if ec is Dictionary and str(ec.get("execution_type", "webforge")) == "webforge":
					web_cid = str(ec.get("id", ""))
					ContractManager.accept_enterprise_contract(web_cid)
					break
		ContractManager.preferred_webforge_contract_id = web_cid
		EventBus.minigame_started.emit("web_forge")

	if frame_count == 211:
		var wf = get_tree().root.find_child("WebForge", true, false)
		if wf:
			wf.set_grid_layout_mode("bento")
			wf._on_palette_selected(5)
			wf.budget_slider.value = 340.0
			wf._on_component_chosen("header", "header_officina")
			wf._on_component_chosen("hero", "hero_officina")
			wf._on_component_chosen("body", "body_officina")
			wf._on_component_chosen("widget", "widget_officina")
			wf._on_component_chosen("footer", "footer_officina")

	if frame_count == 217:
		_cap("startup_simulator_webforge.png", "WebForge 5.0 Bento Grid & 5-Block Composer")
		EventBus.minigame_started.emit("firewall_router")

	if frame_count == 223:
		_cap("startup_simulator_firewall.png", "NetShield Firewall Router")
		# Chiude tutte le UI modali ed entra in gameplay per catturare pedoni, Miniera Alpina & Drone in volo!
		for ui_name in ["FirewallRouter", "WebForge", "ComputerScreen", "ShopMenu", "InventoryMenu", "WorldMapMenu", "DialogueOverlay"]:
			var unode = get_tree().root.find_child(ui_name, true, false)
			if unode:
				unode.visible = false
		GameManager.change_state(GameManager.GameState.FIRST_PERSON)
		# Popola TechOps (Robot MK1/MK2, Nastro Trasportatore & TO-Drone MK1 in volo attivo!)
		EconomyManager.balance = 40000.0
		TechOpsManager.start_ogr_tech_mission()
		TechOpsManager.add_research_credits(250, "Visual QA")
		for m in TechOpsManager.MATERIAL_ORDER:
			TechOpsManager.materials_storage[m] = 35
		TechOpsManager.research_branch("tech_automation")
		TechOpsManager.research_branch("tech_automation")
		TechOpsManager.research_branch("tech_automation")
		TechOpsManager.research_branch("tech_drone_avionics")
		TechOpsManager.research_branch("tech_drone_avionics")
		TechOpsManager.build_mining_robot(1)
		TechOpsManager.build_mining_robot(2)
		TechOpsManager.unlock_conveyor()
		for _step in range(7):
			TechOpsManager.install_next_drone_step()
		TechOpsManager.start_drone_mission("drone_lidar_survey")
		# Avanza leggermente animazioni città e macchinari
		var city_life = get_tree().root.find_child("CityLifeManager", true, false)
		var yard = get_tree().root.find_child("OGRTechOpsYard", true, false)
		for _k in range(12):
			if city_life:
				city_life._process(0.12)
			if yard:
				yard._process(0.12)
		# Inquadra pedone in Piazza San Carlo (camminata reale su suolo Y=0)
		var ped = get_tree().root.find_child("Pedestrian_Piazza_2", true, false) as Node3D
		if ped:
			var ppos: Vector3 = ped.global_position
			_look_at_flat(ppos + Vector3(3.6, 0.25, 3.6), ppos + Vector3(0.0, 1.05, 0.0), -6.0)
		else:
			_look_at_flat(Vector3(-3.5, 0.25, 22.0), Vector3(-7.5, 1.0, 18.0), -6.0)

	if frame_count == 234:
		_cap("startup_simulator_pedestrians_walk.png", "Walking Pedestrians (MakeHuman Walk Cycle & Grounded)")
		if player:
			player.set_physics_process(false)
		# Vista panoramica elevata da Parco Valentino verso l'arco Nord e tutta la Miniera Alpina con le Alpi
		_look_at_flat(Vector3(-41.5, 5.2, 18.5), Vector3(-46.0, 1.8, -26.0), -11.0)

	if frame_count == 242:
		_cap("startup_simulator_mine_overview.png", "Parco Archway & Miniera Alpina Val di Susa Overview")
		# Galleria Estrattiva 01, carrello minerario sui binari, gru di cava e filoni cristallini
		_look_at_flat(Vector3(-42.2, 0.35, -23.0), Vector3(-46.5, 1.5, -36.5), -3.5)

	if frame_count == 250:
		_cap("startup_simulator_mine_tunnel_veins.png", "Miniera Alpina Galleria 01, MineCart, QuarryCrane & Veins")
		# Zona operativa: FerreroNPC in caschetto, Mining Robot MK1/MK2, Nastro Trasportatore & Raffineria con camino fumante
		_look_at_flat(Vector3(-48.5, 0.55, -10.5), Vector3(-42.5, 1.0, -19.5), -5.5)

	if frame_count == 258:
		_cap("startup_simulator_mine_robots_refinery.png", "Miniera Alpina FerreroNPC, Mining Robots MK1/2, Conveyor & Refinery")
		# Lab Droni Borgo Po: Dr.ssa Chiara Conti & TO-Drone MK1 in volo circolare sopra Piazzola H!
		_look_at_flat(Vector3(23.2, 0.25, 60.4), Vector3(24.0, 2.0, 52.8), 2.5)

	if frame_count == 268:
		_cap("startup_simulator_drone_flight.png", "Borgo Po Lab Droni · Flying TO-Drone MK1 & ChiaraNPC")
		if player:
			player.set_physics_process(true)
		var wmap = get_tree().root.find_child("WorldMapMenu", true, false)
		if wmap:
			wmap.open_map()
			wmap._set_view("miniera")
			wmap.select_poi("miniera_alpina")

	if frame_count == 275:
		_cap("startup_simulator_world_map_miniera.png", "World Map Miniera Alpina District Focus")
		get_tree().quit(0)


func _setup_v16_demo_state() -> void:
	for ui_name in ["FirewallRouter", "WebForge", "ComputerScreen", "ShopMenu", "InventoryMenu", "WorldMapMenu", "DialogueOverlay"]:
		var unode = get_tree().root.find_child(ui_name, true, false)
		if unode:
			unode.visible = false
	GameManager.change_state(GameManager.GameState.FIRST_PERSON)
	EconomyManager.balance = 40000.0
	ContractManager.advance_tutorial_to_in_progress()
	ContractManager.complete_tutorial_contract()
	ContractManager.advance_contract_to_in_progress("caffe_san_carlo")
	ContractManager.complete_story_contract("caffe_san_carlo")
	ContractManager.advance_contract_to_in_progress("elettronica_to")
	ContractManager.complete_story_contract("elettronica_to")
	ContractManager.accept_factory_commission()
	for zid in ContractManager.FACTORY_SCOUT_ZONES:
		ContractManager.scout_factory_zone(zid, zid)
	ShopManager.buy_hardware("hw_wifi_router", 1)
	ShopManager.buy_hardware("hw_server_tower", 1)
	ShopManager.buy_hardware("hw_workstation_pc", 2)
	ContractManager.mount_factory_wifi_hardware()
	ContractManager.complete_factory_wifi_netshield()
	ContractManager.install_factory_server()
	ContractManager.install_factory_pcs()
	ContractManager.mark_contract_built("factory_bellini_web", {"score": 98})
	ContractManager.complete_marketplace_contract("factory_bellini_web")

	TechOpsManager.start_ogr_tech_mission()
	TechOpsManager.add_research_credits(400, "Visual QA")
	for m in TechOpsManager.MATERIAL_ORDER:
		TechOpsManager.materials_storage[m] = 35
	TechOpsManager.research_branch("tech_automation")
	TechOpsManager.research_branch("tech_automation")
	TechOpsManager.research_branch("tech_automation")
	TechOpsManager.research_branch("tech_drone_avionics")
	TechOpsManager.research_branch("tech_drone_avionics")
	TechOpsManager.build_mining_robot(1)
	TechOpsManager.build_mining_robot(2)
	TechOpsManager.unlock_conveyor()
	for _step in range(7):
		TechOpsManager.install_next_drone_step()
	TechOpsManager.start_drone_mission("drone_lidar_survey")
	var dnc = get_tree().root.find_child("DayNightController", true, false)
	if dnc:
		dnc.set_debug_hour(11.5)
	var hud = get_tree().root.find_child("HUD", true, false)
	if hud and hud.get("toast_container"):
		for tc in hud.toast_container.get_children():
			tc.queue_free()
	EventBus.tech_ops_updated.emit()

	var city_life = get_tree().root.find_child("CityLifeManager", true, false)
	var yard = get_tree().root.find_child("OGRTechOpsYard", true, false)
	var heli = get_tree().root.find_child("DroneHelipadStation", true, false)
	for _k in range(18):
		if city_life:
			city_life._process(0.12)
		if yard:
			yard._process(0.12)
		if heli:
			heli._process(0.12)


func _process_v16_only() -> void:
	if frame_count == 3:
		var menu = get_tree().root.find_child("MainMenu", true, false)
		if menu:
			menu.visible = false
		GameManager.start_new_game()
		player = get_tree().root.find_child("PlayerCharacter", true, false)
		_setup_v16_demo_state()
		var ped = get_tree().root.find_child("Pedestrian_Piazza_2", true, false) as Node3D
		if ped:
			var ppos: Vector3 = ped.global_position
			_look_at_flat(ppos + Vector3(3.4, 0.20, 3.4), ppos + Vector3(0.0, 1.05, 0.0), -6.0)
		else:
			_look_at_flat(Vector3(-3.5, 0.20, 22.0), Vector3(-7.5, 1.0, 18.0), -6.0)

	if frame_count == 7:
		_cap("startup_simulator_pedestrians_walk.png", "Walking Pedestrians (MakeHuman Walk Cycle & Grounded)")
		if player:
			player.set_physics_process(false)
		_look_at_flat(Vector3(-41.5, 5.2, 18.5), Vector3(-46.0, 1.8, -26.0), -11.0)

	if frame_count == 11:
		_cap("startup_simulator_mine_overview.png", "Parco Archway & Miniera Alpina Val di Susa Overview")
		_look_at_flat(Vector3(-42.2, 0.35, -23.0), Vector3(-46.5, 1.5, -36.5), -3.5)

	if frame_count == 15:
		_cap("startup_simulator_mine_tunnel_veins.png", "Miniera Alpina Galleria 01, MineCart, QuarryCrane & Veins")
		_look_at_flat(Vector3(-48.5, 0.55, -10.5), Vector3(-42.5, 1.0, -19.5), -5.5)

	if frame_count == 19:
		_cap("startup_simulator_mine_robots_refinery.png", "Miniera Alpina FerreroNPC, Mining Robots MK1/2, Conveyor & Refinery")
		_look_at_flat(Vector3(23.2, 0.25, 60.4), Vector3(24.0, 2.0, 52.8), 2.5)

	if frame_count == 23:
		_cap("startup_simulator_drone_flight.png", "Borgo Po Lab Droni · Flying TO-Drone MK1 & ChiaraNPC")
		if player:
			player.set_physics_process(true)
		var wmap = get_tree().root.find_child("WorldMapMenu", true, false)
		if wmap:
			wmap.open_map()
			wmap._set_view("all")
			wmap.select_poi("miniera_alpina")

	if frame_count == 27:
		_cap("startup_simulator_world_map.png", "World Map All 20 POIs (Miniera Alpina, Parco, San Carlo, Valdocco, OGR, Borgo Po)")
		var wmap = get_tree().root.find_child("WorldMapMenu", true, false)
		if wmap:
			wmap._set_view("miniera")
			wmap.select_poi("miniera_alpina")

	if frame_count == 31:
		_cap("startup_simulator_world_map_miniera.png", "World Map Miniera Alpina District Focus")
		get_tree().quit(0)


func _process_v16_part2() -> void:
	if frame_count == 3:
		var menu = get_tree().root.find_child("MainMenu", true, false)
		if menu:
			menu.visible = false
		GameManager.start_new_game()
		GameManager.studio_upgrades_installed.append("monitor_upgrade")
		GameManager.studio_upgrades_installed.append("server_rack_upgrade")
		player = get_tree().root.find_child("PlayerCharacter", true, false)
		_setup_v16_demo_state()
		var wmap = get_tree().root.find_child("WorldMapMenu", true, false)
		if wmap:
			wmap.open_map()
			wmap._set_view("all")
			wmap.select_poi("miniera_alpina")

	if frame_count == 5:
		_cap("startup_simulator_world_map.png", "World Map All 20 POIs (Miniera Alpina, Parco, San Carlo, Valdocco, OGR, Borgo Po)")
		var wmap = get_tree().root.find_child("WorldMapMenu", true, false)
		if wmap:
			wmap._set_view("miniera")
			wmap.select_poi("miniera_alpina")

	if frame_count == 8:
		_cap("startup_simulator_world_map_miniera.png", "World Map Miniera Alpina District Focus")
		var wmap = get_tree().root.find_child("WorldMapMenu", true, false)
		if wmap:
			if wmap.has_method("close_map"):
				wmap.close_map()
			else:
				wmap.visible = false
		if player:
			player.set_physics_process(false)
		# Lab Droni Borgo Po: Dr.ssa Chiara Conti & TO-Drone MK1 in volo circolare sopra Piazzola H
		_look_at_flat(Vector3(18.8, 0.35, 55.5), Vector3(24.0, 2.0, 52.5), 2.5)

	if frame_count == 12:
		_cap("startup_simulator_drone_flight.png", "Borgo Po Lab Droni · Flying TO-Drone MK1 & ChiaraNPC")
		if player:
			player.set_physics_process(true)
		get_tree().quit(0)


func _process_v17_visual() -> void:
	if frame_count == 3:
		var menu = get_tree().root.find_child("MainMenu", true, false)
		if menu:
			menu.visible = false
		player = get_tree().root.find_child("PlayerCharacter", true, false)
		if player:
			player.set_physics_process(false)
		GameManager.start_new_game()
		TechOpsManager.start_ogr_tech_mission()
		NeedsManager.energy = 100.0
		var cl = get_tree().root.find_child("CityLifeManager", true, false)
		if cl:
			for _i in range(18):
				cl._process(0.05)
		var ped := get_tree().root.find_child("Pedestrian_Piazza_2", true, false) as Node3D
		if ped == null:
			ped = get_tree().root.find_child("Pedestrian_Piazza_1", true, false) as Node3D
		if ped:
			var ppos: Vector3 = ped.global_position
			var ped_side := Vector3(cos(ped.rotation.y), 0.0, -sin(ped.rotation.y))
			var ped_fwd := Vector3(sin(ped.rotation.y), 0.0, cos(ped.rotation.y))
			_look_at_flat(ppos + ped_side * 1.9 + ped_fwd * 1.35 + Vector3(0, -0.15, 0), ppos + Vector3(0, 0.85, 0), -5.0)

	if frame_count == 6:
		_cap("v17_pedestrians_walk.png", "Pedestrian Upright Walk & Clean Waist Textures")
		var mario := get_tree().root.find_child("MarioNPC", true, false) as Node3D
		if mario:
			var mpos: Vector3 = mario.global_position
			var mfwd: Vector3 = (mario.global_transform.basis.z).normalized()
			if mfwd.length_squared() < 0.1:
				mfwd = Vector3(0, 0, 1)
			print("MARIO CAPTURE gpos=", mpos, " mfwd=", mfwd, " modelVis=", (mario.get_node_or_null("Model") as Node3D).is_visible_in_tree() if mario.get_node_or_null("Model") else false)
			var geom := mario.find_child("geometry_0", true, false) as MeshInstance3D
			if geom:
				print("  geom gpos=", geom.global_position, " visTree=", geom.is_visible_in_tree(), " scale=", geom.global_transform.basis.get_scale())
			_look_at_flat(mpos + mfwd * 2.4 + mario.global_transform.basis.x * 0.45 + Vector3(0, 0.05, 0), mpos + Vector3(0, 1.05, 0), -3.0)

	if frame_count == 9:
		_cap("v17_mario_pizzeria.png", "Custom Pizzaiolo Mario GLB Behind Counter")
		var cw := get_tree().root.find_child("CoworkerSeated", true, false) as Node3D
		if cw:
			var ap := cw.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if ap and ap.has_animation("Sit_Typing"):
				ap.play("Sit_Typing")
				ap.advance(0.18)
			var cpos: Vector3 = cw.global_position
			_look_at_flat(cpos + Vector3(1.15, 0.15, 1.15), cpos + Vector3(0.0, 0.88, 0.42), -10.0)

	if frame_count == 12:
		_cap("v17_ogr_coworker.png", "OGR Coworker Sit_Typing Hands Over Keyboard")
		var cu_node := get_tree().root.find_child("ExtractionNode_Copper", true, false) as Node3D
		if cu_node and player:
			TechOpsManager.acquire_pickaxe(true)
			GameManager.current_state = GameManager.GameState.FIRST_PERSON
			if player.has_method("_ensure_tool_rig"):
				player.call("_ensure_tool_rig")
			var cpos2: Vector3 = cu_node.global_position
			_look_at_flat(cpos2 + Vector3(1.10, 0.25, 1.85), cpos2 + Vector3(0.0, -0.05, 0.0), -11.0)
			if player.has_method("trigger_pickaxe_swing"):
				player.call("trigger_pickaxe_swing")
				for _s in range(12):
					if player.has_method("_update_pickaxe_swing"):
						player.call("_update_pickaxe_swing", 0.014)

	if frame_count == 15:
		_cap("v17_miniera_vein_pickaxe.png", "Miniera Crystal Veins & First-Person Held Pickaxe")
		TechOpsManager.set_pickaxe_equipped(false)
		_look_at_flat(Vector3(-4.5, 0.45, 16.5), Vector3(-11.5, 0.7, 11.2), -6.0)

	if frame_count == 18:
		_cap("v17_sancarlo_cars_forno.png", "San Carlo Upgraded Cars & Clear Forno Bruno Facade")
		_look_at_flat(Vector3(5.2, 0.55, 15.8), Vector3(0.0, 1.15, 21.0), -6.0)

	if frame_count == 21:
		_cap("v17_fountain_water.png", "San Carlo Fountain Water Arcs & Droplet Particles")
		var torr := get_tree().root.find_child("TorrefattoreNPC", true, false) as Node3D
		if torr:
			var tpos: Vector3 = torr.global_position
			_look_at_flat(Vector3(41.5, 0.20, 50.8), tpos + Vector3(0.25, 0.95, 0.15), -4.0)

	if frame_count == 24:
		_cap("v17_torrefazione_barista.png", "Borgo Po Torrefazione Interior & TorrefattoreNPC")
		_look_at_flat(Vector3(2.4, 0.15, 5.4), Vector3(4.0, 0.65, 4.35), -9.0)

	if frame_count == 27:
		_cap("v17_parked_bike.png", "Studio 3D E-Bike Parked Beside Rack")
		if player:
			EconomyManager.balance += 300.0
			if not TechOpsManager.has_vehicle("bike"):
				TechOpsManager.buy_or_toggle_vehicle("bike")
			else:
				TechOpsManager.active_vehicle = "bike"
				EventBus.vehicle_changed.emit("bike")
			if player.has_method("_ensure_bike_cockpit"):
				player.call("_ensure_bike_cockpit")
			_set_cam(Vector3(0.0, 0.05, 8.5), Vector3(0, 180, 0), Vector3(-14, 0, 0))
			if player.has_method("_apply_bike_physics"):
				for _b in range(6):
					player.call("_apply_bike_physics", 0.05, Vector2(-0.5, -1.0))

	if frame_count == 30:
		_cap("v17_bike_cockpit.png", "1st-Person Rideable E-Bike Cockpit")
		get_tree().quit(0)


func _cap_tmp(abs_path: String, label: String) -> void:
	var image := get_viewport().get_texture().get_image()
	if image:
		image.save_png(abs_path)
		print("✔ " + label + " (" + abs_path + ")")


func _process_v24_visual() -> void:
	var co: Vector3 = TechOpsManager.CITY_ORIGIN
	if frame_count == 3:
		var menu := get_tree().root.find_child("MainMenu", true, false)
		if menu:
			menu.visible = false
		GameManager.start_new_game()
		TechOpsManager.ogr_tech_mission_started = true
		TechOpsManager.robots[1]["built"] = true
		TechOpsManager.drone_built = true
		TechOpsManager.drone_assembly_step = 7
		TechOpsManager.buy_takeaway_pizzeria()
		TechOpsManager.uni_connections = 5
		TechOpsManager.science_points = 250
		TechOpsManager.unlock_campus_networking("net_borsisti")
		TechOpsManager.unlock_campus_networking("net_spinoff")
		TechOpsManager.unlock_campus_networking("net_pnrr")
		EconomyManager.balance = 500000.0
		TechOpsManager.unlock_ogr_project("ogr_proj_auto")
		TechOpsManager.travel_to_map2("tunnel")
		player = GameManager.player_node
		if player:
			TechOpsManager.sync_player_map_location(player.global_position.x)
		CalendarSystem.current_hour = 11
		var dnc := get_tree().root.find_child("DayNightController", true, false)
		if dnc and dnc.has_method("_sync_lighting_instant"):
			dnc.call("_sync_lighting_instant")
		_look_at_flat(co + Vector3(0.0, 2.2, 22.0), co + Vector3(0.0, 6.0, -18.0), -3.0)

	if frame_count == 6:
		_cap_tmp("/tmp/v25_01_city_intersection_day.png", "Map 2 Avenue Intersection, HQ Tower, Pizzeria & Skyline")
		# Mount and dismount Black Scooter on street to verify it parks flush on ground
		TechOpsManager.buy_or_toggle_vehicle("scooter")
		if player:
			player.global_position = co + Vector3(-5.0, 0.25, 14.5)
			player.call("dismount_and_park_bike")
		var sc := get_tree().root.find_child("ScooterStation_City", true, false) as Node3D
		var sc_pos: Vector3 = sc.global_position if sc else (co + Vector3(-5.0, 0.0, 14.5))
		_look_at_flat(sc_pos + Vector3(3.2, 0.45, 2.6), sc_pos + Vector3(-1.5, 0.85, 0.0), -6.0)

	if frame_count == 9:
		_cap_tmp("/tmp/v25_02_motoshop_parked_scooter.png", "MotoShop GT & Dismounted Black Scooter Parked Flush on Ground")
		_look_at_flat(co + Vector3(34.0, 2.0, 3.0), co + Vector3(50.0, 2.5, 22.0), -3.0)

	if frame_count == 12:
		_cap_tmp("/tmp/v25_03_to_oil_711_campetto.png", "TO-Oil 24h Price Totem, 7/11 TO-Seven & Campetto Streetball")
		_look_at_flat(co + Vector3(10.5, 0.25, 13.0), co + Vector3(17.5, 1.1, 13.0), -3.0)

	if frame_count == 15:
		_cap_tmp("/tmp/v25_04_cm_trap_interior.png", "CM Trap Interior Pendant Lamps, Trays, Staff & Customers")
		_look_at_flat(co + Vector3(29.2, 12.28, -11.8), co + Vector3(23.2, 13.0, -18.8), -5.0)

	if frame_count == 18:
		_cap_tmp("/tmp/v25_05_alloggio_penthouse.png", "5th-Floor Warm Alloggio Loft Penthouse")
		var dnc2 := get_tree().root.find_child("DayNightController", true, false)
		if dnc2 and dnc2.has_method("set_debug_hour"):
			dnc2.call("set_debug_hour", 22.5)
		_look_at_flat(co + Vector3(2.5, 2.6, 26.0), co + Vector3(-6.0, 8.0, -18.0), -2.0)

	if frame_count == 22:
		_cap_tmp("/tmp/v25_06_city_night_skyline.png", "Map 2 Night Lighting, Glowing Curtain Walls & Neon Signs")
		get_tree().quit(0)


func _set_zero_hud_mode(hide_hud: bool) -> void:
	var hud := get_tree().root.find_child("HUD", true, false) as CanvasItem
	if hud:
		hud.visible = not hide_hud
	# Hide floor interaction beacons and floating [E] interaction prompts for clean architectural shots
	for n in get_tree().root.find_children("*", "Node3D", true, false):
		if n is Node3D:
			var nm := String(n.name)
			if nm == "Beacon" or nm.begins_with("Beacon") or nm.ends_with("Beacon"):
				(n as Node3D).visible = not hide_hud
			elif n is Label3D and hide_hud:
				var ltxt := (n as Label3D).text
				if "[E]" in ltxt:
					(n as Label3D).visible = false


func _process_press_kit() -> void:
	var out_dir := "/home/antigravity/MirkoVanzetto/startup-simulator/press_kit/screenshots"
	var co: Vector3 = TechOpsManager.CITY_ORIGIN

	if frame_count == 2:
		DirAccess.make_dir_recursive_absolute(out_dir)
		get_window().size = Vector2i(1920, 1080)

	if frame_count == 4:
		var menu := get_tree().root.find_child("MainMenu", true, false)
		if menu:
			menu.visible = false
		GameManager.start_new_game()
		_setup_v16_demo_state()
		GameManager.studio_upgrades_installed.append("monitor_upgrade")
		GameManager.studio_upgrades_installed.append("plant_aloe")
		GameManager.studio_upgrades_installed.append("server_rack_upgrade")
		ServerRackManager.unlock_server_rack()
		EmployeeManager.hire_employee("emp_luca")
		var studio_mgr := get_tree().root.find_child("Studio", true, false)
		if studio_mgr and studio_mgr.has_method("update_installed_upgrades"):
			studio_mgr.update_installed_upgrades()
			studio_mgr.update_employee_workstation()

		TechOpsManager.buy_takeaway_pizzeria()
		TechOpsManager.uni_connections = 5
		TechOpsManager.science_points = 250
		TechOpsManager.unlock_campus_networking("net_borsisti")
		TechOpsManager.unlock_campus_networking("net_spinoff")
		TechOpsManager.unlock_campus_networking("net_pnrr")
		EconomyManager.balance = 500000.0
		TechOpsManager.unlock_ogr_project("ogr_proj_auto")
		TechOpsManager.unlock_ogr_project("ogr_proj_robot_warehouse")
		TechOpsManager.unlock_ogr_project("ogr_proj_aerospace")
		GameManager.company_tier = 3
		GameManager.reputation_points = 320
		TechOpsManager.add_research_credits(480, "Press Kit")

		var city_life := get_tree().root.find_child("CityLifeManager", true, false)
		if city_life and city_life.has_method("_sync_v21_world_entities"):
			city_life.call("_sync_v21_world_entities")
		if city_life:
			for _i in range(20):
				city_life._process(0.10)

		TechOpsManager.travel_to_map2("tunnel")
		player = GameManager.player_node
		if player:
			player.set_physics_process(false)
			TechOpsManager.sync_player_map_location(player.global_position.x)

		var dnc := get_tree().root.find_child("DayNightController", true, false)
		if dnc:
			dnc.call("set_debug_hour", 10.5)
		_set_zero_hud_mode(true)
		# Shot 1: Map 2 Città Direzionale Daylight Avenue & Skyscrapers (Zero HUD)
		_look_at_flat(co + Vector3(0.0, 2.4, 23.5), co + Vector3(0.0, 6.2, -18.0), -2.5)

	if frame_count == 8:
		_cap_tmp(out_dir + "/01_citta_direzionale_day_clean.png", "01 Città Direzionale Day (Zero HUD)")
		# Shot 2: Map 2 Città Direzionale Night Skyline (Zero HUD)
		var dnc := get_tree().root.find_child("DayNightController", true, false)
		if dnc:
			dnc.call("set_debug_hour", 22.5)
		_look_at_flat(co + Vector3(2.2, 2.5, 25.0), co + Vector3(-5.5, 8.2, -18.0), -2.0)

	if frame_count == 12:
		_cap_tmp(out_dir + "/02_citta_direzionale_night_clean.png", "02 Città Direzionale Night Skyline (Zero HUD)")
		# Shot 7: Upper-Floor Panoramic Executive Office in Map 2 (Daylight, Zero HUD)
		var dnc := get_tree().root.find_child("DayNightController", true, false)
		if dnc:
			dnc.call("set_debug_hour", 11.0)
		_look_at_flat(co + Vector3(-16.2, 8.35, -17.8), co + Vector3(-10.5, 9.1, -11.5), -4.0)

	if frame_count == 16:
		_cap_tmp(out_dir + "/07_ufficio_panoramico_clean.png", "07 Ufficio Direzionale Panoramico (Zero HUD)")
		# Shot 9: Map 2 Gameplay WITH HUD (to show clean gameplay interface & vehicle/city context)
		_set_zero_hud_mode(false)
		var hud := get_tree().root.find_child("HUD", true, false)
		if hud and hud.get("toast_container"):
			for tc in hud.toast_container.get_children():
				tc.queue_free()
		_look_at_flat(co + Vector3(-4.5, 1.8, 19.5), co + Vector3(4.0, 4.5, -14.0), -2.5)

	if frame_count == 20:
		_cap_tmp(out_dir + "/09_gameplay_hud_citta.png", "09 Gameplay in Prima Persona con HUD")
		# Return to Map 1 for OGR Tech Hub, Piazza Day/Night, Campus Einaudi, Drone Lab & Studio
		_set_zero_hud_mode(true)
		TechOpsManager.travel_to_map1("tunnel")
		if player:
			player.set_physics_process(false)
			TechOpsManager.sync_player_map_location(0.0)
		var dnc := get_tree().root.find_child("DayNightController", true, false)
		if dnc:
			dnc.call("set_debug_hour", 11.2)
		# Shot 3: OGR Tech Hub Grand Industrial Nave with all 4 Pavilions unlocked (Zero HUD)
		_look_at_flat(Vector3(97.8, 0.25, 1.8), Vector3(111.5, 1.6, 3.4), -2.5)

	if frame_count == 24:
		_cap_tmp(out_dir + "/03_ogr_tech_hub_clean.png", "03 OGR Tech Hub & 4 Padiglioni R&D (Zero HUD)")
		# Shot 4: Piazza Centrale di Torino (Daylight, Zero HUD — clear unobstructed view of fountain & plaza)
		_look_at_flat(Vector3(-4.8, 0.65, 15.6), Vector3(1.5, 1.6, 24.5), -3.5)

	if frame_count == 28:
		_cap_tmp(out_dir + "/04_piazza_torino_day_clean.png", "04 Piazza Storica di Torino Giorno (Zero HUD)")
		# Shot 5: Piazza Centrale di Torino at Night (22:15, Zero HUD)
		var dnc := get_tree().root.find_child("DayNightController", true, false)
		if dnc:
			dnc.call("set_debug_hour", 22.25)
		_look_at_flat(Vector3(-4.8, 0.65, 15.6), Vector3(1.5, 1.6, 24.5), -3.5)

	if frame_count == 32:
		_cap_tmp(out_dir + "/05_piazza_torino_night_clean.png", "05 Piazza Storica di Torino Notte (Zero HUD)")
		# Shot 6: Campus Universitario Einaudi Courtyard & Atrium + Lecture Hall (Zero HUD)
		var dnc := get_tree().root.find_child("DayNightController", true, false)
		if dnc:
			dnc.call("set_debug_hour", 11.0)
		_look_at_flat(Vector3(60.2, 0.35, 86.2), Vector3(64.2, 1.35, 91.5), -4.0)

	if frame_count == 36:
		_cap_tmp(out_dir + "/06_campus_universitario_clean.png", "06 Campus Universitario & Ricerca (Zero HUD)")
		# Shot 8: Lungo Po, Incubatore & Drone Lab with flying TO-Drone MK1 (Zero HUD)
		_look_at_flat(Vector3(18.8, 0.35, 55.5), Vector3(24.0, 2.0, 52.5), 2.5)

	if frame_count == 40:
		_cap_tmp(out_dir + "/08_lungopo_drone_lab_clean.png", "08 Lungo Po & Laboratorio Droni (Zero HUD)")
		# Shot 11: Starter Studio Bootstrap with Workstation, Dual Monitor & 19" Server Rack (Zero HUD)
		_set_cam(Vector3(2.1, 0.12, 1.45), Vector3(0, 44, 0), Vector3(-11, 0, 0))

	if frame_count == 44:
		_cap_tmp(out_dir + "/11_studio_bootstrap_clean.png", "11 Studio Iniziale & Server Rack (Zero HUD)")
		# Shot 10: TO-OS Management Dashboard (Conoscenza R&D / Tech Tree & Enterprise OS)
		_set_zero_hud_mode(false)
		var comp := get_tree().root.find_child("ComputerScreen", true, false)
		if comp:
			comp.visible = true
			GameManager.change_state(GameManager.GameState.COMPUTER)
			comp.open_app("knowledge")

	if frame_count == 48:
		_cap_tmp(out_dir + "/10_to_os_management_dashboard.png", "10 Sistema Operativo Gestionale TO-OS")
		get_tree().quit(0)




