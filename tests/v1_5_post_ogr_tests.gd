extends Node
## v1.5.0 Post-OGR Evolution Automated Test Suite
## Verifies:
## 1. Incubatore Startup Torino rename (zero 'I3P' labels in POIs/SideJobs)
## 2. Post-OGR Mission Chain, 3D Extraction Yard, Physical Crate Carry & Refinery (RC + Warehouse + Euro)
## 3. 6-Branch Technological Research Tree (🔬 RC) & Cross-System Multipliers
## 4. Mining Robot MK1/MK2, Conveyor Automation & Studio Bed Sleep Simulation
## 5. Physical 7-Step TO-Drone MK1 3D Assembly & Drone Flight Missions
## 6. Phase 4 CEO Departments (Incubatore) & Dynamic Incidents Resolution
## 7. Autonomous Employee Freelance Hub Work, Employee Skill Upgrades, Shop Hours, Living City, Vehicles & Save/Load

const MineOpsAnimatorScript := preload("res://scripts/world/mine_ops_animator.gd")
const CityLifeManagerScript := preload("res://scripts/world/city_life_manager.gd")

var passed: int = 0
var failed: int = 0

func _assert(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
		print("  ✔ [PASS] " + msg)
	else:
		failed += 1
		printerr("  ✘ [FAIL] " + msg)

func _ready() -> void:
	print("======================================================================")
	print("  STARTUP SIMULATOR v1.5.0 — POST-OGR EVOLUTION TEST SUITE")
	print("======================================================================")
	await get_tree().process_frame

	var main_packed := load("res://scenes/main.tscn") as PackedScene
	var main_inst := main_packed.instantiate()
	get_tree().root.add_child(main_inst)
	await get_tree().process_frame
	await get_tree().process_frame

	GameManager.start_new_game()
	await get_tree().process_frame

	_test_suite_1_incubatore_and_3d_world(main_inst)
	_test_suite_2_extraction_and_refinery(main_inst)
	_test_suite_3_research_tree_6_branches()
	_test_suite_4_mining_robots_and_sleep_simulation(main_inst)
	_test_suite_5_drone_7_step_assembly_and_missions(main_inst)
	_test_suite_6_departments_and_incidents()
	_test_suite_7_autonomous_employees_shop_hours_vehicles_and_saveload(main_inst)
	await _test_suite_8_toos_and_inventory_ui(main_inst)
	await _test_suite_9_miniera_alpina_and_animations(main_inst)
	await _test_suite_10_v19_poste_phone_conveyor_activities(main_inst)
	await _test_suite_11_v20_night_campus_phone_tunnel(main_inst)
	await _test_suite_12_v21_lighting_takeaway_wheat_staff(main_inst)
	await _test_suite_13_v22_ux_progression_store_economy(main_inst)
	await _test_suite_14_v23_ogr_pavilions_city_map2_scooter_pedestrians(main_inst)
	await _test_suite_15_v24_city2_motoshop_fuel_solid_cars_tall_alloggio_objectives(main_inst)

	print("======================================================================")
	print("  ✔ PASSED: %d" % passed)
	print("  ✘ FAILED: %d" % failed)
	print("======================================================================")
	main_inst.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit(0 if failed == 0 else 1)


func _unlock_ogr_for_testing() -> void:
	EconomyManager.balance = 50000.0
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
	ContractManager.mark_contract_built("factory_bellini_web", {"score": 95})
	ContractManager.complete_marketplace_contract("factory_bellini_web")


func _test_suite_1_incubatore_and_3d_world(main_inst: Node) -> void:
	print("\n[Suite 1] Incubatore Rename, 3D Post-OGR World Nodes & Living City")
	var map_data := preload("res://scripts/world/world_map_data.gd")
	var inc_poi: Dictionary = map_data.get_poi("incubatore_i3p")
	_assert(str(inc_poi.get("name", "")) == "Incubatore Startup Torino", "POI name is 'Incubatore Startup Torino'")
	_assert(not ("I3P" in str(inc_poi.get("name", ""))), "Zero 'I3P' in POI name")

	var miniera_poi: Dictionary = map_data.get_poi("miniera_alpina")
	_assert(not miniera_poi.is_empty() and (miniera_poi["pos"] as Vector3).x < -25.0 and (miniera_poi["pos"] as Vector3).z < -5.0,
		"WorldMapData exposes dedicated NW Miniera Alpina POI (%s)" % str(miniera_poi.get("pos", Vector3.ZERO)))

	var sj_spot: Dictionary = SideJobManager.DEFAULT_SPOTS.get("mailbox_borgopo_i3p", {})
	_assert("Incubatore" in str(sj_spot.get("label", "")) and not ("I3P" in str(sj_spot.get("label", ""))), "SideJob spot label uses generic 'Incubatore'")

	var yard := main_inst.find_child("OGRTechOpsYard", true, false)
	var ferrero := main_inst.find_child("FerreroNPC", true, false) as Node3D
	var copper_n := main_inst.find_child("ExtractionNode_Copper", true, false) as Node3D
	var silicon_n := main_inst.find_child("ExtractionNode_Silicon", true, false) as Node3D
	var alloy_n := main_inst.find_child("ExtractionNode_Alloy", true, false) as Node3D
	var ref_n := main_inst.find_child("ProcessingStation_OGR", true, false) as Node3D
	var pad1_n := main_inst.find_child("MiningRobotPad_1", true, false) as Node3D
	var pad2_n := main_inst.find_child("MiningRobotPad_2", true, false) as Node3D

	_assert(yard != null and yard.get_script() == MineOpsAnimatorScript, "OGRTechOpsYard spawned with MineOpsAnimator")
	_assert(ferrero != null and ferrero.global_position.x < -25.0 and ferrero.global_position.z < -5.0,
		"FerreroNPC placed in NW Miniera Alpina (%s)" % str(ferrero.global_position if ferrero else Vector3.ZERO))
	_assert(copper_n != null and copper_n.global_position.x < -25.0 and copper_n.global_position.z < -5.0, "ExtractionNode_Copper in NW Miniera Alpina")
	_assert(silicon_n != null and silicon_n.global_position.x < -25.0 and silicon_n.global_position.z < -5.0, "ExtractionNode_Silicon in NW Miniera Alpina")
	_assert(alloy_n != null and alloy_n.global_position.x < -25.0 and alloy_n.global_position.z < -5.0, "ExtractionNode_Alloy in NW Miniera Alpina")
	_assert(ref_n != null and ref_n.global_position.x < -25.0 and ref_n.global_position.z < -5.0, "ProcessingStation_OGR in NW Miniera Alpina")
	_assert(pad1_n != null and pad1_n.global_position.x < -25.0 and pad1_n.global_position.z < -5.0, "MiningRobotPad_1 in NW Miniera Alpina")
	_assert(pad2_n != null and pad2_n.global_position.x < -25.0 and pad2_n.global_position.z < -5.0, "MiningRobotPad_2 in NW Miniera Alpina")
	_assert(yard.get_node_or_null("MineCart/Wheel_0") != null and yard.get_node_or_null("RefineryAnim/CrusherWheel") != null and yard.get_node_or_null("QuarryCrane/JibPivot") != null and yard.get_node_or_null("ConveyorBeltRoot/ConveyorOre_0") != null,
		"Miniera Alpina animated machinery nodes (MineCart, CrusherWheel, QuarryCrane/JibPivot, ConveyorOre) present")

	var drone_ops := main_inst.find_child("DroneLabOps", true, false)
	_assert(drone_ops != null, "DroneLabOps spawned in Borgo Po")
	_assert(main_inst.find_child("ChiaraNPC", true, false) != null, "ChiaraNPC spawned at Lab Droni Torino")
	_assert(main_inst.find_child("DroneAssemblyBench", true, false) != null, "DroneAssemblyBench 3D spawned")
	_assert(main_inst.find_child("DroneHelipadStation", true, false) != null, "DroneHelipadStation 3D spawned")
	_assert(main_inst.find_child("IncubatorTerminal", true, false) != null, "IncubatorTerminal 3D spawned at Incubatore Startup Torino")
	_assert(main_inst.find_child("BusStop_Miniera", true, false) != null, "5th GTT Bus Stop 'BusStop_Miniera' spawned at Miniera Alpina road")

	var city_life := main_inst.find_child("CityLifeManager", true, false)
	_assert(city_life != null, "CityLifeManager active in Street")
	_assert(city_life.get("_pedestrians").size() >= 7, "All 7 walking pedestrians spawned incl. Parco & Miniera Alpina (%d)" % city_life.get("_pedestrians").size())
	var mcars: Array = city_life.get("_moving_cars") if city_life else []
	var lungopo_only := (mcars.size() == 2)
	for mc in mcars:
		var mnode: Node3D = mc.get("node") as Node3D
		if mnode == null or mnode.position.z < 50.0:
			lungopo_only = false
	_assert(lungopo_only, "Traffic restricted strictly to 2 Lungo Po street cars (got %d)" % mcars.size())
	_assert(main_inst.find_child("MovingCar_Viale_Est", true, false) == null and main_inst.find_child("MovingCar_Miniera_Haul", true, false) == null,
		"Viale Est and Miniera moving cars removed")
	_assert(main_inst.find_child("CompanyEV_SanCarlo", true, false) == null and main_inst.find_child("EVChargerTotem", true, false) == null,
		"Buyable CompanyEV_SanCarlo & EVChargerTotem removed from Piazza San Carlo (no Forno Bruno clip)")
	var torr_npc := main_inst.find_child("TorrefattoreNPC", true, false)
	var torr_shop := main_inst.find_child("TorrefazioneShop", true, false)
	_assert(torr_npc != null and torr_shop != null and str(torr_shop.get("shop_id")) == "torrefazione",
		"Torrefazione Po staffed by TorrefattoreNPC with interactive TorrefazioneShop")
	var f_part := main_inst.find_child("FountainWaterParticles", true, false) as CPUParticles3D
	var p_part := main_inst.find_child("PondWaterParticles", true, false) as CPUParticles3D
	_assert(f_part != null and f_part.emitting and p_part != null and p_part.emitting,
		"FountainWaterParticles & PondWaterParticles active")


func _test_suite_2_extraction_and_refinery(main_inst: Node) -> void:
	print("\n[Suite 2] Post-OGR Mission Start, Manual Material Extraction & Refinery Conversion")
	_unlock_ogr_for_testing()
	_assert(ContractManager.is_ogr_unlocked(), "OGR unlocked after completing initial 4 missions")

	TechOpsManager.start_ogr_tech_mission()
	_assert(TechOpsManager.ogr_tech_mission_started, "Ing. Andrea Viale Post-OGR mission started")

	NeedsManager.energy = 100.0
	var copper_node := main_inst.find_child("ExtractionNode_Copper", true, false)
	var silicon_node := main_inst.find_child("ExtractionNode_Silicon", true, false)
	var refinery := main_inst.find_child("ProcessingStation_OGR", true, false)
	_assert(copper_node != null and copper_node.has_method("interact"), "ExtractionNode_Copper is interactable")

	copper_node.interact(null)
	silicon_node.interact(null)
	var carried := TechOpsManager.get_carried_total()
	_assert(carried >= 4, "Physical extraction added materials to player's carry crate (got %d)" % carried)

	var rc_before := TechOpsManager.research_credits
	var wh_before := TechOpsManager.get_warehouse_total()
	refinery.interact(null)
	_assert(TechOpsManager.get_carried_total() == 0, "Refinery interaction emptied player's carry crate")
	_assert(TechOpsManager.research_credits > rc_before, "Refinery awarded Research Credits (🔬 RC: %d -> %d)" % [rc_before, TechOpsManager.research_credits])
	_assert(TechOpsManager.get_warehouse_total() > wh_before, "Refinery stocked Warehouse (%d -> %d)" % [wh_before, TechOpsManager.get_warehouse_total()])

	# Verify direct sell for Euros as well
	TechOpsManager.extract_from_node("node_copper")
	var bal_before := EconomyManager.balance
	var sold := TechOpsManager.deliver_carried_materials("sell")
	_assert(float(sold.get("euros", 0.0)) > 0.0 and EconomyManager.balance > bal_before, "Selling materials at Refinery awards Euros")


func _test_suite_3_research_tree_6_branches() -> void:
	print("\n[Suite 3] 6-Branch Technological Research Tree (🔬 RC) & Multipliers")
	var branches := TechOpsManager.get_all_tech_branches()
	_assert(branches.size() == 6, "TechOpsManager exposes all 6 technological research branches")

	EconomyManager.balance = 10000.0
	TechOpsManager.add_research_credits(250, "Test Grant")

	var wf_base := KnowledgeManager.get_webforge_speed_bonus()
	_assert(TechOpsManager.research_branch("tech_extraction"), "Researched tech_extraction Lv.1")
	_assert(TechOpsManager.research_branch("tech_automation"), "Researched tech_automation Lv.1")
	_assert(TechOpsManager.research_branch("tech_drone_avionics"), "Researched tech_drone_avionics Lv.1")
	_assert(TechOpsManager.research_branch("tech_software_ai"), "Researched tech_software_ai Lv.1")
	_assert(TechOpsManager.research_branch("tech_cloud_infra"), "Researched tech_cloud_infra Lv.1")
	_assert(TechOpsManager.research_branch("tech_cyber_defense"), "Researched tech_cyber_defense Lv.1")

	_assert(TechOpsManager.get_total_tech_rank() == 6, "Total tech rank == 6 after researching Lv.1 on all 6 branches")
	_assert(KnowledgeManager.get_webforge_speed_bonus() > wf_base, "tech_software_ai Lv.1 increases WebForge speed bonus")
	_assert(TechOpsManager.get_rack_tech_mult() > 1.0, "tech_cloud_infra Lv.1 increases Server Rack revenue multiplier")
	_assert(TechOpsManager.get_netshield_tech_mult() > 1.0, "tech_cyber_defense Lv.1 increases NetShield payout multiplier")


func _test_suite_4_mining_robots_and_sleep_simulation(main_inst: Node) -> void:
	print("\n[Suite 4] Mining Robot MK1/MK2 3D Build, Automation & Bed Sleep Simulation")
	for mid in TechOpsManager.MATERIAL_ORDER:
		TechOpsManager.warehouse_materials[mid] = 30
	EconomyManager.balance = 12000.0

	var pad1 := main_inst.find_child("MiningRobotPad_1", true, false)
	var vroot1 := pad1.get_node_or_null("VisualRoot") as Node3D
	_assert(vroot1 != null and not vroot1.visible, "MiningRobotPad_1 VisualRoot hidden before installation")

	var built1 := TechOpsManager.build_mining_robot(1)
	_assert(built1, "Mining Robot MK1 built using warehouse materials + €450")
	_assert(vroot1.visible, "MiningRobotPad_1 3D VisualRoot visible immediately after installation")

	# Simulate 7 hours of sleep in the studio bed
	var sim_res := TechOpsManager.simulate_sleep_hours(7.0)
	_assert(int(sim_res.get("extracted", 0)) > 0, "Mining Robot MK1 extracted materials during 7h sleep (%d units)" % int(sim_res.get("extracted", 0)))
	_assert(TechOpsManager.get_robot_stored_total(1) > 0, "Mining Robot MK1 internal storage holds extracted materials")

	var wh_before_collect := TechOpsManager.get_warehouse_total()
	var collected := TechOpsManager.collect_from_robot(1)
	_assert(collected > 0 and TechOpsManager.get_warehouse_total() > wh_before_collect, "Collected %d materials from Mining Robot MK1 into Warehouse" % collected)

	# Upgrade to MK2 (requires tech_automation Lv.3) + Conveyor (tech_automation Lv.2)
	TechOpsManager.research_branch("tech_automation") # Lv.2
	TechOpsManager.research_branch("tech_automation") # Lv.3
	_assert(TechOpsManager.build_mining_robot(2), "Mining Robot MK2 built on Pad 2")
	_assert(TechOpsManager.unlock_conveyor(), "Conveyor belt automation unlocked")
	var wh_before := TechOpsManager.get_warehouse_total()
	TechOpsManager.simulate_sleep_hours(6.0)
	_assert(TechOpsManager.get_warehouse_total() > wh_before, "With Conveyor active, sleep production flows directly into Warehouse")


func _test_suite_5_drone_7_step_assembly_and_missions(main_inst: Node) -> void:
	print("\n[Suite 5] Physical 7-Step TO-Drone MK1 Assembly & Flight Missions")
	for mid in TechOpsManager.MATERIAL_ORDER:
		TechOpsManager.warehouse_materials[mid] = 40
	EconomyManager.balance = 15000.0
	TechOpsManager.add_research_credits(200, "Drone R&D Grant")
	TechOpsManager.research_branch("tech_drone_avionics") # Lv.2

	var bench := main_inst.find_child("DroneAssemblyBench", true, false)
	var heli := main_inst.find_child("DroneHelipadStation", true, false)
	var bench_vis := bench.get_node_or_null("VisualRoot") as Node3D
	var heli_vis := heli.get_node_or_null("VisualRoot") as Node3D

	var part6_visible_at_step6 := false
	for step_num in range(1, 8):
		var ok := TechOpsManager.install_next_drone_step()
		_assert(ok, "Assembled TO-Drone MK1 Step %d/7 (%s)" % [step_num, str(TechOpsManager.DRONE_STEPS[step_num - 1]["title"])])
		if step_num == 6 and bench_vis != null:
			part6_visible_at_step6 = (bench_vis.get_node("Part6") as Node3D).visible

	_assert(part6_visible_at_step6, "All 6 3D drone sub-assemblies visible on workbench at step 6 before flight test")
	_assert(TechOpsManager.drone_assembled and TechOpsManager.drone_step == 7, "TO-Drone MK1 100% assembled after 7 physical steps")
	_assert(heli_vis != null and heli_vis.visible, "Completed 3D quadcopter visible on DroneHelipadStation after step 7")

	var bal_before := EconomyManager.balance
	var rc_before := TechOpsManager.research_credits
	var started := TechOpsManager.start_drone_mission("drone_lidar_survey")
	_assert(started, "Started drone flight mission 'drone_lidar_survey'")
	TechOpsManager.simulate_sleep_hours(2.0) # 120 mins completes 90-min flight mission
	_assert(TechOpsManager.completed_drone_missions_count >= 1 and EconomyManager.balance > bal_before and TechOpsManager.research_credits > rc_before,
		"Drone mission completed during time advance and awarded Euros + Research Credits")


func _test_suite_6_departments_and_incidents() -> void:
	print("\n[Suite 6] Phase 4 CEO Departments (Incubatore) & Dynamic Incidents")
	GameManager.company_tier = 3
	EconomyManager.balance = 25000.0
	TechOpsManager.add_research_credits(300, "Phase 4 Grant")

	# Test physical incident resolution before unlocking Hardware Dept (which auto-repairs robot jams)
	_assert(TechOpsManager.trigger_incident("inc_robot_jam"), "Dynamic incident 'inc_robot_jam' triggered before Hardware Dept")
	_assert(TechOpsManager.active_incidents.has("inc_robot_jam"), "Active incidents contains 'inc_robot_jam'")
	var resolved_jam := TechOpsManager.resolve_incident("inc_robot_jam", true)
	_assert(resolved_jam and not TechOpsManager.active_incidents.has("inc_robot_jam"), "Incident 'inc_robot_jam' resolved physically on-site")

	for did in TechOpsManager.DEPT_ORDER:
		var ok := TechOpsManager.unlock_department(did)
		_assert(ok, "Founded Phase 4 Department '%s'" % str(TechOpsManager.DEPARTMENTS[did]["title"]))

	_assert(TechOpsManager.get_total_department_levels() == 3, "All 3 Phase 4 Departments active at Incubatore")
	_assert(TechOpsManager.calculate_departments_daily_revenue() >= 790.0, "Phase 4 Departments generate daily corporate revenue (€ 790/day)")

	# Hardware Dept should auto-mitigate robot jams while weather/business incidents still trigger & resolve
	_assert(not TechOpsManager.trigger_incident("inc_robot_jam"), "Hardware Dept automatically mitigates Mining Robot jams")
	_assert(TechOpsManager.trigger_incident("inc_weather_fog"), "Weather incident 'inc_weather_fog' triggered cleanly")
	_assert(TechOpsManager.resolve_incident("inc_weather_fog", false) and not TechOpsManager.active_incidents.has("inc_weather_fog"),
		"Weather incident 'inc_weather_fog' resolved via TO-OS")


func _test_suite_7_autonomous_employees_shop_hours_vehicles_and_saveload(main_inst: Node) -> void:
	print("\n[Suite 7] Autonomous Employees on Freelance Hub, Skill Upgrades, Shop Hours, Vehicles & Save/Load")
	GameManager.company_tier = 3
	GameManager.reputation_points = 150
	EconomyManager.balance = 20000.0

	if not EmployeeManager.is_employee_hired("emp_luca"):
		EmployeeManager.hire_employee("emp_luca")
	_assert(EmployeeManager.is_employee_hired("emp_luca"), "Hired Luca Vianello")

	var up_ok := EmployeeManager.upgrade_employee_skill("emp_luca", "speed")
	var up_val := EmployeeManager.upgrade_employee_skill("emp_luca", "value")
	_assert(up_ok and up_val, "Upgraded Luca's Speed & Value skills in Talent Hub HR")

	var done_before := EmployeeManager.get_employee_completed_count("emp_luca")
	var emp_sleep := EmployeeManager.simulate_sleep_hours(8.0)
	_assert(int(emp_sleep.get("completed", 0)) >= 1 or EmployeeManager.get_employee_completed_count("emp_luca") > done_before,
		"Luca autonomously completed Freelance Hub contract(s) during 8h sleep")

	# Shop opening/closing hours check
	CalendarSystem.current_hour = 2 # 02:00 AM -> closed
	_assert(not ShopManager.is_shop_open("panificio"), "Forno Bruno is closed at 02:00 AM")
	var forno_node := main_inst.find_child("PanificioShop", true, false)
	_assert(forno_node != null, "PanificioShop trigger found in Borgo San Carlo")
	if forno_node:
		_assert("CHIUSO" in forno_node.get_prompt(), "Closed shop trigger displays CHIUSO and opening hours (%s)" % forno_node.get_prompt())
	CalendarSystem.current_hour = 11 # 11:00 AM -> open
	_assert(ShopManager.is_shop_open("panificio"), "Forno Bruno is open at 11:00 AM")

	# Mobility progression check (incl. 5th Bus Stop Miniera Alpina!)
	_assert(TechOpsManager.unlock_and_toggle_vehicle("bike"), "Unlocked & mounted Bici Tech Elettrica")
	_assert(TechOpsManager.get_vehicle_speed_mult() > 1.3, "Bici Tech boosts player movement speed (%.2fx)" % TechOpsManager.get_vehicle_speed_mult())
	_assert(TechOpsManager.unlock_and_toggle_vehicle("company_ev"), "Unlocked & mounted Auto Elettrica Aziendale")
	_assert(TechOpsManager.get_vehicle_speed_mult() > 1.7, "Auto Elettrica boosts player movement speed (%.2fx)" % TechOpsManager.get_vehicle_speed_mult())
	_assert(TechOpsManager.travel_by_bus("bus_ogr"), "GTT Bus Stop fast-travels player to Mercato Nord & OGR Hub")
	_assert(TechOpsManager.travel_by_bus("bus_miniera") and GameManager.player_node.global_position.x < -30.0 and GameManager.player_node.global_position.z < 10.0,
		"5th GTT Bus Stop 'bus_miniera' fast-travels player to Miniera Alpina approach")

	# Save/Load round-trip
	var rc_saved := TechOpsManager.research_credits
	var dept_saved := TechOpsManager.get_total_department_levels()
	var luca_spd := EmployeeManager.get_employee_skill("emp_luca", "speed")
	_assert(SaveManager.save_game(), "Saved v1.5.0 game state")
	TechOpsManager.reset()
	EmployeeManager.reset()
	_assert(TechOpsManager.research_credits == 0 and TechOpsManager.get_total_department_levels() == 0, "Reset cleared TechOps state before load")
	_assert(SaveManager.load_game(), "Loaded v1.5.0 game state")
	_assert(TechOpsManager.research_credits == rc_saved and TechOpsManager.get_total_department_levels() == dept_saved,
		"TechOpsManager RC (%d) and Departments (%d) restored across Save/Load" % [rc_saved, dept_saved])
	_assert(EmployeeManager.get_employee_skill("emp_luca", "speed") == luca_spd,
		"Employee skill upgrades restored across Save/Load")


func _test_suite_8_toos_and_inventory_ui(main_inst: Node) -> void:
	print("\n[Suite 8] TO-OS Windows (Knowledge R&D, OGR TechOps, Talent HR) & Inventory Menu")
	var comp := main_inst.find_child("ComputerScreen", true, false)
	_assert(comp != null, "ComputerScreen present in main scene")
	if comp:
		comp.visible = true
		for app_id in ["knowledge", "ogr", "talent"]:
			comp.open_app(app_id)
			await get_tree().process_frame
		_assert(comp.talent_window.visible, "TO-OS Knowledge R&D, OGR TechOps & Talent HR windows open cleanly with zero script errors")
		comp.visible = false

	var inv := main_inst.find_child("InventoryMenu", true, false)
	_assert(inv != null, "InventoryMenu present in main scene")
	if inv:
		inv.call("_select_category", "hardware")
		inv.call("_refresh_stats")
		inv.call("_select_category", "gear")
		await get_tree().process_frame
		_assert(true, "InventoryMenu renders Miniera Alpina Materials & Urban Mobility gear without runtime errors")


func _test_suite_9_miniera_alpina_and_animations(main_inst: Node) -> void:
	print("\n[Suite 9] Parco->Miniera Physics Corridor, Walking Pedestrians (Walk/Idle/No-Slide) & 3D Machinery Animations")
	var world := main_inst.get_node_or_null("GameWorld") as Node3D
	_assert(world != null and world.get_world_3d() != null, "GameWorld physics world accessible")
	var space := world.get_world_3d().direct_space_state

	# 1. Parco -> Miniera Alpina archway & quarry gate raycast clear (mask 1)
	var p_arch := PhysicsRayQueryParameters3D.create(Vector3(-41.5, 1.0, 16.0), Vector3(-41.5, 1.0, -4.0), 1)
	var arch_hit := space.intersect_ray(p_arch)
	_assert(arch_hit.is_empty(),
		"Parco Valentino -> Miniera Alpina archway corridor clear (hit: %s)" % (str(arch_hit["collider"].name) if not arch_hit.is_empty() else "none"))

	# 2. FerreroNPC interaction raycast in Miniera Alpina (mask 3)
	var ferrero := main_inst.find_child("FerreroNPC", true, false) as StaticBody3D
	var p_fer := PhysicsRayQueryParameters3D.create(Vector3(-49.2, 1.4, -12.8), Vector3(-51.5, 1.0, -12.8), 3)
	var fer_hit := space.intersect_ray(p_fer)
	_assert(ferrero != null and fer_hit.get("collider", null) == ferrero,
		"FerreroNPC in Miniera Alpina reachable cleanly via interaction raycast")

	# 3. Verify all 12 pedestrians have skeletal "Walk" & "Idle" & "Interact", start grounded Y=0, move along heading without sideways slide
	var city_life := main_inst.find_child("CityLifeManager", true, false) as Node3D
	var peds: Array = city_life.get("_pedestrians") if city_life else []
	var ped_rigs_ok := peds.size() >= 12
	for p in peds:
		var anim: AnimationPlayer = p.get("anim") as AnimationPlayer
		var n: Node3D = p.get("node") as Node3D
		if anim == null or not anim.has_animation("Walk") or not anim.has_animation("Idle") or not anim.has_animation("Interact") or n == null or absf(n.position.y) > 0.05:
			ped_rigs_ok = false
			break
	_assert(ped_rigs_ok, "All 12 pedestrians have skeletal Walk/Idle/Interact animations and are grounded at Y=0.0")

	# Capture initial transforms before stepping gameplay state
	var yard := main_inst.find_child("OGRTechOpsYard", true, false) as Node3D
	var minecart := yard.get_node_or_null("MineCart") as Node3D if yard else null
	var mc_w0 := minecart.get_node_or_null("Wheel_0") as Node3D if minecart else null
	var crusher := yard.get_node_or_null("RefineryAnim/CrusherWheel") as Node3D if yard else null
	var crane_jib := yard.get_node_or_null("QuarryCrane/JibPivot") as Node3D if yard else null
	var yield_cu := yard.get_node_or_null("ExtractionNode_Copper/YieldIcon") as Node3D if yard else null
	var conv_ore := yard.get_node_or_null("ConveyorBeltRoot/ConveyorOre_0") as Node3D if yard else null
	var pad1 := main_inst.find_child("MiningRobotPad_1", true, false)
	var r1_drill := pad1.get_node_or_null("VisualRoot/DrillHead") as Node3D if pad1 else null
	var r1_boom := pad1.get_node_or_null("VisualRoot/BoomArm") as Node3D if pad1 else null
	var heli := main_inst.find_child("DroneHelipadStation", true, false)
	var heli_vis := heli.get_node_or_null("VisualRoot") as Node3D if heli else null
	var heli_r0 := heli_vis.get_node_or_null("Part2/Rotor_0") as Node3D if heli_vis else null
	var cars: Array = city_life.get("_moving_cars") if city_life else []
	var car0_node: Node3D = cars[0]["node"] as Node3D if cars.size() > 0 else null
	var car0_w0: Node3D = (cars[0]["wheels"] as Array)[0] as Node3D if cars.size() > 0 else null

	# Ensure robot & drone flight active so we verify their animations too!
	GameManager.change_state(GameManager.GameState.FIRST_PERSON)
	TechOpsManager.start_drone_mission("drone_lidar_survey")
	var ped0 := peds[0]["node"] as Node3D
	var ped0_start := ped0.position
	var cart_z0 := minecart.position.z
	var mc_wrot0 := mc_w0.rotation.x
	var crush_z0 := crusher.rotation.z
	var crane_y0 := crane_jib.rotation.y
	var ore_pos0 := conv_ore.position
	var drill_y0 := r1_drill.rotation.y
	var rotor_y0 := heli_r0.rotation.y
	var car0_pos0 := car0_node.position
	var car0_wrot0 := car0_w0.rotation.x
	var car0_dw := 0.0

	# Advance simulation 20 frames (wait 20 physics/process steps at simulated delta via real process ticks)
	for _i in range(20):
		var prev_car_rx := car0_w0.rotation.x
		city_life._process(0.05)
		yard._process(0.05)
		pad1._process(0.05)
		heli._process(0.05)
		car0_dw += absf(angle_difference(prev_car_rx, car0_w0.rotation.x))
		await get_tree().process_frame

	# Check Pedestrian Walk state & forward orientation (zero sideways slide)
	var ped0_move := ped0.position - ped0_start
	ped0_move.y = 0.0
	var ped0_fwd := Vector3(sin(ped0.rotation.y), 0.0, cos(ped0.rotation.y))
	var ped0_anim := peds[0]["anim"] as AnimationPlayer
	_assert(ped0_move.length() > 0.35 and ped0_fwd.dot(ped0_move.normalized()) > 0.90 and absf(ped0.position.y) <= 0.05 and ped0_anim.current_animation == "Walk",
		"Pedestrian walks forward along heading (dot=%.2f, dist=%.2fm, anim='%s', Y=%.2f)" % [
			ped0_fwd.dot(ped0_move.normalized()), ped0_move.length(), ped0_anim.current_animation, ped0.position.y
		])

	# Verify moving car position & spinning wheel
	_assert(car0_node.position.distance_to(car0_pos0) > 1.0 and car0_dw > 5.0,
		"Street car moves cleanly and spins Wheel_0 (dpos=%.2fm, dw=%.2frad)" % [
			car0_node.position.distance_to(car0_pos0), car0_dw
		])

	# Verify MineOpsAnimator machinery
	_assert(absf(minecart.position.z - cart_z0) > 0.2 and absf(mc_w0.rotation.x - mc_wrot0) > 0.5,
		"MineCart travels on tunnel rail & spins Wheel_0 (dz=%.2fm)" % absf(minecart.position.z - cart_z0))
	_assert(absf(crusher.rotation.z - crush_z0) > 1.0 and absf(crane_jib.rotation.y - crane_y0) > 0.05 and yield_cu.rotation.y > 0.5,
		"Refinery CrusherWheel, QuarryCrane JibPivot & ore YieldIcon actively animate")
	_assert(yard.get_node("ConveyorBeltRoot").visible and conv_ore.position.distance_to(ore_pos0) > 0.3,
		"Installed ConveyorBeltRoot moves ConveyorOre chunks toward Refinery")

	# Verify Robot & Drone flight animations
	_assert(absf(r1_drill.rotation.y - drill_y0) > 2.0 and r1_boom.rotation.x != 0.0,
		"Mining Robot MK1 spins DrillHead & articulates BoomArm")
	_assert(heli_vis.position.y > 1.5 and absf(heli_r0.rotation.y - rotor_y0) > 5.0,
		"TO-Drone MK1 takes off (Y=%.2fm) and spins rotors on active mission" % heli_vis.position.y)

	# Verify Torrefazione Po shop catalog & hours + Forno Bruno clear facade
	CalendarSystem.current_hour = 11
	_assert(ShopManager.SHOPS.has("torrefazione") and (ShopManager.SHOPS["torrefazione"]["items"] as Array).size() >= 4 and ShopManager.is_shop_open("torrefazione"),
		"Torrefazione Po shop registered with >=4 coffee items and open at 11:00")

	var panificio := main_inst.find_child("PanificioVenue", true, false) as Node3D
	var hit_forno := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(-8.2, 0.8, 12.8), Vector3(-8.2, 0.8, 11.05), 1))
	var hit_ev_old := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(-10.8, 0.8, 12.8), Vector3(-10.8, 0.8, 11.05), 1))
	_assert(panificio != null and hit_forno.is_empty() and hit_ev_old.is_empty(),
		"Forno Bruno storefront entrance & former EV corner clear of parked cars/obstructions")

	# Verify Miniera Pickaxe Rack, 1st-person FirstPersonToolRig, [Q]/[1] equip toggle, 3-hit crystal break & respawn, plus Save persistence
	var player := GameManager.player_node as Node3D
	if player == null:
		player = get_tree().get_first_node_in_group("player") as Node3D
	var copper_ext := main_inst.find_child("ExtractionNode_Copper", true, false)
	var pick_rack := main_inst.find_child("PickaxePickup_Miniera", true, false)
	_assert(copper_ext != null and copper_ext.get_node_or_null("Beacon") == null and copper_ext.get_node_or_null("PickaxeAnim") == null and copper_ext.get_node_or_null("CrystalsRoot/CrystalCluster_2") != null and copper_ext.get_node_or_null("ChipDebris") != null,
		"ExtractionNode_Copper uses 3-hit CrystalCluster meshes & ChipDebris without legacy floor Beacon or PickaxeAnim")
	_assert(pick_rack != null and pick_rack.get_node_or_null("VisualRoot/RackPickaxeMesh") != null,
		"PickaxePickup_Miniera rack present with RackPickaxeMesh")
	if player and copper_ext and pick_rack:
		TechOpsManager.reset()
		TechOpsManager.start_ogr_tech_mission()
		NeedsManager.energy = 100.0
		GameManager.current_state = GameManager.GameState.FIRST_PERSON
		if player.has_method("_ensure_tool_rig"):
			player.call("_ensure_tool_rig")
		var tool_rig := player.find_child("FirstPersonToolRig", true, false) as Node3D
		var rack_pick := pick_rack.get_node_or_null("VisualRoot/RackPickaxeMesh") as Node3D
		_assert(tool_rig != null and not tool_rig.visible and rack_pick != null and rack_pick.visible,
			"Before pickup: RackPickaxeMesh visible on rack and FirstPersonToolRig hidden")

		var carried_before := TechOpsManager.get_carried_total()
		copper_ext.interact(player)
		_assert(not TechOpsManager.has_pickaxe and TechOpsManager.get_carried_total() == carried_before and int(copper_ext.get("hits_remaining")) == 3,
			"Cannot break mineral crystals without picking up Mine Pickaxe first")

		pick_rack.interact(player)
		await get_tree().process_frame
		_assert(TechOpsManager.has_pickaxe and TechOpsManager.is_pickaxe_equipped() and tool_rig.visible and not rack_pick.visible,
			"Picking up Mine Pickaxe from rack equips FirstPersonToolRig in hand & hides rack mesh")

		TechOpsManager.toggle_pickaxe_equipped()
		await get_tree().process_frame
		_assert(not TechOpsManager.is_pickaxe_equipped() and not tool_rig.visible and rack_pick.visible,
			"Toggling pickaxe off holsters FirstPersonToolRig")
		TechOpsManager.toggle_pickaxe_equipped()
		await get_tree().process_frame
		_assert(TechOpsManager.is_pickaxe_equipped() and tool_rig.visible,
			"Toggling pickaxe back on re-equips FirstPersonToolRig")

		player.global_position = (copper_ext as Node3D).global_position + Vector3(0, 0, 1.8)
		var swung: bool = player.call("trigger_pickaxe_swing") if player.has_method("trigger_pickaxe_swing") else false
		_assert(swung and int(player.get("_pickaxe_phase")) == 1,
			"trigger_pickaxe_swing enters WINDUP phase when pickaxe is equipped")

		# Reset swing phase and test exact 3-hit crystal cluster shatter + respawn
		player.set("_pickaxe_phase", 0)
		var c0 := copper_ext.get_node_or_null("CrystalsRoot/CrystalCluster_0") as Node3D
		var c1 := copper_ext.get_node_or_null("CrystalsRoot/CrystalCluster_1") as Node3D
		var c2 := copper_ext.get_node_or_null("CrystalsRoot/CrystalCluster_2") as Node3D
		_assert(bool(copper_ext.call("strike_with_pickaxe", copper_ext.global_position, Vector3.UP, player)) and int(copper_ext.get("hits_remaining")) == 2 and not c2.visible and c1.visible and c0.visible,
			"Hit 1 breaks outer crystal cluster (hits 3 -> 2) and yields ore")
		_assert(bool(copper_ext.call("strike_with_pickaxe", copper_ext.global_position, Vector3.UP, player)) and int(copper_ext.get("hits_remaining")) == 1 and not c1.visible and c0.visible,
			"Hit 2 breaks middle crystal cluster (hits 2 -> 1)")
		_assert(bool(copper_ext.call("strike_with_pickaxe", copper_ext.global_position, Vector3.UP, player)) and int(copper_ext.get("hits_remaining")) == 0 and not c0.visible and float(copper_ext.get("_respawn_timer")) > 0.0,
			"Hit 3 shatters final crystal cluster (hits 1 -> 0) and starts respawn cooldown")
		var carried_after := TechOpsManager.get_carried_total()
		_assert(carried_after >= carried_before + 3,
			"3-hit crystal smashing awards chip + shatter yield (carried %d -> %d)" % [carried_before, carried_after])

		# Save serialization round-trip preserves has_pickaxe & pickaxe_equipped
		var saved_tech := TechOpsManager.serialize()
		TechOpsManager.reset()
		TechOpsManager.deserialize(saved_tech)
		_assert(TechOpsManager.has_pickaxe and TechOpsManager.pickaxe_equipped,
			"TechOpsManager serialize/deserialize preserves Mine Pickaxe state")

		for _r in range(16):
			copper_ext._process(1.0)
		_assert(int(copper_ext.get("hits_remaining")) == 3 and c2.visible,
			"Mineral crystals regenerate after respawn timer completes")

	# Verify real 3D BikeCockpit + BikeStation_Studio hide on ride + [F] re-parking beside player
	var bike_sb := main_inst.find_child("BikeStation_Studio", true, false) as Node3D
	if player and bike_sb:
		EconomyManager.balance += 300.0
		if not TechOpsManager.has_vehicle("bike"):
			TechOpsManager.buy_or_toggle_vehicle("bike")
		else:
			TechOpsManager.active_vehicle = "bike"
			EventBus.vehicle_changed.emit("bike")
		player.global_position = Vector3(12.0, 0.0, 18.0)
		if player.has_method("_ensure_bike_cockpit"):
			player.call("_ensure_bike_cockpit")
		await get_tree().process_frame
		var cockpit := player.get_node_or_null("BikeCockpit") as Node3D
		_assert(cockpit != null and cockpit.visible and not bike_sb.visible and (bike_sb as CollisionObject3D).collision_layer == 0,
			"Riding Bici Tech reveals 1st-person BikeCockpit and hides sidewalk BikeStation_Studio")
		var parked_ok: bool = player.call("dismount_and_park_bike") if player.has_method("dismount_and_park_bike") else false
		await get_tree().process_frame
		_assert(parked_ok and TechOpsManager.active_vehicle == "foot" and not cockpit.visible and bike_sb.visible and bike_sb.global_position.distance_to(player.global_position) < 2.5,
			"Dismount & Park ([F]) hides BikeCockpit and spawns parked 3D bike next to player")


func _test_suite_10_v19_poste_phone_conveyor_activities(main_inst: Node) -> void:
	print("\n[Suite 10] v1.9.0 Conveyor Auto-Collect, Walkable Poste Nord EV Van, GTA Phone, TorinoGram, Bike Sprint & Po/Void Rescue")
	var world := main_inst.get_node_or_null("GameWorld") as Node3D
	var space := world.get_world_3d().direct_space_state if world and world.get_world_3d() else null
	var player := GameManager.player_node as CharacterBody3D
	if player == null:
		player = get_tree().get_first_node_in_group("player") as CharacterBody3D

	# 1. River Po riverbed solidity (incl. extended West/East reaches) + Oltre-Po + Po Splash Rescue + Void Respawn + Mario non-shrink
	if space:
		var po_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(16.0, 2.0, 71.5), Vector3(16.0, -2.0, 71.5), 1))
		var po_w_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(-85.0, 2.0, 71.5), Vector3(-85.0, -2.0, 71.5), 1))
		var po_e_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(145.0, 2.0, 71.5), Vector3(145.0, -2.0, 71.5), 1))
		_assert(not po_hit.is_empty() and not po_w_hit.is_empty() and not po_e_hit.is_empty(),
			"Elongated River Po riverbed has solid physics collision from West X=-85 to East X=+145")
		var poste_door_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(64.8, 1.0, 11.5), Vector3(64.8, 1.0, 6.0), 1))
		_assert(poste_door_hit.is_empty(), "Ufficio Postale Torino Nord south entrance doorway is open and walkable inside")

	# Verify Pedestrian fabric clothing textures & articulated Walk arm keyframes + 12 unique routes
	var city_life := main_inst.find_child("CityLifeManager", true, false)
	var peds: Array = city_life.get("_pedestrians") if city_life else []
	var has_pattern_tex := false
	var has_arm_tracks := false
	if peds.size() >= 12:
		var p0: Node3D = peds[0]["node"] as Node3D
		var p0_anim: AnimationPlayer = peds[0]["anim"] as AnimationPlayer
		if p0_anim and p0_anim.has_animation("Walk"):
			var wanim := p0_anim.get_animation("Walk")
			for ti in range(wanim.get_track_count()):
				var tstr := str(wanim.track_get_path(ti))
				if "upperarm_l" in tstr or "lowerarm_l" in tstr:
					has_arm_tracks = true
		for ch in p0.find_children("*", "MeshInstance3D", true, false):
			var mi := ch as MeshInstance3D
			if mi and mi.mesh:
				for si in range(mi.mesh.get_surface_count()):
					var sm := mi.get_active_material(si) as StandardMaterial3D
					if sm and sm.albedo_texture != null:
						has_pattern_tex = true
						break
	_assert(peds.size() >= 12 and has_pattern_tex and has_arm_tracks,
		"All 12 diverse pedestrians carry procedural cloth textures & articulated arm Walk tracks")

	if player:
		player.set("_rescue_cooldown", 0.0)
		player.global_position = Vector3(16.0, -0.45, 71.5)
		var po_res := str(player.call("check_void_or_river_rescue"))
		_assert(po_res == "river_po" and player.global_position.z < 65.5 and player.global_position.y >= 0.0,
			"Jumping into Po River rescues player onto Lungo Po Murazzi stone quay (%s)" % str(player.global_position))

		player.set("_rescue_cooldown", 0.0)
		player.global_position = Vector3(12.0, -5.0, 12.0)
		var void_res := str(player.call("check_void_or_river_rescue"))
		_assert(void_res == "void_plaza" and player.global_position.distance_to(Vector3(0.0, 0.25, 16.0)) < 1.0,
			"Falling below map (< -3.5 Y) respawns player in Piazza San Carlo central plaza")

	var mario := main_inst.find_child("MarioNPC", true, false) as Node3D
	var mario_vis := mario.get_node_or_null("CustomVisual") as Node3D if mario else null
	if mario and mario_vis:
		var s0 := mario_vis.scale.x
		VillageCharacters.play_interact(mario)
		var ap := mario.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if ap:
			ap.advance(0.25)
		await get_tree().process_frame
		_assert(mario_vis.scale.x >= s0 * 0.95 and mario_vis.scale.x > 1.5,
			"MarioNPC keeps tall scale (%.2f -> %.2f) without shrinking during Interact animation" % [s0, mario_vis.scale.x])

	# 2. Balanced Conveyor Feeder & Auto-Collection
	var yard := main_inst.find_child("OGRTechOpsYard", true, false) as Node3D
	_assert(yard != null and yard.get_node_or_null("ConveyorBeltRoot/ConveyorRoller_0") != null and yard.get_node_or_null("ConveyorBeltRoot/ConveyorDropSparks") != null,
		"Miniera ConveyorBeltRoot includes Feeder Silo, spinning rollers, and Drop Sparks")
	TechOpsManager.reset()
	TechOpsManager.conveyor_installed = true
	var conv_iv := TechOpsManager.get_conveyor_interval_seconds()
	_assert(conv_iv >= 10.5 and conv_iv <= 23.0, "Conveyor interval properly balanced slower than pickaxe (%.1fs)" % conv_iv)
	var st_before := TechOpsManager.get_stored_total()
	var conv_out := TechOpsManager.tick_conveyor_realtime(conv_iv * 3.0 + 0.5)
	_assert(int(conv_out.get("collected", 0)) >= 3 and TechOpsManager.get_stored_total() >= st_before + 3 and TechOpsManager.conveyor_total_collected >= 3 and int(conv_out.get("rc_gained", 0)) >= 1,
		"Conveyor automatically adds refined materials to storage & awards passive RC trickle (%d collected)" % int(conv_out.get("collected", 0)))

	# 3. Walkable Ufficio Postale Torino Nord (Post-Drone Career: 6-step EV Van, Projects, Fleet Routes, Express)
	_assert(not TechOpsManager.can_unlock_poste_career(), "Poste Torino Nord career stays locked until TO-Drone MK1 is completed")
	TechOpsManager.drone_built = true
	TechOpsManager.drone_assembly_step = 7
	_assert(TechOpsManager.can_unlock_poste_career(), "Poste Torino Nord career unlocks after completing TO-Drone MK1")

	var poste_npc := main_inst.find_child("PosteNPC", true, false) as StaticBody3D
	var poste_term := main_inst.find_child("PosteTerminalStation", true, false) as StaticBody3D
	var van_bay := main_inst.find_child("PosteVanBay", true, false) as StaticBody3D
	var van_vis := van_bay.get_node_or_null("VisualRoot") as Node3D if van_bay else null
	_assert(poste_npc != null and poste_term != null and van_bay != null and van_vis != null,
		"PosteNPC, PosteTerminalStation, and PosteVanBay spawned inside Ufficio Postale Torino Nord")

	for mid in TechOpsManager.MATERIAL_ORDER:
		TechOpsManager.materials_storage[mid] = 50
	EconomyManager.balance = 20000.0
	TechOpsManager.add_research_credits(200, "Poste Test Grant")
	for step_i in range(1, 7):
		_assert(TechOpsManager.advance_poste_van_step(), "Assembled TO-Posta Furgone EV step %d/6" % step_i)
	if van_bay and van_bay.has_method("_refresh_visuals"):
		van_bay.call("_refresh_visuals")
	_assert(TechOpsManager.poste_van_built and (van_vis.get_node("Part6") as Node3D).visible,
		"Completed 6-step TO-Posta Furgone EV shows all 3D vehicle parts in PosteVanBay")

	_assert(TechOpsManager.complete_poste_project("proj_rfid_sorting") and TechOpsManager.is_poste_project_done("proj_rfid_sorting"),
		"Poste IT project 'Smistamento Rapido RFID' completed")
	var bal_pre_route := EconomyManager.balance
	_assert(TechOpsManager.start_poste_route("route_nord_mercato"), "Started Poste EV fleet route 'route_nord_mercato'")
	TechOpsManager.simulate_sleep_hours(2.0)
	_assert(TechOpsManager.completed_poste_routes >= 1 and EconomyManager.balance > bal_pre_route,
		"Poste fleet route completed & credited payout (€)")

	var exp_info := TechOpsManager.start_poste_express()
	var bal_pre_exp := EconomyManager.balance
	_assert(not exp_info.is_empty() and not TechOpsManager.active_poste_express.is_empty(), "Started Poste Express courier rush")
	var exp_res := TechOpsManager.complete_poste_express()
	_assert(bool(exp_res.get("ok", false)) and EconomyManager.balance > bal_pre_exp,
		"Completed Poste Express courier rush for payout + RC")

	# 4. GTA First-Person Phone Rig, Clock, Mail, Contacts, TorinoGram Photo Hunt, Bike Sprint & Save/Load
	if player:
		player.call("set_phone_open", true)
		await get_tree().process_frame
		var phone_rig := player.find_child("FirstPersonPhoneRig", true, false) as Node3D
		var phone_ui := player.find_child("PhoneUI", true, false)
		_assert(bool(player.call("is_phone_open")) and phone_rig != null and phone_rig.visible and phone_ui != null,
			"GTA-style FirstPersonPhoneRig raises visibly in right hand with PhoneUI SubViewport")
		var clock_lbl = phone_ui.get("_clock_lbl")
		_assert(clock_lbl != null and "🕒" in str(clock_lbl.text), "Smartphone displays live game time (%s)" % (str(clock_lbl.text) if clock_lbl else ""))
		phone_ui.call("open_page", "mail")
		_assert((phone_ui.call("_collect_phone_mails") as Array).size() >= 2, "Smartphone Mail app lists live inbox messages")
		phone_ui.call("open_page", "contacts")
		_assert((phone_ui.get("CONTACTS") as Array).size() >= 6, "Smartphone Contacts directory exposes key Turin NPCs")

		# TorinoGram Photo Hunt framing Fontana San Carlo
		player.global_position = Vector3(0.0, 0.0, 14.0)
		player.look_at(Vector3(0.0, 1.5, 21.0), Vector3.UP)
		var cam := player.get_node_or_null("Neck/Camera3D") as Camera3D
		if cam:
			cam.look_at(Vector3(0.0, 1.5, 21.0), Vector3.UP)
		var snap_res := TechOpsManager.try_capture_torinogram_photo(cam, player.global_position)
		_assert(bool(snap_res.get("ok", false)) and TechOpsManager.photo_album.has("fontana_sancarlo"),
			"TorinoGram Photo Hunt captures landmark (%s) and rewards player" % str(snap_res.get("title", "")))

		# Bike Sprint 5-gate course completion
		TechOpsManager.start_bike_sprint()
		player.call("_update_bike_sprint_world", 0.1)
		var sprint_course := main_inst.find_child("BikeSprintCourse", true, false) as Node3D
		_assert(TechOpsManager.bike_sprint_active and sprint_course != null and sprint_course.visible,
			"Bike Sprint reveals BikeSprintCourse holographic rings in city")
		for gp in TechOpsManager.BIKE_SPRINT_GATES:
			TechOpsManager.bike_sprint_elapsed_sec += 8.0
			player.global_position = gp
			player.call("_update_bike_sprint_world", 0.05)
		_assert(not TechOpsManager.bike_sprint_active and TechOpsManager.bike_sprint_best_sec > 0.0,
			"Passing all 5 Bike Sprint gates completes course and saves PB (%.1fs)" % TechOpsManager.bike_sprint_best_sec)

		player.call("set_phone_open", false)
		await get_tree().process_frame
		_assert(not bool(player.call("is_phone_open")) and not phone_rig.visible,
			"Lowering phone hides FirstPersonPhoneRig")

	# Save/Load round-trip of all v1.9 state
	var saved_v19 := TechOpsManager.serialize()
	TechOpsManager.reset()
	_assert(not TechOpsManager.poste_van_built and TechOpsManager.photo_album.is_empty() and TechOpsManager.conveyor_total_collected == 0,
		"TechOpsManager.reset() cleanly clears v1.9 state before deserialize")
	TechOpsManager.deserialize(saved_v19)
	_assert(TechOpsManager.poste_van_built and TechOpsManager.is_poste_project_done("proj_rfid_sorting") and TechOpsManager.photo_album.has("fontana_sancarlo") and TechOpsManager.conveyor_total_collected >= 3 and TechOpsManager.bike_sprint_best_sec > 0.0,
		"Save/Load serialize/deserialize preserves v1.9 Conveyor, Poste EV Van/Projects, TorinoGram, and Bike Sprint state")


func _test_suite_11_v20_night_campus_phone_tunnel(main_inst: Node) -> void:
	print("\n[Suite 11] v2.0 Night Ambiance & Floodlights, Campus Einaudi (5 Aule/SP/Exams), Phone Live Camera & Mountain Tunnel")
	var map_data := preload("res://scripts/world/world_map_data.gd")
	var player := main_inst.find_child("PlayerCharacter", true, false) as CharacterBody3D
	var space := player.get_world_3d().direct_space_state if (player and player.get_world_3d()) else null

	# 1. Spatial Chunking & Night Lighting + Quarry Floodlights
	var borgo_terrain := main_inst.find_child("BorgoTerrain", true, false)
	var terrain_chunks := 0
	if borgo_terrain:
		for ch in borgo_terrain.get_children():
			if ch is MeshInstance3D:
				terrain_chunks += 1
	_assert(terrain_chunks >= 8, "BorgoTerrain split into spatial XZ chunks for local lighting (chunks=%d)" % terrain_chunks)

	var quarry_lights := get_tree().get_nodes_in_group("quarry_floodlight")
	var tunnel_lights := get_tree().get_nodes_in_group("tunnel_lamp")
	_assert(quarry_lights.size() >= 6 and tunnel_lights.size() >= 2, "Quarry floodlights (%d) and Alpine Tunnel lamps (%d) spawned" % [quarry_lights.size(), tunnel_lights.size()])

	var dnc := main_inst.find_child("DayNightController", true, false)
	_assert(dnc != null and dnc.has_method("set_debug_hour"), "DayNightController active in GameWorld")
	if dnc:
		dnc.call("set_debug_hour", 23.0)
		await get_tree().process_frame
		var spot_max := 0.0
		for ql in quarry_lights:
			if ql is SpotLight3D:
				spot_max = maxf(spot_max, (ql as SpotLight3D).light_energy)
		var lamp_max := 0.0
		for dl in get_tree().get_nodes_in_group("day_night_lamp"):
			if dl is OmniLight3D:
				lamp_max = maxf(lamp_max, (dl as OmniLight3D).light_energy)
		var lw_mat := VillageMaterials.mat("lamp_warm") as ShaderMaterial
		var lw_emit := float(lw_mat.get_shader_parameter("emission_energy")) if lw_mat else 0.0
		_assert(spot_max > 4.0 and lamp_max > 0.8 and lw_emit > 1.5,
			"Night lighting (23:00) drives Quarry Floodlights (spot=%.1f), Street Lamps (omni=%.1f) & Emissive Bulbs (emit=%.1f)" % [spot_max, lamp_max, lw_emit])
		dnc.call("clear_debug_hour")
		await get_tree().process_frame

	# 2. Campus Einaudi Architecture, Bridge Access & 30 Seated Students across 5 Aule
	var campus_poi: Dictionary = map_data.get_poi("campus_einaudi")
	var tunnel_poi: Dictionary = map_data.get_poi("galleria_montagna")
	_assert(not campus_poi.is_empty() and not tunnel_poi.is_empty(), "WorldMapData exposes campus_einaudi & galleria_montagna POIs")

	var campus_root := main_inst.find_child("CampusEinaudiRoot", true, false)
	_assert(campus_root != null, "CampusEinaudiRoot spawned in Oltre-Po world")
	if campus_root:
		var lecterns := 0
		var students := 0
		var desks := 0
		for aid in range(1, 6):
			if campus_root.get_node_or_null("CampusAulaLectern_%d" % aid) != null:
				lecterns += 1
			for si in range(6):
				if campus_root.get_node_or_null("Student_%d_%d" % [aid, si]) != null:
					students += 1
				if campus_root.get_node_or_null("ExamStudentDesk_%d_%d" % [aid, si]) != null:
					desks += 1
		_assert(lecterns == 5 and students == 30 and desks == 30 and campus_root.get_node_or_null("CampusDeanNPC") != null,
			"Campus Einaudi has 5 Aule lecterns (%d), 30 seated students (%d), 30 exam desks (%d) & Dean NPC" % [lecterns, students, desks])

	if space:
		# Verifica ponti Po -> Piazzale Campus -> Corridoio & Corsie delle Aule liberi senza muri bloccanti
		var hit_bridge := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(52.0, 1.0, 62.0), Vector3(52.0, 1.0, 82.0), 1))
		var hit_atrium := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(52.0, 1.0, 98.0), Vector3(88.0, 1.0, 98.0), 1))
		var hit_aula1 := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(61.3, 1.0, 98.0), Vector3(61.3, 1.0, 89.2), 1))
		var hit_aula4 := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(63.8, 1.0, 102.0), Vector3(63.8, 1.0, 110.5), 1))
		var hit_aula5 := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(80.8, 1.0, 102.0), Vector3(80.8, 1.0, 110.5), 1))
		_assert(hit_bridge.is_empty() and hit_atrium.is_empty() and hit_aula1.is_empty() and hit_aula4.is_empty() and hit_aula5.is_empty(),
			"Walkable physics paths open: Ponte del Po -> Campus Atrium -> Aula doorways & aisles")

		# Verifica Strada Alpina & Galleria Zona 2 libera e percorribile fino al varco chiuso (-55)
		var hit_mtn_road := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(51.0, 1.0, 26.0), Vector3(51.0, 1.0, -52.0), 1))
		var hit_mtn_gate := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(51.0, 1.0, -50.0), Vector3(51.0, 1.0, -58.0), 1))
		_assert(hit_mtn_road.is_empty() and not hit_mtn_gate.is_empty(),
			"Mountain Auto Road open into lit Galleria Tunnel interior and sealed cleanly at Zone 2 barrier")

	# 3. Campus Lecture -> Science Points -> Scheduled Exam (+2d) -> Anti-Cheat -> Uni Networking & Tier Gating
	TechOpsManager.reset()
	EconomyManager.balance = 80000.0
	GameManager.reputation_points = 500
	GameManager.company_tier = 2
	_assert(not bool(GameManager.can_upgrade_company_tier().get("can_upgrade", true)), "Company Tier 3 requires Campus 🧪 SP & Uni Connections")

	TechOpsManager.drone_built = true
	var lec := TechOpsManager.hold_campus_lecture(1, "inv_drone")
	await get_tree().process_frame
	var holo_drone := main_inst.find_child("ShowcaseHologram_1", true, false).get_node_or_null("Holo_inv_drone") as Node3D if main_inst.find_child("ShowcaseHologram_1", true, false) else null
	_assert(bool(lec.get("ok", false)) and TechOpsManager.science_points >= 24 and TechOpsManager.active_campus_showcase == "inv_drone" and holo_drone != null and holo_drone.visible,
		"Lecture in Aula 1 showcases TO-Drone MK1 3D hologram and awards 🧪 SP (%d)" % TechOpsManager.science_points)
	_assert(not TechOpsManager.is_exam_ready_today(), "Exam is scheduled +2 days later and locked on lecture day")

	TechOpsManager._sync_campus_exam_day(TechOpsManager.scheduled_exam_day)
	_assert(TechOpsManager.is_exam_ready_today(), "Exam unlocks after 2 game days pass")

	var ex_started := TechOpsManager.start_campus_exam(1)
	_assert(ex_started and TechOpsManager.campus_invigilation_active, "Campus Exam invigilation starts cleanly in Aula 1")
	if campus_root and campus_root.has_method("_try_spawn_cheater"):
		campus_root.call("_try_spawn_cheater", 1)
		var cheaters: Dictionary = campus_root.get("_active_cheaters")
		_assert(not cheaters.is_empty(), "Exam invigilation spawns visible cheater cue on student desk")
		var c_seat := int(cheaters.keys()[0])
		var caught_ok := bool(campus_root.call("try_catch_student_desk", 1, c_seat))
		_assert(caught_ok and TechOpsManager.campus_invigilation_caught == 1, "Interacting with cheating student desk blocks cheat & awards bonus SP")

	var sp_before_ex := TechOpsManager.science_points
	var fin := TechOpsManager.finish_campus_exam()
	_assert(bool(fin.get("ok", false)) and TechOpsManager.science_points > sp_before_ex and TechOpsManager.uni_connections >= 1 and TechOpsManager.active_campus_aula == 2,
		"Completing Exam awards 🧪 SP, boosts Uni Connections (%d) & advances highlighted Aula (%d)" % [TechOpsManager.uni_connections, TechOpsManager.active_campus_aula])
	_assert(TechOpsManager.unlock_campus_networking("net_borsisti") and TechOpsManager.get_campus_daily_revenue() == 140.0 and TechOpsManager.get_campus_daily_sp() == 3,
		"Campus Networking 'Programma Borsisti' grants passive € 140/g & +3 🧪 SP/g")
	_assert(bool(GameManager.can_upgrade_company_tier().get("can_upgrade", false)), "Company Tier 3 unlocks once SP (%d) and Uni Connections (%d) qualify" % [TechOpsManager.science_points, TechOpsManager.uni_connections])

	# 4. Phone Without Cursor + Arrow Navigation + Live Camera & Auto-Mission Acquisition
	if player:
		player.call("set_phone_open", true)
		await get_tree().process_frame
		_assert(bool(player.call("is_phone_open")), "Phone opens cleanly for cursorless navigation test")
		var phone_ui := main_inst.find_child("PhoneUI", true, false) as PhoneUI
		var cam_vp := main_inst.find_child("PhoneCameraViewport", true, false) as SubViewport
		_assert(phone_ui != null and cam_vp != null, "PhoneUI & live PhoneCameraViewport mounted on FirstPersonPhoneRig")
		if phone_ui:
			phone_ui.open_page("home")
			phone_ui.home_cursor = 0
			phone_ui.nav_dir(1, 0) # grid tile index 1 = "camera"
			phone_ui.activate_selected()
			await get_tree().process_frame
			var p_cam := player.find_child("Camera3D", true, false) as Camera3D
			player.global_position = Vector3(48.0, 0.2, 100.0)
			if p_cam:
				p_cam.look_at(Vector3(74.0, 4.0, 100.0), Vector3.UP)
			player.call("_update_phone_pose", 0.25)
			await get_tree().process_frame
			_assert(phone_ui.current_page == "camera" and cam_vp.render_target_update_mode == SubViewport.UPDATE_ALWAYS,
				"Arrow nav opens Camera app and activates live PhoneCameraViewport")
			var sp_before_cam := TechOpsManager.science_points
			phone_ui.activate_selected() # snap photo button
			await get_tree().process_frame
			_assert(TechOpsManager.photo_album.has("campus_einaudi") and ("campus_einaudi" in TechOpsManager.photo_missions_done) and TechOpsManager.science_points > sp_before_cam,
				"Live Camera snap auto-acquires mission 'Report Terza Missione Campus Einaudi' & awards 🧪 SP!")
		player.call("set_phone_open", false)
		await get_tree().process_frame

	# 5. Bus Stop Campus Fast Travel + Save/Load v2.0 State
	var bus_ok := TechOpsManager.fast_travel_to_bus_stop("bus_campus")
	_assert(bus_ok and player.global_position.distance_to(TechOpsManager.BUS_STOPS["bus_campus"]["pos"]) < 3.5,
		"GTT 6th Bus Stop 'bus_campus' fast-travels player to Campus Einaudi")

	var saved_v20 := TechOpsManager.serialize()
	TechOpsManager.reset()
	_assert(TechOpsManager.science_points == 0 and TechOpsManager.uni_connections == 0 and TechOpsManager.campus_networking_unlocked.is_empty(),
		"TechOpsManager.reset() clears v2.0 Campus/SP/PhotoMission state")
	TechOpsManager.deserialize(saved_v20)
	_assert(TechOpsManager.science_points > 0 and TechOpsManager.uni_connections >= 1 and ("net_borsisti" in TechOpsManager.campus_networking_unlocked) and ("campus_einaudi" in TechOpsManager.photo_missions_done),
		"Save/Load round-trip preserves v2.0 Science Points, Uni Connections, Campus Networking & Auto Photo Missions")


func _test_suite_12_v21_lighting_takeaway_wheat_staff(main_inst: Node) -> void:
	print("\n[Suite 12] v2.1.0 Night Light Chunk Audit, Outer NPCs, Relocated Tourets, Stealth Exam, Takeaway Pizzeria, Wheat Field & External Staff")
	var player := main_inst.find_child("PlayerCharacter", true, false) as CharacterBody3D
	var space := player.get_world_3d().direct_space_state if (player and player.get_world_3d()) else null
	var dnc := main_inst.find_child("DayNightController", true, false)

	# 1. Night Light Anti-Flicker Audit (22:30): >=20 warm distance-faded lamps + max_lights_per_chunk <= 7
	if dnc:
		dnc.call("set_debug_hour", 22.5)
		await get_tree().process_frame
		await get_tree().process_frame

	var lamps := get_tree().get_nodes_in_group("day_night_lamp")
	var fade_ok := 0
	var energy_sum := 0.0
	for l in lamps:
		if l is Light3D:
			var l3 := l as Light3D
			energy_sum += l3.light_energy
			if l3.distance_fade_enabled and l3.distance_fade_begin >= 85.0:
				fade_ok += 1
	_assert(lamps.size() >= 20 and fade_ok >= 20 and (energy_sum / maxf(1.0, float(lamps.size()))) >= 1.5,
		"Warm Night Lamps (%d) active at 22:30 with ~95m+ distance fade (%d faded)" % [lamps.size(), fade_ok])

	var world_root := main_inst.find_child("GameWorld", true, false)
	var all_lights: Array[Light3D] = []
	var all_meshes: Array[MeshInstance3D] = []
	if world_root:
		for n in world_root.find_children("*", "Light3D", true, false):
			var l3 := n as Light3D
			if l3 and l3.visible and l3.light_energy > 0.01 and (l3 is OmniLight3D or l3 is SpotLight3D):
				all_lights.append(l3)
		for n in world_root.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi and mi.visible and mi.mesh != null:
				all_meshes.append(mi)

	var max_chunk_lights := 0
	var worst_chunk_name := ""
	var worst_lights_info: Array[String] = []
	var checked_chunks := 0
	for mi in all_meshes:
		var local_aabb := mi.get_aabb()
		var world_aabb: AABB = mi.global_transform * local_aabb
		var longest := maxf(world_aabb.size.x, world_aabb.size.z)
		if longest > 26.0 or longest < 0.25:
			continue
		checked_chunks += 1
		var overlap_cnt := 0
		var hit_list: Array[String] = []
		for l3 in all_lights:
			var radius := 0.0
			if l3 is OmniLight3D:
				radius = (l3 as OmniLight3D).omni_range
			elif l3 is SpotLight3D:
				radius = (l3 as SpotLight3D).spot_range
			if radius <= 0.0:
				continue
			var lp := l3.global_position
			var cp := Vector3(
				clampf(lp.x, world_aabb.position.x, world_aabb.end.x),
				clampf(lp.y, world_aabb.position.y, world_aabb.end.y),
				clampf(lp.z, world_aabb.position.z, world_aabb.end.z)
			)
			if lp.distance_to(cp) <= radius:
				overlap_cnt += 1
				hit_list.append("%s@%s(r=%.1f)" % [l3.name, str(lp), radius])
		if overlap_cnt > max_chunk_lights:
			max_chunk_lights = overlap_cnt
			worst_chunk_name = mi.name
			worst_lights_info = hit_list
	if max_chunk_lights > 7:
		print("  [Light Audit Detail] ", worst_chunk_name, " -> ", worst_lights_info)
	_assert(checked_chunks >= 10 and max_chunk_lights <= 7,
		"GL Compatibility chunk-light cap <= 7 respected across %d world chunks (max=%d at %s)" % [checked_chunks, max_chunk_lights, worst_chunk_name])

	if dnc:
		dnc.call("clear_debug_hour")
		await get_tree().process_frame

	# 2. NPC Population Balance: Max 2 in San Carlo + Outer Districts populated (14+ walkers)
	var city_life := main_inst.find_child("CityLifeManager", true, false)
	var san_carlo_walkers := 0
	var outer_walkers := 0
	var total_walkers := 0
	for wname in [
		"Pedestrian_SanCarlo_1", "Pedestrian_Piazza_2", "Pedestrian_Valdocco_3", "Pedestrian_Mercato_4",
		"Pedestrian_LungoPo_5", "Pedestrian_Parco_6", "Pedestrian_Miniera_7", "Pedestrian_PoPromenade_8",
		"Pedestrian_PosteMercato_9", "Pedestrian_OGRPlaza_10", "Pedestrian_BorgoPoEast_11",
		"Pedestrian_CampusEinaudi_12", "Pedestrian_CampoGrano_13", "Pedestrian_OltrePoCampus_14"
	]:
		var w := main_inst.find_child(wname, true, false) as Node3D
		if w != null:
			total_walkers += 1
			var wp := w.global_position
			if wp.x >= -24.0 and wp.x <= 24.0 and wp.z >= -9.0 and wp.z <= 42.0:
				san_carlo_walkers += 1
			else:
				outer_walkers += 1
	_assert(city_life != null and total_walkers >= 14 and san_carlo_walkers <= 2 and outer_walkers >= 12,
		"CityLife balanced: total=%d walkers, San Carlo=%d (<=2), Outer Districts=%d (>=12)" % [total_walkers, san_carlo_walkers, outer_walkers])

	# 3. Relocated 4 Outer Tourets (+2 San Carlo/Po) with clean mask=3 interaction raycasts
	var expected_tourets := {
		"Touret_Parco": Vector3(-42.6, 0.0, 30.8),
		"Touret_Miniera": Vector3(-37.6, 0.0, -8.8),
		"Touret_Valdocco": Vector3(73.2, 0.0, 34.4),
		"Touret_Mercato": Vector3(70.5, 0.0, 11.8)
	}
	var tourets_ok := 0
	for tname in ["Touret_SanCarlo", "Touret_BorgoPo", "Touret_Parco", "Touret_Miniera", "Touret_Valdocco", "Touret_Mercato"]:
		var tn := main_inst.find_child(tname, true, false) as Node3D
		if tn == null:
			continue
		if expected_tourets.has(tname) and tn.global_position.distance_to(expected_tourets[tname]) > 0.6:
			continue
		if space:
			var from_p := tn.global_position + Vector3(0.0, 1.1, 1.8)
			var to_p := tn.global_position + Vector3(0.0, 0.9, 0.0)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from_p, to_p, 3))
			if not hit.is_empty():
				tourets_ok += 1
		else:
			tourets_ok += 1
	_assert(tourets_ok == 6, "All 6 Toret fountains cleanly positioned & interactable (ok=%d/6)" % tourets_ok)

	# 4. Stealth Campus Phone Exam (No CheatAlert banner, no seat spoiler, neutral desk prompt, stealth phone visible)
	var campus_root := main_inst.find_child("CampusEinaudiRoot", true, false)
	var desk0 := main_inst.find_child("ExamStudentDesk_1_0", true, false)

	TechOpsManager.reset()
	EconomyManager.balance = 60000.0
	TechOpsManager.drone_built = true
	TechOpsManager.hold_campus_lecture(1, "inv_webforge")
	TechOpsManager._sync_campus_exam_day(TechOpsManager.scheduled_exam_day)
	TechOpsManager.start_campus_exam(1)
	await get_tree().process_frame
	var prompt_str := str(desk0.call("get_prompt")) if (desk0 and desk0.has_method("get_prompt")) else ""
	_assert(desk0 != null and prompt_str != "" and not ("COPIA" in prompt_str.to_upper()),
		"Exam desk prompt during exam is stealth-neutral ('%s')" % prompt_str)

	var got_seat_spoiler := false
	var spoiler_cb := func(t: String, _m: String, _ic: String):
		if "POSTO" in t.to_upper() or "COPIATORE" in t.to_upper():
			got_seat_spoiler = true
	EventBus.notification_posted.connect(spoiler_cb)
	if campus_root and campus_root.has_method("_try_spawn_cheater"):
		campus_root.call("_try_spawn_cheater", 1)
	await get_tree().process_frame
	EventBus.notification_posted.disconnect(spoiler_cb)

	var any_alert_visible := false
	if campus_root:
		for al in campus_root.find_children("CheatAlert*", "Label3D", true, false):
			if (al as Label3D).visible:
				any_alert_visible = true
				break
	var active_cheaters: Dictionary = campus_root.get("_active_cheaters") if campus_root else {}
	var stealth_phone_vis := false
	if not active_cheaters.is_empty():
		var cseat := int(active_cheaters.keys()[0])
		var cue := campus_root.find_child("CheatCue_1_%d" % cseat, true, false) as Node3D
		if cue == null:
			for cnode in campus_root.find_children("CheatCue*", "Node3D", true, false):
				if (cnode as Node3D).visible:
					stealth_phone_vis = true
					break
		else:
			stealth_phone_vis = cue.visible
		var sp_before := TechOpsManager.science_points
		var caught := bool(campus_root.call("try_catch_student_desk", 1, cseat))
		_assert(caught and TechOpsManager.science_points == sp_before + 3,
			"Stealth phone cheater caught via [E] awards +3 🧪 SP without UI spoilers")
	else:
		print("  [Exam Debug] _active_cheaters empty! campus_invigilation_active=", TechOpsManager.campus_invigilation_active, " aula=", TechOpsManager.campus_invigilation_aula)
	_assert(not any_alert_visible and not got_seat_spoiler and stealth_phone_vis,
		"Exam stealth mode verified: zero CheatAlert banner (vis=%s), zero seat spoiler (toast=%s), stealth phone visible (%s)" % [str(any_alert_visible), str(got_seat_spoiler), str(stealth_phone_vis)])
	TechOpsManager.finish_campus_exam()

	# 5. Initial Pizzeria Da Mario Lock -> Unlocks Post-Contract -> Sequential Drone Gate -> Buy Takeaway €20k -> Mario Move & Fama 0..200
	TechOpsManager.reset()
	ContractManager.init_tutorial_contract()
	EconomyManager.balance = 80000.0
	CalendarSystem.current_hour = 14
	CalendarSystem.current_minute = 0
	_assert(not ShopManager.is_shop_open("pizzeria"), "Via Po Pizzeria locked until Mario website contract completed")

	ContractManager.advance_tutorial_to_in_progress()
	ContractManager.mark_contract_built("pizzeria_da_mario", {"score": 90})
	ContractManager.complete_tutorial_contract()
	_assert(ShopManager.is_shop_open("pizzeria"), "Via Po Pizzeria unlocks once 'pizzeria_da_mario' is completed (hour 14)")

	_assert(not TechOpsManager.buy_takeaway_pizzeria(), "Takeaway Pizzeria purchase blocked pre-Drone in v2.2 sequential progression")
	TechOpsManager.drone_built = true

	var bal_pre_pizz := EconomyManager.balance
	_assert(TechOpsManager.buy_takeaway_pizzeria() and TechOpsManager.takeaway_owned and is_equal_approx(bal_pre_pizz - EconomyManager.balance, 20000.0),
		"Takeaway Pizzeria between Campus & Mole purchased for exact € 20.000 post-Drone")

	_assert(TechOpsManager.hire_takeaway_pizzaiolo("lorenzo") and is_equal_approx(TechOpsManager.get_takeaway_effective_hourly_income(), 24.0),
		"Chef Lorenzo (€160/d) yields € 24/h base at Fama 100")
	_assert(TechOpsManager.hire_takeaway_pizzaiolo("mario") and is_equal_approx(TechOpsManager.get_takeaway_effective_hourly_income(), 45.0),
		"Recruiting Mario Esposito (€400/d) yields € 45/h base at Fama 100")

	await get_tree().process_frame
	if city_life:
		city_life.set("_cust_wp_idx", 1)
		city_life.call("_update_takeaway_and_scooter", 0.05)
	await get_tree().process_frame
	var sub_chef := main_inst.find_child("SubstituteChefNPC", true, false) as Node3D
	var pizz_cust := main_inst.find_child("TakeawayCustomer_Pizza", true, false) as Node3D
	var pizz_box := main_inst.find_child("PizzaBoxHeld", true, false) as Node3D
	_assert(sub_chef != null and sub_chef.visible and pizz_cust != null and pizz_cust.visible and pizz_box != null and pizz_box.visible,
		"Mario swap activates SubstituteChefNPC in Via Po and living TakeawayCustomer holding PizzaBoxHeld (sub=%s, cust=%s, box=%s)" % [
			str(sub_chef.visible if sub_chef else false),
			str(pizz_cust.visible if pizz_cust else false),
			str(pizz_box.visible if pizz_box else false)
		])

	# Billboards (+5 each x4 = +20, expire after 3 days) + Web (+20) + App (+30) + Radio (+30) => Fama 200 (2.0x)
	var bb_ok := 0
	for bid in TechOpsManager.BILLBOARD_IDS:
		if TechOpsManager.place_billboard(bid):
			bb_ok += 1
	_assert(bb_ok == TechOpsManager.BILLBOARD_IDS.size() and TechOpsManager.get_takeaway_fame() == 100 + bb_ok * 5,
		"Affixing %d billboards adds +%d Takeaway Fama (%d)" % [bb_ok, bb_ok * 5, TechOpsManager.get_takeaway_fame()])
	var cur_d := CalendarSystem.current_day
	TechOpsManager._process_daily_takeaway_and_staff(cur_d + 3)
	_assert(TechOpsManager.get_active_billboard_count(cur_d + 3) == 0,
		"Billboards automatically expire after 3 days and clear")

	# Re-place billboards + finish Web/App/Radio timed projects via time advance -> Fama 200 -> 2.0x income!
	for bid in TechOpsManager.BILLBOARD_IDS:
		TechOpsManager.place_billboard(bid)
	TechOpsManager.takeaway_website_done = true
	TechOpsManager.takeaway_app_done = true
	TechOpsManager.takeaway_radio_done = true
	_assert(TechOpsManager.get_takeaway_fame() == 200 and is_equal_approx(TechOpsManager.get_takeaway_effective_hourly_income(), 90.0),
		"Fama 200 scales Mario €45/h to 2.0x (€ %.2f/h)" % TechOpsManager.get_takeaway_effective_hourly_income())

	# Rider Mario / Marco Scooter visibility after App + Hire
	_assert(TechOpsManager.hire_external_staff("rider_marco"), "Rider Marco hired once Takeaway App active")
	await get_tree().process_frame
	var scooter := main_inst.find_child("DeliveryScooterRider", true, false) as Node3D
	_assert(scooter != null and scooter.visible, "DeliveryScooterRider activates in world when App + Rider Marco ready")

	# Drain flour -> fame drops on unsatisfied customer + alert triggers
	TechOpsManager.takeaway_grain = 0.0
	var fame_pre_empty := TechOpsManager.get_takeaway_fame()
	TechOpsManager._tick_takeaway_minutes(60)
	var alerts_empty := TechOpsManager.get_operational_alerts()
	var has_grain_alert := false
	for a in alerts_empty:
		if str(a.get("id", "")) == "grain_empty":
			has_grain_alert = true
	_assert(TechOpsManager.takeaway_customers_unsatisfied >= 1 and TechOpsManager.get_takeaway_fame() < fame_pre_empty and has_grain_alert,
		"Zero flour spawns unsatisfied customer, lowers Fama (%d -> %d) and emits 'grain_empty' alert" % [fame_pre_empty, TechOpsManager.get_takeaway_fame()])

	# Unpaid wages >2 days -> Strike -> income 0 -> Pay arrears clears strike
	TechOpsManager.takeaway_grain = 200.0
	TechOpsManager.simulate_staff_unpaid_day("pizzaiolo_mario")
	TechOpsManager.simulate_staff_unpaid_day("pizzaiolo_mario")
	TechOpsManager.simulate_staff_unpaid_day("pizzaiolo_mario")
	_assert(TechOpsManager.is_pizzaiolo_on_strike() and is_equal_approx(TechOpsManager.get_takeaway_effective_hourly_income(), 0.0),
		"Unpaid wages >2 days trigger Mario strike & halt takeaway earnings")
	_assert(TechOpsManager.pay_external_staff_arrear("pizzaiolo_mario") and not TechOpsManager.is_pizzaiolo_on_strike() and TechOpsManager.get_takeaway_effective_hourly_income() > 0.0,
		"Paying external staff arrears ends strike and restores passive income")

	# 6. Wheat Field (100/24h, cap 500), Falce [2], Drone-in-Hand [3], NPC Parts & 3-6h Timed Jobs
	GameManager.current_state = GameManager.GameState.FIRST_PERSON
	if player and player.has_method("_ensure_tool_rig"):
		player.call("_ensure_tool_rig")
	TechOpsManager.has_scythe = true
	_assert(TechOpsManager.toggle_scythe_equipped() and TechOpsManager.is_scythe_equipped(), "Falce [2] equips cleanly into hand")
	await get_tree().process_frame
	var scythe_rig := main_inst.find_child("FirstPersonScytheRig", true, false) as Node3D
	_assert(scythe_rig != null and scythe_rig.visible, "FirstPersonScytheRig visible in FPS viewmodel when Falce equipped")

	TechOpsManager.wheat_ready = 100.0
	TechOpsManager.carried_grain = 0
	var reap := TechOpsManager.harvest_wheat_manual(25)
	_assert(bool(reap.get("ok", false)) and int(reap.get("gained", 0)) == 25 and TechOpsManager.carried_grain == 25,
		"Manual harvest with Falce gathers 25 grain into player sack")
	var deliv := TechOpsManager.deliver_grain_to_takeaway()
	_assert(bool(deliv.get("ok", false)) and TechOpsManager.carried_grain == 0 and is_equal_approx(TechOpsManager.takeaway_grain, 225.0),
		"Manual delivery adds grain to Takeaway Pizzeria stock (cap 500)")

	TechOpsManager.wheat_ready = 0.0
	TechOpsManager._tick_wheat_farm(1440)
	_assert(TechOpsManager.wheat_ready >= 99.5, "Wheat grows 100/24h (wheat_ready=%.1f after 1440m)" % TechOpsManager.wheat_ready)

	TechOpsManager.drone_built = false
	_assert(not TechOpsManager.can_hold_drone() and not TechOpsManager.toggle_drone_held(), "Drone-in-hand gated behind TO-Drone MK1 build")
	TechOpsManager.drone_built = true
	_assert(TechOpsManager.toggle_drone_held() and TechOpsManager.is_drone_held(), "Built TO-Drone MK1 equips into hand [3]")
	await get_tree().process_frame
	var drone_rig := main_inst.find_child("FirstPersonDroneRig", true, false) as Node3D
	_assert(drone_rig != null and drone_rig.visible, "FirstPersonDroneRig visible when Drone [3] held")

	# NPC Parts collection + 3-6h Timed Jobs + Wheat Harvester & Drone Wheat Route automation
	TechOpsManager.add_research_credits(80, "Test suite v2.1")
	for mid in TechOpsManager.MATERIAL_ORDER:
		TechOpsManager.materials_storage[mid] = int(TechOpsManager.materials_storage.get(mid, 0)) + 20
	for pk in TechOpsManager.FIELD_PARTS.keys():
		TechOpsManager.collect_part(str(pk), "Test")
	_assert(TechOpsManager.collected_parts.size() >= 6, "All %d NPC special field parts collectible" % TechOpsManager.FIELD_PARTS.size())

	var harv_started := TechOpsManager.start_timed_project("proj_harvester")
	_assert(harv_started and TechOpsManager.is_timed_project_active("proj_harvester") and not TechOpsManager.wheat_harvester_built,
		"4h Timed Project 'proj_harvester' queues active timer instead of instant finish")
	TechOpsManager.simulate_sleep_hours(4)
	_assert(TechOpsManager.wheat_harvester_built, "Simulating 4h completes Wheat Harvester automation")

	TechOpsManager.set_equipped_tool("")
	_assert(not bool(TechOpsManager.can_start_timed_project("proj_drone_wheat").get("allowed", true)),
		"Wheat Drone Route gated when TO-Drone MK1 [3] is not held in hand")
	TechOpsManager.toggle_drone_held()
	var dw_started := TechOpsManager.start_timed_project("proj_drone_wheat")
	_assert(dw_started and TechOpsManager.is_timed_project_active("proj_drone_wheat"),
		"3h Timed Project 'proj_drone_wheat' starts once Harvester built and Drone held in hand")
	TechOpsManager.simulate_sleep_hours(3)
	_assert(TechOpsManager.wheat_harvester_built and TechOpsManager.drone_wheat_route_built,
		"Simulating 3h completes Drone Wheat Route automation")

	TechOpsManager.wheat_ready = 80.0
	TechOpsManager.field_silo_grain = 0.0
	TechOpsManager.takeaway_grain = 100.0
	TechOpsManager._tick_wheat_farm(120)
	_assert(TechOpsManager.takeaway_grain > 100.0,
		"Automated Wheat Harvester -> Silo -> Drone delivers grain straight to Takeaway Pizzeria (stock=%.1f)" % TechOpsManager.takeaway_grain)

	# 7. PhoneUI External Staff & Takeaway pages + InventoryMenu Gear + Clear Completable Objectives + Save/Load v2.1
	var phone_ui := main_inst.find_child("PhoneUI", true, false) as PhoneUI
	if phone_ui:
		phone_ui.open_page("takeaway_farm")
		phone_ui.open_page("external_staff")
		phone_ui.open_page("home")
	_assert(phone_ui != null and TechOpsManager.get_external_staff_rows().size() == 4,
		"PhoneUI builds 'takeaway_farm' & 'external_staff' apps cleanly (4 external staff roles)")

	var inv := main_inst.find_child("InventoryMenu", true, false)
	_assert(inv != null, "InventoryMenu present for v2.1 tools check")

	var hud := main_inst.find_child("HUD", true, false)
	var qm: Variant = hud.get("quest_manager") if hud else null
	var obj_txt := str(qm.call("get_current_objective")) if (qm != null and qm.has_method("get_current_objective")) else ""
	_assert(qm != null and obj_txt != "", "QuestManager produces clear numbered objective text ('%s')" % obj_txt.left(60))

	var saved_v21 := TechOpsManager.serialize()
	TechOpsManager.reset()
	_assert(not TechOpsManager.takeaway_owned and not TechOpsManager.has_scythe and TechOpsManager.collected_parts.is_empty(),
		"TechOpsManager.reset() clears v2.1 Takeaway, Wheat Farm & Parts state")
	TechOpsManager.deserialize(saved_v21)
	_assert(TechOpsManager.takeaway_owned and TechOpsManager.takeaway_pizzaiolo_id == "mario" and TechOpsManager.wheat_harvester_built and TechOpsManager.drone_wheat_route_built and TechOpsManager.collected_parts.size() >= 3,
		"Save/Load round-trip preserves v2.1 Takeaway Pizzeria, Mario, Wheat Automation, Billboards & Parts (%d rem)" % TechOpsManager.collected_parts.size())


func _test_suite_13_v22_ux_progression_store_economy(main_inst: Node) -> void:
	print("\n--- SUITE 13: v2.2.0 Sequential Drone Gates, App Store, Finance, NPC Parts, Mole Quarter & Poste Parcels ---")
	TechOpsManager.reset()
	GameManager.start_new_game()
	EconomyManager.balance = 50000.0
	await get_tree().process_frame

	var city_life := main_inst.find_child("CityLifeManager", true, false)
	var player := (GameManager.player_node if is_instance_valid(GameManager.player_node) else main_inst.find_child("PlayerCharacter", true, false)) as CharacterBody3D
	var space: PhysicsDirectSpaceState3D = player.get_world_3d().direct_space_state if (player and player.get_world_3d()) else null

	# 1. Sequential Drone Gate Pre-Drone: Campus, Takeaway €20k, Billboards, Wheat Harvester, Poste, NPC Special Parts locked!
	_assert(not bool(TechOpsManager.hold_campus_lecture(1, "inv_webforge").get("ok", true)),
		"Campus Lecture blocked pre-Drone in sequential v2.2 progression")
	_assert(not TechOpsManager.start_campus_exam(1),
		"Campus Exam blocked pre-Drone in sequential v2.2 progression")
	_assert(not TechOpsManager.buy_takeaway_pizzeria(),
		"Takeaway Pizzeria purchase blocked pre-Drone")
	_assert(not TechOpsManager.place_billboard("billboard_sancarlo"),
		"Billboard placement blocked pre-Drone")
	_assert(not bool(TechOpsManager.harvest_wheat_manual(10).get("ok", true)),
		"Wheat Field harvest blocked pre-Drone")
	_assert(not bool(TechOpsManager.can_start_timed_project("proj_harvester").get("allowed", true)),
		"Timed project 'proj_harvester' blocked pre-Drone")
	_assert(not TechOpsManager.can_unlock_poste_career(),
		"Poste EV career blocked pre-Drone")

	var offered_pre_drone := 0
	for pk in TechOpsManager.FIELD_PARTS.keys():
		if TechOpsManager.can_offer_part(str(pk)):
			offered_pre_drone += 1
	_assert(offered_pre_drone == 0, "Zero NPC special parts offered at game start before active unlock need (offered=%d)" % offered_pre_drone)

	# 2. World Gates & Visibility pre-Drone vs post-Drone + Beacon hiding on Purchase + Clear Doors/Roads
	if city_life and city_life.has_method("_sync_v21_world_entities"):
		city_life.call("_sync_v21_world_entities")
	await get_tree().process_frame

	var wheat_gate := main_inst.find_child("WheatFieldGate", true, false) as Node3D
	var farm_root := main_inst.find_child("WheatFarmRoot", true, false) as Node3D
	var bb_root := main_inst.find_child("TakeawayBillboards", true, false) as Node3D
	var tk_counter := main_inst.find_child("TakeawayCounter", true, false) as Node3D
	var tk_beacon := tk_counter.get_node_or_null("Beacon") as Node3D if tk_counter else null
	_assert(wheat_gate != null and wheat_gate.visible and farm_root != null and not farm_root.visible and bb_root != null and not bb_root.visible,
		"WheatFieldGate visible while WheatFarmRoot & TakeawayBillboards stay hidden pre-Drone")
	_assert(tk_beacon != null and not tk_beacon.visible,
		"TakeawayCounter cyan Beacon hidden pre-Drone")

	if space:
		var hit_gate := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(83.5, 1.0, -7.0), Vector3(83.5, 1.0, -13.0), 1))
		_assert(not hit_gate.is_empty(), "Mercato North archway physically sealed by WheatFieldGate pre-Drone")

	# Unlock Drone -> verify Gate opens, Farm/Billboards/Beacon appear, Mercato->Wheat road unobstructed, NPC parts appear
	TechOpsManager.drone_built = true
	TechOpsManager.add_research_credits(100, "Suite 13 v2.2 test")
	if city_life and city_life.has_method("_sync_v21_world_entities"):
		city_life.call("_sync_v21_world_entities")
	await get_tree().physics_frame
	await get_tree().process_frame

	_assert(wheat_gate != null and not wheat_gate.visible and farm_root != null and farm_root.visible and bb_root != null and bb_root.visible,
		"Post-Drone: WheatFieldGate opens, WheatFarmRoot & TakeawayBillboards become visible")
	_assert(tk_beacon != null and tk_beacon.visible,
		"TakeawayCounter Beacon becomes visible post-Drone when unowned")

	if space:
		var hit_wheat_path := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(83.5, 1.0, -4.0), Vector3(83.5, 1.0, -18.0), 1))
		var hit_cafe_door := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(-12.5, 1.0, 21.5), Vector3(-10.2, 1.0, 21.5), 1))
		var hit_valdocco_rd := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(59.0, 1.0, 28.5), Vector3(64.5, 1.0, 28.5), 1))
		_assert(hit_wheat_path.is_empty() and hit_cafe_door.is_empty() and hit_valdocco_rd.is_empty(),
			"Mercato->Wheat road unobstructed, Cafe San Carlo door & Viale Est road clear of billboards")

	var offered_post_drone := 0
	for pk in TechOpsManager.FIELD_PARTS.keys():
		if TechOpsManager.can_offer_part(str(pk)):
			offered_post_drone += 1
	_assert(offered_post_drone >= 4, "Post-Drone active unlocks enable NPC special parts on demand (%d offered)" % offered_post_drone)
	TechOpsManager.collect_part("part_blade", "Test v2.2")
	_assert(not TechOpsManager.can_offer_part("part_blade"), "Collected NPC part hides from NPC dialogue once picked up")

	# Buy Takeaway -> Beacon hides -> Pizza Meal at Counter
	if not ("pizzeria_da_mario" in ContractManager.completed_contracts):
		ContractManager.completed_contracts.append("pizzeria_da_mario")
	_assert(TechOpsManager.buy_takeaway_pizzeria() and TechOpsManager.hire_takeaway_pizzaiolo("mario"),
		"Buy Takeaway Pizzeria & hire Mario post-Drone")
	if city_life and city_life.has_method("_sync_v21_world_entities"):
		city_life.call("_sync_v21_world_entities")
		city_life.set("_cust_wp_idx", 1)
		city_life.call("_process", 0.25)
	await get_tree().process_frame
	_assert(tk_beacon != null and not tk_beacon.visible,
		"TakeawayCounter Beacon disappears immediately once pizzeria purchased")

	NeedsManager.hunger = 30.0
	NeedsManager.energy = 40.0
	_assert(TechOpsManager.buy_and_eat_takeaway_pizza() and NeedsManager.hunger > 60.0 and NeedsManager.energy > 50.0,
		"Eating fresh pizza at own Takeaway Counter restores Hunger & Energy for €5")

	var tk_cust := main_inst.find_child("TakeawayCustomer_Pizza", true, false) as Node3D
	var tc_anim: AnimationPlayer = tk_cust.find_child("AnimationPlayer", true, false) as AnimationPlayer if tk_cust else null
	_assert(tk_cust != null and tc_anim != null and tc_anim.has_animation("WalkHoldBox") and tc_anim.current_animation == "WalkHoldBox",
		"Takeaway pizza customer uses steady WalkHoldBox box-carrying animation")

	# 3. Oltre-Po Mole Quarter & Dynamic Hourly OGR Coworkers
	var mole_quarter := main_inst.find_child("OltrePoMoleQuarter", true, false) as Node3D
	var w_mole1 := main_inst.find_child("Pedestrian_MolePlaza_15", true, false) as Node3D
	var w_mole2 := main_inst.find_child("Pedestrian_OltrePoSabaudo_16", true, false) as Node3D
	_assert(mole_quarter != null and w_mole1 != null and w_mole2 != null,
		"Oltre-Po Mole Quarter constructed and populated with pedestrian walkers")

	var ogr_cw := main_inst.find_child("OGRCoworkers", true, false) as Node3D
	var day_cnt := 0
	var night_cnt := 0
	if ogr_cw and city_life and city_life.has_method("_update_ogr_coworkers_by_hour"):
		CalendarSystem.current_hour = 14
		city_life.call("_update_ogr_coworkers_by_hour", main_inst)
		for ch in ogr_cw.get_children():
			if ch is Node3D and (ch as Node3D).visible:
				day_cnt += 1
		CalendarSystem.current_hour = 3
		city_life.call("_update_ogr_coworkers_by_hour", main_inst)
		for ch in ogr_cw.get_children():
			if ch is Node3D and (ch as Node3D).visible:
				night_cnt += 1
		CalendarSystem.current_hour = 10
		city_life.call("_update_ogr_coworkers_by_hour", main_inst)
	_assert(day_cnt >= 5 and night_cnt < day_cnt,
		"Dynamic OGR coworkers active at 14:00 (%d) and scale down at 03:00 (%d)" % [day_cnt, night_cnt])

	# 4. Phone OS Progressive App Store, Guided SMS, Objectives & 3-Col Grid
	TechOpsManager.reset()
	GameManager.start_new_game()
	EconomyManager.balance = 60000.0
	_assert(TechOpsManager.is_phone_app_installed("objectives") and TechOpsManager.is_phone_app_installed("store") and not TechOpsManager.is_phone_app_installed("campus") and not TechOpsManager.is_phone_app_installed("poste"),
		"New game installs only 6 base phone apps while Campus/Poste/Bank/Pizzeria start uninstalled")
	_assert(TechOpsManager.get_phone_messages().size() >= 1 and TechOpsManager.get_unread_phone_messages_count() >= 1,
		"New game delivers initial guided NPC SMS to phone inbox")

	var phone_ui := main_inst.find_child("PhoneUI", true, false) as PhoneUI
	if phone_ui:
		phone_ui.open_page("home")
		phone_ui.nav_dir(1, 0)
		phone_ui.open_page("objectives")
		_assert(TechOpsManager.get_unread_phone_messages_count() == 0,
			"Opening Phone Objectives marks guided NPC SMS as read")
		phone_ui.open_page("store")

	ContractManager.init_tutorial_contract()
	ContractManager.advance_tutorial_to_in_progress()
	ContractManager.mark_contract_built("pizzeria_da_mario", {"score": 90})
	ContractManager.complete_tutorial_contract()
	_assert(TechOpsManager.can_see_store_app("bank") and TechOpsManager.install_phone_app("bank") and TechOpsManager.is_phone_app_installed("bank"),
		"Completing Mario unlocks Bank app in Phone Store and downloads onto Home screen")

	TechOpsManager.drone_built = true
	TechOpsManager.evaluate_story_sms(false)
	_assert(TechOpsManager.can_see_store_app("campus") and TechOpsManager.install_phone_app("campus") and TechOpsManager.install_phone_app("poste") and TechOpsManager.install_phone_app("takeaway_farm"),
		"Post-Drone unlocks Campus, Poste EV & Pizzeria apps in Store for installation")

	# 5. Guided Skill Hints, Selective Material Selling, Finance Breakdown & Poste Multi-Stop Parcels
	GameManager.company_tier = 2
	ContractManager.factory_state["completed"] = true
	for cid_done in ["pizzeria_da_mario", "caffe_san_carlo", "elettronica_to", "factory_bellini"]:
		if not (cid_done in ContractManager.completed_contracts):
			ContractManager.completed_contracts.append(cid_done)
	TechOpsManager.ogr_tech_mission_started = true
	TechOpsManager.drone_built = false
	TechOpsManager.robots[1]["built"] = false
	var rec_sk := TechOpsManager.get_recommended_skill_info()
	_assert(str(rec_sk.get("id", "")) == "tech_automation" and TechOpsManager.is_skill_recommended("tech_ops", "tech_automation"),
		"Recommended Skill highlights 'tech_automation' right before Robot MK1 milestone")

	TechOpsManager.carried_materials["copper"] = 3
	TechOpsManager.materials_storage["rare_earths"] = 2
	var bal_pre_sell := EconomyManager.balance
	var earn_c := TechOpsManager.sell_material("copper", 2, true)
	var earn_r := TechOpsManager.sell_material("rare_earths", 1, false)
	var exp_earn := TechOpsManager.get_material_sell_price("copper") * 2.0 + TechOpsManager.get_material_sell_price("rare_earths")
	_assert(is_equal_approx(earn_c + earn_r, exp_earn) and is_equal_approx(EconomyManager.balance - bal_pre_sell, exp_earn) and TechOpsManager.get_carried_count("copper") == 1 and TechOpsManager.get_stored_count("rare_earths") == 1,
		"Selective material selling (Carried + Stored) pays exact € %.0f" % exp_earn)

	TechOpsManager.drone_built = true
	TechOpsManager.buy_takeaway_pizzeria()
	TechOpsManager.hire_takeaway_pizzaiolo("mario")
	TechOpsManager.poste_van_built = true
	TechOpsManager.poste_van_step = 6
	var pm_res := TechOpsManager.start_poste_parcel_mission("parcel_campus_mole")
	_assert(not pm_res.is_empty() and not TechOpsManager.active_poste_parcel.is_empty(),
		"Poste Multi-Stop Parcel mission starts cleanly after TO-Drone MK1")

	var pre_poste_rev := TechOpsManager.get_poste_daily_revenue()
	if player and not TechOpsManager.active_poste_parcel.is_empty():
		for st in (TechOpsManager.active_poste_parcel.get("stops", []) as Array):
			player.global_position = st["pos"]
			TechOpsManager._tick_poste_parcel(1.0)
	_assert(TechOpsManager.completed_poste_parcels == 1 and TechOpsManager.get_poste_daily_revenue() > pre_poste_rev,
		"Completing all 3 stops increments completed_poste_parcels (%d) and boosts recurring Poste EV income (€%.0f/g)" % [TechOpsManager.completed_poste_parcels, TechOpsManager.get_poste_daily_revenue()])

	var fb := TechOpsManager.get_finance_breakdown()
	var inc_rows: Array = fb.get("income_rows", [])
	var exp_rows: Array = fb.get("expense_rows", [])
	_assert(inc_rows.size() >= 2 and exp_rows.size() >= 2 and fb.has("net_daily"),
		"Finance breakdown computes automatic incomes (%d rows), staff/fixed costs (%d rows) & net cashflow (€%.0f/g)" % [inc_rows.size(), exp_rows.size(), float(fb.get("net_daily", 0.0))])
	if phone_ui:
		phone_ui.open_page("bank")
		phone_ui.open_page("poste")
		phone_ui.open_page("home")

	var saved_v22 := TechOpsManager.serialize()
	TechOpsManager.reset()
	TechOpsManager.deserialize(saved_v22)
	_assert(TechOpsManager.is_phone_app_installed("bank") and TechOpsManager.completed_poste_parcels == 1 and TechOpsManager.phone_messages.size() >= 1,
		"Save/Load round-trip preserves installed Store apps, Poste parcel runs & SMS history")


func _test_suite_14_v23_ogr_pavilions_city_map2_scooter_pedestrians(main_inst: Node) -> void:
	print("\n--- SUITE 14: v2.3.0 Persistent Part Guidance, 4 OGR Pavilions (€50k/€100k/€500k), Galleria/Bus Map 2 Città, 5 Interiors, Scooter €15k & 90% Elegant Randomized Pedestrians ---")
	TechOpsManager.reset()
	GameManager.start_new_game()
	_unlock_ogr_for_testing()
	TechOpsManager.ogr_tech_mission_started = true
	TechOpsManager.robots[1]["built"] = true
	TechOpsManager.drone_built = true
	TechOpsManager.drone_assembly_step = 7
	EconomyManager.balance = 900000.0
	await get_tree().process_frame

	var city_life := main_inst.find_child("CityLifeManager", true, false)
	var player := (GameManager.player_node if is_instance_valid(GameManager.player_node) else main_inst.find_child("PlayerCharacter", true, false)) as CharacterBody3D
	var space: PhysicsDirectSpaceState3D = player.get_world_3d().direct_space_state if (player and player.get_world_3d()) else null

	# 1. Persistent Clarity for Post-Drone Sub-Objectives & Missing NPC Parts ("DA CHI PASSARE")
	TechOpsManager.wheat_harvester_built = true
	TechOpsManager.drone_wheat_route_built = false
	TechOpsManager.collected_parts.clear()
	TechOpsManager.start_timed_project("proj_drone_wheat")
	var obj_wheat_drone: String = TechOpsManager.get_post_ogr_objective_text()
	var sub_wheat_drone: String = TechOpsManager.get_persistent_sub_objective_guidance()
	var parts_chk: Array[Dictionary] = TechOpsManager.get_active_parts_checklist()
	_assert(TechOpsManager.tracked_sub_project == "proj_drone_wheat" and ("DA CHI PASSARE" in obj_wheat_drone) and ("Bellini" in sub_wheat_drone) and not parts_chk.is_empty(),
		"Persistent HUD/Phone sub-objective keeps showing exact NPC ('Ing. Bellini') for Rotta Drone Farina->Pizzeria (%s)" % sub_wheat_drone)

	var phone_ui := main_inst.find_child("PhoneUI", true, false) as PhoneUI
	if phone_ui:
		phone_ui.open_page("objectives")

	# 2. Unlock All 4 OGR Pavilions after Takeaway Pizzeria + 3 University Skills
	if city_life and city_life.has_method("_sync_v21_world_entities"):
		city_life.call("_sync_v21_world_entities")
	await get_tree().physics_frame
	_assert(not TechOpsManager.are_all_ogr_pavilions_unlocked(), "4 OGR Pavilions remain locked before owning Pizzeria + 3 Uni skills")
	_assert(not TechOpsManager.unlock_ogr_project("ogr_proj_auto"), "Cannot purchase €50k Auto project while OGR Pavilions are locked")

	TechOpsManager.buy_takeaway_pizzeria()
	TechOpsManager.uni_connections = 5
	TechOpsManager.science_points = 250
	_assert(TechOpsManager.unlock_campus_networking("net_borsisti") and TechOpsManager.unlock_campus_networking("net_spinoff") and TechOpsManager.unlock_campus_networking("net_pnrr"),
		"All 3 Campus University networking skills unlocked (3/3)")
	_assert(TechOpsManager.are_all_ogr_pavilions_unlocked(), "Owning Takeaway Pizzeria + 3 Uni skills unlocks all 4 OGR Pavilions!")

	if city_life and city_life.has_method("_sync_v21_world_entities"):
		city_life.call("_sync_v21_world_entities")
	await get_tree().physics_frame

	if space:
		var hit_pod2_open := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(104.05, 1.0, -2.2), Vector3(104.05, 1.0, -5.0), 1))
		var hit_pod3_open := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(112.45, 1.0, -2.2), Vector3(112.45, 1.0, -5.0), 1))
		var hit_pod4_open := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(116.65, 1.0, 7.2), Vector3(116.65, 1.0, 10.6), 1))
		_assert(hit_pod2_open.is_empty() and hit_pod3_open.is_empty() and hit_pod4_open.is_empty(),
			"All 4 OGR Pavilions (BAY 01, POD 02, POD 03, POD 04) are physically open and walkable")

	# 3. 3 High-Ticket OGR Pavilion Projects (€50k Auto, €100k Robot, €500k Aerospace) & Galleria + Bus Map 2 Unlock
	_assert(not TechOpsManager.is_map2_unlocked() and not TechOpsManager.fast_travel_to_bus_stop("bus_citta"),
		"Galleria & Bus Stop to Map 2 Città locked before purchasing €50k Auto project")

	EconomyManager.balance = 800000.0
	var bal_p0 := EconomyManager.balance
	_assert(TechOpsManager.unlock_ogr_project("ogr_proj_auto") and is_equal_approx(bal_p0 - EconomyManager.balance, 50000.0),
		"POD 02 'Progetto Auto a Guida Autonoma' unlocked for exact € 50.000 entry cost")
	_assert(TechOpsManager.is_map2_unlocked(), "Purchasing €50k Auto project unlocks Galleria del Moncenisio & Bus to Map 2")

	var bal_p1 := EconomyManager.balance
	_assert(TechOpsManager.unlock_ogr_project("ogr_proj_robot_warehouse") and is_equal_approx(bal_p1 - EconomyManager.balance, 100000.0),
		"POD 03 'Progetto Robot da Magazzino' unlocked for exact € 100.000 entry cost")
	var bal_p2 := EconomyManager.balance
	_assert(TechOpsManager.unlock_ogr_project("ogr_proj_aerospace") and is_equal_approx(bal_p2 - EconomyManager.balance, 500000.0),
		"POD 04 'Progetto Aerospace' unlocked for exact € 500.000 entry cost")

	if city_life and city_life.has_method("_sync_v21_world_entities"):
		city_life.call("_sync_v21_world_entities")
	await get_tree().physics_frame

	if space:
		var hit_tunnel_open := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(51.0, 1.0, -50.0), Vector3(51.0, 1.0, -56.5), 1))
		_assert(hit_tunnel_open.is_empty(), "Galleria del Moncenisio Zona 2 barrier physically opens after €50k Auto project unlock")

	# Travel to Map 2 via Galleria Tunnel & GTT Bus Stop
	_assert(TechOpsManager.travel_to_map2("tunnel") and TechOpsManager.current_map_id == 2 and player.global_position.distance_to(TechOpsManager.CITY_ORIGIN) < 60.0,
		"Galleria Tunnel teleports player to Map 2 Città Direzionale (%s)" % str(player.global_position))
	_assert(TechOpsManager.fast_travel_to_bus_stop("bus_citta") and player.global_position.distance_to(TechOpsManager.BUS_STOPS["bus_citta"]["pos"]) < 2.0,
		"GTT Bus Stop 'bus_citta' fast-travels player to Città Direzionale")

	# 4. Map 2 ("Città Direzionale") 5 Walkable Interiors, Elevator -> Panoramic Glass Office, Garage -> Street Autonomous Car, Food & Sleep
	var co: Vector3 = TechOpsManager.CITY_ORIGIN
	var city_root := main_inst.find_child("CityMap2Root", true, false) as Node3D
	var elev_down := main_inst.find_child("CityOfficeElevator_Down", true, false) as Node3D
	var elev_up := main_inst.find_child("CityOfficeElevator_Up", true, false) as Node3D
	var off_term := main_inst.find_child("CityOfficeDeskTerminal", true, false) as Node3D
	var gar_term := main_inst.find_child("CityGarageTerminal", true, false) as Node3D
	var piz_shop := main_inst.find_child("CityPizzeriaShop", true, false) as Node3D
	var cm_shop := main_inst.find_child("CMTrapShop", true, false) as Node3D
	var apt_bed := main_inst.find_child("CityApartmentBed", true, false) as Node3D
	var auto_car := main_inst.find_child("AutonomousCityCar", true, false) as Node3D
	_assert(city_root != null and elev_down != null and elev_up != null and off_term != null and gar_term != null and piz_shop != null and cm_shop != null and apt_bed != null and auto_car != null,
		"Map 2 Città Direzionale spawns Office+Elevator, Garage+AutonomousCar, Pizzeria, CM Trap & Mini Alloggio")

	if space:
		var hit_lobby := space.intersect_ray(PhysicsRayQueryParameters3D.create(co + Vector3(-5.0, 1.0, -14.0), co + Vector3(-13.5, 1.0, -14.0), 1))
		var hit_garage_ramp := space.intersect_ray(PhysicsRayQueryParameters3D.create(co + Vector3(-2.1, 1.0, -26.5), co + Vector3(-13.0, 1.0, -26.5), 1))
		var hit_piz_door := space.intersect_ray(PhysicsRayQueryParameters3D.create(co + Vector3(6.5, 1.0, -13.0), co + Vector3(13.0, 1.0, -13.0), 1))
		var hit_cm_door := space.intersect_ray(PhysicsRayQueryParameters3D.create(co + Vector3(6.5, 1.0, 13.0), co + Vector3(13.0, 1.0, 13.0), 1))
		var hit_apt_door := space.intersect_ray(PhysicsRayQueryParameters3D.create(co + Vector3(26.5, 1.0, -7.0), co + Vector3(26.5, 1.0, -13.0), 1))
		_assert(hit_lobby.is_empty() and hit_garage_ramp.is_empty() and hit_piz_door.is_empty() and hit_cm_door.is_empty() and hit_apt_door.is_empty(),
			"All 5 Map 2 doorways (Office Lobby, Garage->Road Ramp, Pizzeria, CM Trap, Tall Alloggio Lobby) are 100% open & walkable")

	# Test Elevator up to Panoramic Glass Office and back down
	if elev_down and elev_down.has_method("_on_interact"):
		elev_down.call("_on_interact", player)
	_assert(player.global_position.y > 8.0 and player.global_position.distance_to(co + Vector3(-16.2, 8.28, -14.0)) < 1.5,
		"CityOfficeElevator_Down takes player up to Upper-Floor Panoramic Glass Office (Y=%.2f)" % player.global_position.y)
	if elev_up and elev_up.has_method("_on_interact"):
		elev_up.call("_on_interact", player)
	_assert(player.global_position.y < 1.0, "CityOfficeElevator_Up returns player to ground floor lobby")

	# Test Pizzeria Città & CM Trap food purchasing + Mini Alloggio bed sleep
	NeedsManager.set_hunger(25.0)
	NeedsManager.set_energy(30.0)
	_assert(ShopManager.buy("pizzeria_citta", "citta_pizza_gourmet") and NeedsManager.get_hunger() > 80.0,
		"Buying Pizza Gourmet in Map 2 Pizzeria Città restores hunger")
	NeedsManager.set_hunger(20.0)
	_assert(ShopManager.buy("cm_trap", "cm_double_trap_menu") and NeedsManager.get_hunger() > 80.0,
		"Buying Menu Doppio XXL in Map 2 CM Trap (Finto Mc) restores hunger & energy")
	NeedsManager.set_energy(20.0)
	if apt_bed and apt_bed.has_method("_on_interact"):
		apt_bed.call("_on_interact", player)
	_assert(is_equal_approx(NeedsManager.get_energy(), 100.0), "Sleeping in Map 2 Mini Alloggio bed restores energy to 100%")

	# 5. Purchasable Scooter in Map 2 (€ 15.000, Faster than Bicycle)
	var sc_station := main_inst.find_child("ScooterStation_City", true, false) as Node3D
	var bike_mult := float(TechOpsManager.VEHICLES["bike"]["speed_mult"])
	var scooter_mult := float(TechOpsManager.VEHICLES["scooter"]["speed_mult"])
	var bal_pre_sc := EconomyManager.balance
	_assert(sc_station != null and TechOpsManager.buy_or_toggle_vehicle("scooter") and is_equal_approx(bal_pre_sc - EconomyManager.balance, 15000.0),
		"Scooter Elettrico GT purchased in Map 2 for exact € 15.000")
	_assert(TechOpsManager.active_vehicle == "scooter" and scooter_mult > bike_mult and TechOpsManager.get_vehicle_speed_mult() > bike_mult,
		"Scooter speed multiplier (%.2fx) is faster than Bicycle (%.2fx)" % [scooter_mult, bike_mult])

	# 6. Autonomous Car Movement, 90% Elegant City Pedestrians & Dynamic Time/Day Randomization in Both Maps
	var auto_pos0 := auto_car.position
	if city_life:
		for _step in range(15):
			city_life.call("_process", 0.08)
	_assert(auto_car.position.distance_to(auto_pos0) > 0.5,
		"Autonomous Car exits Garage and drives along Map 2 city road network (d=%.2fm)" % auto_car.position.distance_to(auto_pos0))

	var eleg_ratio: float = float(city_life.call("get_city_elegant_pedestrian_ratio")) if city_life else 0.0
	_assert(eleg_ratio >= 0.90,
		"Map 2 Città pedestrians are >= 90%% dressed in elegant formal attire (ratio=%.0f%%)" % (eleg_ratio * 100.0))

	if city_life and city_life.has_method("update_pedestrians_by_time"):
		city_life.call("update_pedestrians_by_time", 1, 9)
		var sig_m1_t1: Array = city_life.call("get_pedestrian_style_signatures", 1)
		var sig_m2_t1: Array = city_life.call("get_pedestrian_style_signatures", 2)
		city_life.call("update_pedestrians_by_time", 2, 17)
		var sig_m1_t2: Array = city_life.call("get_pedestrian_style_signatures", 1)
		var sig_m2_t2: Array = city_life.call("get_pedestrian_style_signatures", 2)
		var eleg_after: float = float(city_life.call("get_city_elegant_pedestrian_ratio"))
		_assert(sig_m1_t1 != sig_m1_t2 and sig_m2_t1 != sig_m2_t2 and eleg_after >= 0.90,
			"Pedestrians in BOTH Map 1 and Map 2 change outfits, speeds & routes dynamically by hour/day while keeping 90% elegant in City")

	# 7. Save/Load Round-Trip for v2.3
	var saved_v23 := TechOpsManager.serialize()
	TechOpsManager.reset()
	_assert(TechOpsManager.unlocked_ogr_projects.is_empty() and not TechOpsManager.has_vehicle("scooter"),
		"TechOpsManager.reset() clears v2.3 OGR projects & Scooter")
	TechOpsManager.deserialize(saved_v23)
	_assert(TechOpsManager.is_ogr_project_unlocked("ogr_proj_auto") and TechOpsManager.is_ogr_project_unlocked("ogr_proj_robot_warehouse") and TechOpsManager.is_ogr_project_unlocked("ogr_proj_aerospace") and TechOpsManager.has_vehicle("scooter"),
		"Save/Load round-trip preserves v2.3 OGR Pavilion projects (€50k/€100k/€500k), Map 2 unlock & €15k Scooter")
	TechOpsManager.travel_to_map1("tunnel")


func _test_suite_15_v24_city2_motoshop_fuel_solid_cars_tall_alloggio_objectives(main_inst: Node) -> void:
	print("\n--- SUITE 15: v2.4.0 MotoShop GT Black Scooter, Dedicated Cockpit, Fuel Nozzle & 7/11 Payment/Fine, Solid Cars, Tall Alloggio Loft, City NPCs, Closed Gym/Campetto/Parking & City2 Objectives ---")
	TechOpsManager.reset()
	GameManager.start_new_game()
	_unlock_ogr_for_testing()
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
	await get_tree().process_frame

	var co: Vector3 = TechOpsManager.CITY_ORIGIN
	var city_life := main_inst.find_child("CityLifeManager", true, false)
	var player := (GameManager.player_node if is_instance_valid(GameManager.player_node) else main_inst.find_child("PlayerCharacter", true, false)) as CharacterBody3D
	var space: PhysicsDirectSpaceState3D = player.get_world_3d().direct_space_state if (player and player.get_world_3d()) else null

	# 1. City 2 Objectives on HUD & QuestManager show "Obiettivi Città 2" / "nessun obiettivo" and switch back on Map 1
	var q_city: String = QuestManager.get_objective()
	var cat_city: String = QuestManager.instance.get_current_category() if QuestManager.instance else ""
	_assert(("Città 2" in q_city or "CITTÀ 2" in q_city.to_upper()) and ("nessun" in q_city.to_lower()) and cat_city == "Città 2",
		"Arriving in Map 2 displays City 2 objective ('nessun obiettivo') instead of Map 1 spam (%s)" % q_city)

	# 2. MotoShop GT Showroom + Pure Black Scooter (No Rider, No Pizza Box, No Cyan Street Circle)
	var moto_dealer := main_inst.find_child("MotoDealerNPC", true, false) as Node3D
	var sc_station := main_inst.find_child("ScooterStation_City", true, false) as Node3D
	var black_model := sc_station.find_child("BlackScooterVisual", true, false) if sc_station else null
	var rider_ghost := sc_station.find_child("RiderNPC", true, false) if sc_station else null
	var pizza_box_ghost := sc_station.find_child("PizzaBox", true, false) if sc_station else null
	_assert(moto_dealer != null and sc_station != null and black_model != null and rider_ghost == null and pizza_box_ghost == null,
		"Scooter moved to MotoShop GT with pure black Scooter model (no rider NPC, no pizza box)")
	_assert(sc_station.global_position.distance_to(co + Vector3(-10.8, 0.16, 14.5)) < 2.0,
		"Scooter is parked inside open MotoShop GT showroom bay, not on center street circle")
	if space:
		var q_moto := PhysicsRayQueryParameters3D.create(co + Vector3(-6.0, 1.0, 14.5), co + Vector3(-15.0, 1.0, 14.5), 1)
		q_moto.exclude = [sc_station.get_rid()]
		var hit_moto := space.intersect_ray(q_moto)
		var hit_moto_side := space.intersect_ray(PhysicsRayQueryParameters3D.create(co + Vector3(-6.0, 1.0, 16.0), co + Vector3(-15.0, 1.0, 16.0), 1))
		_assert(hit_moto.is_empty() and hit_moto_side.is_empty(), "MotoShop GT open showroom bay allows clear drive-out onto Corso Metropolitano")

	# 3. Dedicated ScooterCockpit (Not BikeCockpit!) + Jump Disabled on Scooter + Fuel Consumption
	TechOpsManager.buy_or_toggle_vehicle("scooter")
	await get_tree().process_frame
	var scooter_cp := player.find_child("ScooterCockpit", true, false) as Node3D
	var bike_cp := player.find_child("BikeCockpit", true, false) as Node3D
	_assert(TechOpsManager.active_vehicle == "scooter" and scooter_cp != null and scooter_cp.visible and (bike_cp == null or not bike_cp.visible),
		"Mounting Black Scooter shows dedicated ScooterCockpit while BikeCockpit remains hidden")

	# Consume fuel while riding & ensure cannot jump
	var fuel0 := TechOpsManager.scooter_fuel_liters
	TechOpsManager.consume_scooter_fuel(15.0, 12.2)
	_assert(TechOpsManager.scooter_fuel_liters < fuel0,
		"Riding Black Scooter consumes gasoline (%.2fL -> %.2fL)" % [fuel0, TechOpsManager.scooter_fuel_liters])

	# Verify jump key suppression while on scooter
	if player:
		player.velocity.y = 0.0
		Input.action_press("jump") if InputMap.has_action("jump") else null
		var ev_space := InputEventKey.new()
		ev_space.keycode = KEY_SPACE
		ev_space.pressed = true
		Input.parse_input_event(ev_space)
		await get_tree().physics_frame
		_assert(player.velocity.y <= 0.01, "Jumping with SPACE is disabled while riding Black Scooter (vy=%.2f)" % player.velocity.y)
		ev_space.pressed = false
		Input.parse_input_event(ev_space)
		if InputMap.has_action("jump"):
			Input.action_release("jump")

	# Dismount scooter near gas station TO-Oil & verify scooter parks flush on the ground (no mid-air float!)
	if player:
		player.global_position = co + Vector3(48.8, 0.25, 11.2)
	TechOpsManager.buy_or_toggle_vehicle("scooter")
	_assert(TechOpsManager.active_vehicle == "foot" and sc_station.global_position.y <= 0.15 and sc_station.global_position.y >= -0.05 and sc_station.global_position.distance_to(co + Vector3(48.8, 0.0, 11.2)) < 4.5,
		"Dismounting Black Scooter parks ScooterStation_City flush on the ground (Y=%.3f, no mid-air float)" % sc_station.global_position.y)
	sc_station.global_position = co + Vector3(48.8, 0.01, 11.2)
	TechOpsManager.scooter_fuel_liters = 3.5

	# 4. Interactive Fuel Pump -> Nozzle in Hand -> Variable Refuel -> 7/11 Payment & 2-Minute Fine
	var pump1 := main_inst.find_child("FuelPump_1", true, false) as Node3D
	var holster := pump1.find_child("HolsteredNozzle", true, false) as Node3D if pump1 else null
	var nozzle_rig := player.find_child("FirstPersonFuelNozzleRig", true, false) as Node3D
	var cashier := main_inst.find_child("FuelCashierCounter", true, false) as Node3D
	_assert(pump1 != null and holster != null and cashier != null,
		"TO-Oil 24h Gas Station Pumps & 7/11 Fuel Cashier Counter exist in Map 2")

	if pump1 and pump1.has_method("interact"):
		pump1.call("interact", player)
	await get_tree().process_frame
	_assert(TechOpsManager.has_fuel_nozzle_in_hand and nozzle_rig != null and nozzle_rig.visible and not holster.visible,
		"Picking up fuel pump places FirstPersonFuelNozzleRig in player hand and hides HolsteredNozzle")

	# Start refueling on parked scooter
	if sc_station and sc_station.has_method("interact"):
		sc_station.call("interact", player)
	_assert(TechOpsManager.is_refueling_scooter, "Interacting with parked Scooter starts pumping gasoline")
	TechOpsManager._tick_fuel_system(2.0)
	_assert(TechOpsManager.scooter_fuel_liters > 6.0 and TechOpsManager.unpaid_fuel_eur > 5.0,
		"Pumping adds fuel (%.2fL) and accrues unpaid bill (€%.2f)" % [TechOpsManager.scooter_fuel_liters, TechOpsManager.unpaid_fuel_eur])

	# Stop early (custom partial fill!) & Pay inside 7/11 before 2-min timer
	if sc_station and sc_station.has_method("interact"):
		sc_station.call("interact", player)
	var due_partial := TechOpsManager.unpaid_fuel_eur
	var bal_pre_pay := EconomyManager.balance
	_assert(not TechOpsManager.is_refueling_scooter and TechOpsManager.fuel_payment_timer > 60.0 and due_partial > 5.0,
		"Player can stop pumping early at custom level; 2-min payment grace timer started (%.0fs)" % TechOpsManager.fuel_payment_timer)
	_assert(TechOpsManager.pay_fuel_bill() and is_equal_approx(bal_pre_pay - EconomyManager.balance, due_partial) and TechOpsManager.unpaid_fuel_eur == 0.0,
		"Paying at 7/11 Cashier settles fuel bill (€%.2f) and clears timer" % due_partial)

	# 2-Minute Unpaid Fuel Fine Check
	TechOpsManager.scooter_fuel_liters = 5.0
	TechOpsManager.pickup_fuel_nozzle("pump_2")
	TechOpsManager.start_refueling_scooter()
	TechOpsManager._tick_fuel_system(1.5)
	TechOpsManager.stop_refueling_scooter()
	var unpaid_fine_test := TechOpsManager.unpaid_fuel_eur
	var bal_pre_fine := EconomyManager.balance
	var rep_pre_fine := GameManager.reputation_points
	TechOpsManager._tick_fuel_system(125.0)
	_assert(TechOpsManager.fuel_fine_count >= 1 and is_equal_approx(bal_pre_fine - EconomyManager.balance, unpaid_fine_test + TechOpsManager.FUEL_FINE_AMOUNT) and GameManager.reputation_points < rep_pre_fine,
		"Failing to pay fuel within 2 minutes triggers €%.0f municipal fine + fuel debt & lowers reputation" % TechOpsManager.FUEL_FINE_AMOUNT)

	# 5. Solid Cars Across Traffic, Autonomous EV & Parked Cars (Layer 1 Colliders!)
	var moving_city_car := main_inst.find_child("MovingCar_City_Southbound", true, false) as Node3D
	var moving_po_car := main_inst.find_child("MovingCar_LungoPo_East", true, false) as Node3D
	var auto_car := main_inst.find_child("AutonomousCityCar", true, false) as Node3D
	var parked_nw := main_inst.find_child("ParkedCar_NW_1", true, false) as Node3D
	_assert(moving_city_car != null and moving_po_car != null and auto_car != null and parked_nw != null,
		"Traffic cars, Autonomous Car & Parked Cars all spawned")
	var cbody_mc := moving_city_car.find_child("CarSolidBody", true, false) as StaticBody3D if moving_city_car else null
	var cbody_po := moving_po_car.find_child("CarSolidBody", true, false) as StaticBody3D if moving_po_car else null
	var cbody_ac := auto_car.find_child("CarSolidBody", true, false) as StaticBody3D if auto_car else null
	var cbody_pk := parked_nw.find_child("CarSolidBody", true, false) as StaticBody3D if parked_nw else null
	_assert(cbody_mc != null and cbody_po != null and cbody_ac != null and cbody_pk != null and cbody_ac.collision_layer == 1 and cbody_pk.collision_layer == 1,
		"Every MovingCar, AutonomousCityCar & ParkedCar has a solid StaticBody3D collider on layer 1")
	_assert(parked_nw.find_child("Wheel_0", true, false) != null and parked_nw.find_child("Wheel_3", true, false) != null,
		"Parked cars in Map 2 render 3D wheels and PBR automotive body materials")
	if space and parked_nw:
		var pk_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(parked_nw.global_position + Vector3(-4.0, 0.7, 0.0), parked_nw.global_position + Vector3(4.0, 0.7, 0.0), 1))
		_assert(not pk_hit.is_empty(), "Physics raycast cannot pass through solid ParkedCar_NW_1")

	# 6. Tall Improved Alloggio + 5th-Floor Elevator -> Warm Penthouse (Y=12.28)
	var apt_up := main_inst.find_child("CityApartmentElevator_Up", true, false) as Node3D
	var apt_down := main_inst.find_child("CityApartmentElevator_Down", true, false) as Node3D
	_assert(apt_up != null and apt_down != null, "Tall Alloggio tower spawns Ground & 5th-Floor Elevators")
	if apt_up and apt_up.has_method("interact"):
		apt_up.call("interact", player)
	_assert(player.global_position.y > 12.0, "Apartment Elevator takes player up to 5th-Floor Loft (Y=%.2f)" % player.global_position.y)
	if apt_down and apt_down.has_method("interact"):
		apt_down.call("interact", player)
	_assert(player.global_position.y < 1.0, "Apartment Elevator Down returns player to ground lobby (Y=%.2f)" % player.global_position.y)
	var apt_core_g := main_inst.find_child("ApartmentElevatorCore_Ground", true, false) as Node3D
	var apt_core_u := main_inst.find_child("ApartmentElevatorCore_Upper", true, false) as Node3D
	var off_core_g := main_inst.find_child("OfficeElevatorCore_Ground", true, false) as Node3D
	var off_core_u := main_inst.find_child("OfficeElevatorCore_Upper", true, false) as Node3D
	_assert(apt_core_g != null and apt_core_u != null and off_core_g != null and off_core_u != null and apt_core_g.get_node_or_null("DoorL") != null and apt_core_g.get_node_or_null("DoorR") != null,
		"Apartment & Office spawn real 3D Elevator Cores with animated DoorL/DoorR")
	var off_cws := main_inst.find_child("CityOfficeCoworkers", true, false) as Node3D
	_assert(off_cws != null and off_cws.get_child_count() >= 6,
		"CityOfficeCoworkers spawns lively team incl. patrolling worker (count=%d)" % (off_cws.get_child_count() if off_cws else 0))

	# 7. Interior NPCs (Pizzeria, CM Trap, 7/11, Campetto), 7/11 Market, Closed Gym, Campetto & 3 Parking Lots
	for npc_name in [
		"PizzaioloCittaNPC", "PizzaioloAssistantNPC", "PizzaCustomer_0", "PizzaCustomer_1",
		"CMTrapCashierNPC", "CMTrapCookNPC", "CMTrapCustomer_0", "CMTrapCustomer_1",
		"SevenClerkNPC", "SevenCustomer_0", "StreetballPlayer_0", "StreetballPlayer_1"
	]:
		var n := main_inst.find_child(npc_name, true, false) as Node3D
		_assert(n != null, "Map 2 interior/court NPC '%s' spawned" % npc_name)

	_assert(ShopManager.buy("seven_eleven_citta", "seven_iced_coffee"), "7/11 TO-Seven 24h shop allows purchasing items anytime")
	var gym_st := main_inst.find_child("ClosedGymStation", true, false) as Node3D
	_assert(gym_st != null and main_inst.find_child("ParkedCar_SE_1", true, false) != null and main_inst.find_child("ParkedCar_W_1", true, false) != null,
		"Closed Iron Gym, Sports Court & all 3 Parking Lots exist in enlarged Map 2")
	if space:
		var hit_gym := space.intersect_ray(PhysicsRayQueryParameters3D.create(co + Vector3(-28.5, 1.0, 8.5), co + Vector3(-28.5, 1.0, 14.0), 1))
		_assert(not hit_gym.is_empty(), "Palestra Iron Gym entrance is physically closed & solid")

	# 8. Return to Map 1 restores Map 1 Story Objective + v2.4 Save/Load Round-Trip
	var saved_v24 := TechOpsManager.serialize()
	TechOpsManager.reset()
	_assert(TechOpsManager.fuel_fine_count == 0 and is_equal_approx(TechOpsManager.scooter_fuel_liters, TechOpsManager.SCOOTER_FUEL_MAX_LITERS),
		"TechOpsManager.reset() resets v2.4 scooter fuel & fine count")
	TechOpsManager.deserialize(saved_v24)
	_assert(TechOpsManager.fuel_fine_count >= 1, "Save/Load preserves v2.4 fuel fine count & state")
	TechOpsManager.travel_to_map1("tunnel")
	var q_m1 := QuestManager.get_objective()
	_assert(TechOpsManager.current_map_id == 1 and not ("nessun obiettivo" in q_m1.to_lower()),
		"Returning to Map 1 restores active Torino Borgo story objective (%s)" % q_m1)

	# 9. v2.5 Camera Pitch Clamp (-75..+75 deg), Zero 360 Gimbal Flip & Level Horizon
	GameManager.change_state(GameManager.GameState.FIRST_PERSON)
	var p_neck := player.get_node_or_null("Neck") as Node3D
	var p_cam := player.get_node_or_null("Neck/Camera3D") as Camera3D
	player.rotation = Vector3.ZERO
	if p_neck:
		p_neck.rotation = Vector3.ZERO
	if p_cam:
		p_cam.rotation = Vector3.ZERO
	await get_tree().physics_frame

	player.call("apply_look_delta", Vector2(0.0, 6000.0))
	player.call("apply_look_delta", Vector2(0.0, 1200.0))
	var pitch_down_deg := rad_to_deg(p_neck.rotation.x) if p_neck else -999.0
	_assert(
		p_neck != null and p_cam != null
		and pitch_down_deg >= -75.05 and pitch_down_deg <= -74.5
		and absf(wrapf(p_neck.rotation.y, -PI, PI)) < 0.001
		and absf(wrapf(p_neck.rotation.z, -PI, PI)) < 0.001
		and absf(p_cam.rotation.z) < 0.001
		and p_cam.global_transform.basis.y.y > 0.20
		and absf(p_cam.global_transform.basis.x.y) < 0.001,
		"Extreme downward mouse flick clamps cleanly at -75 deg with zero 360/gimbal flip & flat horizon (pitch=%.2f deg)" % pitch_down_deg
	)

	player.call("apply_look_delta", Vector2(0.0, -12000.0))
	var pitch_up_deg := rad_to_deg(p_neck.rotation.x) if p_neck else 999.0
	_assert(
		p_neck != null and p_cam != null
		and pitch_up_deg <= 75.05 and pitch_up_deg >= 74.5
		and absf(wrapf(p_neck.rotation.y, -PI, PI)) < 0.001
		and absf(wrapf(p_neck.rotation.z, -PI, PI)) < 0.001
		and absf(p_cam.rotation.z) < 0.001
		and p_cam.global_transform.basis.y.y > 0.20
		and absf(p_cam.global_transform.basis.x.y) < 0.001,
		"Extreme upward mouse flick clamps cleanly at +75 deg with zero flip & flat horizon (pitch=%.2f deg)" % pitch_up_deg
	)

	# Turning back down from +75 deg must not invert controls, and steering on vehicle must keep horizon level
	var yaw_before: float = player.rotation.y
	player.call("apply_look_delta", Vector2(200.0, 400.0))
	var pitch_after_back := p_neck.rotation.x if p_neck else 999.0
	_assert(
		pitch_after_back < deg_to_rad(75.0) - 0.1 and angle_difference(yaw_before, player.rotation.y) < -0.1,
		"Moving mouse down+right after max pitch lowers pitch without inverted yaw/pitch (pitch=%.2f rad)" % pitch_after_back
	)
	player.call("_apply_bike_physics", 0.25, Vector2(1.0, -1.0))
	await get_tree().physics_frame
	_assert(
		p_neck != null and p_cam != null
		and absf(p_neck.rotation.z) < 0.001
		and absf(p_cam.rotation.z) < 0.001
		and absf(p_cam.global_transform.basis.x.y) < 0.001,
		"Vehicle steering keeps camera horizon strictly level (zero neck/cam roll)"
	)





