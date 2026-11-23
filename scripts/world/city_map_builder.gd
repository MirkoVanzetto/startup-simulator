class_name CityMapBuilder
extends RefCounted
## CityMapBuilder - Costruttore modulare v2.3:
## 1. Sblocco dinamico dei 4 Padiglioni OGR (POD 02 Auto €50k, POD 03 Robot Magazzino €100k, POD 04 Aerospace €500k)
## 2. Varco dinamico Galleria del Moncenisio -> Mappa 2: Città Direzionale
## 3. Mappa 2 "Città Direzionale" (compatta, viabilità auto, grattacieli, Ascensore->Ufficio con vetrate sulla strada,
##    Garage sul retro collegato alla strada per Auto a Guida Autonoma, Mini Alloggio nuovo, Pizzeria, CM Trap e Scooter €15k).

const SHOP_SCRIPT = preload("res://scripts/world/shop_interactable.gd")
const REST_SCRIPT = preload("res://scripts/world/rest_interactable.gd")
const FRIDGE_SCRIPT = preload("res://scripts/world/fridge_interactable.gd")
const TECH_OPS_SCRIPT = preload("res://scripts/world/tech_ops_interactable.gd")


static func build_ogr_pavilions_and_tunnel_gate(street: Node3D) -> void:
	_build_ogr_dynamic_pavilions(street)
	_build_dynamic_mountain_tunnel_gate(street)


static func _build_ogr_dynamic_pavilions(street: Node3D) -> void:
	var ogr_pods_root := Node3D.new()
	ogr_pods_root.name = "OGRPavilionsDynamicRoot"
	street.add_child(ogr_pods_root)

	# Coordinate reali dei 3 Pod sbloccabili (centro OGR Hall = 110.25, 0.0, 2.75):
	# Pod 02: center=(104.05, 0.04, -5.85), door_z=-3.80, face_z=+1.0
	# Pod 03: center=(112.45, 0.04, -5.85), door_z=-3.80, face_z=+1.0
	# Pod 04: center=(116.65, 0.04, 11.35), door_z=+9.20, face_z=-1.0
	var pod_defs: Array[Dictionary] = [
		{
			"pod_num": 2,
			"proj_id": "ogr_proj_auto",
			"center": Vector3(104.05, 0.04, -5.85),
			"door_pos": Vector3(104.05, 0.04, -3.80),
			"term_pos": Vector3(104.05, 1.0, -6.20),
			"face_z": 1.0,
			"sign_rot": 0.0,
			"locked_sign": "POD 02 · CHIUSO (AUTO AUTONOMA)\nRichiede Pizzeria €20k + 3 Skill Uni",
			"open_sign": "POD 02 · AUTO GUIDA AUTONOMA (€ 50k)\nSblocca Galleria & Bus Mappa 2"
		},
		{
			"pod_num": 3,
			"proj_id": "ogr_proj_robot_warehouse",
			"center": Vector3(112.45, 0.04, -5.85),
			"door_pos": Vector3(112.45, 0.04, -3.80),
			"term_pos": Vector3(112.45, 1.0, -6.20),
			"face_z": 1.0,
			"sign_rot": 0.0,
			"locked_sign": "POD 03 · CHIUSO (ROBOT MAGAZZINO)\nRichiede Pizzeria €20k + 3 Skill Uni",
			"open_sign": "POD 03 · ROBOT DA MAGAZZINO (€ 100k)\nLogistica Robotizzata OGR"
		},
		{
			"pod_num": 4,
			"proj_id": "ogr_proj_aerospace",
			"center": Vector3(116.65, 0.04, 11.35),
			"door_pos": Vector3(116.65, 0.04, 9.20),
			"term_pos": Vector3(116.65, 1.0, 11.75),
			"face_z": -1.0,
			"sign_rot": PI,
			"locked_sign": "POD 04 · CHIUSO (AEROSPACE)\nRichiede Pizzeria €20k + 3 Skill Uni",
			"open_sign": "POD 04 · AEROSPACE R&D (€ 500k)\nConsorzio Aerospaziale Torino"
		}
	]

	for pd in pod_defs:
		var pnum: int = int(pd["pod_num"])
		var proj_id: String = str(pd["proj_id"])
		var dpos: Vector3 = pd["door_pos"]
		var fz: float = float(pd["face_z"])

		var door_holder := Node3D.new()
		door_holder.name = "OGRPodDoor_%d" % pnum
		door_holder.position = dpos
		ogr_pods_root.add_child(door_holder)

		var d_body := StaticBody3D.new()
		d_body.name = "PodDoorBody"
		d_body.collision_layer = 1
		var d_cs := CollisionShape3D.new()
		var d_box := BoxShape3D.new()
		d_box.size = Vector3(1.52, 2.50, 0.14)
		d_cs.shape = d_box
		d_cs.position = Vector3(0.0, 1.35, 0.0)
		d_body.add_child(d_cs)
		door_holder.add_child(d_body)

		var closed_vis := MeshInstance3D.new()
		closed_vis.name = "ClosedDoorVisual"
		var csm := StyleMesh.new()
		csm.box("glass_exterior", Vector3(0.0, 1.35, 0.0), Vector3(1.48, 2.48, 0.05))
		csm.box("iron", Vector3(0.0, 1.35, 0.0), Vector3(0.06, 2.48, 0.08))
		csm.box("brass", Vector3(0.14, 1.15, fz * 0.05), Vector3(0.06, 0.22, 0.06))
		closed_vis.mesh = csm.to_mesh(Callable(VillageMaterials, "mat"))
		door_holder.add_child(closed_vis)

		var open_vis := MeshInstance3D.new()
		open_vis.name = "OpenDoorVisual"
		var osm := StyleMesh.new()
		osm.box("glass_exterior", Vector3(-0.78, 1.38, -fz * 0.12), Vector3(0.95, 2.50, 0.04))
		open_vis.mesh = osm.to_mesh(Callable(VillageMaterials, "mat"))
		open_vis.visible = false
		door_holder.add_child(open_vis)

		var sign_lbl := Label3D.new()
		sign_lbl.name = "PodStatusSign"
		sign_lbl.text = str(pd["locked_sign"])
		sign_lbl.position = Vector3(0.0, 2.96, fz * 0.16)
		sign_lbl.rotation.y = float(pd["sign_rot"])
		sign_lbl.font_size = 15
		sign_lbl.pixel_size = 0.008
		sign_lbl.modulate = Color(1.0, 0.72, 0.42)
		sign_lbl.outline_size = 6
		sign_lbl.outline_modulate = Color(0.06, 0.08, 0.12, 1.0)
		door_holder.add_child(sign_lbl)

		# Terminale interattivo del progetto dentro il Pod
		var tpos: Vector3 = pd["term_pos"]
		var term_sb := _spawn_tech_ops_interactable(ogr_pods_root, "OGRProjectTerminal_%d" % pnum, tpos, {
			"station_type": "ogr_pavilion_project",
			"node_id": proj_id,
			"station_title": str(TechOpsManager.OGR_PAVILION_PROJECTS[proj_id]["title"])
		}, Vector3(1.8, 1.8, 1.5), true)

		var vis_root := Node3D.new()
		vis_root.name = "VisualRoot"
		var vsm := StyleMesh.new()
		# Pedana + prototipo 3D specifico del Padiglione
		vsm.cyl("iron_dark", Vector3(0.0, -0.88, 0.0), 0.75, 0.82, 0.14, 16)
		vsm.cyl("cyan_accent", Vector3(0.0, -0.74, 0.0), 0.72, 0.72, 0.03, 16)
		if proj_id == "ogr_proj_auto":
			# Mini-prototipo Auto a Guida Autonoma con torretta LiDAR ciano
			vsm.box("auto_car_silver", Vector3(0.0, -0.52, 0.0), Vector3(0.68, 0.22, 1.18))
			vsm.box("glass_cool", Vector3(0.0, -0.34, -0.05), Vector3(0.56, 0.18, 0.62))
			vsm.cyl("auto_lidar_cyan", Vector3(0.0, -0.22, -0.05), 0.10, 0.08, 0.08, 12)
		elif proj_id == "ogr_proj_robot_warehouse":
			# Robot AGV da Magazzino con braccio sollevatore
			vsm.box("safety_yellow", Vector3(0.0, -0.56, 0.0), Vector3(0.76, 0.28, 0.86))
			vsm.box("iron_dark", Vector3(0.0, -0.18, 0.24), Vector3(0.54, 0.68, 0.10))
			vsm.box("blade_steel", Vector3(-0.20, -0.36, 0.46), Vector3(0.08, 0.04, 0.36))
			vsm.box("blade_steel", Vector3(0.20, -0.36, 0.46), Vector3(0.08, 0.04, 0.36))
			vsm.box("auto_lidar_cyan", Vector3(0.0, 0.20, 0.24), Vector3(0.32, 0.10, 0.12))
		else:
			# Prototipo Aerospace (Satellite / Modulo Orbitale)
			vsm.cyl("blade_steel", Vector3(0.0, -0.55, 0.0), 0.26, 0.22, 0.78, 14)
			vsm.cyl("mole_gold", Vector3(0.0, 0.23, 0.0), 0.22, 0.02, 0.36, 14)
			vsm.box("campus_blue", Vector3(-0.62, -0.18, 0.0), Vector3(0.74, 0.28, 0.04))
			vsm.box("campus_blue", Vector3(0.62, -0.18, 0.0), Vector3(0.74, 0.28, 0.04))
		var vmi := MeshInstance3D.new()
		vmi.mesh = vsm.to_mesh(Callable(VillageMaterials, "mat"))
		vis_root.add_child(vmi)
		term_sb.add_child(vis_root)

		var ghost_root := Node3D.new()
		ghost_root.name = "GhostRoot"
		var gsm := StyleMesh.new()
		gsm.cyl("ghost_ready", Vector3(0.0, -0.35, 0.0), 0.65, 0.65, 0.85, 14)
		var gmi := MeshInstance3D.new()
		gmi.mesh = gsm.to_mesh(Callable(VillageMaterials, "mat"))
		ghost_root.add_child(gmi)
		term_sb.add_child(ghost_root)


static func _build_dynamic_mountain_tunnel_gate(street: Node3D) -> void:
	var tun_root := street.get_node_or_null("MountainTunnelRoot") as Node3D
	if tun_root == null:
		tun_root = street

	var mgate := Node3D.new()
	mgate.name = "MountainTunnelGate"
	mgate.position = Vector3(51.0, 0.0, -54.65)
	tun_root.add_child(mgate)

	var mg_body := StaticBody3D.new()
	mg_body.name = "MountainTunnelGateBody"
	mg_body.collision_layer = 1
	var mg_cs := CollisionShape3D.new()
	var mg_box := BoxShape3D.new()
	mg_box.size = Vector3(6.8, 4.9, 1.4)
	mg_cs.shape = mg_box
	mg_cs.position = Vector3(0.0, 2.45, -0.45)
	mg_body.add_child(mg_cs)
	mgate.add_child(mg_body)

	var gsm := StyleMesh.new()
	gsm.box("rock_mine", Vector3(0.0, 2.45, -0.75), Vector3(6.8, 4.9, 1.0))
	gsm.box("road_stripe", Vector3(0.0, 1.20, -0.20), Vector3(5.2, 0.32, 0.12))
	gsm.box("iron_dark", Vector3(0.0, 1.25, 0.0), Vector3(5.6, 0.18, 0.18))
	var gmi := MeshInstance3D.new()
	gmi.mesh = gsm.to_mesh(Callable(VillageMaterials, "mat"))
	mgate.add_child(gmi)
	_add_sign(mgate, "🚧 VARCO FUTURA ZONA 2\nSblocca Progetto Auto (€ 50k) nel POD 02 OGR", Vector3(0.0, 1.95, -0.03), 0.0, 18, Color(1.0, 0.78, 0.35))

	# Portale interattivo Galleria -> Mappa 2 Città (collision_layer = 2, non blocca raycast layer 1!)
	var portal_sb := _spawn_tech_ops_interactable(tun_root, "TunnelPortalToCity", Vector3(51.0, 1.35, -55.2), {
		"station_type": "map_portal",
		"node_id": "to_city",
		"station_title": "Galleria del Moncenisio → Mappa 2: Città Direzionale"
	}, Vector3(5.4, 2.8, 1.2), true)
	portal_sb.collision_layer = 0
	portal_sb.visible = false
	var p_vis := MeshInstance3D.new()
	p_vis.name = "PortalArchVisual"
	var psm := StyleMesh.new()
	psm.box("auto_lidar_cyan", Vector3(-2.85, 0.65, 0.0), Vector3(0.22, 3.6, 0.22))
	psm.box("auto_lidar_cyan", Vector3(2.85, 0.65, 0.0), Vector3(0.22, 3.6, 0.22))
	psm.box("auto_lidar_cyan", Vector3(0.0, 2.45, 0.0), Vector3(5.9, 0.24, 0.24))
	p_vis.mesh = psm.to_mesh(Callable(VillageMaterials, "mat"))
	portal_sb.add_child(p_vis)
	_add_sign(portal_sb, "🏙 VARCO APERTO → MAPPA 2: CITTÀ DIREZIONALE\n[E] o Avanza nella Galleria per Viaggiare in Città", Vector3(0.0, 1.35, 0.35), 0.0, 18, Color(0.35, 0.96, 1.0))


# ==============================================================================
# COSTRUZIONE MAPPA 2: CITTÀ DIREZIONALE (ORIGIN = Vector3(500, 0, 0))
# ==============================================================================

static func build_city_map2(street: Node3D) -> void:
	var city_root := Node3D.new()
	city_root.name = "CityMap2Root"
	city_root.position = TechOpsManager.CITY_ORIGIN
	street.add_child(city_root)

	var sm := StyleMesh.new()

	# 1. RETE STRADALE ASFALTATA (VIABILITÀ PER AUTO), INCROCI, STRISCE PEDONALI & MARCIAPIEDI
	_build_city_road_network(sm, city_root)

	# 2. PALAZZO UFFICIO (GRATTACIELO VETRATO), ATRIO ASCENSORE & UFFICIO PANORAMICO AL PIANO ALTO
	_build_city_office_skyscraper_and_interior(sm, city_root)

	# 3. GARAGE SUL RETRO DELL'UFFICIO (CON RAMPA DIRETTA SULLA STRADA & AUTO A GUIDA AUTONOMA)
	_build_city_garage_and_interior(sm, city_root)

	# 4. PIZZERIA METROPOLITANA CITTÀ (ESTERNO + INTERNO FORNO A LEGNA & TAVOLI)
	_build_city_pizzeria_and_interior(sm, city_root)

	# 5. CM TRAP — FINTO MC DONALD'S (ESTERNO ARCHI DORATI + INTERNO FAST FOOD)
	_build_city_cm_trap_and_interior(sm, city_root)

	# 6. MINI ALLOGGIO NUOVO (COMPLESSO RESIDENZIALE + INTERNO MONOLOCALE COMPLETO)
	_build_city_apartment_and_interior(sm, city_root)

	# 7. SKYLINE GRATTACIELI CIRCOSTANTI, PARCHEGGI, ALBERI & STAZIONE SCOOTER (€ 15.000)
	_build_city_skyscrapers_and_scooter_hub(sm, city_root)

	# Chunking a 16m per rispettare rigorosamente il limite <= 7 luci/chunk di gl_compatibility!
	VillageProps.spawn_chunked_mesh_and_collisions(city_root, "CityMap2Mesh", sm, "stone", 16.0)


static func _build_city_road_network(sm: StyleMesh, city_root: Node3D) -> void:
	# Prato urbano di base nei quadranti (lascia liberi i viali asfaltati per evitare z-fighting)
	for gq in [
		[Vector3(-25.0, -0.06, -24.0), Vector3(38.0, 0.08, 36.0)],
		[Vector3(25.0, -0.06, -24.0), Vector3(38.0, 0.08, 36.0)],
		[Vector3(-25.0, -0.06, 24.0), Vector3(38.0, 0.08, 36.0)],
		[Vector3(25.0, -0.06, 24.0), Vector3(38.0, 0.08, 36.0)]
	]:
		sm.box("grass", gq[0], gq[1], {"col": true, "surface": "grass"})

	# Corso Metropolitano (Nord-Sud, X = -4.2 .. +4.2, Z = -46 .. +42)
	sm.box("road_asphalt", Vector3(0.0, -0.03, -2.0), Vector3(8.4, 0.10, 88.0), {"col": true, "surface": "asphalt"})
	# Viale dei Grattacieli (Est-Ovest, X = -42 .. +42, Z = -4.2 .. +4.2)
	sm.box("road_asphalt", Vector3(0.0, -0.028, 0.0), Vector3(84.0, 0.10, 8.4), {"col": true, "surface": "asphalt"})
	# Anelli stradali perimetrali per circuito automobilistico continuo
	sm.box("road_asphalt", Vector3(0.0, -0.028, -38.0), Vector3(84.0, 0.10, 6.4), {"col": true, "surface": "asphalt"})
	sm.box("road_asphalt", Vector3(0.0, -0.028, 36.0), Vector3(84.0, 0.10, 6.4), {"col": true, "surface": "asphalt"})
	sm.box("road_asphalt", Vector3(-39.0, -0.028, -1.0), Vector3(6.4, 0.10, 80.0), {"col": true, "surface": "asphalt"})
	sm.box("road_asphalt", Vector3(39.0, -0.028, -1.0), Vector3(6.4, 0.10, 80.0), {"col": true, "surface": "asphalt"})

	# Rampa d'uscita asfaltata dal Garage Auto a Guida Autonoma (X = -10.8 .. -4.2, Z = -26.5)
	sm.box("road_asphalt", Vector3(-7.5, -0.025, -26.5), Vector3(6.8, 0.10, 6.2), {"col": true, "surface": "asphalt"})
	# Strisce guida luminose ciano dell'Auto a Guida Autonoma dal Garage verso Corso Metropolitano (come in Foto 3!)
	sm.box("auto_lidar_cyan", Vector3(-6.2, 0.03, -25.4), Vector3(5.2, 0.015, 0.16))
	sm.box("auto_lidar_cyan", Vector3(-6.2, 0.03, -27.6), Vector3(5.2, 0.015, 0.16))
	for az in range(-24, 14, 5):
		sm.box("auto_lidar_cyan", Vector3(-2.1, 0.03, float(az)), Vector3(0.18, 0.015, 2.4))

	# Mezzeria gialla tratteggiata sui viali principali
	for z_dash in range(-32, 34, 4):
		if absf(float(z_dash)) > 5.0:
			sm.box("road_stripe", Vector3(0.0, 0.026, float(z_dash)), Vector3(0.16, 0.01, 2.1))
	for x_dash in range(-32, 34, 4):
		if absf(float(x_dash)) > 5.0:
			sm.box("road_stripe", Vector3(float(x_dash), 0.026, 0.0), Vector3(2.1, 0.01, 0.16))

	# Strisce pedonali zebrate bianche all'incrocio centrale e agli incroci dei blocchi
	for cw_z in [-5.4, 5.4]:
		for s_i in range(-3, 4):
			sm.box("paper_white", Vector3(float(s_i) * 1.05, 0.028, float(cw_z)), Vector3(0.55, 0.012, 1.8))
	for cw_x in [-5.4, 5.4]:
		for s_i in range(-3, 4):
			sm.box("paper_white", Vector3(float(cw_x), 0.028, float(s_i) * 1.05), Vector3(1.8, 0.012, 0.55))

	# Marciapiedi lastricati continui lungo i 4 quadranti (senza bloccare la rampa del Garage a Z=-26.5)
	sm.box("slabs", Vector3(-6.4, 0.0, -14.2), Vector3(4.4, 0.08, 17.6), {"col": true, "surface": "stone"})
	sm.box("slabs", Vector3(-6.4, 0.0, -32.2), Vector3(4.4, 0.08, 5.2), {"col": true, "surface": "stone"})
	sm.box("slabs", Vector3(6.4, 0.0, -19.5), Vector3(4.4, 0.08, 29.0), {"col": true, "surface": "stone"})
	sm.box("slabs", Vector3(-6.4, 0.0, 19.5), Vector3(4.4, 0.08, 29.0), {"col": true, "surface": "stone"})
	sm.box("slabs", Vector3(6.4, 0.0, 19.5), Vector3(4.4, 0.08, 29.0), {"col": true, "surface": "stone"})
	sm.box("slabs", Vector3(-19.5, 0.0, -6.4), Vector3(29.0, 0.08, 4.4), {"col": true, "surface": "stone"})
	sm.box("slabs", Vector3(19.5, 0.0, -6.4), Vector3(29.0, 0.08, 4.4), {"col": true, "surface": "stone"})
	sm.box("slabs", Vector3(-19.5, 0.0, 6.4), Vector3(29.0, 0.08, 4.4), {"col": true, "surface": "stone"})
	sm.box("slabs", Vector3(19.5, 0.0, 6.4), Vector3(29.0, 0.08, 4.4), {"col": true, "surface": "stone"})

	# 4 Semafori urbani all'incrocio centrale (visibili anche dalle vetrate dell'Ufficio!)
	for tl_pos in [
		Vector3(-4.8, 0.0, -4.8),
		Vector3(4.8, 0.0, -4.8),
		Vector3(-4.8, 0.0, 4.8),
		Vector3(4.8, 0.0, 4.8)
	]:
		sm.cyl("iron_dark", tl_pos, 0.07, 0.06, 3.4, 8)
		sm.box("gaming_black", tl_pos + Vector3(0.0, 3.15, 0.0), Vector3(0.24, 0.68, 0.24))
		sm.box("cheat_red", tl_pos + Vector3(0.0, 3.36, 0.13), Vector3(0.12, 0.12, 0.04))
		sm.box("cm_trap_yellow", tl_pos + Vector3(0.0, 3.15, 0.13), Vector3(0.12, 0.12, 0.04))
		sm.box("auto_lidar_cyan", tl_pos + Vector3(0.0, 2.94, 0.13), Vector3(0.12, 0.12, 0.04))

	# Portale Nord Galleria di rientro verso Torino Borgo (Mappa 1)
	sm.box("concrete_light", Vector3(-3.9, 2.5, -44.2), Vector3(1.4, 5.0, 2.2), {"col": true, "surface": "stone"})
	sm.box("concrete_light", Vector3(3.9, 2.5, -44.2), Vector3(1.4, 5.0, 2.2), {"col": true, "surface": "stone"})
	sm.box("concrete_light", Vector3(0.0, 4.7, -44.2), Vector3(9.2, 1.2, 2.4))
	sm.box("rock_mine", Vector3(0.0, 2.4, -45.6), Vector3(7.2, 4.8, 0.8), {"col": true, "surface": "stone"})
	_add_sign(city_root, "🏔 GALLERIA DEL MONCENISIO → TORINO BORGO (MAPPA 1)\n[E] o Entra per Tornare a Torino", Vector3(0.0, 3.9, -43.0), 0.0, 18, Color(1.0, 0.92, 0.58))

	_spawn_tech_ops_interactable(city_root, "TunnelPortalToVillage", Vector3(0.0, 1.3, -43.2), {
		"station_type": "map_portal",
		"node_id": "to_village",
		"station_title": "Galleria → Rientro a Torino Borgo (Mappa 1)"
	}, Vector3(5.2, 2.6, 1.4), true)

	# Fermata Autobus GTT Mappa 2 Città Direzionale
	var bus_pos := Vector3(-5.6, 0.0, 8.5)
	sm.box("iron_dark", bus_pos + Vector3(-0.8, 1.25, -1.1), Vector3(0.10, 2.5, 0.10))
	sm.box("iron_dark", bus_pos + Vector3(-0.8, 1.25, 1.1), Vector3(0.10, 2.5, 0.10))
	sm.box("campus_blue", bus_pos + Vector3(-0.4, 2.52, 0.0), Vector3(1.1, 0.12, 2.5))
	sm.box("glass_office_clear", bus_pos + Vector3(-0.82, 1.3, 0.0), Vector3(0.05, 2.2, 2.1))
	_add_sign(city_root, "🚌 FERMATA GTT · CITTÀ DIREZIONALE", bus_pos + Vector3(0.15, 2.72, 0.0), PI * 0.5, 16, Color(0.55, 0.94, 1.0))
	_spawn_tech_ops_interactable(city_root, "BusStop_Citta", bus_pos + Vector3(0.0, 1.0, 0.0), {
		"station_type": "bus_stop",
		"bus_stop_id": "bus_citta",
		"station_title": "Fermata GTT · Città Direzionale (Mappa 2)"
	}, Vector3(1.6, 2.2, 2.2), false)


static func _build_city_office_skyscraper_and_interior(sm: StyleMesh, city_root: Node3D) -> void:
	# Posizione Palazzo Ufficio: quadrante Nord-Ovest vicino all'incrocio (center X=-16.0, Z=-14.0, w=12.4, d=10.8)
	var oc := Vector3(-16.0, 0.0, -14.0)
	var w := 12.4
	var d := 10.8
	var wt := 0.28

	# Piazzale lastricato d'ingresso
	sm.box("slabs", oc + Vector3(2.2, -0.02, 0.0), Vector3(w + 6.0, 0.08, d + 3.0), {"col": true, "surface": "stone"})

	# --- PIANO TERRA (Y = 0.0 .. 4.0): ATRIO RECEPTION & ASCENSORE ---
	sm.box("marble_light", oc + Vector3(0.0, 0.02, 0.0), Vector3(w, 0.10, d), {"col": true, "surface": "tile"})
	# Pareti perimetrali piano terra (Ovest, Nord, Sud chiuse; Est aperta al centro per porta d'ingresso!)
	sm.box("skyscraper_steel", oc + Vector3(-w * 0.5 + wt * 0.5, 2.0, 0.0), Vector3(wt, 4.0, d), {"col": true})
	sm.box("skyscraper_steel", oc + Vector3(0.0, 2.0, -d * 0.5 + wt * 0.5), Vector3(w, 4.0, wt), {"col": true})
	sm.box("skyscraper_steel", oc + Vector3(0.0, 2.0, d * 0.5 - wt * 0.5), Vector3(w, 4.0, wt), {"col": true})
	# Facciata Est piano terra con porta aperta (varco Z = -15.6 .. -12.4)
	sm.box("skyscraper_glass", oc + Vector3(w * 0.5 - wt * 0.5, 2.0, -3.5), Vector3(wt, 4.0, 3.8), {"col": true})
	sm.box("skyscraper_glass", oc + Vector3(w * 0.5 - wt * 0.5, 2.0, 3.5), Vector3(wt, 4.0, 3.8), {"col": true})
	sm.box("campus_blue", oc + Vector3(w * 0.5 + 0.10, 3.65, 0.0), Vector3(0.32, 0.55, 3.8))
	_add_sign(city_root, "🏢 PALAZZO UFFICIO · TORINOTECH HQ\nEntra nell'Atrio → Prendi l'Ascensore [E]", oc + Vector3(w * 0.5 + 0.30, 3.65, 0.0), PI * 0.5, 18, Color(0.75, 0.96, 1.0))

	# Bancone reception e Vano Ascensore al piano terra
	sm.box("wood_oak", oc + Vector3(-1.2, 0.55, -2.6), Vector3(2.8, 1.1, 0.8), {"col": true})
	sm.box("marble_light", oc + Vector3(-1.2, 1.12, -2.6), Vector3(2.9, 0.08, 0.9))
	# Cabina / Porte Ascensore Piano Terra (sul lato Ovest dell'atrio: oc + Vector3(-4.6, 0, 0))
	sm.box("iron_dark", oc + Vector3(-5.1, 1.6, 0.0), Vector3(0.9, 3.2, 2.4), {"col": true})
	sm.box("blade_steel", oc + Vector3(-4.62, 1.45, -0.48), Vector3(0.08, 2.6, 0.90))
	sm.box("blade_steel", oc + Vector3(-4.62, 1.45, 0.48), Vector3(0.08, 2.6, 0.90))
	sm.box("auto_lidar_cyan", oc + Vector3(-4.58, 2.88, 0.0), Vector3(0.06, 0.16, 0.85))
	_add_sign(city_root, "🛗 ASCENSORE UFFICIO\n[E] Salita Piano Panoramico", oc + Vector3(-4.50, 2.35, 0.0), PI * 0.5, 16, Color(0.55, 0.98, 1.0))

	_spawn_tech_ops_interactable(city_root, "CityOfficeElevator_Down", oc + Vector3(-3.8, 1.1, 0.0), {
		"station_type": "city_elevator",
		"node_id": "up",
		"station_title": "Ascensore → Ufficio Panoramico"
	}, Vector3(1.6, 2.4, 2.2), true)

	# Fascia intermedia del grattacielo (Y = 4.0 .. 8.15)
	sm.box("skyscraper_glass", oc + Vector3(0.0, 6.05, 0.0), Vector3(w, 4.1, d), {"col": true})
	for m_i in range(-2, 3):
		sm.box("skyscraper_steel", oc + Vector3(float(m_i) * 2.4, 6.05, d * 0.5 + 0.05), Vector3(0.18, 4.1, 0.12))
		sm.box("skyscraper_steel", oc + Vector3(w * 0.5 + 0.05, 6.05, float(m_i) * 2.1), Vector3(0.12, 4.1, 0.18))

	# --- PIANO PANORAMICO DELL'UFFICIO (Y = 8.15 .. 12.05) — FEDELE ALLA FOTO 1 (6wcaut6wcaut6wca.jpg)! ---
	var oy := 8.15
	var oh := 3.90
	# Pavimento azzurro-grigio moquette ufficio & soffitto bianco con plafoniere LED
	sm.box("office_carpet", oc + Vector3(0.0, oy, 0.0), Vector3(w, 0.16, d), {"col": true, "surface": "tile"})
	sm.box("office_wall", oc + Vector3(0.0, oy + oh, 0.0), Vector3(w, 0.18, d), {"col": true})
	for lx in [-3.4, 0.0, 3.4]:
		for lz in [-2.6, 2.2]:
			sm.box("led_white", oc + Vector3(float(lx), oy + oh - 0.11, float(lz)), Vector3(1.55, 0.04, 0.62))

	# Parete Ovest (retro ufficio con Ascensore) e Parete Nord (parete poster, libreria, dispenser acqua e macchinetta caffè)
	sm.box("office_wall", oc + Vector3(-w * 0.5 + wt * 0.5, oy + oh * 0.5, 0.0), Vector3(wt, oh, d), {"col": true})
	sm.box("office_wall", oc + Vector3(0.0, oy + oh * 0.5, -d * 0.5 + wt * 0.5), Vector3(w, oh, wt), {"col": true})
	# Banda decorativa rosso/blu lungo la parete Nord come nella Foto 1
	sm.box("cm_trap_red", oc + Vector3(0.0, oy + 1.35, -d * 0.5 + wt + 0.02), Vector3(w - 0.6, 0.10, 0.03))
	sm.box("campus_blue", oc + Vector3(0.0, oy + 1.24, -d * 0.5 + wt + 0.02), Vector3(w - 0.6, 0.08, 0.03))

	# GRANDI VETRATE TRASPARENTI SULLA STRADA (Parete Est verso Corso Metropolitano e Parete Sud verso l'incrocio!)
	# Usiamo glass_office_clear (StandardMaterial3D alpha trasparente) + montanti in acciaio così da dentro vedi la strada, le strisce pedonali, i grattacieli e le auto!
	sm.box("glass_office_clear", oc + Vector3(w * 0.5 - 0.08, oy + oh * 0.5, 0.0), Vector3(0.08, oh - 0.2, d - 0.4), {"col": true})
	sm.box("glass_office_clear", oc + Vector3(0.0, oy + oh * 0.5, d * 0.5 - 0.08), Vector3(w - 0.4, oh - 0.2, 0.08), {"col": true})
	# Montanti verticali delle vetrate (mullions)
	for mz in [-4.8, -2.4, 0.0, 2.4, 4.8]:
		sm.box("skyscraper_steel", oc + Vector3(w * 0.5 - 0.08, oy + oh * 0.5, float(mz)), Vector3(0.14, oh, 0.14))
	for mx in [-5.4, -2.7, 0.0, 2.7, 5.4]:
		sm.box("skyscraper_steel", oc + Vector3(float(mx), oy + oh * 0.5, d * 0.5 - 0.08), Vector3(0.14, oh, 0.14))

	# Porte Ascensore al Piano Ufficio (Parete Ovest: oc + Vector3(-5.8, oy, 0))
	sm.box("iron_dark", oc + Vector3(-w * 0.5 + 0.35, oy + 1.5, 0.0), Vector3(0.32, 3.0, 2.1))
	sm.box("blade_steel", oc + Vector3(-w * 0.5 + 0.52, oy + 1.38, -0.44), Vector3(0.06, 2.5, 0.82))
	sm.box("blade_steel", oc + Vector3(-w * 0.5 + 0.52, oy + 1.38, 0.44), Vector3(0.06, 2.5, 0.82))
	_add_sign(city_root, "🛗 ASCENSORE\n[E] Scendi in Strada / Garage", oc + Vector3(-w * 0.5 + 0.62, oy + 2.45, 0.0), PI * 0.5, 15, Color(0.55, 0.98, 1.0))

	_spawn_tech_ops_interactable(city_root, "CityOfficeElevator_Up", oc + Vector3(-w * 0.5 + 1.05, oy + 1.1, 0.0), {
		"station_type": "city_elevator",
		"node_id": "down",
		"station_title": "Ascensore → Piano Strada & Garage"
	}, Vector3(1.5, 2.4, 2.0), false)

	# 4 Isole Scrivanie Ufficio con Monitor, Sedie Blu, Raccoglitori & Colleghi (come nella Foto 1!)
	var desk_coords: Array[Vector3] = [
		oc + Vector3(2.8, oy + 0.08, 1.8),
		oc + Vector3(2.8, oy + 0.08, -1.6),
		oc + Vector3(-1.4, oy + 0.08, 1.8),
		oc + Vector3(-1.4, oy + 0.08, -1.6)
	]
	for di in range(desk_coords.size()):
		var dp: Vector3 = desk_coords[di]
		sm.box("desk_top", dp + Vector3(0.0, 0.74, 0.0), Vector3(2.2, 0.06, 1.25), {"col": true})
		sm.box("wood_oak", dp + Vector3(-0.88, 0.37, 0.0), Vector3(0.36, 0.72, 1.15))
		sm.box("wood_oak", dp + Vector3(0.88, 0.37, 0.0), Vector3(0.36, 0.72, 1.15))
		# Monitor PC + tastiera + raccoglitori colorati
		sm.box("gaming_black", dp + Vector3(-0.35, 1.02, -0.15), Vector3(0.58, 0.36, 0.04))
		sm.box("screen_cyan", dp + Vector3(-0.35, 1.02, -0.12), Vector3(0.52, 0.30, 0.02))
		sm.box("gaming_black", dp + Vector3(0.42, 1.02, 0.15), Vector3(0.58, 0.36, 0.04))
		sm.box("screen_cyan", dp + Vector3(0.42, 1.02, 0.12), Vector3(0.52, 0.30, 0.02))
		sm.box("cm_trap_red", dp + Vector3(-0.85, 0.92, -0.35), Vector3(0.10, 0.28, 0.22))
		sm.box("campus_blue", dp + Vector3(-0.73, 0.92, -0.35), Vector3(0.10, 0.28, 0.22))
		sm.box("wheat_green", dp + Vector3(-0.61, 0.92, -0.35), Vector3(0.10, 0.28, 0.22))
		# Sedie girevoli blu ufficio
		for sz_c in [-0.82, 0.82]:
			sm.cyl("iron_dark", dp + Vector3(0.0, 0.0, float(sz_c)), 0.24, 0.05, 0.42, 8)
			sm.box("campus_blue", dp + Vector3(0.0, 0.44, float(sz_c)), Vector3(0.46, 0.07, 0.46))
			sm.box("campus_blue", dp + Vector3(0.0, 0.78, float(sz_c) + signf(float(sz_c)) * 0.20), Vector3(0.44, 0.56, 0.07))

	# Arredi parete Nord Ufficio: Poster motivazionali, Libreria in legno, Pianta in vaso, Dispenser Acqua, Angolo Caffè
	var nw_z: float = -d * 0.5 + 0.42
	# 2 Poster incorniciati
	sm.box("screen_cyan", oc + Vector3(-1.2, oy + 2.15, nw_z), Vector3(0.75, 1.02, 0.04))
	sm.box("poster_orange", oc + Vector3(0.1, oy + 2.15, nw_z), Vector3(0.75, 1.02, 0.04))
	# Libreria con libri colorati e pianta
	sm.box("wood_oak", oc + Vector3(1.85, oy + 1.15, nw_z + 0.18), Vector3(1.45, 2.15, 0.46), {"col": true})
	for sh_y in [0.65, 1.15, 1.65]:
		sm.box("cm_trap_red", oc + Vector3(1.55, oy + float(sh_y) + 0.14, nw_z + 0.22), Vector3(0.28, 0.24, 0.28))
		sm.box("campus_blue", oc + Vector3(1.90, oy + float(sh_y) + 0.14, nw_z + 0.22), Vector3(0.28, 0.24, 0.28))
		sm.box("cm_trap_yellow", oc + Vector3(2.20, oy + float(sh_y) + 0.14, nw_z + 0.22), Vector3(0.22, 0.24, 0.28))
	# Dispenser acqua con boccioni azzurri
	sm.box("paper_white", oc + Vector3(3.35, oy + 0.62, nw_z + 0.22), Vector3(0.46, 1.10, 0.46), {"col": true})
	sm.cyl("screen_cyan", oc + Vector3(3.35, oy + 1.18, nw_z + 0.22), 0.18, 0.18, 0.44, 10)
	# Pianta vicino alla vetrata panoramica (come in primo piano nella Foto 1!)
	sm.cyl("terracotta", oc + Vector3(4.8, oy + 0.08, 3.8), 0.28, 0.36, 0.58, 10)
	sm.foliage_cluster("leaves_canopy", oc + Vector3(4.8, oy + 0.95, 3.8), 0.48, 77, 6)

	# Terminale Laptop CEO sulla scrivania panoramica
	_spawn_tech_ops_interactable(city_root, "CityOfficeDeskTerminal", oc + Vector3(2.8, oy + 1.0, 1.8), {
		"station_type": "city_office_terminal",
		"station_title": "Postazione Direzionale Ufficio Panoramico"
	}, Vector3(1.8, 1.5, 1.4), true)

	# Colleghi 3D nell'Ufficio Panoramico
	var office_npcs := Node3D.new()
	office_npcs.name = "CityOfficeCoworkers"
	city_root.add_child(office_npcs)
	var cw_defs: Array[Dictionary] = [
		{"pos": oc + Vector3(2.8, oy + 0.08, 1.02), "rot": 0.0, "opts": {"seated": true, "typing": true, "shirt": "suit_navy", "pants": "pants_navy"}},
		{"pos": oc + Vector3(2.8, oy + 0.08, -2.38), "rot": 0.0, "opts": {"seated": true, "typing": true, "female": true, "shirt": "shirt_silk_ivory", "pants": "pants_charcoal"}},
		{"pos": oc + Vector3(-1.4, oy + 0.08, 1.02), "rot": 0.0, "opts": {"seated": true, "typing": true, "shirt": "suit_charcoal", "pants": "pants_charcoal"}},
		{"pos": oc + Vector3(0.7, oy + 0.08, 0.2), "rot": 0.45, "opts": {"female": true, "shirt": "suit_burgundy", "pants": "pants_navy"}},
		{"pos": oc + Vector3(1.5, oy + 0.08, 0.5), "rot": -1.8, "opts": {"shirt": "blazer_camel", "pants": "pants_charcoal", "tie": "tie_navy"}}
	]
	for ci in range(cw_defs.size()):
		var cd: Dictionary = cw_defs[ci]
		var cn := Node3D.new()
		cn.name = "OfficeCoworker_%d" % ci
		cn.position = cd["pos"]
		cn.rotation.y = float(cd["rot"])
		office_npcs.add_child(cn)
		VillageProps.add_npc_model(cn, cd["opts"])

	# Torre superiore del grattacielo Ufficio (Y = 12.1 .. 27.5) + Antenna tetto
	sm.box("skyscraper_glass", oc + Vector3(0.0, 19.8, 0.0), Vector3(w, 15.4, d), {"col": true})
	for fl_y in [14.5, 17.5, 20.5, 23.5, 26.5]:
		sm.box("skyscraper_steel", oc + Vector3(0.0, float(fl_y), 0.0), Vector3(w + 0.16, 0.22, d + 0.16))
	sm.box("skyscraper_steel", oc + Vector3(0.0, 27.8, 0.0), Vector3(w - 1.2, 0.6, d - 1.2))
	sm.cyl("blade_steel", oc + Vector3(0.0, 28.1, 0.0), 0.14, 0.04, 4.5, 8)

	# 1 luce calda interna per l'Ufficio Panoramico
	_add_omni(city_root, oc + Vector3(0.5, oy + 3.2, 0.0), Color(0.94, 0.97, 1.0), 1.35, 11.5)


static func _build_city_garage_and_interior(sm: StyleMesh, city_root: Node3D) -> void:
	# Garage sul retro/fianco del Palazzo Ufficio (center X=-16.0, Z=-26.5, w=11.0, d=8.6, h=4.2)
	# Collegato direttamente a Corso Metropolitano tramite la rampa Est (X=-10.5 .. -4.2, Z=-26.5)!
	var gc := Vector3(-16.0, 0.0, -26.5)
	var w := 11.0
	var d := 8.6
	var h := 4.2
	var wt := 0.28

	# Pavimento cemento liscio Garage + soffitto con LED
	sm.box("garage_floor", gc + Vector3(0.0, 0.02, 0.0), Vector3(w, 0.10, d), {"col": true, "surface": "stone"})
	sm.box("skyscraper_steel", gc + Vector3(0.0, h, 0.0), Vector3(w + 0.3, 0.24, d + 0.3), {"col": true})
	sm.box("led_white", gc + Vector3(-2.0, h - 0.14, -1.8), Vector3(2.2, 0.05, 0.28))
	sm.box("led_white", gc + Vector3(-2.0, h - 0.14, 1.8), Vector3(2.2, 0.05, 0.28))

	# Pareti Ovest (fondo), Nord e Sud con banda rossa/grigia industriale (come nella Foto 2 GARAGE!)
	sm.box("concrete_light", gc + Vector3(-w * 0.5 + wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d), {"col": true})
	sm.box("concrete_light", gc + Vector3(0.0, h * 0.5, -d * 0.5 + wt * 0.5), Vector3(w, h, wt), {"col": true})
	sm.box("concrete_light", gc + Vector3(0.0, h * 0.5, d * 0.5 - wt * 0.5), Vector3(w, h, wt), {"col": true})
	sm.box("cm_trap_red", gc + Vector3(0.0, 1.35, -d * 0.5 + wt + 0.02), Vector3(w - 0.5, 0.12, 0.03))
	sm.box("cm_trap_red", gc + Vector3(0.0, 1.35, d * 0.5 - wt - 0.02), Vector3(w - 0.5, 0.12, 0.03))

	# Facciata Est aperta verso la strada con portone sezionale avvolto in alto (varco largo 5.8m!)
	sm.box("skyscraper_steel", gc + Vector3(w * 0.5 - wt * 0.5, h * 0.5, -3.55), Vector3(wt, h, 1.5), {"col": true})
	sm.box("skyscraper_steel", gc + Vector3(w * 0.5 - wt * 0.5, h * 0.5, 3.55), Vector3(wt, h, 1.5), {"col": true})
	sm.box("corrugated_metal", gc + Vector3(w * 0.5 - wt * 0.5, 3.45, 0.0), Vector3(0.32, 1.15, 5.8))
	_add_sign(city_root, "GARAGE · AUTO A GUIDA AUTONOMA", gc + Vector3(w * 0.5 + 0.22, 3.65, 0.0), PI * 0.5, 20, Color(0.55, 0.96, 1.0))

	# Banchi da lavoro, pneumatici, scaffali e pannello attrezzi (come in Foto 2 GARAGE)
	sm.box("campus_blue", gc + Vector3(-1.5, 0.45, -3.4), Vector3(2.4, 0.86, 0.75), {"col": true})
	sm.box("wood_oak", gc + Vector3(-1.5, 0.90, -3.4), Vector3(2.5, 0.06, 0.82))
	sm.box("wood_oak", gc + Vector3(-1.5, 1.85, -3.95), Vector3(2.2, 1.05, 0.08))
	sm.box("cm_trap_red", gc + Vector3(-1.5, 0.45, 3.4), Vector3(2.2, 0.86, 0.75), {"col": true})
	sm.box("wood_oak", gc + Vector3(-1.5, 0.90, 3.4), Vector3(2.3, 0.06, 0.82))
	for ty_i in range(4):
		sm.cyl("tire", gc + Vector3(2.2, 0.04 + float(ty_i) * 0.24, 3.4), 0.34, 0.34, 0.22, 12)
	sm.box("iron_dark", gc + Vector3(-4.4, 1.1, -2.6), Vector3(0.8, 2.1, 1.8), {"col": true})

	# Prototipo Auto a Guida Autonoma nella baia + Terminale interattivo
	var bay_car := Node3D.new()
	bay_car.name = "GarageAutonomousPrototype"
	bay_car.position = gc + Vector3(-1.2, 0.04, 0.0)
	bay_car.rotation.y = PI * 0.5
	city_root.add_child(bay_car)
	build_autonomous_car_visual(bay_car)

	_spawn_tech_ops_interactable(city_root, "CityGarageTerminal", gc + Vector3(-1.2, 1.0, 0.0), {
		"station_type": "city_garage_terminal",
		"station_title": "Baia Garage · Auto a Guida Autonoma"
	}, Vector3(2.4, 1.8, 3.2), true)

	_add_omni(city_root, gc + Vector3(0.0, 3.4, 0.0), Color(0.88, 0.95, 1.0), 1.35, 10.5)


static func build_autonomous_car_visual(parent: Node3D) -> Node3D:
	var csm := StyleMesh.new()
	VillageProps.add_car_body(csm, Vector3.ZERO, 0.0, "auto_car_silver")
	# Sensori LiDAR sul tetto + striscia LED ciano anteriore/laterale (stile Foto 2 & Foto 3!)
	csm.cyl("iron_dark", Vector3(0.0, 1.36, -0.10), 0.18, 0.14, 0.10, 12)
	csm.cyl("auto_lidar_cyan", Vector3(0.0, 1.46, -0.10), 0.14, 0.14, 0.08, 12)
	csm.box("auto_lidar_cyan", Vector3(0.0, 0.42, 1.72), Vector3(1.24, 0.06, 0.06))
	csm.box("auto_lidar_cyan", Vector3(-0.82, 0.24, 0.0), Vector3(0.04, 0.05, 2.4))
	csm.box("auto_lidar_cyan", Vector3(0.82, 0.24, 0.0), Vector3(0.04, 0.05, 2.4))
	var body_mi := MeshInstance3D.new()
	body_mi.name = "Body"
	body_mi.mesh = csm.to_mesh(Callable(VillageMaterials, "mat"))
	parent.add_child(body_mi)

	var wheel_mesh := VillageProps.add_car_wheel_mesh("tire", "steel", 0.30, 0.22)
	var wheel_offsets: Array[Vector3] = [
		Vector3(-0.76, 0.30, -1.06),
		Vector3(0.76, 0.30, -1.06),
		Vector3(-0.76, 0.30, 1.06),
		Vector3(0.76, 0.30, 1.06)
	]
	for wi in range(wheel_offsets.size()):
		var wmi := MeshInstance3D.new()
		wmi.name = "Wheel_%d" % wi
		wmi.mesh = wheel_mesh
		wmi.position = wheel_offsets[wi]
		parent.add_child(wmi)
	return parent


static func _build_city_pizzeria_and_interior(sm: StyleMesh, city_root: Node3D) -> void:
	# Pizzeria Metropolitana Città: Lato Est di Corso Metropolitano (center X=14.5, Z=-13.0, w=10.2, d=9.0, h=4.2)
	# Fedele a Foto 2 (PIZZERIA con forno a cupola in mattoni, bancone a L con lampade a sospensione, tavoli in legno) & Foto 3!
	var pc := Vector3(14.5, 0.0, -13.0)
	var w := 10.2
	var d := 9.0
	var h := 4.2
	var wt := 0.26

	sm.box("slabs", pc + Vector3(-1.4, -0.02, 0.0), Vector3(w + 4.4, 0.08, d + 3.2), {"col": true, "surface": "stone"})
	sm.box("tile_cafe", pc + Vector3(0.0, 0.02, 0.0), Vector3(w, 0.10, d), {"col": true, "surface": "tile"})
	sm.box("plaster_cream", pc + Vector3(0.0, h, 0.0), Vector3(w + 0.4, 0.24, d + 0.4), {"col": true})
	# Emblema Pizza sul tetto (come in Foto 3!)
	sm.cyl("wheat_gold", pc + Vector3(0.0, h + 0.14, 0.0), 1.65, 1.65, 0.12, 16)
	sm.cyl("cm_trap_red", pc + Vector3(0.0, h + 0.22, 0.0), 1.42, 1.42, 0.06, 16)

	# Pareti Est (fondo con forno), Nord e Sud + boiserie in legno
	sm.box("plaster_ochre", pc + Vector3(w * 0.5 - wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d), {"col": true})
	sm.box("plaster_ochre", pc + Vector3(0.0, h * 0.5, -d * 0.5 + wt * 0.5), Vector3(w, h, wt), {"col": true})
	sm.box("plaster_ochre", pc + Vector3(0.0, h * 0.5, d * 0.5 - wt * 0.5), Vector3(w, h, wt), {"col": true})
	sm.box("wood_oak", pc + Vector3(0.0, 0.65, -d * 0.5 + wt + 0.03), Vector3(w - 0.4, 1.2, 0.05))
	sm.box("wood_oak", pc + Vector3(0.0, 0.65, d * 0.5 - wt - 0.03), Vector3(w - 0.4, 1.2, 0.05))

	# Facciata Ovest con ampia porta aperta verso Corso Metropolitano (varco Z = -14.5 .. -11.5) e tende da sole
	sm.box("plaster_ochre", pc + Vector3(-w * 0.5 + wt * 0.5, h * 0.5, -3.0), Vector3(wt, h, 3.0), {"col": true})
	sm.box("plaster_ochre", pc + Vector3(-w * 0.5 + wt * 0.5, h * 0.5, 3.0), Vector3(wt, h, 3.0), {"col": true})
	sm.box("awning_green", pc + Vector3(-w * 0.5 - 0.65, 3.15, -2.8), Vector3(1.3, 0.16, 2.8))
	sm.box("awning_yellow", pc + Vector3(-w * 0.5 - 0.65, 3.15, 2.8), Vector3(1.3, 0.16, 2.8))
	sm.box("cm_trap_red", pc + Vector3(-w * 0.5 - 0.12, 3.55, 0.0), Vector3(0.24, 0.52, 3.4))
	_add_sign(city_root, "🍕 PIZZERIA METROPOLITANA", pc + Vector3(-w * 0.5 - 0.28, 3.55, 0.0), -PI * 0.5, 20, Color(1.0, 0.94, 0.65))

	# Forno a legna a cupola in mattoni sul fondo + Bancone a L con top chiaro e 3 lampade a sospensione + pizze
	VillageProps.add_pizzeria_oven(sm, pc + Vector3(3.1, 0.06, -0.4), -PI * 0.5)
	sm.box("wood_oak", pc + Vector3(1.2, 0.54, -0.3), Vector3(1.1, 1.04, 3.8), {"col": true})
	sm.box("marble_light", pc + Vector3(1.2, 1.08, -0.3), Vector3(1.24, 0.08, 3.95))
	for pz_i in [-1.2, 0.0, 1.1]:
		sm.cyl("bread", pc + Vector3(1.15, 1.13, float(pz_i)), 0.28, 0.28, 0.03, 12)
		sm.cyl("cm_trap_red", pc + Vector3(1.15, 1.15, float(pz_i)), 0.23, 0.23, 0.02, 12)
		# Lampada a sospensione arancione sopra il bancone
		sm.cyl("iron_dark", pc + Vector3(1.15, 2.85, float(pz_i)), 0.02, 0.02, 1.2, 6)
		sm.cyl("ogr_orange", pc + Vector3(1.15, 2.65, float(pz_i)), 0.22, 0.06, 0.22, 10)
	# Orologio a parete e lavagna menu PIZZE
	sm.cyl("cm_trap_red", pc + Vector3(0.5, 2.65, -d * 0.5 + 0.32), 0.34, 0.34, 0.06, 12)
	sm.box("wall_dark", pc + Vector3(4.7, 2.35, 2.4), Vector3(0.08, 1.25, 1.1))

	# Tavoli e sedie in legno con pizze servite (lasciano corridoio centrale libero verso la cassa!)
	VillageProps.add_pizzeria_table_set(sm, pc + Vector3(-1.8, 0.06, -2.5), 0.0)
	VillageProps.add_pizzeria_table_set(sm, pc + Vector3(-1.8, 0.06, 2.5), 0.0)
	sm.cyl("bread", pc + Vector3(-1.8, 0.80, -2.5), 0.28, 0.28, 0.03, 12)
	sm.cyl("bread", pc + Vector3(-1.8, 0.80, 2.5), 0.28, 0.28, 0.03, 12)

	# Trigger Negozio Pizzeria Città
	_spawn_shop_trigger(city_root, "CityPizzeriaShop", pc + Vector3(0.5, 1.0, -0.2), "pizzeria_citta", "Pizzeria Metropolitana · Città", Vector3(1.8, 1.8, 3.2))
	_add_omni(city_root, pc + Vector3(0.0, 3.3, 0.0), Color(1.0, 0.86, 0.62), 1.45, 10.5)


static func _build_city_cm_trap_and_interior(sm: StyleMesh, city_root: Node3D) -> void:
	# CM Trap (Finto McDonald's): Lato Sud-Est di Corso Metropolitano (center X=14.5, Z=13.0, w=10.2, d=9.0, h=4.3)
	# Fedele a Foto 2 (CM TRAP (FINTO MC) con pavimento a scacchi, pareti rosse con banda gialla, bancone con menu luminosi,
	# dispenser "Cm Trap", poster FOOD/MENU e divanetti rosso-gialli) & Foto 3 (Archi dorati M + scritta CM TRAP)!
	var mc := Vector3(14.5, 0.0, 13.0)
	var w := 10.2
	var d := 9.0
	var h := 4.3
	var wt := 0.26

	sm.box("slabs", mc + Vector3(-1.4, -0.02, 0.0), Vector3(w + 4.4, 0.08, d + 3.2), {"col": true, "surface": "stone"})
	sm.box("tile_bw", mc + Vector3(0.0, 0.02, 0.0), Vector3(w, 0.10, d), {"col": true, "surface": "tile"})
	sm.box("cm_trap_red", mc + Vector3(0.0, h, 0.0), Vector3(w + 0.4, 0.26, d + 0.4), {"col": true})
	sm.box("cm_trap_yellow", mc + Vector3(0.0, h + 0.20, 0.0), Vector3(w + 0.55, 0.16, d + 0.55))

	# Pareti Est, Nord e Sud rosse con banda orizzontale gialla (stile Foto 2!)
	sm.box("cm_trap_red", mc + Vector3(w * 0.5 - wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d), {"col": true})
	sm.box("cm_trap_red", mc + Vector3(0.0, h * 0.5, -d * 0.5 + wt * 0.5), Vector3(w, h, wt), {"col": true})
	sm.box("cm_trap_red", mc + Vector3(0.0, h * 0.5, d * 0.5 - wt * 0.5), Vector3(w, h, wt), {"col": true})
	for sz_band in [-d * 0.5 + wt + 0.02, d * 0.5 - wt - 0.02]:
		sm.box("cm_trap_yellow", mc + Vector3(0.0, 2.75, float(sz_band)), Vector3(w - 0.4, 0.26, 0.04))
		sm.box("cm_trap_yellow", mc + Vector3(0.0, 1.15, float(sz_band)), Vector3(w - 0.4, 0.16, 0.04))

	# Facciata Ovest con porta aperta (varco Z = 11.5 .. 14.5) e Grande Logo Archi Dorati "M" + "CM TRAP"
	sm.box("cm_trap_red", mc + Vector3(-w * 0.5 + wt * 0.5, h * 0.5, -3.0), Vector3(wt, h, 3.0), {"col": true})
	sm.box("cm_trap_red", mc + Vector3(-w * 0.5 + wt * 0.5, h * 0.5, 3.0), Vector3(wt, h, 3.0), {"col": true})
	# Archi dorati "M" sopra l'ingresso Ovest
	sm.box("cm_trap_yellow", mc + Vector3(-w * 0.5 - 0.18, h + 0.95, -0.95), Vector3(0.22, 1.5, 0.24))
	sm.box("cm_trap_yellow", mc + Vector3(-w * 0.5 - 0.18, h + 0.95, 0.0), Vector3(0.22, 1.3, 0.24))
	sm.box("cm_trap_yellow", mc + Vector3(-w * 0.5 - 0.18, h + 0.95, 0.95), Vector3(0.22, 1.5, 0.24))
	sm.box("cm_trap_yellow", mc + Vector3(-w * 0.5 - 0.18, h + 1.65, -0.48), Vector3(0.22, 0.24, 1.15))
	sm.box("cm_trap_yellow", mc + Vector3(-w * 0.5 - 0.18, h + 1.65, 0.48), Vector3(0.22, 0.24, 1.15))
	_add_sign(city_root, "🍔 CM TRAP · BURGER & FAST FOOD", mc + Vector3(-w * 0.5 - 0.30, 3.55, 0.0), -PI * 0.5, 22, Color(1.0, 0.92, 0.22))

	# Bancone Fast Food sul lato Est con 2 Casse POS, Dispenser Bibite "Cm Trap" & 2 Menu Board Luminosi in alto!
	sm.box("cm_trap_red", mc + Vector3(1.8, 0.52, 0.0), Vector3(1.1, 1.04, 4.8), {"col": true})
	sm.box("paper_white", mc + Vector3(1.8, 1.06, 0.0), Vector3(1.24, 0.08, 4.95))
	for pos_z in [-1.1, 1.1]:
		sm.box("gaming_black", mc + Vector3(1.55, 1.28, float(pos_z)), Vector3(0.32, 0.36, 0.42))
		# Menu board sospesi
		sm.box("gaming_black", mc + Vector3(2.2, 3.10, float(pos_z)), Vector3(0.14, 0.95, 1.65))
		sm.box("paper_white", mc + Vector3(2.11, 3.10, float(pos_z)), Vector3(0.04, 0.84, 1.52))
		sm.box("cm_trap_yellow", mc + Vector3(2.09, 3.12, float(pos_z) - 0.35), Vector3(0.03, 0.36, 0.42))
		sm.box("cm_trap_red", mc + Vector3(2.09, 3.12, float(pos_z) + 0.35), Vector3(0.03, 0.36, 0.42))
	# Dispenser bevande "Cm Trap" & postazione patatine sul retro
	sm.box("steel", mc + Vector3(3.6, 1.35, -1.5), Vector3(0.85, 1.4, 1.6), {"col": true})
	sm.box("cm_trap_red", mc + Vector3(3.15, 1.82, -1.5), Vector3(0.08, 0.32, 1.45))
	sm.box("cm_trap_yellow", mc + Vector3(3.6, 1.35, 1.2), Vector3(0.85, 1.5, 1.4), {"col": true})
	# Poster FOOD (Patatine) & MENU (Burger) sulla parete Sud
	sm.box("cm_trap_yellow", mc + Vector3(0.5, 2.15, d * 0.5 - 0.32), Vector3(0.85, 1.10, 0.05))
	sm.box("cm_trap_red", mc + Vector3(2.0, 2.15, d * 0.5 - 0.32), Vector3(0.85, 1.10, 0.05))

	# Divanetti / Booths Fast Food rossi con tavoli gialli ai lati del corridoio centrale
	for bz in [-2.6, 2.6]:
		sm.box("cm_trap_yellow", mc + Vector3(-1.6, 0.74, float(bz)), Vector3(1.35, 0.07, 0.92), {"col": true})
		sm.cyl("iron_dark", mc + Vector3(-1.6, 0.04, float(bz)), 0.12, 0.10, 0.68, 8)
		for bx_off in [-0.95, 0.95]:
			sm.box("cm_trap_red", mc + Vector3(-1.6 + float(bx_off), 0.42, float(bz)), Vector3(0.52, 0.44, 0.96), {"col": true})
			sm.box("cm_trap_red", mc + Vector3(-1.6 + float(bx_off) * 1.18, 0.78, float(bz)), Vector3(0.16, 0.55, 0.96))

	# Trigger Negozio CM Trap
	_spawn_shop_trigger(city_root, "CMTrapShop", mc + Vector3(1.1, 1.0, 0.0), "cm_trap", "CM Trap · Burger & Fast Food", Vector3(1.8, 1.8, 3.8))
	_add_omni(city_root, mc + Vector3(0.0, 3.4, 0.0), Color(1.0, 0.92, 0.72), 1.45, 10.5)


static func _build_city_apartment_and_interior(sm: StyleMesh, city_root: Node3D) -> void:
	# Mini Alloggio Nuovo (ALLOGGIO): Quadrante Nord-Est dietro la Pizzeria (center X=28.5, Z=-13.0, w=9.2, d=8.4, h=3.8)
	# Fedele a Foto 2 (ALLOGGIO NUOVO: pavimento legno, tappeto blu al centro, letto singolo con coperta azzurra a destra/fondo,
	# scrivania PC a sinistra con sedia rossa, mensola e 2 poster, libreria con pianta a destra, divano rosso + pouf verde + TV)!
	var ac := Vector3(28.5, 0.0, -13.0)
	var w := 9.2
	var d := 8.4
	var h := 3.8
	var wt := 0.26

	# Vialetto pedonale che collega Corso Metropolitano e Viale dei Grattacieli all'ingresso dell'Alloggio
	sm.box("slabs", Vector3(22.0, -0.02, -9.5), Vector3(4.2, 0.08, 11.0), {"col": true, "surface": "stone"})
	sm.box("wood_light", ac + Vector3(0.0, 0.02, 0.0), Vector3(w, 0.10, d), {"col": true, "surface": "wood"})
	sm.box("rug_blue", ac + Vector3(-0.2, 0.075, 0.2), Vector3(3.4, 0.015, 2.5))
	sm.box("plaster_cream", ac + Vector3(0.0, h, 0.0), Vector3(w + 0.3, 0.22, d + 0.3), {"col": true})

	# Pareti Est, Nord e Sud + Piani superiori della residenza a corte (come in Foto 3 ALLOGGIO)
	sm.box("plaster_studio", ac + Vector3(w * 0.5 - wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d), {"col": true})
	sm.box("plaster_studio", ac + Vector3(0.0, h * 0.5, -d * 0.5 + wt * 0.5), Vector3(w, h, wt), {"col": true})
	sm.box("plaster_studio", ac + Vector3(0.0, h * 0.5, d * 0.5 - wt * 0.5), Vector3(w, h, wt), {"col": true})
	# Facciata Ovest con porta aperta (varco Z = -14.4 .. -11.6)
	sm.box("plaster_terracotta", ac + Vector3(-w * 0.5 + wt * 0.5, h * 0.5, -2.8), Vector3(wt, h, 2.8), {"col": true})
	sm.box("plaster_terracotta", ac + Vector3(-w * 0.5 + wt * 0.5, h * 0.5, 2.8), Vector3(wt, h, 2.8), {"col": true})
	# Sovrastruttura residenziale (2 piani superiori) sopra il Mini Alloggio
	sm.box("plaster_terracotta", ac + Vector3(0.0, h + 3.4, 0.0), Vector3(w + 0.2, 6.6, d + 0.2))
	sm.box("concrete_light", ac + Vector3(0.0, h + 6.8, 0.0), Vector3(w + 0.5, 0.3, d + 0.5))
	_add_sign(city_root, "🏠 MINI ALLOGGIO · CITTÀ DIREZIONALE\nLa tua Casa in Città (Letto, Frigo & Relax)", ac + Vector3(-w * 0.5 - 0.25, 3.35, 0.0), -PI * 0.5, 18, Color(0.75, 0.96, 1.0))

	# 1. Letto singolo con coperta azzurra e cuscino nell'angolo Nord-Est (ac + Vector3(2.2, 0.06, -2.5))
	var bed_pos := ac + Vector3(2.2, 0.06, -2.5)
	sm.box("wood_oak", bed_pos + Vector3(0.0, 0.24, 0.0), Vector3(2.3, 0.36, 1.35), {"col": true})
	sm.box("wood_oak", bed_pos + Vector3(-1.12, 0.52, 0.0), Vector3(0.12, 0.85, 1.35))
	sm.box("campus_window", bed_pos + Vector3(0.08, 0.44, 0.0), Vector3(2.05, 0.14, 1.25))
	sm.box("paper_white", bed_pos + Vector3(-0.78, 0.52, 0.0), Vector3(0.45, 0.12, 0.88))

	var bed_sb := StaticBody3D.new()
	bed_sb.name = "CityApartmentBed"
	bed_sb.position = bed_pos + Vector3(0.0, 0.55, 0.0)
	bed_sb.set_script(REST_SCRIPT)
	var b_cs := CollisionShape3D.new()
	var b_box := BoxShape3D.new()
	b_box.size = Vector3(2.3, 1.1, 1.4)
	b_cs.shape = b_box
	bed_sb.add_child(b_cs)
	city_root.add_child(bed_sb)

	# 2. Scrivania PC in legno a Nord-Ovest con Monitor, Case PC, Sedia Rossa, Mensola & 2 Poster (Foto 2 ALLOGGIO NUOVO!)
	var d_pos := ac + Vector3(-1.8, 0.06, -2.8)
	sm.box("desk_top", d_pos + Vector3(0.0, 0.74, 0.0), Vector3(1.85, 0.06, 0.85), {"col": true})
	sm.box("wood_oak", d_pos + Vector3(-0.72, 0.37, 0.0), Vector3(0.36, 0.72, 0.80))
	sm.box("wood_oak", d_pos + Vector3(0.72, 0.37, 0.0), Vector3(0.36, 0.72, 0.80))
	sm.box("gaming_black", d_pos + Vector3(-0.15, 1.02, -0.15), Vector3(0.56, 0.36, 0.04))
	sm.box("screen_cyan", d_pos + Vector3(-0.15, 1.02, -0.12), Vector3(0.50, 0.30, 0.02))
	sm.box("gaming_black", d_pos + Vector3(0.55, 0.96, -0.10), Vector3(0.22, 0.38, 0.42))
	# Sedia girevole rossa
	sm.cyl("iron_dark", d_pos + Vector3(-0.15, 0.0, 0.68), 0.22, 0.05, 0.42, 8)
	sm.box("cm_trap_red", d_pos + Vector3(-0.15, 0.44, 0.68), Vector3(0.45, 0.07, 0.45))
	sm.box("cm_trap_red", d_pos + Vector3(-0.15, 0.76, 0.88), Vector3(0.44, 0.52, 0.07))
	# Mensola e 2 Poster (azzurro e viola spazio)
	sm.box("wood_oak", ac + Vector3(-2.4, 2.05, -d * 0.5 + 0.38), Vector3(1.25, 0.06, 0.24))
	sm.box("screen_cyan", ac + Vector3(-1.1, 1.95, -d * 0.5 + 0.30), Vector3(0.68, 0.92, 0.03))
	sm.box("purple_accent", ac + Vector3(0.5, 1.95, -d * 0.5 + 0.30), Vector3(0.72, 0.96, 0.03))

	# 3. Libreria in legno con pianta sulla parete Est
	sm.box("wood_oak", ac + Vector3(w * 0.5 - 0.56, 1.12, 0.5), Vector3(0.48, 2.10, 1.65), {"col": true})
	sm.cyl("terracotta", ac + Vector3(w * 0.5 - 0.56, 2.18, 0.5), 0.16, 0.20, 0.28, 8)
	sm.foliage_cluster("leaves_canopy", ac + Vector3(w * 0.5 - 0.56, 2.58, 0.5), 0.28, 33, 5)

	# 4. Divano rosso 2 posti + Pouf verde + Mobile TV con schermo piatto nell'area Sud del monolocale!
	sm.box("cm_trap_red", ac + Vector3(-1.4, 0.36, 2.1), Vector3(1.95, 0.48, 0.88), {"col": true})
	sm.box("cm_trap_red", ac + Vector3(-1.4, 0.72, 2.48), Vector3(1.95, 0.52, 0.18))
	sm.cyl("pouf_green", ac + Vector3(-2.7, 0.06, 1.4), 0.38, 0.34, 0.36, 10)
	sm.box("iron_dark", ac + Vector3(1.2, 0.38, 2.2), Vector3(0.55, 0.64, 1.55), {"col": true})
	sm.box("gaming_black", ac + Vector3(1.15, 1.08, 2.2), Vector3(0.08, 0.74, 1.35))

	# 5. Frigo del Mini Alloggio
	VillageProps.add_fridge(sm, ac + Vector3(3.4, 0.06, 2.8), -PI * 0.5)
	var fr_sb := StaticBody3D.new()
	fr_sb.name = "CityApartmentFridge"
	fr_sb.position = ac + Vector3(3.4, 0.95, 2.8)
	fr_sb.set_script(FRIDGE_SCRIPT)
	var f_cs := CollisionShape3D.new()
	var f_box := BoxShape3D.new()
	f_box.size = Vector3(1.1, 1.8, 1.1)
	f_cs.shape = f_box
	fr_sb.add_child(f_cs)
	city_root.add_child(fr_sb)

	_add_omni(city_root, ac + Vector3(0.0, 3.2, 0.0), Color(1.0, 0.92, 0.76), 1.35, 9.5)


static func _build_city_skyscrapers_and_scooter_hub(sm: StyleMesh, city_root: Node3D) -> void:
	# Stazione / Concessionario Scooter Elettrico GT (€ 15.000) nella piazzetta centrale Est (X=8.5, Z=-2.5)
	var sc_pos := Vector3(8.5, 0.0, -2.5)
	sm.cyl("iron_dark", sc_pos + Vector3(0.0, 0.02, 0.0), 1.45, 1.55, 0.08, 16)
	sm.cyl("auto_lidar_cyan", sc_pos + Vector3(0.0, 0.07, 0.0), 1.38, 1.38, 0.03, 16)
	var sc_sb := _spawn_tech_ops_interactable(city_root, "ScooterStation_City", sc_pos + Vector3(0.0, 0.85, 0.0), {
		"station_type": "vehicle",
		"vehicle_id": "scooter",
		"station_title": "Scooter Elettrico GT Città (€ 15.000)"
	}, Vector3(1.8, 1.8, 2.2), true)
	var sc_vis := Node3D.new()
	sc_vis.name = "VisualRoot"
	sc_vis.position = Vector3(0.0, -0.80, 0.0)
	VillageProps.add_delivery_scooter(sc_vis)
	sc_sb.add_child(sc_vis)
	_add_sign(city_root, "🛵 SCOOTER ELETTRICO GT · € 15.000\nPiù Veloce della Bici (+105% Velocità) · [E] Acquista / Guida", sc_pos + Vector3(0.0, 2.25, 0.0), -PI * 0.5, 17, Color(1.0, 0.92, 0.38))

	# Grattacieli e Torri Moderne circostanti (fedele alla Foto 1 dalla finestra dell'Ufficio e alla Foto 3 aerea!)
	var towers: Array[Dictionary] = [
		{"pos": Vector3(-16.0, 0.0, 18.0), "w": 11.5, "d": 10.5, "h": 24.0, "wall": "skyscraper_steel", "win": "skyscraper_glass"},
		{"pos": Vector3(-28.5, 0.0, 18.0), "w": 9.5, "d": 9.5, "h": 18.0, "wall": "plaster_ochre", "win": "glass_warm"},
		{"pos": Vector3(-28.5, 0.0, -16.0), "w": 9.5, "d": 9.5, "h": 21.0, "wall": "plaster_cream", "win": "skyscraper_glass"},
		{"pos": Vector3(28.5, 0.0, 16.0), "w": 11.0, "d": 10.0, "h": 25.0, "wall": "skyscraper_glass", "win": "skyscraper_steel"},
		{"pos": Vector3(14.5, 0.0, 26.5), "w": 9.5, "d": 8.5, "h": 19.0, "wall": "plaster_terracotta", "win": "glass_warm"},
		{"pos": Vector3(-14.5, 0.0, 29.0), "w": 9.5, "d": 8.5, "h": 17.0, "wall": "plaster_cream", "win": "skyscraper_glass"},
		{"pos": Vector3(14.5, 0.0, -28.0), "w": 10.0, "d": 8.5, "h": 22.0, "wall": "skyscraper_steel", "win": "skyscraper_glass"},
		{"pos": Vector3(28.5, 0.0, -28.0), "w": 9.5, "d": 8.5, "h": 18.0, "wall": "plaster_ochre", "win": "glass_warm"}
	]
	for td in towers:
		var tp: Vector3 = td["pos"]
		var tw: float = float(td["w"])
		var tdp: float = float(td["d"])
		var th: float = float(td["h"])
		var wmat: String = str(td["wall"])
		var win_mat: String = str(td["win"])
		sm.box(wmat, tp + Vector3(0.0, th * 0.5, 0.0), Vector3(tw, th, tdp), {"col": true})
		sm.box("concrete_light", tp + Vector3(0.0, th + 0.25, 0.0), Vector3(tw + 0.4, 0.5, tdp + 0.4))
		# Fasce finestre multipiano sui 4 lati del grattacielo
		var floors_cnt: int = int(th / 3.0)
		for fi in range(1, floors_cnt):
			var fy: float = float(fi) * 3.0 - 0.6
			sm.box(win_mat, tp + Vector3(0.0, fy, tdp * 0.5 + 0.04), Vector3(tw - 1.4, 1.5, 0.08))
			sm.box(win_mat, tp + Vector3(0.0, fy, -tdp * 0.5 - 0.04), Vector3(tw - 1.4, 1.5, 0.08))
			sm.box(win_mat, tp + Vector3(tw * 0.5 + 0.04, fy, 0.0), Vector3(0.08, 1.5, tdp - 1.4))
			sm.box(win_mat, tp + Vector3(-tw * 0.5 - 0.04, fy, 0.0), Vector3(0.08, 1.5, tdp - 1.4))

	# Alberi urbani e lampioni stradali (distanziati per avere <= 4 luci per chunk da 16m!)
	var tree_pts: Array[Vector3] = [
		Vector3(-8.5, 0.0, -7.8), Vector3(8.5, 0.0, -7.8),
		Vector3(-8.5, 0.0, 7.8), Vector3(8.5, 0.0, 7.8),
		Vector3(-8.5, 0.0, 22.0), Vector3(8.5, 0.0, 22.0),
		Vector3(-22.0, 0.0, -8.5), Vector3(22.0, 0.0, 8.5),
		Vector3(22.0, 0.0, -21.0), Vector3(-22.0, 0.0, 8.5)
	]
	for ti in range(tree_pts.size()):
		VillageProps.add_tree(sm, tree_pts[ti], 400 + ti, 1.15)

	for lp in [
		Vector3(-5.5, 0.0, -18.0),
		Vector3(5.5, 0.0, -18.0),
		Vector3(-5.5, 0.0, 18.0),
		Vector3(5.5, 0.0, 18.0)
	]:
		VillageProps.add_lamp(sm, lp)
		_add_omni(city_root, lp + Vector3(0.0, 4.1, 0.0), Color(1.0, 0.88, 0.62), 0.0, 14.0, "day_night_lamp")


static func _add_sign(parent: Node3D, txt: String, pos: Vector3, rot_y: float, font_sz: int, col: Color) -> void:
	var lbl := Label3D.new()
	lbl.text = txt
	lbl.position = pos
	lbl.rotation.y = rot_y
	lbl.font_size = font_sz
	lbl.pixel_size = 0.008
	lbl.modulate = col
	lbl.outline_size = 6
	lbl.outline_modulate = Color(0.08, 0.06, 0.05, 1.0)
	lbl.double_sided = false
	parent.add_child(lbl)


static func _add_omni(parent: Node3D, pos: Vector3, col: Color, energy: float, rng: float, group_name: String = "") -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rng
	l.omni_attenuation = 1.15
	l.shadow_enabled = false
	l.distance_fade_enabled = true
	l.distance_fade_begin = 95.0
	l.distance_fade_shadow = 95.0
	l.distance_fade_length = 28.0
	if group_name != "":
		l.add_to_group(group_name)
	parent.add_child(l)


static func _spawn_shop_trigger(parent: Node3D, node_name: String, pos: Vector3, shop_id: String, shop_title: String, size: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.name = node_name
	sb.position = pos
	sb.set_script(SHOP_SCRIPT)
	sb.set("shop_id", shop_id)
	sb.set("shop_title", shop_title)
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	sb.add_child(cs)
	parent.add_child(sb)


static func _spawn_tech_ops_interactable(parent: Node3D, node_name: String, pos: Vector3, props: Dictionary, box_size: Vector3, with_beacon: bool) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.name = node_name
	sb.position = pos
	sb.collision_layer = 3
	sb.set_script(TECH_OPS_SCRIPT)
	for k in props:
		sb.set(str(k), props[k])
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = box_size
	cs.shape = box
	sb.add_child(cs)
	if with_beacon:
		var bcn := MeshInstance3D.new()
		bcn.name = "Beacon"
		var bsm := StyleMesh.new()
		bsm.cyl("ghost_pad", Vector3(0.0, 0.85, 0.0), 0.20, 0.04, 0.35, 10)
		bcn.mesh = bsm.to_mesh(Callable(VillageMaterials, "mat"))
		sb.add_child(bcn)
	parent.add_child(sb)
	return sb
