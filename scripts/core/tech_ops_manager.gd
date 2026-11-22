extends Node
## TechOpsManager - Gestione Espansione Post-OGR (Fase 3 & Fase 4):
## - Raccolta manuale e trasporto fisico materiali tecnologici (Rame, Silicio, Alluminio, Circuiti, Terre Rare, Compositi)
## - Stazione di Raffinazione & Consegna (Vendita in € oppure Crediti di Ricerca 🔬 RC + Magazzino Materiali)
## - Albero Ricerca Tecnologica a 6 Rami (Estrazione, Automazione, Droni & Hardware, Software & AI, Cloud, Sicurezza)
## - Costruzione, produzione nel tempo, usura e potenziamento di Mining Robot MK1, Nastro Trasportatore e Mining Robot MK2
## - Costruzione fisica in 7 fasi del Drone 3D (TO-Drone MK1) al Lab Droni Torino e Missioni Drone
## - Dipartimenti Aziendali Fase 4 (CEO & Tech Giant) presso l'Incubatore Startup Torino
## - Imprevisti dinamici (Produttivi, IT, Aziendali, Ambientali) e Progressione Mobilità Urbana (Bici, Bus GTT, Auto EV)

const MAX_TECH_RANK: int = 3

const MATERIAL_ORDER: Array[String] = [
	"copper",
	"silicon",
	"aluminum",
	"circuits",
	"rare_earths",
	"composites"
]

const MATERIALS: Dictionary = {
	"copper": {
		"id": "copper",
		"name": "Rame Conduttivo",
		"short": "Rame",
		"icon": "🟠",
		"sell_price": 18.0,
		"rc_value": 2,
		"desc": "Conduttori, bobine brushless e cablaggi industriali ad alta efficienza."
	},
	"silicon": {
		"id": "silicon",
		"name": "Silicio Purificato",
		"short": "Silicio",
		"icon": "🔷",
		"sell_price": 26.0,
		"rc_value": 3,
		"desc": "Wafer semiconduttori per microcontroller, sensori ottici e chip logici."
	},
	"aluminum": {
		"id": "aluminum",
		"name": "Alluminio Aeronautico",
		"short": "Alluminio",
		"icon": "⚪",
		"sell_price": 22.0,
		"rc_value": 2,
		"desc": "Leghe leggere ad alta resistenza per telai robotici, scocche e droni."
	},
	"circuits": {
		"id": "circuits",
		"name": "Circuiti Recuperati",
		"short": "Circuiti",
		"icon": "🟢",
		"sell_price": 34.0,
		"rc_value": 4,
		"desc": "Schede PCB, regolatori PWM e moduli elettronici rigenerati."
	},
	"rare_earths": {
		"id": "rare_earths",
		"name": "Terre Rare",
		"short": "Terre Rare",
		"icon": "🟣",
		"sell_price": 55.0,
		"rc_value": 6,
		"desc": "Neodimio e litio ad alta purezza per magneti permanenti, batterie e LiDAR."
	},
	"composites": {
		"id": "composites",
		"name": "Materiali Compositi",
		"short": "Compositi",
		"icon": "⚫",
		"sell_price": 45.0,
		"rc_value": 5,
		"desc": "Fibra di carbonio e polimeri strutturali per velivoli autonomi e robot MK2."
	}
}

const TECH_BRANCH_ORDER: Array[String] = [
	"tech_extraction",
	"tech_automation",
	"tech_drone_avionics",
	"tech_software_ai",
	"tech_cloud_infra",
	"tech_cyber_defense"
]

const TECH_BRANCHES: Dictionary = {
	"tech_extraction": {
		"id": "tech_extraction",
		"title": "Estrazione & Raffinazione",
		"icon": "⛏",
		"category": "Estrazione",
		"summary": "+1 resa materiali/liv., +6 capienza cassa trasporto/liv., +15%/liv. Crediti RC e sblocca Terre Rare & Compositi.",
		"rc_costs": [10, 22, 40],
		"effect_labels": [
			"Base (Cassa 12 unità · Rame/Silicio/Alluminio/Circuiti)",
			"Lv.1 · Sonda Metallurgica (+1 resa · Cassa 18 · Sblocca Terre Rare & Compositi)",
			"Lv.2 · Raffinazione Catalitica (+2 resa · Cassa 24 · +30% RC)",
			"Lv.3 · Estrazione Molecolare (+3 resa · Cassa 30 · +45% RC)"
		]
	},
	"tech_automation": {
		"id": "tech_automation",
		"title": "Automazione & Robotica",
		"icon": "🤖",
		"category": "Automazione",
		"summary": "Lv.1 sblocca Mining Robot MK1 · Lv.2 sblocca Nastro Trasportatore & +35% ciclo · Lv.3 sblocca Mining Robot MK2 & -40% usura.",
		"rc_costs": [12, 26, 45],
		"effect_labels": [
			"Base (Solo raccolta manuale)",
			"Lv.1 · Progetto Mining Robot MK1 sbloccato",
			"Lv.2 · Nastro Trasportatore Automatico & +35% velocità robot",
			"Lv.3 · Progetto Mining Robot MK2 Dual-Core & -40% usura meccanica"
		]
	},
	"tech_drone_avionics": {
		"id": "tech_drone_avionics",
		"title": "Hardware & Avionica Droni",
		"icon": "🚁",
		"category": "Hardware & Droni",
		"summary": "Lv.1 sblocca Assemblaggio TO-Drone MK1 · Lv.2 Sensori LiDAR (+30% compensi & anti-nebbia) · Lv.3 Logistica Droni Automatica (+60%).",
		"rc_costs": [15, 30, 50],
		"effect_labels": [
			"Base (Laboratorio Droni in attesa di brevetto)",
			"Lv.1 · Brevetto Telaio & Flight Controller TO-Drone MK1",
			"Lv.2 · Ottica LiDAR & Telemetria Lungo Raggio (+30% ricavi volo)",
			"Lv.3 · Sciame Logistico Autonomo (+60% ricavi & ritiro hopper automatico)"
		]
	},
	"tech_software_ai": {
		"id": "tech_software_ai",
		"title": "Software & AI Operativa",
		"icon": "🧠",
		"category": "Software",
		"summary": "-0.45s/liv. compilazione WebForge, +15%/liv. velocità incarichi autonomi del Team e auto-correzione bug.",
		"rc_costs": [12, 24, 42],
		"effect_labels": [
			"Base (Compilazione standard)",
			"Lv.1 · AI Code Assistant (-0.45s WebForge · +15% velocità Team)",
			"Lv.2 · Pipeline Neural CI/CD (-0.90s WebForge · +30% velocità Team)",
			"Lv.3 · Autonomous Dev Engine (-1.35s WebForge · +45% velocità Team)"
		]
	},
	"tech_cloud_infra": {
		"id": "tech_cloud_infra",
		"title": "Networking & Cloud Cluster",
		"icon": "☁",
		"category": "Networking",
		"summary": "+15%/liv. rendita giornaliera Server Rack, +10%/liv. compensi B2B/Enterprise e bilanciamento termico.",
		"rc_costs": [14, 28, 46],
		"effect_labels": [
			"Base (Infrastruttura standard)",
			"Lv.1 · Mesh Routing Industriale (+15% Rack · +10% B2B)",
			"Lv.2 · Kubernetes Edge Cluster (+30% Rack · +20% B2B)",
			"Lv.3 · Hyper-Scale Data Center (+45% Rack · +30% B2B)"
		]
	},
	"tech_cyber_defense": {
		"id": "tech_cyber_defense",
		"title": "Sicurezza & AI Predittiva",
		"icon": "🛡",
		"category": "Sicurezza & AI",
		"summary": "Mitigazione automatica imprevisti IT/Cyber (45% / 80% / 100%) e +15%/liv. compensi NetShield.",
		"rc_costs": [14, 28, 48],
		"effect_labels": [
			"Base (Difesa manuale)",
			"Lv.1 · Firewall Euristico (+15% NetShield · 45% blocco attacchi)",
			"Lv.2 · SOC AI Predittivo (+30% NetShield · 80% blocco attacchi)",
			"Lv.3 · Zero-Trust Quantum Shield (+45% NetShield · 100% immunità IT)"
		]
	}
}

const ROBOT_RECIPES: Dictionary = {
	1: {
		"name": "Mining Robot MK1",
		"tech_req": 1,
		"cost_eur": 450.0,
		"materials": {"copper": 4, "silicon": 3, "circuits": 2},
		"hopper_cap": 18,
		"cycle_minutes": 30
	},
	2: {
		"name": "Mining Robot MK2",
		"tech_req": 3,
		"cost_eur": 1200.0,
		"materials": {"aluminum": 5, "rare_earths": 3, "composites": 3, "circuits": 3},
		"hopper_cap": 32,
		"cycle_minutes": 20
	}
}

const CONVEYOR_RECIPE: Dictionary = {
	"name": "Nastro Trasportatore & Smistamento OGR",
	"tech_req": 2,
	"cost_eur": 600.0,
	"materials": {"aluminum": 4, "copper": 3, "circuits": 2}
}

const DRONE_STEPS: Array[Dictionary] = [
	{
		"step": 1,
		"id": "frame",
		"title": "Fase 1/7 · Posizionamento Telaio Aeronautico",
		"desc": "Assembla la struttura portante in alluminio e fibra composita sul banco del Lab Droni.",
		"materials": {"aluminum": 3, "composites": 1},
		"rc_reward": 4
	},
	{
		"step": 2,
		"id": "motors",
		"title": "Fase 2/7 · Installazione 4 Motori Brushless",
		"desc": "Monta i rotori ad alta coppia con avvolgimenti in rame e magneti alle terre rare.",
		"materials": {"copper": 3, "rare_earths": 1},
		"rc_reward": 5
	},
	{
		"step": 3,
		"id": "wiring",
		"title": "Fase 3/7 · Cablaggio di Potenza & Bus Dati",
		"desc": "Collega gli ESC e il distributore di tensione ai bracci del quadricottero.",
		"materials": {"copper": 2, "circuits": 1},
		"rc_reward": 4
	},
	{
		"step": 4,
		"id": "pcb",
		"title": "Fase 4/7 · Montaggio Scheda Flight Controller",
		"desc": "Installa l'unità centrale IMU ridondata con processori al silicio e circuiti integrati.",
		"materials": {"silicon": 3, "circuits": 2},
		"rc_reward": 6
	},
	{
		"step": 5,
		"id": "battery_sensors",
		"title": "Fase 5/7 · Installazione Batteria Li-Po & Sensori LiDAR",
		"desc": "Integra il pacco batterie ad alta densità e la torretta ottica multispettrale.",
		"materials": {"rare_earths": 2, "silicon": 2},
		"rc_reward": 6
	},
	{
		"step": 6,
		"id": "firmware",
		"title": "Fase 6/7 · Configurazione Software & Telemetria",
		"desc": "Carica il firmware di navigazione autonoma TO-OS e calibra il giroscopio a 6 assi.",
		"materials": {},
		"rc_reward": 5
	},
	{
		"step": 7,
		"id": "flight_test",
		"title": "Fase 7/7 · Collaudo Finale di Volo (Piazzola H)",
		"desc": "Esegui il decollo verticale di collaudo e sblocca le Operazioni Aeree Industriali!",
		"materials": {},
		"rc_reward": 15
	}
]

const DRONE_MISSIONS: Dictionary = {
	"drone_lidar_survey": {
		"id": "drone_lidar_survey",
		"title": "Rilievo LiDAR & Mappatura 3D Cantiere",
		"duration_mins": 90,
		"reward_eur": 680.0,
		"reward_rc": 12,
		"reward_rep": 10,
		"desc": "Scansione laser centimetrica per i cantieri direzionali di Torino."
	},
	"drone_infra_inspect": {
		"id": "drone_infra_inspect",
		"title": "Ispezione Termografica Ponti & Rete Elettrica Po",
		"duration_mins": 120,
		"reward_eur": 920.0,
		"reward_rc": 16,
		"reward_rep": 14,
		"desc": "Analisi predittiva ad alta quota dei piloni e delle cabine lungo il Fiume Po."
	},
	"drone_net_relay": {
		"id": "drone_net_relay",
		"title": "Ponte Radio Temporaneo & Telemetria OGR",
		"duration_mins": 150,
		"reward_eur": 1180.0,
		"reward_rc": 22,
		"reward_rep": 18,
		"desc": "Copertura aerea a bassa latenza per i laboratori industriali e il polo OGR."
	}
}

const DEPARTMENTS: Dictionary = {
	"dept_hardware": {
		"id": "dept_hardware",
		"title": "Dipartimento Hardware & Robotica",
		"head": "Ing. Dario Ferrero",
		"cost_eur": 2400.0,
		"cost_rc": 30,
		"daily_eur": 180.0,
		"daily_rc": 6,
		"desc": "Manutenzione automatica dei Mining Robot, +25% resa estrattiva e +€ 180/g (+6 RC/g)."
	},
	"dept_cloud_ai": {
		"id": "dept_cloud_ai",
		"title": "Divisione Cloud, AI & Data Center",
		"head": "Lead Architect AI",
		"cost_eur": 3200.0,
		"cost_rc": 40,
		"daily_eur": 260.0,
		"daily_rc": 8,
		"desc": "+25% velocità incarichi autonomi del Team, +25% rendita Server Rack e +€ 260/g (+8 RC/g)."
	},
	"dept_aerospace": {
		"id": "dept_aerospace",
		"title": "Divisione Droni & Logistica Avanzata",
		"head": "Dr.ssa Chiara Conti",
		"cost_eur": 4000.0,
		"cost_rc": 50,
		"daily_eur": 350.0,
		"daily_rc": 12,
		"desc": "+40% compensi missioni Drone, logistica aerea continua e +€ 350/g (+12 RC/g)."
	}
}

const VEHICLES: Dictionary = {
	"foot": {
		"id": "foot",
		"icon": "🚶",
		"name": "A Piedi",
		"cost": 0.0,
		"speed_mult": 1.0,
		"carry_bonus": 0,
		"desc": "Spostamento standard a piedi per le vie di Torino."
	},
	"bike": {
		"id": "bike",
		"icon": "🚲",
		"name": "Bicicletta Tech Elettrica",
		"cost": 240.0,
		"speed_mult": 1.42,
		"carry_bonus": 4,
		"desc": "+42% velocità di spostamento urbano, +4 capienza cassa materiali e -35% fatica sprint."
	},
	"bus_pass": {
		"id": "bus_pass",
		"icon": "🚌",
		"name": "Abbonamento GTT Smart Mobility",
		"cost": 90.0,
		"speed_mult": 1.0,
		"carry_bonus": 0,
		"desc": "Viaggio rapido istantaneo gratuito tra tutte le 5 Fermate Autobus GTT della città (incl. Miniera Alpina)."
	},
	"company_ev": {
		"id": "company_ev",
		"icon": "🚗",
		"name": "Auto Elettrica Aziendale TO-EV",
		"cost": 2800.0,
		"speed_mult": 1.85,
		"carry_bonus": 10,
		"desc": "+85% velocità di trasferimento, +10 capienza cassa materiali e +15 Reputazione corporate."
	}
}

const BUS_STOPS: Dictionary = {
	"bus_sancarlo": {
		"id": "bus_sancarlo",
		"name": "Fermata GTT · Borgo San Carlo (Piazzetta)",
		"pos": Vector3(10.8, 0.2, 16.0),
		"poi_id": "studio"
	},
	"bus_valdocco": {
		"id": "bus_valdocco",
		"name": "Fermata GTT · Borgo Valdocco (Viale Est)",
		"pos": Vector3(38.0, 0.2, 26.2),
		"poi_id": "officina_bellini"
	},
	"bus_ogr": {
		"id": "bus_ogr",
		"name": "Fermata GTT · Mercato Nord & Polo OGR",
		"pos": Vector3(82.5, 0.2, 12.6),
		"poi_id": "coworking_ogr"
	},
	"bus_borgopo": {
		"id": "bus_borgopo",
		"name": "Fermata GTT · Borgo Po & Lab Droni / Incubatore",
		"pos": Vector3(11.5, 0.2, 53.5),
		"poi_id": "lab_droni"
	},
	"bus_miniera": {
		"id": "bus_miniera",
		"name": "Fermata GTT · Miniera Alpina Val di Susa",
		"pos": Vector3(-42.8, 0.2, 6.2),
		"poi_id": "miniera_alpina"
	},
	"bus_campus": {
		"id": "bus_campus",
		"name": "Fermata GTT · Campus Einaudi (Oltre-Po)",
		"pos": Vector3(50.0, 0.2, 86.5),
		"poi_id": "campus_einaudi"
	}
}

const DRONE_MISSION_ORDER: Array[String] = [
	"drone_lidar_survey",
	"drone_infra_inspect",
	"drone_net_relay"
]

const DEPT_ORDER: Array[String] = [
	"dept_hardware",
	"dept_cloud_ai",
	"dept_aerospace"
]

const INCIDENT_DEFS: Dictionary = {
	"inc_robot_jam": {
		"id": "inc_robot_jam",
		"category": "productive",
		"title": "Inceppamento Testa di Scavo Mining Robot",
		"desc": "Detriti rocciosi bloccano il Mining Robot alla Miniera Alpina. Esegui manutenzione sul posto o da TO-OS.",
		"fix_cost_eur": 65.0
	},
	"inc_power_dip": {
		"id": "inc_power_dip",
		"category": "productive",
		"title": "Calo Tensione Cabina Raffineria Miniera",
		"desc": "Sbalzo elettrico nella linea d'estrazione (-35% velocità). Riallinea il quadro alla Raffineria Miniera Alpina.",
		"fix_cost_eur": 50.0
	},
	"inc_cyber_breach": {
		"id": "inc_cyber_breach",
		"category": "it",
		"title": "Attacco DDoS / Ransomware su Rete Aziendale",
		"desc": "Traffico anomalo verso i server. Mitiga l'attacco dal terminale TO-OS o tramite Sicurezza & AI.",
		"fix_cost_eur": 90.0
	},
	"inc_client_urgent": {
		"id": "inc_client_urgent",
		"category": "business",
		"title": "Escalation Cliente Enterprise Urgente",
		"desc": "Un committente B2B richiede una patch immediata: risolvila per ottenere +€ 220 e +6 Reputazione.",
		"fix_cost_eur": 0.0
	},
	"inc_weather_fog": {
		"id": "inc_weather_fog",
		"category": "weather",
		"title": "Nebbia Fitta sul Lungo Po (Allerta Meteo)",
		"desc": "Visibilità ridotta per i voli a bassa quota: sblocca LiDAR (Avionica Lv.2) o attendi il miglioramento.",
		"fix_cost_eur": 40.0
	}
}

# --- Ufficio Postale Torino Nord (Carriera Post-Drone & Furgone EV) ---
const POSTE_VAN_STEPS: Array[Dictionary] = [
	{
		"step": 1,
		"id": "chassis",
		"title": "Fase 1/6 · Telaio & Sospensioni EV Rinforzate",
		"desc": "Posa il telaio modulare in alluminio ad alta portata nella Baia Costruzione Furgone Postale.",
		"materials": {"aluminum": 4, "copper": 2},
		"cost_eur": 0.0,
		"rc_reward": 5
	},
	{
		"step": 2,
		"id": "cargo_box",
		"title": "Fase 2/6 · Scocca Cargo Isolata Poste Torino",
		"desc": "Monta il vano portapacchi ad alta capacità con pannelli leggeri e guide scorrevoli.",
		"materials": {"aluminum": 3, "composites": 2},
		"cost_eur": 0.0,
		"rc_reward": 5
	},
	{
		"step": 3,
		"id": "cab_glass",
		"title": "Fase 3/6 · Cabina Operatore & Vetri Panoramici",
		"desc": "Installa cabina ergonomica, parabrezza temperato e specchietti grandangolari.",
		"materials": {"silicon": 2, "composites": 2},
		"cost_eur": 0.0,
		"rc_reward": 6
	},
	{
		"step": 4,
		"id": "ev_drivetrain",
		"title": "Fase 4/6 · Batteria Litio & 4 Ruote Motrici EV",
		"desc": "Integra pacco batterie ad alta autonomia, inverter al rame e pneumatici rinforzati.",
		"materials": {"rare_earths": 2, "copper": 3},
		"cost_eur": 450.0,
		"rc_reward": 8
	},
	{
		"step": 5,
		"id": "smart_rack",
		"title": "Fase 5/6 · Scanner RFID, Inverter & Porte Logistiche",
		"desc": "Collega lettori smart parcel RFID, centralina telematica e portelloni automatizzati.",
		"materials": {"circuits": 3, "silicon": 2},
		"cost_eur": 0.0,
		"rc_reward": 8
	},
	{
		"step": 6,
		"id": "poste_livery",
		"title": "Fase 6/6 · Livrea Ufficiale Poste Nord & Collaudo Flotta",
		"desc": "Completa la verniciatura giallo-blu e omologa il TO-Posta Furgone EV su strada!",
		"materials": {},
		"cost_eur": 300.0,
		"rc_reward": 18
	}
]

const POSTE_PROJECT_ORDER: Array[String] = [
	"proj_rfid_sorting",
	"proj_smart_charging",
	"proj_route_ai",
	"proj_drone_handoff"
]

const POSTE_PROJECTS: Dictionary = {
	"proj_rfid_sorting": {
		"id": "proj_rfid_sorting",
		"title": "Smistamento Rapido RFID",
		"cost_eur": 550.0,
		"cost_rc": 10,
		"desc": "Elimina gli errori di tracciamento alle Poste Nord (+25% ricavi rotte furgone)."
	},
	"proj_smart_charging": {
		"id": "proj_smart_charging",
		"title": "Colonnine Fast-Charge EV",
		"cost_eur": 700.0,
		"cost_rc": 12,
		"desc": "Ricarica rapida in baia postale (-30% durata spedizioni flotta furgone)."
	},
	"proj_route_ai": {
		"id": "proj_route_ai",
		"title": "AI Instradamento Torino",
		"cost_eur": 950.0,
		"cost_rc": 18,
		"desc": "Ottimizzazione dinamica semafori e traffico (+35% ricavi rotte postali)."
	},
	"proj_drone_handoff": {
		"id": "proj_drone_handoff",
		"title": "Hub Interscambio Drone-Furgone",
		"cost_eur": 1200.0,
		"cost_rc": 22,
		"desc": "Sinergia automatica Lab Droni <-> Poste Nord (+€ 160/g e +8 🔬 RC/g)."
	}
}

const POSTE_ROUTE_ORDER: Array[String] = [
	"route_nord_mercato",
	"route_ogr_enterprise",
	"route_val_di_susa"
]

const POSTE_ROUTES: Dictionary = {
	"route_nord_mercato": {
		"id": "route_nord_mercato",
		"title": "Navetta Mercato Nord & Valdocco",
		"duration_mins": 60,
		"reward_eur": 540.0,
		"reward_rc": 8,
		"reward_rep": 8,
		"desc": "Giro pacchi tracciati tra Mercato Nord, San Carlo e Borgo Valdocco."
	},
	"route_ogr_enterprise": {
		"id": "route_ogr_enterprise",
		"title": "Consegna Prioritaria OGR & San Carlo",
		"duration_mins": 95,
		"reward_eur": 840.0,
		"reward_rc": 14,
		"reward_rep": 12,
		"desc": "Trasporto hardware protetto e corrispondenza direzionale per il polo OGR."
	},
	"route_val_di_susa": {
		"id": "route_val_di_susa",
		"title": "Espresso Interurbano Valle di Susa & Incubatore",
		"duration_mins": 130,
		"reward_eur": 1240.0,
		"reward_rc": 20,
		"reward_rep": 16,
		"desc": "Collegamento merci ad alta portata tra Miniera Alpina, Incubatore e Poste Nord."
	}
}

const POSTE_EXPRESS_TARGETS: Array[Dictionary] = [
	{"id": "studio_casa", "title": "Studio Tech · Via del Borgo", "pos": Vector3(0.0, 0.0, 4.0)},
	{"id": "officina_bellini", "title": "Officina Bellini (Viale Est)", "pos": Vector3(82.0, 0.0, 27.5)},
	{"id": "coworking_ogr", "title": "OGR Tech Hub Torino", "pos": Vector3(96.0, 0.0, 2.8)},
	{"id": "incubatore_i3p", "title": "Incubatore Startup Torino", "pos": Vector3(-13.5, 0.0, 50.0)}
]

# --- TorinoGram Photo Landmark Hunt & Auto-Acquisizione Missioni ---
const PHOTO_LANDMARK_ORDER: Array[String] = [
	"mole_antonelliana",
	"campus_einaudi",
	"fiume_po",
	"fontana_sancarlo",
	"touret_torino",
	"ufficio_postale",
	"miniera_alpina",
	"galleria_montagna",
	"ogr_hub"
]

const PHOTO_LANDMARKS: Dictionary = {
	"mole_antonelliana": {"id": "mole_antonelliana", "title": "Mole Antonelliana Oltre-Po", "pos": Vector3(44.0, 32.0, 140.0), "max_dist": 215.0, "min_dot": 0.56, "eur": 240.0, "rep": 12, "rc": 8, "mission": "Sopralluogo Urbano Comune di Torino", "sp": 8},
	"campus_einaudi": {"id": "campus_einaudi", "title": "Campus Universitario Einaudi", "pos": Vector3(74.0, 4.0, 100.0), "max_dist": 85.0, "min_dot": 0.54, "eur": 200.0, "rep": 10, "rc": 6, "mission": "Report Terza Missione Campus Einaudi", "sp": 10},
	"fiume_po": {"id": "fiume_po", "title": "Murazzi & Ponti sul Po", "pos": Vector3(16.0, 0.5, 70.0), "max_dist": 85.0, "min_dot": 0.55, "eur": 150.0, "rep": 8, "rc": 5, "mission": "Monitoraggio Fluviale Murazzi Po", "sp": 6},
	"fontana_sancarlo": {"id": "fontana_sancarlo", "title": "Fontana Piazza San Carlo", "pos": Vector3(0.0, 1.5, 21.0), "max_dist": 55.0, "min_dot": 0.62, "eur": 120.0, "rep": 6, "rc": 4, "mission": "Archivio Storico Borgo San Carlo", "sp": 5},
	"touret_torino": {"id": "touret_torino", "title": "Toret Storico di Torino", "pos": Vector3(-6.8, 0.9, 16.8), "max_dist": 45.0, "min_dot": 0.60, "eur": 110.0, "rep": 5, "rc": 4, "mission": "", "sp": 0},
	"ufficio_postale": {"id": "ufficio_postale", "title": "Ufficio Postale Torino Nord", "pos": Vector3(64.8, 2.2, 6.2), "max_dist": 55.0, "min_dot": 0.60, "eur": 140.0, "rep": 7, "rc": 5, "mission": "Verifica Hub Logistica Poste Nord", "sp": 5},
	"miniera_alpina": {"id": "miniera_alpina", "title": "Miniera Alpina Val di Susa", "pos": Vector3(-46.0, 2.5, -24.0), "max_dist": 65.0, "min_dot": 0.58, "eur": 180.0, "rep": 9, "rc": 6, "mission": "Perizia Geologica Polo Estrattivo", "sp": 8},
	"galleria_montagna": {"id": "galleria_montagna", "title": "Galleria Passo Alpino (Zona 2)", "pos": Vector3(51.0, 2.6, -40.0), "max_dist": 75.0, "min_dot": 0.56, "eur": 190.0, "rep": 9, "rc": 6, "mission": "Rilievo Strada Statale & Galleria Zona 2", "sp": 10},
	"ogr_hub": {"id": "ogr_hub", "title": "OGR Tech Hub Torino", "pos": Vector3(106.0, 3.0, 2.5), "max_dist": 65.0, "min_dot": 0.58, "eur": 190.0, "rep": 10, "rc": 6, "mission": "Audit Industriale OGR Tech Hub", "sp": 8}
}

# --- Campus Universitario Einaudi (5 Aule, Punti Scienza, Invenzioni, Esami & Networking) ---
const CAMPUS_AULE: Dictionary = {
	1: {"id": 1, "name": "Aula 1 · Ingegneria & Robotica", "short": "Aula 1 (Robotica)", "lectern_pos": Vector3(62.8, 0.0, 87.8), "topic": "Sistemi Meccatronici & Droni"},
	2: {"id": 2, "name": "Aula 2 · Informatica & AI", "short": "Aula 2 (AI/Cloud)", "lectern_pos": Vector3(74.0, 0.0, 87.8), "topic": "Algoritmi Cloud & WebForge"},
	3: {"id": 3, "name": "Aula 3 · Startup & Impresa", "short": "Aula 3 (Startup)", "lectern_pos": Vector3(85.2, 0.0, 87.8), "topic": "Business Tech & Terza Missione"},
	4: {"id": 4, "name": "Aula 4 · Cyber & Reti", "short": "Aula 4 (Cyber)", "lectern_pos": Vector3(65.5, 0.0, 112.2), "topic": "Sicurezza NetShield & Infrastrutture"},
	5: {"id": 5, "name": "Aula 5 · Scienze & Energia", "short": "Aula 5 (Scienze)", "lectern_pos": Vector3(82.5, 0.0, 112.2), "topic": "Materiali Critici & Mobilità EV"}
}

const CAMPUS_INVENTIONS_ORDER: Array[String] = [
	"inv_webforge",
	"inv_server",
	"inv_robot",
	"inv_drone",
	"inv_poste_van"
]

const CAMPUS_INVENTIONS: Dictionary = {
	"inv_webforge": {"id": "inv_webforge", "title": "Suite WebForge IDE & SaaS", "sp": 10, "rc": 4, "eur": 120.0, "desc": "Mostra dal vivo il motore di sviluppo siti e portali B2B."},
	"inv_server": {"id": "inv_server", "title": "Architettura Server Rack TO-OS", "sp": 14, "rc": 6, "eur": 180.0, "desc": "Spiega orchestrazione container e hosting ad alta disponibilità."},
	"inv_robot": {"id": "inv_robot", "title": "Prototipo Mining Robot MK1", "sp": 18, "rc": 8, "eur": 240.0, "desc": "Dimostra estrazione autonoma e raffinazione dalla Miniera Alpina."},
	"inv_drone": {"id": "inv_drone", "title": "Quadricottero TO-Drone MK1 LiDAR", "sp": 24, "rc": 12, "eur": 320.0, "desc": "Volo dimostrativo olografico del drone di ispezione Torino."},
	"inv_poste_van": {"id": "inv_poste_van", "title": "Furgone Elettrico TO-Posta EV", "sp": 26, "rc": 12, "eur": 360.0, "desc": "Case study su mobilità postale EV, RFID e smistamento AI."}
}

const CAMPUS_NETWORKING_ORDER: Array[String] = [
	"net_borsisti",
	"net_spinoff",
	"net_pnrr"
]

const CAMPUS_NETWORKING_PROJECTS: Dictionary = {
	"net_borsisti": {"id": "net_borsisti", "title": "Programma Borsisti & Ricerca", "req_conn": 1, "req_sp": 15, "cost_eur": 350.0, "daily_eur": 140.0, "daily_sp": 3, "desc": "Assumi tesisti Campus: +€ 140/g & +3 🧪 SP/g automatici."},
	"net_spinoff": {"id": "net_spinoff", "title": "Spin-Off Accademico Torino", "req_conn": 2, "req_sp": 35, "cost_eur": 750.0, "daily_eur": 220.0, "daily_sp": 4, "desc": "+€ 220/g e +20% compensi su bandi OGR / Enterprise."},
	"net_pnrr": {"id": "net_pnrr", "title": "Consorzio Nazionale Tech & PNRR", "req_conn": 3, "req_sp": 55, "cost_eur": 1200.0, "daily_eur": 340.0, "daily_sp": 6, "desc": "+€ 340/g, +6 🧪 SP/g & massimo prestigio accademico."}
}

# --- Torino Tech Bike Sprint (5 Varchi) ---
const BIKE_SPRINT_GATES: Array[Vector3] = [
	Vector3(0.0, 0.0, 26.0),
	Vector3(0.0, 0.0, 56.0),
	Vector3(26.0, 0.0, 62.8),
	Vector3(49.0, 0.0, 42.0),
	Vector3(22.0, 0.0, 18.0)
]
const BIKE_SPRINT_PAR_SEC: float = 75.0

# --- Stato Persistente ---
var post_ogr_quest_started: bool = false
var research_credits: int = 0
var carried_materials: Dictionary = {}
var materials_storage: Dictionary = {}
var tech_ranks: Dictionary = {}

var total_manual_extractions: int = 0
var total_materials_delivered: int = 0
var total_rc_earned: int = 0

var robots: Dictionary = {}
var conveyor_installed: bool = false
var conveyor_total_collected: int = 0
var _conveyor_tick_accum: float = 0.0
var _conveyor_rr_idx: int = 0
var _node_cooldowns: Dictionary = {}

var drone_assembly_step: int = 0 # 0..7 (7 = drone completato e collaudato)
var drone_built: bool = false
var drone_auto_logistics: bool = false
var active_drone_mission: Dictionary = {} # {"id": String, "remaining_mins": int, "total_mins": int}
var completed_drone_missions_count: int = 0

var poste_van_step: int = 0 # 0..6 (6 = furgone EV costruito e omologato)
var poste_van_built: bool = false
var poste_projects: Array[String] = []
var active_poste_route: Dictionary = {} # {"id": String, "remaining_mins": int, "total_mins": int}
var completed_poste_routes: int = 0
var active_poste_express: Dictionary = {} # {"id": String, "title": String, "pos": Vector3, "time_left": float, "streak": int}
var poste_express_completed_count: int = 0

var photo_album: Dictionary = {} # landmark_id -> {"day": int, "hour": int}
var photo_missions_done: Array[String] = []
var bike_sprint_active: bool = false
var bike_sprint_gate_idx: int = 0
var bike_sprint_elapsed_sec: float = 0.0
var bike_sprint_best_sec: float = 0.0

var science_points: int = 0
var total_science_earned: int = 0
var campus_stage: String = "lecture_pending" # "lecture_pending" -> "waiting_exam" -> "exam_ready"
var active_campus_aula: int = 1
var scheduled_exam_day: int = 0
var campus_lectures_completed: int = 0
var campus_exams_completed: int = 0
var campus_invigilation_active: bool = false
var campus_invigilation_time_left: float = 0.0
var campus_invigilation_caught: int = 0
var campus_invigilation_escaped: int = 0
var campus_invigilation_aula: int = 1
var uni_connections: int = 0
var shown_inventions: Array[String] = []
var active_campus_showcase: String = ""
var campus_networking_unlocked: Array[String] = []

var unlocked_departments: Array[String] = []
var active_incidents: Dictionary = {} # inc_id -> Dictionary

var owned_vehicles: Array[String] = ["foot"]
var active_vehicle: String = "foot"
var has_pickaxe: bool = false
var pickaxe_equipped: bool = false

# --- Alias di compatibilità UI/Test ---
var ogr_tech_mission_started: bool:
	get:
		return post_ogr_quest_started
	set(v):
		post_ogr_quest_started = v
var warehouse_materials: Dictionary:
	get:
		return materials_storage
var conveyor_unlocked: bool:
	get:
		return conveyor_installed
var drone_step: int:
	get:
		return drone_assembly_step
var drone_assembled: bool:
	get:
		return drone_built
var drone_missions_completed: int:
	get:
		return completed_drone_missions_count

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_init_defaults()
	if is_instance_valid(EventBus):
		EventBus.time_tick.connect(_on_time_tick)
		EventBus.day_passed.connect(_on_day_passed)

func _init_defaults() -> void:
	for m in MATERIAL_ORDER:
		if not carried_materials.has(m):
			carried_materials[m] = 0
		if not materials_storage.has(m):
			materials_storage[m] = 0
	for b in TECH_BRANCH_ORDER:
		if not tech_ranks.has(b):
			tech_ranks[b] = 0
	if not robots.has(1):
		robots[1] = _default_robot_state(1)
	if not robots.has(2):
		robots[2] = _default_robot_state(2)
	if not ("foot" in owned_vehicles):
		owned_vehicles.append("foot")

func _default_robot_state(slot: int) -> Dictionary:
	var rec: Dictionary = ROBOT_RECIPES.get(slot, ROBOT_RECIPES[1])
	return {
		"slot": slot,
		"built": false,
		"level": 1,
		"condition": 100.0,
		"jammed": false,
		"timer_mins": 0,
		"cycle_index": 0,
		"hopper": {},
		"hopper_cap": int(rec.get("hopper_cap", 18)),
		"total_produced": 0
	}

func reset() -> void:
	_reset_v19_state()
	post_ogr_quest_started = false
	research_credits = 0
	carried_materials.clear()
	materials_storage.clear()
	tech_ranks.clear()
	total_manual_extractions = 0
	total_materials_delivered = 0
	total_rc_earned = 0
	robots.clear()
	conveyor_installed = false
	_node_cooldowns.clear()
	drone_assembly_step = 0
	drone_built = false
	drone_auto_logistics = false
	active_drone_mission.clear()
	completed_drone_missions_count = 0
	unlocked_departments.clear()
	active_incidents.clear()
	owned_vehicles = ["foot"]
	active_vehicle = "foot"
	has_pickaxe = false
	pickaxe_equipped = false
	_init_defaults()
	if is_instance_valid(EventBus):
		EventBus.materials_changed.emit()
		EventBus.tech_ops_updated.emit()

# ==============================================================================
# PROGRESSIONE MISSIONI POST-OGR
# ==============================================================================

func is_post_ogr_unlocked() -> bool:
	if post_ogr_quest_started:
		return true
	if is_instance_valid(ContractManager) and ContractManager.is_ogr_unlocked():
		return true
	return false

func start_post_ogr_expansion() -> void:
	if not post_ogr_quest_started:
		post_ogr_quest_started = true
		EventBus.notification_posted.emit(
			"Fase 3 Avviata: Miniera Alpina & Polo Estrattivo!",
			"L'Ing. Andrea Viale e l'Ing. Dario Ferrero ti hanno aperto la Miniera Alpina Val di Susa (oltre Parco Valentino Nord). Estrai i primi materiali e consegnali alla Raffineria!",
			"contract"
		)
		EventBus.tech_ops_updated.emit()
		SaveManager.request_auto_save()

func start_ogr_tech_mission() -> void:
	start_post_ogr_expansion()

func get_post_ogr_stage() -> String:
	if not is_post_ogr_unlocked():
		return "locked"
	if not post_ogr_quest_started and total_materials_delivered == 0:
		return "talk_viale"
	if total_materials_delivered < 6 and get_tech_rank("tech_automation") == 0 and not is_robot_built(1):
		return "gather_materials"
	if get_tech_rank("tech_automation") < 1 and not is_robot_built(1):
		return "unlock_robot_tech"
	if not is_robot_built(1):
		return "build_robot_mk1"
	if campus_lectures_completed == 0 and science_points < 10:
		return "campus_lecture"
	if not drone_built:
		if get_tech_rank("tech_drone_avionics") < 1 and drone_assembly_step == 0:
			return "unlock_drone_tech"
		return "assemble_drone"
	if campus_exams_completed == 0 and is_exam_ready_today():
		return "campus_exam"
	if unlocked_departments.is_empty():
		return "expand_departments"
	return "tech_giant"

func get_post_ogr_objective_text() -> String:
	var st := get_post_ogr_stage()
	match st:
		"talk_viale":
			return "OGR Tech Hub: parla con l'Ing. Andrea Viale o con l'Ing. Dario Ferrero alla Miniera Alpina per avviare il Polo Materiali & Robotica."
		"gather_materials":
			var carried := get_carried_total()
			if carried > 0:
				return "Miniera Alpina: consegna i %d materiali trasportati alla Raffineria di Cava per ottenere 🔬 Crediti di Ricerca (%d/6 consegnati)." % [carried, total_materials_delivered]
			return "Miniera Alpina Val di Susa (Nord Parco Valentino): estrai Rame, Silicio e Alluminio dai filoni e consegnali alla Raffineria (%d/6)." % total_materials_delivered
		"unlock_robot_tech":
			return "Apri 'Conoscenza R&D' su TO-OS e sblocca 'Automazione & Robotica Lv.1' (12 🔬 RC, attuali: %d RC)." % research_credits
		"build_robot_mk1":
			return "Miniera Alpina: assembla fisicamente il 'Mining Robot MK1' sulla Piazzola Robot 1 (4 Rame, 3 Silicio, 2 Circuiti, € 450)."
		"campus_lecture":
			return "Terza Missione Campus Einaudi (oltre Ponte Po): entra in Aula %d evidenziata e mostra una tua invenzione agli studenti per 🧪 Punti Scienza!" % active_campus_aula
		"unlock_drone_tech":
			return "Raccogli risorse dal Mining Robot MK1 e sblocca 'Hardware & Avionica Droni Lv.1' (15 🔬 RC, attuali: %d RC) su TO-OS." % research_credits
		"assemble_drone":
			var step_info := get_current_drone_step_info()
			return "Lab Droni Torino (Borgo Po): completa '%s' sul Banco Assemblaggio 3D (%d/7 fasi)." % [str(step_info.get("title", "Assemblaggio Drone")), drone_assembly_step]
		"campus_exam":
			return "Appello d'Esame al Campus Einaudi: entra in Aula %d evidenziata e controlla che gli studenti non copino (+🧪 Scienza & Networking)!" % active_campus_aula
		"expand_departments":
			return "TO-Drone MK1 operativo! Lancia missioni di volo dalla Piazzola H, potenzia Poste Nord EV o fonda i Dipartimenti all'Incubatore (Borgo Po)."
		"tech_giant":
			return "Fase 4 Tech Giant attiva (%d/3 Dipartimenti · %d 🧪 SP): gestisci Droni, Poste EV, Campus Einaudi e Bandi Tier IV!" % [unlocked_departments.size(), science_points]
		_:
			return ""

# ==============================================================================
# MATERIALI, RACCOLTA FISICA E CONSEGNA (VENDITA € / CREDITI RICERCA 🔬 RC)
# ==============================================================================

func get_material_name(mat_id: String) -> String:
	var d: Dictionary = MATERIALS.get(mat_id, {})
	return str(d.get("name", mat_id))

func get_material_short(mat_id: String) -> String:
	var d: Dictionary = MATERIALS.get(mat_id, {})
	return str(d.get("short", mat_id))

func get_carried_count(mat_id: String) -> int:
	return maxi(0, int(carried_materials.get(mat_id, 0)))

func get_carried_total() -> int:
	var tot := 0
	for k in MATERIAL_ORDER:
		tot += get_carried_count(k)
	return tot

func get_stored_count(mat_id: String) -> int:
	return maxi(0, int(materials_storage.get(mat_id, 0)))

func get_stored_total() -> int:
	var tot := 0
	for k in MATERIAL_ORDER:
		tot += get_stored_count(k)
	return tot

func get_max_carry_capacity() -> int:
	var base := 12 + 6 * get_tech_rank("tech_extraction")
	var vdef: Dictionary = VEHICLES.get(active_vehicle, {})
	base += int(vdef.get("carry_bonus", 0))
	return base

func get_warehouse_count(mat_id: String) -> int:
	return get_stored_count(mat_id)

func get_warehouse_total() -> int:
	return get_stored_total()

func get_carry_capacity() -> int:
	return get_max_carry_capacity()

func get_active_vehicle_name() -> String:
	return str(VEHICLES.get(active_vehicle, {}).get("name", "A Piedi"))

func add_research_credits(amount: int, reason: String = "") -> void:
	if amount <= 0:
		return
	research_credits += amount
	total_rc_earned += amount
	if is_instance_valid(EventBus):
		EventBus.research_credits_changed.emit(research_credits, amount, reason)
		EventBus.tech_ops_updated.emit()

func add_stored_material(mat_id: String, qty: int) -> void:
	if qty <= 0 or not MATERIALS.has(mat_id):
		return
	materials_storage[mat_id] = get_stored_count(mat_id) + qty
	if is_instance_valid(EventBus):
		EventBus.materials_changed.emit()
		EventBus.backpack_updated.emit()

func has_stored_materials(reqs: Dictionary) -> bool:
	for k in reqs:
		if get_stored_count(str(k)) < int(reqs[k]):
			return false
	return true

func consume_stored_materials(reqs: Dictionary) -> bool:
	if not has_stored_materials(reqs):
		return false
	for k in reqs:
		var need := int(reqs[k])
		materials_storage[str(k)] = maxi(0, get_stored_count(str(k)) - need)
	if is_instance_valid(EventBus):
		EventBus.materials_changed.emit()
		EventBus.backpack_updated.emit()
	return true

func extract_from_node(node_id: String) -> Dictionary:
	if not post_ogr_quest_started and is_instance_valid(ContractManager) and ContractManager.is_ogr_unlocked():
		post_ogr_quest_started = true

	var cap := get_max_carry_capacity()
	var cur_carried := get_carried_total()
	if cur_carried >= cap:
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit(
			"Cassa di Trasporto Piena (%d/%d)" % [cur_carried, cap],
			"Consegna i materiali alla Raffineria Miniera Alpina prima di estrarre ancora!",
			"warning"
		)
		return {"ok": false, "reason": "full"}

	if is_instance_valid(NeedsManager) and NeedsManager.get_energy() < 5.0:
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit(
			"Energia Insufficiente",
			"Sei troppo stanco per azionare l'estrattore. Bevi un caffè o riposa in studio!",
			"warning"
		)
		return {"ok": false, "reason": "no_energy"}

	var ext_rank := get_tech_rank("tech_extraction")
	var base_yield := 2 + ext_rank
	if "dept_hardware" in unlocked_departments:
		base_yield += 1
	if active_incidents.has("inc_power_dip"):
		base_yield = maxi(1, base_yield - 1)

	var room := cap - cur_carried
	var actual_yield := mini(base_yield, room)
	var gained: Dictionary = {}

	for i in range(actual_yield):
		var mat_id := _pick_material_for_node(node_id, i, ext_rank)
		carried_materials[mat_id] = get_carried_count(mat_id) + 1
		gained[mat_id] = int(gained.get(mat_id, 0)) + 1

	total_manual_extractions += 1
	if is_instance_valid(NeedsManager):
		var energy_cost := maxf(1.5, 3.0 - 0.5 * float(ext_rank))
		NeedsManager.apply_effects(0.0, -energy_cost)

	var summary_parts: Array[String] = []
	for m in gained:
		summary_parts.append("+%d %s" % [int(gained[m]), get_material_short(str(m))])

	SoundManager.play_ui_success()
	EventBus.notification_posted.emit(
		"Materiali Estratti (%d/%d in Cassa)" % [get_carried_total(), cap],
		"%s — Trasportali alla Raffineria Miniera Alpina per ottenere 🔬 Crediti di Ricerca o €!" % ", ".join(summary_parts),
		"info"
	)
	EventBus.materials_changed.emit()
	EventBus.backpack_updated.emit()
	EventBus.tech_ops_updated.emit()
	return {"ok": true, "gained": gained, "carried_total": get_carried_total()}

func is_pickaxe_equipped() -> bool:
	return has_pickaxe and pickaxe_equipped and active_vehicle != "bike"

func acquire_pickaxe(auto_equip: bool = true) -> void:
	var newly_acquired := not has_pickaxe
	has_pickaxe = true
	if auto_equip and active_vehicle != "bike":
		pickaxe_equipped = true
	if newly_acquired:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_success()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"Piccone da Miniera Equipaggiato",
				"Avvicinati ai filoni di minerali e usa [Click Sx] o [E] per spaccare i cristalli! ([Q] / [1] per riporre)",
				"success"
			)
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.backpack_updated.emit()

func set_pickaxe_equipped(val: bool) -> void:
	if not has_pickaxe:
		pickaxe_equipped = false
	elif val and active_vehicle == "bike":
		pickaxe_equipped = false
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("In Sella alla Bici", "Scendi dalla bici ([F]) per impugnare il piccone.", "info")
	else:
		pickaxe_equipped = val
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.backpack_updated.emit()

func toggle_pickaxe_equipped() -> bool:
	if not has_pickaxe:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"Nessun Piccone",
				"Prendi il Piccone da Miniera alla rastrelliera vicino all'Ing. Ferrero!",
				"info"
			)
		return false
	set_pickaxe_equipped(not pickaxe_equipped)
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_click()
	return pickaxe_equipped

func extract_chip_from_node(node_id: String, is_shatter: bool = false) -> Dictionary:
	if not post_ogr_quest_started and is_instance_valid(ContractManager) and ContractManager.is_ogr_unlocked():
		post_ogr_quest_started = true

	var cap := get_max_carry_capacity()
	var cur_carried := get_carried_total()
	if cur_carried >= cap:
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit(
			"Cassa di Trasporto Piena (%d/%d)" % [cur_carried, cap],
			"Consegna i materiali alla Raffineria Miniera Alpina prima di spaccare ancora!",
			"warning"
		)
		return {"ok": false, "reason": "full"}

	if is_instance_valid(NeedsManager) and NeedsManager.get_energy() < 3.0:
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit(
			"Energia Insufficiente",
			"Sei troppo stanco per picconare! Bevi da un Toret o riposa.",
			"warning"
		)
		return {"ok": false, "reason": "no_energy"}

	var ext_rank := get_tech_rank("tech_extraction")
	var chip_yield := 1
	if is_shatter:
		chip_yield = 1 + ext_rank + (1 if "dept_hardware" in unlocked_departments else 0)
		if active_incidents.has("inc_power_dip"):
			chip_yield = maxi(1, chip_yield - 1)
	var actual_yield := mini(chip_yield, cap - cur_carried)
	var gained: Dictionary = {}
	for i in range(actual_yield):
		var mat_id := _pick_material_for_node(node_id, i + (2 if is_shatter else 0), ext_rank)
		carried_materials[mat_id] = get_carried_count(mat_id) + 1
		gained[mat_id] = int(gained.get(mat_id, 0)) + 1

	if is_shatter:
		total_manual_extractions += 1
	if is_instance_valid(NeedsManager):
		var energy_cost := maxf(0.5, 1.0 - 0.15 * float(ext_rank))
		NeedsManager.apply_effects(0.0, -energy_cost)

	var summary_parts: Array[String] = []
	for m in gained:
		summary_parts.append("+%d %s" % [int(gained[m]), get_material_short(str(m))])
	var title_txt := ("⚡ Filone Frantumato! (%d/%d in Cassa)" if is_shatter else "⛏ Scheggia Estratta (%d/%d)") % [get_carried_total(), cap]
	EventBus.notification_posted.emit(title_txt, ", ".join(summary_parts), "success" if is_shatter else "info")
	EventBus.materials_changed.emit()
	EventBus.backpack_updated.emit()
	EventBus.tech_ops_updated.emit()
	return {"ok": true, "gained": gained, "carried_total": get_carried_total()}

func _pick_material_for_node(node_id: String, idx: int, ext_rank: int) -> String:
	match node_id:
		"node_copper", "vein_copper":
			if idx % 2 == 0:
				return "copper"
			return "circuits" if (total_manual_extractions + idx) % 2 == 0 else "copper"
		"node_silicon", "vein_silicon":
			if idx % 2 == 0:
				return "silicon"
			return "circuits" if (total_manual_extractions + idx) % 2 == 0 else "silicon"
		"node_alloy", "vein_alloy", _:
			if idx == 0:
				return "aluminum"
			if ext_rank >= 1 or total_materials_delivered >= 6:
				return "rare_earths" if (total_manual_extractions + idx) % 2 == 0 else "composites"
			return "composites" if idx % 2 == 1 else "rare_earths"

## Consegna i materiali trasportati alla Stazione di Raffinazione:
## li deposita nel Magazzino Aziendale (usabili per Robot e Drone) e accredita 🔬 Crediti di Ricerca!
func deliver_carried_for_research() -> Dictionary:
	var tot := get_carried_total()
	if tot <= 0:
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit(
			"Nessun Materiale in Cassa",
			"Estrai prima i materiali dai 3 filoni della Miniera Alpina e portali qui!",
			"warning"
		)
		return {"ok": false, "units": 0, "rc_gained": 0}

	var raw_rc := 0.0
	var parts: Array[String] = []
	for k in MATERIAL_ORDER:
		var q := get_carried_count(k)
		if q <= 0:
			continue
		var def: Dictionary = MATERIALS[k]
		raw_rc += float(q) * float(def.get("rc_value", 2))
		materials_storage[k] = get_stored_count(k) + q
		carried_materials[k] = 0
		parts.append("%dx %s" % [q, get_material_short(k)])

	var mult := 1.0 + 0.15 * float(get_tech_rank("tech_extraction"))
	var rc_gain := maxi(1, int(roundf(raw_rc * mult)))
	total_materials_delivered += tot
	add_research_credits(rc_gain, "Raffinazione Materiali Miniera Alpina")
	GameManager.reputation_points += maxi(1, tot / 2)

	SoundManager.play_ui_success()
	EventBus.notification_posted.emit(
		"Materiali Raffinati & Stoccati!",
		"Consegnati %s al magazzino R&D: +%d 🔬 Crediti di Ricerca (Totale: %d RC)!" % [", ".join(parts), rc_gain, research_credits],
		"success"
	)
	EventBus.materials_changed.emit()
	EventBus.backpack_updated.emit()
	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return {"ok": true, "units": tot, "rc_gained": rc_gain}

## Vende i materiali nella cassa di trasporto per denaro immediato (€).
func sell_carried_materials() -> Dictionary:
	var tot := get_carried_total()
	if tot <= 0:
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit("Cassa Vuota", "Non stai trasportando materiali da vendere.", "warning")
		return {"ok": false, "units": 0, "earned": 0.0}

	var revenue := 0.0
	for k in MATERIAL_ORDER:
		var q := get_carried_count(k)
		if q <= 0:
			continue
		var def: Dictionary = MATERIALS[k]
		revenue += float(q) * float(def.get("sell_price", 20.0))
		carried_materials[k] = 0

	revenue = snappedf(revenue, 0.01)
	total_materials_delivered += tot
	EconomyManager.earn(revenue, "Vendita Materiali Tecnologici Raffinati (%d unità)" % tot)
	SoundManager.play_cash_register()
	EventBus.notification_posted.emit(
		"Materiali Venduti!",
		"Hai incassato € %0.2f per %d unità di materiali grezzi." % [revenue, tot],
		"success"
	)
	EventBus.materials_changed.emit()
	EventBus.backpack_updated.emit()
	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return {"ok": true, "units": tot, "earned": revenue}

func deliver_carried_materials(mode: String = "research") -> Dictionary:
	if mode == "sell":
		var res := sell_carried_materials()
		res["euros"] = float(res.get("earned", 0.0))
		return res
	var res2 := deliver_carried_for_research()
	res2["euros"] = 0.0
	return res2

func sell_stored_material(mat_id: String, qty: int = 1) -> float:
	if qty <= 0 or not MATERIALS.has(mat_id):
		return 0.0
	var avail := get_stored_count(mat_id)
	if avail < qty:
		return 0.0
	var price := float(MATERIALS[mat_id].get("sell_price", 20.0)) * float(qty)
	materials_storage[mat_id] = avail - qty
	EconomyManager.earn(price, "Vendita Stock Magazzino: %dx %s" % [qty, get_material_short(mat_id)])
	SoundManager.play_cash_register()
	EventBus.materials_changed.emit()
	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return price

# ==============================================================================
# ALBERO RICERCA TECNOLOGICA A 6 RAMI (🔬 CREDITI DI RICERCA)
# ==============================================================================

func get_tech_rank(branch_id: String) -> int:
	return clampi(int(tech_ranks.get(branch_id, 0)), 0, MAX_TECH_RANK)

func get_total_tech_rank() -> int:
	var tot := 0
	for b in TECH_BRANCH_ORDER:
		tot += get_tech_rank(b)
	return tot

func get_next_tech_rc_cost(branch_id: String) -> int:
	var def: Dictionary = TECH_BRANCHES.get(branch_id, {})
	if def.is_empty():
		return -1
	var cur := get_tech_rank(branch_id)
	if cur >= MAX_TECH_RANK:
		return -1
	var costs: Array = def.get("rc_costs", [])
	if cur >= costs.size():
		return -1
	return int(costs[cur])

func can_unlock_tech(branch_id: String) -> Dictionary:
	if not TECH_BRANCHES.has(branch_id):
		return {"allowed": false, "reason": "Ramo tecnologico non valido."}
	var cur := get_tech_rank(branch_id)
	if cur >= MAX_TECH_RANK:
		return {"allowed": false, "reason": "Livello massimo raggiunto (3/3).", "cost_rc": -1}
	var cost_rc := get_next_tech_rc_cost(branch_id)
	if research_credits < cost_rc:
		return {
			"allowed": false,
			"reason": "Crediti di Ricerca insufficienti: servono %d 🔬 RC (hai %d RC). Consegna materiali alla Raffineria!" % [cost_rc, research_credits],
			"cost_rc": cost_rc
		}
	return {"allowed": true, "reason": "", "cost_rc": cost_rc}

func unlock_tech(branch_id: String) -> bool:
	var chk := can_unlock_tech(branch_id)
	if not bool(chk.get("allowed", false)):
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit("Ricerca Tecnologica Bloccata", str(chk.get("reason", "")), "warning")
		return false

	var cost_rc := int(chk.get("cost_rc", 0))
	research_credits -= cost_rc
	var new_rk := get_tech_rank(branch_id) + 1
	tech_ranks[branch_id] = new_rk
	var title := str(TECH_BRANCHES[branch_id].get("title", branch_id))

	SoundManager.play_ui_success()
	EventBus.research_credits_changed.emit(research_credits, -cost_rc, "Ricerca: %s Lv.%d" % [title, new_rk])
	EventBus.notification_posted.emit(
		"Tecnologia Sbloccata! (🔬 -%d RC)" % cost_rc,
		"%s potenziata a Livello %d/%d!" % [title, new_rk, MAX_TECH_RANK],
		"success"
	)
	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return true

func research_branch(branch_id: String) -> bool:
	return unlock_tech(branch_id)

func get_all_tech_branches() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for b in TECH_BRANCH_ORDER:
		var def: Dictionary = TECH_BRANCHES[b].duplicate(true)
		var rk := get_tech_rank(b)
		var chk := can_unlock_tech(b)
		def["rank"] = rk
		def["max_rank"] = MAX_TECH_RANK
		def["next_rc_cost"] = get_next_tech_rc_cost(b)
		def["next_euro_cost"] = 0.0
		def["can_unlock"] = bool(chk.get("allowed", false))
		def["can_research"] = bool(chk.get("allowed", false))
		def["block_reason"] = str(chk.get("reason", ""))
		out.append(def)
	return out

# --- Moltiplicatori R&D Post-OGR ---
func get_webforge_tech_speed_bonus() -> float:
	return 0.45 * float(get_tech_rank("tech_software_ai"))

func get_employee_tech_speed_mult() -> float:
	var mult := 1.0 + 0.15 * float(get_tech_rank("tech_software_ai"))
	if "dept_cloud_ai" in unlocked_departments:
		mult += 0.25
	return mult

func get_rack_tech_mult() -> float:
	var mult := 1.0 + 0.15 * float(get_tech_rank("tech_cloud_infra"))
	if "dept_cloud_ai" in unlocked_departments:
		mult += 0.25
	return mult

func get_netshield_tech_mult() -> float:
	return 1.0 + 0.15 * float(get_tech_rank("tech_cyber_defense"))

# ==============================================================================
# MINING ROBOT MK1, MK2 & NASTRO TRASPORTATORE (AUTOMAZIONE FASE 3)
# ==============================================================================

func is_robot_built(slot: int = 1) -> bool:
	var r: Dictionary = robots.get(slot, {})
	return bool(r.get("built", false))

func get_robot_state(slot: int = 1) -> Dictionary:
	return robots.get(slot, _default_robot_state(slot))

func get_robot_hopper_total(slot: int = 1) -> int:
	var r: Dictionary = get_robot_state(slot)
	var h: Dictionary = r.get("hopper", {})
	var tot := 0
	for k in h:
		tot += maxi(0, int(h[k]))
	return tot

func get_robot_stored_total(slot: int = 1) -> int:
	return get_robot_hopper_total(slot)

func get_robot_capacity(slot: int = 1) -> int:
	return int(get_robot_state(slot).get("hopper_cap", 18))

func can_build_mining_robot(slot: int = 1) -> Dictionary:
	if not ROBOT_RECIPES.has(slot):
		return {"allowed": false, "reason": "Slot robot non valido."}
	if is_robot_built(slot):
		return {"allowed": false, "reason": "Il Mining Robot nello slot %d è già installato e operativo!" % slot}
	var rec: Dictionary = ROBOT_RECIPES[slot]
	var req_tech := int(rec.get("tech_req", 1))
	if get_tech_rank("tech_automation") < req_tech:
		return {
			"allowed": false,
			"reason": "Richiede ricerca 'Automazione & Robotica Lv.%d' su TO-OS." % req_tech
		}
	var req_mats: Dictionary = rec.get("materials", {})
	var missing: Array[String] = []
	for m in req_mats:
		var need := int(req_mats[m])
		var have := get_stored_count(str(m))
		if have < need:
			missing.append("%s (%d/%d)" % [get_material_short(str(m)), have, need])
	if not missing.is_empty():
		return {
			"allowed": false,
			"reason": "Materiali in magazzino insufficienti: %s. Consegna materiali alla Raffineria Miniera Alpina!" % ", ".join(missing)
		}
	var cost_eur := float(rec.get("cost_eur", 450.0))
	if not EconomyManager.can_afford(cost_eur):
		return {
			"allowed": false,
			"reason": "Fondi insufficienti: servono € %0.2f per i servomotori e il telaio." % cost_eur
		}
	return {"allowed": true, "reason": ""}

func build_mining_robot(slot: int = 1) -> bool:
	var chk := can_build_mining_robot(slot)
	if not bool(chk.get("allowed", false)):
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit("Costruzione Robot Bloccata", str(chk.get("reason", "")), "warning")
		return false

	var rec: Dictionary = ROBOT_RECIPES[slot]
	var cost_eur := float(rec.get("cost_eur", 450.0))
	var req_mats: Dictionary = rec.get("materials", {})
	if not EconomyManager.spend(cost_eur, "Assemblaggio " + str(rec["name"])):
		return false
	consume_stored_materials(req_mats)

	var st := _default_robot_state(slot)
	st["built"] = true
	st["condition"] = 100.0
	robots[slot] = st

	GameManager.reputation_points += 18 if slot == 1 else 28
	add_research_credits(8 if slot == 1 else 15, "Messa in servizio " + str(rec["name"]))
	if is_instance_valid(UpgradeManager):
		UpgradeManager.add_stars(2, str(rec["name"]) + " Costruito!")

	SoundManager.play_ui_success()
	EventBus.notification_posted.emit(
		"%s Operativo!" % str(rec["name"]),
		"Il robot ha iniziato l'estrazione autonoma alla Miniera Alpina! Raccogli periodicamente i materiali dal suo deposito.",
		"success"
	)
	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return true

func upgrade_mining_robot(slot: int = 1) -> bool:
	if not is_robot_built(slot):
		return false
	var r: Dictionary = robots[slot]
	var cur_lvl := int(r.get("level", 1))
	if cur_lvl >= 3:
		EventBus.notification_posted.emit("Potenziamento Massimo", "Questo Mining Robot è già al Livello 3/3!", "info")
		return false
	var cost_eur := 320.0 * float(cur_lvl)
	var cost_rc := 8 * cur_lvl
	if research_credits < cost_rc:
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit("RC Insufficienti", "Servono %d 🔬 RC per potenziare il firmware del robot." % cost_rc, "warning")
		return false
	if not EconomyManager.can_afford(cost_eur):
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit("Fondi Insufficienti", "Servono € %0.2f per potenziare il Mining Robot." % cost_eur, "warning")
		return false
	EconomyManager.spend(cost_eur, "Upgrade Firmware & Trivella Mining Robot #%d Lv.%d" % [slot, cur_lvl + 1])
	research_credits -= cost_rc
	r["level"] = cur_lvl + 1
	r["hopper_cap"] = int(r.get("hopper_cap", 18)) + 8
	r["condition"] = 100.0
	r["jammed"] = false
	SoundManager.play_ui_success()
	EventBus.research_credits_changed.emit(research_credits, -cost_rc, "Upgrade Mining Robot")
	EventBus.notification_posted.emit(
		"Mining Robot Potenziato a Lv.%d!" % (cur_lvl + 1),
		"Velocità d'estrazione aumentata, usura ridotta e capienza hopper estesa a %d unità!" % int(r["hopper_cap"]),
		"success"
	)
	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return true

func maintain_mining_robot(slot: int = 1) -> bool:
	if not is_robot_built(slot):
		return false
	var r: Dictionary = robots[slot]
	r["condition"] = 100.0
	r["jammed"] = false
	if active_incidents.has("inc_robot_jam"):
		active_incidents.erase("inc_robot_jam")
		EventBus.incident_changed.emit()
	SoundManager.play_ui_success()
	EventBus.notification_posted.emit(
		"Manutenzione Robot Completata",
		"Trivelle lubrificate, sensori puliti e batteria al 100%. Il Mining Robot #%d è tornato a pieno regime!" % slot,
		"success"
	)
	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return true

func collect_robot_hopper(slot: int = 1) -> Dictionary:
	if not is_robot_built(slot):
		return {"ok": false, "units": 0, "rc": 0}
	var r: Dictionary = robots[slot]
	var hopper: Dictionary = r.get("hopper", {})
	var tot := 0
	var rc_bonus := 0
	var parts: Array[String] = []
	for k in MATERIAL_ORDER:
		var q := maxi(0, int(hopper.get(k, 0)))
		if q <= 0:
			continue
		tot += q
		materials_storage[k] = get_stored_count(k) + q
		rc_bonus += maxi(1, int(MATERIALS[k].get("rc_value", 2)) * q / 2)
		hopper[k] = 0
		parts.append("%dx %s" % [q, get_material_short(k)])
	r["hopper"] = hopper

	if tot <= 0:
		EventBus.notification_posted.emit(
			"Deposito Robot Vuoto",
			"Il Mining Robot #%d sta ancora scavando (Condizione: %d%%). Torna tra poco!" % [slot, int(r.get("condition", 100.0))],
			"info"
		)
		return {"ok": false, "units": 0, "rc": 0}

	add_research_credits(rc_bonus, "Raccolta Hopper Mining Robot #%d" % slot)
	SoundManager.play_ui_success()
	EventBus.notification_posted.emit(
		"Deposito Mining Robot #%d Svuotato!" % slot,
		"Trasferiti in magazzino %s (+%d 🔬 RC)!" % [", ".join(parts), rc_bonus],
		"success"
	)
	EventBus.materials_changed.emit()
	EventBus.backpack_updated.emit()
	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return {"ok": true, "units": tot, "rc": rc_bonus}

func collect_from_robot(slot: int = 1) -> int:
	return int(collect_robot_hopper(slot).get("units", 0))

func can_build_conveyor() -> Dictionary:
	if conveyor_installed:
		return {"allowed": false, "reason": "Il Nastro Trasportatore OGR è già installato."}
	if get_tech_rank("tech_automation") < 2:
		return {"allowed": false, "reason": "Richiede 'Automazione & Robotica Lv.2' su TO-OS."}
	var req_mats: Dictionary = CONVEYOR_RECIPE["materials"]
	if not has_stored_materials(req_mats):
		return {"allowed": false, "reason": "Servono 4 Alluminio, 3 Rame e 2 Circuiti in magazzino."}
	var cost := float(CONVEYOR_RECIPE["cost_eur"])
	if not EconomyManager.can_afford(cost):
		return {"allowed": false, "reason": "Servono € %0.2f per il Nastro Trasportatore." % cost}
	return {"allowed": true, "reason": ""}

func build_conveyor() -> bool:
	var chk := can_build_conveyor()
	if not bool(chk.get("allowed", false)):
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit("Nastro Trasportatore Bloccato", str(chk.get("reason", "")), "warning")
		return false
	EconomyManager.spend(float(CONVEYOR_RECIPE["cost_eur"]), "Installazione " + str(CONVEYOR_RECIPE["name"]))
	consume_stored_materials(CONVEYOR_RECIPE["materials"])
	conveyor_installed = true
	for slot in [1, 2]:
		if robots.has(slot):
			robots[slot]["hopper_cap"] = int(robots[slot].get("hopper_cap", 18)) + 12
	add_research_credits(10, "Nastro Trasportatore OGR Installato")
	SoundManager.play_ui_success()
	EventBus.notification_posted.emit(
		"Nastro Trasportatore OGR Attivo!",
		"I materiali estratti dai Mining Robot vengono ora convogliati e raffinati automaticamente al 50% direttamente nel magazzino!",
		"success"
	)
	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return true

func unlock_conveyor() -> bool:
	return build_conveyor()

func _tick_robots(minutes: int) -> Dictionary:
	var total_auto_units := 0
	var total_auto_rc := 0
	var auto_rank := get_tech_rank("tech_automation")
	var has_hw_dept := "dept_hardware" in unlocked_departments

	for slot in [1, 2]:
		if not is_robot_built(slot):
			continue
		var r: Dictionary = robots[slot]
		if has_hw_dept:
			r["condition"] = 100.0
			r["jammed"] = false
		if bool(r.get("jammed", false)) or float(r.get("condition", 100.0)) <= 15.0:
			continue

		var base_cycle := int(ROBOT_RECIPES[slot].get("cycle_minutes", 30))
		var lvl := int(r.get("level", 1))
		var eff_cycle := maxi(10, base_cycle - (auto_rank * 4) - ((lvl - 1) * 4))
		if active_incidents.has("inc_power_dip"):
			eff_cycle = int(roundf(float(eff_cycle) * 1.35))

		r["timer_mins"] = int(r.get("timer_mins", 0)) + minutes
		while int(r["timer_mins"]) >= eff_cycle:
			r["timer_mins"] = int(r["timer_mins"]) - eff_cycle
			var cyc := int(r.get("cycle_index", 0))
			r["cycle_index"] = cyc + 1
			var pool: Array[String] = ["copper", "silicon", "aluminum", "circuits"]
			if slot == 2 or get_tech_rank("tech_extraction") >= 1 or lvl >= 2:
				pool.append("rare_earths")
				pool.append("composites")
			var mat_id: String = pool[cyc % pool.size()]
			var yield_qty := 1 + (1 if slot == 2 else 0) + (1 if has_hw_dept and cyc % 2 == 0 else 0)

			if conveyor_installed or (drone_built and drone_auto_logistics):
				materials_storage[mat_id] = get_stored_count(mat_id) + yield_qty
				total_auto_rc += 1
			else:
				var cur_h := get_robot_hopper_total(slot)
				var cap_h := int(r.get("hopper_cap", 18))
				if cur_h < cap_h:
					var h: Dictionary = r.get("hopper", {})
					var add_q := mini(yield_qty, cap_h - cur_h)
					h[mat_id] = int(h.get(mat_id, 0)) + add_q
					r["hopper"] = h

			r["total_produced"] = int(r.get("total_produced", 0)) + yield_qty
			total_auto_units += yield_qty

			if not has_hw_dept:
				var wear := 2.2 * (0.6 if auto_rank >= 3 else 1.0)
				r["condition"] = maxf(0.0, float(r.get("condition", 100.0)) - wear)

	if total_auto_rc > 0:
		research_credits += total_auto_rc
		total_rc_earned += total_auto_rc
	if total_auto_units > 0 and is_instance_valid(EventBus):
		EventBus.materials_changed.emit()
		EventBus.tech_ops_updated.emit()
	return {"units": total_auto_units, "rc": total_auto_rc}

# ==============================================================================
# COSTRUZIONE FISICA DRONE 3D (7 FASI) & OPERAZIONI DI VOLO
# ==============================================================================

func get_current_drone_step_info() -> Dictionary:
	if drone_built or drone_assembly_step >= DRONE_STEPS.size():
		return {
			"step": 7,
			"id": "completed",
			"title": "TO-Drone MK1 Operativo (7/7)",
			"desc": "Il drone quadricottero industriale è assemblato e collaudato sulla Piazzola H!",
			"materials": {},
			"completed": true
		}
	return DRONE_STEPS[drone_assembly_step].duplicate(true)

func can_advance_drone_step() -> Dictionary:
	if drone_built or drone_assembly_step >= DRONE_STEPS.size():
		return {"allowed": false, "reason": "Il TO-Drone MK1 è già stato completato e collaudato!"}
	if get_tech_rank("tech_drone_avionics") < 1:
		return {
			"allowed": false,
			"reason": "Sblocca prima 'Hardware & Avionica Droni Lv.1' (15 🔬 RC) nell'app Conoscenza R&D su TO-OS!"
		}
	var step_def: Dictionary = DRONE_STEPS[drone_assembly_step]
	var req_mats: Dictionary = step_def.get("materials", {})
	var missing: Array[String] = []
	for m in req_mats:
		var need := int(req_mats[m])
		var have := get_stored_count(str(m))
		if have < need:
			missing.append("%s (%d/%d)" % [get_material_short(str(m)), have, need])
	if not missing.is_empty():
		return {
			"allowed": false,
			"reason": "Componenti mancanti in magazzino per %s: %s." % [str(step_def["title"]), ", ".join(missing)]
		}
	return {"allowed": true, "reason": ""}

func advance_drone_assembly_step() -> bool:
	var chk := can_advance_drone_step()
	if not bool(chk.get("allowed", false)):
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit("Assemblaggio Drone Bloccato", str(chk.get("reason", "")), "warning")
		return false

	var step_def: Dictionary = DRONE_STEPS[drone_assembly_step]
	var req_mats: Dictionary = step_def.get("materials", {})
	if not req_mats.is_empty():
		consume_stored_materials(req_mats)

	drone_assembly_step += 1
	var rc_rew := int(step_def.get("rc_reward", 5))
	add_research_credits(rc_rew, str(step_def["title"]))
	GameManager.reputation_points += 5

	if drone_assembly_step >= DRONE_STEPS.size():
		drone_built = true
		if get_tech_rank("tech_drone_avionics") >= 3:
			drone_auto_logistics = true
		GameManager.reputation_points += 30
		if is_instance_valid(UpgradeManager):
			UpgradeManager.add_stars(3, "TO-Drone MK1 Assemblato & Collaudato!")
		SoundManager.play_ui_success()
		EventBus.notification_posted.emit(
			"🚁 TO-DRONE MK1 COMPLETATO & COLLAUDATO (7/7)!",
			"Il tuo drone industriale 3D è pronto sulla Piazzola H del Lab Droni! Puoi lanciare Missioni di Rilievo LiDAR, Ispezioni e Logistica Automatica!",
			"success"
		)
	else:
		var next_def: Dictionary = DRONE_STEPS[drone_assembly_step]
		SoundManager.play_ui_success()
		EventBus.notification_posted.emit(
			"Componente Installato (%d/7)!" % drone_assembly_step,
			"Completata %s (+%d 🔬 RC). Prossimo passo: %s." % [str(step_def["title"]), rc_rew, str(next_def["title"])],
			"success"
		)

	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return true

func install_next_drone_step() -> bool:
	return advance_drone_assembly_step()

func start_drone_mission(mission_id: String) -> bool:
	if not drone_built:
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit("Drone Non Assemblato", "Completa prima le 7 fasi di costruzione sul Banco del Lab Droni!", "warning")
		return false
	if not active_drone_mission.is_empty():
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit("Drone Già in Volo", "Il TO-Drone MK1 è attualmente impegnato in missione (%d min rimanenti)." % int(active_drone_mission.get("remaining_mins", 0)), "info")
		return false
	if not DRONE_MISSIONS.has(mission_id):
		return false

	var def: Dictionary = DRONE_MISSIONS[mission_id]
	var dur := int(def.get("duration_mins", 90))
	if active_incidents.has("inc_weather_fog") and get_tech_rank("tech_drone_avionics") < 2:
		dur = int(roundf(float(dur) * 1.25))

	active_drone_mission = {
		"id": mission_id,
		"title": str(def["title"]),
		"remaining_mins": dur,
		"total_mins": dur
	}
	SoundManager.play_ui_success()
	EventBus.notification_posted.emit(
		"🚁 Missione Drone Avviata!",
		"%s in corso (durata stimata: %d min di gioco)." % [str(def["title"]), dur],
		"info"
	)
	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return true

func toggle_drone_auto_logistics() -> bool:
	if not drone_built:
		return false
	drone_auto_logistics = not drone_auto_logistics
	EventBus.notification_posted.emit(
		"Logistica Aerea Drone: %s" % ("ATTIVA" if drone_auto_logistics else "DISATTIVATA"),
		"Il TO-Drone MK1 trasferirà automaticamente i materiali estratti dai Mining Robot al magazzino R&D." if drone_auto_logistics else "Modalità logistica automatica disattivata.",
		"info"
	)
	EventBus.tech_ops_updated.emit()
	return drone_auto_logistics

func _tick_drone_mission(minutes: int) -> void:
	if active_drone_mission.is_empty():
		return
	var rem := int(active_drone_mission.get("remaining_mins", 0)) - minutes
	if rem > 0:
		active_drone_mission["remaining_mins"] = rem
		return

	var mid := str(active_drone_mission.get("id", "drone_lidar_survey"))
	active_drone_mission.clear()
	completed_drone_missions_count += 1

	var def: Dictionary = DRONE_MISSIONS.get(mid, DRONE_MISSIONS["drone_lidar_survey"])
	var av_rank := get_tech_rank("tech_drone_avionics")
	var mult := 1.0 + (0.30 * float(maxi(0, av_rank - 1)))
	if "dept_aerospace" in unlocked_departments:
		mult += 0.40

	var pay := snappedf(float(def.get("reward_eur", 680.0)) * mult, 0.01)
	var rc := int(roundf(float(def.get("reward_rc", 12)) * mult))
	var rep := int(def.get("reward_rep", 10))

	EconomyManager.earn(pay, "Missione TO-Drone MK1: " + str(def["title"]))
	add_research_credits(rc, "Telemetria Volo Drone: " + str(def["title"]))
	GameManager.reputation_points += rep
	if completed_drone_missions_count % 2 == 1 and is_instance_valid(UpgradeManager):
		UpgradeManager.add_stars(1, "Operazione Aerea TO-Drone MK1")

	SoundManager.play_cash_register()
	EventBus.notification_posted.emit(
		"🚁 Missione Drone Completata!",
		"%s conclusa con successo: +€ %0.2f · +%d 🔬 RC · +%d Reputazione!" % [str(def["title"]), pay, rc, rep],
		"success"
	)
	EventBus.tech_ops_updated.emit()

# ==============================================================================
# FASE 4: DIPARTIMENTI AZIENDALI & RUOLO CEO (INCUBATORE STARTUP TORINO)
# ==============================================================================

func is_department_unlocked(dept_id: String) -> bool:
	return dept_id in unlocked_departments

func can_unlock_department(dept_id: String) -> Dictionary:
	if not DEPARTMENTS.has(dept_id):
		return {"allowed": false, "reason": "Dipartimento non valido."}
	if is_department_unlocked(dept_id):
		return {"allowed": false, "reason": "Questo dipartimento è già operativo!"}
	if not drone_built and GameManager.company_tier < 3:
		return {"allowed": false, "reason": "Completa prima il TO-Drone MK1 o espandi l'azienda a Software House Strutturata (Tier 3)."}
	var def: Dictionary = DEPARTMENTS[dept_id]
	var cost_rc := int(def.get("cost_rc", 30))
	var cost_eur := float(def.get("cost_eur", 2400.0))
	if research_credits < cost_rc:
		return {"allowed": false, "reason": "Servono %d 🔬 Crediti di Ricerca (attuali: %d RC)." % [cost_rc, research_credits]}
	if not EconomyManager.can_afford(cost_eur):
		return {"allowed": false, "reason": "Servono € %0.2f di capitale aziendale." % cost_eur}
	return {"allowed": true, "reason": ""}

func unlock_department(dept_id: String) -> bool:
	var chk := can_unlock_department(dept_id)
	if not bool(chk.get("allowed", false)):
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit("Fondazione Dipartimento Bloccata", str(chk.get("reason", "")), "warning")
		return false

	var def: Dictionary = DEPARTMENTS[dept_id]
	var cost_eur := float(def.get("cost_eur", 2400.0))
	var cost_rc := int(def.get("cost_rc", 30))
	if not EconomyManager.spend(cost_eur, "Fondazione " + str(def["title"])):
		return false
	research_credits -= cost_rc
	unlocked_departments.append(dept_id)

	GameManager.reputation_points += 35
	if GameManager.company_tier < 4 and unlocked_departments.size() >= 2:
		GameManager.company_tier = 4
	if is_instance_valid(UpgradeManager):
		UpgradeManager.add_stars(2, "Nuovo Dipartimento: " + str(def["title"]))

	SoundManager.play_ui_success()
	EventBus.research_credits_changed.emit(research_credits, -cost_rc, "Fondazione " + str(def["title"]))
	EventBus.notification_posted.emit(
		"🏛 Dipartimento Aziendale Fondato!",
		"%s è operativo presso l'Incubatore Startup Torino (+€ %0.0f/giorno, +%d 🔬 RC/giorno)!" % [str(def["title"]), float(def["daily_eur"]), int(def["daily_rc"])],
		"success"
	)
	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return true

func upgrade_department(dept_id: String) -> bool:
	return unlock_department(dept_id)

func get_total_department_levels() -> int:
	return unlocked_departments.size()

func calculate_departments_daily_revenue() -> float:
	var tot := 0.0
	for d in unlocked_departments:
		if DEPARTMENTS.has(d):
			tot += float(DEPARTMENTS[d].get("daily_eur", 0.0))
	return tot

func calculate_daily_department_revenue() -> float:
	return calculate_departments_daily_revenue()

func calculate_departments_daily_rc() -> int:
	var tot := 0
	for d in unlocked_departments:
		if DEPARTMENTS.has(d):
			tot += int(DEPARTMENTS[d].get("daily_rc", 0))
	return tot

# ==============================================================================
# IMPREVISTI DINAMICI (PRODUTTIVI, IT, AZIENDALI, METEO)
# ==============================================================================

func trigger_incident(inc_id: String) -> bool:
	var norm_id := inc_id if INCIDENT_DEFS.has(inc_id) else ("inc_" + inc_id)
	if not INCIDENT_DEFS.has(norm_id) or active_incidents.has(norm_id):
		return false
	inc_id = norm_id
	var def: Dictionary = INCIDENT_DEFS[inc_id].duplicate(true)

	# Auto-mitigazione tramite Ricerca / Dipendenti / Dipartimenti
	if inc_id == "inc_cyber_breach":
		var cyber_rk := get_tech_rank("tech_cyber_defense")
		var block_chance := 0.0
		if cyber_rk == 1:
			block_chance = 0.45
		elif cyber_rk == 2:
			block_chance = 0.80
		elif cyber_rk >= 3:
			block_chance = 1.0
		if randf() < block_chance:
			add_research_credits(3, "Attacco Cyber Respinto Automaticamente")
			EventBus.notification_posted.emit(
				"🛡 Scudo AI Cyber Attivo!",
				"Tentativo di intrusione bloccato automaticamente da Sicurezza & AI (+3 🔬 RC)!",
				"success"
			)
			return false
	elif inc_id == "inc_robot_jam" and ("dept_hardware" in unlocked_departments):
		EventBus.notification_posted.emit(
			"🤖 Auto-Riparazione Dipartimento Hardware",
			"Il team dell'Ing. Ferrero ha risolto automaticamente un inceppamento al Mining Robot!",
			"info"
		)
		return false

	active_incidents[inc_id] = def
	if inc_id == "inc_robot_jam" and is_robot_built(1):
		robots[1]["jammed"] = true
	EventBus.incident_changed.emit()
	EventBus.tech_ops_updated.emit()
	EventBus.notification_posted.emit("⚠ IMPREVISTO OPERATIVO: " + str(def["title"]), str(def["desc"]), "warning")
	return true

func resolve_incident(inc_id: String, physical_free: bool = false) -> bool:
	var norm_id := inc_id if active_incidents.has(inc_id) else ("inc_" + inc_id)
	if not active_incidents.has(norm_id):
		return false
	inc_id = norm_id
	var def: Dictionary = active_incidents[inc_id]
	var cost := 0.0 if physical_free else float(def.get("fix_cost_eur", 0.0))
	if cost > 0.0 and not EconomyManager.can_afford(cost):
		SoundManager.play_ui_error()
		EventBus.notification_posted.emit("Fondi Insufficienti", "Servono € %0.2f per risolvere l'imprevisto da remoto (oppure intervieni fisicamente sul posto gratis!)." % cost, "warning")
		return false
	if cost > 0.0:
		EconomyManager.spend(cost, "Risoluzione Imprevisto: " + str(def["title"]))

	active_incidents.erase(inc_id)
	if inc_id == "inc_robot_jam":
		for slot in [1, 2]:
			if robots.has(slot):
				robots[slot]["jammed"] = false
				robots[slot]["condition"] = maxf(65.0, float(robots[slot].get("condition", 100.0)))
	elif inc_id == "inc_client_urgent":
		EconomyManager.earn(220.0, "Bonus Risoluzione Escalation Cliente Enterprise")
		GameManager.reputation_points += 6
	add_research_credits(3, "Analisi Imprevisto: " + str(def["title"]))

	SoundManager.play_ui_success()
	EventBus.incident_changed.emit()
	EventBus.tech_ops_updated.emit()
	EventBus.notification_posted.emit(
		"Imprevisto Risolto! (+3 🔬 RC)",
		"%s ripristinato con successo." % str(def["title"]),
		"success"
	)
	SaveManager.request_auto_save()
	return true

func get_active_incidents_list() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for k in active_incidents:
		out.append(active_incidents[k])
	return out

# ==============================================================================
# TRASPORTI E MOBILITÀ URBANA (PIEDI, BICI TECH, BUS GTT, AUTO EV)
# ==============================================================================

func has_vehicle(vehicle_id: String) -> bool:
	return vehicle_id in owned_vehicles

func buy_or_toggle_vehicle(vehicle_id: String) -> bool:
	if not VEHICLES.has(vehicle_id):
		return false
	var def: Dictionary = VEHICLES[vehicle_id]
	if not has_vehicle(vehicle_id):
		var cost := float(def.get("cost", 0.0))
		if not EconomyManager.can_afford(cost):
			SoundManager.play_ui_error()
			EventBus.notification_posted.emit(
				"Fondi Insufficienti",
				"Servono € %0.2f per acquistare «%s»." % [cost, str(def["name"])],
				"warning"
			)
			return false
		EconomyManager.spend(cost, "Mobilità Aziendale: " + str(def["name"]))
		owned_vehicles.append(vehicle_id)
		if vehicle_id == "company_ev":
			GameManager.reputation_points += 15
		SoundManager.play_cash_register()
		EventBus.notification_posted.emit(
			"Nuovo Mezzo Sbloccato!",
			"Hai acquistato %s (%s)!" % [str(def["name"]), str(def["desc"])],
			"success"
		)

	if vehicle_id == "bus_pass":
		EventBus.tech_ops_updated.emit()
		SaveManager.request_auto_save()
		return true

	if active_vehicle == vehicle_id and vehicle_id != "foot":
		active_vehicle = "foot"
		EventBus.notification_posted.emit("Mobilità Urbana", "Sei sceso dal mezzo: ti muovi ora a piedi.", "info")
	else:
		active_vehicle = vehicle_id
		if active_vehicle == "bike":
			pickaxe_equipped = false
		EventBus.notification_posted.emit(
			"Mezzo Attivo: " + str(def["name"]),
			str(def["desc"]),
			"success"
		)
	SoundManager.play_ui_click()
	EventBus.vehicle_changed.emit(active_vehicle)
	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return true

func get_vehicle_speed_mult() -> float:
	var def: Dictionary = VEHICLES.get(active_vehicle, {})
	return float(def.get("speed_mult", 1.0))

func get_vehicle_sprint_drain_mult() -> float:
	if active_vehicle == "bike":
		return 0.65
	if active_vehicle == "company_ev":
		return 0.35
	return 1.0

func unlock_and_toggle_vehicle(vehicle_id: String) -> bool:
	return buy_or_toggle_vehicle(vehicle_id)

func fast_travel_to_bus_stop(stop_id: String) -> bool:
	var norm_id := stop_id
	if not BUS_STOPS.has(norm_id) and norm_id.begins_with("stop_"):
		norm_id = "bus_" + norm_id.substr(5)
	if not BUS_STOPS.has(norm_id):
		return false
	var stop: Dictionary = BUS_STOPS[norm_id]
	if not has_vehicle("bus_pass"):
		var ticket_cost := 2.00
		if not EconomyManager.can_afford(ticket_cost):
			SoundManager.play_ui_error()
			EventBus.notification_posted.emit("Biglietto GTT (€ 2,00)", "Fondi insufficienti per la corsa urbana GTT (€ 2,00).", "warning")
			return false
		EconomyManager.spend(ticket_cost, "Biglietto Corsa Singola GTT -> " + str(stop["name"]))
	if is_instance_valid(GameManager.player_node):
		GameManager.player_node.global_position = stop["pos"]
	SoundManager.play_ui_success()
	EventBus.notification_posted.emit(
		"🚌 Linea Elettrica GTT Torino",
		"Arrivato a: %s." % str(stop["name"]),
		"info"
	)
	return true

func travel_by_bus(stop_id: String) -> bool:
	return fast_travel_to_bus_stop(stop_id)

# ==============================================================================
# SIMULAZIONE NEL TEMPO & DURANTE IL SONNO
# ==============================================================================

func _on_time_tick(_h: int, _m: int, _d: int) -> void:
	_tick_robots(1)
	_tick_drone_mission(1)
	tick_poste_route_minutes(1)

func _on_day_passed(new_day: int) -> void:
	var dept_eur := calculate_departments_daily_revenue()
	var dept_rc := calculate_departments_daily_rc()
	var poste_eur := get_poste_daily_revenue()
	var poste_rc := get_poste_daily_rc()
	var camp_eur := get_campus_daily_revenue()
	var camp_sp := get_campus_daily_sp()
	var tot_eur := dept_eur + poste_eur + camp_eur
	var tot_rc := dept_rc + poste_rc
	if dept_eur > 0.0:
		EconomyManager.earn(dept_eur, "Rendita Operativa Dipartimenti Aziendali (Giorno %d)" % new_day)
	if poste_eur > 0.0:
		EconomyManager.earn(poste_eur, "Flotta EV & Hub Poste Torino Nord (Giorno %d)" % new_day)
	if camp_eur > 0.0:
		EconomyManager.earn(camp_eur, "Networking & Spin-Off Campus Einaudi (Giorno %d)" % new_day)
	if tot_rc > 0:
		add_research_credits(tot_rc, "Ricerca Quotidiana Dipartimenti & Poste (Giorno %d)" % new_day)
	if camp_sp > 0:
		add_science_points(camp_sp, "Ricerca Quotidiana Borsisti Campus Einaudi (Giorno %d)" % new_day)
	if tot_eur > 0.0 or tot_rc > 0 or camp_sp > 0:
		EventBus.notification_posted.emit(
			"Report Giornaliero Azienda, Poste & Campus",
			"Rendita odierna: +€ %0.2f · +%d 🔬 RC · +%d 🧪 SP!" % [tot_eur, tot_rc, camp_sp],
			"success"
		)

	_sync_campus_exam_day(new_day)

	# Valuta un imprevisto dinamico post-OGR (se non ce ne sono già troppi attivi)
	if is_post_ogr_unlocked() and active_incidents.size() < 2 and new_day > 2:
		if randf() < 0.35:
			var pool: Array[String] = ["inc_client_urgent", "inc_cyber_breach", "inc_weather_fog"]
			if is_robot_built(1):
				pool.append("inc_robot_jam")
				pool.append("inc_power_dip")
			var pick: String = pool[randi() % pool.size()]
			trigger_incident(pick)

## Avanza la produzione dei robot, del nastro trasportatore e delle missioni durante le ore di sonno!
func simulate_sleep_hours(hours: float) -> Dictionary:
	var mins := maxi(0, int(roundf(hours * 60.0)))
	if mins <= 0:
		return {"robot_units": 0, "extracted": 0, "robot_rc": 0}
	var rob_res := _tick_robots(mins)
	_tick_drone_mission(mins)
	tick_poste_route_minutes(mins)
	var conv_res := tick_conveyor_realtime(float(mins) * 0.45)
	if is_instance_valid(CalendarSystem):
		_sync_campus_exam_day(CalendarSystem.current_day)
	var units := int(rob_res.get("units", 0))
	return {
		"robot_units": units,
		"extracted": units,
		"robot_rc": int(rob_res.get("rc", 0)) + int(conv_res.get("rc_gained", 0))
	}

# ==============================================================================
# SERIALIZZAZIONE SALVATAGGIO
# ==============================================================================

func _process(delta: float) -> void:
	if not is_instance_valid(GameManager) or GameManager.current_state != GameManager.GameState.FIRST_PERSON:
		return
	tick_conveyor_realtime(delta)
	_tick_poste_express(delta)
	_tick_campus_exam_invigilation(delta)
	if bike_sprint_active:
		bike_sprint_elapsed_sec += delta

func get_conveyor_interval_seconds() -> float:
	var active_robots := 0
	for slot in [1, 2]:
		if is_robot_built(slot):
			var st := get_robot_state(slot)
			if not bool(st.get("jammed", false)) and float(st.get("condition", 100.0)) > 15.0:
				active_robots += 1
	var interval := 22.0 - 2.0 * float(active_robots)
	if get_tech_rank("tech_automation") >= 3:
		interval -= 2.5
	if is_department_unlocked("dept_hardware"):
		interval -= 1.5
	if active_incidents.has("inc_power_dip"):
		interval *= 1.5
	return maxf(10.5, interval)

func _pull_one_material_from_robots() -> String:
	for slot in [1, 2]:
		if not is_robot_built(slot):
			continue
		var r: Dictionary = robots.get(slot, {})
		for bucket_key in ["hopper", "stored", "storage"]:
			if r.has(bucket_key) and r[bucket_key] is Dictionary:
				var bucket: Dictionary = r[bucket_key]
				for k in MATERIAL_ORDER:
					var qty := int(bucket.get(k, 0))
					if qty > 0:
						bucket[k] = qty - 1
						return k
	return ""

func tick_conveyor_realtime(delta: float) -> Dictionary:
	if not conveyor_installed or delta <= 0.0:
		return {"collected": 0, "rc_gained": 0}
	_conveyor_tick_accum += delta
	var interval := get_conveyor_interval_seconds()
	var collected := 0
	var rc_gained := 0
	var last_mat := ""
	var pool: Array[String] = ["copper", "silicon", "aluminum", "circuits"]
	if get_tech_rank("tech_extraction") >= 1:
		pool.append("rare_earths")
		pool.append("composites")
	while _conveyor_tick_accum >= interval:
		_conveyor_tick_accum -= interval
		var mat_id := _pull_one_material_from_robots()
		if mat_id == "":
			mat_id = pool[_conveyor_rr_idx % pool.size()]
			_conveyor_rr_idx += 1
		materials_storage[mat_id] = get_stored_count(mat_id) + 1
		conveyor_total_collected += 1
		collected += 1
		last_mat = mat_id
		if conveyor_total_collected % 3 == 0:
			rc_gained += 1
	if collected > 0:
		if rc_gained > 0:
			add_research_credits(rc_gained, "Nastro Trasportatore Automatico")
		if is_instance_valid(EventBus):
			EventBus.materials_changed.emit()
			EventBus.tech_ops_updated.emit()
			if conveyor_total_collected == 1 or conveyor_total_collected % 10 == 0:
				EventBus.notification_posted.emit(
					"Nastro Miniera (+%d %s)" % [collected, get_material_short(last_mat)],
					"Silo & Rullo Automatico hanno stoccato %d materiali totali." % conveyor_total_collected,
					"info"
				)
	return {"collected": collected, "rc_gained": rc_gained, "material": last_mat}

# ==============================================================================
# UFFICIO POSTALE TORINO NORD — FURGONE EV, PROGETTI, SPEDIZIONI & ESPRESSO
# ==============================================================================

func can_unlock_poste_career() -> bool:
	return drone_built

func get_current_poste_van_step_info() -> Dictionary:
	if poste_van_step >= POSTE_VAN_STEPS.size():
		return {}
	return POSTE_VAN_STEPS[poste_van_step]

func advance_poste_van_step() -> bool:
	if not can_unlock_poste_career():
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"Appalto Poste Bloccato",
				"Completa prima il TO-Drone MK1 al Lab Droni di Borgo Po per sbloccare l'appalto con Poste Torino Nord!",
				"warning"
			)
		return false
	if poste_van_built or poste_van_step >= POSTE_VAN_STEPS.size():
		return false
	var step_def: Dictionary = POSTE_VAN_STEPS[poste_van_step]
	var req_mats: Dictionary = step_def.get("materials", {})
	var cost_eur := float(step_def.get("cost_eur", 0.0))
	for mk in req_mats:
		if get_stored_count(str(mk)) < int(req_mats[mk]):
			if is_instance_valid(SoundManager):
				SoundManager.play_ui_error()
			if is_instance_valid(EventBus):
				EventBus.notification_posted.emit(
					"Materiali Insufficienti",
					"Servono x%d %s in magazzino per '%s'." % [int(req_mats[mk]), get_material_short(str(mk)), str(step_def["title"])],
					"warning"
				)
			return false
	if cost_eur > 0.0 and not EconomyManager.can_afford(cost_eur):
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Fondi Insufficienti", "Servono € %0.2f per completare questa fase del Furgone EV." % cost_eur, "warning")
		return false
	for mk in req_mats:
		materials_storage[str(mk)] = maxi(0, get_stored_count(str(mk)) - int(req_mats[mk]))
	if cost_eur > 0.0:
		EconomyManager.spend(cost_eur, "Poste Nord Furgone EV: " + str(step_def["title"]))
	poste_van_step += 1
	var rc_gain := int(step_def.get("rc_reward", 5))
	add_research_credits(rc_gain, "Costruzione Furgone Postale: " + str(step_def["title"]))
	if poste_van_step >= POSTE_VAN_STEPS.size():
		poste_van_built = true
		GameManager.reputation_points += 20
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_success()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"TO-Posta Furgone EV Completato!",
				"Il nuovo furgone elettrico postale è operativo (+€ 120/g · +20 Rep · Rotte flotta sbloccate)!",
				"success"
			)
	else:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_click()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"Furgone Postale %d/6 Assemblato!" % poste_van_step,
				"%s completata (+%d 🔬 RC)." % [str(step_def["title"]), rc_gain],
				"success"
			)
	if is_instance_valid(EventBus):
		EventBus.materials_changed.emit()
		EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return true

func is_poste_project_done(proj_id: String) -> bool:
	return proj_id in poste_projects

func complete_poste_project(proj_id: String) -> bool:
	if not can_unlock_poste_career() or not POSTE_PROJECTS.has(proj_id) or is_poste_project_done(proj_id):
		return false
	var def: Dictionary = POSTE_PROJECTS[proj_id]
	var cost_eur := float(def.get("cost_eur", 500.0))
	var cost_rc := int(def.get("cost_rc", 10))
	if not EconomyManager.can_afford(cost_eur) or research_credits < cost_rc:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Requisiti Insufficienti", "Servono € %0.0f e %d 🔬 RC per '%s'." % [cost_eur, cost_rc, str(def["title"])], "warning")
		return false
	EconomyManager.spend(cost_eur, "Progetto Poste Nord: " + str(def["title"]))
	research_credits -= cost_rc
	poste_projects.append(proj_id)
	GameManager.reputation_points += 8
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.research_credits_changed.emit(research_credits, -cost_rc, "Progetto Poste Nord")
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit("Progetto Poste Completato!", "%s attivo: %s" % [str(def["title"]), str(def["desc"])], "success")
	SaveManager.request_auto_save()
	return true

func get_poste_route_payout_mult() -> float:
	var m := 1.0
	if is_poste_project_done("proj_rfid_sorting"):
		m += 0.25
	if is_poste_project_done("proj_route_ai"):
		m += 0.35
	return m

func get_poste_route_duration_mult() -> float:
	return 0.70 if is_poste_project_done("proj_smart_charging") else 1.0

func get_poste_daily_revenue() -> float:
	var tot := 120.0 if poste_van_built else 0.0
	if is_poste_project_done("proj_drone_handoff"):
		tot += 160.0
	return tot

func get_poste_daily_rc() -> int:
	return 8 if is_poste_project_done("proj_drone_handoff") else 0

func start_poste_route(route_id: String) -> bool:
	if not poste_van_built or not POSTE_ROUTES.has(route_id) or not active_poste_route.is_empty():
		return false
	var def: Dictionary = POSTE_ROUTES[route_id]
	var dur := maxi(25, int(roundf(float(def.get("duration_mins", 60)) * get_poste_route_duration_mult())))
	active_poste_route = {
		"id": route_id,
		"title": str(def["title"]),
		"remaining_mins": dur,
		"total_mins": dur
	}
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_click()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit("Spedizione Furgone EV Avviata", "%s (%d min)" % [str(def["title"]), dur], "info")
	SaveManager.request_auto_save()
	return true

func tick_poste_route_minutes(mins: int) -> bool:
	if active_poste_route.is_empty() or mins <= 0:
		return false
	var rem := int(active_poste_route.get("remaining_mins", 0)) - mins
	active_poste_route["remaining_mins"] = maxi(0, rem)
	if rem <= 0:
		_complete_active_poste_route()
		return true
	return false

func _complete_active_poste_route() -> void:
	if active_poste_route.is_empty():
		return
	var rid := str(active_poste_route.get("id", ""))
	var def: Dictionary = POSTE_ROUTES.get(rid, {})
	var mult := get_poste_route_payout_mult()
	var eur := float(def.get("reward_eur", 540.0)) * mult
	var rc := int(def.get("reward_rc", 8))
	var rep := int(def.get("reward_rep", 8))
	active_poste_route.clear()
	completed_poste_routes += 1
	EconomyManager.earn(eur, "Trasporti Poste Nord: " + str(def.get("title", rid)))
	add_research_credits(rc, "Logistica Poste Nord")
	GameManager.reputation_points += rep
	if is_instance_valid(SoundManager):
		SoundManager.play_cash_register()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"Rotta Postale Completata!",
			"%s: +€ %0.0f · +%d 🔬 RC · +%d Rep!" % [str(def.get("title", "Poste Nord")), eur, rc, rep],
			"success"
		)
	SaveManager.request_auto_save()

func start_poste_express() -> Dictionary:
	if not can_unlock_poste_career() or not active_poste_express.is_empty():
		return {}
	var tgt: Dictionary = POSTE_EXPRESS_TARGETS[poste_express_completed_count % POSTE_EXPRESS_TARGETS.size()]
	var ppos: Vector3 = tgt["pos"]
	active_poste_express = {
		"id": str(tgt["id"]),
		"title": str(tgt["title"]),
		"pos": ppos,
		"time_left": 120.0
	}
	if is_instance_valid(GameManager):
		GameManager.set_waypoint("poste_express", "Espresso Poste: " + str(tgt["title"]), ppos)
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_click()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"Corsa Espresso Poste Avviata!",
			"Corri verso %s entro 120s per incassare il premio prioritario!" % str(tgt["title"]),
			"info"
		)
	return active_poste_express

func _tick_poste_express(delta: float) -> void:
	if active_poste_express.is_empty() or delta <= 0.0:
		return
	var left := float(active_poste_express.get("time_left", 0.0)) - delta
	active_poste_express["time_left"] = left
	if is_instance_valid(GameManager.player_node):
		var target_pos: Vector3 = active_poste_express.get("pos", Vector3.ZERO)
		var flat_d := Vector2(GameManager.player_node.global_position.x - target_pos.x, GameManager.player_node.global_position.z - target_pos.z).length()
		if flat_d <= 3.8:
			complete_poste_express()
			return
	if left <= 0.0:
		var failed_title := str(active_poste_express.get("title", ""))
		active_poste_express.clear()
		if is_instance_valid(GameManager):
			GameManager.clear_waypoint()
		if is_instance_valid(EventBus):
			EventBus.tech_ops_updated.emit()
			EventBus.notification_posted.emit("Tempo Espresso Scaduto", "Consegna prioritaria per %s annullata." % failed_title, "warning")

func complete_poste_express() -> Dictionary:
	if active_poste_express.is_empty():
		return {"ok": false}
	var tgt_title := str(active_poste_express.get("title", "Cliente"))
	active_poste_express.clear()
	poste_express_completed_count += 1
	var eur := 185.0 + float(mini(5, poste_express_completed_count - 1)) * 15.0
	EconomyManager.earn(eur, "Consegna Espresso Poste: " + tgt_title)
	add_research_credits(6, "Espresso Poste Nord")
	GameManager.reputation_points += 8
	if is_instance_valid(GameManager):
		GameManager.clear_waypoint()
	if is_instance_valid(SoundManager):
		SoundManager.play_cash_register()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"Pacco Espresso Consegnato!",
			"Destinatario %s: +€ %0.0f · +6 🔬 RC · +8 Rep!" % [tgt_title, eur],
			"success"
		)
	SaveManager.request_auto_save()
	return {"ok": true, "eur": eur, "rc": 6}

# ==============================================================================
# TORINOGRAM PHOTO LANDMARK HUNT, AUTO-MISSION PHOTO & BIKE SPRINT
# ==============================================================================

func _find_framed_landmark(cam: Camera3D, player_pos: Vector3) -> String:
	if cam == null:
		return ""
	var fwd := (-cam.global_transform.basis.z).normalized()
	var origin := cam.global_position
	var best_id := ""
	var best_dot := -1.0
	var touret_spots: Array[Vector3] = [
		Vector3(-6.8, 0.9, 16.8),
		Vector3(-42.8, 0.9, 24.5),
		Vector3(-51.8, 0.9, -9.2),
		Vector3(74.2, 0.9, 25.0),
		Vector3(86.8, 0.9, 4.8),
		Vector3(11.8, 0.9, 62.6)
	]
	for lid in PHOTO_LANDMARK_ORDER:
		var def: Dictionary = PHOTO_LANDMARKS[lid]
		var target_pos: Vector3 = def["pos"]
		if lid == "touret_torino":
			var near_t: Vector3 = target_pos
			var near_d: float = 1e9
			for tp in touret_spots:
				var d: float = player_pos.distance_to(tp)
				if d < near_d:
					near_d = d
					near_t = tp
			target_pos = near_t
		var dist: float = origin.distance_to(target_pos)
		if dist > float(def["max_dist"]) or dist < 0.8:
			continue
		var dir: Vector3 = (target_pos - origin).normalized()
		var dot: float = fwd.dot(dir)
		if dot >= float(def["min_dot"]) and dot > best_dot:
			best_dot = dot
			best_id = lid
	return best_id

func preview_framed_landmark(cam: Camera3D, player_pos: Vector3) -> Dictionary:
	var lid := _find_framed_landmark(cam, player_pos)
	if lid == "":
		return {}
	var ldef: Dictionary = PHOTO_LANDMARKS[lid]
	return {
		"id": lid,
		"title": str(ldef.get("title", lid)),
		"mission": str(ldef.get("mission", "")),
		"album_done": photo_album.has(lid),
		"mission_done": lid in photo_missions_done
	}

func try_capture_torinogram_photo(cam: Camera3D, player_pos: Vector3) -> Dictionary:
	if is_instance_valid(SoundManager) and SoundManager.has_method("play_camera_shutter"):
		SoundManager.play_camera_shutter()
	if cam == null:
		return {"ok": false, "reason": "no_camera"}
	var best_id := _find_framed_landmark(cam, player_pos)
	if best_id == "":
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Foto Salvata", "Inquadra Mole, Campus Einaudi, Po, Galleria Zona 2, Poste, Miniera o OGR per acquisizione missioni.", "info")
		return {"ok": false, "reason": "no_landmark_framed"}
	var ldef: Dictionary = PHOTO_LANDMARKS[best_id]
	var is_new := not photo_album.has(best_id)
	var eur_total: float = 0.0
	var rc_total: int = 0
	var sp_total: int = 0
	var mission_acquired := false
	var mission_title := str(ldef.get("mission", ""))

	if is_new:
		photo_album[best_id] = {"day": CalendarSystem.current_day, "hour": CalendarSystem.current_hour}
		var eur := float(ldef["eur"])
		var rc := int(ldef["rc"])
		var rep := int(ldef["rep"])
		eur_total += eur
		rc_total += rc
		EconomyManager.earn(eur, "TorinoGram Foto: " + str(ldef["title"]))
		add_research_credits(rc, "Fotografia Civica TorinoGram")
		GameManager.reputation_points += rep

	# Acquisizione automatica foto per le missioni / perizie / Terza Missione Campus!
	if mission_title != "" and not (best_id in photo_missions_done):
		photo_missions_done.append(best_id)
		mission_acquired = true
		var sp_gain := int(ldef.get("sp", 6))
		var eur_m := 90.0 + float(sp_gain) * 8.0
		eur_total += eur_m
		sp_total += sp_gain
		EconomyManager.earn(eur_m, "Rilievo Fotografico Missione: " + mission_title)
		if sp_gain > 0:
			add_science_points(sp_gain, "Documentazione Scientifica: " + str(ldef["title"]))
		GameManager.reputation_points += 5

	if is_new or mission_acquired:
		if is_instance_valid(EventBus):
			EventBus.tech_ops_updated.emit()
			var m_suffix := (" · ✔ Missione: %s (+%d 🧪 SP)" % [mission_title, sp_total]) if mission_acquired else ""
			EventBus.notification_posted.emit(
				"Foto Acquisita! (%d/%d)" % [photo_album.size(), PHOTO_LANDMARK_ORDER.size()],
				"%s: +€ %0.0f · +%d 🔬 RC%s" % [str(ldef["title"]), eur_total, rc_total, m_suffix],
				"success"
			)
		SaveManager.request_auto_save()
		return {
			"ok": true,
			"new": is_new,
			"mission_acquired": mission_acquired,
			"mission_title": mission_title,
			"id": best_id,
			"title": str(ldef["title"]),
			"eur": eur_total,
			"rc": rc_total,
			"sp": sp_total
		}
	if is_instance_valid(EventBus):
		EventBus.notification_posted.emit("Foto Salvata in Galleria", "%s già acquisito in galleria e missioni (%d/%d)." % [str(ldef["title"]), photo_album.size(), PHOTO_LANDMARK_ORDER.size()], "info")
	return {"ok": true, "new": false, "mission_acquired": false, "id": best_id, "title": str(ldef["title"])}

# ==============================================================================
# CAMPUS UNIVERSITARIO EINAUDI — PUNTI SCIENZA, LEZIONI, ESAMI & NETWORKING
# ==============================================================================

func add_science_points(amount: int, reason: String = "") -> void:
	if amount <= 0:
		return
	science_points += amount
	total_science_earned += amount
	if is_instance_valid(EventBus):
		EventBus.science_points_changed.emit(science_points, amount, reason)
		EventBus.campus_updated.emit()
		EventBus.tech_ops_updated.emit()

func get_available_inventions() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for iid in CAMPUS_INVENTIONS_ORDER:
		var def: Dictionary = CAMPUS_INVENTIONS[iid]
		var unlocked := false
		match iid:
			"inv_webforge":
				unlocked = true
			"inv_server":
				unlocked = (is_instance_valid(ServerRackManager) and ServerRackManager.is_rack_unlocked) or GameManager.company_tier >= 2
			"inv_robot":
				unlocked = is_robot_built(1)
			"inv_drone":
				unlocked = drone_built
			"inv_poste_van":
				unlocked = poste_van_built
		if unlocked:
			var item := def.duplicate(true)
			item["already_shown"] = (iid in shown_inventions)
			out.append(item)
	return out

func get_active_aula_info() -> Dictionary:
	return CAMPUS_AULE.get(active_campus_aula, CAMPUS_AULE[1])

func _sync_campus_exam_day(cur_day: int) -> void:
	if campus_stage == "waiting_exam" and scheduled_exam_day > 0 and cur_day >= scheduled_exam_day:
		campus_stage = "exam_ready"
		if is_instance_valid(EventBus):
			EventBus.campus_updated.emit()
			EventBus.tech_ops_updated.emit()
			EventBus.notification_posted.emit(
				"🎓 Appello d'Esame Oggi (Giorno %d)!" % cur_day,
				"Corri al Campus Einaudi in Aula %d evidenziata: controlla gli studenti durante l'esame!",
				"contract"
			)

func is_exam_ready_today() -> bool:
	if campus_stage == "exam_ready":
		return true
	if campus_stage == "waiting_exam" and scheduled_exam_day > 0 and is_instance_valid(CalendarSystem):
		if CalendarSystem.current_day >= scheduled_exam_day:
			campus_stage = "exam_ready"
			return true
	return false

func hold_campus_lecture(aula_id: int, invention_id: String = "inv_webforge") -> Dictionary:
	if not CAMPUS_AULE.has(aula_id):
		return {"ok": false, "reason": "invalid_aula"}
	if not CAMPUS_INVENTIONS.has(invention_id):
		invention_id = "inv_webforge"
	var inv: Dictionary = CAMPUS_INVENTIONS[invention_id]
	var first_show := not (invention_id in shown_inventions)
	if first_show:
		shown_inventions.append(invention_id)
	active_campus_showcase = invention_id

	var sp_gain := int(inv.get("sp", 10))
	if first_show:
		sp_gain += maxi(4, sp_gain / 2)
	var rc_gain := int(inv.get("rc", 4))
	var eur_gain := float(inv.get("eur", 120.0))

	campus_lectures_completed += 1
	add_science_points(sp_gain, "Lezione Campus Einaudi: " + str(inv["title"]))
	add_research_credits(rc_gain, "Docenza Campus Einaudi")
	EconomyManager.earn(eur_gain, "Docenza & Dimostrazione Campus: " + str(inv["title"]))
	GameManager.reputation_points += 8

	# Primo ciclo sblocca subito la prima connessione universitaria se a 0
	if uni_connections < 1 or (campus_lectures_completed % 2 == 1 and uni_connections < 5):
		uni_connections = mini(6, uni_connections + 1)

	var cur_d: int = CalendarSystem.current_day if is_instance_valid(CalendarSystem) else 1
	scheduled_exam_day = cur_d + 2
	campus_stage = "waiting_exam"
	active_campus_aula = aula_id

	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.campus_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"🎓 Lezione Completata in Aula %d!" % aula_id,
			"Mostrato «%s»: +%d 🧪 Punti Scienza · +%d 🔬 RC · +€ %0.0f! Appello d'esame previsto al Giorno %d." % [
				str(inv["title"]), sp_gain, rc_gain, eur_gain, scheduled_exam_day
			],
			"success"
		)
	SaveManager.request_auto_save()
	return {
		"ok": true,
		"sp_gained": sp_gain,
		"rc_gained": rc_gain,
		"eur_gained": eur_gain,
		"scheduled_exam_day": scheduled_exam_day,
		"uni_connections": uni_connections
	}

func start_campus_exam(aula_id: int) -> bool:
	if campus_invigilation_active or not CAMPUS_AULE.has(aula_id):
		return false
	if not is_exam_ready_today():
		var rem_days := maxi(1, scheduled_exam_day - (CalendarSystem.current_day if is_instance_valid(CalendarSystem) else 1))
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"Esame Non Ancora Aperto",
				"Gli studenti studiano ancora! Torna tra %d giorn%s (Giorno %d) oppure riposa in Studio." % [rem_days, "o" if rem_days == 1 else "i", scheduled_exam_day],
				"info"
			)
		return false
	campus_invigilation_active = true
	campus_invigilation_aula = aula_id
	campus_invigilation_time_left = 40.0
	campus_invigilation_caught = 0
	campus_invigilation_escaped = 0
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_click()
	if is_instance_valid(EventBus):
		EventBus.campus_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"📝 Esame Iniziato in Aula %d (40s)!" % aula_id,
			"Cammina tra i banchi e premi [E] su chi tira fuori bigliettini o copia!",
			"info"
		)
	return true

func catch_cheating_student() -> void:
	if not campus_invigilation_active:
		return
	campus_invigilation_caught += 1
	add_science_points(3, "Controllo Integrità Esame")
	EconomyManager.earn(35.0, "Bonus Vigilanza Esame Campus")
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.campus_updated.emit()
		EventBus.notification_posted.emit(
			"🚫 Copiatura Bloccata!",
			"Studente sorpreso con bigliettino! (+3 🧪 Punti Scienza · +€ 35 · %d intercettati)" % campus_invigilation_caught,
			"success"
		)

func record_cheater_escaped() -> void:
	if not campus_invigilation_active:
		return
	campus_invigilation_escaped += 1
	if is_instance_valid(EventBus):
		EventBus.campus_updated.emit()

func _tick_campus_exam_invigilation(delta: float) -> void:
	if not campus_invigilation_active or delta <= 0.0:
		return
	campus_invigilation_time_left = maxf(0.0, campus_invigilation_time_left - delta)
	if campus_invigilation_time_left <= 0.0:
		finish_campus_exam()

func finish_campus_exam() -> Dictionary:
	if not campus_invigilation_active:
		return {"ok": false}
	var aula_done := campus_invigilation_aula
	var caught := campus_invigilation_caught
	var escaped := campus_invigilation_escaped
	campus_invigilation_active = false
	campus_invigilation_time_left = 0.0

	campus_exams_completed += 1
	uni_connections = mini(6, uni_connections + 1)

	var integrity_bonus := maxi(0, caught * 3 - escaped * 2)
	var sp_gain := 16 + integrity_bonus
	var rc_gain := 8 + caught * 2
	var eur_gain := 240.0 + float(caught) * 40.0
	add_science_points(sp_gain, "Esame Sorvegliato Campus Aula %d" % aula_done)
	add_research_credits(rc_gain, "Esame Universitario Superato")
	EconomyManager.earn(eur_gain, "Commissione Esame Campus Einaudi Aula %d" % aula_done)
	GameManager.reputation_points += 12 + caught * 2

	campus_stage = "lecture_pending"
	scheduled_exam_day = 0
	active_campus_aula = (aula_done % 5) + 1

	if is_instance_valid(SoundManager):
		SoundManager.play_cash_register()
	if is_instance_valid(EventBus):
		EventBus.campus_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"🎓 Esame Concluso (Aula %d)!" % aula_done,
			"Copiature sventate: %d · +%d 🧪 Scienza · +%d 🔬 RC · +€ %0.0f · Rete Uni Lv.%d!\nProssima lezione evidenziata in Aula %d." % [
				caught, sp_gain, rc_gain, eur_gain, uni_connections, active_campus_aula
			],
			"success"
		)
	SaveManager.request_auto_save()
	return {
		"ok": true,
		"caught": caught,
		"escaped": escaped,
		"sp_gained": sp_gain,
		"rc_gained": rc_gain,
		"eur_gained": eur_gain,
		"next_aula": active_campus_aula
	}

func unlock_campus_networking(net_id: String) -> bool:
	if not CAMPUS_NETWORKING_PROJECTS.has(net_id) or (net_id in campus_networking_unlocked):
		return false
	var def: Dictionary = CAMPUS_NETWORKING_PROJECTS[net_id]
	var req_conn := int(def.get("req_conn", 1))
	var req_sp := int(def.get("req_sp", 15))
	var cost_eur := float(def.get("cost_eur", 350.0))
	if uni_connections < req_conn:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		EventBus.notification_posted.emit("Connessioni Uni Insufficienti", "Servono %d Collegamenti Università per '%s'." % [req_conn, str(def["title"])], "warning")
		return false
	if science_points < req_sp:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		EventBus.notification_posted.emit("Punti Scienza Insufficienti", "Servono %d 🧪 Punti Scienza (attuali: %d)." % [req_sp, science_points], "warning")
		return false
	if not EconomyManager.spend(cost_eur, "Networking Campus: " + str(def["title"])):
		return false
	campus_networking_unlocked.append(net_id)
	GameManager.reputation_points += 15
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.campus_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit("🤝 Networking Campus Attivo!", "%s sbloccato: %s" % [str(def["title"]), str(def["desc"])], "success")
	SaveManager.request_auto_save()
	return true

func get_campus_daily_revenue() -> float:
	var tot := 0.0
	for nid in campus_networking_unlocked:
		if CAMPUS_NETWORKING_PROJECTS.has(nid):
			tot += float(CAMPUS_NETWORKING_PROJECTS[nid].get("daily_eur", 0.0))
	return tot

func get_campus_daily_sp() -> int:
	var tot := 0
	for nid in campus_networking_unlocked:
		if CAMPUS_NETWORKING_PROJECTS.has(nid):
			tot += int(CAMPUS_NETWORKING_PROJECTS[nid].get("daily_sp", 0))
	return tot

func start_bike_sprint() -> bool:
	bike_sprint_active = true
	bike_sprint_gate_idx = 0
	bike_sprint_elapsed_sec = 0.0
	if is_instance_valid(GameManager):
		GameManager.set_waypoint("bike_sprint", "Varco Sprint 1/%d" % BIKE_SPRINT_GATES.size(), BIKE_SPRINT_GATES[0])
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_click()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"Torino Tech Bike Sprint Via!",
			"Attraversa tutti i %d portali olografici entro %.0fs!" % [BIKE_SPRINT_GATES.size(), BIKE_SPRINT_PAR_SEC],
			"info"
		)
	return true

func cancel_bike_sprint() -> void:
	if not bike_sprint_active:
		return
	bike_sprint_active = false
	bike_sprint_gate_idx = 0
	if is_instance_valid(GameManager):
		GameManager.clear_waypoint()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()

func advance_bike_sprint_gate() -> Dictionary:
	if not bike_sprint_active:
		return {"ok": false}
	bike_sprint_gate_idx += 1
	if bike_sprint_gate_idx >= BIKE_SPRINT_GATES.size():
		bike_sprint_active = false
		var t_sec := maxf(0.1, bike_sprint_elapsed_sec)
		var under_par := t_sec <= BIKE_SPRINT_PAR_SEC
		var eur := 220.0 if under_par else 110.0
		var new_best := (bike_sprint_best_sec <= 0.0 or t_sec < bike_sprint_best_sec)
		if new_best:
			bike_sprint_best_sec = t_sec
			eur += 60.0
		EconomyManager.earn(eur, "Torino Tech Bike Sprint")
		add_research_credits(5, "Telemetria Bike Sprint")
		GameManager.reputation_points += 12 if under_par else 5
		if is_instance_valid(GameManager):
			GameManager.clear_waypoint()
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_success()
		if is_instance_valid(EventBus):
			EventBus.tech_ops_updated.emit()
			EventBus.notification_posted.emit(
				"Bike Sprint Completato! (%.1fs)" % t_sec,
				"%s +€ %0.0f · +5 🔬 RC · Record: %.1fs" % [("Nuovo Record!" if new_best else "Ottimo tempo!"), eur, bike_sprint_best_sec],
				"success"
			)
		SaveManager.request_auto_save()
		return {"ok": true, "finished": true, "time_sec": t_sec, "eur": eur}
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_click()
	if is_instance_valid(GameManager):
		GameManager.set_waypoint("bike_sprint", "Varco Sprint %d/%d" % [bike_sprint_gate_idx + 1, BIKE_SPRINT_GATES.size()], BIKE_SPRINT_GATES[bike_sprint_gate_idx])
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
	return {"ok": true, "finished": false, "gate": bike_sprint_gate_idx}

func _reset_v19_state() -> void:
	conveyor_total_collected = 0
	_conveyor_tick_accum = 0.0
	_conveyor_rr_idx = 0
	poste_van_step = 0
	poste_van_built = false
	poste_projects.clear()
	active_poste_route.clear()
	completed_poste_routes = 0
	active_poste_express.clear()
	poste_express_completed_count = 0
	photo_album.clear()
	photo_missions_done.clear()
	bike_sprint_active = false
	bike_sprint_gate_idx = 0
	bike_sprint_elapsed_sec = 0.0
	bike_sprint_best_sec = 0.0
	science_points = 0
	total_science_earned = 0
	campus_stage = "lecture_pending"
	active_campus_aula = 1
	scheduled_exam_day = 0
	campus_lectures_completed = 0
	campus_exams_completed = 0
	campus_invigilation_active = false
	campus_invigilation_time_left = 0.0
	campus_invigilation_caught = 0
	campus_invigilation_escaped = 0
	campus_invigilation_aula = 1
	uni_connections = 0
	shown_inventions.clear()
	active_campus_showcase = ""
	campus_networking_unlocked.clear()

func serialize() -> Dictionary:
	return {
		"post_ogr_quest_started": post_ogr_quest_started,
		"research_credits": research_credits,
		"carried_materials": carried_materials.duplicate(),
		"materials_storage": materials_storage.duplicate(),
		"tech_ranks": tech_ranks.duplicate(),
		"total_manual_extractions": total_manual_extractions,
		"total_materials_delivered": total_materials_delivered,
		"total_rc_earned": total_rc_earned,
		"robots": robots.duplicate(true),
		"conveyor_installed": conveyor_installed,
		"conveyor_total_collected": conveyor_total_collected,
		"drone_assembly_step": drone_assembly_step,
		"drone_built": drone_built,
		"drone_auto_logistics": drone_auto_logistics,
		"active_drone_mission": active_drone_mission.duplicate(true),
		"completed_drone_missions_count": completed_drone_missions_count,
		"poste_van_step": poste_van_step,
		"poste_van_built": poste_van_built,
		"poste_projects": poste_projects.duplicate(),
		"active_poste_route": active_poste_route.duplicate(true),
		"completed_poste_routes": completed_poste_routes,
		"poste_express_completed_count": poste_express_completed_count,
		"photo_album": photo_album.duplicate(true),
		"photo_missions_done": photo_missions_done.duplicate(),
		"bike_sprint_best_sec": bike_sprint_best_sec,
		"science_points": science_points,
		"total_science_earned": total_science_earned,
		"campus_stage": campus_stage,
		"active_campus_aula": active_campus_aula,
		"scheduled_exam_day": scheduled_exam_day,
		"campus_lectures_completed": campus_lectures_completed,
		"campus_exams_completed": campus_exams_completed,
		"uni_connections": uni_connections,
		"shown_inventions": shown_inventions.duplicate(),
		"active_campus_showcase": active_campus_showcase,
		"campus_networking_unlocked": campus_networking_unlocked.duplicate(),
		"unlocked_departments": unlocked_departments.duplicate(),
		"active_incidents": active_incidents.duplicate(true),
		"owned_vehicles": owned_vehicles.duplicate(),
		"active_vehicle": active_vehicle,
		"has_pickaxe": has_pickaxe,
		"pickaxe_equipped": pickaxe_equipped
	}

func deserialize(data: Dictionary) -> void:
	reset()
	_reset_v19_state()
	post_ogr_quest_started = bool(data.get("post_ogr_quest_started", false))
	research_credits = maxi(0, int(data.get("research_credits", 0)))

	var cm = data.get("carried_materials", {})
	if cm is Dictionary:
		for k in MATERIAL_ORDER:
			carried_materials[k] = maxi(0, int(cm.get(k, 0)))

	var ms = data.get("materials_storage", {})
	if ms is Dictionary:
		for k in MATERIAL_ORDER:
			materials_storage[k] = maxi(0, int(ms.get(k, 0)))

	var tr = data.get("tech_ranks", {})
	if tr is Dictionary:
		for b in TECH_BRANCH_ORDER:
			tech_ranks[b] = clampi(int(tr.get(b, 0)), 0, MAX_TECH_RANK)

	total_manual_extractions = maxi(0, int(data.get("total_manual_extractions", 0)))
	total_materials_delivered = maxi(0, int(data.get("total_materials_delivered", 0)))
	total_rc_earned = maxi(0, int(data.get("total_rc_earned", 0)))

	var raw_robots = data.get("robots", {})
	if raw_robots is Dictionary:
		for slot in [1, 2]:
			var s_key := str(slot)
			var r_data = raw_robots.get(slot, raw_robots.get(s_key, {}))
			if r_data is Dictionary and not r_data.is_empty():
				var st := _default_robot_state(slot)
				for rk in r_data:
					st[rk] = r_data[rk]
				robots[slot] = st

	conveyor_installed = bool(data.get("conveyor_installed", false))
	conveyor_total_collected = maxi(0, int(data.get("conveyor_total_collected", 0)))
	drone_assembly_step = clampi(int(data.get("drone_assembly_step", 0)), 0, DRONE_STEPS.size())
	drone_built = bool(data.get("drone_built", drone_assembly_step >= DRONE_STEPS.size()))
	drone_auto_logistics = bool(data.get("drone_auto_logistics", false))

	var adm = data.get("active_drone_mission", {})
	if adm is Dictionary:
		active_drone_mission = adm.duplicate(true)
	completed_drone_missions_count = maxi(0, int(data.get("completed_drone_missions_count", 0)))

	poste_van_step = clampi(int(data.get("poste_van_step", 0)), 0, POSTE_VAN_STEPS.size())
	poste_van_built = bool(data.get("poste_van_built", poste_van_step >= POSTE_VAN_STEPS.size()))
	poste_projects.clear()
	for pp in data.get("poste_projects", []):
		var ps := str(pp)
		if POSTE_PROJECTS.has(ps) and not (ps in poste_projects):
			poste_projects.append(ps)
	var apr = data.get("active_poste_route", {})
	if apr is Dictionary:
		active_poste_route = apr.duplicate(true)
	completed_poste_routes = maxi(0, int(data.get("completed_poste_routes", 0)))
	poste_express_completed_count = maxi(0, int(data.get("poste_express_completed_count", 0)))
	var pa = data.get("photo_album", {})
	if pa is Dictionary:
		photo_album = pa.duplicate(true)
	photo_missions_done.clear()
	for pm in data.get("photo_missions_done", []):
		var pms := str(pm)
		if PHOTO_LANDMARKS.has(pms) and not (pms in photo_missions_done):
			photo_missions_done.append(pms)
	bike_sprint_best_sec = maxf(0.0, float(data.get("bike_sprint_best_sec", 0.0)))

	science_points = maxi(0, int(data.get("science_points", 0)))
	total_science_earned = maxi(0, int(data.get("total_science_earned", 0)))
	campus_stage = str(data.get("campus_stage", "lecture_pending"))
	active_campus_aula = clampi(int(data.get("active_campus_aula", 1)), 1, 5)
	scheduled_exam_day = maxi(0, int(data.get("scheduled_exam_day", 0)))
	campus_lectures_completed = maxi(0, int(data.get("campus_lectures_completed", 0)))
	campus_exams_completed = maxi(0, int(data.get("campus_exams_completed", 0)))
	uni_connections = clampi(int(data.get("uni_connections", 0)), 0, 10)
	shown_inventions.clear()
	for si in data.get("shown_inventions", []):
		var sis := str(si)
		if CAMPUS_INVENTIONS.has(sis) and not (sis in shown_inventions):
			shown_inventions.append(sis)
	active_campus_showcase = str(data.get("active_campus_showcase", ""))
	campus_networking_unlocked.clear()
	for cn in data.get("campus_networking_unlocked", []):
		var cns := str(cn)
		if CAMPUS_NETWORKING_PROJECTS.has(cns) and not (cns in campus_networking_unlocked):
			campus_networking_unlocked.append(cns)

	unlocked_departments.clear()
	for d in data.get("unlocked_departments", []):
		var ds := str(d)
		if DEPARTMENTS.has(ds) and not (ds in unlocked_departments):
			unlocked_departments.append(ds)

	active_incidents.clear()
	var inc = data.get("active_incidents", {})
	if inc is Dictionary:
		for ik in inc:
			if inc[ik] is Dictionary:
				active_incidents[str(ik)] = inc[ik].duplicate(true)

	owned_vehicles = ["foot"]
	for v in data.get("owned_vehicles", []):
		var vs := str(v)
		if VEHICLES.has(vs) and not (vs in owned_vehicles):
			owned_vehicles.append(vs)
	var av := str(data.get("active_vehicle", "foot"))
	active_vehicle = av if (av in owned_vehicles) else "foot"
	has_pickaxe = bool(data.get("has_pickaxe", false))
	pickaxe_equipped = bool(data.get("pickaxe_equipped", false)) and has_pickaxe and active_vehicle != "bike"

	if is_instance_valid(EventBus):
		EventBus.materials_changed.emit()
		EventBus.campus_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.vehicle_changed.emit(active_vehicle)
