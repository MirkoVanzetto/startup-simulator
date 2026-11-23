class_name VillageBuilder
extends RefCounted
## VillageBuilder - Costruttore completo del Borgo San Carlo (stile semi-cartoon unico, zero clipping).

const SHOP_SCRIPT = preload("res://scripts/world/shop_interactable.gd")
const REST_SCRIPT = preload("res://scripts/world/rest_interactable.gd")
const FRIDGE_SCRIPT = preload("res://scripts/world/fridge_interactable.gd")
const MARIO_SCRIPT = preload("res://scripts/world/mario_interactable.gd")
const ELENA_SCRIPT = preload("res://scripts/world/elena_interactable.gd")
const DAVIDE_SCRIPT = preload("res://scripts/world/davide_interactable.gd")
const BELLINI_SCRIPT = preload("res://scripts/world/bellini_interactable.gd")
const FACTORY_ITEM_SCRIPT = preload("res://scripts/world/factory_interactable.gd")
const FACTORY_SYNC_SCRIPT = preload("res://scripts/world/factory_venue_sync.gd")
const SIDEJOB_SCRIPT = preload("res://scripts/world/side_job_interactable.gd")
const OGR_GATE_SYNC_SCRIPT = preload("res://scripts/world/ogr_gate_sync.gd")
const OGR_VIALE_SCRIPT = preload("res://scripts/world/ogr_viale_interactable.gd")
const TECH_OPS_SCRIPT = preload("res://scripts/world/tech_ops_interactable.gd")
const CITY_LIFE_SCRIPT = preload("res://scripts/world/city_life_manager.gd")
const MINE_OPS_ANIM_SCRIPT = preload("res://scripts/world/mine_ops_animator.gd")
const CAMPUS_DIRECTOR_SCRIPT = preload("res://scripts/world/campus_director.gd")


# ------------------------------------------------------------------ STUDIO
static func build_studio(studio: Node3D) -> void:
	if studio.has_node("BorgoStudio"):
		return
	# Rimuove la vecchia stanza e le vecchie collisioni grezze
	for old_name in ["StudioRoomModel", "Collisions"]:
		var old := studio.get_node_or_null(old_name)
		if old:
			old.name = old_name + "_Legacy"
			old.queue_free()

	var sm := StyleMesh.new()
	VillageProps.add_studio_shell(sm)
	VillageProps.add_bed(sm, Vector3(3.10, 0.0, -0.75), 0.0)
	VillageProps.add_fridge(sm, Vector3(-3.22, 0.0, 1.98), PI * 0.5)
	# Tavola legno e insegna esterna ben sopra la tenda blu (tenda arriva a Y=2.59)
	sm.box("wood_dark", Vector3(0, 2.94, 2.79), Vector3(3.4, 0.42, 0.08))

	var holder := VillageProps.spawn_mesh_and_collisions(studio, "BorgoStudio", sm, "wood")

	# Insegna esterna sopra la porta dello Studio
	_add_sign(holder, "STUDIO TECH · Borgo San Carlo", Vector3(0, 2.94, 2.85), 0.0, 26, Color(1.0, 0.94, 0.74))

	# Area interattiva Letto (riposo)
	var rest_body := StaticBody3D.new()
	rest_body.name = "BedInteractable"
	rest_body.position = Vector3(3.10, 0.35, -0.75)
	rest_body.set_script(REST_SCRIPT)
	var rest_cs := CollisionShape3D.new()
	var rest_box := BoxShape3D.new()
	rest_box.size = Vector3(1.0, 0.65, 1.9)
	rest_cs.shape = rest_box
	rest_body.add_child(rest_cs)
	holder.add_child(rest_body)

	# Area interattiva Frigo
	var fridge_body := StaticBody3D.new()
	fridge_body.name = "FridgeInteractable"
	fridge_body.position = Vector3(-3.22, 0.72, 1.98)
	fridge_body.set_script(FRIDGE_SCRIPT)
	var fridge_cs := CollisionShape3D.new()
	var fridge_box := BoxShape3D.new()
	fridge_box.size = Vector3(0.75, 1.45, 0.75)
	fridge_cs.shape = fridge_box
	fridge_body.add_child(fridge_cs)
	holder.add_child(fridge_body)

# ------------------------------------------------------------------ PIZZERIA DA MARIO
static func build_pizzeria(pizzeria: Node3D) -> void:
	if pizzeria.has_node("BorgoPizzeria"):
		return
	for ch in pizzeria.get_children():
		ch.name = ch.name + "_Legacy"
		ch.queue_free()

	var sm := StyleMesh.new()
	VillageProps.add_shop_building(sm, Vector3.ZERO, 8.2, 6.4, {
		"wall": "plaster_terracotta",
		"floor": "tile_rc",
		"awning": "awning_red",
		"roof": "roof_terracotta",
		"counter_top": "stone_counter",
		"counter_base": "wood_plank"
	})
	# Forno a legna cupolato e fiamme sul fondo-sinistra
	VillageProps.add_pizzeria_oven(sm, Vector3(-2.85, 0.04, -2.20), 0.30)
	# Tavolini rotondi rossi con piedistallo in ghisa e sedie ai lati (corridoio ingresso libero!)
	VillageProps.add_pizzeria_table_set(sm, Vector3(-2.35, 0.04, 1.35), 0.15)
	VillageProps.add_pizzeria_table_set(sm, Vector3(2.35, 0.04, 1.35), -0.15)
	# Lavagna menu e mensola oli/vini sulla parete posteriore destra
	sm.box("wood_dark", Vector3(0.45, 2.02, -2.92), Vector3(2.15, 0.96, 0.05))
	sm.box("iron", Vector3(0.45, 2.02, -2.89), Vector3(1.92, 0.78, 0.02))
	sm.box("wood_dark", Vector3(2.85, 1.48, -2.80), Vector3(1.32, 0.07, 0.28))
	for bi in range(4):
		var b_mat: String = ["jar_green", "jar_jam", "tin_gold", "jar_green"][bi]
		sm.cyl(b_mat, Vector3(2.40 + float(bi) * 0.28, 1.52, -2.80), 0.045, 0.036, 0.24, 8)

	var holder := VillageProps.spawn_mesh_and_collisions(pizzeria, "BorgoPizzeria", sm, "tile")
	_add_sign(holder, "PIZZERIA DA MARIO", Vector3(0, 3.12, 3.37), 0.0, 34, Color(1.0, 0.92, 0.65))
	VillageProps.add_oven_smoke_particles(holder, Vector3(-2.64, 1.58, -1.52))

	# Mario NPC sulla pedana rialzata dietro il bancone (modello custom 3D pizzaiolo)
	var mario := _spawn_npc(pizzeria, "MarioNPC", Vector3(0.0, 0.18, -1.95), 0.0, MARIO_SCRIPT, {
		"custom_glb": "res://assets/characters/mario compresso_edited.glb",
		"height": 1.74
	}, "Mario Esposito\n★ Pizzeria Da Mario ★", Color(1.0, 0.9, 0.3))
	mario.name = "MarioNPC"

	# Apprendista pizzaiolo sostitutivo (visibile solo se Mario si è trasferito alla Pizzeria d'Asporto Oltre-Po!)
	var sub_chef := _spawn_npc(pizzeria, "SubstituteChefNPC", Vector3(0.0, 0.18, -1.95), 0.0, SHOP_SCRIPT, {
		"shirt": "chef_coat",
		"pants": "pants_charcoal",
		"shoes": "shoe_black",
		"skin": "skin",
		"hair": "hair_brown",
		"hair_style": "short",
		"mustache": true
	}, "Pizzaiolo Apprendista (Sostituto di Mario)", Color(0.95, 0.85, 0.55))
	sub_chef.set("shop_id", "pizzeria")
	sub_chef.set("shop_title", "Pizzeria Da Mario")
	sub_chef.visible = false

	# Cassa / Menu Pizzeria per comprare cibo (a fianco sul bancone)
	_spawn_shop_trigger(holder, "PizzeriaShop", Vector3(1.5, 0.96, -1.15), "pizzeria", "Pizzeria Da Mario", Vector3(1.1, 0.9, 0.9))

	# Luce calda interna e riverbero del forno a legna (raggio compatto per zero overflow su chunk esterni)
	_add_omni(holder, Vector3(0, 2.52, 0.75), Color(1.0, 0.89, 0.74), 0.36, 7.2)
	_add_omni(holder, Vector3(-2.35, 1.12, -1.55), Color(1.0, 0.58, 0.22), 1.05, 4.6)

# ------------------------------------------------------------------ BORGO SAN CARLO + PARCO VALENTINO + VALDOCCO & MERCATO OGR + BORGO PO
static func build_village(street: Node3D) -> void:
	if street.has_node("BorgoTerrain"):
		return
	for ch in street.get_children():
		ch.name = ch.name + "_Legacy"
		ch.queue_free()

	# 1. Terreno e pavimentazioni a strati non sovrapposti (tutti top a Y=0.0, spessore sotto Y=0)
	var terrain_sm := StyleMesh.new()
	# Prato di base esteso da Miniera Alpina & Parco (-78) a OGR Est (+134), diviso attorno al letto del Fiume Po (Z=65.8..77.2)
	terrain_sm.box("grass", Vector3(40.0, -0.24, 1.9), Vector3(300.0, 0.40, 127.8), {"col": true, "surface": "grass"})
	terrain_sm.box("grass", Vector3(40.0, -0.24, 138.6), Vector3(300.0, 0.40, 122.8), {"col": true, "surface": "grass"})
	# Via del Borgo (Z: 2.5 .. 13.5, X: -4.2 .. 4.2) top Y=0.0
	terrain_sm.box("cobble", Vector3(0, -0.05, 8.0), Vector3(8.4, 0.10, 11.2), {"col": true, "surface": "stone"})
	# Piazzetta San Carlo (Z: 13.5 .. 27.5, X: -10.5 .. 10.5) top Y=0.0
	terrain_sm.box("cobble", Vector3(0, -0.05, 20.5), Vector3(21.0, 0.10, 14.0), {"col": true, "surface": "stone"})
	# Marciapiedi laterali in lastre davanti allo Studio e ai negozi
	terrain_sm.box("slabs", Vector3(0, -0.04, 3.6), Vector3(7.4, 0.10, 2.0), {"col": true, "surface": "stone"})
	terrain_sm.box("slabs", Vector3(-4.5, -0.04, 8.5), Vector3(1.6, 0.10, 9.5), {"col": true, "surface": "stone"})
	terrain_sm.box("slabs", Vector3(4.5, -0.04, 8.5), Vector3(1.6, 0.10, 9.5), {"col": true, "surface": "stone"})
	# Piazzole parcheggio in asfalto libere dagli edifici (ben staccate da Forno Bruno!)
	terrain_sm.box("asphalt", Vector3(-15.9, -0.045, 11.8), Vector3(8.0, 0.09, 5.4), {"col": true, "surface": "asphalt"})
	terrain_sm.box("asphalt", Vector3(15.2, -0.045, 11.8), Vector3(7.6, 0.09, 5.4), {"col": true, "surface": "asphalt"})
	# Sentieri parchetto San Carlo & Raccordo Parco Valentino Ovest (varco ovest Z=36.8 + raccordo Nord Miniera X=-41.5!)
	terrain_sm.box("gravel", Vector3(-7.5, -0.04, 30.0), Vector3(4.2, 0.08, 6.0), {"col": true, "surface": "stone"})
	terrain_sm.box("gravel", Vector3(-11.8, -0.04, 35.8), Vector3(4.8, 0.08, 4.4), {"col": true, "surface": "stone"})
	terrain_sm.box("gravel", Vector3(-31.0, -0.04, 36.8), Vector3(38.0, 0.08, 4.4), {"col": true, "surface": "stone"})
	terrain_sm.box("gravel", Vector3(-37.5, -0.04, 27.0), Vector3(4.2, 0.08, 19.6), {"col": true, "surface": "stone"})
	terrain_sm.box("gravel", Vector3(-42.5, -0.04, 21.2), Vector3(9.0, 0.08, 3.2), {"col": true, "surface": "stone"})
	terrain_sm.box("gravel", Vector3(-42.5, -0.04, 32.5), Vector3(9.0, 0.08, 3.2), {"col": true, "surface": "stone"})
	terrain_sm.box("gravel", Vector3(-41.5, -0.04, 16.5), Vector3(4.2, 0.08, 9.6), {"col": true, "surface": "stone"})
	terrain_sm.box("gravel", Vector3(-41.5, -0.04, 1.5), Vector3(5.0, 0.08, 21.5), {"col": true, "surface": "stone"})

	# Raccordo in acciottolato + Strada Asfaltata Est verso Borgo Valdocco (asse Z=28.0)
	terrain_sm.box("cobble", Vector3(8.25, -0.05, 29.1), Vector3(4.5, 0.10, 3.2), {"col": true, "surface": "stone"})
	terrain_sm.box("cobble", Vector3(17.25, -0.05, 28.0), Vector3(13.5, 0.10, 5.4), {"col": true, "surface": "stone"})
	terrain_sm.box("asphalt", Vector3(43.0, -0.045, 28.0), Vector3(38.0, 0.09, 5.4), {"col": true, "surface": "asphalt"})
	# Cordoli individuali in pietra/granito smussati lungo entrambi i lati di Viale Est (varco Nord X=47.2..54.8 per Strada Alpina!)
	terrain_sm.add_collider_box(Vector3(35.7, 0.07, 25.05), Vector3(23.0, 0.14, 0.42), 0.0, "stone")
	terrain_sm.add_collider_box(Vector3(58.3, 0.07, 25.05), Vector3(7.0, 0.14, 0.42), 0.0, "stone")
	terrain_sm.add_collider_box(Vector3(43.0, 0.07, 30.95), Vector3(37.6, 0.14, 0.42), 0.0, "stone")
	for bi in range(47):
		var cx := 24.6 + float(bi) * 0.80
		var curb_k := "stone_trim" if bi % 7 == 2 else "slabs"
		if cx < 47.2 or cx > 54.8:
			terrain_sm.beveled_curb_block(curb_k, Vector3(cx, 0.0, 25.05), 0.76, 0.42, 0.14, 0.0)
		var curb_k2 := "stone_trim" if (bi + 3) % 7 == 2 else "slabs"
		terrain_sm.beveled_curb_block(curb_k2, Vector3(cx, 0.0, 30.95), 0.76, 0.42, 0.14, 0.0)
	for rx in range(26, 61, 4):
		terrain_sm.box("road_line", Vector3(float(rx), 0.006, 28.0), Vector3(1.9, 0.012, 0.18))
	terrain_sm.box("gravel", Vector3(41.5, -0.04, 22.8), Vector3(8.6, 0.08, 3.8), {"col": true, "surface": "stone"})

	# Strada Automobilistica verso le Montagne & Galleria Zona 2 (X=51.0, Z=25.3 -> -40.0)
	terrain_sm.box("asphalt", Vector3(51.0, -0.043, -7.4), Vector3(6.2, 0.086, 65.4), {"col": true, "surface": "asphalt"})
	for rz_alp in range(-38, 25, 4):
		terrain_sm.box("road_line", Vector3(51.0, 0.006, float(rz_alp)), Vector3(0.18, 0.012, 1.95))

	# Piazza di Borgo Valdocco + Connessione Nord & Piazza del Mercato / Coworking OGR
	terrain_sm.box("cobble", Vector3(71.0, -0.05, 28.0), Vector3(18.0, 0.10, 20.0), {"col": true, "surface": "stone"})
	terrain_sm.box("cobble", Vector3(79.0, -0.05, 16.0), Vector3(6.4, 0.10, 5.0), {"col": true, "surface": "stone"})
	terrain_sm.box("cobble", Vector3(78.5, -0.05, 5.65), Vector3(19.0, 0.10, 17.7), {"col": true, "surface": "stone"})
	terrain_sm.box("slabs", Vector3(64.8, -0.04, 11.4), Vector3(9.0, 0.10, 3.6), {"col": true, "surface": "stone"})
	terrain_sm.box("slabs", Vector3(92.25, -0.04, 2.75), Vector3(8.7, 0.08, 6.2), {"col": true, "surface": "stone"})

	# BORGO PO / LUNGO PO (varco Sud X=5.0..11.4, Piazza Borgo Po, Viale Lungo Po, Promenade & Molo sul Po)
	terrain_sm.box("cobble", Vector3(8.2, -0.05, 36.25), Vector3(4.4, 0.10, 14.5), {"col": true, "surface": "stone"})
	terrain_sm.box("cobble", Vector3(8.2, -0.05, 49.15), Vector3(14.4, 0.10, 12.3), {"col": true, "surface": "stone"})
	terrain_sm.box("slabs", Vector3(-13.5, -0.04, 53.2), Vector3(8.6, 0.08, 4.2), {"col": true, "surface": "stone"})
	terrain_sm.box("slabs", Vector3(24.0, -0.04, 53.2), Vector3(7.6, 0.08, 4.2), {"col": true, "surface": "stone"})
	terrain_sm.box("slabs", Vector3(41.5, -0.04, 53.2), Vector3(7.6, 0.08, 4.2), {"col": true, "surface": "stone"})
	terrain_sm.box("asphalt", Vector3(16.0, -0.045, 58.0), Vector3(77.0, 0.09, 5.4), {"col": true, "surface": "asphalt"})
	for rx_s in range(-19, 53, 4):
		if rx_s >= 5 and rx_s <= 11:
			continue
		terrain_sm.box("road_line", Vector3(float(rx_s), 0.006, 58.0), Vector3(1.9, 0.012, 0.18))
	for zx in [6.4, 7.6, 8.8, 10.0]:
		terrain_sm.box("road_line", Vector3(zx, 0.007, 58.0), Vector3(0.45, 0.012, 3.6))
	# Cordoli sul lato Nord di Viale Lungo Po (lascia aperti Piazza Borgo Po X=1..15.4 & sagrati I3P/Droni/Torrefazione)
	for curb_seg in [[-18.0, 10.0], [19.2, 7.2]]:
		var c_cx := float(curb_seg[0])
		var c_w := float(curb_seg[1])
		terrain_sm.add_collider_box(Vector3(c_cx, 0.07, 55.12), Vector3(c_w, 0.14, 0.36), 0.0, "stone")
		terrain_sm.beveled_curb_block("stone_trim", Vector3(c_cx, 0.0, 55.12), c_w, 0.36, 0.14, 0.0)
	terrain_sm.add_collider_box(Vector3(50.2, 0.07, 55.12), Vector3(8.4, 0.14, 0.36), 0.0, "stone")
	terrain_sm.beveled_curb_block("stone_trim", Vector3(50.2, 0.0, 55.12), 8.4, 0.36, 0.14, 0.0)

	# Promenade pedonale sui Murazzi / Lungo Po + Balustrade + Molo sul Po in legno + Fiume Po
	terrain_sm.box("slabs", Vector3(27.0, -0.04, 63.25), Vector3(146.0, 0.08, 5.2), {"col": true, "surface": "stone"})
	terrain_sm.box("ashlar", Vector3(40.0, -0.45, 65.85), Vector3(300.0, 0.85, 0.7), {"col": true, "surface": "stone"})
	terrain_sm.box("ashlar", Vector3(40.0, -0.45, 77.25), Vector3(300.0, 0.85, 0.85), {"col": true, "surface": "stone"})
	terrain_sm.box("stone_dark", Vector3(40.0, -0.62, 71.5), Vector3(300.0, 0.36, 12.2), {"col": true, "surface": "stone"})
	terrain_sm.box("water", Vector3(40.0, -0.32, 71.5), Vector3(300.0, 0.06, 11.4))
	# Balustrade Murazzi divise ai varchi del Molo sul Po (X=13.8..18.2) e dei Ponti (-32, +52 e +92)
	_add_garden_wall(terrain_sm, Vector3(-39.6, 0.50, 65.8), Vector3(8.8, 1.0, 0.42))
	_add_garden_wall(terrain_sm, Vector3(-7.5, 0.50, 65.8), Vector3(42.6, 1.0, 0.42))
	_add_garden_wall(terrain_sm, Vector3(33.5, 0.50, 65.8), Vector3(30.6, 1.0, 0.42))
	_add_garden_wall(terrain_sm, Vector3(72.0, 0.50, 65.8), Vector3(33.2, 1.0, 0.42))
	_add_garden_wall(terrain_sm, Vector3(106.0, 0.50, 65.8), Vector3(21.0, 1.0, 0.42))
	# Banchina bassa Murazzi & scaletta panoramica + attracco barche lungo il Po
	terrain_sm.box("slabs", Vector3(4.5, -0.24, 66.55), Vector3(12.0, 0.24, 1.2), {"col": true, "surface": "stone"})
	terrain_sm.box("ashlar", Vector3(-1.2, -0.10, 66.45), Vector3(1.8, 0.20, 0.9), {"col": true, "surface": "stone"})
	terrain_sm.box("ashlar", Vector3(40.0, -0.28, 76.65), Vector3(240.0, 0.20, 0.9), {"col": true, "surface": "stone"})
	for bx_dock in [5.5, 31.5]:
		terrain_sm.box("wood", Vector3(bx_dock, -0.22, 68.1), Vector3(2.8, 0.24, 1.05))
		terrain_sm.box("poste_yellow", Vector3(bx_dock, -0.08, 68.1), Vector3(2.5, 0.06, 0.88))
		terrain_sm.box("wood_dark", Vector3(bx_dock - 1.55, -0.12, 67.3), Vector3(0.14, 0.55, 0.14))
		terrain_sm.box("wood_dark", Vector3(bx_dock + 1.55, -0.12, 67.3), Vector3(0.14, 0.55, 0.14))
	for px_po in [-22.0, -10.0, 4.0, 29.0, 42.0, 62.0, 80.0]:
		terrain_sm.box("wood", Vector3(px_po, 0.44, 64.9), Vector3(1.8, 0.10, 0.52), {"col": true, "surface": "wood"})
		terrain_sm.box("metal_dark", Vector3(px_po - 0.72, 0.22, 64.9), Vector3(0.10, 0.44, 0.46))
		terrain_sm.box("metal_dark", Vector3(px_po + 0.72, 0.22, 64.9), Vector3(0.10, 0.44, 0.46))
		terrain_sm.cyl("metal_dark", Vector3(px_po + 1.6, 1.65, 65.15), 0.06, 0.09, 3.3, 8)
		terrain_sm.box("lamp_warm", Vector3(px_po + 1.6, 3.42, 65.15), Vector3(0.32, 0.34, 0.32))
		terrain_sm.box("terracotta", Vector3(px_po - 1.7, 0.26, 65.15), Vector3(0.68, 0.52, 0.68), {"col": true, "surface": "stone"})
		terrain_sm.box("grass_warm", Vector3(px_po - 1.7, 0.56, 65.15), Vector3(0.56, 0.14, 0.56))
	# Molo sul Po (asse X=16.0, Z=65.8..71.2, superficie legno per passi!) + barchetta ormeggiata
	terrain_sm.box("wood_light", Vector3(16.0, 0.02, 68.5), Vector3(4.4, 0.08, 5.4), {"col": true, "surface": "wood"})
	for px_m in [14.0, 18.0]:
		for pz_m in [66.2, 68.5, 70.9]:
			terrain_sm.cyl("wood_dark", Vector3(px_m, -0.60, pz_m), 0.12, 0.10, 1.48, 8)
		terrain_sm.box("wood_dark", Vector3(px_m, 0.46, 68.55), Vector3(0.10, 0.08, 4.90), {"col": true, "surface": "wood"})
	terrain_sm.box("wood_dark", Vector3(16.0, 0.46, 71.08), Vector3(4.2, 0.08, 0.10), {"col": true, "surface": "wood"})
	terrain_sm.add_collider_box(Vector3(13.8, 0.75, 68.55), Vector3(0.22, 1.2, 5.2), 0.0, "wood")
	terrain_sm.add_collider_box(Vector3(18.2, 0.75, 68.55), Vector3(0.22, 1.2, 5.2), 0.0, "wood")
	terrain_sm.add_collider_box(Vector3(16.0, 0.75, 71.18), Vector3(4.6, 1.2, 0.25), 0.0, "wood")
	VillageProps.add_riverside_rowboat(terrain_sm, Vector3(20.6, -0.34, 69.2), 0.28)

	# Muretti perimetrali in mattoni & intonaco San Carlo (varco Est Z=24.8..31.2, varco Ovest Z=33.6..40.0, varco Sud Borgo Po X=5.0..11.4)
	_add_garden_wall(terrain_sm, Vector3(0, 0.65, -9.0), Vector3(48.0, 1.3, 0.5))
	_add_garden_wall(terrain_sm, Vector3(-9.5, 0.65, 42.0), Vector3(29.0, 1.3, 0.5))
	_add_garden_wall(terrain_sm, Vector3(17.7, 0.65, 42.0), Vector3(12.6, 1.3, 0.5))
	_add_garden_wall(terrain_sm, Vector3(-24.0, 0.65, 12.3), Vector3(0.5, 1.3, 42.6))
	_add_garden_wall(terrain_sm, Vector3(-24.0, 0.65, 41.0), Vector3(0.5, 1.3, 2.0))
	_add_garden_wall(terrain_sm, Vector3(24.0, 0.65, 7.9), Vector3(0.5, 1.3, 33.8))
	_add_garden_wall(terrain_sm, Vector3(24.0, 0.65, 36.6), Vector3(0.5, 1.3, 10.8))

	# Muretti perimetrali Borgo Po / Lungo Po (lascia aperta la promenade Z=60.2..66.0 verso Ponte Po X=52!)
	_add_garden_wall(terrain_sm, Vector3(40.0, 0.65, 42.0), Vector3(32.0, 1.3, 0.5))
	_add_garden_wall(terrain_sm, Vector3(-24.0, 0.65, 51.1), Vector3(0.5, 1.3, 18.2))
	_add_garden_wall(terrain_sm, Vector3(56.0, 0.65, 51.1), Vector3(0.5, 1.3, 18.2))

	# Muretti Parco Valentino Ovest (X: -56 .. -24, Z: 12 .. 42, muro Nord aperto X=-44.5..-38.5 per Miniera Alpina!)
	_add_garden_wall(terrain_sm, Vector3(-50.25, 0.65, 12.0), Vector3(11.5, 1.3, 0.5))
	_add_garden_wall(terrain_sm, Vector3(-31.25, 0.65, 12.0), Vector3(14.5, 1.3, 0.5))
	_add_garden_wall(terrain_sm, Vector3(-40.0, 0.65, 42.0), Vector3(32.0, 1.3, 0.5))
	_add_garden_wall(terrain_sm, Vector3(-56.0, 0.65, 27.0), Vector3(0.5, 1.3, 30.0))

	# Muretti Borgo Valdocco (muro Nord diviso attorno al varco X=75.8..82.2!)
	_add_garden_wall(terrain_sm, Vector3(67.4, 0.65, 14.0), Vector3(16.8, 1.3, 0.5))
	_add_garden_wall(terrain_sm, Vector3(89.6, 0.65, 14.0), Vector3(14.8, 1.3, 0.5))
	_add_garden_wall(terrain_sm, Vector3(78.0, 0.65, 42.0), Vector3(38.0, 1.3, 0.5))
	_add_garden_wall(terrain_sm, Vector3(96.75, 0.65, 28.5), Vector3(0.5, 1.3, 27.0))
	_add_garden_wall(terrain_sm, Vector3(59.0, 0.65, 19.4), Vector3(0.5, 1.3, 10.8))
	_add_garden_wall(terrain_sm, Vector3(59.0, 0.65, 36.6), Vector3(0.5, 1.3, 10.8))

	# Muretti Piazza Mercato Nord & Ingresso OGR Torino (X: 59 .. 96.2, Z: -10 .. 15, varco Nord Campo Grano X=80.5..86.5, varco OGR Z=0.35..5.15)
	_add_garden_wall(terrain_sm, Vector3(69.75, 0.65, -10.0), Vector3(21.5, 1.3, 0.5))
	_add_garden_wall(terrain_sm, Vector3(91.75, 0.65, -10.0), Vector3(10.5, 1.3, 0.5))
	_add_garden_wall(terrain_sm, Vector3(59.0, 0.65, 2.0), Vector3(0.5, 1.3, 24.0))
	_add_garden_wall(terrain_sm, Vector3(96.20, 0.65, -4.825), Vector3(0.44, 1.3, 10.35))
	_add_garden_wall(terrain_sm, Vector3(96.20, 0.65, 10.075), Vector3(0.44, 1.3, 9.85))

	# Ciuffi d'erba e fiori di campo (zero collider) lungo muretti, cordoli, parco & lastricato
	_scatter_grass_tufts(terrain_sm)

	# Archi stradali & parchi + cartelli + pozzo storico
	VillageProps.add_archway_gate(terrain_sm, Vector3(24.0, 0.0, 28.0), 6.4, 3.7, PI * 0.5)
	VillageProps.add_archway_gate(terrain_sm, Vector3(-24.0, 0.0, 36.8), 6.4, 3.7, PI * 0.5)
	VillageProps.add_archway_gate(terrain_sm, Vector3(-41.5, 0.0, 12.0), 6.0, 3.7, 0.0)
	VillageProps.add_archway_gate(terrain_sm, Vector3(79.0, 0.0, 14.0), 6.4, 3.7, 0.0)
	VillageProps.add_archway_gate(terrain_sm, Vector3(83.5, 0.0, -10.0), 6.0, 3.7, 0.0)
	VillageProps.add_archway_gate(terrain_sm, Vector3(8.2, 0.0, 42.0), 6.4, 3.7, 0.0)
	VillageProps.add_road_sign(terrain_sm, Vector3(21.8, 0.0, 24.0), -PI * 0.5)
	VillageProps.add_road_sign(terrain_sm, Vector3(61.5, 0.0, 24.4), -PI * 0.5)
	VillageProps.add_road_sign(terrain_sm, Vector3(-21.2, 0.0, 32.8), PI * 0.5)
	VillageProps.add_road_sign(terrain_sm, Vector3(-44.8, 0.0, 14.5), 0.0)
	VillageProps.add_road_sign(terrain_sm, Vector3(74.4, 0.0, 15.8), 0.0)
	VillageProps.add_road_sign(terrain_sm, Vector3(4.5, 0.0, 39.8), 0.0)
	VillageProps.add_well(terrain_sm, Vector3(68.5, 0.0, 22.8))

	# Corona lontana delle Alpi Piemontesi + alberi sullo sfondo fuori dai muretti perimetrali & oltre Po
	VillageProps.add_alpine_backdrop(terrain_sm)
	for tx in [-52.0, -40.0, -28.0]:
		VillageProps.add_tree(terrain_sm, Vector3(tx, 0.0, 45.5), int(absf(tx)) + 30, 1.45)
	for tx_po in [-20.0, -8.0, 4.0, 16.0, 28.0, 40.0]:
		VillageProps.add_tree(terrain_sm, Vector3(tx_po, 0.0, 80.2), int(absf(tx_po)) + 150, 1.45)
	for tx2 in [-16.0, -4.0, 8.0, 20.0]:
		VillageProps.add_tree(terrain_sm, Vector3(tx2, 0.0, -12.5), int(absf(tx2)) + 60, 1.35)
	for px in [-59.5, -26.5]:
		VillageProps.add_pine_tree(terrain_sm, Vector3(px, 0.0, 6.5), int(absf(px)) + 88, 1.25)
	for pz in [15.5, 27.5, 39.5]:
		VillageProps.add_tree(terrain_sm, Vector3(-59.5, 0.0, pz), int(pz) + 120, 1.45)
	for vx in [32.0, 44.0, 56.0]:
		VillageProps.add_tree(terrain_sm, Vector3(vx, 0.0, 10.5), int(vx) + 12, 1.35)
	for vx2 in [68.0, 80.0, 92.0]:
		VillageProps.add_tree(terrain_sm, Vector3(vx2, 0.0, -13.2), int(vx2) + 74, 1.35)
	for vx3 in [68.0, 80.0, 92.0]:
		VillageProps.add_tree(terrain_sm, Vector3(vx3, 0.0, 45.5), int(vx3) + 44, 1.40)

	VillageProps.spawn_chunked_mesh_and_collisions(street, "BorgoTerrain", terrain_sm, "stone")

	# Luci serali calde lungo i lampioncini della promenade dei Murazzi sul Po
	for px_po_l in [-22.0, -10.0, 4.0, 29.0, 42.0, 62.0, 80.0]:
		_add_omni(street, Vector3(px_po_l + 1.6, 3.38, 65.15), Color(1.0, 0.85, 0.56), 0.0, 12.5, "day_night_lamp")

	_add_sign(street, "➔ BORGO VALDOCCO · OFFICINA BELLINI", Vector3(23.72, 3.52, 28.0), -PI * 0.5, 24, Color(1.0, 0.90, 0.52))
	_add_sign(street, "BORGO SAN CARLO ➔", Vector3(24.28, 3.52, 28.0), PI * 0.5, 24, Color(1.0, 0.90, 0.52))
	_add_sign(street, "← PARCO VALENTINO · VILLE", Vector3(-23.72, 3.52, 36.8), PI * 0.5, 24, Color(0.74, 0.96, 0.72))
	_add_sign(street, "BORGO SAN CARLO ➔", Vector3(-24.28, 3.52, 36.8), -PI * 0.5, 24, Color(1.0, 0.90, 0.52))
	_add_sign(street, "▲ MINIERA ALPINA · VAL DI SUSA", Vector3(-41.5, 3.52, 12.28), 0.0, 22, Color(1.0, 0.88, 0.45))
	_add_sign(street, "▼ PARCO VALENTINO · BORGO SAN CARLO", Vector3(-41.5, 3.52, 11.72), PI, 21, Color(0.74, 0.96, 0.72))
	_add_sign(street, "▲ MERCATO NORD · POSTE · OGR", Vector3(79.0, 3.52, 14.28), 0.0, 22, Color(0.84, 0.94, 1.0))
	_add_sign(street, "▼ BORGO VALDOCCO · OFFICINA", Vector3(79.0, 3.52, 13.72), PI, 22, Color(1.0, 0.90, 0.52))
	_add_sign(street, "▼ BORGO PO · PONTE PO · CAMPUS EINAUDI", Vector3(8.2, 3.52, 41.72), PI, 22, Color(0.68, 0.94, 1.0))
	_add_sign(street, "▲ BORGO SAN CARLO", Vector3(8.2, 3.52, 42.28), 0.0, 22, Color(1.0, 0.90, 0.52))
	_add_sign(street, "▲ PASSO ALPINO · GALLERIA ZONA 2", Vector3(51.0, 3.55, 24.4), 0.0, 20, Color(0.65, 0.92, 1.0))
	_add_sign(street, "▼ CAMPUS EINAUDI\nAttraversa Ponte del Po", Vector3(52.0, 2.35, 65.2), 0.0, 18, Color(0.45, 0.92, 1.0))
	_add_sign(street, "BORGO VALDOCCO ➔\nOfficina Bellini (40m)", Vector3(21.70, 2.05, 24.0), -PI * 0.5, 20, Color(1.0, 0.95, 0.80))
	_add_sign(street, "★ BORGO VALDOCCO ★\nOfficina Bellini", Vector3(61.40, 2.05, 24.4), -PI * 0.5, 20, Color(1.0, 0.95, 0.72))
	_add_sign(street, "← PARCO VALENTINO\nLaghetto & Ville", Vector3(-21.10, 2.05, 32.8), PI * 0.5, 20, Color(0.82, 0.98, 0.78))
	_add_sign(street, "▲ MINIERA ALPINA\nEstrazione & Robot", Vector3(-44.8, 2.05, 14.62), 0.0, 20, Color(1.0, 0.90, 0.52))
	_add_sign(street, "MERCATO & OGR ➔\nUfficio Postale", Vector3(74.4, 2.05, 15.92), 0.0, 20, Color(0.88, 0.96, 1.0))
	_add_sign(street, "BORGO PO & FIUME PO ▼\nIncubatore · Lab Droni · Molo", Vector3(4.5, 2.05, 39.68), PI, 19, Color(0.76, 0.95, 1.0))
	_add_sign(street, "★ MOLO SUL PO ★", Vector3(16.0, 1.15, 65.80), PI, 22, Color(0.84, 0.95, 1.0))

	# 2. Contenitore Collisions compatibilità
	var cols_node := Node3D.new()
	cols_node.name = "Collisions"
	street.add_child(cols_node)

	# 3. Negozi principali sulla Piazzetta (CafeVenue & TechShopVenue con nomi preservati)
	var cafe_venue := Node3D.new()
	cafe_venue.name = "CafeVenue"
	cafe_venue.position = Vector3(-13.8, 0, 20.5)
	cafe_venue.rotation.y = PI * 0.5
	street.add_child(cafe_venue)
	var cafe_sm := StyleMesh.new()
	VillageProps.add_shop_building(cafe_sm, Vector3.ZERO, 7.6, 5.8, {
		"wall": "plaster_cream", "floor": "tile_cafe", "awning": "awning_red", "roof": "roof_slate"
	})
	# Macchina espresso + macinacaffè, vetrinetta cornetti in vetro/acciaio, lavagnetta menu, quadri e tavolini interni sotto vetrina
	cafe_sm.box("steel", Vector3(1.15, 1.18, -1.04), Vector3(0.56, 0.44, 0.42))
	cafe_sm.box("iron", Vector3(1.15, 1.04, -0.82), Vector3(0.46, 0.14, 0.10))
	cafe_sm.box("iron", Vector3(0.58, 1.06, -1.06), Vector3(0.24, 0.22, 0.24))
	cafe_sm.cyl("glass_cool", Vector3(0.58, 1.18, -1.06), 0.11, 0.08, 0.22, 10)
	cafe_sm.cyl("brass", Vector3(0.58, 1.40, -1.06), 0.11, 0.11, 0.03, 10)
	# Vetrinetta pasticceria con brioches/cornetti sul lato sinistro del banco
	cafe_sm.box("steel", Vector3(-1.45, 0.96, -1.04), Vector3(0.84, 0.04, 0.46))
	cafe_sm.box("steel", Vector3(-1.45, 1.16, -1.25), Vector3(0.84, 0.36, 0.03))
	cafe_sm.box("glass_cool", Vector3(-1.45, 1.16, -0.82), Vector3(0.82, 0.34, 0.025))
	cafe_sm.box("glass_cool", Vector3(-1.45, 1.34, -1.04), Vector3(0.84, 0.025, 0.44))
	cafe_sm.box("glass_cool", Vector3(-1.86, 1.15, -1.04), Vector3(0.025, 0.34, 0.42))
	cafe_sm.box("glass_cool", Vector3(-1.04, 1.15, -1.04), Vector3(0.025, 0.34, 0.42))
	for px_c in [-1.68, -1.45, -1.22]:
		cafe_sm.ellipsoid("bread", Vector3(px_c, 1.02, -1.02), Vector3(0.085, 0.048, 0.065), 4, 8)
	cafe_sm.cyl("lemon", Vector3(-1.55, 1.15, -1.06), 0.08, 0.08, 0.045, 10)
	cafe_sm.box("wood_dark", Vector3(0.0, 2.05, -2.62), Vector3(2.2, 0.92, 0.06))
	cafe_sm.box("iron", Vector3(0.0, 2.05, -2.58), Vector3(1.96, 0.74, 0.03))
	cafe_sm.box("wood_dark", Vector3(-1.95, 1.98, -2.62), Vector3(0.82, 0.64, 0.05))
	cafe_sm.box("plaster_ochre", Vector3(-1.95, 1.98, -2.59), Vector3(0.68, 0.50, 0.02))
	cafe_sm.box("wood_dark", Vector3(1.75, 1.35, -2.48), Vector3(1.45, 0.08, 0.34))
	cafe_sm.cyl("tin_red", Vector3(1.25, 1.47, -2.48), 0.08, 0.08, 0.16, 10)
	cafe_sm.cyl("tin_gold", Vector3(1.48, 1.48, -2.48), 0.08, 0.08, 0.18, 10)
	cafe_sm.cyl("tin_blue", Vector3(2.08, 1.47, -2.48), 0.08, 0.08, 0.16, 10)
	for cx in [1.35, 1.75, 2.15]:
		cafe_sm.cyl("apron_white", Vector3(cx, 1.39, -2.48), 0.07, 0.08, 0.14, 8)
	for ix in [-2.68, 2.68]:
		cafe_sm.cyl("iron", Vector3(ix, 0.04, 1.18), 0.24, 0.18, 0.05, 10)
		cafe_sm.cyl("iron", Vector3(ix, 0.09, 1.18), 0.04, 0.04, 0.66, 8)
		cafe_sm.cyl("stone_counter", Vector3(ix, 0.75, 1.18), 0.42, 0.42, 0.045, 14)
		cafe_sm.cyl("apron_white", Vector3(ix, 0.80, 1.18), 0.05, 0.06, 0.09, 8)
	VillageProps.add_table_set(cafe_sm, Vector3(-2.4, 0.0, 4.3), "fabric_cream")
	VillageProps.add_parasol(cafe_sm, Vector3(-2.4, 0.0, 4.3), "fabric_cream")
	VillageProps.add_table_set(cafe_sm, Vector3(2.4, 0.0, 4.3), "fabric_cream")
	VillageProps.add_parasol(cafe_sm, Vector3(2.4, 0.0, 4.3), "fabric_cream")
	VillageProps.spawn_mesh_and_collisions(cafe_venue, "CafeMesh", cafe_sm, "tile")
	_add_sign(cafe_venue, "CAFFÈ SAN CARLO", Vector3(0, 3.12, 3.06), 0.0, 32, Color(1.0, 0.92, 0.70))
	var elena := _spawn_npc(cafe_venue, "ElenaNPC", Vector3(-0.7, 0.18, -1.86), 0.0, ELENA_SCRIPT, {
		"shirt": "shirt_burgundy", "pants": "pants_charcoal", "shoes": "shoe_black",
		"hair": "hair_blonde", "iris": "iris_green",
		"apron": "apron_white", "female": true, "hair_style": "ponytail", "neck_style": "crew"
	}, "Elena Rossi\n★ Caffè San Carlo ★", Color(1.0, 0.85, 0.45))
	elena.name = "ElenaNPC"
	_spawn_shop_trigger(cafe_venue, "CafeShop", Vector3(1.2, 0.96, -1.05), "cafe", "Caffè San Carlo", Vector3(1.2, 0.9, 0.9))
	_add_omni(cafe_venue, Vector3(0, 2.52, 0.75), Color(1.0, 0.88, 0.68), 0.44, 4.8)

	var tech_venue := Node3D.new()
	tech_venue.name = "TechShopVenue"
	tech_venue.position = Vector3(13.8, 0, 20.5)
	tech_venue.rotation.y = -PI * 0.5
	street.add_child(tech_venue)
	var tech_sm := StyleMesh.new()
	VillageProps.add_shop_building(tech_sm, Vector3.ZERO, 7.6, 5.8, {
		"wall": "plaster_sky", "floor": "tile_gray", "awning": "awning_blue", "roof": "roof_slate",
		"counter_top": "steel", "counter_base": "iron"
	})
	# Scaffali hardware interni + scaffalatura dx espositiva componenti + pannello schema tecnico + terminale banco
	tech_sm.box("iron", Vector3(-2.6, 1.0, -0.4), Vector3(0.5, 2.0, 2.4), {"col": true})
	tech_sm.box("glass_cool", Vector3(-2.33, 1.35, -0.4), Vector3(0.05, 0.4, 1.8))
	tech_sm.box("iron", Vector3(-1.8, 1.05, -1.05), Vector3(0.75, 0.24, 0.34))
	tech_sm.box("cyan_accent", Vector3(-1.8, 1.18, -1.00), Vector3(0.58, 0.22, 0.06))
	# Scaffale espositivo parete destra con box router, workstation & nas
	tech_sm.box("iron", Vector3(3.12, 1.02, -0.35), Vector3(0.46, 2.04, 2.2), {"col": true})
	for sy_t in [0.58, 1.12, 1.66]:
		tech_sm.box("wood_plank", Vector3(3.10, sy_t, -0.35), Vector3(0.44, 0.05, 2.12))
	tech_sm.box("cyan_accent", Vector3(3.04, 0.74, -0.95), Vector3(0.28, 0.28, 0.36))
	tech_sm.box("gaming_black", Vector3(3.04, 1.28, -0.25), Vector3(0.28, 0.26, 0.42))
	tech_sm.box("steel", Vector3(3.04, 1.82, -0.85), Vector3(0.28, 0.26, 0.38))
	tech_sm.box("tin_blue", Vector3(3.04, 1.82, 0.20), Vector3(0.26, 0.24, 0.32))
	# Schema motherboard / rete retroilluminato sulla parete di fondo + bobina cavo blu
	tech_sm.box("wood_dark", Vector3(0.0, 2.05, -2.62), Vector3(2.2, 0.94, 0.06))
	tech_sm.box("iron", Vector3(0.0, 2.05, -2.58), Vector3(1.98, 0.76, 0.03))
	tech_sm.box("cyan_accent", Vector3(-0.45, 2.05, -2.55), Vector3(0.55, 0.38, 0.02))
	tech_sm.box("glass_cool", Vector3(0.48, 2.05, -2.55), Vector3(0.62, 0.44, 0.02))
	tech_sm.cyl("tin_blue", Vector3(2.55, 0.22, -2.25), 0.22, 0.22, 0.36, 12)
	tech_sm.cyl("steel", Vector3(2.55, 0.41, -2.25), 0.25, 0.25, 0.03, 12)
	VillageProps.spawn_mesh_and_collisions(tech_venue, "TechMesh", tech_sm, "tile")
	_add_sign(tech_venue, "ELETTRONICA TO", Vector3(0, 3.12, 3.06), 0.0, 32, Color(0.78, 0.94, 1.0))
	var davide := _spawn_npc(tech_venue, "DavideNPC", Vector3(0.0, 0.18, -1.86), 0.0, DAVIDE_SCRIPT, {
		"shirt": "shirt_sky", "pants": "denim", "shoes": "sneaker_white",
		"hair": "hair_dark", "iris": "iris_brown",
		"hair_style": "quiff", "glasses": true, "vest": "vest_charcoal"
	}, "Davide Ferrero\n★ Elettronica TO ★", Color(0.65, 0.88, 1.0))
	davide.name = "DavideNPC"
	_spawn_shop_trigger(tech_venue, "TechHardwareShop", Vector3(-1.8, 0.96, -1.05), "elettronica_componenti", "Elettronica TO — Hardware Clienti", Vector3(1.6, 1.0, 1.0))
	_add_omni(tech_venue, Vector3(0, 2.52, 0.75), Color(0.85, 0.94, 1.0), 0.44, 4.8)

	# 4. Negozi del Borgo: Forno Bruno, Alimentari Rosa, Edicola Sabrina
	var panificio := Node3D.new()
	panificio.name = "PanificioVenue"
	panificio.position = Vector3(-8.2, 0, 7.8)
	panificio.rotation.y = PI * 0.5
	street.add_child(panificio)
	var pan_sm := StyleMesh.new()
	VillageProps.add_shop_building(pan_sm, Vector3.ZERO, 6.2, 5.2, {
		"wall": "plaster_cream", "floor": "wood_light", "awning": "awning_yellow", "roof": "roof_terracotta",
		"counter_top": "marble_dark", "counter_base": "wood_dark", "shutter": "fabric_green"
	})
	# Tre pagnotte artigianali dorate posate direttamente sul marmo venato scuro + briciole e spolverata organica (zero piattini bianchi!)
	for bi in range(3):
		var bx: float = [-1.22, 0.0, 1.22][bi]
		pan_sm.ellipsoid("bread", Vector3(bx, 1.01, -0.92), Vector3(0.24, 0.13, 0.20), 6, 12)
		# Sottili incisioni dorate in crosta e piccoli granelli di farina / briciole sparse sul marmo
		pan_sm.capsule_seg("bread", Vector3(bx - 0.11, 1.125, -0.97), Vector3(bx + 0.11, 1.125, -0.87), 0.008, 0.008, 5)
		pan_sm.capsule_seg("flour", Vector3(bx + 0.09, 1.130, -0.96), Vector3(bx - 0.09, 1.130, -0.88), 0.004, 0.004, 5)
		for ci in range(4):
			var c_ang := float(bi * 5 + ci * 2) * 1.37
			var cr := 0.25 + float(ci % 3) * 0.06
			pan_sm.ellipsoid("flour", Vector3(bx + cos(c_ang) * cr, 0.943, -0.92 + sin(c_ang) * cr * 0.72), Vector3(0.032 + float(ci % 2) * 0.016, 0.003, 0.024), 3, 6)
			pan_sm.ellipsoid("bread", Vector3(bx + cos(c_ang + 0.9) * (cr - 0.03), 0.944, -0.92 + sin(c_ang + 0.9) * cr * 0.65), Vector3(0.014, 0.008, 0.012), 3, 5)
	# Doppie mensole posteriori sinistra/destra con michette, filoni e pagnotte verticali + lavagna listino centrale + pala fornaio
	for sx in [-1.72, 1.72]:
		pan_sm.box("wood_dark", Vector3(sx, 1.38, -2.20), Vector3(1.38, 0.07, 0.32))
		pan_sm.box("wood_dark", Vector3(sx, 1.88, -2.20), Vector3(1.38, 0.07, 0.32))
		for lx in [-0.42, 0.0, 0.42]:
			pan_sm.ellipsoid("bread", Vector3(sx + lx, 1.47, -2.19), Vector3(0.16, 0.085, 0.13), 5, 10)
		pan_sm.ellipsoid("bread", Vector3(sx - 0.30, 1.97, -2.19), Vector3(0.28, 0.08, 0.12), 5, 10)
		pan_sm.ellipsoid("bread", Vector3(sx + 0.16, 2.02, -2.19), Vector3(0.11, 0.13, 0.11), 5, 10)
		pan_sm.box("bread", Vector3(sx + 0.46, 1.98, -2.19), Vector3(0.18, 0.16, 0.18))
	pan_sm.box("wood_dark", Vector3(0.0, 2.08, -2.32), Vector3(1.65, 0.84, 0.06))
	pan_sm.box("iron", Vector3(0.0, 2.08, -2.28), Vector3(1.45, 0.68, 0.03))
	pan_sm.capsule_seg("wood_plank", Vector3(2.68, 0.42, -1.45), Vector3(2.74, 1.98, -1.45), 0.025, 0.022, 8)
	pan_sm.box("wood_plank", Vector3(2.67, 0.36, -1.45), Vector3(0.04, 0.46, 0.34))
	# Ceste di vimini ben in vista sul lato sinistro del banco con pani dentro + cesta vetrina sx
	for wk in [
		[Vector3(-2.36, 0.04, -1.78), 0.24, 0.29, 0.32, true],
		[Vector3(-2.02, 0.04, -1.98), 0.20, 0.25, 0.25, true],
		[Vector3(-2.40, 0.04, -1.18), 0.22, 0.27, 0.28, true],
		[Vector3(-2.18, 0.04, 1.18), 0.26, 0.32, 0.36, true]
	]:
		pan_sm.cyl("wicker", wk[0], wk[1], wk[2], wk[3], 12, {"smooth": false})
		if wk[4]:
			pan_sm.ellipsoid("bread", wk[0] + Vector3(0.0, wk[3] - 0.01, 0.0), Vector3(wk[1] * 0.72, 0.09, wk[1] * 0.62), 5, 8)
	# Sacco di iuta aperto con bordo arrotolato morbido e farina annidata all'interno
	pan_sm.lathe_oval("burlap", Vector3(2.38, 0.04, -1.12), [
		Vector2(0.24, 0.0), Vector2(0.27, 0.18), Vector2(0.24, 0.38), Vector2(0.16, 0.48), Vector2(0.19, 0.535), Vector2(0.165, 0.545), Vector2(0.135, 0.51)
	], 1.0, 0.92, 14)
	pan_sm.cyl("wood_dark", Vector3(2.38, 0.475, -1.12), 0.145, 0.145, 0.02, 12)
	pan_sm.ellipsoid("flour", Vector3(2.38, 0.500, -1.12), Vector3(0.110, 0.042, 0.100), 5, 10)
	VillageProps.spawn_mesh_and_collisions(panificio, "PanificioMesh", pan_sm, "wood")
	_add_sign(panificio, "FORNO BRUNO", Vector3(0, 3.12, 2.76), 0.0, 30, Color(1.0, 0.92, 0.60))
	_spawn_npc(panificio, "BrunoNPC", Vector3(0.0, 0.18, -1.75), 0.0, SHOP_SCRIPT, {
		"shirt": "shirt_oatmeal", "pants": "pants_charcoal", "shoes": "leather",
		"skin": "skin_warm", "hair": "hair_brown", "iris": "iris_brown",
		"apron": "apron_cream", "hat": "baker", "mustache": true, "rolled_sleeves": true, "neck_style": "open_v"
	}, "Bruno\n★ Forno Bruno ★", Color(1.0, 0.88, 0.50), {"shop_id": "panificio", "shop_title": "Forno Bruno"})
	_spawn_shop_trigger(panificio, "PanificioShop", Vector3(0.0, 0.96, -0.9), "panificio", "Forno Bruno", Vector3(2.8, 0.9, 0.9))
	_add_omni(panificio, Vector3(0.0, 2.52, 0.75), Color(1.0, 0.87, 0.65), 0.50, 4.1)

	var alimentari := Node3D.new()
	alimentari.name = "AlimentariVenue"
	alimentari.position = Vector3(8.2, 0, 7.8)
	alimentari.rotation.y = -PI * 0.5
	street.add_child(alimentari)
	var ali_sm := StyleMesh.new()
	VillageProps.add_shop_building(ali_sm, Vector3.ZERO, 6.2, 5.2, {
		"wall": "plaster_sage", "floor": "tile_bw", "awning": "awning_green", "roof": "roof_terracotta",
		"counter_top": "stone_counter", "counter_base": "wood_plank"
	})
	# Cassetta esterna davanti alla vetrina sinistra (lascia libero il corridoio centrale)
	VillageProps.add_alimentari_crates(ali_sm, Vector3(-1.82, 0.0, 3.06), 0.08)
	# Doppie mensole piene di barattoli colorati e frutta fresca sulla parete di fondo + lavagnetta centrale
	VillageProps.add_alimentari_shelves(ali_sm, Vector3(-1.78, 0.0, -2.22), 0.0)
	VillageProps.add_alimentari_shelves(ali_sm, Vector3(1.78, 0.0, -2.22), 0.0)
	ali_sm.box("wood_dark", Vector3(0.0, 2.08, -2.32), Vector3(1.55, 0.80, 0.06))
	ali_sm.box("iron", Vector3(0.0, 2.08, -2.28), Vector3(1.36, 0.64, 0.03))
	# Bilancia d'ottone tradizionale e barattoli olio/marmellata sul lato sinistro del banco
	ali_sm.box("brass", Vector3(-1.52, 0.975, -0.94), Vector3(0.28, 0.04, 0.20))
	ali_sm.cyl("brass", Vector3(-1.52, 1.09, -0.94), 0.025, 0.022, 0.22, 8)
	ali_sm.box("brass", Vector3(-1.52, 1.19, -0.94), Vector3(0.30, 0.025, 0.03))
	ali_sm.cyl("brass", Vector3(-1.66, 1.14, -0.94), 0.07, 0.05, 0.02, 10)
	ali_sm.cyl("brass", Vector3(-1.38, 1.14, -0.94), 0.07, 0.05, 0.02, 10)
	ali_sm.cyl("jar_green", Vector3(-1.86, 1.04, -1.04), 0.055, 0.055, 0.17, 10)
	ali_sm.cyl("jar_jam", Vector3(-1.74, 1.02, -0.84), 0.05, 0.05, 0.13, 10)
	# Cassette in legno ai lati del bancone e banco frutta interno sotto finestra destra
	VillageProps.add_alimentari_crates(ali_sm, Vector3(-2.36, 0.04, -1.78), 0.14)
	VillageProps.add_alimentari_crates(ali_sm, Vector3(2.36, 0.04, -1.78), -0.14)
	ali_sm.box("wood_plank", Vector3(2.18, 0.36, 1.18), Vector3(0.76, 0.64, 0.56), {"col": true})
	ali_sm.ellipsoid("apple", Vector3(1.98, 0.72, 1.12), Vector3(0.065, 0.06, 0.065), 4, 8)
	ali_sm.ellipsoid("orange", Vector3(2.18, 0.73, 1.20), Vector3(0.07, 0.065, 0.07), 4, 8)
	ali_sm.ellipsoid("lemon", Vector3(2.38, 0.72, 1.14), Vector3(0.065, 0.055, 0.055), 4, 8)
	VillageProps.spawn_mesh_and_collisions(alimentari, "AlimentariMesh", ali_sm, "tile")
	_add_sign(alimentari, "ALIMENTARI ROSA", Vector3(0, 3.12, 2.76), 0.0, 28, Color(0.84, 1.0, 0.84))
	_spawn_npc(alimentari, "RosaNPC", Vector3(0.0, 0.18, -1.75), 0.0, SHOP_SCRIPT, {
		"shirt": "shirt_olive_sage", "pants": "pants_charcoal", "shoes": "shoe_black",
		"hair": "hair_chestnut", "iris": "iris_brown",
		"apron": "apron_white", "female": true, "hair_style": "updo_wavy", "skirt": true, "neck_style": "crew"
	}, "Rosa\n★ Alimentari Rosa ★", Color(0.75, 1.0, 0.75), {"shop_id": "alimentari", "shop_title": "Alimentari Rosa"})
	_spawn_shop_trigger(alimentari, "AlimentariShop", Vector3(0.0, 0.96, -0.9), "alimentari", "Alimentari Rosa", Vector3(2.8, 0.9, 0.9))
	_add_omni(alimentari, Vector3(0.0, 2.52, 0.75), Color(1.0, 0.91, 0.74), 0.50, 4.1)

	var edicola := Node3D.new()
	edicola.name = "EdicolaVenue"
	edicola.position = Vector3(6.8, 0, 14.5)
	edicola.rotation.y = -PI * 0.25
	street.add_child(edicola)
	var edi_sm := StyleMesh.new()
	VillageProps.add_edicola(edi_sm, Vector3.ZERO, 0.0)
	VillageProps.spawn_mesh_and_collisions(edicola, "EdicolaMesh", edi_sm, "stone")
	_add_sign(edicola, "EDICOLA SABRINA", Vector3(0, 2.40, 1.74), 0.0, 24, Color(0.85, 0.95, 1.0))
	_spawn_npc(edicola, "SabrinaNPC", Vector3(0.0, 0.24, 0.08), 0.0, SHOP_SCRIPT, {
		"shirt": "shirt_linen_cream", "pants": "denim", "shoes": "shoe_black",
		"hair": "hair_auburn", "iris": "iris_blue",
		"vest": "vest_charcoal", "female": true, "hair_style": "bob", "glasses": true, "neck_style": "collar"
	}, "Sabrina\n★ Edicola ★", Color(0.80, 0.92, 1.0), {"shop_id": "edicola", "shop_title": "Edicola Sabrina"})
	_spawn_shop_trigger(edicola, "EdicolaShop", Vector3(0, 1.1, 0.95), "edicola", "Edicola Sabrina", Vector3(2.2, 1.4, 1.2))

	# 4b. OFFICINA MECCANICA BELLINI (Borgo Valdocco Est, accessibile da Ovest)
	var factory_venue := Node3D.new()
	factory_venue.name = "FactoryVenue"
	factory_venue.position = Vector3(85.0, 0, 27.5)
	factory_venue.rotation.y = -PI * 0.5
	factory_venue.set_script(FACTORY_SYNC_SCRIPT)
	street.add_child(factory_venue)

	var fac_sm := StyleMesh.new()
	VillageProps.add_factory_building(fac_sm, Vector3.ZERO, 12.0, 9.6, 0.0)
	VillageProps.spawn_mesh_and_collisions(factory_venue, "FactoryMesh", fac_sm, "tile")
	_add_sign(factory_venue, "OFFICINA MECCANICA BELLINI", Vector3(0, 3.44, 4.96), 0.0, 32, Color(1.0, 0.88, 0.30))

	_spawn_npc(factory_venue, "BelliniNPC", Vector3(2.10, 0.04, -1.80), -0.35, BELLINI_SCRIPT, {
		"shirt": "shirt_ochre", "pants": "pants_charcoal", "shoes": "shoe_black",
		"skin": "skin_warm", "hair": "hair_salt", "iris": "iris_brown",
		"vest": "vest_charcoal", "hat": "hardhat", "mustache": true, "glasses": true, "rolled_sleeves": true
	}, "Ing. Gianluca Bellini\n★ Officina Valdocco ★", Color(1.0, 0.84, 0.32))

	# 4 Zone Sopralluogo (perlustrazione fabbrica senza sovrapposizione con le stazioni hardware)
	_spawn_factory_interactable(factory_venue, "ScoutZone_Ingresso", Vector3(-1.45, 1.05, 2.40), {
		"mode": "scout", "zone_id": "scout_ingresso", "zone_title": "Ingresso & Quadro Rete Wi-Fi"
	}, true)
	_spawn_factory_interactable(factory_venue, "ScoutZone_Magazzino", Vector3(-0.8, 1.05, -2.18), {
		"mode": "scout", "zone_id": "scout_magazzino", "zone_title": "Magazzino & Banco Server"
	}, true)
	_spawn_factory_interactable(factory_venue, "ScoutZone_Ufficio", Vector3(2.25, 1.05, 1.45), {
		"mode": "scout", "zone_id": "scout_ufficio", "zone_title": "Ufficio Tecnico CAD"
	}, true)
	_spawn_factory_interactable(factory_venue, "ScoutZone_Vetrina", Vector3(-3.0, 1.05, -1.6), {
		"mode": "scout", "zone_id": "scout_vetrina", "zone_title": "Vetrina CNC & Catalogo Web"
	}, true)

	# 3 Stazioni Installazione Hardware ampie e avanzate verso i pad calpestabili (zero clipping sul muro)
	_spawn_factory_interactable(factory_venue, "InstallStation_Wifi", Vector3(-2.45, 1.32, 3.72), {"mode": "wifi"}, false, Vector3(1.7, 1.85, 1.50))
	_spawn_factory_interactable(factory_venue, "InstallStation_Server", Vector3(-0.8, 1.05, -3.60), {"mode": "server"}, false, Vector3(1.7, 1.9, 1.6))
	_spawn_factory_interactable(factory_venue, "InstallStation_PCs", Vector3(3.75, 1.05, -0.75), {"mode": "pcs"}, false, Vector3(2.1, 1.7, 2.55))

	# Ologrammi 3D Blueprint semi-trasparenti (visibili dopo 4/4 sopralluogo e spariscono a montaggio completato!)
	_spawn_factory_ghost(factory_venue, "GhostWifi",
		func(sm: StyleMesh): VillageProps.add_factory_ghost_wifi(sm, Vector3(-2.45, 1.38, 4.15), "ghost_ready"),
		func(sm: StyleMesh): VillageProps.add_factory_ghost_wifi(sm, Vector3(-2.45, 1.38, 4.15), "ghost_locked")
	)
	_spawn_factory_ghost(factory_venue, "GhostServer",
		func(sm: StyleMesh): VillageProps.add_factory_ghost_server(sm, Vector3(-0.8, 0.18, -4.10), "ghost_ready"),
		func(sm: StyleMesh): VillageProps.add_factory_ghost_server(sm, Vector3(-0.8, 0.18, -4.10), "ghost_locked")
	)
	_spawn_factory_ghost(factory_venue, "GhostPCs",
		func(sm: StyleMesh):
			VillageProps.add_factory_ghost_pcs(sm, Vector3(4.65, 0.81, -2.6), Vector3(4.65, 0.81, 0.55), PI * 0.5, "ghost_ready"),
		func(sm: StyleMesh):
			VillageProps.add_factory_ghost_pcs(sm, Vector3(4.65, 0.81, -2.6), Vector3(4.65, 0.81, 0.55), PI * 0.5, "ghost_locked")
	)

	# Prop visuali hardware installato (sincronizzati da FactoryVenueSync)
	var wifi_sm := StyleMesh.new()
	VillageProps.add_factory_installed_wifi(wifi_sm, Vector3(-2.45, 1.38, 4.15))
	var wifi_node := VillageProps.spawn_mesh_and_collisions(factory_venue, "InstalledWifi", wifi_sm, "metal")
	wifi_node.visible = false

	var srv_sm := StyleMesh.new()
	VillageProps.add_factory_installed_server(srv_sm, Vector3(-0.8, 0.18, -4.10))
	var srv_node := VillageProps.spawn_mesh_and_collisions(factory_venue, "InstalledServer", srv_sm, "metal")
	srv_node.visible = false

	var pcs_sm := StyleMesh.new()
	VillageProps.add_workstation_pc_prop(pcs_sm, Vector3(4.65, 0.81, -2.6), PI * 0.5)
	VillageProps.add_workstation_pc_prop(pcs_sm, Vector3(4.65, 0.81, 0.55), PI * 0.5)
	var pcs_node := VillageProps.spawn_mesh_and_collisions(factory_venue, "InstalledPCs", pcs_sm, "metal")
	pcs_node.visible = false

	factory_venue.call("_refresh")

	_add_omni(factory_venue, Vector3(0, 3.25, 1.4), Color(1.0, 0.95, 0.86), 1.05, 13.5)
	_add_omni(factory_venue, Vector3(0, 3.25, -2.4), Color(0.92, 0.97, 1.0), 1.05, 13.5)

	# 5. Case dei quattro Quartieri + Parco Valentino + Piazza del Mercato & OGR + Arredo urbano
	var houses_sm := StyleMesh.new()
	# San Carlo
	VillageProps.add_house(houses_sm, Vector3(-8.5, 0, 0.0), 6.2, 5.4, 2, {"wall": "plaster_rose", "roof": "roof_terracotta", "shutter": "fabric_green"})
	VillageProps.add_house(houses_sm, Vector3(8.5, 0, 0.0), 6.2, 5.4, 2, {"wall": "plaster_cream", "roof": "roof_slate", "shutter": "fabric_blue"})
	VillageProps.add_house(houses_sm, Vector3(-14.5, 0, 29.5), 6.5, 5.6, 2, {"wall": "plaster_ochre", "roof": "roof_terracotta", "rot": PI * 0.2})
	VillageProps.add_house(houses_sm, Vector3(15.5, 0, 36.2), 6.5, 5.6, 2, {"wall": "plaster_sage", "roof": "roof_slate", "rot": -PI * 0.15})
	VillageProps.add_house(houses_sm, Vector3(-15.5, 0, 5.5), 5.6, 5.4, 2, {"wall": "plaster_cream", "roof": "roof_terracotta", "rot": PI * 0.5})
	VillageProps.add_house(houses_sm, Vector3(15.5, 0, 5.5), 5.6, 5.4, 2, {"wall": "plaster_rose", "roof": "roof_terracotta", "rot": -PI * 0.5})
	# Borgo Valdocco
	VillageProps.add_house(houses_sm, Vector3(68.0, 0, 16.5), 6.2, 4.8, 2, {"wall": "plaster_ochre", "roof": "roof_terracotta", "shutter": "fabric_green"})
	VillageProps.add_house(houses_sm, Vector3(66.5, 0, 39.2), 5.8, 4.8, 2, {"wall": "plaster_cream", "roof": "roof_slate", "shutter": "fabric_blue", "rot": PI})
	VillageProps.add_house(houses_sm, Vector3(74.2, 0, 39.2), 5.6, 4.8, 2, {"wall": "plaster_terracotta", "roof": "roof_terracotta", "shutter": "fabric_green", "rot": PI})

	# Borgo Po / Lungo Po Meridionale (Incubatore Startup Torino, Residenze, Lab Droni Torino, Torrefazione Po)
	VillageProps.add_i3p_incubator(houses_sm, Vector3(-13.5, 0.0, 48.0), 0.0)
	_add_sign(street, "INCUBATORE STARTUP TORINO", Vector3(-13.5, 4.45, 51.34), 0.0, 24, Color(0.68, 0.94, 1.0))

	VillageProps.add_house(houses_sm, Vector3(-2.6, 0.0, 48.2), 6.0, 5.2, 2, {"wall": "plaster_rose", "roof": "roof_terracotta", "shutter": "fabric_green"})
	VillageProps.add_drone_lab(houses_sm, Vector3(24.0, 0.0, 48.2), 0.0)
	_add_sign(street, "LAB DRONI TORINO · AERO R&D", Vector3(24.0, 3.65, 51.32), 0.0, 22, Color(0.76, 0.95, 1.0))
	var torrefazione_venue := Node3D.new()
	torrefazione_venue.name = "TorrefazioneVenue"
	torrefazione_venue.position = Vector3(41.5, 0.0, 48.2)
	street.add_child(torrefazione_venue)

	var torr_sm := StyleMesh.new()
	VillageProps.add_shop_building(torr_sm, Vector3.ZERO, 7.6, 5.8, {
		"wall": "plaster_ochre", "floor": "tile_cafe", "awning": "awning_red", "roof": "roof_terracotta"
	})
	VillageProps.add_torrefazione_interior(torr_sm)
	VillageProps.add_table_set(torr_sm, Vector3(-2.4, 0.0, 4.8), "fabric_cream")
	VillageProps.add_parasol(torr_sm, Vector3(-2.4, 0.0, 4.8), "fabric_cream")
	VillageProps.add_table_set(torr_sm, Vector3(2.4, 0.0, 4.8), "fabric_cream")
	VillageProps.add_parasol(torr_sm, Vector3(2.4, 0.0, 4.8), "fabric_cream")
	VillageProps.spawn_mesh_and_collisions(torrefazione_venue, "TorrefazioneMesh", torr_sm, "stone")

	_add_sign(torrefazione_venue, "TORREFAZIONE PO · STORICA", Vector3(0.0, 3.12, 3.06), 0.0, 24, Color(1.0, 0.92, 0.65))

	var torr_light := OmniLight3D.new()
	torr_light.name = "TorrefazioneWarmLight"
	torr_light.position = Vector3(0.0, 2.75, 0.15)
	torr_light.light_color = Color(1.0, 0.87, 0.66)
	torr_light.light_energy = 1.65
	torr_light.omni_range = 8.0
	torr_light.shadow_enabled = false
	torrefazione_venue.add_child(torr_light)

	var barista := Node3D.new()
	barista.name = "TorrefattoreNPC"
	barista.position = Vector3(-0.45, 0.0, -1.82)
	barista.rotation.y = 0.0
	torrefazione_venue.add_child(barista)
	VillageProps.add_npc_model(barista, {
		"preset": "male_tech_vest",
		"shirt": "shirt_white",
		"pants": "pants_charcoal",
		"hair": "hair_dark",
		"hair_style": "short",
		"mustache": true
	})

	var torr_shop := StaticBody3D.new()
	torr_shop.name = "TorrefazioneShop"
	torr_shop.position = Vector3(0.0, 1.0, -0.78)
	torr_shop.collision_layer = 3
	torr_shop.collision_mask = 0
	var torr_col := CollisionShape3D.new()
	var torr_box := BoxShape3D.new()
	torr_box.size = Vector3(2.8, 1.5, 1.4)
	torr_col.shape = torr_box
	torr_shop.add_child(torr_col)
	torr_shop.set_script(load("res://scripts/world/shop_interactable.gd"))
	torr_shop.set("shop_id", "torrefazione")
	torrefazione_venue.add_child(torr_shop)
	VillageProps.add_house(houses_sm, Vector3(51.2, 0.0, 48.2), 5.8, 5.2, 2, {"wall": "plaster_cream", "roof": "roof_slate", "shutter": "fabric_blue"})

	# Parco Valentino Ovest (Laghetto delle anatre, Gazebo in ferro, 2 Ville + Dehor con ombrelloni)
	VillageProps.add_park_pond(houses_sm, Vector3(-47.5, 0, 26.8), 4.0, 3.0)
	VillageProps.add_gazebo(houses_sm, Vector3(-47.5, 0, 17.0), 2.4)
	VillageProps.add_house(houses_sm, Vector3(-34.0, 0, 16.0), 6.8, 5.6, 2, {"wall": "plaster_cream", "roof": "roof_terracotta", "shutter": "fabric_green"})
	VillageProps.add_house(houses_sm, Vector3(-28.0, 0, 26.5), 6.2, 5.2, 2, {"wall": "plaster_rose", "roof": "roof_slate", "shutter": "fabric_blue", "rot": -PI * 0.5})
	for p_tab in [Vector3(-52.8, 0, 14.8), Vector3(-52.8, 0, 17.8), Vector3(-50.2, 0, 13.8)]:
		VillageProps.add_table_set(houses_sm, p_tab, "fabric_cream")
		VillageProps.add_parasol(houses_sm, p_tab, "fabric_cream")

	# Piazza del Mercato Nord, Ufficio Postale & Coworking OGR Torino
	VillageProps.add_post_office(houses_sm, Vector3(64.8, 0, 6.2), 0.0)
	_add_sign(street, "UFFICIO POSTALE TORINO NORD", Vector3(64.8, 3.85, 10.0), 0.0, 24, Color(1.0, 0.90, 0.25))
	var poste_light := OmniLight3D.new()
	poste_light.name = "PosteInteriorLight"
	poste_light.position = Vector3(64.8, 3.55, 6.0)
	poste_light.light_color = Color(1.0, 0.94, 0.82)
	poste_light.light_energy = 1.65
	poste_light.omni_range = 10.5
	street.add_child(poste_light)
	# Terminale Poste Nord (interno lato sportello ovest X=63.4, Z=6.2)
	var poste_term := StaticBody3D.new()
	poste_term.name = "PosteTerminalStation"
	poste_term.collision_layer = 3
	poste_term.set_script(TECH_OPS_SCRIPT)
	poste_term.set("station_type", "poste_terminal")
	poste_term.set("station_title", "Terminale Logistica & Progetti Poste Nord")
	poste_term.set("prompt_message", "[E] Terminale Ufficio Postale Torino Nord")
	poste_term.position = Vector3(63.4, 1.0, 6.2)
	var pt_col := CollisionShape3D.new()
	var pt_box := BoxShape3D.new()
	pt_box.size = Vector3(0.9, 1.2, 0.8)
	pt_col.shape = pt_box
	poste_term.add_child(pt_col)
	var pt_vis := Node3D.new()
	pt_vis.name = "VisualRoot"
	var pt_sm := StyleMesh.new()
	pt_sm.box("poste_blue", Vector3(0.0, -0.05, 0.0), Vector3(0.68, 0.28, 0.48))
	pt_sm.box("screen_glow", Vector3(0.0, 0.28, 0.02), Vector3(0.56, 0.34, 0.05))
	VillageProps.spawn_mesh_and_collisions(pt_vis, "PosteTermMesh", pt_sm, "metal")
	poste_term.add_child(pt_vis)
	street.add_child(poste_term)
	# Direttore Poste Torino Nord dietro lo sportello ovest (X=62.5, Z=4.9)
	_spawn_npc(street, "PosteNPC", Vector3(62.5, 0.04, 4.9), PI * 0.22, TECH_OPS_SCRIPT, {
		"role": "poste",
		"shirt": "jacket_navy_poste",
		"pants": "pants_navy",
		"hair": "hair_brown",
		"skin": "skin",
		"glasses": true
	}, "Direttore Poste Torino Nord", Color(0.96, 0.85, 0.24), {
		"station_type": "npc_poste",
		"station_title": "Direttore Poste Torino Nord"
	})
	# Baia Assemblaggio Furgone Elettrico TO-Posta EV (interno lato est X=66.95, Z=5.75)
	var van_bay := StaticBody3D.new()
	van_bay.name = "PosteVanBay"
	van_bay.collision_layer = 3
	van_bay.set_script(TECH_OPS_SCRIPT)
	van_bay.set("station_type", "poste_van_bay")
	van_bay.set("station_title", "Baia Costruzione Furgone Elettrico TO-Posta EV")
	van_bay.set("prompt_message", "[E] Baia Furgone Postale EV")
	van_bay.position = Vector3(66.95, 0.08, 5.75)
	var vb_col := CollisionShape3D.new()
	var vb_box := BoxShape3D.new()
	vb_box.size = Vector3(2.2, 1.8, 3.6)
	vb_col.shape = vb_box
	vb_col.position = Vector3(0.0, 0.9, 0.0)
	van_bay.add_child(vb_col)
	var vb_vis := VillageProps.build_segmented_poste_van_visual()
	vb_vis.name = "VisualRoot"
	van_bay.add_child(vb_vis)
	var vb_ghost := Node3D.new()
	vb_ghost.name = "GhostRoot"
	var vbg_sm := StyleMesh.new()
	vbg_sm.box("holo_cyan", Vector3(0.0, 0.02, 0.0), Vector3(1.85, 0.04, 3.35))
	VillageProps.spawn_mesh_and_collisions(vb_ghost, "VanBayHoloPad", vbg_sm, "metal")
	van_bay.add_child(vb_ghost)
	street.add_child(van_bay)
	# Percorso Torino Tech Bike Sprint (5 portali olografici visibili a sprint attivo)
	var sprint_course := Node3D.new()
	sprint_course.name = "BikeSprintCourse"
	sprint_course.visible = false
	var gate_pts := [
		Vector3(0.0, 0.0, 26.0),
		Vector3(0.0, 0.0, 56.0),
		Vector3(26.0, 0.0, 62.8),
		Vector3(49.0, 0.0, 42.0),
		Vector3(22.0, 0.0, 18.0)
	]
	for gi in range(gate_pts.size()):
		var ring_root := Node3D.new()
		ring_root.name = "BikeSprintRing_%d" % gi
		ring_root.position = gate_pts[gi]
		var rsm := StyleMesh.new()
		rsm.box("holo_cyan", Vector3(-1.95, 1.5, 0.0), Vector3(0.18, 3.0, 0.18))
		rsm.box("holo_cyan", Vector3(1.95, 1.5, 0.0), Vector3(0.18, 3.0, 0.18))
		rsm.box("poste_yellow", Vector3(0.0, 3.05, 0.0), Vector3(4.1, 0.22, 0.22))
		VillageProps.spawn_mesh_and_collisions(ring_root, "GateMesh", rsm, "metal")
		sprint_course.add_child(ring_root)
	street.add_child(sprint_course)
	VillageProps.add_market_stall(houses_sm, Vector3(69.8, 0, -4.2), 0.0, "awning_red", "fruit")
	VillageProps.add_market_stall(houses_sm, Vector3(74.8, 0, -4.2), 0.0, "awning_yellow", "books")
	VillageProps.add_market_stall(houses_sm, Vector3(79.8, 0, -4.2), 0.0, "awning_blue", "tech")
	_add_sign(street, "MERCATO RIONALE TORINO", Vector3(74.8, 3.28, -3.55), 0.0, 26, Color(1.0, 0.94, 0.70))
	VillageProps.add_ogr_hall(houses_sm, Vector3(110.25, 0.0, 2.75), 0.0)
	_add_sign(street, "OGR TECH HUB TORINO", Vector3(96.26, 4.65, 2.75), -PI * 0.5, 30, Color(0.68, 0.94, 1.0))
	_add_sign(street, "BAY 01 · STARTUP APERTA", Vector3(102.65, 2.62, 9.06), PI, 18, Color(0.55, 1.0, 0.72))
	_add_sign(street, "POD 02 · CHIUSO (RISERVATO)", Vector3(104.05, 2.62, -3.66), 0.0, 17, Color(1.0, 0.68, 0.45))
	_add_sign(street, "POD 03 · CHIUSO (CONSORZIO)", Vector3(112.45, 2.62, -3.66), 0.0, 17, Color(1.0, 0.68, 0.45))
	_add_sign(street, "POD 04 · CHIUSO (FINTECH)", Vector3(116.65, 2.62, 9.06), PI, 17, Color(1.0, 0.68, 0.45))

	# Cancello fisico di accesso OGR (chiuso finché non completi Via Po + Officina Bellini)
	var ogr_gate := Node3D.new()
	ogr_gate.name = "OGRGateBarrier"
	ogr_gate.position = Vector3(96.15, 0.0, 2.75)

	var ogr_gate_body := StaticBody3D.new()
	ogr_gate_body.name = "OGRGateBody"
	ogr_gate_body.collision_layer = 1
	ogr_gate_body.collision_mask = 0
	var ogr_gate_col := CollisionShape3D.new()
	ogr_gate_col.name = "Collider"
	ogr_gate_col.position = Vector3(0.0, 1.4, 0.0)
	var ogr_gate_box := BoxShape3D.new()
	ogr_gate_box.size = Vector3(0.35, 2.8, 4.9)
	ogr_gate_col.shape = ogr_gate_box
	ogr_gate_body.add_child(ogr_gate_col)
	ogr_gate.add_child(ogr_gate_body)

	var gate_vis := Node3D.new()
	gate_vis.name = "GateVisual"
	var g_sm := StyleMesh.new()
	g_sm.box("iron", Vector3(0.0, 0.85, -2.25), Vector3(0.14, 1.70, 0.14))
	g_sm.box("iron", Vector3(0.0, 0.85, 2.25), Vector3(0.14, 1.70, 0.14))
	g_sm.box("safety_yellow", Vector3(0.0, 0.78, 0.0), Vector3(0.10, 0.14, 4.50))
	g_sm.box("safety_yellow", Vector3(0.0, 1.28, 0.0), Vector3(0.10, 0.14, 4.50))
	g_sm.box("fabric_red", Vector3(-0.08, 1.38, 0.0), Vector3(0.06, 0.42, 1.65))
	var g_mi := MeshInstance3D.new()
	g_mi.mesh = g_sm.to_mesh(Callable(VillageMaterials, "mat"))
	gate_vis.add_child(g_mi)
	_add_sign(gate_vis, "ACCESSO OGR BLOCCATO\nCompleta Via Po & Officina Bellini", Vector3(-0.22, 1.95, 0.0), -PI * 0.5, 20, Color(1.0, 0.58, 0.42))
	ogr_gate.add_child(gate_vis)

	var open_banner := Label3D.new()
	open_banner.name = "OpenBanner"
	open_banner.text = "★ OGR TECH HUB APERTO ★"
	open_banner.position = Vector3(-0.20, 3.35, 0.0)
	open_banner.rotation.y = -PI * 0.5
	open_banner.font_size = 20
	open_banner.pixel_size = 0.008
	open_banner.modulate = Color(0.45, 0.96, 1.0)
	open_banner.outline_size = 6
	open_banner.outline_modulate = Color(0.06, 0.08, 0.12, 1.0)
	ogr_gate.add_child(open_banner)

	ogr_gate.set_script(OGR_GATE_SYNC_SCRIPT)
	street.add_child(ogr_gate)

	# Referente OGR Enterprise (Ing. Andrea Viale) & 8 postazioni coworking dinamiche per fascia oraria
	_spawn_npc(street, "AndreaVialeNPC", Vector3(104.8, 0.04, 2.2), -PI * 0.5, OGR_VIALE_SCRIPT, {
		"shirt": "shirt_white", "pants": "suit_navy", "shoes": "shoe_black",
		"vest": "suit_navy", "tie": "shirt_sky",
		"hair": "hair_salt", "iris": "iris_blue", "glasses": true
	}, "Ing. Andrea Viale\n★ OGR Tech Hub ★", Color(0.55, 0.94, 1.0))

	var ogr_cw := Node3D.new()
	ogr_cw.name = "OGRCoworkers"
	street.add_child(ogr_cw)
	var cw_spots := [
		{"name": "CoworkerSeated", "pos": Vector3(107.274, 0.04, -2.41), "rot": 0.0, "style": {"seated": true, "typing": true, "female": true, "shirt": "shirt_ruby", "pants": "denim", "hair": "hair_auburn", "hair_style": "ponytail"}},
		{"name": "CoworkerSeated_1", "pos": Vector3(109.626, 0.04, -2.41), "rot": 0.0, "style": {"seated": true, "typing": true, "shirt": "shirt_sky", "pants": "pants_charcoal", "hair": "hair_dark", "hair_style": "short", "glasses": true}},
		{"name": "CoworkerSeated_2", "pos": Vector3(107.274, 0.04, -0.29), "rot": PI, "style": {"seated": true, "typing": true, "female": true, "shirt": "sweater_mustard", "pants": "denim", "hair": "hair_blonde", "hair_style": "bob"}},
		{"name": "CoworkerSeated_3", "pos": Vector3(109.626, 0.04, -0.29), "rot": PI, "style": {"seated": true, "typing": true, "shirt": "hoodie_teal", "pants": "pants_navy", "hair": "hair_brown", "hair_style": "quiff"}},
		{"name": "CoworkerSeated_4", "pos": Vector3(110.874, 0.04, 5.79), "rot": 0.0, "style": {"seated": true, "typing": true, "shirt": "shirt_olive_sage", "pants": "pants_chino", "hair": "hair_salt", "glasses": true}},
		{"name": "CoworkerSeated_5", "pos": Vector3(113.226, 0.04, 5.79), "rot": 0.0, "style": {"seated": true, "typing": true, "female": true, "shirt": "shirt_plum", "pants": "pants_charcoal", "hair": "hair_chestnut", "hair_style": "ponytail"}},
		{"name": "CoworkerSeated_6", "pos": Vector3(110.874, 0.04, 7.91), "rot": PI, "style": {"seated": true, "typing": true, "shirt": "sweater_terracotta", "pants": "denim", "hair": "hair_dark"}},
		{"name": "CoworkerSeated_7", "pos": Vector3(113.226, 0.04, 7.91), "rot": PI, "style": {"seated": true, "typing": true, "female": true, "shirt": "shirt_stripe_mint", "pants": "pants_khaki", "hair": "hair_brown", "hair_style": "bob", "glasses": true}}
	]
	for cw_def in cw_spots:
		var cwn := Node3D.new()
		cwn.name = str(cw_def["name"])
		cwn.position = cw_def["pos"]
		cwn.rotation.y = float(cw_def["rot"])
		ogr_cw.add_child(cwn)
		VillageProps.add_npc_model(cwn, cw_def["style"])
	var cw2 := Node3D.new()
	cw2.name = "CoworkerPod1"
	cw2.position = Vector3(103.6, 0.04, 10.35)
	cw2.rotation.y = PI * 0.85
	ogr_cw.add_child(cw2)
	VillageProps.add_npc_model(cw2, {"shirt": "hoodie_teal", "pants": "denim", "shoes": "sneaker_white", "hair": "hair_dark", "hair_style": "quiff", "glasses": true})

	# Luce diffusa dai lucernari della navata OGR (2 ampie luci ben distanziate)
	for lx in [103.5, 117.5]:
		_add_omni(street, Vector3(lx, 5.4, 2.75), Color(0.95, 0.98, 1.0), 0.78, 16.0)

	# Fontana al centro della Piazzetta San Carlo (0, 0, 21.0)
	VillageProps.add_fountain(houses_sm, Vector3(0, 0, 21.0))
	VillageProps.add_fountain_particles(street, "FountainWaterParticles", Vector3(0, 1.98, 21.0), false)
	VillageProps.add_fountain_particles(street, "PondWaterParticles", Vector3(-47.5, 0.58, 26.8), true)

	# Panchine e tavolini nei cinque quartieri + Lungo Po Murazzi
	VillageProps.add_bench(houses_sm, Vector3(-4.2, 0, 21.0), PI * 0.5)
	VillageProps.add_bench(houses_sm, Vector3(4.2, 0, 21.0), -PI * 0.5)
	VillageProps.add_bench(houses_sm, Vector3(0.0, 0, 16.8), 0.0)
	VillageProps.add_bench(houses_sm, Vector3(-7.5, 0, 29.5), 0.0)
	VillageProps.add_bench(houses_sm, Vector3(4.3, 0, 35.6), PI * 0.5)
	VillageProps.add_bench(houses_sm, Vector3(65.2, 0, 22.8), PI * 0.5)
	VillageProps.add_bench(houses_sm, Vector3(71.8, 0, 22.8), -PI * 0.5)
	VillageProps.add_bench(houses_sm, Vector3(-41.0, 0, 26.8), PI * 0.5)
	VillageProps.add_bench(houses_sm, Vector3(-42.5, 0, 33.8), 0.0)
	VillageProps.add_bench(houses_sm, Vector3(-34.5, 0, 34.4), 0.0)
	VillageProps.add_bench(houses_sm, Vector3(73.5, 0, 2.2), PI * 0.5)
	VillageProps.add_bench(houses_sm, Vector3(2.4, 0, 47.0), PI * 0.5)
	VillageProps.add_bench(houses_sm, Vector3(14.0, 0, 47.0), -PI * 0.5)
	for bx_po in [-12.0, 0.0, 26.0, 39.0]:
		VillageProps.add_bench(houses_sm, Vector3(bx_po, 0, 64.0), 0.0)
	VillageProps.add_table_set(houses_sm, Vector3(86.2, 0, -0.5), "fabric_blue")
	VillageProps.add_parasol(houses_sm, Vector3(86.2, 0, -0.5), "fabric_cream")

	# Tutti i lampioni torinesi mantengono il globo emissivo caldo notturno, mentre i punti luce reali sono spaziati >=18m
	for lp in [
		Vector3(-3.6, 0, 4.8), Vector3(3.6, 0, 4.8),
		Vector3(-3.6, 0, 11.8), Vector3(3.6, 0, 11.8),
		Vector3(-8.6, 0, 16.0), Vector3(8.6, 0, 16.0), Vector3(-6.2, 0, 21.0), Vector3(6.2, 0, 21.0),
		Vector3(-8.6, 0, 26.0), Vector3(8.6, 0, 24.4),
		Vector3(23.0, 0, 24.6), Vector3(32.0, 0, 24.6), Vector3(43.0, 0, 31.4),
		Vector3(46.8, 0, 24.6), Vector3(55.2, 0, 24.6), Vector3(63.5, 0, 24.6), Vector3(63.5, 0, 31.4),
		Vector3(77.5, 0, 23.0), Vector3(77.5, 0, 32.5),
		Vector3(-30.0, 0, 35.0), Vector3(-35.2, 0, 34.2), Vector3(-43.0, 0, 22.8), Vector3(-38.2, 0, 14.2), Vector3(-52.5, 0, 32.8), Vector3(-47.2, 0, 25.0),
		Vector3(70.5, 0, 12.2), Vector3(85.2, 0, 12.2), Vector3(71.5, 0, -1.5), Vector3(85.5, 0, -1.5), Vector3(59.8, 0, 8.8), Vector3(93.0, 0, 5.5),
		Vector3(2.6, 0, 44.5), Vector3(13.8, 0, 44.5), Vector3(-11.5, 0, 54.0), Vector3(24.0, 0, 54.0), Vector3(41.5, 0, 54.0),
		Vector3(-18.0, 0, 60.9), Vector3(-5.0, 0, 60.9), Vector3(5.0, 0, 60.9),
		Vector3(19.0, 0, 60.9), Vector3(32.0, 0, 60.9), Vector3(46.0, 0, 60.9), Vector3(55.5, 0, 60.9)
	]:
		VillageProps.add_lamp(houses_sm, lp)

	# Layer luce calda distrettuale anti-flicker (ogni borgo illuminato omogeneamente entro ~100m, max <= 6 luci per chunk!)
	var district_lamps := [
		[Vector3(0.0, 4.4, 7.2), 14.5],
		[Vector3(0.0, 4.6, 21.0), 16.5],
		[Vector3(-10.5, 4.2, 20.5), 12.5],
		[Vector3(10.5, 4.2, 20.5), 12.5],
		[Vector3(0.0, 4.4, 34.5), 13.5],
		[Vector3(28.5, 4.4, 28.0), 15.5],
		[Vector3(48.5, 4.4, 28.0), 15.5],
		[Vector3(-33.5, 4.4, 31.5), 15.0],
		[Vector3(-48.0, 4.4, 26.8), 16.0],
		[Vector3(-41.5, 4.4, 14.5), 14.0],
		[Vector3(65.0, 4.4, 24.5), 14.5],
		[Vector3(74.8, 4.4, 33.0), 14.5],
		[Vector3(78.5, 4.4, 5.5), 15.5],
		[Vector3(68.5, 4.2, -2.0), 13.5],
		[Vector3(82.0, 4.4, -22.5), 17.0],
		[Vector3(-11.5, 4.4, 59.5), 16.0],
		[Vector3(8.2, 4.4, 52.0), 15.5],
		[Vector3(26.0, 4.4, 59.5), 16.0],
		[Vector3(45.0, 4.4, 59.5), 16.0],
		[Vector3(58.0, 4.4, 121.0), 16.0]
	]
	for dl in district_lamps:
		_add_omni(street, dl[0], Color(1.0, 0.88, 0.62), 0.0, float(dl[1]), "day_night_lamp")

	# Alberi e cespugli (San Carlo, Valdocco, Parco Valentino, Mercato Nord, Borgo Po)
	var trees := [
		[Vector3(-5.8, 0, 15.2), 11, 1.05],
		[Vector3(-8.5, 0, 26.5), 12, 1.15],
		[Vector3(4.4, 0, 39.5), 13, 1.10],
		[Vector3(-10.8, 0, 31.5), 14, 1.25],
		[Vector3(13.8, 0, 26.2), 15, 1.20],
		[Vector3(-12.5, 0, -4.5), 16, 1.15],
		[Vector3(12.5, 0, -4.5), 17, 1.10],
		[Vector3(-19.0, 0, 20.5), 18, 1.30],
		[Vector3(19.0, 0, 20.5), 19, 1.25],
		[Vector3(29.0, 0, 22.4), 21, 1.15],
		[Vector3(37.5, 0, 33.8), 22, 1.20],
		[Vector3(45.5, 0, 22.4), 23, 1.15],
		[Vector3(56.0, 0, 33.8), 24, 1.25],
		[Vector3(64.2, 0, 20.0), 25, 1.05],
		[Vector3(72.6, 0, 19.6), 26, 1.10],
		[Vector3(84.5, 0, 17.5), 27, 1.25],
		[Vector3(84.5, 0, 38.5), 28, 1.20],
		[Vector3(-52.8, 0, 20.5), 31, 1.25],
		[Vector3(-52.8, 0, 33.5), 32, 1.30],
		[Vector3(-53.2, 0, 24.5), 33, 1.15],
		[Vector3(-33.5, 0, 23.5), 34, 1.10],
		[Vector3(-41.5, 0, 39.8), 35, 1.25],
		[Vector3(-28.0, 0, 39.8), 36, 1.18],
		[Vector3(63.2, 0, -4.5), 41, 1.20],
		[Vector3(67.2, 0, -6.5), 42, 1.15],
		[Vector3(90.5, 0, -6.2), 43, 1.25],
		[Vector3(91.5, 0, 11.4), 44, 1.15],
		[Vector3(-21.2, 0, 52.5), 51, 1.20],
		[Vector3(16.6, 0, 46.5), 52, 1.15],
		[Vector3(33.0, 0, 46.5), 53, 1.20],
		[Vector3(53.2, 0, 52.5), 54, 1.15]
	]
	for t in trees:
		VillageProps.add_tree(houses_sm, t[0], t[1], t[2])
	for bp in [
		Vector3(-3.4, 0, 14.5), Vector3(3.4, 0, 14.5),
		Vector3(-5.5, 0, 28.2), Vector3(4.4, 0, 38.8),
		Vector3(-11.2, 0, 15.6), Vector3(11.2, 0, 15.6),
		Vector3(27.0, 0, 32.4), Vector3(46.2, 0, 23.6),
		Vector3(64.5, 0, 33.5),
		Vector3(-51.5, 0, 21.5), Vector3(-34.2, 0, 32.8),
		Vector3(68.2, 0, -1.8), Vector3(87.0, 0, -6.2),
		Vector3(-18.5, 0, 64.5), Vector3(12.2, 0, 64.5), Vector3(19.8, 0, 64.5), Vector3(48.5, 0, 64.5)
	]:
		VillageProps.add_bush(houses_sm, bp, int(absf(bp.x) * 3), 0.95)

	VillageProps.spawn_chunked_mesh_and_collisions(street, "BorgoPropsAndHouses", houses_sm, "stone")

	# 6. Auto parcheggiate affiancate nei due slarghi laterali + Furgone Consegne Valdocco + Viale Lungo Po
	var street_props := Node3D.new()
	street_props.name = "StreetProps"
	street.add_child(street_props)

	var cars := [
		{"name": "CarHatchback", "pos": Vector3(-14.2, 0.0, 11.8), "rot": 0.0, "color": "car_red", "van": false},
		{"name": "CarSedan", "pos": Vector3(-17.2, 0.0, 11.8), "rot": PI, "color": "car_blue", "van": false},
		{"name": "CarTaxi", "pos": Vector3(13.6, 0.0, 11.8), "rot": 0.0, "color": "car_cream", "van": false},
		{"name": "CarStationWagon", "pos": Vector3(16.6, 0.0, 11.8), "rot": PI, "color": "car_sage", "van": false},
		{"name": "DeliveryVanValdocco", "pos": Vector3(43.0, 0.0, 22.8), "rot": PI * 0.5, "color": "car_cream", "van": true},
	]
	for c in cars:
		var c_sm := StyleMesh.new()
		if c.get("van", false):
			VillageProps.add_delivery_van(c_sm, Vector3.ZERO, c["rot"], c["color"])
		else:
			VillageProps.add_car(c_sm, Vector3.ZERO, c["rot"], c["color"])
		var c_node := VillageProps.spawn_mesh_and_collisions(street_props, c["name"], c_sm, "stone")
		c_node.position = c["pos"]

	# 6b. Storici Toret (fontanelle torinesi) su piazzole ordinate in tutti e 6 i borghetti
	var props_dir := Node3D.new()
	props_dir.name = "Props"
	street.add_child(props_dir)
	var tourets := [
		{"name": "Touret_SanCarlo", "pos": Vector3(-6.8, 0.0, 16.8), "rot": 0.0, "label": "Toret San Carlo"},
		{"name": "Touret_Parco", "pos": Vector3(-42.6, 0.0, 30.8), "rot": PI * 0.5, "label": "Toret Parco Valentino"},
		{"name": "Touret_Miniera", "pos": Vector3(-37.6, 0.0, -8.8), "rot": -PI * 0.5, "label": "Toret Miniera Alpina"},
		{"name": "Touret_Valdocco", "pos": Vector3(73.2, 0.0, 34.4), "rot": PI, "label": "Toret Borgo Valdocco"},
		{"name": "Touret_Mercato", "pos": Vector3(70.5, 0.0, 11.8), "rot": 0.0, "label": "Toret Mercato Nord"},
		{"name": "Touret_BorgoPo", "pos": Vector3(11.8, 0.0, 62.6), "rot": PI * 0.5, "label": "Toret Borgo Po"}
	]
	for tr in tourets:
		VillageProps.add_toret_fountain(props_dir, tr["name"], tr["pos"], float(tr["rot"]), 1.30, tr["label"])

	# 6c. Mole Antonelliana all'orizzonte oltre il Po (visibile da Torino giorno e notte)
	var mole_sm := StyleMesh.new()
	VillageProps.add_mole_antonelliana(mole_sm, Vector3.ZERO, 0.0, 78.0)
	var mole_node := VillageProps.spawn_mesh_and_collisions(street, "MoleAntonelliana", mole_sm, "stone")
	mole_node.position = Vector3(44.0, 0.0, 140.0)
	mole_node.rotation.y = 0.34
	var mole_mesh := mole_node.get_node_or_null("MoleAntonellianaMesh") as MeshInstance3D
	if mole_mesh != null:
		mole_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_omni(mole_node, Vector3(0.0, 48.0, -4.0), Color(1.0, 0.86, 0.54), 0.0, 28.0, "day_night_lamp")
	_add_omni(mole_node, Vector3(0.0, 22.0, -9.5), Color(1.0, 0.84, 0.56), 0.0, 28.0, "day_night_lamp")

	# 7. Bacheche Lavori Rapidi + 24 Punti Attività Ripetibili (SideJobs)
	_build_side_jobs_world(street)

	# 8. Post-OGR Tech Ops (Polo Materiali, Robot MK1/MK2, Lab Droni, Incubatore, Mobilità, CityLife)
	_build_post_ogr_and_city_life(street)


static func _build_side_jobs_world(street: Node3D) -> void:
	var sj_holder := Node3D.new()
	sj_holder.name = "SideJobsWorld"
	street.add_child(sj_holder)

	var props_sm := StyleMesh.new()
	var bacheche := [
		{"name": "BachecaSanCarlo", "pos": Vector3(7.2, 0.0, 18.0), "rot": -PI * 0.35},
		{"name": "BachecaMercato", "pos": Vector3(74.2, 0.0, 10.6), "rot": PI * 0.18}
	]
	for b in bacheche:
		VillageProps.add_bacheca(props_sm, b["pos"], b["rot"])
		_add_sign(sj_holder, "★ BACHECA LAVORI ★", b["pos"] + Vector3(0, 2.60, 0), b["rot"], 20, Color(1.0, 0.92, 0.45))
		var bb := StaticBody3D.new()
		bb.name = b["name"]
		bb.position = b["pos"] + Vector3(0, 1.15, 0)
		bb.rotation.y = b["rot"]
		bb.set_script(SIDEJOB_SCRIPT)
		bb.set("spot_kind", "bacheca")
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.8, 1.6, 0.9)
		cs.shape = box
		bb.add_child(cs)
		sj_holder.add_child(bb)

	var spot_rots := {
		"mailbox_sancarlo_ovest": 0.0,
		"mailbox_sancarlo_est": 0.0,
		"mailbox_parco_villa_nord": 0.0,
		"mailbox_parco_villa_sud": -PI * 0.5,
		"mailbox_valdocco_casa": 0.0,
		"mailbox_mercato_nord": -PI * 0.5,
		"mailbox_borgopo_i3p": 0.0,
		"mailbox_torrefazione_po": 0.0,
		"repair_cab_via_po": PI * 0.5,
		"repair_cab_parco": PI,
		"repair_cab_valdocco": PI * 0.5,
		"repair_cab_mercato": PI * 0.5,
		"repair_cab_borgopo": 0.0,
		"crate_hub_poste": 0.2,
		"crate_drop_mercato": 0.0,
		"crate_hub_furgone": PI * 0.5,
		"crate_drop_officina": -PI * 0.5
	}

	for spot_id in SideJobManager.DEFAULT_SPOTS:
		var info: Dictionary = SideJobManager.DEFAULT_SPOTS[spot_id]
		var pos: Vector3 = info["pos"]
		var kind: String = str(info["kind"])
		var lbl: String = str(info["label"])
		var rot: float = float(spot_rots.get(spot_id, 0.0))

		if kind == "mailbox":
			VillageProps.add_mailbox(props_sm, pos, rot)
		elif kind == "repair":
			VillageProps.add_fiber_cabinet(props_sm, pos, rot)
		elif kind == "crate_pickup":
			VillageProps.add_cargo_pallet(props_sm, pos, rot, false)
		elif kind == "crate_drop":
			VillageProps.add_cargo_pallet(props_sm, pos, rot, true)

		var sb := StaticBody3D.new()
		sb.name = "SideSpot_" + str(spot_id)
		sb.position = pos + Vector3(0, 0.95, 0)
		sb.set_script(SIDEJOB_SCRIPT)
		sb.set("spot_kind", "spot")
		sb.set("spot_id", str(spot_id))
		sb.set("spot_title", lbl)
		sb.set("spot_type", kind)

		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.5, 1.8, 1.5)
		cs.shape = box
		sb.add_child(cs)

		var beacon := Node3D.new()
		beacon.name = "Beacon"
		var bsm := StyleMesh.new()
		bsm.cyl("ghost_pad", Vector3(0, -0.89, 0), 0.58, 0.58, 0.06, 12)
		bsm.ellipsoid("cyan_accent", Vector3(0, 0.95, 0), Vector3(0.18, 0.28, 0.18), 6, 10)
		var bmi := MeshInstance3D.new()
		bmi.mesh = bsm.to_mesh(Callable(VillageMaterials, "mat"))
		beacon.add_child(bmi)
		beacon.visible = false
		sb.add_child(beacon)
		sb.set("beacon_path", NodePath("Beacon"))

		sj_holder.add_child(sb)

	VillageProps.spawn_mesh_and_collisions(sj_holder, "SideJobPropsMesh", props_sm, "stone")

# ------------------------------------------------------------------ Helpers nodi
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

static func _spawn_factory_ghost(parent: Node3D, node_name: String, build_ready: Callable, build_locked: Callable) -> Node3D:
	var holder := Node3D.new()
	holder.name = node_name
	parent.add_child(holder)

	var sm_r := StyleMesh.new()
	build_ready.call(sm_r)
	var mi_r := MeshInstance3D.new()
	mi_r.name = "Ready"
	mi_r.mesh = sm_r.to_mesh(Callable(VillageMaterials, "mat"))
	mi_r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi_r.visible = false
	holder.add_child(mi_r)

	var sm_l := StyleMesh.new()
	build_locked.call(sm_l)
	var mi_l := MeshInstance3D.new()
	mi_l.name = "Locked"
	mi_l.mesh = sm_l.to_mesh(Callable(VillageMaterials, "mat"))
	mi_l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi_l.visible = true
	holder.add_child(mi_l)
	return holder

static func _spawn_factory_interactable(parent: Node3D, node_name: String, pos: Vector3, props: Dictionary, with_beacon: bool, box_size: Vector3 = Vector3(1.1, 1.25, 1.1)) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.name = node_name
	sb.position = pos
	sb.set_script(FACTORY_ITEM_SCRIPT)
	for k in props:
		sb.set(k, props[k])
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = box_size
	cs.shape = box
	sb.add_child(cs)

	if with_beacon:
		var beacon := Node3D.new()
		beacon.name = "Beacon"
		var bsm := StyleMesh.new()
		bsm.cyl("safety_yellow", Vector3(0, -1.00, 0), 0.34, 0.34, 0.05, 12)
		bsm.ellipsoid("cyan_accent", Vector3(0, 0.15, 0), Vector3(0.14, 0.22, 0.14), 6, 10)
		var bmi := MeshInstance3D.new()
		bmi.mesh = bsm.to_mesh(Callable(VillageMaterials, "mat"))
		beacon.add_child(bmi)
		sb.add_child(beacon)
		sb.set("beacon_path", NodePath("Beacon"))

	parent.add_child(sb)
	return sb

static func _spawn_npc(parent: Node3D, node_name: String, pos: Vector3, rot_y: float, script_res: Script, style: Dictionary, tag_txt: String, tag_col: Color, extra_props: Dictionary = {}) -> StaticBody3D:
	var npc := StaticBody3D.new()
	npc.name = node_name
	npc.position = pos
	npc.rotation.y = rot_y
	npc.collision_layer = 3
	npc.collision_mask = 0
	npc.set_script(script_res)
	for k in extra_props:
		npc.set(k, extra_props[k])
	var cs := CollisionShape3D.new()
	cs.position = Vector3(0, 0.95, 0)
	var cap := CapsuleShape3D.new()
	cap.radius = 0.40
	cap.height = 1.90
	cs.shape = cap
	npc.add_child(cs)

	VillageProps.add_npc_model(npc, style)

	var tag := Label3D.new()
	tag.name = "NameTag"
	tag.position = Vector3(0, 2.05, 0)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.text = tag_txt
	tag.font_size = 18
	tag.modulate = tag_col
	tag.outline_size = 5
	tag.outline_modulate = Color(0.1, 0.1, 0.1, 1.0)
	npc.add_child(tag)

	parent.add_child(npc)
	return npc

static func _add_garden_wall(sm: StyleMesh, center: Vector3, size: Vector3) -> void:
	sm.box("wall_garden", center, size, {"col": true, "surface": "stone"})
	var cap_sx := size.x if size.x >= size.z else size.x + 0.14
	var cap_sz := size.z + 0.14 if size.x >= size.z else size.z
	sm.box("brick", Vector3(center.x, center.y + size.y * 0.5 + 0.045, center.z), Vector3(cap_sx, 0.09, cap_sz))

static func _scatter_grass_tufts(sm: StyleMesh) -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 202611

	# 1. Parco Valentino: lungo muretti, alberi, laghetto e sentieri in ghiaia (esclude varco Miniera Nord X=-44.5..-38.5)
	for px in range(-54, -25, 3):
		if px < -45 or px > -38:
			sm.grass_tuft("grass_tuft", Vector3(float(px) + rnd.randf_range(-0.4, 0.4), 0.0, 12.45), rnd.randf_range(0.75, 1.15), rnd.randf() * TAU)
		sm.grass_tuft("grass_tuft", Vector3(float(px) + rnd.randf_range(-0.4, 0.4), 0.0, 41.50), rnd.randf_range(0.75, 1.15), rnd.randf() * TAU)
	for pz in range(14, 41, 3):
		sm.grass_tuft("grass_tuft", Vector3(-55.52, 0.0, float(pz) + rnd.randf_range(-0.4, 0.4)), rnd.randf_range(0.80, 1.18), rnd.randf() * TAU)
	for k in range(18):
		var a := TAU * float(k) / 18.0
		if cos(a) > 0.65:
			continue # lascia libero il pontile in legno a Est (+X)
		var rp := Vector3(-47.5 + cos(a) * 4.65, 0.0, 26.8 + sin(a) * 4.55)
		sm.grass_tuft("grass_tuft", rp, rnd.randf_range(0.72, 1.12), a + 0.4)
	for wp in [
		Vector3(-52.8, 0, 34.4), Vector3(-51.6, 0, 35.1), Vector3(-53.4, 0, 33.2),
		Vector3(-42.5, 0, 34.2), Vector3(-39.0, 0, 31.8), Vector3(-35.2, 0, 33.5),
		Vector3(-42.0, 0, 22.8), Vector3(-40.2, 0, 19.3), Vector3(-52.2, 0, 21.4)
	]:
		sm.grass_tuft("grass_tuft", wp, rnd.randf_range(0.85, 1.25), rnd.randf() * TAU)

	# 2. Viale Est: ciuffi ai piedi dei cordoli stradali in granito & slargo ghiaia (come Rif 5)
	for vx in range(25, 61, 2):
		var fx := float(vx) + rnd.randf_range(-0.25, 0.25)
		if fx < 36.8 or fx > 46.2:
			sm.grass_tuft("grass_tuft", Vector3(fx, 0.0, 24.76), rnd.randf_range(0.46, 0.72), rnd.randf() * TAU)
		sm.grass_tuft("grass_tuft", Vector3(fx, 0.0, 31.24), rnd.randf_range(0.46, 0.72), rnd.randf() * TAU)
	for gx in range(36, 47, 2):
		sm.grass_tuft("grass_tuft", Vector3(float(gx), 0.0, 20.82), rnd.randf_range(0.58, 0.85), rnd.randf() * TAU)

	# 3. Piazzetta San Carlo & Borgo Po: ciuffetti discreti lungo muretti (esclude varco Sud X=4..12)
	for cp in [
		Vector3(-6.8, 0, 17.8), Vector3(-2.8, 0, 24.8), Vector3(3.8, 0, 23.6),
		Vector3(7.6, 0, 24.4), Vector3(1.6, 0, 14.3), Vector3(-8.4, 0, 22.6),
		Vector3(-4.4, 0, 22.2), Vector3(4.5, 0, 19.6), Vector3(-6.2, 0, 28.4),
		Vector3(68.2, 0, 23.9), Vector3(69.1, 0, 21.8), Vector3(72.0, 0, 31.8)
	]:
		sm.grass_tuft("grass_tuft", cp, rnd.randf_range(0.42, 0.60), rnd.randf() * TAU)
	for kx in range(-22, 23, 5):
		sm.grass_tuft("grass_tuft", Vector3(float(kx), 0.0, -8.52), rnd.randf_range(0.68, 0.95), rnd.randf() * TAU)
		if kx >= 4 and kx <= 12:
			continue
		sm.grass_tuft("grass_tuft", Vector3(float(kx), 0.0, 41.52), rnd.randf_range(0.68, 0.95), rnd.randf() * TAU)
	for kx_bp in range(-20, 55, 6):
		if kx_bp >= 4 and kx_bp <= 12:
			continue
		sm.grass_tuft("grass_tuft", Vector3(float(kx_bp), 0.0, 42.48), rnd.randf_range(0.64, 0.92), rnd.randf() * TAU)
	for vx_po in [-16.0, -4.0, 18.0, 31.0, 47.0]:
		sm.grass_tuft("grass_tuft", Vector3(vx_po, 0.0, 54.82), rnd.randf_range(0.52, 0.80), rnd.randf() * TAU)


static func _build_post_ogr_and_city_life(street: Node3D) -> void:
	# 1. MINIERA ALPINA · POLO ESTRATTIVO VAL DI SUSA (Nord-Ovest verso le Alpi: X=-67..-27, Z=-39..-5)
	# Accessibile dal nuovo arco Nord di Parco Valentino (X=-41.5, Z=12.0), fuori dai corridoi San Carlo/Valdocco/OGR.
	var yard := Node3D.new()
	yard.name = "OGRTechOpsYard"

	var ysm := StyleMesh.new()
	# Terreno cava in terra battuta & ghiaia compatta + area di manovra davanti alla raffineria e alle robot pads
	ysm.box("quarry_dirt", Vector3(-47.0, -0.028, -22.0), Vector3(40.0, 0.05, 34.0), {"col": true, "surface": "stone"})
	ysm.box("gravel", Vector3(-41.5, -0.022, -7.0), Vector3(6.2, 0.05, 5.2))

	# Barriere di sicurezza e muretti di cava sul lato Sud (lasciano aperto il varco carraio X=-44.5..-38.5!)
	for seg_x in [[-55.75, 22.5], [-32.75, 11.5]]:
		var sx := float(seg_x[0])
		var sw := float(seg_x[1])
		ysm.box("stone_dark", Vector3(sx, 0.55, -5.0), Vector3(sw, 1.10, 0.52), {"col": true, "surface": "stone"})
		ysm.box("safety_yellow", Vector3(sx, 1.14, -5.0), Vector3(sw, 0.08, 0.56))
	for pz_fence in [-22.0]:
		ysm.box("stone_dark", Vector3(-67.0, 0.55, pz_fence), Vector3(0.55, 1.10, 34.0), {"col": true, "surface": "stone"})
		ysm.box("stone_dark", Vector3(-27.0, 0.55, pz_fence), Vector3(0.55, 1.10, 34.0), {"col": true, "surface": "stone"})

	# Massicci alpini e scarpate rocciose scolpite dietro e ai lati della cava (niente muri a mattoni rettangolari!)
	ysm.mountain_peak("quarry_rock", Vector3(-60.5, -0.2, -46.0), 28.0, 16.0, 9.8, 401)
	ysm.mountain_peak("alpine_peak", Vector3(-46.0, -0.2, -48.5), 26.0, 17.5, 11.8, 402)
	ysm.mountain_peak("quarry_rock", Vector3(-31.5, -0.2, -46.0), 27.0, 16.0, 9.4, 403)
	ysm.mountain_peak("quarry_slate", Vector3(-70.0, -0.2, -29.5), 11.5, 29.0, 7.8, 404)
	ysm.mountain_peak("quarry_slate", Vector3(-23.5, -0.2, -31.5), 10.5, 23.0, 6.8, 405)
	# Gradoni rocciosi irregolari + contrafforti naturali lungo i bordi (lasciano libera la bocca X=-48.5..-43.5)
	for rb in [
		[Vector3(-62.5, 1.1, -40.2), Vector3(6.2, 2.2, 2.6), "quarry_rock", 41],
		[Vector3(-54.2, 1.3, -40.4), Vector3(5.6, 2.6, 2.8), "quarry_slate", 42],
		[Vector3(-37.8, 1.2, -40.4), Vector3(5.8, 2.4, 2.8), "quarry_slate", 43],
		[Vector3(-30.0, 1.0, -40.0), Vector3(6.0, 2.0, 2.6), "quarry_rock", 44],
		[Vector3(-66.5, 1.2, -34.0), Vector3(3.2, 2.4, 5.4), "quarry_slate", 45],
		[Vector3(-66.8, 1.0, -24.0), Vector3(2.8, 2.0, 4.8), "quarry_rock", 46],
		[Vector3(-27.2, 1.1, -33.0), Vector3(3.0, 2.2, 5.2), "quarry_slate", 47],
	]:
		ysm.blob(rb[2], rb[0], rb[1] * 0.62, 5, 8, 0.28, int(rb[3]))
	# Collider perimetrali puliti dietro le pareti della cava (lasciano accessibile la bocca fino Z=-39.0)
	ysm.add_collider_box(Vector3(-57.5, 3.0, -40.6), Vector3(19.0, 6.0, 2.4))
	ysm.add_collider_box(Vector3(-34.5, 3.0, -40.6), Vector3(17.5, 6.0, 2.4))
	ysm.add_collider_box(Vector3(-46.0, 3.0, -44.2), Vector3(14.0, 6.0, 2.4))
	ysm.add_collider_box(Vector3(-68.2, 3.0, -23.0), Vector3(2.6, 6.0, 34.0))
	ysm.add_collider_box(Vector3(-25.8, 3.0, -23.0), Vector3(2.6, 6.0, 34.0))

	# Rocce scolpite naturali lungo il piede delle scarpate della cava
	var rock_outcrops := [
		[Vector3(-64.0, 0.7, -37.2), Vector3(2.4, 1.4, 1.8), "quarry_rock", 3],
		[Vector3(-53.2, 0.8, -38.8), Vector3(2.1, 1.5, 1.6), "quarry_slate", 9],
		[Vector3(-33.0, 0.8, -38.6), Vector3(2.2, 1.5, 1.7), "quarry_rock", 14],
		[Vector3(-28.4, 0.7, -34.0), Vector3(1.8, 1.4, 2.0), "quarry_slate", 21],
		[Vector3(-64.8, 0.7, -21.0), Vector3(1.9, 1.2, 2.2), "quarry_rock", 27],
	]
	for ro in rock_outcrops:
		ysm.blob(ro[2], ro[0], ro[1], 5, 8, 0.25, int(ro[3]))

	# 16 Pini alpini lungo i versanti della cava e il viale d'accesso verso Parco Valentino
	var pine_spots := [
		[Vector3(-64.2, 1.2, -39.6), 201, 1.25],
		[Vector3(-56.2, 1.4, -40.4), 202, 1.32],
		[Vector3(-37.2, 1.4, -40.4), 203, 1.28],
		[Vector3(-29.2, 1.2, -39.6), 204, 1.22],
		[Vector3(-68.2, 0.4, -34.0), 205, 1.32],
		[Vector3(-68.5, 0.2, -23.0), 206, 1.26],
		[Vector3(-68.2, 0.0, -12.0), 207, 1.22],
		[Vector3(-63.5, 0.0, -7.2), 208, 1.08],
		[Vector3(-25.4, 0.3, -30.0), 209, 1.28],
		[Vector3(-25.2, 0.0, -18.5), 210, 1.22],
		[Vector3(-25.2, 0.0, -7.5), 211, 1.15],
		[Vector3(-51.5, 0.0, -3.2), 212, 1.18],
		[Vector3(-46.8, 0.0, 2.5), 213, 1.15],
		[Vector3(-36.2, 0.0, 1.5), 214, 1.22],
		[Vector3(-33.5, 0.0, -4.0), 215, 1.12],
		[Vector3(-48.5, 0.0, 8.8), 216, 1.10],
	]
	for ps in pine_spots:
		VillageProps.add_pine_tree(ysm, ps[0], int(ps[1]), float(ps[2]))

	# Portale galleria mineraria, binari ferroviari, portale insegna in legno & respingente di fine corsa
	VillageProps.add_mine_tunnel_portal(ysm, Vector3(-46.0, 0.0, -38.8), 0.0)
	VillageProps.add_mine_tracks(ysm, Vector3(-46.0, 0.0, -39.6), Vector3(-46.0, 0.0, -25.8), 0.65)
	ysm.box("mine_timber", Vector3(-46.0, 0.26, -25.6), Vector3(1.38, 0.52, 0.24), {"col": true})
	ysm.box("safety_yellow", Vector3(-46.0, 0.42, -25.46), Vector3(1.24, 0.14, 0.04))
	# Tabellone in legno sopra l'ingresso della Galleria 01 + portale d'intestazione Miniera Alpina
	ysm.box("iron_dark", Vector3(-46.0, 3.08, -37.68), Vector3(3.15, 0.44, 0.10))
	ysm.box("safety_yellow", Vector3(-46.0, 3.32, -37.68), Vector3(3.20, 0.06, 0.12))
	for gx_p in [-49.8, -42.2]:
		ysm.box("mine_timber", Vector3(gx_p, 2.25, -37.05), Vector3(0.24, 4.5, 0.24), {"col": true})
	ysm.box("mine_timber", Vector3(-46.0, 4.42, -37.05), Vector3(7.9, 0.48, 0.24))

	# Gru di cava gialla (torre statica + collider; sbraccio rotante aggiunto come child animato sotto)
	VillageProps.add_quarry_crane_base(ysm, Vector3(-53.5, 0.0, -32.5))

	# 3 Filoni rocciosi cristallini di estrazione
	var extraction_defs := [
		{"name": "ExtractionNode_Copper", "id": "node_copper", "title": "Filone Rame & Circuiti", "pos": Vector3(-60.2, 0.0, -30.5), "rot": 0.65, "ore": "ore_copper", "spark": Color(1.0, 0.62, 0.20)},
		{"name": "ExtractionNode_Silicon", "id": "node_silicon", "title": "Filone Quarzo Silicio & Alluminio", "pos": Vector3(-38.8, 0.0, -36.8), "rot": -0.25, "ore": "ore_silicon", "spark": Color(0.32, 0.92, 1.0)},
		{"name": "ExtractionNode_Alloy", "id": "node_alloy", "title": "Filone Terre Rare & Compositi", "pos": Vector3(-31.8, 0.0, -28.0), "rot": -1.15, "ore": "ore_rare", "spark": Color(0.82, 0.44, 1.0)}
	]
	for ed in extraction_defs:
		VillageProps.add_ore_vein_outcrop(ysm, ed["pos"], ed["ore"], ed["rot"])

	# Stazione Raffineria & Frantoio Industriale (X=-35.0, Z=-17.5) + tabellone frontale leggibile
	var ref_p := Vector3(-35.0, 0.0, -17.5)
	VillageProps.add_ore_refinery_static(ysm, ref_p, 0.0)
	ysm.box("iron_dark", ref_p + Vector3(0.35, 2.26, 0.72), Vector3(2.25, 0.36, 0.08))

	# Piazzole di cemento + cornici gialle per Mining Robot MK1 (X=-51.0, Z=-21.5) & MK2 (X=-44.0, Z=-21.5)
	for rx_pad in [-51.0, -44.0]:
		ysm.box("concrete", Vector3(rx_pad, 0.08, -21.5), Vector3(1.85, 0.16, 1.85), {"col": true, "surface": "metal"})
		ysm.box("iron_dark", Vector3(rx_pad, 0.17, -21.5), Vector3(1.52, 0.04, 1.52))
		ysm.cyl("safety_yellow", Vector3(rx_pad, 0.18, -21.5), 0.62, 0.64, 0.03, 14)

	# Container ufficio geologico + Autocarro cava parcheggiato
	VillageProps.add_quarry_cabin(ysm, Vector3(-56.5, 0.0, -14.5), 0.35)
	VillageProps.add_quarry_truck(ysm, Vector3(-34.2, 0.0, -10.5), -0.55)

	# 4 Torri Faro ad alta potenza ai 4 angoli + 2 Fill-Light centrali = max 6 luci sovrapposte (< cap 8, zero sfarfallio!)
	var quarry_focus := Vector3(-46.0, 0.5, -24.5)
	for fl_idx in range(6):
		var fl_arr := [
			[Vector3(-63.5, 0.0, -24.5), 0.55],
			[Vector3(-51.5, 0.0, -6.6), -0.35],
			[Vector3(-33.5, 0.0, -34.5), -2.4],
			[Vector3(-29.2, 0.0, -19.5), -1.5],
			[Vector3(-46.0, 0.0, -33.2), 0.0],
			[Vector3(-43.8, 0.0, -14.2), PI]
		]
		var fl: Array = fl_arr[fl_idx]
		var fp: Vector3 = fl[0]
		ysm.box("concrete", fp + Vector3(0, 0.16, 0), Vector3(0.68, 0.32, 0.68), {"col": true})
		ysm.cyl("safety_yellow", fp + Vector3(0, 0.32, 0), 0.09, 0.07, 4.30, 8)
		ysm.box("iron_dark", fp + Vector3(0, 4.66, 0), Vector3(0.84, 0.34, 0.28), {"rot": float(fl[1])})
		ysm.box("lamp_warm", fp + Vector3(0, 4.62, 0), Vector3(0.70, 0.24, 0.32), {"rot": float(fl[1])})
		if fl_idx < 4:
			var spot := SpotLight3D.new()
			spot.position = fp + Vector3(0, 4.55, 0)
			spot.look_at_from_position(spot.position, quarry_focus.lerp(fp + Vector3(0, 0.5, 0), 0.24), Vector3.UP)
			spot.light_color = Color(1.0, 0.94, 0.80)
			spot.light_energy = 0.0
			spot.spot_range = 24.5
			spot.spot_angle = 58.0
			spot.spot_attenuation = 0.72
			spot.spot_angle_attenuation = 0.58
			spot.shadow_enabled = false
			spot.distance_fade_enabled = true
			spot.distance_fade_begin = 105.0
			spot.distance_fade_length = 26.0
			spot.add_to_group("quarry_floodlight")
			yard.add_child(spot)
	_add_omni(yard, Vector3(-47.0, 5.2, -28.0), Color(1.0, 0.92, 0.74), 0.0, 20.0, "quarry_floodlight")
	_add_omni(yard, Vector3(-42.0, 5.2, -16.0), Color(1.0, 0.92, 0.74), 0.0, 20.0, "quarry_floodlight")

	# Rastrelliera caschi di sicurezza miniera accanto all'Ufficio Geologico & Ing. Ferrero
	VillageProps.add_mine_safety_rack(ysm, Vector3(-53.4, 0.0, -12.6), 0.35)

	VillageProps.spawn_chunked_mesh_and_collisions(yard, "OGRYardStaticMesh", ysm, "stone")

	# Insegne e luci locali compatte della Miniera Alpina
	_add_sign(yard, "★ MINIERA ALPINA · VAL DI SUSA ★", Vector3(-46.0, 4.42, -36.91), 0.0, 22, Color(1.0, 0.90, 0.45))
	_add_sign(yard, "GALLERIA ESTRATTIVA 01", Vector3(-46.0, 3.08, -37.60), 0.0, 18, Color(1.0, 0.94, 0.62))
	_add_sign(yard, "RAFFINERIA & FRANTOIO", ref_p + Vector3(0.35, 2.26, 0.78), 0.0, 16, Color(0.45, 0.95, 1.0))
	_add_sign(yard, "UFFICIO GEOLOGICO", Vector3(-56.5, 3.25, -13.0), 0.35, 14, Color(0.85, 0.96, 1.0))
	_add_omni(yard, Vector3(-46.0, 2.30, -38.1), Color(1.0, 0.78, 0.42), 1.35, 6.0)
	_add_omni(yard, ref_p + Vector3(0.35, 0.90, 1.45), Color(1.0, 0.62, 0.24), 1.05, 5.5)

	var safety_rack := Node3D.new()
	safety_rack.name = "MineSafetyRack"
	safety_rack.position = Vector3(-53.4, 0.0, -12.6)
	safety_rack.rotation.y = 0.35
	yard.add_child(safety_rack)

	# Capocava Ing. Dario Ferrero (camicia celeste, jeans, gilet ad alta visibilità arancio e caschetto giallo)
	_spawn_npc(yard, "FerreroNPC", Vector3(-51.5, 0.04, -12.8), 0.45, TECH_OPS_SCRIPT, {
		"shirt": "shirt_sky", "pants": "denim", "shoes": "shoe_black",
		"skin": "skin_warm", "hair": "hair_salt", "iris": "iris_brown",
		"vest": "vest_safety", "hat": "hardhat", "glasses": true
	}, "Ing. Dario Ferrero\n[E] Capo Cava Miniera Alpina", Color(1.0, 0.84, 0.40), {
		"station_type": "npc_ferrero",
		"station_title": "Ing. Dario Ferrero (Miniera Alpina)"
	})

	# Nodi animati per MineOpsAnimator:
	# a) Carrello minerario animato su rotaia
	var cart := Node3D.new()
	cart.name = "MineCart"
	cart.position = Vector3(-46.0, 0.0, -33.0)
	var cart_sm := StyleMesh.new()
	VillageProps.add_minecart_body(cart_sm, "ore_copper")
	var cart_mi := MeshInstance3D.new()
	cart_mi.name = "Body"
	cart_mi.mesh = cart_sm.to_mesh(Callable(VillageMaterials, "mat"))
	cart_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	cart.add_child(cart_mi)
	var mc_wheel_mesh := VillageProps.add_minecart_wheel_mesh()
	var mc_offsets: Array[Vector3] = [
		Vector3(-0.43, 0.15, -0.45),
		Vector3(0.43, 0.15, -0.45),
		Vector3(-0.43, 0.15, 0.45),
		Vector3(0.43, 0.15, 0.45)
	]
	for wi in range(mc_offsets.size()):
		var wmi := MeshInstance3D.new()
		wmi.name = "Wheel_%d" % wi
		wmi.mesh = mc_wheel_mesh
		wmi.position = mc_offsets[wi]
		wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		cart.add_child(wmi)
	yard.add_child(cart)

	# b) Sbraccio rotante Gru di Cava
	var crane_root := Node3D.new()
	crane_root.name = "QuarryCrane"
	crane_root.position = Vector3(-53.5, 0.0, -32.5)
	var jib_pivot := Node3D.new()
	jib_pivot.name = "JibPivot"
	jib_pivot.position = Vector3(0.0, 6.10, 0.0)
	var jib_mi := MeshInstance3D.new()
	jib_mi.name = "JibMesh"
	jib_mi.mesh = VillageProps.add_quarry_crane_jib_mesh()
	jib_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	jib_pivot.add_child(jib_mi)
	crane_root.add_child(jib_pivot)
	yard.add_child(crane_root)

	# c) Rastrelliera Piccone da Miniera interattiva + 3 Nodi di Estrazione con cristalli spaccabili (3 colpi)
	var pick_pickup := _spawn_tech_ops_interactable(yard, "PickaxePickup_Miniera", Vector3(-52.4, 0.85, -11.9), {
		"station_type": "pickaxe_pickup",
		"station_title": "Piccone da Miniera Alpina"
	}, Vector3(0.95, 1.35, 0.95), false)
	var rack_vis := Node3D.new()
	rack_vis.name = "VisualRoot"
	var p_stand_sm := StyleMesh.new()
	p_stand_sm.box("mine_timber", Vector3(0, -0.78, 0), Vector3(0.76, 0.14, 0.50), {"col": true})
	p_stand_sm.box("mine_timber", Vector3(-0.30, -0.34, 0), Vector3(0.08, 0.86, 0.08))
	p_stand_sm.box("mine_timber", Vector3(0.30, -0.34, 0), Vector3(0.08, 0.86, 0.08))
	p_stand_sm.box("iron_dark", Vector3(0, 0.06, 0), Vector3(0.68, 0.06, 0.12))
	var p_stand_mi := MeshInstance3D.new()
	p_stand_mi.mesh = p_stand_sm.to_mesh(Callable(VillageMaterials, "mat"))
	rack_vis.add_child(p_stand_mi)
	var rack_pick_mi := MeshInstance3D.new()
	rack_pick_mi.name = "RackPickaxeMesh"
	rack_pick_mi.mesh = VillageProps.add_pickaxe_mesh()
	rack_pick_mi.position = Vector3(0.0, -0.68, 0.12)
	rack_pick_mi.rotation = Vector3(-0.18, 0.25, 0.08)
	rack_pick_mi.scale = Vector3.ONE * 1.15
	rack_vis.add_child(rack_pick_mi)
	pick_pickup.add_child(rack_vis)
	pick_pickup.set("visual_root_path", NodePath("VisualRoot"))

	for ed in extraction_defs:
		var sb := _spawn_tech_ops_interactable(yard, ed["name"], ed["pos"] + Vector3(0, 0.9, 0), {
			"station_type": "extraction_node",
			"node_id": ed["id"],
			"station_title": ed["title"]
		}, Vector3(2.4, 1.9, 2.2), false)
		var y_icon := Node3D.new()
		y_icon.name = "YieldIcon"
		y_icon.position = Vector3(0, 1.48, 0)
		var ism := StyleMesh.new()
		ism.cyl(ed["ore"], Vector3(0, 0.0, 0), 0.085, 0.004, 0.13, 5)
		ism.cyl(ed["ore"], Vector3(0, -0.12, 0), 0.004, 0.085, 0.12, 5)
		var imi := MeshInstance3D.new()
		imi.mesh = ism.to_mesh(Callable(VillageMaterials, "mat"))
		y_icon.add_child(imi)
		sb.add_child(y_icon)
		sb.set("visual_root_path", NodePath("YieldIcon"))

		var crystals_root := Node3D.new()
		crystals_root.name = "CrystalsRoot"
		crystals_root.position = Vector3(0.0, -0.9, 0.0)
		crystals_root.rotation.y = float(ed["rot"])
		for ci in range(3):
			var cmi := MeshInstance3D.new()
			cmi.name = "CrystalCluster_%d" % ci
			cmi.mesh = VillageProps.add_ore_crystal_cluster_mesh(ed["ore"], ci)
			cmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			crystals_root.add_child(cmi)
		sb.add_child(crystals_root)

		VillageProps.add_spark_particles(sb, "MiningSparks", Vector3(0.0, -0.1, 0.35), ed["spark"], true)
		VillageProps.add_chip_debris_particles(sb, "ChipDebris", Vector3(0.0, -0.1, 0.35), ed["spark"])

	# d) Stazione Raffineria Interattiva + sotto-albero animato RefineryAnim
	_spawn_tech_ops_interactable(yard, "ProcessingStation_OGR", ref_p + Vector3(0, 0.9, 0), {
		"station_type": "processing_station",
		"station_title": "Raffineria & Frantoio Miniera Alpina"
	}, Vector3(3.8, 2.1, 2.8), true)

	var ref_anim := Node3D.new()
	ref_anim.name = "RefineryAnim"
	ref_anim.position = ref_p
	var crusher := Node3D.new()
	crusher.name = "CrusherWheel"
	crusher.position = Vector3(-1.45, 1.05, 0.85)
	var cr_sm := StyleMesh.new()
	cr_sm.cyl("safety_yellow", Vector3(0, -0.05, 0), 0.44, 0.44, 0.10, 14)
	cr_sm.cyl("iron_dark", Vector3(0, -0.06, 0), 0.28, 0.28, 0.12, 12)
	cr_sm.box("metal", Vector3(0, 0, 0), Vector3(0.84, 0.13, 0.10))
	cr_sm.box("metal", Vector3(0, 0, 0), Vector3(0.10, 0.13, 0.84))
	for s_key in cr_sm._surf:
		var sd: Dictionary = cr_sm._surf[s_key]
		var va: PackedVector3Array = sd["v"]
		var na: PackedVector3Array = sd["n"]
		for vi in range(va.size()):
			va[vi] = va[vi].rotated(Vector3.RIGHT, PI * 0.5)
			na[vi] = na[vi].rotated(Vector3.RIGHT, PI * 0.5)
	var cr_mi := MeshInstance3D.new()
	cr_mi.mesh = cr_sm.to_mesh(Callable(VillageMaterials, "mat"))
	cr_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	crusher.add_child(cr_mi)
	ref_anim.add_child(crusher)

	var furnace := MeshInstance3D.new()
	furnace.name = "FurnaceCore"
	furnace.position = Vector3(0.35, 0.62, 0.865)
	var f_box := BoxMesh.new()
	f_box.size = Vector3(0.58, 0.44, 0.04)
	var f_mat := VillageMaterials.mat("furnace_core").duplicate()
	f_box.material = f_mat
	furnace.mesh = f_box
	ref_anim.add_child(furnace)

	VillageProps.add_oven_smoke_particles(ref_anim, Vector3(0.78, 4.02, -0.35))
	yard.add_child(ref_anim)

	# e) Mining Robot Pads (MK1 X=-51.0, MK2 X=-44.0, Z=-21.5) con cingoli a filo suolo, BoomArm, DrillHead & DrillSparks
	for idx in [1, 2]:
		var rx := -51.0 if idx == 1 else -44.0
		var pad_sb := _spawn_tech_ops_interactable(yard, "MiningRobotPad_%d" % idx, Vector3(rx, 0.9, -21.5), {
			"station_type": "robot_pad",
			"robot_slot": idx,
			"station_title": "Mining Robot MK%d" % idx
		}, Vector3(1.9, 1.9, 1.9), true)
		var ghost := Node3D.new()
		ghost.name = "GhostRoot"
		var gsm := StyleMesh.new()
		gsm.cyl("ghost_pad", Vector3(0, -0.58, 0), 0.52, 0.56, 0.22, 12)
		gsm.box("ghost_ready", Vector3(0, -0.15, 0), Vector3(0.76, 0.60, 0.76))
		var gmi := MeshInstance3D.new()
		gmi.mesh = gsm.to_mesh(Callable(VillageMaterials, "mat"))
		ghost.add_child(gmi)
		pad_sb.add_child(ghost)
		pad_sb.set("ghost_root_path", NodePath("GhostRoot"))

		var vroot := Node3D.new()
		vroot.name = "VisualRoot"
		var rsm := StyleMesh.new()
		var body_mat := "orange_accent" if idx == 1 else "cyan_accent"
		# Cingoli ben appoggiati sul plinto (-0.60 - 0.12 = -0.72 -> Y=0.18!) & torretta
		rsm.box("iron_dark", Vector3(-0.40, -0.60, 0.0), Vector3(0.22, 0.24, 1.05))
		rsm.box("iron_dark", Vector3(0.40, -0.60, 0.0), Vector3(0.22, 0.24, 1.05))
		rsm.cyl("iron_dark", Vector3(0, -0.52, 0), 0.42, 0.46, 0.18, 12)
		rsm.box(body_mat, Vector3(0, -0.16, 0), Vector3(0.84, 0.52, 0.84))
		rsm.box("server_body", Vector3(0, 0.24, -0.05), Vector3(0.58, 0.28, 0.58))
		var rmi := MeshInstance3D.new()
		rmi.mesh = rsm.to_mesh(Callable(VillageMaterials, "mat"))
		vroot.add_child(rmi)

		var boom := Node3D.new()
		boom.name = "BoomArm"
		boom.position = Vector3(0, 0.08, 0.28)
		var b_arm_sm := StyleMesh.new()
		b_arm_sm.box("safety_yellow", Vector3(0, 0.10, 0.30), Vector3(0.16, 0.16, 0.65))
		b_arm_sm.box("rail_steel", Vector3(0, 0.02, 0.64), Vector3(0.22, 0.28, 0.22))
		var bmi_arm := MeshInstance3D.new()
		bmi_arm.mesh = b_arm_sm.to_mesh(Callable(VillageMaterials, "mat"))
		boom.add_child(bmi_arm)
		vroot.add_child(boom)

		var drill := Node3D.new()
		drill.name = "DrillHead"
		drill.position = Vector3(0, 0.56, 0)
		var dsm := StyleMesh.new()
		dsm.box("metal", Vector3(0, 0.05, 0), Vector3(0.72, 0.10, 0.18))
		dsm.cyl("safety_yellow", Vector3(-0.30, 0.15, 0), 0.08, 0.12, 0.22, 8)
		dsm.cyl("cyan_accent", Vector3(0.30, 0.15, 0), 0.08, 0.12, 0.22, 8)
		var dmi := MeshInstance3D.new()
		dmi.mesh = dsm.to_mesh(Callable(VillageMaterials, "mat"))
		drill.add_child(dmi)
		vroot.add_child(drill)

		VillageProps.add_spark_particles(vroot, "DrillSparks", Vector3(0, 0.22, 0.42), Color(0.45, 0.95, 1.0), false)
		vroot.visible = false
		pad_sb.add_child(vroot)
		pad_sb.set("visual_root_path", NodePath("VisualRoot"))

	# f) Nastro Trasportatore Automatico (ConveyorBeltRoot + blocchi animati ConveyorOre_0..4)
	var conv_root := Node3D.new()
	conv_root.name = "ConveyorBeltRoot"
	conv_root.visible = false
	var csm := StyleMesh.new()
	VillageProps.add_conveyor_feeder_silo(csm, Vector3(-51.5, 0.0, -19.2))
	VillageProps.add_conveyor_structure(csm, Vector3(-51.0, 0.0, -19.2), Vector3(-44.0, 0.0, -19.2))
	VillageProps.add_conveyor_structure(csm, Vector3(-44.0, 0.0, -19.2), Vector3(-36.2, 0.0, -17.6))
	VillageProps.spawn_mesh_and_collisions(conv_root, "ConveyorFrameMesh", csm, "metal")
	var roller_mesh := VillageProps.add_conveyor_roller_mesh()
	var roller_mat := VillageMaterials.mat("metal_light")
	var seg_pts := [
		[Vector3(-50.2, 0.61, -19.2), Vector3(-44.8, 0.61, -19.2)],
		[Vector3(-43.4, 0.61, -19.08), Vector3(-37.0, 0.61, -17.76)]
	]
	var r_idx := 0
	for s_pair in seg_pts:
		var sp0: Vector3 = s_pair[0]
		var sp1: Vector3 = s_pair[1]
		var sdir := (sp1 - sp0).normalized()
		var syaw := atan2(sdir.x, sdir.z)
		for k in range(4):
			var rm := MeshInstance3D.new()
			rm.name = "ConveyorRoller_%d" % r_idx
			rm.mesh = roller_mesh
			rm.material_override = roller_mat
			rm.position = sp0.lerp(sp1, float(k) / 3.0)
			rm.rotation.y = syaw
			conv_root.add_child(rm)
			r_idx += 1
	var drop_sparks := CPUParticles3D.new()
	drop_sparks.name = "ConveyorDropSparks"
	drop_sparks.position = Vector3(-36.2, 0.72, -17.6)
	drop_sparks.amount = 10
	drop_sparks.lifetime = 0.45
	drop_sparks.one_shot = true
	drop_sparks.explosiveness = 0.85
	drop_sparks.emitting = false
	drop_sparks.direction = Vector3(0.2, 1.0, 0.0)
	drop_sparks.spread = 45.0
	drop_sparks.initial_velocity_min = 1.2
	drop_sparks.initial_velocity_max = 2.6
	drop_sparks.gravity = Vector3(0.0, -7.5, 0.0)
	var spk_mesh := BoxMesh.new()
	spk_mesh.size = Vector3(0.045, 0.045, 0.045)
	var spk_mat := StandardMaterial3D.new()
	spk_mat.albedo_color = Color(1.0, 0.72, 0.22)
	spk_mat.emission_enabled = true
	spk_mat.emission = Color(1.0, 0.6, 0.1)
	spk_mat.emission_energy_multiplier = 2.5
	spk_mesh.material = spk_mat
	drop_sparks.mesh = spk_mesh
	conv_root.add_child(drop_sparks)
	var ore_mats := ["ore_copper", "ore_silicon", "ore_rare", "ore_copper", "quarry_rock"]
	for oi in range(5):
		var ore_sm := StyleMesh.new()
		ore_sm.blob(ore_mats[oi], Vector3.ZERO, Vector3(0.18, 0.14, 0.16), 4, 6, 0.25, 40 + oi * 7)
		var ore_mi := MeshInstance3D.new()
		ore_mi.name = "ConveyorOre_%d" % oi
		ore_mi.mesh = ore_sm.to_mesh(Callable(VillageMaterials, "mat"))
		ore_mi.position = Vector3(-51.0, 0.69, -19.2)
		conv_root.add_child(ore_mi)
	yard.add_child(conv_root)

	# Attacca MineOpsAnimator solo dopo che tutti i sotto-nodi sono stati creati, poi aggiunge alla scena!
	yard.set_script(MINE_OPS_ANIM_SCRIPT)
	street.add_child(yard)

	# 2. LAB DRONI TORINO (Borgo Po: X=21..27, Z=52..53.5)
	var drone_ops := Node3D.new()
	drone_ops.name = "DroneLabOps"
	street.add_child(drone_ops)

	var dlab_sm := StyleMesh.new()
	var bench_pos := Vector3(26.6, 0.0, 52.0)
	dlab_sm.box("iron_dark", bench_pos + Vector3(0, 0.44, 0), Vector3(1.75, 0.88, 1.05), {"col": true, "surface": "metal"})
	dlab_sm.box("desk_top", bench_pos + Vector3(0, 0.90, 0), Vector3(1.85, 0.06, 1.15))
	dlab_sm.box("cyan_accent", bench_pos + Vector3(0, 1.28, -0.50), Vector3(1.55, 0.65, 0.06))
	VillageProps.spawn_mesh_and_collisions(drone_ops, "DroneBenchStatic", dlab_sm, "metal")
	_add_sign(drone_ops, "BANCO ASSEMBLAGGIO TO-DRONE MK1", bench_pos + Vector3(0, 1.82, -0.45), 0.0, 15, Color(0.45, 0.95, 1.0))

	_spawn_npc(drone_ops, "ChiaraNPC", Vector3(21.2, 0.04, 52.0), 0.0, TECH_OPS_SCRIPT, {
		"female": true, "shirt": "shirt_sky", "pants": "pants_charcoal", "shoes": "shoe_black",
		"hair": "hair_brown", "iris": "iris_green", "hair_style": "bob",
		"vest": "vest_charcoal", "glasses": true
	}, "Dr.ssa Chiara Conti\n[E] Lab Droni & Avionica", Color(0.45, 0.95, 1.0), {
		"station_type": "npc_chiara",
		"station_title": "Dr.ssa Chiara Conti (Lab Droni Torino)"
	})

	var bench_sb := _spawn_tech_ops_interactable(drone_ops, "DroneAssemblyBench", bench_pos + Vector3(0, 0.95, 0), {
		"station_type": "drone_bench",
		"station_title": "Banco Assemblaggio TO-Drone MK1"
	}, Vector3(1.9, 1.8, 1.4), true)
	var bench_vis := _build_segmented_drone_visual()
	bench_vis.name = "VisualRoot"
	bench_vis.position = Vector3(0, 0.12, 0)
	bench_sb.add_child(bench_vis)
	bench_sb.set("visual_root_path", NodePath("VisualRoot"))

	# Eliporto Drone (X=24.0, Z=53.05) per lanciare missioni di volo
	var heli_pos := Vector3(24.0, 0.0, 53.05)
	var heli_pad_sm := StyleMesh.new()
	heli_pad_sm.cyl("iron_dark", heli_pos + Vector3(0, 0.03, 0), 0.96, 1.00, 0.06, 16)
	heli_pad_sm.box("safety_yellow", heli_pos + Vector3(-0.22, 0.065, 0), Vector3(0.08, 0.015, 0.54))
	heli_pad_sm.box("safety_yellow", heli_pos + Vector3(0.22, 0.065, 0), Vector3(0.08, 0.015, 0.54))
	heli_pad_sm.box("safety_yellow", heli_pos + Vector3(0, 0.065, 0), Vector3(0.46, 0.015, 0.08))
	VillageProps.spawn_mesh_and_collisions(drone_ops, "DroneHelipadPadMesh", heli_pad_sm, "metal")
	var heli_sb := _spawn_tech_ops_interactable(drone_ops, "DroneHelipadStation", heli_pos + Vector3(0, 0.85, 0), {
		"station_type": "drone_helipad",
		"station_title": "Piazzola H Operativa TO-Drone MK1"
	}, Vector3(2.4, 1.7, 2.4), true)
	var heli_drone := _build_complete_drone_mesh()
	heli_drone.name = "VisualRoot"
	heli_drone.position = Vector3(0, -0.77, 0)
	heli_drone.visible = false
	heli_sb.add_child(heli_drone)
	heli_sb.set("visual_root_path", NodePath("VisualRoot"))

	# 3. INCUBATORE STARTUP TORINO — TERMINALE DIREZIONALE CEO (X=-13.5, Z=51.8)
	var inc_ops := Node3D.new()
	inc_ops.name = "IncubatorOps"
	street.add_child(inc_ops)
	var ism_term := StyleMesh.new()
	var tpos := Vector3(-13.5, 0.0, 51.8)
	ism_term.box("server_body", tpos + Vector3(0, 0.58, 0), Vector3(0.95, 1.16, 0.72), {"col": true, "surface": "metal"})
	ism_term.box("cyan_accent", tpos + Vector3(0, 1.24, 0.05), Vector3(0.82, 0.42, 0.08))
	VillageProps.spawn_mesh_and_collisions(inc_ops, "IncubatorKioskMesh", ism_term, "metal")
	_add_sign(inc_ops, "★ INCUBATORE STARTUP — BOARD CEO ★", tpos + Vector3(0, 1.76, 0), 0.0, 16, Color(0.55, 0.92, 1.0))
	_spawn_tech_ops_interactable(inc_ops, "IncubatorTerminal", tpos + Vector3(0, 0.95, 0), {
		"station_type": "incubator_terminal",
		"station_title": "Terminale Direzionale Incubatore Startup"
	}, Vector3(1.5, 1.8, 1.5), true)

	# 4. MOBILITÀ URBANA (Bici Tech, Auto EV, 5 Fermate GTT Bus incl. Miniera Alpina)
	var mob_holder := Node3D.new()
	mob_holder.name = "UrbanMobilityWorld"
	street.add_child(mob_holder)

	# 4a. Bici Tech Elettrica reale fuori dallo Studio (X=4.0, Z=4.35)
	var bike_pos := Vector3(4.0, 0.0, 4.35)
	var bike_rack_sm := StyleMesh.new()
	bike_rack_sm.box("iron_dark", bike_pos + Vector3(-0.35, 0.22, -0.35), Vector3(0.75, 0.44, 0.10))
	VillageProps.spawn_mesh_and_collisions(mob_holder, "BikeRackMesh", bike_rack_sm, "metal")
	var bike_sb := _spawn_tech_ops_interactable(mob_holder, "BikeStation_Studio", bike_pos + Vector3(0, 0.85, 0), {
		"station_type": "vehicle",
		"vehicle_id": "bike",
		"station_title": "Bicicletta Tech Elettrica"
	}, Vector3(1.5, 1.7, 1.5), false)
	bike_sb.set_meta("home_pos", bike_pos + Vector3(0, 0.85, 0))
	bike_sb.set_meta("home_rot", 0.0)
	var bike_vis := Node3D.new()
	bike_vis.name = "VisualRoot"
	var bsm := StyleMesh.new()
	VillageProps.add_bicycle_mesh(bsm, Vector3(0.0, -0.85, 0.0), -PI * 0.25)
	var bmi := MeshInstance3D.new()
	bmi.mesh = bsm.to_mesh(Callable(VillageMaterials, "mat"))
	bike_vis.add_child(bmi)
	bike_sb.add_child(bike_vis)
	bike_sb.set("visual_root_path", NodePath("VisualRoot"))
	_add_sign(mob_holder, "🚲 BICI TECH STARTUP", bike_pos + Vector3(-0.35, 1.38, -0.35), 0.0, 14, Color(0.45, 0.95, 0.68))

	# 4b. EV aziendale rimossa temporaneamente da Piazza San Carlo (verrà spostata in concessionaria dedicata)

	# 4c. 6 Fermate GTT Bus (Fast Travel Urbano incl. Miniera Alpina & Campus Einaudi)
	var bus_stops := [
		{"name": "BusStop_SanCarlo", "id": "bus_sancarlo", "title": "Fermata GTT — Piazza San Carlo", "pos": Vector3(10.8, 0.0, 14.5), "rot": PI},
		{"name": "BusStop_Valdocco", "id": "bus_valdocco", "title": "Fermata GTT — Borgo Valdocco", "pos": Vector3(38.0, 0.0, 24.3), "rot": 0.0},
		{"name": "BusStop_OGR", "id": "bus_ogr", "title": "Fermata GTT — OGR & Mercato Est", "pos": Vector3(85.2, 0.0, 12.6), "rot": PI},
		{"name": "BusStop_BorgoPo", "id": "bus_borgopo", "title": "Fermata GTT — Lungo Po & Incubatore", "pos": Vector3(13.5, 0.0, 55.2), "rot": 0.0},
		{"name": "BusStop_Miniera", "id": "bus_miniera", "title": "Fermata GTT — Miniera Alpina", "pos": Vector3(-45.2, 0.0, 6.2), "rot": PI * 0.5},
		{"name": "BusStop_Campus", "id": "bus_campus", "title": "Fermata GTT — Campus Einaudi", "pos": Vector3(50.0, 0.0, 86.5), "rot": PI * 0.5}
	]
	var bus_sm := StyleMesh.new()
	for bs in bus_stops:
		var bp: Vector3 = bs["pos"]
		bus_sm.box("concrete", bp + Vector3(0, 0.05, 0), Vector3(0.58, 0.10, 0.58), {"col": true})
		bus_sm.cyl("iron_dark", bp + Vector3(0, 0.10, 0), 0.08, 0.07, 2.45, 8)
		bus_sm.box("safety_yellow", bp + Vector3(0, 2.25, 0), Vector3(0.72, 0.44, 0.09))
		bus_sm.box("cyan_accent", bp + Vector3(0, 1.82, 0), Vector3(0.58, 0.30, 0.07))
		_add_sign(mob_holder, "🚌 GTT BUS\n" + str(bs["title"]).replace("Fermata GTT — ", ""), bp + Vector3(0, 2.68, 0), float(bs["rot"]), 14, Color(1.0, 0.90, 0.35))
		_spawn_tech_ops_interactable(mob_holder, bs["name"], bp + Vector3(0, 1.0, 0), {
			"station_type": "bus_stop",
			"bus_stop_id": bs["id"],
			"station_title": bs["title"]
		}, Vector3(1.5, 2.0, 1.5), false)
	VillageProps.spawn_mesh_and_collisions(mob_holder, "BusStopsStaticMesh", bus_sm, "metal")

	# 5. MIGLIORAMENTI SCENOGRAFICI BORGO SAN CARLO, BORGO PO & FIUME PO
	var scenic := StyleMesh.new()
	# Ponti monumentali ad arco sul Fiume Po a (-68, -32, 52, 92, 138) + Oltre-Po verde collinare
	for bx in [-68.0, -32.0, 52.0, 92.0, 138.0]:
		VillageProps.add_extended_river_bridge(scenic, bx, bx in [-32.0, 52.0, 92.0])
	for bridge_lx in [-32.0, 52.0, 92.0]:
		_add_omni(street, Vector3(bridge_lx, 3.85, 71.5), Color(1.0, 0.88, 0.62), 0.0, 15.5, "day_night_lamp")
	VillageProps.add_oltrepo_horizon(scenic)
	# Seconda barca ormeggiata sul Po (X=-8.0, Z=68.8)
	scenic.box("wood_dark", Vector3(-8.0, -0.50, 68.8), Vector3(3.4, 0.32, 1.25))
	scenic.box("plaster_cream", Vector3(-8.0, -0.26, 68.8), Vector3(1.8, 0.24, 0.92))
	# Fioriere sabaude in Borgo San Carlo e Lungo Po (lontane dai corridoi raycast)
	for fp in [Vector3(-6.2, 0.0, 14.5), Vector3(6.2, 0.0, 14.5), Vector3(-6.2, 0.0, 55.2), Vector3(32.0, 0.0, 55.2)]:
		scenic.box("stone_trim", fp + Vector3(0, 0.26, 0), Vector3(1.15, 0.52, 0.65), {"col": true, "surface": "stone"})
		scenic.box("grass", fp + Vector3(0, 0.54, 0), Vector3(1.02, 0.08, 0.52))
		scenic.ellipsoid("flower_red", fp + Vector3(-0.25, 0.65, 0), Vector3(0.18, 0.16, 0.18), 6, 8)
		scenic.ellipsoid("flower_yellow", fp + Vector3(0.25, 0.65, 0), Vector3(0.18, 0.16, 0.18), 6, 8)
	VillageProps.spawn_chunked_mesh_and_collisions(street, "BorgoAndRiverEnhancements", scenic, "stone")

	# 5b. CAMPUS UNIVERSITARIO EINAUDI, GALLERIA ZONA 2, CAMPO GRANO, PIZZERIA D'ASPORTO & CARTELLONI
	_build_campus_einaudi_world(street)
	_build_mountain_tunnel_world(street)
	_build_v21_wheat_takeaway_and_billboards(street)

	# 6. CITY LIFE MANAGER (NPC negozi reattivi, passanti, clienti pizza & rider scooter)
	var city_life := Node3D.new()
	city_life.name = "CityLifeManager"
	city_life.set_script(CITY_LIFE_SCRIPT)
	street.add_child(city_life)
	city_life.call("setup_city_life", street)


static func _spawn_tech_ops_interactable(parent: Node3D, node_name: String, pos: Vector3, props: Dictionary, box_size: Vector3, with_beacon: bool) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.name = node_name
	sb.position = pos
	sb.set_script(TECH_OPS_SCRIPT)
	for k in props:
		sb.set(k, props[k])
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = box_size
	cs.shape = box
	sb.add_child(cs)

	if with_beacon:
		var beacon := Node3D.new()
		beacon.name = "Beacon"
		var bsm := StyleMesh.new()
		bsm.cyl("safety_yellow", Vector3(0, -0.82, 0), 0.36, 0.36, 0.05, 12)
		bsm.ellipsoid("cyan_accent", Vector3(0, 0.62, 0), Vector3(0.14, 0.22, 0.14), 6, 10)
		var bmi := MeshInstance3D.new()
		bmi.mesh = bsm.to_mesh(Callable(VillageMaterials, "mat"))
		beacon.add_child(bmi)
		sb.add_child(beacon)
		sb.set("beacon_path", NodePath("Beacon"))

	parent.add_child(sb)
	return sb


static func _build_segmented_drone_visual() -> Node3D:
	var root := Node3D.new()
	# Part1: Telaio X in carbonio/alluminio (usa "rot" su StyleMesh.box!)
	var p1 := MeshInstance3D.new()
	p1.name = "Part1"
	var sm1 := StyleMesh.new()
	sm1.box("iron_dark", Vector3(0, 0.04, 0), Vector3(0.88, 0.04, 0.12), {"rot": PI * 0.25})
	sm1.box("iron_dark", Vector3(0, 0.04, 0), Vector3(0.88, 0.04, 0.12), {"rot": -PI * 0.25})
	p1.mesh = sm1.to_mesh(Callable(VillageMaterials, "mat"))
	p1.visible = false
	root.add_child(p1)

	# Part2: 4 Motori Brushless + 4 Eliche rotanti indipendenti (Rotor_0..3)
	var p2 := Node3D.new()
	p2.name = "Part2"
	var stat_sm := StyleMesh.new()
	var arm_coords := [
		Vector3(-0.28, 0.08, -0.28),
		Vector3(0.28, 0.08, -0.28),
		Vector3(-0.28, 0.08, 0.28),
		Vector3(0.28, 0.08, 0.28)
	]
	for arm in arm_coords:
		stat_sm.cyl("metal", arm, 0.06, 0.06, 0.08, 10)
	var stat_mi := MeshInstance3D.new()
	stat_mi.name = "Stators"
	stat_mi.mesh = stat_sm.to_mesh(Callable(VillageMaterials, "mat"))
	p2.add_child(stat_mi)

	var blade_sm := StyleMesh.new()
	blade_sm.box("cyan_accent", Vector3.ZERO, Vector3(0.30, 0.015, 0.045))
	blade_sm.box("safety_yellow", Vector3.ZERO, Vector3(0.045, 0.016, 0.30))
	var blade_mesh := blade_sm.to_mesh(Callable(VillageMaterials, "mat"))
	for ri in range(arm_coords.size()):
		var rot_n := MeshInstance3D.new()
		rot_n.name = "Rotor_%d" % ri
		rot_n.mesh = blade_mesh
		rot_n.position = arm_coords[ri] + Vector3(0, 0.055, 0)
		rot_n.rotation.y = float(ri) * 0.6
		p2.add_child(rot_n)
	p2.visible = false
	root.add_child(p2)

	# Part3: Cablaggio Rame HV
	var p3 := MeshInstance3D.new()
	p3.name = "Part3"
	var sm3 := StyleMesh.new()
	sm3.box("orange_accent", Vector3(0, 0.065, 0), Vector3(0.54, 0.025, 0.06), {"rot": PI * 0.25})
	sm3.box("orange_accent", Vector3(0, 0.065, 0), Vector3(0.54, 0.025, 0.06), {"rot": -PI * 0.25})
	p3.mesh = sm3.to_mesh(Callable(VillageMaterials, "mat"))
	p3.visible = false
	root.add_child(p3)

	# Part4: Flight Controller PCB
	var p4 := MeshInstance3D.new()
	p4.name = "Part4"
	var sm4 := StyleMesh.new()
	sm4.box("server_glow", Vector3(0, 0.09, 0), Vector3(0.24, 0.04, 0.24))
	p4.mesh = sm4.to_mesh(Callable(VillageMaterials, "mat"))
	p4.visible = false
	root.add_child(p4)

	# Part5: Batteria LiPo + Cupola LiDAR
	var p5 := MeshInstance3D.new()
	p5.name = "Part5"
	var sm5 := StyleMesh.new()
	sm5.box("server_body", Vector3(0, 0.14, 0), Vector3(0.20, 0.07, 0.28))
	sm5.ellipsoid("cyan_accent", Vector3(0, 0.20, 0), Vector3(0.10, 0.08, 0.10), 6, 10)
	p5.mesh = sm5.to_mesh(Callable(VillageMaterials, "mat"))
	p5.visible = false
	root.add_child(p5)

	# Part6: Anello LED stato attivo (Firmware & Test)
	var p6 := MeshInstance3D.new()
	p6.name = "Part6"
	var sm6 := StyleMesh.new()
	sm6.cyl("safety_yellow", Vector3(0, 0.18, 0), 0.15, 0.15, 0.02, 12)
	p6.mesh = sm6.to_mesh(Callable(VillageMaterials, "mat"))
	p6.visible = false
	root.add_child(p6)
	return root


static func _build_complete_drone_mesh() -> Node3D:
	var root := _build_segmented_drone_visual()
	for ch in root.get_children():
		if ch is Node3D:
			ch.visible = true
	return root


static func _build_campus_einaudi_world(street: Node3D) -> void:
	var campus_root := Node3D.new()
	campus_root.name = "CampusEinaudiRoot"
	campus_root.set_script(CAMPUS_DIRECTOR_SCRIPT)
	street.add_child(campus_root)

	var campus_sm := StyleMesh.new()
	VillageProps.add_campus_einaudi(campus_sm, Vector3(74.0, 0.0, 100.0))

	# Lampioni lungo il Piazzale Campus Einaudi (globi luminosi su tutti i pali + 4 luci distrettuali anti-flicker)
	for clp in [
		Vector3(50.5, 0.0, 84.5), Vector3(50.5, 0.0, 95.0),
		Vector3(50.5, 0.0, 105.0), Vector3(50.5, 0.0, 115.5),
		Vector3(64.0, 0.0, 81.5), Vector3(84.0, 0.0, 81.5)
	]:
		VillageProps.add_lamp(campus_sm, clp)

	VillageProps.spawn_chunked_mesh_and_collisions(campus_root, "CampusEinaudiMesh", campus_sm, "stone")

	# Illuminazione architettonica ben spaziata (4 punti luce su tutta l'ala Campus -> mai >6 luci per chunk!)
	_add_omni(campus_root, Vector3(52.5, 4.2, 100.0), Color(1.0, 0.90, 0.66), 0.72, 19.0, "day_night_lamp")
	_add_omni(campus_root, Vector3(74.0, 4.2, 100.0), Color(0.96, 0.98, 1.0), 0.85, 19.0, "day_night_lamp")
	_add_omni(campus_root, Vector3(74.0, 4.0, 88.5), Color(1.0, 0.96, 0.88), 0.78, 18.5, "day_night_lamp")
	_add_omni(campus_root, Vector3(74.0, 4.0, 111.5), Color(1.0, 0.96, 0.88), 0.78, 18.5, "day_night_lamp")

	# Insegne principali Campus Einaudi
	_add_sign(campus_root, "🎓 CAMPUS UNIVERSITARIO EINAUDI\n5 Aule · Terza Missione & Punti Scienza", Vector3(56.20, 3.45, 100.0), -PI * 0.5, 22, Color(0.75, 0.94, 1.0))
	_add_sign(campus_root, "TORINOTECH × UNITO\nIngegneria, AI & Impresa", Vector3(53.18, 2.35, 95.0), -PI * 0.5, 16, Color(1.0, 0.96, 0.82))
	_add_sign(campus_root, "🤝 NETWORKING & SPIN-OFF ACCADEMICI\n[E] Sportello Rettorato", Vector3(76.2, 2.02, 100.0), 0.0, 16, Color(0.65, 0.95, 1.0))

	# Rettrice / Referente UniTO Prof.ssa Giulia Marchetti all'ingresso dell'atrio
	_spawn_npc(campus_root, "CampusDeanNPC", Vector3(54.8, 0.0, 98.4), -PI * 0.5, TECH_OPS_SCRIPT, {
		"shirt": "suit_navy", "pants": "pants_charcoal", "shoes": "shoe_black",
		"skin": "skin", "hair": "hair_brown", "hair_style": "bob", "iris": "iris_blue",
		"glasses": true, "height": 1.70
	}, "Prof.ssa Giulia Marchetti\n[E] Referente Campus Einaudi", Color(0.55, 0.90, 1.0), {
		"station_type": "npc_campus_dean",
		"station_title": "Prof.ssa Giulia Marchetti (Campus Einaudi)"
	})

	# Sportello Networking & Spin-Off al banco dell'atrio
	_spawn_tech_ops_interactable(campus_root, "CampusNetworkingStation", Vector3(76.2, 0.95, 100.0), {
		"station_type": "campus_networking",
		"station_title": "Sportello Networking Universitario & Spin-Off"
	}, Vector3(2.4, 1.5, 1.1), true)

	# 5 Aule con evidenziazione attiva, cattedra interattiva, ologramma invenzioni e 6 studenti seduti per aula (30 totali!)
	var aule_dict := TechOpsManager.CAMPUS_AULE
	var student_shirts := ["shirt_sky", "shirt_olive_sage", "shirt_flannel_blue", "sweater_terracotta", "sweater_mustard", "shirt_plum", "shirt_stripe_mint"]
	var student_pants := ["denim", "pants_charcoal", "pants_chino", "pants_khaki", "pants_navy"]
	var student_hairs := ["hair_brown", "hair_dark", "hair_blonde", "hair_auburn"]

	for aid in range(1, 6):
		var ainfo: Dictionary = aule_dict.get(aid, {})
		var lpos: Vector3 = ainfo.get("lectern_pos", Vector3(74.0, 0.0, 87.8))
		var is_north: bool = (aid <= 3)
		var door_z := 96.4 if is_north else 103.6

		# Segnaletica evidenziazione porta Aula attiva (pilastri luminosi + testo dinamico)
		var hl := Node3D.new()
		hl.name = "AulaHighlight_%d" % aid
		hl.position = Vector3(lpos.x, 0.0, door_z)
		var hl_sm := StyleMesh.new()
		var span_half := 1.85 if is_north else 2.05
		hl_sm.box("screen_cyan", Vector3(-span_half, 1.35, 0.0), Vector3(0.14, 2.7, 0.34))
		hl_sm.box("screen_cyan", Vector3(span_half, 1.35, 0.0), Vector3(0.14, 2.7, 0.34))
		hl_sm.box("safety_yellow", Vector3(0.0, 2.68, 0.0), Vector3(span_half * 2.0 + 0.14, 0.14, 0.36))
		var hl_mi := MeshInstance3D.new()
		hl_mi.mesh = hl_sm.to_mesh(Callable(VillageMaterials, "mat"))
		hl_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hl.add_child(hl_mi)
		campus_root.add_child(hl)

		var hl_lbl := Label3D.new()
		hl_lbl.name = "AulaDoorLabel_%d" % aid
		hl_lbl.position = Vector3(lpos.x, 3.05, door_z)
		hl_lbl.text = String(ainfo.get("short", "Aula %d" % aid))
		hl_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		hl_lbl.font_size = 24
		hl_lbl.outline_size = 6
		hl_lbl.pixel_size = 0.0085
		hl_lbl.modulate = Color(0.84, 0.90, 0.96, 0.92)
		campus_root.add_child(hl_lbl)

		# Lavagna testo dell'aula (chiaramente distanziata davanti alla lavagna scura!)
		var board_z := 85.42 if is_north else 114.58
		var board_rot := 0.0 if is_north else PI
		_add_sign(campus_root, "%s\n%s" % [String(ainfo.get("short", "Aula")), String(ainfo.get("topic", ""))], Vector3(lpos.x, 1.88, board_z), board_rot, 17, Color(0.86, 0.98, 1.0))

		# Cattedra interattiva
		_spawn_tech_ops_interactable(campus_root, "CampusAulaLectern_%d" % aid, lpos + Vector3(0.0, 0.90, 0.0), {
			"station_type": "campus_lectern",
			"aula_id": aid,
			"station_title": String(ainfo.get("name", "Cattedra Aula %d" % aid))
		}, Vector3(2.0, 1.6, 1.15), false)

		# Pedana ologramma invenzione sopra la cattedra
		var holo_anchor := Node3D.new()
		holo_anchor.name = "ShowcaseHologram_%d" % aid
		holo_anchor.position = lpos + Vector3(0.0, 1.48, 0.0)
		for inv_id in TechOpsManager.CAMPUS_INVENTIONS_ORDER:
			var hnode := VillageProps.build_campus_invention_hologram(inv_id)
			hnode.visible = false
			holo_anchor.add_child(hnode)
		campus_root.add_child(holo_anchor)

		campus_root.call("register_aula_visuals", aid, hl, hl_lbl, holo_anchor)

		# 6 Banchi e Studenti seduti in questa Aula (sorveglianza discreta: smartphone nascosto in mano!)
		var desks := VillageProps.get_aula_desk_layout(aid)
		for dk in desks:
			var sidx := int(dk["seat_idx"])
			var dpos: Vector3 = dk["desk_pos"]
			var spos: Vector3 = dk["seat_pos"]
			var syaw: float = float(dk["facing_yaw"])

			var stu_holder := Node3D.new()
			stu_holder.name = "Student_%d_%d" % [aid, sidx]
			stu_holder.position = spos
			stu_holder.rotation.y = syaw
			campus_root.add_child(stu_holder)
			var pick := aid * 7 + sidx
			VillageCharacters.build(stu_holder, {
				"shirt": student_shirts[pick % student_shirts.size()],
				"pants": student_pants[(pick + 1) % student_pants.size()],
				"shoes": "shoe_black",
				"skin": "skin" if pick % 2 == 0 else "skin_warm",
				"hair": student_hairs[(pick + 2) % student_hairs.size()],
				"hair_style": "bob" if pick % 3 == 0 else "short",
				"iris": "iris_brown",
				"glasses": (pick % 4 == 0),
				"height": 1.66 + 0.03 * float(pick % 4),
				"seated": true,
				"typing": true
			})

			# Smartphone stealth nascosto sotto/sul bordo del banco (niente alert rossi giganti!)
			var cue_sm := StyleMesh.new()
			cue_sm.box("cheat_phone_body", Vector3(0.0, 0.0, 0.0), Vector3(0.082, 0.145, 0.015), {"rot_x": -0.58})
			cue_sm.box("cheat_phone_screen", Vector3(0.0, 0.004, 0.008), Vector3(0.070, 0.128, 0.004), {"rot_x": -0.58})
			var cue_mi := MeshInstance3D.new()
			cue_mi.name = "CheatCue_%d_%d" % [aid, sidx]
			var lap_dir := Vector3(sin(syaw), 0.0, cos(syaw))
			cue_mi.position = dpos + Vector3(0.14, 0.66, 0.0) - lap_dir * 0.14
			cue_mi.rotation.y = syaw
			cue_mi.mesh = cue_sm.to_mesh(Callable(VillageMaterials, "mat"))
			cue_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cue_mi.visible = false
			campus_root.add_child(cue_mi)

			var alert_lbl := Label3D.new()
			alert_lbl.name = "CheatAlert_%d_%d" % [aid, sidx]
			alert_lbl.position = dpos + Vector3(0.0, 1.42, 0.0)
			alert_lbl.text = ""
			alert_lbl.visible = false
			campus_root.add_child(alert_lbl)

			var desk_sb := _spawn_tech_ops_interactable(campus_root, "ExamStudentDesk_%d_%d" % [aid, sidx], dpos + Vector3(0.0, 0.85, 0.0), {
				"station_type": "exam_student_desk",
				"aula_id": aid,
				"seat_idx": sidx,
				"station_title": "Banco Studente #%d · Aula %d" % [sidx + 1, aid]
			}, Vector3(1.18, 0.90, 0.72), false)

			campus_root.call("register_aula_desk", aid, sidx, stu_holder, cue_mi, alert_lbl, desk_sb)


static func _build_mountain_tunnel_world(street: Node3D) -> void:
	var tun_root := Node3D.new()
	tun_root.name = "MountainTunnelRoot"
	street.add_child(tun_root)

	var tsm := StyleMesh.new()
	VillageProps.add_mountain_highway_tunnel(tsm, 51.0)
	for z_lamp in [15.0, 3.0, -9.0, -21.0, -33.0]:
		VillageProps.add_lamp(tsm, Vector3(47.2, 0.0, float(z_lamp)))
	# 2 luci ben spaziate lungo la salita alpina (tutti i pali brillano con materiale caldo emissivo!)
	_add_omni(tun_root, Vector3(47.2, 4.2, 6.0), Color(1.0, 0.86, 0.58), 0.0, 17.5, "day_night_lamp")
	_add_omni(tun_root, Vector3(47.2, 4.2, -21.0), Color(1.0, 0.86, 0.58), 0.0, 17.5, "day_night_lamp")
	VillageProps.spawn_chunked_mesh_and_collisions(tun_root, "MountainTunnelMesh", tsm, "stone")

	# Cartelli stradali ben centrati verso la Zona 2 / Galleria Alpina
	_add_sign(tun_root, "▲ PASSO ALPINO · ZONA 2\nStrada Statale delle Alpi", Vector3(51.0, 4.65, -31.74), 0.0, 17, Color(0.92, 0.98, 1.0))
	_add_sign(tun_root, "GALLERIA DEL MONCENISIO · ZONA 2", Vector3(51.0, 5.05, -38.76), 0.0, 17, Color(1.0, 0.94, 0.74))
	_add_sign(tun_root, "🚧 VARCO FUTURA ZONA 2\nCompletamento Lavori Prossimamente", Vector3(51.0, 1.95, -54.68), 0.0, 18, Color(1.0, 0.78, 0.35))

	# 2 luci ambra uniformi in galleria (mai >6 luci per chunk!)
	for lz in [-43.0, -51.5]:
		_add_omni(tun_root, Vector3(51.0, 4.18, float(lz)), Color(1.0, 0.78, 0.38), 1.85, 11.5, "tunnel_lamp")


static func _build_v21_wheat_takeaway_and_billboards(street: Node3D) -> void:
	# 1. CAMPO GRANO DIETRO MERCATO OGR (X=82.0, Z=-23.0) — sbloccato SOLO dopo TO-Drone MK1!
	var farm_root := Node3D.new()
	farm_root.name = "WheatFarmRoot"
	farm_root.visible = false
	street.add_child(farm_root)
	var fc := Vector3(82.0, 0.0, -23.0)
	var fsm := StyleMesh.new()
	# Vialetto lastricato continuo dal Mercato Plaza attraverso il varco nord (X=80.5..86.5, Z=-10) fino al campo
	fsm.box("gravel", Vector3(83.5, -0.02, -12.2), Vector3(4.8, 0.08, 12.6), {"col": true, "surface": "stone"})
	VillageProps.add_wheat_field_enclosure(fsm, fc)
	VillageProps.spawn_chunked_mesh_and_collisions(farm_root, "WheatFieldMesh", fsm, "stone")

	# Transenna di blocco varco Nord Mercato finché il TO-Drone MK1 non è completato
	var wgate := Node3D.new()
	wgate.name = "WheatFieldGate"
	wgate.position = Vector3(83.5, 0.0, -10.0)
	street.add_child(wgate)
	var wg_body := StaticBody3D.new()
	wg_body.name = "WheatGateBody"
	wg_body.collision_layer = 1
	var wg_cs := CollisionShape3D.new()
	var wg_box := BoxShape3D.new()
	wg_box.size = Vector3(5.8, 2.6, 0.45)
	wg_cs.shape = wg_box
	wg_cs.position = Vector3(0.0, 1.3, 0.0)
	wg_body.add_child(wg_cs)
	wgate.add_child(wg_body)
	var wg_sm := StyleMesh.new()
	wg_sm.cyl("iron_dark", Vector3(-2.65, 0.85, 0.0), 0.08, 0.08, 1.7, 8)
	wg_sm.cyl("iron_dark", Vector3(2.65, 0.85, 0.0), 0.08, 0.08, 1.7, 8)
	wg_sm.box("orange_accent", Vector3(0.0, 1.48, 0.0), Vector3(5.45, 0.24, 0.12))
	wg_sm.box("safety_yellow", Vector3(0.0, 0.82, 0.0), Vector3(5.45, 0.20, 0.12))
	var wg_mi := MeshInstance3D.new()
	wg_mi.mesh = wg_sm.to_mesh(Callable(VillageMaterials, "mat"))
	wgate.add_child(wg_mi)
	_add_sign(wgate, "🚧 CAMPO GRANO BLOCCATO\nCompleta prima il TO-Drone MK1!", Vector3(0.0, 2.08, 0.28), 0.0, 16, Color(1.0, 0.78, 0.35))

	# Ciuffi 3D di spighe d'oro nel campo (scalano visivamente col raccolto pronto!)
	var crops_root := Node3D.new()
	crops_root.name = "WheatCropsVisual"
	farm_root.add_child(crops_root)
	var crop_sm := StyleMesh.new()
	var stalk_offsets := [
		Vector2(-0.22, -0.18), Vector2(0.20, -0.16), Vector2(0.0, 0.0),
		Vector2(-0.18, 0.20), Vector2(0.22, 0.18)
	]
	for cx in range(-6, 7, 2):
		for cz in range(-4, 5, 2):
			var bp := fc + Vector3(float(cx) * 0.95, 0.12, float(cz))
			crop_sm.box("wheat_green", bp + Vector3(0.0, 0.12, 0.0), Vector3(0.58, 0.18, 0.52))
			for so in stalk_offsets:
				var sp_pos := bp + Vector3(so.x, 0.0, so.y)
				crop_sm.cyl("wheat_green", sp_pos + Vector3(0.0, 0.34, 0.0), 0.032, 0.024, 0.44, 5)
				crop_sm.cyl("wheat_gold", sp_pos + Vector3(0.0, 0.66, 0.0), 0.052, 0.022, 0.28, 6)
	var crop_mi := MeshInstance3D.new()
	crop_mi.name = "StalksMesh"
	crop_mi.mesh = crop_sm.to_mesh(Callable(VillageMaterials, "mat"))
	crops_root.add_child(crop_mi)

	# Rastrelliera Falce Agricola ([2])
	var scythe_pick := _spawn_tech_ops_interactable(farm_root, "ScythePickup_WheatField", fc + Vector3(-5.8, 1.05, 5.2), {
		"station_type": "scythe_pickup",
		"station_title": "Rastrelliera Falce Agricola [2]"
	}, Vector3(1.1, 1.4, 0.9), false)
	var sc_vis := MeshInstance3D.new()
	sc_vis.name = "VisualRoot"
	sc_vis.mesh = VillageProps.add_scythe_mesh()
	sc_vis.position = Vector3(0.0, 0.15, 0.0)
	sc_vis.rotation = Vector3(0.25, 0.0, 0.45)
	sc_vis.scale = Vector3.ONE * 0.85
	scythe_pick.add_child(sc_vis)
	scythe_pick.set("visual_root_path", NodePath("VisualRoot"))

	# Banco interattivo Raccolta Spighe di Grano
	_spawn_tech_ops_interactable(farm_root, "WheatPlotInteractable", fc + Vector3(0.0, 0.85, 2.2), {
		"station_type": "wheat_plot",
		"station_title": "Campo Grano OGR"
	}, Vector3(4.2, 1.5, 3.2), false)

	# Piazzola Trebbiatrice Automatica + Terminale Rotta Drone (mostra opzione Drone SOLO con Drone in mano!)
	var harv_sb := _spawn_tech_ops_interactable(farm_root, "WheatHarvesterPad", Vector3(90.5, 0.9, -20.5), {
		"station_type": "wheat_harvester_pad",
		"station_title": "Trebbiatrice Grano & Rotta Drone OGR"
	}, Vector3(2.4, 2.0, 2.4), true)
	var harv_ghost := Node3D.new()
	harv_ghost.name = "GhostRoot"
	var hgm := StyleMesh.new()
	hgm.box("holo_cyan", Vector3(0.0, -0.78, 0.0), Vector3(2.2, 0.12, 2.0))
	VillageProps.spawn_mesh_and_collisions(harv_ghost, "HarvHoloPad", hgm, "metal")
	harv_sb.add_child(harv_ghost)
	var harv_vis := Node3D.new()
	harv_vis.name = "VisualRoot"
	harv_vis.position = Vector3(0.0, -0.90, 0.0)
	VillageProps.add_wheat_harvester_machine(harv_vis)
	harv_vis.visible = false
	harv_sb.add_child(harv_vis)
	harv_sb.set("ghost_root_path", NodePath("GhostRoot"))
	harv_sb.set("visual_root_path", NodePath("VisualRoot"))

	_add_sign(farm_root, "🌾 CAMPO GRANO & TREBBIATRICE OGR\n100 Grano / 24h · Usa Falce [2] o Automatizza!", fc + Vector3(0.0, 2.55, 6.2), 0.0, 22, Color(1.0, 0.92, 0.50))

	# 2. PIZZERIA D'ASPORTO OLTRE-PO (€ 20.000, tra Campus Einaudi e Mole Antonelliana!)
	var takeaway_root := Node3D.new()
	takeaway_root.name = "PizzeriaAsporto"
	takeaway_root.position = Vector3(58.0, 0.0, 124.0)
	street.add_child(takeaway_root)

	var tsm := StyleMesh.new()
	# Piazza antistante verso nord (Z=-5..-1 verso Campus) + edificio
	tsm.box("concrete_light", Vector3(0.0, -0.02, -1.0), Vector3(13.0, 0.08, 12.0), {"col": true, "surface": "stone"})
	VillageProps.add_takeaway_pizzeria_building(tsm, Vector3.ZERO, PI)
	VillageProps.spawn_chunked_mesh_and_collisions(takeaway_root, "TakeawayPizzeriaMesh", tsm, "tile")

	# Saracinesca chiusa finché il locale non viene acquistato per € 20.000
	var shutter := MeshInstance3D.new()
	shutter.name = "TakeawayClosedShutter"
	var sh_sm := StyleMesh.new()
	sh_sm.box("iron_dark", Vector3(0.0, 1.30, -3.38), Vector3(3.2, 2.5, 0.16), {"col": false})
	shutter.mesh = sh_sm.to_mesh(Callable(VillageMaterials, "mat"))
	takeaway_root.add_child(shutter)

	# NPC Pizzaioli alla Pizzeria d'Asporto (Lorenzo alternativa skin vs Mario trasferito da Via Po!)
	var tk_lorenzo := _spawn_npc(takeaway_root, "TakeawayLorenzoNPC", Vector3(0.0, 0.18, 1.90), PI, TECH_OPS_SCRIPT, {
		"shirt": "chef_coat", "pants": "pants_chino", "shoes": "shoe_black",
		"skin": "skin_warm", "hair": "hair_dark", "hair_style": "quiff", "glasses": true
	}, "Chef Lorenzo Rizzo\n[E] Gestione Pizzeria d'Asporto", Color(1.0, 0.78, 0.35), {
		"station_type": "takeaway_counter",
		"station_title": "Pizzeria d'Asporto Oltre-Po"
	})
	tk_lorenzo.visible = false

	var tk_mario := _spawn_npc(takeaway_root, "TakeawayMarioNPC", Vector3(0.0, 0.18, 1.90), PI, TECH_OPS_SCRIPT, {
		"custom_glb": "res://assets/characters/mario compresso_edited.glb",
		"height": 1.74
	}, "Mario Esposito\n★ Maestro Pizzeria d'Asporto ★", Color(1.0, 0.90, 0.35), {
		"station_type": "takeaway_counter",
		"station_title": "Pizzeria d'Asporto Oltre-Po"
	})
	tk_mario.visible = false

	# Banco / Cassa interattiva davanti alla vetrina nord (accedi sia da chiuso per comprare a €20k che da aperto!)
	_spawn_tech_ops_interactable(takeaway_root, "TakeawayCounter", Vector3(0.0, 0.95, -4.1), {
		"station_type": "takeaway_counter",
		"station_title": "Pizzeria d'Asporto Oltre-Po (€ 20.000)"
	}, Vector3(2.4, 1.8, 1.4), true)

	_add_sign(takeaway_root, "🍕 PIZZERIA D'ASPORTO OLTRE-PO\nInvesti € 20.000 · Assumi Pizzaiolo · Grano OGR", Vector3(0.0, 3.04, -3.72), PI, 20, Color(1.0, 0.92, 0.52))

	# 3. 4 CARTELLONI PUBBLICITARI NEI BORGHI — visibili SOLO dopo TO-Drone MK1, posizionati ai margini senza ostruzioni!
	var bb_root := Node3D.new()
	bb_root.name = "TakeawayBillboards"
	bb_root.visible = false
	street.add_child(bb_root)
	var bb_defs := [
		{"id": "billboard_sancarlo", "pos": Vector3(-6.2, 0.0, 36.8), "rot": 0.0, "title": "Cartellone San Carlo"},
		{"id": "billboard_parco", "pos": Vector3(-36.2, 0.0, 39.6), "rot": PI, "title": "Cartellone Parco Valentino"},
		{"id": "billboard_valdocco", "pos": Vector3(79.6, 0.0, 36.4), "rot": -PI * 0.75, "title": "Cartellone Borgo Valdocco"},
		{"id": "billboard_mercato", "pos": Vector3(89.2, 0.0, 9.2), "rot": -PI * 0.65, "title": "Cartellone Mercato Nord"}
	]
	var bb_sm := StyleMesh.new()
	for bd in bb_defs:
		VillageProps.add_billboard_frame(bb_sm, bd["pos"], bd["rot"])
		var b_sb := _spawn_tech_ops_interactable(bb_root, "Billboard_" + bd["id"], bd["pos"] + Vector3(0.0, 1.55, 0.0), {
			"station_type": "takeaway_billboard",
			"billboard_id": bd["id"],
			"station_title": bd["title"]
		}, Vector3(2.1, 2.2, 1.2), false)
		var b_vis := MeshInstance3D.new()
		b_vis.name = "ActivePosterFace"
		var b_face_sm := StyleMesh.new()
		b_face_sm.box("poster_orange", Vector3(0.0, 0.50, 0.11), Vector3(1.86, 1.04, 0.04))
		b_vis.mesh = b_face_sm.to_mesh(Callable(VillageMaterials, "mat"))
		b_vis.rotation.y = bd["rot"]
		b_vis.visible = false
		b_sb.add_child(b_vis)
		b_sb.set("visual_root_path", NodePath("ActivePosterFace"))
		_add_sign(b_sb, "📢 SPAZIO PUBBLICITARIO\n[E] Cartellone Pizzeria", Vector3(0.0, 0.52, 0.15).rotated(Vector3.UP, bd["rot"]), bd["rot"], 15, Color(1.0, 0.94, 0.72))
	VillageProps.spawn_mesh_and_collisions(bb_root, "BillboardsFrameMesh", bb_sm, "metal")

	# 4. QUARTIERE RESIDENZIALE & BOTTEGHE OLTRE-PO (Piazza della Mole tra Ponte Po e Campus)
	_build_oltrepo_mole_quarter(street)


static func _build_oltrepo_mole_quarter(street: Node3D) -> void:
	var q_root := Node3D.new()
	q_root.name = "OltrePoMoleQuarter"
	street.add_child(q_root)

	var qm := StyleMesh.new()
	# Piazzetta lastricata davanti alla Mole Antonelliana + raccordi pedonali con Lungo Po e Pizzeria d'Asporto
	qm.box("cobble", Vector3(30.0, -0.025, 114.0), Vector3(36.0, 0.08, 24.0), {"col": true, "surface": "stone"})
	qm.box("slabs", Vector3(42.0, -0.02, 118.0), Vector3(19.0, 0.07, 6.2), {"col": true, "surface": "stone"})
	qm.box("slabs", Vector3(30.0, -0.02, 86.0), Vector3(12.0, 0.07, 12.0), {"col": true, "surface": "stone"})

	# 4 Palazzetti / Botteghe Torinesi attorno a Piazza della Mole (zero sovrapposizioni con add_oltrepo_horizon!)
	VillageProps.add_house(qm, Vector3(14.0, 0.0, 107.5), 8.8, 6.8, 3, {"wall": "plaster_cream", "roof": "roof_terracotta", "rot": PI * 0.5})
	VillageProps.add_house(qm, Vector3(28.5, 0.0, 124.0), 9.4, 6.6, 2, {"wall": "plaster_ochre", "roof": "roof_slate", "rot": PI})
	VillageProps.add_house(qm, Vector3(13.5, 0.0, 92.0), 8.2, 6.4, 2, {"wall": "plaster_rose", "roof": "roof_terracotta", "rot": 0.12})
	VillageProps.add_house(qm, Vector3(36.0, 0.0, 95.0), 8.6, 6.4, 3, {"wall": "plaster_sage", "roof": "roof_slate", "rot": -0.18})

	# Verde urbano & panchine
	VillageProps.add_tree(qm, Vector3(20.5, 0.0, 102.0), 301, 1.15)
	VillageProps.add_tree(qm, Vector3(41.0, 0.0, 106.5), 302, 1.20)
	VillageProps.add_tree(qm, Vector3(19.0, 0.0, 123.0), 303, 1.15)
	VillageProps.add_bench(qm, Vector3(24.0, 0.0, 107.0), 0.0)
	VillageProps.add_bench(qm, Vector3(37.5, 0.0, 114.0), -PI * 0.5)

	# 2 lampioni ben distanziati (<=2 luci sul chunk da 16m!)
	VillageProps.add_lamp(qm, Vector3(21.0, 0.0, 109.0))
	VillageProps.add_lamp(qm, Vector3(39.0, 0.0, 121.0))

	VillageProps.spawn_chunked_mesh_and_collisions(q_root, "OltrePoMoleQuarterMesh", qm, "stone", 16.0)
	_add_omni(q_root, Vector3(21.0, 4.1, 109.0), Color(1.0, 0.88, 0.62), 0.0, 14.5, "day_night_lamp")
	_add_omni(q_root, Vector3(39.0, 4.1, 121.0), Color(1.0, 0.88, 0.62), 0.0, 14.5, "day_night_lamp")

	_add_sign(q_root, "📚 LIBRERIA DELLA MOLE", Vector3(17.55, 2.75, 107.5), PI * 0.5, 16, Color(1.0, 0.94, 0.72))
	_add_sign(q_root, "🍨 GELATERIA SABAUDA", Vector3(28.5, 2.75, 120.55), PI, 16, Color(0.85, 0.96, 1.0))
	_add_sign(q_root, "🏛 PIAZZA DELLA MOLE · OLTRE-PO", Vector3(30.0, 2.45, 92.2), 0.0, 17, Color(1.0, 0.90, 0.55))
