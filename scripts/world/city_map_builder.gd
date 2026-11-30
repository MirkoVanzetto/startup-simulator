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
const ELEVATOR_DOORS_SCRIPT = preload("res://scripts/world/elevator_doors.gd")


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

	# 1. RETE STRADALE ASFALTATA AMPLIATA (148m x 140m), CORDOLI, AIUOLE, GALLERIA & FERMATA BUS
	_build_city_road_network(sm, city_root)

	# 2. PALAZZO UFFICIO (GRATTACIELO VETRATO), ATRIO ASCENSORE & UFFICIO PANORAMICO AL PIANO ALTO
	_build_city_office_skyscraper_and_interior(sm, city_root)

	# 3. GARAGE SUL RETRO DELL'UFFICIO (CON RAMPA DIRETTA SULLA STRADA & AUTO A GUIDA AUTONOMA)
	_build_city_garage_and_interior(sm, city_root)

	# 4. PIZZERIA METROPOLITANA CITTÀ (ESTERNO + INTERNO FORNO A LEGNA, PIZZAIOLI & CLIENTI)
	_build_city_pizzeria_and_interior(sm, city_root)

	# 5. CM TRAP — FINTO MC DONALD'S (ESTERNO ARCHI DORATI + INTERNO FAST FOOD, STAFF & CLIENTI)
	_build_city_cm_trap_and_interior(sm, city_root)

	# 6. ALLOGGIO ALTO 24.5m "RESIDENZA DIREZIONALE" (TORRE TERRACOTTA + ASCENSORE + LOFT 5° PIANO)
	_build_city_apartment_and_interior(sm, city_root)

	# 7. CONCESSIONARIA MOTOSHOP GT & SCOOTER NERO GT (€ 15.000 — ZERO CERCHIO CIANO / ZERO OMINO)
	_build_city_motoshop_and_scooter(sm, city_root)

	# 8. STAZIONE BENZINA TO-OIL 24h (2 POMPE INTERATTIVE) + MARKET TO-SEVEN (7/11 CON CASSA & STAFF)
	_build_city_gas_station_and_seven_eleven(sm, city_root)

	# 9. PALESTRA IRON GYM (CHIUSA), CAMPETTO BASKET CON GIOCATORI, 3 PARCHEGGI CON AUTO SOLIDE & SKYLINE
	_build_city_amenities_parks_and_skyline(sm, city_root)

	# Chunking a 16m per rispettare rigorosamente il limite <= 7 luci/chunk di gl_compatibility!
	VillageProps.spawn_chunked_mesh_and_collisions(city_root, "CityMap2Mesh", sm, "stone", 16.0)


static func _build_city_road_network(sm: StyleMesh, city_root: Node3D) -> void:
	# Base terreno esterno anti-vuoto sotto tutta la città ampliata e cintura collinare (X: -125..+125, Z: -115..+110)
	sm.box("grass_dark", Vector3(0.0, -0.16, -2.0), Vector3(250.0, 0.16, 226.0), {"col": true, "surface": "grass"})

	# Prato urbano nei quadranti interni & fasce verdi esterne (top = -0.02, sotto l'asfalto +0.02 per evitare z-fighting)
	for gq in [
		[Vector3(-21.0, -0.06, -21.0), Vector3(28.0, 0.08, 28.0)],
		[Vector3(21.0, -0.06, -21.0), Vector3(28.0, 0.08, 28.0)],
		[Vector3(-21.0, -0.06, 21.0), Vector3(28.0, 0.08, 28.0)],
		[Vector3(21.0, -0.06, 21.0), Vector3(28.0, 0.08, 28.0)],
		[Vector3(-56.0, -0.06, 0.0), Vector3(24.0, 0.08, 70.0)],
		[Vector3(58.0, -0.06, 0.0), Vector3(24.0, 0.08, 70.0)]
	]:
		sm.box("grass", gq[0], gq[1], {"col": true, "surface": "grass"})

	# Corso Metropolitano (Nord-Sud, X = -5.0..+5.0, Z = -66..+58)
	sm.box("asphalt_city", Vector3(0.0, -0.03, -4.0), Vector3(10.0, 0.10, 124.0), {"col": true, "surface": "asphalt"})
	# Via Direzionale (Est-Ovest, X = -68..+68, Z = -4.5..+4.5)
	sm.box("asphalt_city", Vector3(0.0, -0.028, 0.0), Vector3(136.0, 0.10, 9.0), {"col": true, "surface": "asphalt"})
	# Anelli stradali ampi per circuito automobilistico continuo (Z = -40, Z = +40, X = -40, X = +40)
	sm.box("asphalt_city", Vector3(0.0, -0.028, -40.0), Vector3(124.0, 0.10, 8.0), {"col": true, "surface": "asphalt"})
	sm.box("asphalt_city", Vector3(0.0, -0.028, 40.0), Vector3(124.0, 0.10, 8.0), {"col": true, "surface": "asphalt"})
	sm.box("asphalt_city", Vector3(-40.0, -0.028, 0.0), Vector3(8.0, 0.10, 96.0), {"col": true, "surface": "asphalt"})
	sm.box("asphalt_city", Vector3(40.0, -0.028, 0.0), Vector3(8.0, 0.10, 96.0), {"col": true, "surface": "asphalt"})

	# Rampa d'uscita asfaltata dal Garage Auto a Guida Autonoma (X = -10.8 .. -5.0, Z = -26.5)
	sm.box("asphalt_city", Vector3(-7.9, -0.024, -26.5), Vector3(6.4, 0.10, 6.4), {"col": true, "surface": "asphalt"})
	# Strisce guida luminose ciano dell'Auto a Guida Autonoma dal Garage verso Corso Metropolitano
	sm.box("auto_lidar_cyan", Vector3(-6.4, 0.026, -25.4), Vector3(5.4, 0.012, 0.16))
	sm.box("auto_lidar_cyan", Vector3(-6.4, 0.026, -27.6), Vector3(5.4, 0.012, 0.16))
	for az in range(-24, 16, 5):
		sm.box("auto_lidar_cyan", Vector3(-2.1, 0.026, float(az)), Vector3(0.18, 0.012, 2.4))

	# Mezzeria gialla/bianca tratteggiata su Corso Metropolitano, Via Direzionale & Anelli Esterni
	for z_dash in range(-58, 56, 5):
		if absf(float(z_dash)) > 5.5 and absf(float(z_dash) - (-40.0)) > 4.5 and absf(float(z_dash) - 40.0) > 4.5:
			sm.box("road_stripe", Vector3(0.0, 0.026, float(z_dash)), Vector3(0.16, 0.008, 2.2))
			if absf(float(z_dash)) < 36.0:
				sm.box("road_white", Vector3(-40.0, 0.026, float(z_dash)), Vector3(0.14, 0.008, 2.0))
				sm.box("road_white", Vector3(40.0, 0.026, float(z_dash)), Vector3(0.14, 0.008, 2.0))
	for x_dash in range(-62, 64, 5):
		if absf(float(x_dash)) > 5.5 and absf(float(x_dash) - (-40.0)) > 4.5 and absf(float(x_dash) - 40.0) > 4.5:
			sm.box("road_white", Vector3(float(x_dash), 0.026, 0.0), Vector3(2.2, 0.008, 0.16))
			if absf(float(x_dash)) < 56.0:
				sm.box("road_white", Vector3(float(x_dash), 0.026, -40.0), Vector3(2.0, 0.008, 0.14))
				sm.box("road_white", Vector3(float(x_dash), 0.026, 40.0), Vector3(2.0, 0.008, 0.14))

	# Linee continue di margine carreggiata lungo Corso Metropolitano e Via Direzionale
	for side_s in [-4.72, 4.72]:
		sm.box("road_white", Vector3(float(side_s), 0.025, -22.5), Vector3(0.10, 0.006, 25.0))
		sm.box("road_white", Vector3(float(side_s), 0.025, 22.5), Vector3(0.10, 0.006, 25.0))
	for side_z in [-4.22, 4.22]:
		sm.box("road_white", Vector3(-22.5, 0.025, float(side_z)), Vector3(25.0, 0.006, 0.10))
		sm.box("road_white", Vector3(22.5, 0.025, float(side_z)), Vector3(25.0, 0.006, 0.10))

	# Strisce pedonali zebrate bianche all'incrocio centrale (0,0) e agli incroci degli anelli
	for cw_z in [-5.8, 5.8, -34.8, 34.8]:
		for s_i in range(-4, 5):
			sm.box("road_white", Vector3(float(s_i) * 1.05, 0.027, float(cw_z)), Vector3(0.56, 0.010, 1.85))
	for cw_x in [-6.2, 6.2, -34.8, 34.8]:
		for s_i in range(-3, 4):
			sm.box("road_white", Vector3(float(cw_x), 0.027, float(s_i) * 1.08), Vector3(1.85, 0.010, 0.56))

	# Marciapiedi rialzati in porfido/granito metropolitano ("city_paver", top = +0.08, senza bloccare la rampa Garage a Z=-26.5)
	sm.box("city_paver", Vector3(-6.8, 0.03, -14.2), Vector3(3.8, 0.10, 17.6), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(-6.8, 0.03, -32.6), Vector3(3.8, 0.10, 5.2), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(6.8, 0.03, -20.5), Vector3(3.8, 0.10, 29.0), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(-6.8, 0.03, 20.5), Vector3(3.8, 0.10, 29.0), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(6.8, 0.03, 20.5), Vector3(3.8, 0.10, 29.0), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(-20.5, 0.03, -6.2), Vector3(29.0, 0.10, 3.4), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(20.5, 0.03, -6.2), Vector3(29.0, 0.10, 3.4), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(-20.5, 0.03, 6.2), Vector3(29.0, 0.10, 3.4), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(20.5, 0.03, 6.2), Vector3(29.0, 0.10, 3.4), {"col": true, "surface": "stone"})
	# Marciapiedi su anelli Nord, Sud, Est e Ovest
	sm.box("city_paver", Vector3(-7.0, 0.03, -50.5), Vector3(4.0, 0.10, 14.0), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(7.0, 0.03, -50.5), Vector3(4.0, 0.10, 14.0), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(45.2, 0.03, -18.5), Vector3(2.4, 0.10, 26.0), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(45.2, 0.03, 28.5), Vector3(2.4, 0.10, 15.0), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(-45.2, 0.03, 0.0), Vector3(2.4, 0.10, 72.0), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(0.0, 0.03, -45.2), Vector3(72.0, 0.10, 2.4), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(0.0, 0.03, 45.2), Vector3(72.0, 0.10, 2.4), {"col": true, "surface": "stone"})

	# Cordoli in pietra lungo i viali (con passo carraio MotoShop GT a Z=11.2..17.8)
	sm.box("curb_stone", Vector3(-5.05, 0.045, -14.0), Vector3(0.24, 0.09, 17.6))
	sm.box("curb_stone", Vector3(-5.05, 0.045, 8.85), Vector3(0.24, 0.09, 4.7))
	sm.box("curb_stone", Vector3(-5.05, 0.045, 26.15), Vector3(0.24, 0.09, 16.7))
	for cz in [-20.5, 20.5]:
		sm.box("curb_stone", Vector3(5.05, 0.045, cz), Vector3(0.24, 0.09, 28.0))

	# Aiuole alberate e fioriere lungo i boulevard (posizionate fuori dalle corsie pedonali!)
	var planter_positions: Array[Vector3] = [
		Vector3(-6.4, 0.10, -7.8), Vector3(6.4, 0.10, -7.8),
		Vector3(-6.4, 0.10, 7.8), Vector3(6.4, 0.10, 7.8),
		Vector3(-22.0, 0.10, -6.2), Vector3(23.0, 0.10, -6.2),
		Vector3(-24.0, 0.10, 6.2), Vector3(23.0, 0.10, 6.2),
		Vector3(-8.2, 0.10, -34.0), Vector3(8.2, 0.10, -34.0),
		Vector3(-8.2, 0.10, 34.0), Vector3(8.2, 0.10, 34.0),
		Vector3(-34.0, 0.10, -8.0), Vector3(34.0, 0.10, -8.0),
		Vector3(-34.0, 0.10, 8.0), Vector3(34.0, 0.10, 8.0)
	]
	for pi in range(planter_positions.size()):
		var pl_pos: Vector3 = planter_positions[pi]
		sm.box("curb_stone", pl_pos, Vector3(1.85, 0.24, 1.45))
		sm.box("wheat_soil", pl_pos + Vector3(0.0, 0.13, 0.0), Vector3(1.58, 0.04, 1.18))
		sm.cyl("bark", pl_pos + Vector3(0.0, 0.14, 0.0), 0.11, 0.08, 1.55, 8)
		sm.foliage_cluster("leaves_canopy", pl_pos + Vector3(0.0, 1.75, 0.0), 0.92, 110 + pi, 7)
		var fl_mat: String = ["flower_red", "flower_yellow", "flower_purple"][pi % 3]
		for fx in [-0.48, 0.48]:
			sm.box(fl_mat, pl_pos + Vector3(float(fx), 0.18, 0.32), Vector3(0.22, 0.10, 0.22))
			sm.box(fl_mat, pl_pos + Vector3(float(fx), 0.18, -0.32), Vector3(0.22, 0.10, 0.22))

	# Panchine urbane moderne in legno & acciaio scuro lungo i viali esterni (senza ostruire i passaggi)
	for bench_def in [
		[Vector3(-8.3, 0.08, -19.5), PI * 0.5],
		[Vector3(8.3, 0.08, -21.5), -PI * 0.5],
		[Vector3(8.3, 0.08, 22.5), -PI * 0.5],
		[Vector3(-16.0, 0.08, -7.7), 0.0],
		[Vector3(16.0, 0.08, -7.7), 0.0],
		[Vector3(16.0, 0.08, 7.7), PI]
	]:
		var bp: Vector3 = bench_def[0]
		var br: float = float(bench_def[1])
		var b_sm := StyleMesh.new()
		b_sm.box("city_frame_dark", Vector3(-0.68, 0.22, 0.0), Vector3(0.10, 0.44, 0.48))
		b_sm.box("city_frame_dark", Vector3(0.68, 0.22, 0.0), Vector3(0.10, 0.44, 0.48))
		b_sm.box("wood_oak", Vector3(0.0, 0.44, 0.02), Vector3(1.56, 0.07, 0.46))
		b_sm.box("wood_oak", Vector3(0.0, 0.72, -0.20), Vector3(1.56, 0.34, 0.07))
		VillageProps._merge_transformed(sm, b_sm, bp, br)

	# 4 Totem / Obelischi Direzionali luminosi sugli angoli degli isolati centrali (±9.2, ±8.2)
	for ob_pos in [
		Vector3(-9.2, 0.08, -8.2),
		Vector3(9.2, 0.08, -8.2),
		Vector3(9.2, 0.08, 8.2)
	]:
		sm.box("curb_stone", ob_pos + Vector3(0.0, 0.14, 0.0), Vector3(0.95, 0.28, 0.95))
		sm.box("city_frame_dark", ob_pos + Vector3(0.0, 1.45, 0.0), Vector3(0.46, 2.40, 0.46))
		sm.box("auto_lidar_cyan", ob_pos + Vector3(0.0, 1.55, 0.0), Vector3(0.50, 1.75, 0.14))
		sm.box("auto_lidar_cyan", ob_pos + Vector3(0.0, 1.55, 0.0), Vector3(0.14, 1.75, 0.50))
		sm.box("mole_gold", ob_pos + Vector3(0.0, 2.75, 0.0), Vector3(0.32, 0.24, 0.32))

	# 4 Semafori urbani a sbalzo all'incrocio centrale (visibili dall'Ufficio e dall'Alloggio!)
	for tl_pos in [
		Vector3(-5.15, 0.0, -4.85),
		Vector3(5.15, 0.0, -4.85),
		Vector3(-5.15, 0.0, 4.85),
		Vector3(5.15, 0.0, 4.85)
	]:
		sm.cyl("city_frame_dark", tl_pos, 0.11, 0.08, 4.1, 8)
		sm.box("city_frame_dark", tl_pos + Vector3(-signf(tl_pos.x) * 0.85, 3.95, 0.0), Vector3(1.75, 0.10, 0.10))
		sm.box("gaming_black", tl_pos + Vector3(0.0, 3.35, 0.0), Vector3(0.28, 0.76, 0.28))
		sm.box("cheat_red", tl_pos + Vector3(0.0, 3.58, 0.15), Vector3(0.14, 0.14, 0.04))
		sm.box("cm_trap_yellow", tl_pos + Vector3(0.0, 3.35, 0.15), Vector3(0.14, 0.14, 0.04))
		sm.box("auto_lidar_cyan", tl_pos + Vector3(0.0, 3.12, 0.15), Vector3(0.14, 0.14, 0.04))
		sm.box("cheat_red", tl_pos + Vector3(0.0, 3.58, -0.15), Vector3(0.14, 0.14, 0.04))
		sm.box("cm_trap_yellow", tl_pos + Vector3(0.0, 3.35, -0.15), Vector3(0.14, 0.14, 0.04))
		sm.box("auto_lidar_cyan", tl_pos + Vector3(0.0, 3.12, -0.15), Vector3(0.14, 0.14, 0.04))

	# Portale Nord Galleria del Moncenisio incastonato in un massiccio roccioso alpino (Z = -63.5..-78.0)
	sm.box("concrete_light", Vector3(-4.5, 2.5, -63.5), Vector3(1.6, 5.0, 2.6), {"col": true, "surface": "stone"})
	sm.box("concrete_light", Vector3(4.5, 2.5, -63.5), Vector3(1.6, 5.0, 2.6), {"col": true, "surface": "stone"})
	sm.box("concrete_light", Vector3(0.0, 4.85, -63.5), Vector3(11.2, 1.35, 2.8))
	sm.box("campus_blue", Vector3(0.0, 5.05, -62.05), Vector3(7.6, 0.68, 0.14))
	sm.box("tunnel_amber", Vector3(-3.6, 2.4, -62.15), Vector3(0.18, 3.8, 0.14))
	sm.box("tunnel_amber", Vector3(3.6, 2.4, -62.15), Vector3(0.18, 3.8, 0.14))
	sm.box("rock_mine", Vector3(0.0, 2.4, -65.0), Vector3(8.0, 4.8, 0.8), {"col": true, "surface": "stone"})
	# Versante montuoso sopra e ai lati della Galleria Nord
	for m_hill in [
		[Vector3(-12.5, 5.0, -67.0), Vector3(12.0, 11.0, 9.5), "rock_mine"],
		[Vector3(12.5, 5.0, -67.0), Vector3(12.0, 11.0, 9.5), "rock_mine"],
		[Vector3(0.0, 10.5, -69.5), Vector3(22.0, 11.5, 10.5), "grass_dark"],
		[Vector3(0.0, 16.0, -76.0), Vector3(34.0, 16.0, 12.0), "alpine_peak"]
	]:
		sm.ellipsoid(String(m_hill[2]), m_hill[0], m_hill[1], 8, 12)
	for cyp_x in [-14.0, -9.5, 9.5, 14.0]:
		VillageProps.add_cypress_tree(sm, Vector3(float(cyp_x), 0.0, -62.5), 8.2)

	_add_sign(city_root, "🏔 GALLERIA DEL MONCENISIO → TORINO BORGO (MAPPA 1)\n[E] o Entra per Tornare a Torino", Vector3(0.0, 3.95, -62.2), 0.0, 18, Color(1.0, 0.92, 0.58))

	_spawn_tech_ops_interactable(city_root, "TunnelPortalToVillage", Vector3(0.0, 1.3, -62.2), {
		"station_type": "map_portal",
		"node_id": "to_village",
		"station_title": "Galleria → Rientro a Torino Borgo (Mappa 1)"
	}, Vector3(5.6, 2.6, 1.4), true)

	# Fermata Autobus GTT Mappa 2 Città Direzionale (su Corso Nord a Z = -49.0 vicino all'arrivo!)
	var bus_pos := Vector3(-7.4, 0.08, -49.0)
	sm.box("city_frame_dark", bus_pos + Vector3(-0.7, 1.25, -1.1), Vector3(0.12, 2.5, 0.12))
	sm.box("city_frame_dark", bus_pos + Vector3(-0.7, 1.25, 1.1), Vector3(0.12, 2.5, 0.12))
	sm.box("campus_blue", bus_pos + Vector3(-0.3, 2.52, 0.0), Vector3(1.18, 0.14, 2.6))
	sm.box("led_white", bus_pos + Vector3(-0.25, 2.44, 0.0), Vector3(0.85, 0.03, 2.1))
	sm.box("glass_office_clear", bus_pos + Vector3(-0.72, 1.3, 0.0), Vector3(0.05, 2.2, 2.1))
	sm.box("wood_oak", bus_pos + Vector3(-0.42, 0.45, 0.0), Vector3(0.40, 0.10, 1.75))
	sm.box("city_frame_dark", bus_pos + Vector3(-0.25, 1.35, 1.45), Vector3(0.45, 2.4, 0.14))
	sm.box("screen_cyan", bus_pos + Vector3(-0.16, 1.55, 1.45), Vector3(0.04, 0.85, 0.34))
	_add_sign(city_root, "🚌 FERMATA GTT · CITTÀ DIREZIONALE", bus_pos + Vector3(0.15, 2.72, 0.0), PI * 0.5, 16, Color(0.55, 0.94, 1.0))
	_spawn_tech_ops_interactable(city_root, "BusStop_Citta", bus_pos + Vector3(0.0, 1.0, 0.0), {
		"station_type": "bus_stop",
		"bus_stop_id": "bus_citta",
		"station_title": "Fermata GTT · Città Direzionale (Mappa 2)"
	}, Vector3(1.6, 2.2, 2.2), false)

	_add_omni(city_root, Vector3(0.0, 5.4, 0.0), Color(0.88, 0.95, 1.0), 0.95, 18.0, "night_lamps")
	_add_omni(city_root, Vector3(0.0, 4.2, -59.0), Color(1.0, 0.88, 0.65), 1.05, 14.0, "night_lamps")


static func _build_city_office_skyscraper_and_interior(sm: StyleMesh, city_root: Node3D) -> void:
	# Posizione Palazzo Ufficio: quadrante Nord-Ovest vicino all'incrocio (center X=-16.0, Z=-14.0, w=12.4, d=10.8)
	var oc := Vector3(-16.0, 0.0, -14.0)
	var w := 12.4
	var d := 10.8
	var wt := 0.28

	sm.box("city_paver", oc + Vector3(2.2, -0.01, 0.0), Vector3(w + 6.0, 0.08, d + 3.0), {"col": true, "surface": "stone"})

	# --- PIANO TERRA (Y = 0.0 .. 4.0): ATRIO RECEPTION & ASCENSORE ---
	sm.box("marble_light", oc + Vector3(0.0, 0.03, 0.0), Vector3(w, 0.10, d), {"col": true, "surface": "tile"})
	sm.box("marble_dark", oc + Vector3(1.5, 0.082, 0.0), Vector3(4.2, 0.008, 3.2))
	sm.box("city_frame_dark", oc + Vector3(-w * 0.5 + wt * 0.5, 2.0, 0.0), Vector3(wt, 4.0, d), {"col": true})
	sm.box("city_frame_dark", oc + Vector3(0.0, 2.0, -d * 0.5 + wt * 0.5), Vector3(w, 4.0, wt), {"col": true})
	sm.box("city_frame_dark", oc + Vector3(0.0, 2.0, d * 0.5 - wt * 0.5), Vector3(w, 4.0, wt), {"col": true})
	sm.box("city_glass_curtain", oc + Vector3(w * 0.5 - wt * 0.5, 2.0, -3.5), Vector3(wt, 4.0, 3.8), {"col": true})
	sm.box("city_glass_curtain", oc + Vector3(w * 0.5 - wt * 0.5, 2.0, 3.5), Vector3(wt, 4.0, 3.8), {"col": true})
	# Pensilina d'ingresso a sbalzo illuminata + portale corporate
	sm.box("skyscraper_steel", oc + Vector3(w * 0.5 + 0.85, 3.55, 0.0), Vector3(1.75, 0.22, 4.4))
	sm.box("led_white", oc + Vector3(w * 0.5 + 0.85, 3.42, 0.0), Vector3(1.35, 0.04, 3.6))
	sm.box("campus_blue", oc + Vector3(w * 0.5 + 0.14, 3.72, 0.0), Vector3(0.36, 0.56, 4.2))
	_add_sign(city_root, "🏢 PALAZZO UFFICIO · TORINOTECH HQ\nEntra nell'Atrio → Prendi l'Ascensore [E]", oc + Vector3(w * 0.5 + 0.36, 3.72, 0.0), PI * 0.5, 18, Color(0.75, 0.96, 1.0))

	# Bancone Reception con parete logo retroilluminata + divano attesa nell'atrio
	sm.box("wood_oak", oc + Vector3(-1.2, 0.55, -2.8), Vector3(3.0, 1.1, 0.85), {"col": true})
	sm.box("marble_light", oc + Vector3(-1.2, 1.12, -2.8), Vector3(3.14, 0.08, 0.95))
	sm.box("auto_lidar_cyan", oc + Vector3(-1.2, 0.55, -2.36), Vector3(2.8, 0.06, 0.04))
	sm.box("gaming_black", oc + Vector3(-1.7, 1.32, -2.8), Vector3(0.54, 0.34, 0.05))
	sm.box("screen_cyan", oc + Vector3(-1.7, 1.32, -2.76), Vector3(0.48, 0.28, 0.02))
	sm.box("city_frame_dark", oc + Vector3(-1.2, 2.15, -d * 0.5 + 0.32), Vector3(3.4, 1.65, 0.08))
	sm.box("auto_lidar_cyan", oc + Vector3(-1.2, 2.15, -d * 0.5 + 0.37), Vector3(2.8, 0.08, 0.04))
	sm.box("sofa_teal", oc + Vector3(-0.6, 0.38, 3.5), Vector3(2.6, 0.58, 0.88), {"col": true})
	sm.box("sofa_teal", oc + Vector3(-0.6, 0.72, 3.85), Vector3(2.6, 0.45, 0.22))
	sm.cyl("terracotta", oc + Vector3(4.6, 0.08, -4.1), 0.30, 0.38, 0.55, 10)
	sm.foliage_cluster("leaves_canopy", oc + Vector3(4.6, 0.95, -4.1), 0.52, 81, 6)
	sm.cyl("terracotta", oc + Vector3(4.6, 0.08, 4.1), 0.30, 0.38, 0.55, 10)
	sm.foliage_cluster("leaves_canopy", oc + Vector3(4.6, 0.95, 4.1), 0.52, 82, 6)

	# Blocco Ascensore Piano Terra (cabina 3D, porte scorrevoli, cornice acciaio, display piano)
	_add_elevator_core(sm, city_root, "OfficeElevatorCore_Ground", oc + Vector3(-5.25, 0.08, 0.0), Vector3(1.0, 0.0, 0.0), "T", "auto_lidar_cyan")
	_add_sign(city_root, "🛗 ASCENSORE UFFICIO\n[E] Salita Piano Panoramico", oc + Vector3(-4.45, 2.75, 0.0), PI * 0.5, 16, Color(0.55, 0.98, 1.0))

	_spawn_tech_ops_interactable(city_root, "CityOfficeElevator_Down", oc + Vector3(-3.8, 1.1, 0.0), {
		"station_type": "city_elevator",
		"node_id": "up",
		"station_title": "Ascensore → Ufficio Panoramico"
	}, Vector3(1.6, 2.4, 2.2), true)

	# Fascia intermedia del grattacielo (Y = 4.0 .. 8.15)
	sm.box("city_glass_curtain", oc + Vector3(0.0, 6.05, 0.0), Vector3(w, 4.1, d), {"col": true})
	for m_i in range(-2, 3):
		sm.box("skyscraper_steel", oc + Vector3(float(m_i) * 2.4, 6.05, d * 0.5 + 0.08), Vector3(0.22, 4.1, 0.18))
		sm.box("skyscraper_steel", oc + Vector3(w * 0.5 + 0.08, 6.05, float(m_i) * 2.1), Vector3(0.18, 4.1, 0.22))

	# --- PIANO PANORAMICO DELL'UFFICIO (Y = 8.15 .. 12.05) CON VETRATE SULLA STRADA ---
	var oy := 8.15
	var oh := 3.90
	sm.box("office_carpet", oc + Vector3(0.0, oy, 0.0), Vector3(w, 0.16, d), {"col": true, "surface": "tile"})
	sm.box("wood_parquet", oc + Vector3(0.8, oy + 0.084, 0.1), Vector3(8.2, 0.008, 5.6))
	sm.box("office_wall", oc + Vector3(0.0, oy + oh, 0.0), Vector3(w, 0.18, d), {"col": true})
	for lx in [-3.4, 0.0, 3.4]:
		for lz in [-2.6, 2.2]:
			sm.box("city_frame_dark", oc + Vector3(float(lx), oy + oh - 0.08, float(lz)), Vector3(1.68, 0.05, 0.72))
			sm.box("led_white", oc + Vector3(float(lx), oy + oh - 0.11, float(lz)), Vector3(1.55, 0.04, 0.62))

	sm.box("office_wall", oc + Vector3(-w * 0.5 + wt * 0.5, oy + oh * 0.5, 0.0), Vector3(wt, oh, d), {"col": true})
	sm.box("office_wall", oc + Vector3(0.0, oy + oh * 0.5, -d * 0.5 + wt * 0.5), Vector3(w, oh, wt), {"col": true})
	# Boiserie a doghe in legno caldo sulla parete Ovest e Nord dell'ufficio
	for slat_i in range(-4, 5):
		sm.box("wood_oak", oc + Vector3(-w * 0.5 + wt + 0.03, oy + oh * 0.5, float(slat_i) * 1.05), Vector3(0.05, oh - 0.4, 0.22))
	sm.box("cm_trap_red", oc + Vector3(0.0, oy + 1.35, -d * 0.5 + wt + 0.02), Vector3(w - 0.6, 0.10, 0.03))
	sm.box("campus_blue", oc + Vector3(0.0, oy + 1.24, -d * 0.5 + wt + 0.02), Vector3(w - 0.6, 0.08, 0.03))

	sm.box("glass_office_clear", oc + Vector3(w * 0.5 - 0.08, oy + oh * 0.5, 0.0), Vector3(0.08, oh - 0.2, d - 0.4), {"col": true})
	sm.box("glass_office_clear", oc + Vector3(0.0, oy + oh * 0.5, d * 0.5 - 0.08), Vector3(w - 0.4, oh - 0.2, 0.08), {"col": true})
	for mz in [-4.8, -2.4, 0.0, 2.4, 4.8]:
		sm.box("city_frame_dark", oc + Vector3(w * 0.5 - 0.08, oy + oh * 0.5, float(mz)), Vector3(0.16, oh, 0.16))
	for mx in [-5.4, -2.7, 0.0, 2.7, 5.4]:
		sm.box("city_frame_dark", oc + Vector3(float(mx), oy + oh * 0.5, d * 0.5 - 0.08), Vector3(0.16, oh, 0.16))

	_add_elevator_core(sm, city_root, "OfficeElevatorCore_Upper", oc + Vector3(-w * 0.5 + 0.55, oy + 0.08, 0.0), Vector3(1.0, 0.0, 0.0), "2", "auto_lidar_cyan")
	_add_sign(city_root, "🛗 ASCENSORE\n[E] Scendi in Strada / Garage", oc + Vector3(-w * 0.5 + 0.85, oy + 2.75, 0.0), PI * 0.5, 15, Color(0.55, 0.98, 1.0))

	_spawn_tech_ops_interactable(city_root, "CityOfficeElevator_Up", oc + Vector3(-w * 0.5 + 1.05, oy + 1.1, 0.0), {
		"station_type": "city_elevator",
		"node_id": "down",
		"station_title": "Ascensore → Piano Strada & Garage"
	}, Vector3(1.5, 2.4, 2.0), false)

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
		sm.box("gaming_black", dp + Vector3(-0.35, 1.02, -0.15), Vector3(0.58, 0.36, 0.04))
		sm.box("screen_cyan", dp + Vector3(-0.35, 1.02, -0.12), Vector3(0.52, 0.30, 0.02))
		sm.box("gaming_black", dp + Vector3(0.42, 1.02, 0.15), Vector3(0.58, 0.36, 0.04))
		sm.box("screen_cyan", dp + Vector3(0.42, 1.02, 0.12), Vector3(0.52, 0.30, 0.02))
		sm.box("cm_trap_red", dp + Vector3(-0.85, 0.92, -0.35), Vector3(0.10, 0.28, 0.22))
		sm.box("campus_blue", dp + Vector3(-0.73, 0.92, -0.35), Vector3(0.10, 0.28, 0.22))
		sm.box("wheat_green", dp + Vector3(-0.61, 0.92, -0.35), Vector3(0.10, 0.28, 0.22))
		for sz_c in [-0.82, 0.82]:
			sm.cyl("iron_dark", dp + Vector3(0.0, 0.0, float(sz_c)), 0.24, 0.05, 0.42, 8)
			sm.box("campus_blue", dp + Vector3(0.0, 0.44, float(sz_c)), Vector3(0.46, 0.07, 0.46))
			sm.box("campus_blue", dp + Vector3(0.0, 0.78, float(sz_c) + signf(float(sz_c)) * 0.20), Vector3(0.44, 0.56, 0.07))

	var nw_z: float = -d * 0.5 + 0.42
	sm.box("gaming_black", oc + Vector3(-1.2, oy + 2.15, nw_z - 0.03), Vector3(0.84, 1.12, 0.04))
	sm.box("screen_cyan", oc + Vector3(-1.2, oy + 2.15, nw_z), Vector3(0.75, 1.02, 0.04))
	sm.box("gaming_black", oc + Vector3(0.1, oy + 2.15, nw_z - 0.03), Vector3(0.84, 1.12, 0.04))
	sm.box("poster_orange", oc + Vector3(0.1, oy + 2.15, nw_z), Vector3(0.75, 1.02, 0.04))
	sm.box("wood_oak", oc + Vector3(1.85, oy + 1.15, nw_z + 0.18), Vector3(1.45, 2.15, 0.46), {"col": true})
	for sh_y in [0.65, 1.15, 1.65]:
		sm.box("cm_trap_red", oc + Vector3(1.55, oy + float(sh_y) + 0.14, nw_z + 0.22), Vector3(0.28, 0.24, 0.28))
		sm.box("campus_blue", oc + Vector3(1.90, oy + float(sh_y) + 0.14, nw_z + 0.22), Vector3(0.28, 0.24, 0.28))
		sm.box("cm_trap_yellow", oc + Vector3(2.20, oy + float(sh_y) + 0.14, nw_z + 0.22), Vector3(0.22, 0.24, 0.28))
	sm.box("paper_white", oc + Vector3(3.35, oy + 0.62, nw_z + 0.22), Vector3(0.46, 1.10, 0.46), {"col": true})
	sm.cyl("screen_cyan", oc + Vector3(3.35, oy + 1.18, nw_z + 0.22), 0.18, 0.18, 0.44, 10)
	sm.cyl("terracotta", oc + Vector3(4.8, oy + 0.08, 3.8), 0.28, 0.36, 0.58, 10)
	sm.foliage_cluster("leaves_canopy", oc + Vector3(4.8, oy + 0.95, 3.8), 0.48, 77, 6)
	sm.cyl("terracotta", oc + Vector3(-4.4, oy + 0.08, 3.8), 0.26, 0.34, 0.54, 10)
	sm.foliage_cluster("leaves_canopy", oc + Vector3(-4.4, oy + 0.92, 3.8), 0.45, 78, 6)

	_spawn_tech_ops_interactable(city_root, "CityOfficeDeskTerminal", oc + Vector3(2.8, oy + 1.0, 1.8), {
		"station_type": "city_office_terminal",
		"station_title": "Postazione Direzionale Ufficio Panoramico"
	}, Vector3(1.8, 1.5, 1.4), true)

	var office_npcs := Node3D.new()
	office_npcs.name = "CityOfficeCoworkers"
	city_root.add_child(office_npcs)
	var cw_defs: Array[Dictionary] = [
		{"pos": oc + Vector3(2.8, oy + 0.08, 1.02), "rot": 0.0, "role": "seated", "opts": {"seated": true, "typing": true, "shirt": "suit_navy", "pants": "pants_navy"}},
		{"pos": oc + Vector3(2.8, oy + 0.08, -2.38), "rot": 0.0, "role": "seated", "opts": {"seated": true, "typing": true, "female": true, "shirt": "shirt_silk_ivory", "pants": "pants_charcoal"}},
		{"pos": oc + Vector3(-1.4, oy + 0.08, 1.02), "rot": 0.0, "role": "seated", "opts": {"seated": true, "typing": true, "shirt": "suit_charcoal", "pants": "pants_charcoal"}},
		{"pos": oc + Vector3(0.55, oy + 0.08, 0.15), "rot": 1.15, "role": "stand", "opts": {"female": true, "shirt": "suit_burgundy", "pants": "pants_navy"}},
		{"pos": oc + Vector3(1.45, oy + 0.08, 0.45), "rot": -1.95, "role": "stand", "opts": {"shirt": "blazer_camel", "pants": "pants_charcoal", "tie": "tie_navy"}},
		{"pos": oc + Vector3(0.5, oy + 0.08, -3.2), "rot": 0.0, "role": "patrol", "wps": [
			oc + Vector3(0.5, oy + 0.08, -3.2),
			oc + Vector3(3.1, oy + 0.08, -3.4),
			oc + Vector3(0.8, oy + 0.08, -0.3),
			oc + Vector3(-2.8, oy + 0.08, 2.8)
		], "opts": {"shirt": "shirt_sky", "pants": "pants_navy", "vest": "vest_charcoal", "hair": "hair_brown"}}
	]
	for ci in range(cw_defs.size()):
		var cd: Dictionary = cw_defs[ci]
		var cn := Node3D.new()
		cn.name = "OfficeCoworker_%d" % ci
		cn.position = cd["pos"]
		cn.rotation.y = float(cd["rot"])
		cn.set_meta("office_role", str(cd.get("role", "stand")))
		if cd.has("wps"):
			cn.set_meta("office_patrol_wps", cd["wps"])
		office_npcs.add_child(cn)
		VillageProps.add_npc_model(cn, cd["opts"])

	# Torre superiore del grattacielo (Y = 12.1 .. 31.5) con lesene leggere e coronamento pulito
	sm.box("city_glass_curtain", oc + Vector3(0.0, 19.8, 0.0), Vector3(w, 15.4, d), {"col": true})
	for fl_y in [16.0, 20.5, 25.0]:
		sm.box("city_frame_dark", oc + Vector3(0.0, float(fl_y), 0.0), Vector3(w + 0.16, 0.22, d + 0.16))
	for fin_x in [-5.8, 0.0, 5.8]:
		sm.box("skyscraper_steel", oc + Vector3(float(fin_x), 19.8, d * 0.5 + 0.08), Vector3(0.20, 15.4, 0.18))
		sm.box("skyscraper_steel", oc + Vector3(float(fin_x), 19.8, -d * 0.5 - 0.08), Vector3(0.20, 15.4, 0.18))
	for fin_z in [-4.8, 0.0, 4.8]:
		sm.box("skyscraper_steel", oc + Vector3(w * 0.5 + 0.08, 19.8, float(fin_z)), Vector3(0.18, 15.4, 0.20))
		sm.box("skyscraper_steel", oc + Vector3(-w * 0.5 - 0.08, 19.8, float(fin_z)), Vector3(0.18, 15.4, 0.20))
	sm.box("city_frame_dark", oc + Vector3(0.0, 27.8, 0.0), Vector3(w - 1.0, 0.8, d - 1.0))
	sm.box("auto_lidar_cyan", oc + Vector3(0.0, 28.35, 0.0), Vector3(w - 1.4, 0.24, d - 1.4))
	sm.box("skyscraper_steel", oc + Vector3(0.0, 29.3, 0.0), Vector3(w - 3.6, 1.6, d - 3.6))
	sm.cyl("blade_steel", oc + Vector3(0.0, 30.1, 0.0), 0.16, 0.04, 5.2, 8)
	sm.cyl("cheat_red", oc + Vector3(0.0, 35.3, 0.0), 0.14, 0.14, 0.24, 8)

	_add_omni(city_root, oc + Vector3(0.0, 3.1, 0.0), Color(0.96, 0.94, 0.88), 0.95, 9.5)
	_add_omni(city_root, oc + Vector3(0.5, oy + 3.2, 0.0), Color(0.94, 0.97, 1.0), 1.35, 11.5)


static func _build_city_garage_and_interior(sm: StyleMesh, city_root: Node3D) -> void:
	var gc := Vector3(-16.0, 0.0, -26.5)
	var w := 11.0
	var d := 8.6
	var h := 4.2
	var wt := 0.28

	sm.box("garage_floor", gc + Vector3(0.0, 0.02, 0.0), Vector3(w, 0.10, d), {"col": true, "surface": "stone"})
	# Strisce gialle/ciano baia di collaudo Auto a Guida Autonoma sul pavimento
	sm.box("safety_yellow", gc + Vector3(-1.2, 0.074, -1.85), Vector3(4.6, 0.008, 0.12))
	sm.box("safety_yellow", gc + Vector3(-1.2, 0.074, 1.85), Vector3(4.6, 0.008, 0.12))
	sm.box("auto_lidar_cyan", gc + Vector3(-3.5, 0.074, 0.0), Vector3(0.12, 0.008, 3.8))
	sm.box("skyscraper_steel", gc + Vector3(0.0, h, 0.0), Vector3(w + 0.3, 0.24, d + 0.3), {"col": true})
	sm.box("campus_blue", gc + Vector3(0.0, h + 0.20, 0.0), Vector3(w + 0.45, 0.16, d + 0.45))
	sm.box("led_white", gc + Vector3(-2.0, h - 0.14, -1.8), Vector3(2.4, 0.05, 0.32))
	sm.box("led_white", gc + Vector3(-2.0, h - 0.14, 1.8), Vector3(2.4, 0.05, 0.32))
	sm.box("led_white", gc + Vector3(2.0, h - 0.14, 0.0), Vector3(2.2, 0.05, 0.32))

	sm.box("concrete_light", gc + Vector3(-w * 0.5 + wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d), {"col": true})
	sm.box("concrete_light", gc + Vector3(0.0, h * 0.5, -d * 0.5 + wt * 0.5), Vector3(w, h, wt), {"col": true})
	sm.box("concrete_light", gc + Vector3(0.0, h * 0.5, d * 0.5 - wt * 0.5), Vector3(w, h, wt), {"col": true})
	sm.box("cm_trap_red", gc + Vector3(0.0, 1.35, -d * 0.5 + wt + 0.02), Vector3(w - 0.5, 0.12, 0.03))
	sm.box("cm_trap_red", gc + Vector3(0.0, 1.35, d * 0.5 - wt - 0.02), Vector3(w - 0.5, 0.12, 0.03))
	sm.box("auto_lidar_cyan", gc + Vector3(0.0, 2.85, -d * 0.5 + wt + 0.02), Vector3(w - 0.8, 0.08, 0.03))
	sm.box("auto_lidar_cyan", gc + Vector3(0.0, 2.85, d * 0.5 - wt - 0.02), Vector3(w - 0.8, 0.08, 0.03))

	sm.box("skyscraper_steel", gc + Vector3(w * 0.5 - wt * 0.5, h * 0.5, -3.55), Vector3(wt, h, 1.5), {"col": true})
	sm.box("skyscraper_steel", gc + Vector3(w * 0.5 - wt * 0.5, h * 0.5, 3.55), Vector3(wt, h, 1.5), {"col": true})
	sm.box("corrugated_metal", gc + Vector3(w * 0.5 - wt * 0.5, 3.45, 0.0), Vector3(0.32, 1.15, 5.8))
	_add_sign(city_root, "GARAGE · AUTO A GUIDA AUTONOMA", gc + Vector3(w * 0.5 + 0.22, 3.65, 0.0), PI * 0.5, 20, Color(0.55, 0.96, 1.0))

	# Banchi diagnostica LiDAR, colonnina Supercharger & pneumatici di scorta
	sm.box("campus_blue", gc + Vector3(-1.5, 0.45, -3.4), Vector3(2.4, 0.86, 0.75), {"col": true})
	sm.box("wood_oak", gc + Vector3(-1.5, 0.90, -3.4), Vector3(2.5, 0.06, 0.82))
	sm.box("gaming_black", gc + Vector3(-1.5, 1.95, -3.95), Vector3(2.4, 1.15, 0.08))
	sm.box("screen_cyan", gc + Vector3(-1.5, 1.95, -3.89), Vector3(2.2, 0.98, 0.03))
	sm.box("cm_trap_red", gc + Vector3(-1.5, 0.45, 3.4), Vector3(2.2, 0.86, 0.75), {"col": true})
	sm.box("wood_oak", gc + Vector3(-1.5, 0.90, 3.4), Vector3(2.3, 0.06, 0.82))
	for ty_i in range(4):
		sm.cyl("tire", gc + Vector3(2.2, 0.04 + float(ty_i) * 0.24, 3.4), 0.34, 0.34, 0.22, 12)
	sm.box("iron_dark", gc + Vector3(-4.4, 1.1, -2.6), Vector3(0.8, 2.1, 1.8), {"col": true})
	sm.box("auto_lidar_cyan", gc + Vector3(-3.98, 1.35, -2.6), Vector3(0.04, 0.85, 1.2))
	# Colonnina ricarica EV rapida
	sm.box("city_frame_dark", gc + Vector3(-4.2, 0.95, 2.2), Vector3(0.55, 1.80, 0.55), {"col": true})
	sm.box("auto_lidar_cyan", gc + Vector3(-3.90, 1.25, 2.2), Vector3(0.04, 0.55, 0.35))

	var bay_car := Node3D.new()
	bay_car.name = "GarageAutonomousPrototype"
	bay_car.position = gc + Vector3(-1.2, 0.04, 0.0)
	bay_car.rotation.y = PI * 0.5
	city_root.add_child(bay_car)
	build_autonomous_car_visual(bay_car)
	VillageProps.attach_solid_car_collider(bay_car)

	_spawn_tech_ops_interactable(city_root, "CityGarageTerminal", gc + Vector3(-1.2, 1.0, 0.0), {
		"station_type": "city_garage_terminal",
		"station_title": "Baia Garage · Auto a Guida Autonoma"
	}, Vector3(2.4, 1.8, 3.2), true)

	_add_omni(city_root, gc + Vector3(0.0, 3.4, 0.0), Color(0.88, 0.95, 1.0), 1.25, 10.5)


static func build_autonomous_car_visual(parent: Node3D) -> Node3D:
	var csm := StyleMesh.new()
	VillageProps.add_car_body(csm, Vector3.ZERO, 0.0, "auto_car_silver")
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
	var pc := Vector3(14.5, 0.0, -13.0)
	var w := 10.2
	var d := 9.0
	var h := 4.2
	var wt := 0.26

	sm.box("city_paver", pc + Vector3(-1.4, -0.01, 0.0), Vector3(w + 4.4, 0.08, d + 3.2), {"col": true, "surface": "stone"})
	sm.box("tile_cafe", pc + Vector3(0.0, 0.03, 0.0), Vector3(w, 0.10, d), {"col": true, "surface": "tile"})
	sm.box("plaster_cream", pc + Vector3(0.0, h, 0.0), Vector3(w + 0.45, 0.24, d + 0.45), {"col": true})
	sm.box("roof_terracotta", pc + Vector3(0.0, h + 0.22, 0.0), Vector3(w + 0.65, 0.22, d + 0.65))
	sm.cyl("wheat_gold", pc + Vector3(0.0, h + 0.36, 0.0), 1.65, 1.65, 0.12, 16)
	sm.cyl("cm_trap_red", pc + Vector3(0.0, h + 0.44, 0.0), 1.42, 1.42, 0.06, 16)
	# Travi in legno caldo a soffitto interno
	for bz_beam in [-2.6, 0.0, 2.6]:
		sm.box("wood_dark", pc + Vector3(0.0, h - 0.18, float(bz_beam)), Vector3(w - 0.5, 0.16, 0.22))

	sm.box("plaster_ochre", pc + Vector3(w * 0.5 - wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d), {"col": true})
	sm.box("plaster_ochre", pc + Vector3(0.0, h * 0.5, -d * 0.5 + wt * 0.5), Vector3(w, h, wt), {"col": true})
	sm.box("plaster_ochre", pc + Vector3(0.0, h * 0.5, d * 0.5 - wt * 0.5), Vector3(w, h, wt), {"col": true})
	# Zoccolatura esterna in mattoni & bugnato angolare in pietra
	sm.box("brick_ogr", pc + Vector3(0.0, 0.55, -d * 0.5 - 0.03), Vector3(w + 0.08, 1.10, 0.06))
	sm.box("brick_ogr", pc + Vector3(0.0, 0.55, d * 0.5 + 0.03), Vector3(w + 0.08, 1.10, 0.06))
	sm.box("brick_ogr", pc + Vector3(w * 0.5 + 0.03, 0.55, 0.0), Vector3(0.06, 1.10, d + 0.08))
	sm.box("wood_oak", pc + Vector3(0.0, 0.65, -d * 0.5 + wt + 0.03), Vector3(w - 0.4, 1.2, 0.05))
	sm.box("wood_oak", pc + Vector3(0.0, 0.65, d * 0.5 - wt - 0.03), Vector3(w - 0.4, 1.2, 0.05))

	sm.box("plaster_ochre", pc + Vector3(-w * 0.5 + wt * 0.5, h * 0.5, -3.0), Vector3(wt, h, 3.0), {"col": true})
	sm.box("plaster_ochre", pc + Vector3(-w * 0.5 + wt * 0.5, h * 0.5, 3.0), Vector3(wt, h, 3.0), {"col": true})
	sm.box("brick_ogr", pc + Vector3(-w * 0.5 - 0.03, 0.55, -3.0), Vector3(0.06, 1.10, 3.0))
	sm.box("brick_ogr", pc + Vector3(-w * 0.5 - 0.03, 0.55, 3.0), Vector3(0.06, 1.10, 3.0))
	sm.box("awning_green", pc + Vector3(-w * 0.5 - 0.65, 3.15, -2.8), Vector3(1.3, 0.16, 2.8))
	sm.box("awning_red", pc + Vector3(-w * 0.5 - 0.65, 3.15, 2.8), Vector3(1.3, 0.16, 2.8))
	sm.box("cm_trap_red", pc + Vector3(-w * 0.5 - 0.12, 3.55, 0.0), Vector3(0.26, 0.58, 3.8))
	_add_sign(city_root, "🍕 PIZZERIA METROPOLITANA", pc + Vector3(-w * 0.5 - 0.30, 3.55, 0.0), -PI * 0.5, 20, Color(1.0, 0.94, 0.65))

	VillageProps.add_pizzeria_oven(sm, pc + Vector3(3.1, 0.06, -0.4), -PI * 0.5)
	VillageProps.add_oven_smoke_particles(city_root, pc + Vector3(3.18, 2.85, -0.40))
	sm.box("wood_oak", pc + Vector3(1.2, 0.54, -0.3), Vector3(1.1, 1.04, 3.8), {"col": true})
	sm.box("marble_light", pc + Vector3(1.2, 1.08, -0.3), Vector3(1.24, 0.08, 3.95))
	for pz_i in [-1.2, 0.0, 1.1]:
		sm.cyl("bread", pc + Vector3(1.15, 1.13, float(pz_i)), 0.28, 0.28, 0.03, 12)
		sm.cyl("cm_trap_red", pc + Vector3(1.15, 1.15, float(pz_i)), 0.23, 0.23, 0.02, 12)
		sm.cyl("iron_dark", pc + Vector3(1.15, 2.85, float(pz_i)), 0.02, 0.02, 1.2, 6)
		sm.cyl("ogr_orange", pc + Vector3(1.15, 2.65, float(pz_i)), 0.22, 0.06, 0.22, 10)
		sm.cyl("lamp_warm", pc + Vector3(1.15, 2.60, float(pz_i)), 0.09, 0.09, 0.06, 8)
	# Mensola vini & oli sulla parete di fondo + cartoni pizza pronti
	sm.box("wood_dark", pc + Vector3(3.2, 1.95, -d * 0.5 + 0.34), Vector3(2.2, 0.08, 0.30))
	for wb_i in range(5):
		var wb_mat: String = ["jar_green", "jar_jam", "tin_gold", "jar_green", "tin_red"][wb_i]
		sm.cyl(wb_mat, pc + Vector3(2.4 + float(wb_i) * 0.38, 2.00, -d * 0.5 + 0.34), 0.05, 0.04, 0.26, 8)
	for pb_i in range(3):
		sm.box("pizza_box", pc + Vector3(1.20, 1.14 + float(pb_i) * 0.055, -1.85), Vector3(0.38, 0.048, 0.38))
	sm.cyl("cm_trap_red", pc + Vector3(0.5, 2.65, -d * 0.5 + 0.32), 0.34, 0.34, 0.06, 12)
	sm.box("wall_dark", pc + Vector3(4.7, 2.35, 2.4), Vector3(0.08, 1.25, 1.1))

	VillageProps.add_pizzeria_table_set(sm, pc + Vector3(-1.8, 0.06, -2.5), 0.0)
	VillageProps.add_pizzeria_table_set(sm, pc + Vector3(-1.8, 0.06, 2.5), 0.0)
	sm.cyl("bread", pc + Vector3(-1.8, 0.80, -2.5), 0.28, 0.28, 0.03, 12)
	sm.cyl("bread", pc + Vector3(-1.8, 0.80, 2.5), 0.28, 0.28, 0.03, 12)

	_spawn_shop_trigger(city_root, "CityPizzeriaShop", pc + Vector3(0.5, 1.0, -0.2), "pizzeria_citta", "Pizzeria Metropolitana · Città", Vector3(1.8, 1.8, 3.2))

	# PERSONAGGI DENTRO LA PIZZERIA (Pizzaioli + Clienti con nuove uniformi!)
	_spawn_interior_npc(city_root, "PizzaioloCittaNPC", pc + Vector3(2.25, 0.08, -0.5), -PI * 0.5, {
		"archetype": "chef_mario", "shirt": "uniform_pizza_striped", "apron": "apron_white", "hat": "chef", "hair": "hair_salt"
	}, "Idle")
	_spawn_interior_npc(city_root, "PizzaioloAssistantNPC", pc + Vector3(2.35, 0.08, 1.85), -PI * 0.72, {
		"archetype": "baker_bruno", "shirt": "uniform_pizza_striped", "apron": "apron_white", "hat": "baker", "hair": "hair_brown"
	}, "Talk")
	_spawn_interior_npc(city_root, "PizzaCustomer_0", pc + Vector3(-0.2, 0.08, -0.4), PI * 0.5, {
		"archetype": "male_suit", "shirt": "shirt_navy", "pants": "pants_charcoal", "hair": "hair_dark"
	}, "Talk")
	_spawn_interior_npc(city_root, "PizzaCustomer_1", pc + Vector3(-2.6, 0.08, -1.6), PI, {
		"archetype": "female_bob_vest", "female": true, "shirt": "shirt_coral", "vest": "vest_navy", "hair": "hair_chestnut"
	}, "Idle")

	_add_omni(city_root, pc + Vector3(0.0, 3.3, 0.0), Color(1.0, 0.86, 0.62), 1.35, 10.5)


static func _build_city_cm_trap_and_interior(sm: StyleMesh, city_root: Node3D) -> void:
	# CM Trap (Finto McDonald's): Lato Sud-Est di Corso Metropolitano (center X=14.5, Z=13.0, w=10.2, d=9.0, h=4.3)
	var mc := Vector3(14.5, 0.0, 13.0)
	var w := 10.2
	var d := 9.0
	var h := 4.3
	var wt := 0.26

	sm.box("city_paver", mc + Vector3(-1.4, -0.01, 0.0), Vector3(w + 4.4, 0.08, d + 3.2), {"col": true, "surface": "stone"})
	sm.box("tile_bw", mc + Vector3(0.0, 0.03, 0.0), Vector3(w, 0.10, d), {"col": true, "surface": "tile"})
	sm.box("city_frame_dark", mc + Vector3(0.0, h, 0.0), Vector3(w + 0.4, 0.26, d + 0.4), {"col": true})
	sm.box("cm_trap_yellow", mc + Vector3(0.0, h + 0.20, 0.0), Vector3(w + 0.58, 0.18, d + 0.58))
	# Controsoffitto a doghe in legno caldo e pannelli LED nel fast-food
	for cl_z in [-2.6, 0.0, 2.6]:
		sm.box("wood_oak", mc + Vector3(-0.5, h - 0.16, float(cl_z)), Vector3(w - 1.2, 0.10, 0.34))
		sm.box("led_white", mc + Vector3(-0.5, h - 0.22, float(cl_z)), Vector3(2.4, 0.03, 0.22))

	sm.box("cm_trap_red", mc + Vector3(w * 0.5 - wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d), {"col": true})
	sm.box("cm_trap_red", mc + Vector3(0.0, h * 0.5, -d * 0.5 + wt * 0.5), Vector3(w, h, wt), {"col": true})
	sm.box("cm_trap_red", mc + Vector3(0.0, h * 0.5, d * 0.5 - wt * 0.5), Vector3(w, h, wt), {"col": true})
	# Boiserie inferiore interna color legno rovere & bande giallo oro
	for sz_band in [-d * 0.5 + wt + 0.02, d * 0.5 - wt - 0.02]:
		sm.box("wood_oak", mc + Vector3(0.0, 0.55, float(sz_band)), Vector3(w - 0.4, 1.05, 0.04))
		sm.box("cm_trap_yellow", mc + Vector3(0.0, 2.75, float(sz_band)), Vector3(w - 0.4, 0.24, 0.04))
		sm.box("cm_trap_yellow", mc + Vector3(0.0, 1.12, float(sz_band)), Vector3(w - 0.4, 0.12, 0.05))

	sm.box("cm_trap_red", mc + Vector3(-w * 0.5 + wt * 0.5, h * 0.5, -3.0), Vector3(wt, h, 3.0), {"col": true})
	sm.box("cm_trap_red", mc + Vector3(-w * 0.5 + wt * 0.5, h * 0.5, 3.0), Vector3(wt, h, 3.0), {"col": true})
	sm.box("glass_office_clear", mc + Vector3(-w * 0.5 - 0.02, 1.85, -3.0), Vector3(0.08, 1.8, 2.1))
	sm.box("glass_office_clear", mc + Vector3(-w * 0.5 - 0.02, 1.85, 3.0), Vector3(0.08, 1.8, 2.1))
	# Pensilina d'ingresso dark-frame + Archi Dorati CM Trap sul tetto
	sm.box("city_frame_dark", mc + Vector3(-w * 0.5 - 0.55, 3.35, 0.0), Vector3(1.1, 0.22, 3.8))
	sm.box("cm_trap_yellow", mc + Vector3(-w * 0.5 - 0.18, h + 0.95, -0.95), Vector3(0.24, 1.55, 0.26))
	sm.box("cm_trap_yellow", mc + Vector3(-w * 0.5 - 0.18, h + 0.95, 0.0), Vector3(0.24, 1.35, 0.26))
	sm.box("cm_trap_yellow", mc + Vector3(-w * 0.5 - 0.18, h + 0.95, 0.95), Vector3(0.24, 1.55, 0.26))
	sm.box("cm_trap_yellow", mc + Vector3(-w * 0.5 - 0.18, h + 1.68, -0.48), Vector3(0.24, 0.26, 1.18))
	sm.box("cm_trap_yellow", mc + Vector3(-w * 0.5 - 0.18, h + 1.68, 0.48), Vector3(0.24, 0.26, 1.18))
	# Totem Pylon stradale alto 7.2m CM Trap all'angolo Nord-Ovest del piazzale (X=8.6, Z=8.8)
	var py_p := Vector3(8.6, 0.0, 18.2)
	sm.cyl("city_frame_dark", py_p, 0.22, 0.18, 6.2, 10, {"col": true})
	sm.box("cm_trap_red", py_p + Vector3(0.0, 6.45, 0.0), Vector3(0.45, 1.35, 1.85))
	sm.box("cm_trap_yellow", py_p + Vector3(0.0, 6.50, -0.45), Vector3(0.52, 0.85, 0.16))
	sm.box("cm_trap_yellow", py_p + Vector3(0.0, 6.42, 0.0), Vector3(0.52, 0.72, 0.16))
	sm.box("cm_trap_yellow", py_p + Vector3(0.0, 6.50, 0.45), Vector3(0.52, 0.85, 0.16))
	sm.box("cm_trap_yellow", py_p + Vector3(0.0, 6.90, 0.0), Vector3(0.52, 0.16, 1.06))
	_add_sign(city_root, "🍔 CM TRAP · BURGER & FAST FOOD", mc + Vector3(-w * 0.5 - 0.32, 3.65, 0.0), -PI * 0.5, 22, Color(1.0, 0.92, 0.22))

	sm.box("cm_trap_red", mc + Vector3(1.8, 0.52, 0.0), Vector3(1.1, 1.04, 4.8), {"col": true})
	sm.box("marble_light", mc + Vector3(1.8, 1.06, 0.0), Vector3(1.24, 0.08, 4.95))
	sm.box("cm_trap_yellow", mc + Vector3(1.23, 0.88, 0.0), Vector3(0.04, 0.12, 4.82))
	for pos_z in [-1.1, 1.1]:
		sm.box("gaming_black", mc + Vector3(1.55, 1.28, float(pos_z)), Vector3(0.32, 0.36, 0.42))
		sm.box("screen_cyan", mc + Vector3(1.38, 1.30, float(pos_z)), Vector3(0.03, 0.26, 0.34))
		sm.box("gaming_black", mc + Vector3(2.2, 3.10, float(pos_z)), Vector3(0.14, 0.95, 1.65))
		sm.box("paper_white", mc + Vector3(2.11, 3.10, float(pos_z)), Vector3(0.04, 0.84, 1.52))
		sm.box("cm_trap_yellow", mc + Vector3(2.09, 3.12, float(pos_z) - 0.35), Vector3(0.03, 0.36, 0.42))
		sm.box("cm_trap_red", mc + Vector3(2.09, 3.12, float(pos_z) + 0.35), Vector3(0.03, 0.36, 0.42))
	sm.box("stainless_steel", mc + Vector3(3.6, 1.35, -1.5), Vector3(0.85, 1.4, 1.6), {"col": true})
	sm.box("cm_trap_red", mc + Vector3(3.15, 1.82, -1.5), Vector3(0.08, 0.32, 1.45))
	sm.box("cm_trap_yellow", mc + Vector3(3.6, 1.35, 1.2), Vector3(0.85, 1.5, 1.4), {"col": true})
	sm.box("cm_trap_yellow", mc + Vector3(0.5, 2.15, d * 0.5 - 0.32), Vector3(0.85, 1.10, 0.05))
	sm.box("cm_trap_red", mc + Vector3(2.0, 2.15, d * 0.5 - 0.32), Vector3(0.85, 1.10, 0.05))

	for bz in [-2.6, 2.6]:
		sm.box("formica_yellow", mc + Vector3(-1.6, 0.74, float(bz)), Vector3(1.35, 0.07, 0.92), {"col": true})
		sm.cyl("iron_dark", mc + Vector3(-1.6, 0.04, float(bz)), 0.12, 0.10, 0.68, 8)
		# Vassoio con burger & bibita sui tavoli dei clienti
		sm.box("scooter_red", mc + Vector3(-1.6, 0.785, float(bz)), Vector3(0.42, 0.02, 0.32))
		sm.cyl("bread", mc + Vector3(-1.68, 0.80, float(bz)), 0.09, 0.09, 0.07, 10)
		sm.cyl("paper_white", mc + Vector3(-1.48, 0.80, float(bz) + 0.06), 0.05, 0.04, 0.14, 8)
		# Lampada pendente sopra ogni booth
		sm.cyl("iron_dark", mc + Vector3(-1.6, 2.95, float(bz)), 0.02, 0.02, 1.1, 6)
		sm.cyl("scooter_red", mc + Vector3(-1.6, 2.75, float(bz)), 0.24, 0.08, 0.22, 10)
		sm.cyl("lamp_warm", mc + Vector3(-1.6, 2.70, float(bz)), 0.10, 0.10, 0.05, 8)
		for bx_off in [-0.95, 0.95]:
			sm.box("sofa_red", mc + Vector3(-1.6 + float(bx_off), 0.42, float(bz)), Vector3(0.52, 0.44, 0.96), {"col": true})
			sm.box("sofa_red", mc + Vector3(-1.6 + float(bx_off) * 1.18, 0.78, float(bz)), Vector3(0.16, 0.55, 0.96))

	_spawn_shop_trigger(city_root, "CMTrapShop", mc + Vector3(1.1, 1.0, 0.0), "cm_trap", "CM Trap · Burger & Fast Food", Vector3(1.8, 1.8, 3.8))

	# PERSONAGGI DENTRO CM TRAP (Cassiere, Cuoco & 2 Clienti con nuove uniformi!)
	_spawn_interior_npc(city_root, "CMTrapCashierNPC", mc + Vector3(2.75, 0.08, -1.05), -PI * 0.5, {
		"archetype": "baker_bruno", "shirt": "uniform_cm_red", "apron": "shirt_gold", "pants": "pants_charcoal", "hat": "baker", "hair": "hair_brown"
	}, "Idle")
	_spawn_interior_npc(city_root, "CMTrapCookNPC", mc + Vector3(2.85, 0.08, 1.25), -PI * 0.65, {
		"archetype": "female_ponytail_apron", "female": true, "shirt": "uniform_cm_red", "apron": "apron_white", "pants": "pants_charcoal", "hair": "hair_blonde"
	}, "Idle")
	_spawn_interior_npc(city_root, "CMTrapCustomer_0", mc + Vector3(0.35, 0.08, -0.95), PI * 0.5, {
		"archetype": "male_hoodie", "shirt": "hoodie_teal", "pants": "denim", "hair": "hair_brown"
	}, "Talk")
	_spawn_interior_npc(city_root, "CMTrapCustomer_1", mc + Vector3(-2.4, 0.08, 0.65), 0.0, {
		"archetype": "male_suit", "shirt": "shirt_white", "pants": "pants_navy", "hair": "hair_chestnut"
	}, "Idle")

	_add_omni(city_root, mc + Vector3(0.0, 3.4, 0.0), Color(1.0, 0.92, 0.72), 1.35, 10.5)


static func _build_city_apartment_and_interior(sm: StyleMesh, city_root: Node3D) -> void:
	# ALLOGGIO ALTO 24.5m "RESIDENZA DIREZIONALE" (X = +26.5, Z = -15.5 | X: +20.5..+32.5, Z: -21.5..-9.5)
	# Torre Terracotta a 6 piani con rivestimento PBR terracotta_panel, Atrio Ascensore al Piano Terra + Loft Completo al 5° Piano (Y = 12.00)!
	var ac := Vector3(26.5, 0.0, -15.5)
	var w := 12.0
	var d := 12.0

	sm.box("marble_light", ac + Vector3(0.0, 0.04, 0.0), Vector3(w, 0.10, d), {"col": true, "surface": "tile"})
	sm.box("city_paver", ac + Vector3(0.0, -0.01, 2.2), Vector3(w + 3.2, 0.08, d + 4.4), {"col": true, "surface": "stone"})

	# --- PIANO TERRA ATRIO RESIDENZA (Y = 0.0 .. 4.0, ingresso aperto Sud Z = -9.5, X = +24.8..+28.2) ---
	sm.box("plaster_studio", ac + Vector3(0.0, 4.10, 0.0), Vector3(w, 0.30, d), {"col": true})
	sm.box("plaster_terracotta_tall", ac + Vector3(0.0, 2.0, -6.0), Vector3(w, 4.0, 0.35), {"col": true})
	sm.box("plaster_terracotta_tall", ac + Vector3(-6.0, 2.0, 0.0), Vector3(0.35, 4.0, d), {"col": true})
	sm.box("plaster_terracotta_tall", ac + Vector3(6.0, 2.0, 0.0), Vector3(0.35, 4.0, d), {"col": true})
	sm.box("plaster_terracotta_tall", Vector3(22.65, 2.0, -9.5), Vector3(4.3, 4.0, 0.35), {"col": true})
	sm.box("plaster_terracotta_tall", Vector3(30.35, 2.0, -9.5), Vector3(4.3, 4.0, 0.35), {"col": true})
	sm.box("plaster_terracotta_tall", Vector3(26.5, 3.55, -9.5), Vector3(3.4, 0.9, 0.35), {"col": true})
	sm.box("city_frame_dark", Vector3(26.5, 3.35, -8.75), Vector3(4.2, 0.18, 1.55))
	sm.box("lamp_warm", Vector3(26.5, 3.24, -8.75), Vector3(3.2, 0.03, 1.1))
	sm.box("glass_office_clear", Vector3(22.65, 1.9, -9.5), Vector3(3.2, 2.4, 0.10))
	sm.box("glass_office_clear", Vector3(30.35, 1.9, -9.5), Vector3(3.2, 2.4, 0.10))

	# Arredo Atrio: Portineria, Casellario Postale, Tappeto in Marmo & Ascensore 3D sulla parete Est (X = 31.55, Z = -14.5)
	sm.box("marble_dark", Vector3(26.5, 0.092, -14.5), Vector3(5.4, 0.008, 4.6))
	# Bancone Portineria (lato Ovest) + lampade calde a parete
	sm.box("wood_oak", Vector3(22.4, 0.54, -15.4), Vector3(1.1, 1.02, 2.8), {"col": true})
	sm.box("marble_light", Vector3(22.4, 1.08, -15.4), Vector3(1.22, 0.07, 2.92))
	sm.box("gaming_black", Vector3(22.3, 1.32, -15.2), Vector3(0.06, 0.34, 0.52))
	sm.box("screen_cyan", Vector3(22.34, 1.32, -15.2), Vector3(0.03, 0.28, 0.46))
	sm.box("brass", Vector3(22.3, 1.15, -16.2), Vector3(0.14, 0.14, 0.14))
	# Casellario postale condominiale in acciaio & ottone sulla parete Nord
	sm.box("stainless_steel", Vector3(26.5, 1.55, -21.15), Vector3(2.8, 1.25, 0.16), {"col": true})
	for mb_i in range(5):
		sm.box("brass", Vector3(25.4 + float(mb_i) * 0.55, 1.65, -21.05), Vector3(0.42, 0.24, 0.03))
		sm.box("brass", Vector3(25.4 + float(mb_i) * 0.55, 1.30, -21.05), Vector3(0.42, 0.24, 0.03))
	# Divano attesa & tavolino
	sm.box("sofa_teal", Vector3(24.2, 0.42, -18.8), Vector3(2.4, 0.62, 0.85), {"col": true})
	sm.box("sofa_teal", Vector3(24.2, 0.78, -19.15), Vector3(2.4, 0.46, 0.22))
	sm.box("wood_oak", Vector3(24.2, 0.28, -17.4), Vector3(1.2, 0.36, 0.62), {"col": true})
	sm.box("terracotta", Vector3(22.0, 0.42, -11.5), Vector3(0.55, 0.60, 0.55))
	sm.foliage_cluster("leaves_canopy", Vector3(22.0, 1.15, -11.5), 0.52, 91, 6)
	# Vero Ascensore 3D Piano Terra (cabina illuminata, porte scorrevoli, bottoniera, display)
	_add_elevator_core(sm, city_root, "ApartmentElevatorCore_Ground", Vector3(31.55, 0.08, -14.5), Vector3(-1.0, 0.0, 0.0), "T", "lamp_warm")
	_add_sign(city_root, "🏠 RESIDENZA DIREZIONALE · ALLOGGIO ALTO (5° PIANO)\n[E] PRENDI ASCENSORE", Vector3(26.5, 3.55, -9.2), 0.0, 15, Color(0.98, 0.88, 0.65))
	_add_sign(city_root, "🛗 ASCENSORE\n[E] Sali al Loft (5° Piano)", Vector3(30.35, 2.75, -14.5), -PI * 0.5, 13, Color(0.98, 0.90, 0.68))

	_spawn_tech_ops_interactable(city_root, "CityApartmentElevator_Up", Vector3(29.8, 1.15, -14.5), {
		"station_type": "city_apartment_elevator",
		"node_id": "up",
		"station_title": "Ascensore Residenza → Sali al 5° Piano Alto"
	}, Vector3(1.6, 2.2, 2.0), true)

	# Pilastri angolari in acciaio antracite lungo tutta l'altezza della torre (Y = 0..24.8m)
	for cx_p in [20.55, 32.45]:
		for cz_p in [-21.45, -9.55]:
			sm.box("city_frame_dark", Vector3(float(cx_p), 12.4, float(cz_p)), Vector3(0.36, 24.8, 0.36))

	# Piani intermedi solidi (Y: 4.0 .. 11.67) con bande terracotta, nastri vetrati caldi & balconcini
	for fy in [5.2, 8.5]:
		sm.box("plaster_terracotta_tall", Vector3(26.5, fy, -15.5), Vector3(12.0, 1.3, 12.0), {"col": true})
		sm.box("city_glass_warm", Vector3(26.5, fy + 1.85, -15.5), Vector3(12.08, 2.2, 12.08))
		sm.box("curb_stone", Vector3(26.5, fy + 3.05, -15.5), Vector3(12.24, 0.24, 12.24))

	# --- 5° PIANO ALTO: MINI ALLOGGIO LOFT COMPLETO (Y = 12.00 .. 16.30) ---
	sm.box("wood_parquet", Vector3(26.5, 11.90, -15.5), Vector3(12.0, 0.20, 12.0), {"col": true, "surface": "wood"})
	sm.box("concrete_light", Vector3(26.5, 16.35, -15.5), Vector3(12.2, 0.25, 12.2), {"col": true})
	# Plafoniere calde a soffitto nel Loft
	for l_x in [23.8, 28.5]:
		for l_z in [-18.2, -13.2]:
			sm.box("city_frame_dark", Vector3(float(l_x), 16.20, float(l_z)), Vector3(1.1, 0.05, 1.1))
			sm.box("lamp_warm", Vector3(float(l_x), 16.17, float(l_z)), Vector3(0.92, 0.03, 0.92))

	sm.box("plaster_studio", Vector3(26.5, 14.15, -21.4), Vector3(12.0, 4.2, 0.25), {"col": true})
	sm.box("plaster_studio", Vector3(32.4, 14.15, -15.5), Vector3(0.25, 4.2, 12.0), {"col": true})
	# Parete attrezzata a doghe in noce dietro la TV e la testata del letto
	for sl_x in range(21, 31):
		sm.box("wardrobe_walnut", Vector3(float(sl_x) + 0.4, 14.15, -21.24), Vector3(0.18, 4.0, 0.05))
	sm.box("paper_white", Vector3(26.5, 12.08, -21.24), Vector3(11.6, 0.14, 0.06))
	sm.box("paper_white", Vector3(32.24, 12.08, -15.5), Vector3(0.06, 0.14, 11.6))
	sm.box("gaming_black", Vector3(24.6, 14.25, -21.21), Vector3(0.84, 1.10, 0.03))
	sm.box("poster_orange", Vector3(24.6, 14.25, -21.19), Vector3(0.74, 1.00, 0.03))
	sm.box("gaming_black", Vector3(25.7, 14.25, -21.21), Vector3(0.84, 1.10, 0.03))
	sm.box("screen_cyan", Vector3(25.7, 14.25, -21.19), Vector3(0.74, 1.00, 0.03))
	sm.box("city_frame_dark", Vector3(26.5, 12.50, -9.6), Vector3(12.0, 1.0, 0.24), {"col": true})
	sm.box("glass_office_clear", Vector3(26.5, 14.45, -9.6), Vector3(11.8, 3.1, 0.08))
	sm.box("city_frame_dark", Vector3(20.6, 12.50, -15.5), Vector3(0.24, 1.0, 12.0), {"col": true})
	sm.box("glass_office_clear", Vector3(20.6, 14.45, -15.5), Vector3(0.08, 3.1, 11.8))
	for mz in [-18.5, -15.5, -12.5]:
		sm.box("city_frame_dark", Vector3(20.6, 14.2, mz), Vector3(0.22, 4.2, 0.20))
	for mx in [23.5, 26.5, 29.5]:
		sm.box("city_frame_dark", Vector3(mx, 14.2, -9.6), Vector3(0.20, 4.2, 0.22))

	# Zona Notte (Nord-Ovest Loft): Letto matrimoniale con testiera, comodini con abat-jour calde, tappeto blu & Armadio in noce
	sm.box("rug_blue", Vector3(25.6, 12.015, -17.3), Vector3(6.2, 0.025, 4.8))
	sm.box("wood_oak", Vector3(22.9, 12.22, -19.2), Vector3(2.4, 0.36, 2.2), {"col": true})
	sm.box("wardrobe_walnut", Vector3(22.9, 12.85, -20.25), Vector3(2.46, 0.95, 0.14))
	sm.box("paper_white", Vector3(22.9, 12.48, -19.2), Vector3(2.2, 0.22, 2.0))
	sm.box("campus_blue", Vector3(22.9, 12.56, -18.55), Vector3(2.22, 0.10, 0.90))
	sm.box("sofa_cushion_beige", Vector3(22.35, 12.66, -19.85), Vector3(0.68, 0.16, 0.42))
	sm.box("sofa_cushion_beige", Vector3(23.45, 12.66, -19.85), Vector3(0.68, 0.16, 0.42))
	for ns_x in [21.35, 24.45]:
		sm.box("wardrobe_walnut", Vector3(float(ns_x), 12.26, -19.95), Vector3(0.52, 0.48, 0.48), {"col": true})
		sm.cyl("brass", Vector3(float(ns_x), 12.50, -19.95), 0.05, 0.04, 0.18, 8)
		sm.cyl("lamp_warm", Vector3(float(ns_x), 12.66, -19.95), 0.14, 0.10, 0.18, 10)
	sm.box("wardrobe_walnut", Vector3(21.3, 13.25, -14.8), Vector3(0.90, 2.40, 2.1), {"col": true})
	sm.box("brass", Vector3(21.77, 13.25, -14.65), Vector3(0.03, 0.45, 0.03))
	sm.box("brass", Vector3(21.77, 13.25, -14.95), Vector3(0.03, 0.45, 0.03))
	sm.box("terracotta", Vector3(21.4, 12.35, -10.9), Vector3(0.52, 0.56, 0.52))
	sm.foliage_cluster("leaves_canopy", Vector3(21.4, 13.05, -10.9), 0.50, 92, 6)

	var bed_sb := StaticBody3D.new()
	bed_sb.name = "CityApartmentBed"
	bed_sb.position = Vector3(22.9, 12.60, -19.0)
	bed_sb.set_script(REST_SCRIPT)
	var b_cs := CollisionShape3D.new()
	var b_box := BoxShape3D.new()
	b_box.size = Vector3(2.4, 1.0, 2.2)
	b_cs.shape = b_box
	bed_sb.add_child(b_cs)
	city_root.add_child(bed_sb)
	_add_sign(city_root, "🛏 LETTO LOFT\n[E] Riposa fino al Mattino", Vector3(22.9, 13.55, -19.0), 0.0, 12, Color(0.75, 0.90, 1.0))

	# Zona Living, Libreria & Studio Panoramico (Sud-Ovest)
	sm.box("wardrobe_walnut", Vector3(27.5, 12.28, -20.6), Vector3(2.6, 0.52, 0.65), {"col": true})
	sm.box("gaming_black", Vector3(27.5, 13.20, -21.1), Vector3(1.95, 1.10, 0.08))
	sm.box("screen_cyan", Vector3(27.5, 13.20, -21.05), Vector3(1.82, 0.98, 0.02))
	# Libreria design accanto al mobile TV
	sm.box("wardrobe_walnut", Vector3(29.7, 13.15, -20.85), Vector3(1.2, 2.2, 0.42), {"col": true})
	for bk_y in [12.55, 13.10, 13.65]:
		sm.box("cm_trap_red", Vector3(29.35, float(bk_y), -20.82), Vector3(0.18, 0.24, 0.24))
		sm.box("campus_blue", Vector3(29.60, float(bk_y), -20.82), Vector3(0.18, 0.26, 0.24))
		sm.box("wheat_gold", Vector3(29.88, float(bk_y), -20.82), Vector3(0.20, 0.22, 0.24))
	sm.box("sofa_red", Vector3(27.2, 12.36, -15.8), Vector3(2.5, 0.62, 1.05), {"col": true})
	sm.box("sofa_red", Vector3(27.2, 12.78, -15.38), Vector3(2.5, 0.56, 0.24))
	sm.box("sofa_cushion_beige", Vector3(26.5, 12.76, -15.85), Vector3(0.52, 0.36, 0.24))
	sm.box("sofa_cushion_beige", Vector3(27.9, 12.76, -15.85), Vector3(0.52, 0.36, 0.24))
	sm.cyl("pouf_green", Vector3(25.1, 12.06, -16.8), 0.42, 0.38, 0.44, 12)
	sm.box("wood_oak", Vector3(27.2, 12.24, -17.8), Vector3(1.2, 0.42, 0.72), {"col": true})
	sm.box("paper_white", Vector3(27.0, 12.48, -17.8), Vector3(0.32, 0.04, 0.24))
	sm.cyl("brass", Vector3(28.7, 12.02, -15.8), 0.18, 0.04, 1.65, 8)
	sm.cyl("lamp_warm", Vector3(28.7, 13.65, -15.8), 0.24, 0.16, 0.26, 10)

	# Cucina attrezzata (Nord-Est): basi in noce, top marmo, lavello, piano induzione, pensili, macchina caffè & Frigo
	sm.box("wardrobe_walnut", Vector3(31.4, 12.46, -19.8), Vector3(0.85, 0.88, 1.95), {"col": true})
	sm.box("marble_light", Vector3(31.4, 12.92, -19.8), Vector3(0.92, 0.06, 2.02))
	sm.box("gaming_black", Vector3(31.4, 12.96, -19.35), Vector3(0.52, 0.02, 0.68))
	sm.box("stainless_steel", Vector3(31.4, 12.96, -20.30), Vector3(0.46, 0.03, 0.52))
	sm.box("wardrobe_walnut", Vector3(31.7, 14.35, -19.6), Vector3(0.45, 0.80, 2.2))
	sm.box("led_white", Vector3(31.6, 13.92, -19.6), Vector3(0.18, 0.02, 1.9))
	sm.box("scooter_red", Vector3(31.35, 13.10, -19.9), Vector3(0.28, 0.32, 0.26))

	# Scrivania PC panoramica spostata nell'angolo Sud-Ovest (lontano dalla porta dell'ascensore Est)
	sm.box("wood_oak", Vector3(23.2, 12.40, -11.4), Vector3(1.9, 0.76, 0.95), {"col": true})
	sm.box("sofa_red", Vector3(23.2, 12.44, -12.45), Vector3(0.58, 0.84, 0.58))
	sm.box("gaming_black", Vector3(23.2, 13.10, -11.15), Vector3(0.80, 0.46, 0.08))
	sm.box("screen_cyan", Vector3(23.2, 13.10, -11.20), Vector3(0.72, 0.38, 0.04))

	VillageProps.add_fridge(sm, Vector3(31.4, 12.04, -18.2), -PI * 0.5)
	var fridge_sb := StaticBody3D.new()
	fridge_sb.name = "CityApartmentFridge"
	fridge_sb.position = Vector3(31.4, 12.95, -18.2)
	fridge_sb.set_script(FRIDGE_SCRIPT)
	var f_cs := CollisionShape3D.new()
	var f_box := BoxShape3D.new()
	f_box.size = Vector3(1.4, 2.0, 1.4)
	f_cs.shape = f_box
	fridge_sb.add_child(f_cs)
	city_root.add_child(fridge_sb)

	# Vero Ascensore 3D Discesa (5° piano, parete Est X = 31.55, Z = -14.5, di fronte alla zona living)
	_add_elevator_core(sm, city_root, "ApartmentElevatorCore_Upper", Vector3(31.55, 12.02, -14.5), Vector3(-1.0, 0.0, 0.0), "5", "lamp_warm")
	_add_sign(city_root, "🛗 ASCENSORE DISCESA\n[E] Piano Strada", Vector3(30.35, 14.70, -14.5), -PI * 0.5, 13, Color(0.98, 0.90, 0.68))

	_spawn_tech_ops_interactable(city_root, "CityApartmentElevator_Down", Vector3(29.8, 13.10, -14.5), {
		"station_type": "city_apartment_elevator",
		"node_id": "down",
		"station_title": "Ascensore Residenza → Scendi al Piano Strada"
	}, Vector3(1.6, 2.2, 1.8), true)

	# Piani alti sopra il Loft (Y: 16.4 .. 24.8m — totale 25.5m Torre Terracotta con coronamento illuminato)
	for fy_hi in [18.0, 21.6]:
		sm.box("plaster_terracotta_tall", Vector3(26.5, fy_hi, -15.5), Vector3(12.0, 1.3, 12.0))
		sm.box("city_glass_warm", Vector3(26.5, fy_hi + 1.85, -15.5), Vector3(12.08, 2.2, 12.08))
		sm.box("curb_stone", Vector3(26.5, fy_hi + 3.05, -15.5), Vector3(12.24, 0.24, 12.24))
	sm.box("plaster_terracotta_tall", Vector3(26.5, 24.4, -15.5), Vector3(12.4, 0.85, 12.4))
	sm.box("lamp_warm", Vector3(26.5, 24.95, -15.5), Vector3(11.6, 0.20, 11.6))
	sm.box("city_frame_dark", Vector3(24.5, 25.4, -17.0), Vector3(3.2, 1.2, 3.0))

	_add_omni(city_root, Vector3(26.5, 3.0, -13.5), Color(1.0, 0.88, 0.65), 0.85, 11.0, "night_lamps")
	_add_omni(city_root, Vector3(26.5, 15.2, -15.5), Color(1.0, 0.90, 0.70), 1.25, 13.0, "night_lamps")


static func _build_city_motoshop_and_scooter(sm: StyleMesh, city_root: Node3D) -> void:
	# CONCESSIONARIA MOTOSHOP GT (SW Block: X = -15.75, Z = +14.5 | X: -22.0..-9.5, Z: +8.5..+20.5)
	# Vetrina & Baia d'Uscita aperta a EST verso Corso Metropolitano (Z = +11.2..+17.8) — ZERO cerchio ciano e ZERO omino sopra!
	sm.box("carbon_matte", Vector3(-15.75, 0.05, 14.5), Vector3(12.5, 0.12, 12.0), {"col": true, "surface": "stone"})
	sm.box("scooter_black", Vector3(-15.75, 5.4, 14.5), Vector3(12.9, 0.45, 12.4), {"col": true})
	sm.box("cm_trap_red", Vector3(-9.3, 5.25, 14.5), Vector3(0.26, 0.26, 12.5))
	sm.box("cm_trap_red", Vector3(-15.75, 5.25, 8.35), Vector3(12.6, 0.26, 0.26))
	for ml_z in [11.5, 14.5, 17.5]:
		sm.box("led_white", Vector3(-15.5, 5.14, float(ml_z)), Vector3(6.8, 0.04, 0.32))

	sm.box("carbon_matte", Vector3(-15.75, 2.7, 20.5), Vector3(12.5, 5.2, 0.35), {"col": true})
	sm.box("carbon_matte", Vector3(-22.0, 2.7, 14.5), Vector3(0.35, 5.2, 12.0), {"col": true})
	sm.box("carbon_matte", Vector3(-15.75, 1.1, 8.5), Vector3(12.5, 2.0, 0.35), {"col": true})
	sm.box("glass_office_clear", Vector3(-15.75, 3.6, 8.5), Vector3(10.8, 2.8, 0.12))
	sm.box("carbon_matte", Vector3(-15.75, 5.0, 8.5), Vector3(12.5, 0.5, 0.35))
	sm.box("carbon_matte", Vector3(-9.5, 2.7, 9.85), Vector3(0.35, 5.2, 2.7), {"col": true})
	sm.box("carbon_matte", Vector3(-9.5, 2.7, 19.15), Vector3(0.35, 5.2, 2.7), {"col": true})
	sm.box("carbon_matte", Vector3(-9.5, 4.25, 14.5), Vector3(0.35, 2.1, 6.6), {"col": true})

	# Bancone vendite, parete caschi/accessori racing, schermo telemetria GT e pedana showroom a filo (top Y=0.12!)
	sm.box("wood_oak", Vector3(-18.6, 0.56, 17.6), Vector3(3.2, 1.00, 0.85), {"col": true})
	sm.box("cm_trap_red", Vector3(-18.6, 1.10, 17.6), Vector3(3.3, 0.08, 0.90))
	sm.box("gaming_black", Vector3(-18.0, 1.32, 17.6), Vector3(0.52, 0.34, 0.05))
	sm.box("screen_cyan", Vector3(-18.0, 1.32, 17.56), Vector3(0.46, 0.28, 0.02))
	sm.box("carbon_matte", Vector3(-20.4, 1.25, 11.2), Vector3(0.75, 2.2, 3.4), {"col": true})
	sm.box("cm_trap_red", Vector3(-20.1, 1.45, 10.6), Vector3(0.35, 0.35, 0.35))
	sm.box("safety_yellow", Vector3(-20.1, 1.45, 11.6), Vector3(0.35, 0.35, 0.35))
	sm.box("scooter_black", Vector3(-20.1, 1.95, 11.1), Vector3(0.36, 0.34, 0.36))
	sm.box("gaming_black", Vector3(-15.8, 2.55, 20.25), Vector3(3.6, 1.65, 0.08))
	sm.box("poster_orange", Vector3(-15.8, 2.55, 20.20), Vector3(3.3, 1.42, 0.03))
	for tr_i in range(3):
		sm.cyl("tire", Vector3(-13.2 + float(tr_i) * 0.85, 0.42, 19.6), 0.32, 0.32, 0.22, 12)
	sm.box("chrome_exhaust", Vector3(-10.8, 0.09, 14.5), Vector3(2.8, 0.06, 1.9))
	sm.box("city_paver", Vector3(-9.0, 0.03, 14.5), Vector3(1.8, 0.10, 7.4), {"col": true, "surface": "stone"})

	_add_sign(city_root, "🏍 MOTOSHOP GT · CONCESSIONARIA\nSCOOTER NERO GT € 15.000", Vector3(-9.15, 3.55, 14.5), -PI * 0.5, 17, Color(1.0, 0.38, 0.32))

	_spawn_tech_ops_interactable(city_root, "MotoDealerNPC", Vector3(-17.8, 0.12, 16.3), {
		"station_type": "moto_dealer",
		"node_id": "diego",
		"station_title": "Diego · Concessionaria MotoShop GT"
	}, Vector3(1.5, 2.1, 1.5), true)
	var m_npc := city_root.get_node_or_null("MotoDealerNPC") as Node3D
	if m_npc:
		VillageCharacters.build(m_npc, {
			"archetype": "male_tech_vest", "shirt": "uniform_moto_leather", "vest": "vest_carbon",
			"pants": "pants_dark_grey", "hair": "hair_dark"
		})

	# SCOOTER NERO GT dentro la baia aperta MotoShop GT (poggiato esattamente a Y=0.12 sulla pedana, mai a mezz'aria!)
	var sc_station := _spawn_tech_ops_interactable(city_root, "ScooterStation_City", Vector3(-10.8, 0.12, 14.5), {
		"station_type": "vehicle",
		"vehicle_id": "scooter",
		"station_title": "Scooter Nero GT Città (€ 15.000)"
	}, Vector3(2.1, 1.8, 1.4), false)
	var sc_cs := sc_station.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if sc_cs == null and sc_station.get_child_count() > 0 and sc_station.get_child(0) is CollisionShape3D:
		sc_cs = sc_station.get_child(0) as CollisionShape3D
	if sc_cs:
		sc_cs.position = Vector3(0.0, 0.80, 0.0)
	var sc_vis := Node3D.new()
	sc_vis.name = "VisualRoot"
	sc_vis.rotation.y = PI * 0.5
	VillageProps.add_black_scooter(sc_vis)
	sc_station.add_child(sc_vis)
	_add_sign(city_root, "🛵 SCOOTER NERO GT (€ 15.000)\n[E] Acquista o Guida (No salto · Usa benzina)", Vector3(-10.8, 1.95, 14.5), -PI * 0.5, 14, Color(0.92, 0.94, 0.98))

	_add_omni(city_root, Vector3(-15.5, 3.6, 14.5), Color(1.0, 0.94, 0.88), 1.05, 14.0, "night_lamps")


static func _build_city_gas_station_and_seven_eleven(sm: StyleMesh, city_root: Node3D) -> void:
	# PIAZZALE BENZINAIO TO-OIL 24h (X: +44.0..+58.0, Z: +5.0..+21.0) + MARKET TO-SEVEN (7/11) A DESTRA (X: +58.0..+69.0)
	sm.box("asphalt_city", Vector3(51.0, -0.022, 13.0), Vector3(14.5, 0.10, 16.0), {"col": true, "surface": "asphalt"})
	sm.box("curb_stone", Vector3(50.5, 0.08, 10.2), Vector3(2.6, 0.16, 1.25), {"col": true})
	sm.box("curb_stone", Vector3(50.5, 0.08, 15.8), Vector3(2.6, 0.16, 1.25), {"col": true})
	# Dissuasori gialli di protezione alle estremità delle isole carburante
	for bz_isl in [10.2, 15.8]:
		for bx_isl in [49.35, 51.65]:
			sm.cyl("safety_yellow", Vector3(float(bx_isl), 0.14, float(bz_isl)), 0.08, 0.08, 0.72, 8)

	# Pensilina Benzinaio con plafoniere LED incassate + Totem Prezzi stradale
	sm.box("paper_white", Vector3(50.5, 4.7, 13.0), Vector3(9.6, 0.42, 12.6), {"col": true})
	sm.box("fuel_green", Vector3(50.5, 4.88, 13.0), Vector3(9.8, 0.28, 12.8))
	sm.box("seven_orange", Vector3(50.5, 4.66, 13.0), Vector3(9.75, 0.12, 12.75))
	for cl_z in [10.2, 15.8]:
		sm.box("led_white", Vector3(50.5, 4.47, float(cl_z)), Vector3(4.2, 0.04, 0.85))
	for pz in [8.5, 17.5]:
		sm.cyl("chrome_exhaust", Vector3(50.5, 0.06, pz), 0.24, 0.24, 4.5, 10)
	# Totem Prezzi Carburante TO-Oil 24h a bordo piazzale (X=45.6, Z=6.8)
	sm.box("fuel_green", Vector3(45.6, 2.25, 6.8), Vector3(0.38, 4.3, 1.35), {"col": true})
	sm.box("seven_orange", Vector3(45.6, 4.15, 6.8), Vector3(0.42, 0.48, 1.42))
	sm.box("gaming_black", Vector3(45.40, 2.65, 6.8), Vector3(0.05, 1.45, 1.05))
	sm.box("screen_cyan", Vector3(45.37, 2.95, 6.8), Vector3(0.03, 0.42, 0.88))
	sm.box("lamp_warm", Vector3(45.37, 2.30, 6.8), Vector3(0.03, 0.42, 0.88))
	_add_sign(city_root, "⛽ TO-OIL 24h · BENZINA € 1.90/L\nFai Rifornimento & Paga dentro al 7/11 entro 2:00", Vector3(45.5, 4.85, 13.0), PI * 0.5, 15, Color(0.52, 1.0, 0.65))

	for p_idx in [1, 2]:
		var pz: float = 10.2 if p_idx == 1 else 15.8
		var pid: String = "pump_%d" % p_idx
		var pump_sb := _spawn_tech_ops_interactable(city_root, "FuelPump_%d" % p_idx, Vector3(50.5, 0.95, pz), {
			"station_type": "fuel_pump",
			"node_id": pid,
			"station_title": "Pompa Carburante TO-Oil #%d" % p_idx
		}, Vector3(1.4, 1.9, 1.4), true)
		var pvis := Node3D.new()
		pvis.name = "VisualRoot"
		var psm := StyleMesh.new()
		psm.box("paper_white", Vector3(0.0, -0.05, 0.0), Vector3(0.76, 1.58, 0.52))
		psm.box("fuel_green", Vector3(0.0, 0.52, 0.0), Vector3(0.80, 0.48, 0.56))
		psm.box("screen_cyan", Vector3(0.0, 0.15, 0.0), Vector3(0.81, 0.34, 0.36))
		var pmi := MeshInstance3D.new()
		pmi.mesh = psm.to_mesh(Callable(VillageMaterials, "mat"))
		pvis.add_child(pmi)
		var hol := Node3D.new()
		hol.name = "HolsteredNozzle"
		var hsm := StyleMesh.new()
		hsm.box("fuel_green", Vector3(-0.46, 0.0, 0.0), Vector3(0.10, 0.24, 0.12))
		hsm.box("chrome_exhaust", Vector3(-0.46, 0.18, 0.10), Vector3(0.05, 0.05, 0.24))
		var hmi := MeshInstance3D.new()
		hmi.mesh = hsm.to_mesh(Callable(VillageMaterials, "mat"))
		hol.add_child(hmi)
		pvis.add_child(hol)
		pump_sb.add_child(pvis)

	# NEGOZIO TO-SEVEN 24h (7/11 Market & Cassa Carburante, X: +58.0..+69.0, Z: +6.5..+19.5)
	sm.box("floor_tile", Vector3(63.5, 0.05, 13.0), Vector3(11.0, 0.12, 13.0), {"col": true, "surface": "tile"})
	sm.box("paper_white", Vector3(63.5, 5.1, 13.0), Vector3(11.4, 0.35, 13.4), {"col": true})
	sm.box("seven_orange", Vector3(63.5, 4.90, 13.0), Vector3(11.55, 0.20, 13.55))
	sm.box("seven_green", Vector3(63.5, 4.68, 13.0), Vector3(11.55, 0.22, 13.55))
	sm.box("seven_red", Vector3(63.5, 4.46, 13.0), Vector3(11.55, 0.20, 13.55))
	for s_lz in [9.5, 13.0, 16.5]:
		sm.box("led_white", Vector3(63.5, 4.88, float(s_lz)), Vector3(6.8, 0.04, 0.36))

	sm.box("concrete_light", Vector3(63.5, 2.5, 6.5), Vector3(11.0, 4.8, 0.35), {"col": true})
	sm.box("concrete_light", Vector3(63.5, 2.5, 19.5), Vector3(11.0, 4.8, 0.35), {"col": true})
	sm.box("concrete_light", Vector3(69.0, 2.5, 13.0), Vector3(0.35, 4.8, 13.0), {"col": true})
	sm.box("concrete_light", Vector3(58.0, 1.0, 8.9), Vector3(0.35, 1.8, 4.8), {"col": true})
	sm.box("concrete_light", Vector3(58.0, 1.0, 17.1), Vector3(0.35, 1.8, 4.8), {"col": true})
	sm.box("glass_office_clear", Vector3(58.0, 3.0, 8.9), Vector3(0.10, 2.4, 4.5))
	sm.box("glass_office_clear", Vector3(58.0, 3.0, 17.1), Vector3(0.10, 2.4, 4.5))
	sm.box("concrete_light", Vector3(58.0, 4.1, 13.0), Vector3(0.35, 1.8, 3.4), {"col": true})

	# Frigoriferi bevande illuminati, scaffali alimentari riforniti e banco cassa 7/11
	sm.box("stainless_steel", Vector3(68.2, 1.35, 15.8), Vector3(0.8, 2.4, 5.2), {"col": true})
	sm.box("screen_cyan", Vector3(67.78, 1.35, 15.8), Vector3(0.04, 2.0, 4.7))
	sm.box("glass_office_clear", Vector3(67.7, 1.35, 15.8), Vector3(0.08, 1.8, 4.6))
	sm.box("wood_oak", Vector3(61.8, 0.95, 16.5), Vector3(3.4, 1.6, 0.72), {"col": true})
	for sh_row in [0.55, 1.05, 1.55]:
		for item_i in range(5):
			var it_mat: String = ["tin_red", "tin_blue", "tin_gold", "seven_orange", "seven_green"][(item_i + int(sh_row * 4)) % 5]
			sm.box(it_mat, Vector3(60.5 + float(item_i) * 0.62, float(sh_row) + 0.14, 16.5), Vector3(0.32, 0.24, 0.42))
	sm.box("wood_oak", Vector3(61.5, 0.56, 8.6), Vector3(3.0, 0.98, 0.75), {"col": true})
	sm.box("concrete_light", Vector3(65.4, 0.58, 9.8), Vector3(2.8, 1.05, 0.92), {"col": true})
	sm.box("seven_green", Vector3(65.4, 1.12, 9.8), Vector3(2.9, 0.08, 0.96))
	sm.box("gaming_black", Vector3(64.8, 1.30, 9.8), Vector3(0.42, 0.32, 0.36))
	sm.box("screen_cyan", Vector3(64.8, 1.32, 10.0), Vector3(0.34, 0.22, 0.03))

	_add_sign(city_root, "7/11 · TO-SEVEN 24h\nMARKET & CASSA BENZINA", Vector3(57.62, 3.72, 13.0), -PI * 0.5, 20, Color(1.0, 0.86, 0.38))

	_spawn_tech_ops_interactable(city_root, "FuelCashierCounter", Vector3(65.0, 1.15, 10.6), {
		"station_type": "fuel_cashier",
		"node_id": "seven_cashier",
		"station_title": "Cassa Carburante 7/11"
	}, Vector3(2.2, 2.0, 1.8), true)
	_add_sign(city_root, "💳 CASSA BENZINA 7/11\n[E] Paga entro 2:00 (No Multa)", Vector3(65.0, 2.25, 9.8), 0.0, 13, Color(0.55, 1.0, 0.65))

	_spawn_shop_trigger(city_root, "ShopTrigger_711", Vector3(62.2, 1.15, 16.2), "seven_eleven_citta", "TO-Seven 24h · Benzinaio & Market", Vector3(3.2, 2.0, 2.2))

	_spawn_interior_npc(city_root, "SevenClerkNPC", Vector3(66.2, 0.12, 9.4), 0.0, {
		"archetype": "female_ponytail_apron", "female": true, "shirt": "uniform_seven_green", "apron": "apron_seven_orange", "hair": "hair_chestnut"
	}, "Idle")
	_spawn_interior_npc(city_root, "SevenCustomer_0", Vector3(63.4, 0.12, 15.2), PI * 0.35, {
		"archetype": "male_hoodie", "shirt": "suit_navy", "pants": "denim", "hair": "hair_brown"
	}, "Talk")

	_add_omni(city_root, Vector3(50.5, 4.1, 13.0), Color(0.95, 1.0, 0.90), 1.05, 15.0, "night_lamps")
	_add_omni(city_root, Vector3(63.5, 3.2, 13.0), Color(1.0, 0.95, 0.85), 1.05, 13.0, "night_lamps")


static func _build_city_amenities_parks_and_skyline(sm: StyleMesh, city_root: Node3D) -> void:
	# 1) PALESTRA "IRON GYM" CHIUSA PER ORA (SW Block: X = -28.5, Z = +19.5 | X: -33.5..-23.5, Z: +10.5..+28.5)
	sm.box("city_paver", Vector3(-28.5, 0.05, 19.5), Vector3(10.0, 0.12, 18.0), {"col": true, "surface": "stone"})
	sm.box("city_frame_dark", Vector3(-28.5, 6.2, 19.5), Vector3(10.4, 0.45, 18.4), {"col": true})
	sm.box("cheat_red", Vector3(-28.5, 6.45, 19.5), Vector3(10.55, 0.18, 18.55))
	sm.box("city_frame_dark", Vector3(-33.5, 3.1, 19.5), Vector3(0.35, 6.0, 18.0), {"col": true})
	sm.box("city_frame_dark", Vector3(-28.5, 3.1, 28.5), Vector3(10.0, 6.0, 0.35), {"col": true})
	sm.box("city_frame_dark", Vector3(-23.5, 1.0, 19.5), Vector3(0.35, 1.8, 18.0), {"col": true})
	sm.box("glass_office_clear", Vector3(-23.5, 3.6, 19.5), Vector3(0.10, 3.4, 17.4))
	sm.box("city_frame_dark", Vector3(-23.5, 5.65, 19.5), Vector3(0.35, 0.9, 18.0))
	sm.box("city_frame_dark", Vector3(-28.5, 1.15, 10.5), Vector3(10.0, 2.1, 0.35), {"col": true})
	sm.box("glass_office_clear", Vector3(-28.5, 3.6, 10.5), Vector3(9.4, 2.8, 0.10))
	sm.box("city_frame_dark", Vector3(-28.5, 5.5, 10.5), Vector3(10.0, 1.2, 0.35))
	sm.box("iron_dark", Vector3(-28.5, 1.45, 10.35), Vector3(2.8, 2.6, 0.18), {"col": true})
	sm.box("cheat_red", Vector3(-28.5, 2.95, 10.22), Vector3(3.2, 0.36, 0.14))

	sm.box("iron_dark", Vector3(-26.5, 0.35, 16.5), Vector3(1.1, 0.45, 2.2))
	sm.box("iron_dark", Vector3(-26.5, 0.35, 20.5), Vector3(1.1, 0.45, 2.2))
	sm.box("cm_trap_red", Vector3(-30.5, 0.48, 23.0), Vector3(0.65, 0.48, 1.6))
	sm.box("cm_trap_red", Vector3(-31.2, 2.35, 15.0), Vector3(0.55, 1.4, 0.55))

	_add_sign(city_root, "🏋️ PALESTRA IRON GYM\nCHIUSA PER ORA", Vector3(-28.5, 3.85, 10.1), 0.0, 16, Color(1.0, 0.42, 0.42))
	_spawn_tech_ops_interactable(city_root, "ClosedGymStation", Vector3(-28.5, 1.2, 9.6), {
		"station_type": "closed_gym",
		"node_id": "iron_gym",
		"station_title": "Palestra Iron Gym (Chiusa)"
	}, Vector3(2.4, 2.2, 1.2), false)

	# 2) CAMPETTO POLIVALENTE BASKET (SE Block: X = +24.5, Z = +26.2 | 16m x 11.4m)
	sm.box("court_blue", Vector3(24.5, 0.03, 26.2), Vector3(16.0, 0.06, 11.4), {"col": true, "surface": "asphalt"})
	sm.box("court_terra", Vector3(24.5, 0.065, 26.2), Vector3(13.6, 0.02, 9.2))
	sm.box("road_white", Vector3(24.5, 0.078, 26.2), Vector3(0.14, 0.01, 9.2))
	sm.cyl("road_white", Vector3(24.5, 0.078, 26.2), 1.35, 1.35, 0.01, 16)
	sm.cyl("court_terra", Vector3(24.5, 0.081, 26.2), 1.22, 1.22, 0.01, 16)
	sm.box("road_white", Vector3(19.0, 0.078, 26.2), Vector3(2.8, 0.01, 3.6))
	sm.box("road_white", Vector3(30.0, 0.078, 26.2), Vector3(2.8, 0.01, 3.6))
	for hx in [17.0, 32.0]:
		var dir: float = 1.0 if hx < 24.0 else -1.0
		sm.box("iron_dark", Vector3(hx, 1.65, 26.2), Vector3(0.20, 3.2, 0.20), {"col": true})
		sm.box("iron_dark", Vector3(hx + dir * 0.22, 3.12, 26.2), Vector3(0.44, 0.14, 0.14))
		sm.box("paper_white", Vector3(hx + dir * 0.45, 3.15, 26.2), Vector3(0.10, 1.05, 1.55))
		sm.box("cm_trap_red", Vector3(hx + dir * 0.51, 3.02, 26.2), Vector3(0.02, 0.42, 0.56))
		sm.cyl("seven_orange", Vector3(hx + dir * 0.72, 2.85, 26.2), 0.23, 0.23, 0.05, 14)
		sm.cyl("paper_white", Vector3(hx + dir * 0.72, 2.58, 26.2), 0.16, 0.21, 0.26, 12, {"cap_top": false})
	# Torri faro LED agli angoli del campetto streetball + recinzione bassa retro-canestro
	for fl_p in [
		Vector3(16.6, 0.0, 20.6), Vector3(32.4, 0.0, 20.6),
		Vector3(16.6, 0.0, 31.8), Vector3(32.4, 0.0, 31.8)
	]:
		sm.cyl("city_frame_dark", fl_p, 0.09, 0.07, 4.8, 8)
		sm.box("led_white", fl_p + Vector3(0.0, 4.75, 0.0), Vector3(0.55, 0.18, 0.35))
	sm.box("wood_oak", Vector3(24.5, 0.35, 21.0), Vector3(3.4, 0.46, 0.55), {"col": true})
	# Pallone da basket sferico realistico (ellipsoid, non cubo!)
	sm.ellipsoid("seven_orange", Vector3(24.5, 0.21, 26.2), Vector3(0.15, 0.15, 0.15), 8, 12)

	_add_sign(city_root, "🏀 CAMPETTO STREETBALL CITTÀ 2", Vector3(24.5, 2.4, 20.4), PI, 15, Color(0.55, 0.92, 1.0))

	_spawn_interior_npc(city_root, "StreetballPlayer_0", Vector3(22.2, 0.08, 26.4), -PI * 0.5, {
		"archetype": "male_hoodie", "shirt": "jersey_street_cyan", "pants": "pants_dark_grey", "hair": "hair_brown"
	}, "Talk")
	_spawn_interior_npc(city_root, "StreetballPlayer_1", Vector3(27.0, 0.08, 25.4), PI * 0.5, {
		"archetype": "male_hoodie", "shirt": "jersey_street_gold", "pants": "pants_navy", "hair": "hair_dark"
	}, "Idle")

	# 3) 3 PARCHEGGI PUBBLICI CON AUTO SOLIDE COMPLETE DI RUOTE (Collision Layer 1!)
	# Parcheggio 1 (NW Lato Ovest: X = -29.0, Z = -18.5 | 10m x 14m, aperto Nord/Ovest)
	sm.box("asphalt_city", Vector3(-29.0, -0.02, -18.5), Vector3(10.0, 0.10, 14.0), {"col": true, "surface": "asphalt"})
	for pz1 in [-22.5, -18.5, -14.5]:
		sm.box("road_white", Vector3(-29.0, 0.035, float(pz1) - 1.5), Vector3(4.6, 0.01, 0.10))
	_spawn_solid_parked_car(city_root, "ParkedCar_NW_1", Vector3(-29.5, 0.03, -22.5), PI * 0.5, "car_blue")
	_spawn_solid_parked_car(city_root, "ParkedCar_NW_2", Vector3(-29.5, 0.03, -18.5), PI * 0.5, "auto_car_silver")
	_spawn_solid_parked_car(city_root, "ParkedCar_NW_3", Vector3(-29.5, 0.03, -14.5), PI * 0.5, "car_sage")
	_add_sign(city_root, "🅿 PARCHEGGIO TORRI NORD", Vector3(-34.2, 2.35, -18.5), -PI * 0.5, 14, Color(0.55, 0.85, 1.0))

	# Parcheggio 2 (SE Est accanto CM Trap: X = +28.0, Z = +12.5)
	sm.box("asphalt_city", Vector3(28.0, -0.02, 12.5), Vector3(10.0, 0.10, 9.2), {"col": true, "surface": "asphalt"})
	sm.box("road_white", Vector3(28.0, 0.035, 12.5), Vector3(5.2, 0.01, 0.10))
	_spawn_solid_parked_car(city_root, "ParkedCar_SE_1", Vector3(28.2, 0.03, 10.4), PI * 0.5, "car_red")
	_spawn_solid_parked_car(city_root, "ParkedCar_SE_2", Vector3(28.2, 0.03, 14.6), -PI * 0.5, "car_navy")
	_add_sign(city_root, "🅿 PARCHEGGIO CM TRAP", Vector3(33.5, 2.35, 12.5), -PI * 0.5, 14, Color(0.55, 0.85, 1.0))

	# Parcheggio 3 (Estremo Ovest: X = -56.0, Z = -16.0)
	sm.box("asphalt_city", Vector3(-56.0, -0.02, -16.0), Vector3(14.0, 0.10, 12.0), {"col": true, "surface": "asphalt"})
	_spawn_solid_parked_car(city_root, "ParkedCar_W_1", Vector3(-58.0, 0.03, -18.5), PI * 0.5, "car_cream")
	_spawn_solid_parked_car(city_root, "ParkedCar_W_2", Vector3(-58.0, 0.03, -13.5), PI * 0.5, "car_blue")
	_add_sign(city_root, "🅿 PARCHEGGIO TORRI OVEST", Vector3(-48.5, 2.35, -16.0), PI * 0.5, 14, Color(0.55, 0.85, 1.0))

	# 4) PARCO POCKET ESTREMO OVEST CON FONTANA D'ACQUA ANIMATA (X = -56.0, Z = +16.0)
	sm.box("city_paver", Vector3(-56.0, 0.04, 16.0), Vector3(14.0, 0.08, 3.2), {"col": true, "surface": "stone"})
	sm.box("city_paver", Vector3(-56.0, 0.04, 16.0), Vector3(3.2, 0.08, 14.0), {"col": true, "surface": "stone"})
	sm.cyl("concrete_light", Vector3(-56.0, 0.04, 16.0), 2.05, 1.92, 0.62, 16)
	sm.cyl("river_water", Vector3(-56.0, 0.62, 16.0), 1.65, 1.65, 0.08, 16, {"smooth": true})
	sm.cyl("stone_trim", Vector3(-56.0, 0.55, 16.0), 0.34, 0.24, 0.36, 10)
	sm.cyl("water_spray", Vector3(-56.0, 0.88, 16.0), 0.08, 0.24, 0.58, 12, {"smooth": true, "cap_top": false})
	var park_tps: Array[Vector3] = [
		Vector3(-60.5, 0.0, 11.5), Vector3(-51.5, 0.0, 11.5),
		Vector3(-60.5, 0.0, 20.5), Vector3(-51.5, 0.0, 20.5),
		Vector3(34.5, 0.0, 21.5), Vector3(34.5, 0.0, 31.5),
		Vector3(14.5, 0.0, 28.5), Vector3(-14.5, 0.0, 29.5)
	]
	for tp_i in range(park_tps.size()):
		var tp: Vector3 = park_tps[tp_i]
		VillageProps.add_tree(sm, tp, 420 + tp_i, 1.18)
	sm.box("wood_oak", Vector3(-53.0, 0.36, 14.2), Vector3(0.5, 0.45, 1.8), {"col": true})
	sm.box("wood_oak", Vector3(-59.0, 0.36, 17.8), Vector3(0.5, 0.45, 1.8), {"col": true})

	# 5) SKYLINE METROPOLITANA MULTI-LIVELLO & CORONAMENTI LUMINOSI (16 Grattacieli & Torri Perimetrali)
	var skyline := [
		{"pos": Vector3(-56.0, 0.0, -30.0), "size": Vector3(13.0, 28.0, 12.0), "frame": "city_frame_dark", "glass": "city_glass_curtain", "crown": "auto_lidar_cyan"},
		{"pos": Vector3(-56.0, 0.0, 30.0), "size": Vector3(13.0, 23.5, 12.0), "frame": "plaster_terracotta_tall", "glass": "city_glass_warm", "crown": "lamp_warm"},
		{"pos": Vector3(58.0, 0.0, -24.0), "size": Vector3(13.5, 30.0, 14.0), "frame": "city_frame_dark", "glass": "skyscraper_glass", "crown": "auto_lidar_cyan"},
		{"pos": Vector3(58.0, 0.0, 32.0), "size": Vector3(13.0, 22.5, 12.0), "frame": "skyscraper_blue", "glass": "city_glass_curtain", "crown": "screen_cyan"},
		{"pos": Vector3(-24.0, 0.0, -56.0), "size": Vector3(15.0, 25.5, 11.5), "frame": "city_frame_dark", "glass": "city_glass_curtain", "crown": "auto_lidar_cyan"},
		{"pos": Vector3(24.0, 0.0, -56.0), "size": Vector3(15.0, 28.5, 11.5), "frame": "plaster_terracotta_tall", "glass": "city_glass_warm", "crown": "lamp_warm"},
		{"pos": Vector3(-24.0, 0.0, 56.0), "size": Vector3(15.0, 26.5, 11.5), "frame": "skyscraper_dark", "glass": "skyscraper_glass", "crown": "auto_lidar_cyan"},
		{"pos": Vector3(24.0, 0.0, 56.0), "size": Vector3(15.0, 24.5, 11.5), "frame": "skyscraper_blue", "glass": "city_glass_curtain", "crown": "mole_gold"},
		{"pos": Vector3(-78.0, 0.0, -4.0), "size": Vector3(13.0, 34.0, 22.0), "frame": "skyscraper_dark", "glass": "skyscraper_glass", "crown": "auto_lidar_cyan"},
		{"pos": Vector3(78.0, 0.0, 0.0), "size": Vector3(13.0, 36.0, 24.0), "frame": "city_frame_dark", "glass": "city_glass_curtain", "crown": "mole_gold"},
		{"pos": Vector3(-46.0, 0.0, -56.0), "size": Vector3(14.0, 21.0, 12.0), "frame": "skyscraper_blue", "glass": "city_glass_curtain", "crown": "screen_cyan"},
		{"pos": Vector3(46.0, 0.0, -56.0), "size": Vector3(14.0, 23.0, 12.0), "frame": "skyscraper_dark", "glass": "skyscraper_glass", "crown": "auto_lidar_cyan"},
		{"pos": Vector3(-46.0, 0.0, 56.0), "size": Vector3(14.0, 22.0, 12.0), "frame": "plaster_terracotta_tall", "glass": "city_glass_warm", "crown": "lamp_warm"},
		{"pos": Vector3(46.0, 0.0, 56.0), "size": Vector3(14.0, 27.0, 12.0), "frame": "city_frame_dark", "glass": "city_glass_curtain", "crown": "auto_lidar_cyan"},
		{"pos": Vector3(-78.0, 0.0, 32.0), "size": Vector3(13.0, 26.0, 16.0), "frame": "skyscraper_blue", "glass": "city_glass_curtain", "crown": "screen_cyan"},
		{"pos": Vector3(80.0, 0.0, -32.0), "size": Vector3(13.0, 29.0, 16.0), "frame": "plaster_terracotta_tall", "glass": "city_glass_warm", "crown": "lamp_warm"}
	]
	for sk_i in range(skyline.size()):
		var sk: Dictionary = skyline[sk_i]
		var p: Vector3 = sk["pos"]
		var sz: Vector3 = sk["size"]
		var frm: String = str(sk["frame"])
		var gls: String = str(sk["glass"])
		var crn: String = str(sk.get("crown", "auto_lidar_cyan"))
		# Podio basamento + corpo torre vetrata + lesene angolari + attico arretrato con corona luminosa
		sm.box(frm, Vector3(p.x, 1.9, p.z), Vector3(sz.x + 0.6, 3.8, sz.z + 0.6), {"col": true})
		sm.box(gls, Vector3(p.x, sz.y * 0.5 + 1.2, p.z), Vector3(sz.x, sz.y - 2.4, sz.z), {"col": true})
		for cx_s in [-1.0, 1.0]:
			for cz_s in [-1.0, 1.0]:
				sm.box(frm, Vector3(p.x + cx_s * (sz.x * 0.5), sz.y * 0.5, p.z + cz_s * (sz.z * 0.5)), Vector3(0.55, sz.y, 0.55))
		var n_bands: int = maxi(2, int(sz.y / 6.5))
		for bi in range(n_bands):
			var by: float = 5.5 + float(bi) * 6.5
			if by + 1.0 < sz.y:
				sm.box(frm, Vector3(p.x, by, p.z), Vector3(sz.x + 0.18, 0.24, sz.z + 0.18))
		sm.box(frm, Vector3(p.x, sz.y + 0.45, p.z), Vector3(sz.x + 0.4, 0.9, sz.z + 0.4))
		sm.box(crn, Vector3(p.x, sz.y + 1.02, p.z), Vector3(sz.x - 0.6, 0.22, sz.z - 0.6))
		sm.box(frm, Vector3(p.x, sz.y + 1.85, p.z), Vector3(sz.x * 0.58, 1.45, sz.z * 0.58))
		if sk_i % 2 == 0:
			sm.cyl("blade_steel", Vector3(p.x, sz.y + 2.55, p.z), 0.14, 0.04, 4.2, 8)

	# 6) QUINTA PANORAMICA ALPINA & COLLINARE SULL'ORIZZONTE DELLA CITTÀ DIREZIONALE
	for hz_mtn in [
		[Vector3(-95.0, -1.0, -96.0), Vector3(48.0, 36.0, 26.0), "alpine_peak"],
		[Vector3(-42.0, -1.0, -102.0), Vector3(44.0, 42.0, 24.0), "alpine_peak"],
		[Vector3(44.0, -1.0, -102.0), Vector3(46.0, 40.0, 24.0), "alpine_peak"],
		[Vector3(96.0, -1.0, -96.0), Vector3(48.0, 35.0, 26.0), "alpine_peak"],
		[Vector3(-112.0, -1.0, -48.0), Vector3(26.0, 28.0, 46.0), "alpine_peak"],
		[Vector3(-112.0, -1.0, 42.0), Vector3(26.0, 22.0, 48.0), "hill_green"],
		[Vector3(114.0, -1.0, -45.0), Vector3(26.0, 26.0, 46.0), "alpine_peak"],
		[Vector3(114.0, -1.0, 42.0), Vector3(26.0, 21.0, 48.0), "hill_green"],
		[Vector3(-56.0, -1.0, 96.0), Vector3(52.0, 22.0, 24.0), "hill_green"],
		[Vector3(0.0, -1.0, 100.0), Vector3(56.0, 25.0, 24.0), "hill_green"],
		[Vector3(58.0, -1.0, 96.0), Vector3(52.0, 22.0, 24.0), "hill_green"]
	]:
		sm.ellipsoid(String(hz_mtn[2]), hz_mtn[0], hz_mtn[1], 8, 12)

	# Lampioni stradali metropolitani lungo i viali (lanterne emissive + OmniLight3D ben distanziate per <= 5 luci/chunk)
	var all_lamp_coords: Array[Vector3] = [
		Vector3(-5.5, 0.0, -24.0),
		Vector3(5.5, 0.0, -24.0),
		Vector3(-5.5, 0.0, 24.0),
		Vector3(5.5, 0.0, 24.0),
		Vector3(-5.5, 0.0, -46.0),
		Vector3(5.5, 0.0, -46.0),
		Vector3(-5.5, 0.0, 46.0),
		Vector3(5.5, 0.0, 46.0),
		Vector3(-24.0, 0.0, -5.2),
		Vector3(24.0, 0.0, -5.2),
		Vector3(-24.0, 0.0, 5.2),
		Vector3(24.0, 0.0, 5.2),
		Vector3(-44.5, 0.0, -24.0),
		Vector3(-44.5, 0.0, 24.0),
		Vector3(44.5, 0.0, -24.0),
		Vector3(44.5, 0.0, 26.0)
	]
	for li in range(all_lamp_coords.size()):
		var lp: Vector3 = all_lamp_coords[li]
		VillageProps.add_lamp(sm, lp)
		if li < 8:
			_add_omni(city_root, lp + Vector3(0.0, 4.1, 0.0), Color(1.0, 0.88, 0.62), 0.0, 12.5, "day_night_lamp")

	_add_omni(city_root, Vector3(24.5, 5.8, 26.2), Color(0.90, 0.96, 1.0), 0.88, 14.0, "night_lamps")
	_add_omni(city_root, Vector3(-56.0, 4.2, 16.0), Color(1.0, 0.90, 0.68), 0.82, 13.0, "night_lamps")


static func _spawn_solid_parked_car(parent: Node3D, node_name: String, pos: Vector3, rot_y: float, color_name: String) -> void:
	var car := Node3D.new()
	car.name = node_name
	car.position = pos
	car.rotation.y = rot_y
	var csm := StyleMesh.new()
	VillageProps.add_car_body(csm, Vector3.ZERO, 0.0, color_name)
	var mi := MeshInstance3D.new()
	mi.name = "Body"
	mi.mesh = csm.to_mesh(Callable(VillageMaterials, "mat"))
	car.add_child(mi)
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
		car.add_child(wmi)
	VillageProps.attach_solid_car_collider(car)
	parent.add_child(car)



static func _spawn_interior_npc(parent: Node3D, node_name: String, pos: Vector3, rot_y: float, opts: Dictionary, anim_name: String = "Idle") -> Node3D:
	var holder := Node3D.new()
	holder.name = node_name
	holder.position = pos
	holder.rotation.y = rot_y
	parent.add_child(holder)
	var m := VillageCharacters.build(holder, opts)
	var ap := m.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap and anim_name != "" and ap.has_animation(anim_name):
		ap.play(anim_name)
	return holder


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


static func _add_elevator_core(sm: StyleMesh, city_root: Node3D, node_name: String, center: Vector3, facing_dir: Vector3, floor_label: String, accent_mat: String) -> void:
	var f := Vector3(facing_dir.x, 0.0, facing_dir.z).normalized()
	var r := Vector3(-f.z, 0.0, f.x) # +right along doorway width
	var cab_w := 1.90
	var cab_d := 1.40
	var cab_h := 2.75
	# Parete di fondo cabina, pareti laterali, soffitto con plafoniera LED e corrimano cromato
	sm.box("wood_oak", center - f * (cab_d * 0.5) + Vector3(0.0, cab_h * 0.5, 0.0), Vector3(absf(r.x) * cab_w + absf(f.x) * 0.16, cab_h, absf(r.z) * cab_w + absf(f.z) * 0.16), {"col": true})
	for side_s: float in [-1.0, 1.0]:
		var sp: Vector3 = center + r * (side_s * cab_w * 0.5) + Vector3(0.0, cab_h * 0.5, 0.0)
		sm.box("stainless_steel", sp, Vector3(absf(r.x) * 0.14 + absf(f.x) * cab_d, cab_h, absf(r.z) * 0.14 + absf(f.z) * cab_d), {"col": true})
	sm.box("city_frame_dark", center + Vector3(0.0, cab_h + 0.10, 0.0), Vector3(absf(r.x) * (cab_w + 0.16) + absf(f.x) * (cab_d + 0.16), 0.20, absf(r.z) * (cab_w + 0.16) + absf(f.z) * (cab_d + 0.16)))
	sm.box("led_white", center + Vector3(0.0, cab_h - 0.02, 0.0), Vector3(absf(r.x) * (cab_w - 0.4) + absf(f.x) * (cab_d - 0.4), 0.04, absf(r.z) * (cab_w - 0.4) + absf(f.z) * (cab_d - 0.4)))
	sm.box("marble_dark", center + Vector3(0.0, 0.015, 0.0), Vector3(absf(r.x) * (cab_w - 0.16) + absf(f.x) * (cab_d - 0.16), 0.03, absf(r.z) * (cab_w - 0.16) + absf(f.z) * (cab_d - 0.16)))
	# Corrimano cromato e specchio in fondo alla cabina
	sm.box("chrome_exhaust", center - f * (cab_d * 0.5 - 0.14) + Vector3(0.0, 0.92, 0.0), Vector3(absf(r.x) * (cab_w - 0.35) + absf(f.x) * 0.06, 0.05, absf(r.z) * (cab_w - 0.35) + absf(f.z) * 0.06))
	sm.box("glass_office_clear", center - f * (cab_d * 0.5 - 0.10) + Vector3(0.0, 1.55, 0.0), Vector3(absf(r.x) * (cab_w - 0.5) + absf(f.x) * 0.04, 1.05, absf(r.z) * (cab_w - 0.5) + absf(f.z) * 0.04))

	# Cornice esterna (stipiti + architrave) sul fronte
	var front_c := center + f * (cab_d * 0.5)
	for side_s in [-1.0, 1.0]:
		sm.box("city_frame_dark", front_c + r * (side_s * 0.86) + Vector3(0.0, 1.32, 0.0), Vector3(absf(r.x) * 0.22 + absf(f.x) * 0.18, 2.64, absf(r.z) * 0.22 + absf(f.z) * 0.18))
	sm.box("city_frame_dark", front_c + Vector3(0.0, 2.52, 0.0), Vector3(absf(r.x) * 1.94 + absf(f.x) * 0.20, 0.34, absf(r.z) * 1.94 + absf(f.z) * 0.20))
	# Display piano sopra la porta + bottoniera illuminata sullo stipite destro
	sm.box("gaming_black", front_c + f * 0.10 + Vector3(0.0, 2.52, 0.0), Vector3(absf(r.x) * 0.52 + absf(f.x) * 0.05, 0.20, absf(r.z) * 0.52 + absf(f.z) * 0.05))
	sm.box(accent_mat, front_c + f * 0.12 + Vector3(0.0, 2.52, 0.0), Vector3(absf(r.x) * 0.18 + absf(f.x) * 0.03, 0.06, absf(r.z) * 0.18 + absf(f.z) * 0.03))
	sm.box("stainless_steel", front_c + f * 0.08 + r * 0.86 + Vector3(0.0, 1.15, 0.0), Vector3(absf(r.x) * 0.12 + absf(f.x) * 0.04, 0.26, absf(r.z) * 0.12 + absf(f.z) * 0.04))
	sm.box(accent_mat, front_c + f * 0.10 + r * 0.86 + Vector3(0.0, 1.15, 0.0), Vector3(absf(r.x) * 0.05 + absf(f.x) * 0.03, 0.08, absf(r.z) * 0.05 + absf(f.z) * 0.03))

	# Porte scorrevoli animate in acciaio spazzolato
	var doors_root := ELEVATOR_DOORS_SCRIPT.new()
	doors_root.name = node_name
	doors_root.position = front_c
	city_root.add_child(doors_root)

	var d_mesh := BoxMesh.new()
	d_mesh.size = Vector3(absf(r.x) * 0.74 + absf(f.x) * 0.05, 2.34, absf(r.z) * 0.74 + absf(f.z) * 0.05)
	d_mesh.material = VillageMaterials.mat("stainless_steel")
	var dl := MeshInstance3D.new()
	dl.name = "DoorL"
	dl.mesh = d_mesh
	dl.position = -r * 0.37 + Vector3(0.0, 1.17, 0.0)
	doors_root.add_child(dl)
	var dr := MeshInstance3D.new()
	dr.name = "DoorR"
	dr.mesh = d_mesh
	dr.position = r * 0.37 + Vector3(0.0, 1.17, 0.0)
	doors_root.add_child(dr)
	doors_root.setup(dl, dr, r, 0.44)

	var lbl := Label3D.new()
	lbl.text = floor_label
	lbl.position = f * 0.14 + Vector3(0.0, 2.52, 0.0)
	lbl.rotation.y = atan2(f.x, f.z)
	lbl.font_size = 24
	lbl.pixel_size = 0.004
	lbl.modulate = Color(0.95, 0.98, 1.0)
	lbl.outline_size = 4
	doors_root.add_child(lbl)

