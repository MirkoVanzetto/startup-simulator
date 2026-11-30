class_name CityLifeManager
extends Node3D
## CityLifeManager - Gestisce la vita urbana di Torino (Sezioni 9 & 10):
## - Reazioni dinamiche e micro-movimenti di lavoro degli NPC nei negozi quando il giocatore si avvicina
## - Cittadini in movimento lungo i marciapiedi e le piazze (con animazione Walk)
## - Automobili in movimento lungo Viale Est e Viale Lungo Po

const CITY_MAP_BUILDER_SCRIPT = preload("res://scripts/world/city_map_builder.gd")

var _pedestrians: Array[Dictionary] = []
var _city_pedestrians: Array[Dictionary] = []
var _moving_cars: Array[Dictionary] = []
var _city_moving_cars: Array[Dictionary] = []
var _tracked_npcs: Array[Dictionary] = []
var _time_acc: float = 0.0

var _takeaway_customer: Node3D = null
var _takeaway_skel: Skeleton3D = null
var _takeaway_pizza_box: MeshInstance3D = null
var _cust_wp_idx: int = 0
var _delivery_scooter: Node3D = null
var _scooter_wp_idx: int = 0
var _world_sync_t: float = 0.0
var _office_coworkers: Array[Dictionary] = []

var _autonomous_car: Node3D = null
var _auto_car_wheels: Array[MeshInstance3D] = []
var _auto_car_wps: Array[Vector3] = []
var _auto_car_wp_idx: int = 1
var _last_ped_time_key: int = -1

const ELEGANT_CITY_STYLES: Array[Dictionary] = [
	{"shirt": "suit_navy", "pants": "pants_navy", "shoes": "leather", "hair": "hair_dark", "tie": "tie_gold", "vest": "vest_charcoal"},
	{"female": true, "shirt": "suit_charcoal", "pants": "pants_charcoal", "shoes": "shoe_black", "hair": "hair_blonde", "hair_style": "bob"},
	{"shirt": "suit_charcoal", "pants": "pants_charcoal", "shoes": "shoe_black", "hair": "hair_brown", "tie": "tie_crimson", "glasses": true},
	{"female": true, "shirt": "blazer_camel", "pants": "pants_navy", "shoes": "leather", "hair": "hair_chestnut", "hair_style": "ponytail"},
	{"shirt": "suit_burgundy", "pants": "pants_charcoal", "shoes": "leather", "hair": "hair_salt", "tie": "tie_navy", "glasses": true},
	{"female": true, "shirt": "trench_beige", "pants": "pants_charcoal", "shoes": "shoe_black", "hair": "hair_dark", "hair_style": "bob", "glasses": true},
	{"shirt": "suit_black", "pants": "pants_charcoal", "shoes": "shoe_black", "hair": "hair_dark", "tie": "tie_gold"},
	{"female": true, "shirt": "shirt_silk_ivory", "pants": "pants_navy", "shoes": "shoe_black", "hair": "hair_auburn", "hair_style": "ponytail"},
	{"shirt": "blazer_camel", "pants": "pants_navy", "shoes": "leather", "hair": "hair_chestnut", "tie": "tie_crimson"},
	{"shirt": "suit_navy", "pants": "pants_charcoal", "shoes": "shoe_black", "hair": "hair_salt", "tie": "tie_navy", "glasses": true}
]

const VILLAGE_CASUAL_STYLES: Array[Dictionary] = [
	{"shirt": "shirt_sky", "pants": "denim", "shoes": "sneaker_white", "hair": "hair_brown"},
	{"female": true, "shirt": "shirt_ruby", "pants": "pants_charcoal", "shoes": "shoe_black", "hair": "hair_blonde"},
	{"shirt": "hoodie_teal", "pants": "pants_chino", "shoes": "sneaker_white", "hair": "hair_dark"},
	{"female": true, "shirt": "shirt_stripe_mint", "pants": "denim", "shoes": "shoe_black", "hair": "hair_chestnut"},
	{"shirt": "sweater_terracotta", "pants": "pants_khaki", "shoes": "sneaker_white", "hair": "hair_chestnut"},
	{"female": true, "shirt": "sweater_mustard", "pants": "pants_charcoal", "shoes": "shoe_black", "hair": "hair_auburn"},
	{"shirt": "shirt_flannel_blue", "pants": "pants_chino", "shoes": "leather", "hair": "hair_salt"},
	{"shirt": "shirt_plum", "pants": "pants_navy", "shoes": "sneaker_white", "hair": "hair_dark"},
	{"female": true, "shirt": "shirt_linen_cream", "pants": "pants_khaki", "shoes": "shoe_black", "hair": "hair_brown"},
	{"shirt": "shirt_ochre", "pants": "denim", "shoes": "sneaker_white", "hair": "hair_brown"},
	{"female": true, "shirt": "shirt_olive_sage", "pants": "pants_chino", "shoes": "shoe_black", "hair": "hair_chestnut"},
	{"shirt": "shirt_burgundy", "pants": "denim", "shoes": "leather", "hair": "hair_auburn"}
]

func setup_city_life(street: Node3D, pizzeria: Node3D = null) -> void:
	var piz := pizzeria
	if piz == null and street and street.get_parent():
		piz = street.get_parent().get_node_or_null("Pizzeria") as Node3D
	_register_standing_npcs(street, piz)
	_spawn_walking_pedestrians()
	_spawn_city_map2_pedestrians_and_autonomous_car()
	_spawn_moving_traffic()
	_spawn_takeaway_and_scooter_entities()
	call_deferred("_register_city_office_coworkers")
	call_deferred("_sync_v21_world_entities")


func _register_standing_npcs(street: Node3D, pizzeria: Node3D) -> void:
	var npc_defs := [
		{"node": pizzeria.get_node_or_null("MarioNPC") if pizzeria else null, "shop_id": ""},
		{"node": pizzeria.get_node_or_null("SubstituteChefNPC") if pizzeria else null, "shop_id": ""},
		{"node": street.find_child("TakeawayLorenzoNPC", true, false), "shop_id": ""},
		{"node": street.find_child("TakeawayMarioNPC", true, false), "shop_id": ""},
		{"node": street.find_child("ElenaNPC", true, false), "shop_id": "cafe"},
		{"node": street.find_child("DavideNPC", true, false), "shop_id": "elettronica_componenti"},
		{"node": street.find_child("BrunoNPC", true, false), "shop_id": "panificio"},
		{"node": street.find_child("RosaNPC", true, false), "shop_id": "alimentari"},
		{"node": street.find_child("SabrinaNPC", true, false), "shop_id": "edicola"},
		{"node": street.find_child("BelliniNPC", true, false), "shop_id": ""},
		{"node": street.find_child("AndreaVialeNPC", true, false), "shop_id": ""},
		{"node": street.find_child("FerreroNPC", true, false), "shop_id": ""},
		{"node": street.find_child("ChiaraNPC", true, false), "shop_id": ""},
		{"node": street.find_child("TorrefattoreNPC", true, false), "shop_id": "torrefazione"},
		{"node": street.find_child("PosteNPC", true, false), "shop_id": ""}
	]
	for item in npc_defs:
		var n := item["node"] as Node3D
		if n == null:
			continue
		var model := n.get_node_or_null("Model") as Node3D
		var anim: AnimationPlayer = model.find_child("AnimationPlayer", true, false) if model else null
		var ph := float(_tracked_npcs.size()) * 1.15
		if anim and anim.has_animation("Idle"):
			anim.play("Idle")
			anim.seek(fposmod(ph, 3.0), true)
		_tracked_npcs.append({
			"node": n,
			"model": model,
			"anim": anim,
			"base_rot_y": n.rotation.y,
			"shop_id": str(item["shop_id"]),
			"phase": ph
		})

func _spawn_walking_pedestrians() -> void:
	# Max 2 passanti nella zona iniziale Borgo San Carlo (X:-24..24, Z:-9..42); altri quartieri ben popolati!
	var routes := [
		{
			"name": "Pedestrian_SanCarlo_1",
			"waypoints": [Vector3(-3.2, 0.0, 5.5), Vector3(-3.2, 0.0, 17.5), Vector3(3.2, 0.0, 17.5), Vector3(8.5, 0.0, 22.0), Vector3(3.2, 0.0, 25.2), Vector3(-3.2, 0.0, 22.0), Vector3(3.2, 0.0, 12.0), Vector3(3.2, 0.0, 5.5)],
			"speed": 1.38,
			"style": {"shirt": "shirt_sky", "pants": "denim", "shoes": "sneaker_white", "hair": "hair_brown", "hair_style": "quiff"}
		},
		{
			"name": "Pedestrian_Piazza_2",
			"waypoints": [Vector3(-7.5, 0.0, 16.5), Vector3(-7.5, 0.0, 25.0), Vector3(6.0, 0.0, 25.0), Vector3(6.0, 0.0, 16.5), Vector3(0.0, 0.0, 14.5)],
			"speed": 1.28,
			"style": {"female": true, "shirt": "shirt_ruby", "pants": "pants_charcoal", "shoes": "shoe_black", "hair": "hair_blonde", "hair_style": "ponytail"}
		},
		{
			"name": "Pedestrian_Valdocco_3",
			"waypoints": [Vector3(64.0, 0.0, 20.5), Vector3(74.5, 0.0, 20.5), Vector3(79.0, 0.0, 25.0), Vector3(74.5, 0.0, 33.5), Vector3(64.0, 0.0, 33.5), Vector3(61.5, 0.0, 27.5)],
			"speed": 1.46,
			"style": {"shirt": "hoodie_teal", "pants": "pants_chino", "shoes": "sneaker_white", "hair": "hair_dark", "glasses": true}
		},
		{
			"name": "Pedestrian_Mercato_4",
			"waypoints": [Vector3(71.0, 0.0, 0.5), Vector3(85.0, 0.0, 0.5), Vector3(90.5, 0.0, 3.2), Vector3(85.0, 0.0, 8.5), Vector3(71.0, 0.0, 10.5)],
			"speed": 1.34,
			"style": {"female": true, "shirt": "shirt_stripe_mint", "pants": "denim", "shoes": "shoe_black", "hair": "hair_chestnut", "hair_style": "bob"}
		},
		{
			"name": "Pedestrian_LungoPo_5",
			"waypoints": [Vector3(-16.0, 0.0, 62.5), Vector3(2.0, 0.0, 62.5), Vector3(22.0, 0.0, 62.5), Vector3(44.0, 0.0, 62.5), Vector3(28.0, 0.0, 63.4), Vector3(4.0, 0.0, 63.4)],
			"speed": 1.48,
			"style": {"shirt": "suit_navy", "pants": "pants_navy", "shoes": "leather", "hair": "hair_auburn"}
		},
		{
			"name": "Pedestrian_Parco_6",
			"waypoints": [Vector3(-37.5, 0.0, 34.5), Vector3(-37.5, 0.0, 21.2), Vector3(-42.5, 0.0, 21.2), Vector3(-42.5, 0.0, 9.5), Vector3(-42.5, 0.0, 21.2), Vector3(-47.0, 0.0, 21.2), Vector3(-44.0, 0.0, 32.0), Vector3(-37.5, 0.0, 34.5)],
			"speed": 1.36,
			"style": {"shirt": "sweater_terracotta", "pants": "pants_khaki", "shoes": "sneaker_white", "hair": "hair_chestnut", "hair_style": "quiff"}
		},
		{
			"name": "Pedestrian_Miniera_7",
			"waypoints": [Vector3(-49.5, 0.0, -11.5), Vector3(-49.5, 0.0, -17.5), Vector3(-40.5, 0.0, -17.5), Vector3(-38.0, 0.0, -12.0), Vector3(-44.5, 0.0, -10.5)],
			"speed": 1.32,
			"style": {"shirt": "shirt_sky", "pants": "denim", "shoes": "shoe_black", "hair": "hair_dark", "hat": "hardhat", "vest": "vest_safety"}
		},
		{
			"name": "Pedestrian_PoPromenade_8",
			"waypoints": [Vector3(-14.0, 0.0, 63.8), Vector3(8.5, 0.0, 63.8), Vector3(16.0, 0.0, 66.2), Vector3(16.0, 0.0, 69.8), Vector3(16.0, 0.0, 64.0), Vector3(36.0, 0.0, 63.8), Vector3(8.0, 0.0, 62.6)],
			"speed": 1.22,
			"style": {"female": true, "shirt": "sweater_mustard", "pants": "pants_charcoal", "shoes": "shoe_black", "hair": "hair_auburn", "hair_style": "ponytail"}
		},
		{
			"name": "Pedestrian_PosteMercato_9",
			"waypoints": [Vector3(64.8, 0.0, 11.4), Vector3(64.8, 0.0, 7.6), Vector3(64.8, 0.0, 11.4), Vector3(76.5, 0.0, 11.4), Vector3(79.0, 0.0, 16.0), Vector3(79.0, 0.0, 11.4), Vector3(70.5, 0.0, 11.4)],
			"speed": 1.40,
			"style": {"shirt": "shirt_flannel_blue", "pants": "pants_chino", "shoes": "leather", "hair": "hair_salt", "glasses": true}
		},
		{
			"name": "Pedestrian_OGRPlaza_10",
			"waypoints": [Vector3(82.0, 0.0, 2.75), Vector3(92.0, 0.0, 2.75), Vector3(94.5, 0.0, 1.2), Vector3(90.5, 0.0, 4.8), Vector3(79.5, 0.0, 3.5), Vector3(74.5, 0.0, -1.5), Vector3(82.0, 0.0, -1.0)],
			"speed": 1.52,
			"style": {"shirt": "shirt_plum", "pants": "pants_navy", "shoes": "sneaker_white", "hair": "hair_dark", "hair_style": "quiff", "glasses": true}
		},
		{
			"name": "Pedestrian_BorgoPoEast_11",
			"waypoints": [Vector3(4.0, 0.0, 49.0), Vector3(13.0, 0.0, 49.0), Vector3(24.0, 0.0, 52.8), Vector3(41.5, 0.0, 52.8), Vector3(44.5, 0.0, 53.5), Vector3(16.0, 0.0, 53.0)],
			"speed": 1.35,
			"style": {"female": true, "shirt": "shirt_linen_cream", "pants": "pants_khaki", "shoes": "shoe_black", "hair": "hair_brown", "hair_style": "bob"}
		},
		{
			"name": "Pedestrian_CampusEinaudi_12",
			"waypoints": [Vector3(52.5, 0.0, 86.0), Vector3(52.5, 0.0, 114.0), Vector3(62.0, 0.0, 117.5), Vector3(53.5, 0.0, 100.0), Vector3(68.0, 0.0, 100.0), Vector3(53.5, 0.0, 99.0)],
			"speed": 1.32,
			"style": {"shirt": "shirt_ochre", "pants": "denim", "shoes": "sneaker_white", "hair": "hair_brown", "hair_style": "short"}
		},
		{
			"name": "Pedestrian_CampoGrano_13",
			"waypoints": [Vector3(75.5, 0.0, -4.0), Vector3(83.5, 0.0, -4.0), Vector3(83.5, 0.0, -7.5), Vector3(76.5, 0.0, -2.5)],
			"speed": 1.24,
			"style": {"female": true, "shirt": "shirt_olive_sage", "pants": "pants_chino", "shoes": "shoe_black", "hair": "hair_chestnut", "hair_style": "ponytail"}
		},
		{
			"name": "Pedestrian_OltrePoCampus_14",
			"waypoints": [Vector3(52.0, 0.0, 78.5), Vector3(56.0, 0.0, 88.0), Vector3(51.5, 0.0, 112.0), Vector3(49.5, 0.0, 95.0)],
			"speed": 1.38,
			"style": {"shirt": "hoodie_teal", "pants": "pants_charcoal", "shoes": "sneaker_white", "hair": "hair_blonde", "hair_style": "short", "glasses": true}
		},
		{
			"name": "Pedestrian_MolePlaza_15",
			"waypoints": [Vector3(19.0, 0.0, 106.0), Vector3(39.0, 0.0, 106.0), Vector3(44.0, 0.0, 117.0), Vector3(28.0, 0.0, 119.0), Vector3(19.0, 0.0, 116.0)],
			"speed": 1.34,
			"style": {"female": true, "shirt": "shirt_ruby", "pants": "denim", "shoes": "shoe_black", "hair": "hair_auburn", "hair_style": "bob", "glasses": true}
		},
		{
			"name": "Pedestrian_OltrePoSabaudo_16",
			"waypoints": [Vector3(24.0, 0.0, 81.0), Vector3(29.0, 0.0, 104.0), Vector3(36.0, 0.0, 116.0), Vector3(29.0, 0.0, 102.0)],
			"speed": 1.28,
			"style": {"shirt": "shirt_flannel_blue", "pants": "pants_chino", "shoes": "leather", "hair": "hair_brown", "hair_style": "quiff"}
		}
	]

	for r in routes:
		var holder := Node3D.new()
		holder.name = str(r["name"])
		var wps: Array = r["waypoints"]
		holder.position = wps[0]
		var init_dir := (wps[1] as Vector3) - (wps[0] as Vector3)
		init_dir.y = 0.0
		if init_dir.length_squared() > 0.001:
			holder.rotation.y = atan2(init_dir.x, init_dir.z)
		add_child(holder)

		VillageProps.add_npc_model(holder, r["style"])
		var model := holder.get_node_or_null("Model") as Node3D
		var anim: AnimationPlayer = model.find_child("AnimationPlayer", true, false) if model else null
		var spd := float(r["speed"])
		if anim:
			if anim.has_animation("Walk"):
				anim.set_meta("base_loop_anim", "Walk")
				anim.speed_scale = clampf(spd / 1.36, 0.85, 1.25)
				anim.play("Walk")
				anim.advance(float(_pedestrians.size()) * 0.19)
			elif anim.has_animation("Idle"):
				anim.set_meta("base_loop_anim", "Idle")
				anim.play("Idle")

		_pedestrians.append({
			"node": holder,
			"model": model,
			"anim": anim,
			"waypoints": wps.duplicate(),
			"base_waypoints": wps.duplicate(),
			"target_idx": 1,
			"speed": spd,
			"base_speed": spd,
			"pause_timer": 0.0,
			"state": "Walk",
			"step_count": 0,
			"seed": _pedestrians.size(),
			"is_elegant": (r["name"] == "Pedestrian_LungoPo_5")
		})

func _spawn_city_map2_pedestrians_and_autonomous_car() -> void:
	var co: Vector3 = TechOpsManager.CITY_ORIGIN
	# 10 Pedoni nella Città Direzionale (Mappa 2): 9 su 10 (90% esatto!) sono ELEGANTI in abito formale/tailleur/trench!
	var city_routes: Array[Dictionary] = [
		{
			"name": "CityPedestrian_1", "elegant": true, "speed": 1.38,
			"wps": [co + Vector3(-6.4, 0.08, -21.0), co + Vector3(-6.4, 0.08, -6.5), co + Vector3(-22.0, 0.08, -6.5), co + Vector3(-6.4, 0.08, -14.0)],
			"style": ELEGANT_CITY_STYLES[0]
		},
		{
			"name": "CityPedestrian_2", "elegant": true, "speed": 1.34,
			"wps": [co + Vector3(6.4, 0.08, -22.0), co + Vector3(6.4, 0.08, -6.5), co + Vector3(26.5, 0.08, -6.5), co + Vector3(6.4, 0.08, -12.0)],
			"style": ELEGANT_CITY_STYLES[1]
		},
		{
			"name": "CityPedestrian_3", "elegant": true, "speed": 1.42,
			"wps": [co + Vector3(-6.4, 0.08, 6.5), co + Vector3(-6.4, 0.08, 29.0), co + Vector3(-28.0, 0.08, 6.5)],
			"style": ELEGANT_CITY_STYLES[2]
		},
		{
			"name": "CityPedestrian_4", "elegant": true, "speed": 1.32,
			"wps": [co + Vector3(6.4, 0.08, 6.5), co + Vector3(6.4, 0.08, 29.0), co + Vector3(24.0, 0.08, 6.5)],
			"style": ELEGANT_CITY_STYLES[3]
		},
		{
			"name": "CityPedestrian_5", "elegant": true, "speed": 1.44,
			"wps": [co + Vector3(-28.0, 0.08, -6.2), co + Vector3(-6.8, 0.08, -6.2), co + Vector3(-6.8, 0.08, -20.0)],
			"style": ELEGANT_CITY_STYLES[4]
		},
		{
			"name": "CityPedestrian_6", "elegant": true, "speed": 1.30,
			"wps": [co + Vector3(7.5, 0.08, -6.2), co + Vector3(29.0, 0.08, -6.2), co + Vector3(26.5, 0.08, -9.0), co + Vector3(21.0, 0.08, -6.2)],
			"style": ELEGANT_CITY_STYLES[5]
		},
		{
			"name": "CityPedestrian_7", "elegant": true, "speed": 1.36,
			"wps": [co + Vector3(-29.0, 0.08, 6.2), co + Vector3(-6.8, 0.08, 6.2), co + Vector3(-6.8, 0.08, 22.0)],
			"style": ELEGANT_CITY_STYLES[6]
		},
		{
			"name": "CityPedestrian_8", "elegant": true, "speed": 1.40,
			"wps": [co + Vector3(7.0, 0.08, 6.2), co + Vector3(31.0, 0.08, 6.2), co + Vector3(24.5, 0.08, 19.5), co + Vector3(7.0, 0.08, 19.5)],
			"style": ELEGANT_CITY_STYLES[7]
		},
		{
			"name": "CityPedestrian_9", "elegant": true, "speed": 1.35,
			"wps": [co + Vector3(-6.8, 0.08, -42.0), co + Vector3(-6.8, 0.08, -54.0), co + Vector3(-6.8, 0.08, -46.0)],
			"style": ELEGANT_CITY_STYLES[8]
		},
		{
			"name": "CityPedestrian_10", "elegant": false, "speed": 1.46,
			"wps": [co + Vector3(45.2, 0.08, -22.0), co + Vector3(45.2, 0.08, -7.0), co + Vector3(45.2, 0.08, -14.0)],
			"style": VILLAGE_CASUAL_STYLES[2]
		}
	]

	for i in range(city_routes.size()):
		var cr: Dictionary = city_routes[i]
		var holder := Node3D.new()
		holder.name = str(cr["name"])
		var wps: Array = cr["wps"]
		var is_eleg: bool = bool(cr["elegant"])
		holder.position = wps[0]
		holder.set_meta("is_elegant", is_eleg)
		holder.set_meta("active_style_signature", str(cr["style"].get("shirt", "")) + "_" + str(cr["style"].get("pants", "")))
		var init_dir: Vector3 = (wps[1] as Vector3) - (wps[0] as Vector3)
		init_dir.y = 0.0
		if init_dir.length_squared() > 0.001:
			holder.rotation.y = atan2(init_dir.x, init_dir.z)
		add_child(holder)

		VillageProps.add_npc_model(holder, cr["style"])
		var model := holder.get_node_or_null("Model") as Node3D
		var anim: AnimationPlayer = model.find_child("AnimationPlayer", true, false) if model else null
		var spd := float(cr["speed"])
		if anim and anim.has_animation("Walk"):
			anim.set_meta("base_loop_anim", "Walk")
			anim.speed_scale = clampf(spd / 1.36, 0.85, 1.25)
			anim.play("Walk")
			anim.advance(float(i) * 0.23)

		_city_pedestrians.append({
			"node": holder,
			"model": model,
			"anim": anim,
			"waypoints": wps.duplicate(),
			"base_waypoints": wps.duplicate(),
			"target_idx": 1,
			"speed": spd,
			"base_speed": spd,
			"pause_timer": 0.0,
			"state": "Walk",
			"step_count": 0,
			"seed": 100 + i,
			"is_elegant": is_eleg
		})

	# Auto a Guida Autonoma che esce dal Garage sul retro dell'Ufficio e gira nelle vie della Città!
	_auto_car_wps = [
		co + Vector3(-11.8, 0.0, -26.5),
		co + Vector3(-2.3, 0.0, -26.5),
		co + Vector3(-2.3, 0.0, 2.2),
		co + Vector3(40.0, 0.0, 2.2),
		co + Vector3(40.0, 0.0, -40.0),
		co + Vector3(2.3, 0.0, -40.0),
		co + Vector3(2.3, 0.0, -26.5),
		co + Vector3(-7.5, 0.0, -26.5)
	]
	_autonomous_car = Node3D.new()
	_autonomous_car.name = "AutonomousCityCar"
	_autonomous_car.position = _auto_car_wps[0]
	_autonomous_car.rotation.y = PI * 0.5
	add_child(_autonomous_car)
	CITY_MAP_BUILDER_SCRIPT.build_autonomous_car_visual(_autonomous_car)
	VillageProps.attach_solid_car_collider(_autonomous_car)
	_auto_car_wheels.clear()
	for wi in range(4):
		var wn := _autonomous_car.get_node_or_null("Wheel_%d" % wi) as MeshInstance3D
		if wn:
			_auto_car_wheels.append(wn)
	_auto_car_wp_idx = 1

func _spawn_takeaway_and_scooter_entities() -> void:
	_takeaway_customer = Node3D.new()
	_takeaway_customer.name = "TakeawayCustomer_Pizza"
	_takeaway_customer.position = Vector3(58.0, 0.0, 118.2)
	add_child(_takeaway_customer)
	VillageProps.add_npc_model(_takeaway_customer, {
		"shirt": "sweater_terracotta", "pants": "denim", "shoes": "sneaker_white",
		"hair": "hair_dark", "hair_style": "short"
	})
	_takeaway_skel = _takeaway_customer.find_child("Skeleton3D", true, false) as Skeleton3D
	_takeaway_pizza_box = MeshInstance3D.new()
	_takeaway_pizza_box.name = "PizzaBoxHeld"
	_takeaway_pizza_box.mesh = VillageProps.add_pizza_box_mesh()
	_takeaway_pizza_box.position = Vector3(0.0, 1.02, 0.34)
	_takeaway_customer.add_child(_takeaway_pizza_box)
	_takeaway_customer.visible = false
	var tcust_anim: AnimationPlayer = _takeaway_customer.find_child("AnimationPlayer", true, false)
	if tcust_anim and tcust_anim.has_animation("Walk"):
		tcust_anim.play("Walk")

	_delivery_scooter = VillageProps.add_delivery_scooter(self)
	_delivery_scooter.position = Vector3(55.0, 0.0, 116.0)
	_delivery_scooter.visible = false

func _spawn_moving_traffic() -> void:
	var co: Vector3 = TechOpsManager.CITY_ORIGIN
	# Traffico automobilistico in Mappa 1 (Viale Lungo Po) + Mappa 2 ampliata (148x140m) — TUTTE LE AUTO SOLIDE!
	var lanes := [
		{
			"name": "MovingCar_LungoPo_East",
			"start": Vector3(-20.0, 0.0, 56.7),
			"end": Vector3(50.0, 0.0, 56.7),
			"rot_y": PI * 0.5,
			"speed": 6.2,
			"color": "car_cream"
		},
		{
			"name": "MovingCar_LungoPo_West",
			"start": Vector3(50.0, 0.0, 59.3),
			"end": Vector3(-20.0, 0.0, 59.3),
			"rot_y": -PI * 0.5,
			"speed": 5.8,
			"color": "car_sage"
		},
		{
			"name": "MovingCar_City_Southbound",
			"start": co + Vector3(-2.3, 0.0, -54.0),
			"end": co + Vector3(-2.3, 0.0, 52.0),
			"rot_y": 0.0,
			"speed": 6.8,
			"color": "car_yellow"
		},
		{
			"name": "MovingCar_City_Northbound",
			"start": co + Vector3(2.3, 0.0, 52.0),
			"end": co + Vector3(2.3, 0.0, -54.0),
			"rot_y": PI,
			"speed": 6.6,
			"color": "car_blue"
		},
		{
			"name": "MovingCar_City_Eastbound",
			"start": co + Vector3(-62.0, 0.0, 2.2),
			"end": co + Vector3(62.0, 0.0, 2.2),
			"rot_y": PI * 0.5,
			"speed": 6.2,
			"color": "car_red"
		},
		{
			"name": "MovingCar_City_Westbound",
			"start": co + Vector3(62.0, 0.0, -2.2),
			"end": co + Vector3(-62.0, 0.0, -2.2),
			"rot_y": -PI * 0.5,
			"speed": 6.4,
			"color": "car_cream"
		},
		{
			"name": "MovingCar_City_WestAve",
			"start": co + Vector3(-40.0, 0.0, -40.0),
			"end": co + Vector3(-40.0, 0.0, 40.0),
			"rot_y": 0.0,
			"speed": 6.0,
			"color": "car_sage"
		},
		{
			"name": "MovingCar_City_SouthRing",
			"start": co + Vector3(-56.0, 0.0, 40.0),
			"end": co + Vector3(56.0, 0.0, 40.0),
			"rot_y": PI * 0.5,
			"speed": 5.9,
			"color": "car_blue"
		}
	]

	var wheel_mesh := VillageProps.add_car_wheel_mesh("tire", "steel", 0.30, 0.22)
	var wheel_offsets: Array[Vector3] = [
		Vector3(-0.76, 0.30, -1.06),
		Vector3(0.76, 0.30, -1.06),
		Vector3(-0.76, 0.30, 1.06),
		Vector3(0.76, 0.30, 1.06)
	]

	for l in lanes:
		var car_node := Node3D.new()
		car_node.name = str(l["name"])
		car_node.position = l["start"]
		car_node.rotation.y = float(l["rot_y"])
		var sm := StyleMesh.new()
		VillageProps.add_car_body(sm, Vector3.ZERO, 0.0, str(l["color"]))
		var mi := MeshInstance3D.new()
		mi.name = "Body"
		mi.mesh = sm.to_mesh(Callable(VillageMaterials, "mat"))
		car_node.add_child(mi)
		VillageProps.attach_solid_car_collider(car_node)

		var wheels: Array[MeshInstance3D] = []
		for wi in range(wheel_offsets.size()):
			var wmi := MeshInstance3D.new()
			wmi.name = "Wheel_%d" % wi
			wmi.mesh = wheel_mesh
			wmi.position = wheel_offsets[wi]
			wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			car_node.add_child(wmi)
			wheels.append(wmi)

		add_child(car_node)

		var car_entry := {
			"node": car_node,
			"wheels": wheels,
			"start": l["start"],
			"end": l["end"],
			"rot_forward": float(l["rot_y"]),
			"rot_backward": wrapf(float(l["rot_y"]) + PI, -PI, PI),
			"speed": float(l["speed"]),
			"forward": true
		}
		if str(l["name"]).begins_with("MovingCar_City_"):
			_city_moving_cars.append(car_entry)
		else:
			_moving_cars.append(car_entry)

func _process(delta: float) -> void:
	if GameManager.current_state == GameManager.GameState.MAIN_MENU or GameManager.current_state == GameManager.GameState.PAUSED:
		return
	_time_acc += delta
	_update_standing_npcs(delta)
	_update_office_coworkers(delta)
	_update_pedestrians(delta)
	_update_city_pedestrians_and_autonomous_car(delta)
	_update_moving_cars(delta)
	_update_takeaway_and_scooter(delta)

func _update_standing_npcs(delta: float) -> void:
	var player_pos: Vector3 = GameManager.player_node.global_position if is_instance_valid(GameManager.player_node) else Vector3(0, 0, -999)
	for item in _tracked_npcs:
		var n := item["node"] as Node3D
		if not is_instance_valid(n):
			continue
		var model := item["model"] as Node3D
		if not is_instance_valid(model):
			continue
		var base_rot := float(item["base_rot_y"])
		var phase := float(item["phase"])
		var npc_pos := n.global_position
		var dist := npc_pos.distance_to(player_pos)

		if dist < 5.2:
			# Si orienta dolcemente verso il giocatore quando si avvicina
			var dir := (player_pos - npc_pos)
			dir.y = 0.0
			if dir.length_squared() > 0.01:
				var world_target_yaw := atan2(dir.x, dir.z)
				var parent_yaw := n.get_parent_node_3d().global_rotation.y if n.get_parent_node_3d() else 0.0
				var local_target := world_target_yaw - parent_yaw
				var diff := wrapf(local_target - base_rot, -PI, PI)
				diff = clampf(diff, -0.65, 0.65)
				n.rotation.y = lerp_angle(n.rotation.y, base_rot + diff, delta * 4.5)
		else:
			# Micro-rotazione lavorativa coerente col negozio
			var work_sway := sin(_time_acc * 1.1 + phase) * 0.14
			n.rotation.y = lerp_angle(n.rotation.y, base_rot + work_sway, delta * 2.5)

func _set_ped_anim(p: Dictionary, anim_name: String, speed_scale_val: float) -> void:
	var anim := p.get("anim", null) as AnimationPlayer
	if not is_instance_valid(anim):
		return
	anim.speed_scale = speed_scale_val
	if str(p.get("state", "")) == anim_name:
		return
	p["state"] = anim_name
	anim.set_meta("base_loop_anim", anim_name)
	if anim.has_animation(anim_name):
		anim.play(anim_name, 0.16)

func _update_pedestrians(delta: float) -> void:
	for p in _pedestrians:
		var node := p["node"] as Node3D
		if not is_instance_valid(node):
			continue
		var pause := float(p["pause_timer"])
		if pause > 0.0:
			p["pause_timer"] = pause - delta
			if bool(p.get("doing_gesture", false)):
				var anim := p.get("anim", null) as AnimationPlayer
				if anim != null and not anim.is_playing():
					p["doing_gesture"] = false
					_set_ped_anim(p, "Idle", 1.0)
			else:
				_set_ped_anim(p, "Idle", 1.0)
			continue
		var wps: Array = p["waypoints"]
		var tidx := int(p["target_idx"])
		var tgt: Vector3 = wps[tidx]
		var cur := node.position
		var to_tgt := tgt - cur
		to_tgt.y = 0.0
		var dist := to_tgt.length()
		var spd := float(p["speed"])
		if dist <= spd * delta + 0.08:
			node.position = Vector3(tgt.x, 0.0, tgt.z)
			var step_n := int(p.get("step_count", 0)) + 1
			var seed_v := int(p.get("seed", 0))
			p["step_count"] = step_n
			p["target_idx"] = (tidx + 1) % wps.size()
			var dur_lut := [0.65, 1.35, 0.90, 2.35, 1.15, 2.75]
			p["pause_timer"] = float(dur_lut[(step_n + seed_v) % dur_lut.size()])
			var anim := p.get("anim", null) as AnimationPlayer
			if (step_n + seed_v) % 4 == 0 and anim != null and anim.has_animation("Interact"):
				p["doing_gesture"] = true
				p["state"] = "Interact"
				anim.play("Interact", 0.14)
			else:
				p["doing_gesture"] = false
				_set_ped_anim(p, "Idle", 1.0)
		else:
			p["doing_gesture"] = false
			var dir := to_tgt / dist
			var target_yaw := atan2(dir.x, dir.z)
			node.rotation.y = lerp_angle(node.rotation.y, target_yaw, minf(1.0, delta * 9.5))
			var yaw_err := absf(wrapf(target_yaw - node.rotation.y, -PI, PI))
			var anim_rate := clampf(spd / 1.38, 0.8, 1.35)
			_set_ped_anim(p, "Walk", anim_rate)
			# Avanza solo dopo essersi allineato alla direzione di marcia: zero slittamento laterale!
			if yaw_err < 0.45:
				var forward_vec := Vector3(sin(node.rotation.y), 0.0, cos(node.rotation.y))
				var step := minf(dist, spd * delta)
				node.position += forward_vec * step
			node.position.y = 0.0

func _update_city_pedestrians_and_autonomous_car(delta: float) -> void:
	for p in _city_pedestrians:
		var node := p["node"] as Node3D
		if not is_instance_valid(node):
			continue
		var pause := float(p["pause_timer"])
		if pause > 0.0:
			p["pause_timer"] = pause - delta
			_set_ped_anim(p, "Idle", 1.0)
			continue
		var wps: Array = p["waypoints"]
		var tidx := int(p["target_idx"])
		var tgt: Vector3 = wps[tidx]
		var cur := node.position
		var to_tgt := tgt - cur
		to_tgt.y = 0.0
		var dist := to_tgt.length()
		var spd := float(p["speed"])
		var co_x: float = TechOpsManager.CITY_ORIGIN.x
		var on_sidewalk_y: float = 0.08 if absf(node.position.x - co_x) > 5.1 else 0.02
		if dist <= spd * delta + 0.08:
			node.position = Vector3(tgt.x, on_sidewalk_y, tgt.z)
			var step_n := int(p.get("step_count", 0)) + 1
			p["step_count"] = step_n
			p["target_idx"] = (tidx + 1) % wps.size()
			p["pause_timer"] = 0.65 + float((step_n + int(p.get("seed", 0))) % 3) * 0.45
			_set_ped_anim(p, "Idle", 1.0)
		else:
			var dir := to_tgt / dist
			var target_yaw := atan2(dir.x, dir.z)
			node.rotation.y = lerp_angle(node.rotation.y, target_yaw, minf(1.0, delta * 9.5))
			var yaw_err := absf(wrapf(target_yaw - node.rotation.y, -PI, PI))
			_set_ped_anim(p, "Walk", clampf(spd / 1.38, 0.85, 1.30))
			if yaw_err < 0.45:
				var forward_vec := Vector3(sin(node.rotation.y), 0.0, cos(node.rotation.y))
				node.position += forward_vec * minf(dist, spd * delta)
			node.position.y = on_sidewalk_y

	if is_instance_valid(_autonomous_car) and not _auto_car_wps.is_empty():
		var player_pos: Vector3 = GameManager.player_node.global_position if is_instance_valid(GameManager.player_node) else Vector3(0, 0, -999)
		if _autonomous_car.global_position.distance_to(player_pos) >= 3.4:
			var atgt: Vector3 = _auto_car_wps[_auto_car_wp_idx]
			var adiff := atgt - _autonomous_car.position
			adiff.y = 0.0
			var adist := adiff.length()
			var aspd := 6.8
			if adist <= aspd * delta + 0.16:
				_autonomous_car.position = Vector3(atgt.x, 0.0, atgt.z)
				_auto_car_wp_idx = (_auto_car_wp_idx + 1) % _auto_car_wps.size()
			else:
				var adir := adiff / adist
				var ayaw := atan2(adir.x, adir.z)
				_autonomous_car.rotation.y = lerp_angle(_autonomous_car.rotation.y, ayaw, minf(1.0, delta * 6.5))
				var move_d := minf(adist, aspd * delta)
				_autonomous_car.position += adir * move_d
				var wspin := move_d / 0.30
				for w in _auto_car_wheels:
					if is_instance_valid(w):
						w.rotate_x(wspin)

func get_city_elegant_pedestrian_ratio() -> float:
	if _city_pedestrians.is_empty():
		return 0.0
	var eleg_cnt := 0
	for p in _city_pedestrians:
		var n := p.get("node", null) as Node3D
		var is_el := bool(p.get("is_elegant", false))
		if is_instance_valid(n) and n.has_meta("is_elegant"):
			is_el = bool(n.get_meta("is_elegant"))
		if is_el:
			eleg_cnt += 1
	return float(eleg_cnt) / float(_city_pedestrians.size())

func get_pedestrian_style_signatures(map_id: int = 1) -> Array[String]:
	var out: Array[String] = []
	var arr: Array[Dictionary] = _city_pedestrians if map_id == 2 else _pedestrians
	for p in arr:
		var n := p.get("node", null) as Node3D
		if is_instance_valid(n):
			out.append("%s:%.2f" % [str(n.get_meta("active_style_signature", "")), float(p.get("speed", 1.35))])
	return out

func update_pedestrians_by_time(day: int, hour: int) -> void:
	var key := day * 24 + hour
	if key == _last_ped_time_key:
		return
	_last_ped_time_key = key

	# 1. Mappa 1 (Torino Borgo): varia abiti, velocità e ordine/direzione tappe in base a ora e giorno!
	for i in range(_pedestrians.size()):
		var p: Dictionary = _pedestrians[i]
		var n := p.get("node", null) as Node3D
		if not is_instance_valid(n):
			continue
		var h_seed: int = posmod(day * 173 + hour * 29 + i * 43, 10000)
		var style_idx: int = posmod(h_seed, VILLAGE_CASUAL_STYLES.size())
		var st_def: Dictionary = VILLAGE_CASUAL_STYLES[style_idx]
		# Il minatore #7 mantiene casco/gilet in cava ma varia camicia/velocità
		if str(n.name) == "Pedestrian_Miniera_7":
			st_def = st_def.duplicate()
			st_def["hat"] = "hardhat"
			st_def["vest"] = "vest_safety"
		_apply_pedestrian_restyle(n, st_def)
		var base_spd: float = float(p.get("base_speed", 1.35))
		var new_spd: float = clampf(base_spd + float(posmod(h_seed, 5) - 2) * 0.05, 1.20, 1.56)
		p["speed"] = new_spd
		var bwps: Array = p.get("base_waypoints", p.get("waypoints", []))
		if bwps.size() >= 3:
			var rot_wps: Array = bwps.duplicate()
			if posmod(day + hour + i, 2) == 1:
				rot_wps.reverse()
			p["waypoints"] = rot_wps
			p["target_idx"] = posmod(int(p.get("target_idx", 1)) + posmod(hour, 2), rot_wps.size())
		var sig_v: String = "%s_%s_d%d_h%d_s%d" % [str(st_def.get("shirt", "")), str(st_def.get("pants", "")), day, hour, style_idx]
		n.set_meta("active_style_signature", sig_v)
		_pedestrians[i] = p

	# 2. Mappa 2 (Città Direzionale): 90% resta SEMPRE elegante (ruotando abiti formali per ora/giorno), 10% casual!
	for j in range(_city_pedestrians.size()):
		var cp: Dictionary = _city_pedestrians[j]
		var cn := cp.get("node", null) as Node3D
		if not is_instance_valid(cn):
			continue
		var c_seed: int = posmod(day * 197 + hour * 31 + j * 53, 10000)
		var is_eleg: bool = (j < 9) # 9 su 10 = 90% eleganti!
		cp["is_elegant"] = is_eleg
		cn.set_meta("is_elegant", is_eleg)
		var c_style: Dictionary = ELEGANT_CITY_STYLES[posmod(c_seed, ELEGANT_CITY_STYLES.size())] if is_eleg else VILLAGE_CASUAL_STYLES[posmod(c_seed, VILLAGE_CASUAL_STYLES.size())]
		_apply_pedestrian_restyle(cn, c_style)
		var c_base_spd: float = float(cp.get("base_speed", 1.38))
		cp["speed"] = clampf(c_base_spd + float(posmod(c_seed, 5) - 2) * 0.04, 1.22, 1.56)
		var cbwps: Array = cp.get("base_waypoints", cp.get("waypoints", []))
		if cbwps.size() >= 3:
			var crot_wps: Array = cbwps.duplicate()
			if posmod(day + hour + j, 2) == 1:
				crot_wps.reverse()
			cp["waypoints"] = crot_wps
			cp["target_idx"] = posmod(int(cp.get("target_idx", 1)) + 1, crot_wps.size())
		var sig_c: String = "%s_%s_d%d_h%d" % [str(c_style.get("shirt", "")), str(c_style.get("pants", "")), day, hour]
		cn.set_meta("active_style_signature", sig_c)
		_city_pedestrians[j] = cp

func _apply_pedestrian_restyle(holder: Node3D, style: Dictionary) -> void:
	var body_mi := holder.find_child("BodyMesh", true, false) as MeshInstance3D
	if body_mi and body_mi.mesh is ArrayMesh:
		VillageCharacters._apply_surface_materials(body_mi.mesh as ArrayMesh, style)

func _update_moving_cars(delta: float) -> void:
	var player_pos: Vector3 = GameManager.player_node.global_position if is_instance_valid(GameManager.player_node) else Vector3(0, 0, -999)
	var all_cars: Array[Dictionary] = []
	all_cars.append_array(_moving_cars)
	all_cars.append_array(_city_moving_cars)
	for c in all_cars:
		var node := c["node"] as Node3D
		if not is_instance_valid(node):
			continue
		# Rallenta/si ferma se il giocatore attraversa proprio davanti all'auto
		if node.global_position.distance_to(player_pos) < 3.8:
			continue
		var is_fwd := bool(c["forward"])
		var tgt: Vector3 = c["end"] if is_fwd else c["start"]
		var target_yaw: float = float(c["rot_forward"]) if is_fwd else float(c["rot_backward"])
		node.rotation.y = lerp_angle(node.rotation.y, target_yaw, minf(1.0, delta * 4.2))
		var yaw_err := absf(wrapf(target_yaw - node.rotation.y, -PI, PI))
		if yaw_err > 0.28:
			# Sterzata dolce al capolinea prima di ripartire
			continue
		var cur := node.position
		var to_tgt := tgt - cur
		to_tgt.y = 0.0
		var dist := to_tgt.length()
		var spd := float(c["speed"])
		if dist <= spd * delta + 0.15:
			node.position = Vector3(tgt.x, 0.0, tgt.z)
			c["forward"] = not is_fwd
		else:
			var move_dist := minf(dist, spd * delta)
			node.position += (to_tgt / dist) * move_dist
			var wheel_spin := move_dist / 0.30
			for w in (c["wheels"] as Array):
				if is_instance_valid(w):
					(w as Node3D).rotate_x(wheel_spin)

func _update_takeaway_and_scooter(delta: float) -> void:
	if not is_instance_valid(TechOpsManager):
		return
	var active_service: bool = TechOpsManager.takeaway_owned and TechOpsManager.takeaway_pizzaiolo_id != "" and not TechOpsManager.is_pizzaiolo_on_strike() and TechOpsManager.takeaway_grain >= 0.5
	if is_instance_valid(_takeaway_customer):
		_takeaway_customer.visible = active_service
		if active_service:
			var cust_wps: Array[Vector3] = [
				Vector3(58.0, 0.0, 118.4),
				Vector3(54.0, 0.0, 114.5),
				Vector3(44.0, 0.0, 116.0),
				Vector3(28.0, 0.0, 110.0),
				Vector3(52.0, 0.0, 81.0),
				Vector3(56.0, 0.0, 114.5)
			]
			var tgt: Vector3 = cust_wps[_cust_wp_idx]
			var delta_v := tgt - _takeaway_customer.position
			delta_v.y = 0.0
			var d := delta_v.length()
			if d <= 1.35 * delta + 0.08:
				_takeaway_customer.position = Vector3(tgt.x, 0.0, tgt.z)
				_cust_wp_idx = (_cust_wp_idx + 1) % cust_wps.size()
			else:
				var dir := delta_v / d
				_takeaway_customer.rotation.y = lerp_angle(_takeaway_customer.rotation.y, atan2(dir.x, dir.z), minf(1.0, delta * 8.0))
				_takeaway_customer.position += dir * minf(d, 1.35 * delta)
			var holding_box := (_cust_wp_idx >= 1 and _cust_wp_idx <= 4)
			if is_instance_valid(_takeaway_pizza_box):
				_takeaway_pizza_box.visible = holding_box
			var tc_anim: AnimationPlayer = _takeaway_customer.find_child("AnimationPlayer", true, false)
			if tc_anim:
				var want_anim := "WalkHoldBox" if holding_box and tc_anim.has_animation("WalkHoldBox") else "Walk"
				if tc_anim.current_animation != want_anim and tc_anim.has_animation(want_anim):
					tc_anim.play(want_anim, 0.16)
			if holding_box and is_instance_valid(_takeaway_pizza_box):
				if _takeaway_skel == null or not is_instance_valid(_takeaway_skel):
					_takeaway_skel = _takeaway_customer.find_child("Skeleton3D", true, false) as Skeleton3D
				if _takeaway_skel:
					VillageCharacters.place_held_box(_takeaway_skel, _takeaway_pizza_box, _takeaway_customer, 0.025)

	var app_rider_active: bool = TechOpsManager.takeaway_owned and TechOpsManager.takeaway_app_done
	if is_instance_valid(_delivery_scooter):
		_delivery_scooter.visible = app_rider_active
		if app_rider_active:
			var sc_wps: Array[Vector3] = [
				Vector3(54.5, 0.0, 116.5),
				Vector3(34.0, 0.0, 115.0),
				Vector3(18.0, 0.0, 110.0),
				Vector3(24.0, 0.0, 96.0),
				Vector3(52.0, 0.0, 81.0),
				Vector3(52.0, 0.0, 58.0),
				Vector3(8.2, 0.0, 58.0),
				Vector3(8.2, 0.0, 28.0),
				Vector3(28.0, 0.0, 28.0),
				Vector3(62.0, 0.0, 28.0),
				Vector3(79.0, 0.0, 20.0),
				Vector3(79.0, 0.0, 10.0),
				Vector3(79.0, 0.0, 28.0),
				Vector3(24.0, 0.0, 28.0),
				Vector3(8.2, 0.0, 58.0),
				Vector3(52.0, 0.0, 58.0),
				Vector3(52.0, 0.0, 84.0)
			]
			var stgt: Vector3 = sc_wps[_scooter_wp_idx]
			var sdiff := stgt - _delivery_scooter.position
			sdiff.y = 0.0
			var sd := sdiff.length()
			var sspd := 7.2
			if sd <= sspd * delta + 0.18:
				_delivery_scooter.position = Vector3(stgt.x, 0.0, stgt.z)
				_scooter_wp_idx = (_scooter_wp_idx + 1) % sc_wps.size()
			else:
				var sdir := sdiff / sd
				_delivery_scooter.rotation.y = lerp_angle(_delivery_scooter.rotation.y, atan2(sdir.x, sdir.z), minf(1.0, delta * 7.5))
				_delivery_scooter.position += sdir * minf(sd, sspd * delta)

	_sync_v21_world_entities()

func _sync_v21_world_entities() -> void:
	var root := get_tree().root if get_tree() else null
	if root == null or not is_instance_valid(TechOpsManager):
		return
	var drone_done: bool = TechOpsManager.drone_built
	var mario_moved: bool = TechOpsManager.takeaway_owned and TechOpsManager.takeaway_pizzaiolo_id == "mario"
	var pre_mario_contract: bool = not (is_instance_valid(ContractManager) and ContractManager.is_contract_completed("pizzeria_da_mario"))
	var piz_open: bool = pre_mario_contract or (ShopManager.is_shop_open("pizzeria") if is_instance_valid(ShopManager) else true)
	var orig_piz := root.find_child("Pizzeria", true, false) as Node3D
	if orig_piz:
		var m_old := orig_piz.get_node_or_null("MarioNPC") as Node3D
		var m_sub := orig_piz.get_node_or_null("SubstituteChefNPC") as Node3D
		if m_old:
			m_old.visible = piz_open and (not mario_moved)
		if m_sub:
			m_sub.visible = piz_open and mario_moved
	var tk_piz := root.find_child("PizzeriaAsporto", true, false) as Node3D
	if tk_piz:
		var sh := tk_piz.get_node_or_null("TakeawayClosedShutter") as Node3D
		var tkm := tk_piz.get_node_or_null("TakeawayMarioNPC") as Node3D
		var tkl := tk_piz.get_node_or_null("TakeawayLorenzoNPC") as Node3D
		var tk_cnt := tk_piz.get_node_or_null("TakeawayCounter") as Node3D
		if sh:
			sh.visible = not TechOpsManager.takeaway_owned
		if tkm:
			tkm.visible = TechOpsManager.takeaway_owned and TechOpsManager.takeaway_pizzaiolo_id == "mario"
		if tkl:
			tkl.visible = TechOpsManager.takeaway_owned and TechOpsManager.takeaway_pizzaiolo_id == "lorenzo"
		if tk_cnt:
			var bcn := tk_cnt.get_node_or_null("Beacon") as Node3D
			if bcn:
				bcn.visible = drone_done and (not TechOpsManager.takeaway_owned)

	var bb_root := root.find_child("TakeawayBillboards", true, false) as Node3D
	if bb_root:
		bb_root.visible = drone_done
		for ch in bb_root.get_children():
			if ch is CollisionObject3D:
				(ch as CollisionObject3D).collision_layer = 3 if drone_done else 0
			elif ch is StaticBody3D:
				(ch as StaticBody3D).collision_layer = 1 if drone_done else 0
		var frame_node := bb_root.get_node_or_null("BillboardsFrameMesh")
		if frame_node:
			for fch in frame_node.get_children():
				if fch is StaticBody3D:
					(fch as StaticBody3D).collision_layer = 1 if drone_done else 0

	var farm_root := root.find_child("WheatFarmRoot", true, false) as Node3D
	if farm_root:
		farm_root.visible = drone_done
		for fch in farm_root.find_children("*", "StaticBody3D", true, false):
			if fch.has_method("get_prompt"):
				(fch as StaticBody3D).collision_layer = 3 if drone_done else 0
			else:
				(fch as StaticBody3D).collision_layer = 1 if drone_done else 0

	var wgate := root.find_child("WheatFieldGate", true, false) as Node3D
	if wgate:
		wgate.visible = not drone_done
		var wgb := wgate.get_node_or_null("WheatGateBody") as StaticBody3D
		if wgb:
			wgb.collision_layer = 0 if drone_done else 1

	var crops := root.find_child("WheatCropsVisual", true, false) as Node3D
	if crops:
		var ratio := clampf(TechOpsManager.wheat_ready / 100.0, 0.12, 1.0)
		crops.scale = Vector3(1.0, lerpf(0.28, 1.0, ratio), 1.0)

	# v2.3: Sincronizza apertura dei 4 Padiglioni OGR (Pizzeria €20k + 3 Skill Uni) e Galleria del Moncenisio (€50k Auto)
	var pods_open: bool = TechOpsManager.are_all_ogr_pavilions_unlocked()
	var pod_proj_map := {2: "ogr_proj_auto", 3: "ogr_proj_robot_warehouse", 4: "ogr_proj_aerospace"}
	for pnum in [2, 3, 4]:
		var pdoor := root.find_child("OGRPodDoor_%d" % pnum, true, false) as Node3D
		if pdoor:
			var pbody := pdoor.get_node_or_null("PodDoorBody") as StaticBody3D
			var cvis := pdoor.get_node_or_null("ClosedDoorVisual") as Node3D
			var ovis := pdoor.get_node_or_null("OpenDoorVisual") as Node3D
			var slbl := pdoor.get_node_or_null("PodStatusSign") as Label3D
			if pbody:
				pbody.collision_layer = 0 if pods_open else 1
			if cvis:
				cvis.visible = not pods_open
			if ovis:
				ovis.visible = pods_open
			if slbl:
				var pid_s: String = str(pod_proj_map[pnum])
				var pdef: Dictionary = TechOpsManager.OGR_PAVILION_PROJECTS.get(pid_s, {})
				if not pods_open:
					slbl.text = "%s · CHIUSO\nRichiede Pizzeria €20k + 3 Skill Uni" % str(pdef.get("pod_label", "POD 0%d" % pnum))
					slbl.modulate = Color(1.0, 0.68, 0.42)
				elif TechOpsManager.is_ogr_project_unlocked(pid_s):
					slbl.text = "★ %s · ATTIVO ✔" % str(pdef.get("pod_label", "POD 0%d" % pnum))
					slbl.modulate = Color(0.45, 1.0, 0.72)
				else:
					slbl.text = "%s · APERTO (€ %.0f)" % [str(pdef.get("pod_label", "POD 0%d" % pnum)), float(pdef.get("cost_eur", 50000.0))]
					slbl.modulate = Color(0.55, 0.94, 1.0)

	var map2_open: bool = TechOpsManager.is_map2_unlocked()
	var mgate := root.find_child("MountainTunnelGate", true, false) as Node3D
	if mgate:
		mgate.visible = not map2_open
		var mgb := mgate.get_node_or_null("MountainTunnelGateBody") as StaticBody3D
		if mgb:
			mgb.collision_layer = 0 if map2_open else 1
	var tportal := root.find_child("TunnelPortalToCity", true, false) as StaticBody3D
	if tportal:
		tportal.visible = map2_open
		tportal.collision_layer = 2 if map2_open else 0

	var cur_h_ped: int = CalendarSystem.current_hour if is_instance_valid(CalendarSystem) else 10
	var cur_d_ped: int = CalendarSystem.current_day if is_instance_valid(CalendarSystem) else 1
	update_pedestrians_by_time(cur_d_ped, cur_h_ped)
	_update_ogr_coworkers_by_hour(root)

var _last_ogr_hour_key: int = -1

func _update_ogr_coworkers_by_hour(root: Node) -> void:
	var ogr_cw := root.find_child("OGRCoworkers", true, false) as Node3D
	if ogr_cw == null:
		return
	var cur_h: int = CalendarSystem.current_hour if is_instance_valid(CalendarSystem) else 10
	var cur_d: int = CalendarSystem.current_day if is_instance_valid(CalendarSystem) else 1
	var key := cur_d * 24 + cur_h
	if key == _last_ogr_hour_key:
		return
	_last_ogr_hour_key = key

	var seats: Array[Node3D] = []
	for ch in ogr_cw.get_children():
		if ch is Node3D and str(ch.name).begins_with("CoworkerSeated"):
			seats.append(ch as Node3D)
	if seats.is_empty():
		return

	var target_pct: float = 0.0
	if cur_h >= 9 and cur_h < 12:
		target_pct = 0.85
	elif cur_h >= 12 and cur_h < 14:
		target_pct = 0.38
	elif cur_h >= 14 and cur_h < 19:
		target_pct = 0.90
	elif cur_h >= 19 and cur_h < 22:
		target_pct = 0.45
	else:
		target_pct = 0.12

	var rng := RandomNumberGenerator.new()
	rng.seed = cur_d * 1009 + cur_h * 37
	var active_count := 0
	for i in range(seats.size()):
		var is_in := (rng.randf() <= target_pct)
		if i == 0 and cur_h >= 8 and cur_h <= 20:
			is_in = true
		seats[i].visible = is_in
		if is_in:
			active_count += 1
	var pod1 := ogr_cw.get_node_or_null("CoworkerPod1") as Node3D
	if pod1:
		pod1.visible = (cur_h >= 8 and cur_h <= 21) and (rng.randf() <= target_pct + 0.1)


func _register_city_office_coworkers() -> void:
	_office_coworkers.clear()
	var root := get_tree().root if get_tree() else null
	if root == null:
		return
	var cw_root := root.find_child("CityOfficeCoworkers", true, false) as Node3D
	if cw_root == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 202611
	for ch in cw_root.get_children():
		var cn := ch as Node3D
		if cn == null:
			continue
		var anim := cn.find_child("AnimationPlayer", true, false) as AnimationPlayer
		var role := "stand"
		if cn.has_meta("office_role"):
			role = str(cn.get_meta("office_role"))
		elif anim and anim.has_animation("Sit_Typing"):
			role = "seated"
		var patrol_wps: Array = cn.get_meta("office_patrol_wps", []) if cn.has_meta("office_patrol_wps") else []
		if anim:
			if role == "seated" and anim.has_animation("Sit_Typing"):
				anim.play("Sit_Typing")
				anim.seek(rng.randf() * 0.8, true)
				anim.speed_scale = rng.randf_range(0.88, 1.15)
			elif role == "patrol" and anim.has_animation("Walk"):
				anim.play("Walk")
				anim.speed_scale = 1.0
			elif anim.has_animation("Talk"):
				anim.play("Talk")
				anim.seek(rng.randf() * 3.0, true)
		_office_coworkers.append({
			"node": cn,
			"anim": anim,
			"role": role,
			"base_rot_y": cn.rotation.y,
			"timer": rng.randf_range(2.0, 7.5),
			"phase": rng.randf() * TAU,
			"wps": patrol_wps,
			"wp_idx": 0,
			"pause_t": 0.0,
		})


func _update_office_coworkers(delta: float) -> void:
	if _office_coworkers.is_empty():
		return
	for i in range(_office_coworkers.size()):
		var cw: Dictionary = _office_coworkers[i]
		var cn := cw.get("node", null) as Node3D
		if not is_instance_valid(cn) or not cn.visible:
			continue
		var anim := cw.get("anim", null) as AnimationPlayer
		var role := str(cw.get("role", "stand"))
		var timer := float(cw.get("timer", 0.0)) - delta
		if role == "seated":
			if timer <= 0.0 and is_instance_valid(anim):
				var cur := anim.current_animation
				var nxt := "Sit_Chair_Idle" if cur == "Sit_Typing" else "Sit_Typing"
				if anim.has_animation(nxt):
					anim.set_meta("base_loop_anim", nxt)
					anim.play(nxt, 0.25)
					anim.speed_scale = 1.0 if nxt == "Sit_Chair_Idle" else 0.92 + fposmod(float(cw.get("phase", 0.0)), 0.22)
				timer = 4.5 if nxt == "Sit_Chair_Idle" else 9.0 + fposmod(float(cw.get("phase", 0.0)) * 2.0, 5.0)
			cw["timer"] = timer
		elif role == "patrol":
			var wps: Array = cw.get("wps", [])
			if wps.size() >= 2:
				var pause_t := float(cw.get("pause_t", 0.0))
				if pause_t > 0.0:
					pause_t -= delta
					cw["pause_t"] = pause_t
					if is_instance_valid(anim) and anim.current_animation != "Interact" and anim.current_animation != "Idle":
						if anim.has_animation("Interact"):
							anim.set_meta("base_loop_anim", "Idle")
							anim.play("Interact", 0.18)
						elif anim.has_animation("Idle"):
							anim.set_meta("base_loop_anim", "Idle")
							anim.play("Idle", 0.18)
				else:
					var wp_idx := int(cw.get("wp_idx", 0))
					var tgt: Vector3 = wps[wp_idx]
					var diff := tgt - cn.position
					diff.y = 0.0
					var dist := diff.length()
					var spd := 1.05
					if dist <= spd * delta + 0.06:
						cn.position = Vector3(tgt.x, cn.position.y, tgt.z)
						cw["wp_idx"] = (wp_idx + 1) % wps.size()
						cw["pause_t"] = 3.2 + fposmod(float(cw.get("phase", 0.0)), 2.5)
					else:
						var dir := diff / dist
						cn.rotation.y = lerp_angle(cn.rotation.y, atan2(dir.x, dir.z), minf(1.0, delta * 5.0))
						cn.position += dir * minf(dist, spd * delta)
						if is_instance_valid(anim) and anim.current_animation != "Walk" and anim.has_animation("Walk"):
							anim.set_meta("base_loop_anim", "Walk")
							anim.play("Walk", 0.20)
		else:
			# Standing coworker: alternate Talk / Idle / Interact and gentle conversation sway
			var base_r := float(cw.get("base_rot_y", 0.0))
			var ph := float(cw.get("phase", 0.0))
			cn.rotation.y = lerp_angle(cn.rotation.y, base_r + sin(_time_acc * 0.9 + ph) * 0.16, delta * 2.2)
			if timer <= 0.0 and is_instance_valid(anim):
				var cur := anim.current_animation
				var nxt := "Idle" if cur == "Talk" else "Talk"
				if anim.has_animation(nxt):
					anim.set_meta("base_loop_anim", nxt)
					anim.play(nxt, 0.25)
				timer = 4.0 + fposmod(ph, 3.0) if nxt == "Idle" else 6.5 + fposmod(ph * 1.7, 4.0)
			cw["timer"] = timer
		_office_coworkers[i] = cw


