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
	},
	"scooter": {
		"id": "scooter",
		"icon": "🏍",
		"name": "Scooter Nero GT Città",
		"cost": 15000.0,
		"speed_mult": 2.05,
		"carry_bonus": 8,
		"desc": "+105% velocità urbana (molto più veloce della bici!), consuma benzina da rifornire al Benzinaio 7/11."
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
	},
	"bus_citta": {
		"id": "bus_citta",
		"name": "Fermata GTT · Città Direzionale (Mappa 2)",
		"pos": Vector3(494.4, 0.2, 8.5),
		"poi_id": "citta_ufficio"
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

const POSTE_PARCEL_MISSIONS: Array[Dictionary] = [
	{
		"id": "parcel_campus_mole",
		"title": "Giro Espresso Campus & Mole",
		"eur": 460.0,
		"rc": 10,
		"sp": 6,
		"rep": 12,
		"desc": "Ritira e consegna plichi universitari tra Campus Einaudi, Piazza Mole e Torrefazione Po.",
		"stops": [
			{"name": "Campus Einaudi (Segreteria)", "pos": Vector3(54.8, 0.0, 98.4)},
			{"name": "Piazza Mole Oltre-Po", "pos": Vector3(36.0, 0.0, 120.0)},
			{"name": "Torrefazione Po", "pos": Vector3(41.5, 0.0, 52.0)}
		]
	},
	{
		"id": "parcel_industrial_ogr",
		"title": "Corriere Industriale Valdocco & OGR",
		"eur": 580.0,
		"rc": 14,
		"sp": 4,
		"rep": 14,
		"desc": "Trasporto ricambi hi-tech tra Officina Bellini, OGR Tech Hub e Poste Nord.",
		"stops": [
			{"name": "Officina Bellini (Valdocco)", "pos": Vector3(79.0, 0.0, 27.5)},
			{"name": "OGR Tech Hub (Bay 01)", "pos": Vector3(102.0, 0.0, 2.5)},
			{"name": "Ufficio Postale Torino Nord", "pos": Vector3(64.8, 0.0, 11.2)}
		]
	},
	{
		"id": "parcel_alpine_rescue",
		"title": "Plichi Prioritari Miniera & San Carlo",
		"eur": 720.0,
		"rc": 18,
		"sp": 6,
		"rep": 16,
		"desc": "Corsa interquartiere urgente da Miniera Alpina a Elettronica TO e Incubatore.",
		"stops": [
			{"name": "Ing. Ferrero (Miniera Alpina)", "pos": Vector3(-51.5, 0.0, -14.0)},
			{"name": "Elettronica TO (Davide)", "pos": Vector3(11.0, 0.0, 20.5)},
			{"name": "Incubatore Startup (Borgo Po)", "pos": Vector3(-13.5, 0.0, 52.0)}
		]
	}
]

const BASE_PHONE_APPS: Array[String] = ["mail", "camera", "contacts", "sprint", "objectives", "store"]

const STORE_APP_CATALOG: Array[Dictionary] = [
	{
		"id": "bank",
		"title": "Banca & Cashflow",
		"icon": "💳",
		"desc": "Entrate automatiche, redditivita dipendenti, costi giornalieri e saldo.",
		"unlock_stage": "story_1",
		"unlock_hint": "Completa prima la Pizzeria Da Mario"
	},
	{
		"id": "campus",
		"title": "Campus Einaudi",
		"icon": "🎓",
		"desc": "Aula attiva, Punti Scienza, lezioni, esami & networking Uni.",
		"unlock_stage": "post_drone",
		"unlock_hint": "Completa il TO-Drone MK1 al Lab Droni"
	},
	{
		"id": "poste",
		"title": "Poste Torino Nord",
		"icon": "📮",
		"desc": "Furgone EV, Consegne Multi-Tappa e Flotta Postale.",
		"unlock_stage": "post_drone",
		"unlock_hint": "Completa il TO-Drone MK1 al Lab Droni"
	},
	{
		"id": "takeaway_farm",
		"title": "Pizzeria & Grano OGR",
		"icon": "🍕",
		"desc": "Acquisto Pizzeria (€20k), Fama 0-200, Campagne e Grano.",
		"unlock_stage": "post_drone",
		"unlock_hint": "Completa il TO-Drone MK1 al Lab Droni"
	},
	{
		"id": "external_staff",
		"title": "Staff Esterno",
		"icon": "👨",
		"desc": "Pizzaioli, Rider Scooter, Agricoltore e buste paga/scioperi.",
		"unlock_stage": "takeaway_owned",
		"unlock_hint": "Acquista la Pizzeria d'Asporto Oltre-Po"
	}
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
var equipped_tool: String = "" # "", "pickaxe", "scythe", "drone"
var pickaxe_equipped: bool:
	get:
		return equipped_tool == "pickaxe"
	set(v):
		if v:
			equipped_tool = "pickaxe"
		elif equipped_tool == "pickaxe":
			equipped_tool = ""

# --- v2.1 Costanti: Ricambi NPC, Cantieri a Tempo (3-6h), Campo Grano, Pizzeria d'Asporto & Staff Esterno ---
const TAKEAWAY_PURCHASE_PRICE: float = 20000.0
const TAKEAWAY_GRAIN_MAX: float = 500.0
const TAKEAWAY_GRAIN_PER_DAY: float = 80.0
const TAKEAWAY_GRAIN_PER_HOUR: float = 80.0 / 24.0
const WHEAT_YIELD_PER_DAY: float = 100.0
const WHEAT_SILO_MAX: float = 300.0
const CARRIED_GRAIN_MAX: int = 120
const POSTER_DURATION_DAYS: int = 3
const POSTER_FAME_BONUS: int = 5
const POSTER_COST_EUR: float = 45.0
const BILLBOARD_IDS: Array[String] = ["billboard_sancarlo", "billboard_parco", "billboard_valdocco", "billboard_mercato"]

const FIELD_PARTS_ORDER: Array[String] = [
	"part_lidar_lens",
	"part_titanium_gears",
	"part_servo_controller",
	"part_agro_sensor",
	"part_pos_modem",
	"part_carbon_props"
]

const FIELD_PARTS: Dictionary = {
	"part_lidar_lens": {"id": "part_lidar_lens", "title": "Ottica LiDAR Multistrato", "npc": "Davide (Elettronica TO)", "poi": "elettronica_to", "desc": "Lente di precisione per upgrade ottico droni e rilievi ad alta quota."},
	"part_titanium_gears": {"id": "part_titanium_gears", "title": "Kit Ingranaggi & Lame Titanio", "npc": "Ing. Ferrero (Miniera Alpina)", "poi": "miniera_alpina", "desc": "Riduttori temprati per trebbiatrice grano o trivella robot turbo."},
	"part_servo_controller": {"id": "part_servo_controller", "title": "Centralina Servo & Ganci Cargo", "npc": "Ing. Bellini (Officina Valdocco)", "poi": "officina_bellini", "desc": "Modulo aggancio carichi per trasportare la farina col TO-Drone MK1."},
	"part_agro_sensor": {"id": "part_agro_sensor", "title": "Sensore Umidità & Taglio Agro", "npc": "Ing. Viale / Bacheca OGR", "poi": "coworking_ogr", "desc": "Centralina agricola automatica per la Trebbiatrice dietro il Mercato OGR."},
	"part_pos_modem": {"id": "part_pos_modem", "title": "Modem 5G Delivery & Scooter Dispatch", "npc": "Elena (Caffè San Carlo) / Poste", "poi": "caffe", "desc": "Terminale ordini asporto in tempo reale con invio automatico fattorino."},
	"part_carbon_props": {"id": "part_carbon_props", "title": "Rotori Carbonio Heavy-Lift", "npc": "Dr.ssa Chiara Conti (Lab Droni)", "poi": "lab_droni", "desc": "Eliche ad alta spinta per missioni drone pesanti e voli lunghi."}
}

const TIMED_PROJECTS_ORDER: Array[String] = [
	"proj_harvester",
	"proj_drone_wheat",
	"proj_takeaway_web",
	"proj_takeaway_app",
	"proj_drone_heavy",
	"proj_robot_turbo",
	"proj_takeaway_radio"
]

const TIMED_PROJECTS: Dictionary = {
	"proj_harvester": {
		"id": "proj_harvester",
		"title": "Macchinario Trebbiatrice Grano",
		"duration_mins": 240, # 4 ore in-game
		"cost_eur": 850.0,
		"cost_rc": 10,
		"materials": {"copper": 4, "aluminum": 4, "circuits": 3},
		"req_parts": ["part_agro_sensor", "part_titanium_gears"],
		"desc": "Automatizza la raccolta al Campo Grano (100/giorno nel silo) in 4h di cantiere."
	},
	"proj_drone_wheat": {
		"id": "proj_drone_wheat",
		"title": "Rotta Drone Campo -> Pizzeria d'Asporto",
		"duration_mins": 180, # 3 ore in-game
		"cost_eur": 600.0,
		"cost_rc": 10,
		"materials": {"composites": 2},
		"req_parts": ["part_servo_controller"],
		"requires_drone_held": true,
		"desc": "Sviluppa volo autonomo farina Campo -> Pizzeria (3h, richiede Drone in mano + Trebbiatrice)."
	},
	"proj_takeaway_web": {
		"id": "proj_takeaway_web",
		"title": "Sito Web Ufficiale Pizzeria d'Asporto",
		"duration_mins": 180, # 3 ore
		"cost_eur": 350.0,
		"cost_rc": 6,
		"materials": {},
		"req_parts": [],
		"desc": "Sito vetrina + ordini online (+20 Fama FISSA permanente, 3h di sviluppo)."
	},
	"proj_takeaway_app": {
		"id": "proj_takeaway_app",
		"title": "App Cibo d'Asporto & Omino Scooter",
		"duration_mins": 300, # 5 ore
		"cost_eur": 900.0,
		"cost_rc": 12,
		"materials": {"circuits": 2},
		"req_parts": ["part_pos_modem"],
		"desc": "App delivery con Rider in Scooter 3D (+30 Fama FISSA permanente + bonus consegne, 5h)."
	},
	"proj_takeaway_radio": {
		"id": "proj_takeaway_radio",
		"title": "Campagna Social & Radio Torino",
		"duration_mins": 240, # 4 ore
		"cost_eur": 650.0,
		"cost_rc": 8,
		"materials": {},
		"req_parts": [],
		"desc": "Pubblicità permanente su TorinoGram & Radio Locali (+30 Fama FISSA, 4h)."
	},
	"proj_drone_heavy": {
		"id": "proj_drone_heavy",
		"title": "Kit Heavy-Lift & LiDAR Drone",
		"duration_mins": 300, # 5 ore
		"cost_eur": 750.0,
		"cost_rc": 12,
		"materials": {"aluminum": 3, "rare_earths": 2},
		"req_parts": ["part_lidar_lens", "part_carbon_props"],
		"desc": "Potenziamento fisico droni (+35% ricavi missioni di volo, 5h di calibrazione)."
	},
	"proj_robot_turbo": {
		"id": "proj_robot_turbo",
		"title": "Revisione Trivella Titanio Robot",
		"duration_mins": 210, # 3.5 ore
		"cost_eur": 500.0,
		"cost_rc": 10,
		"materials": {"copper": 3, "circuits": 2},
		"req_parts": ["part_titanium_gears"],
		"desc": "Potenziamento meccanico cantiere (+1 livello & hopper +10 sui Robot, 3h30)."
	}
}

const TAKEAWAY_PIZZAIOLI: Dictionary = {
	"lorenzo": {
		"id": "lorenzo",
		"name": "Chef Lorenzo Rizzo",
		"role": "Pizzaiolo Assunto (Esterno)",
		"daily_wage": 160.0,
		"hourly_rate": 24.0,
		"desc": "Pizzaiolo agile ed economico (€ 160/g, genera € 24/h base)."
	},
	"mario": {
		"id": "mario",
		"name": "Mario Esposito",
		"role": "Maestro Pizzaiolo Storico",
		"daily_wage": 400.0,
		"hourly_rate": 45.0,
		"desc": "Chiamato dalla vecchia Pizzeria: € 400/g di stipendio ma rende € 45/h base!"
	}
}

const EXTERNAL_STAFF_DEFS: Dictionary = {
	"pizzaiolo_lorenzo": {"id": "pizzaiolo_lorenzo", "name": "Chef Lorenzo Rizzo", "role": "Pizzaiolo Asporto", "wage": 160.0, "kind": "pizzaiolo", "code": "lorenzo"},
	"pizzaiolo_mario": {"id": "pizzaiolo_mario", "name": "Mario Esposito", "role": "Maestro Pizzaiolo Asporto", "wage": 400.0, "kind": "pizzaiolo", "code": "mario"},
	"rider_marco": {"id": "rider_marco", "name": "Marco Ferri (Scooter)", "role": "Rider Consegne App", "wage": 140.0, "kind": "rider", "code": "marco"},
	"agro_pietro": {"id": "agro_pietro", "name": "Pietro Serra (AgriTech)", "role": "Tecnico Campo Grano & Silo", "wage": 110.0, "kind": "agro", "code": "pietro"}
}

# --- v2.1 Stato Persistente ---
var collected_parts: Array[String] = []
var active_timed_jobs: Dictionary = {} # proj_id -> {"id": String, "title": String, "remaining_mins": int, "total_mins": int}
var completed_timed_jobs: Array[String] = []

var takeaway_owned: bool = false
var takeaway_pizzaiolo_id: String = "" # "", "lorenzo", "mario"
var takeaway_grain: float = 0.0 # 0 .. 500
var takeaway_base_fame: float = 100.0 # 0 .. 120 (total fama clamped 0..200)
var takeaway_website_done: bool = false
var takeaway_app_done: bool = false
var takeaway_radio_done: bool = false
var billboard_expiry_days: Dictionary = {} # billboard_id -> int (day inclusive until expired)
var total_takeaway_earned: float = 0.0
var takeaway_customers_served: int = 0
var takeaway_customers_unsatisfied: int = 0
var _takeaway_minute_accum: int = 0

var external_staff: Dictionary = {} # staff_id -> {"id": String, "hired": bool, "unpaid_days": int, "on_strike": bool, "total_paid": float}

var has_scythe: bool = false
var wheat_ready: float = 100.0 # 0..100+ (grows +100 / 24h)
var carried_grain: int = 0
var wheat_harvester_built: bool = false
var field_silo_grain: float = 0.0
var drone_wheat_route_built: bool = false
var drone_heavy_upgraded: bool = false
var _last_alert_keys: Array[String] = []

# --- v2.2 Stato: App Store Telefono, Messaggi Guidati NPC, Consegne Poste & Capitoli ---
var installed_phone_apps: Array[String] = ["mail", "camera", "contacts", "sprint", "objectives", "store"]
var phone_messages: Array[Dictionary] = []
var triggered_story_sms: Array[String] = []
var active_poste_parcel: Dictionary = {}
var completed_poste_parcels: int = 0
var _last_chapter_idx: int = 0

# --- v2.3 Stato: 4 Padiglioni OGR, 3 Progetti R&D (€50k/€100k/€500k), Galleria & Mappa 2 Città ---
const CITY_ORIGIN: Vector3 = Vector3(500.0, 0.0, 0.0)
const OGR_PAVILION_PROJECTS_ORDER: Array[String] = [
	"ogr_proj_auto",
	"ogr_proj_robot_warehouse",
	"ogr_proj_aerospace"
]
const OGR_PAVILION_PROJECTS: Dictionary = {
	"ogr_proj_auto": {
		"id": "ogr_proj_auto",
		"pod_id": 2,
		"pod_label": "POD 02 · AUTO GUIDA AUTONOMA",
		"title": "Progetto Auto a Guida Autonoma",
		"cost_eur": 50000.0,
		"desc": "Sblocca il prototipo Auto a Guida Autonoma, apre la Galleria del Moncenisio e la Fermata Bus GTT verso la Mappa 2 (Città Direzionale)!"
	},
	"ogr_proj_robot_warehouse": {
		"id": "ogr_proj_robot_warehouse",
		"pod_id": 3,
		"pod_label": "POD 03 · ROBOT DA MAGAZZINO",
		"title": "Progetto Robot da Magazzino",
		"cost_eur": 100000.0,
		"desc": "Accesso al programma industriale di Robotica Logistica da Magazzino nelle OGR Tech Hub (€ 100.000)."
	},
	"ogr_proj_aerospace": {
		"id": "ogr_proj_aerospace",
		"pod_id": 4,
		"pod_label": "POD 04 · AEROSPACE",
		"title": "Progetto Aerospace",
		"cost_eur": 500000.0,
		"desc": "Accesso al consorzio aerospaziale d'élite Torino Aerospace nelle OGR Tech Hub (€ 500.000)."
	}
}
var unlocked_ogr_projects: Array[String] = []
var tracked_sub_project: String = ""
var current_map_id: int = 1

# --- v2.4 Carburante Scooter, Pompa Benzina, Cassa 7/11 & Multa 2 Minuti ---
const SCOOTER_FUEL_MAX_LITERS: float = 12.0
const FUEL_PRICE_PER_LITER: float = 1.90
const FUEL_PAYMENT_GRACE_SECONDS: float = 120.0
const FUEL_FINE_AMOUNT: float = 85.0
const FUEL_FLOW_LITERS_PER_SEC: float = 1.65

var scooter_fuel_liters: float = 12.0
var has_fuel_nozzle_in_hand: bool = false
var is_refueling_scooter: bool = false
var active_fuel_pump_id: String = ""
var unpaid_fuel_eur: float = 0.0
var unpaid_fuel_liters: float = 0.0
var fuel_payment_timer: float = 0.0
var fuel_fine_count: int = 0
var _fuel_alert_half_sent: bool = false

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
		EventBus.contract_completed.connect(func(_id: String, _r: float, _rep: int): call_deferred("evaluate_story_sms", true))
		EventBus.ogr_hub_unlocked.connect(func(): call_deferred("evaluate_story_sms", true))
		EventBus.tech_ops_updated.connect(func(): call_deferred("evaluate_story_sms", true))
		EventBus.funds_changed.connect(func(_b: float, _d: float, _rs: String): call_deferred("evaluate_story_sms", true))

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
	if not drone_built:
		if get_tech_rank("tech_drone_avionics") < 1 and drone_assembly_step == 0:
			return "unlock_drone_tech"
		return "assemble_drone"
	if campus_lectures_completed == 0 and science_points < 10:
		return "campus_lecture"
	if campus_exams_completed == 0 and is_exam_ready_today():
		return "campus_exam"
	if unlocked_departments.is_empty():
		return "expand_departments"
	return "tech_giant"

func get_post_ogr_objective_text() -> String:
	var st := get_post_ogr_stage()
	var base_txt: String = ""
	match st:
		"talk_viale":
			base_txt = "OGR Tech Hub: parla con l'Ing. Andrea Viale o con l'Ing. Dario Ferrero alla Miniera Alpina per avviare il Polo Materiali & Robotica."
		"gather_materials":
			var carried := get_carried_total()
			if carried > 0:
				base_txt = "Miniera Alpina: consegna i %d materiali trasportati alla Raffineria di Cava per ottenere 🔬 Crediti di Ricerca (%d/6 consegnati)." % [carried, total_materials_delivered]
			else:
				base_txt = "Miniera Alpina Val di Susa (Nord Parco Valentino): estrai Rame, Silicio e Alluminio dai filoni e consegnali alla Raffineria (%d/6)." % total_materials_delivered
		"unlock_robot_tech":
			base_txt = "Apri 'Conoscenza R&D' su TO-OS e sblocca 'Automazione & Robotica Lv.1' (12 🔬 RC, attuali: %d RC)." % research_credits
		"build_robot_mk1":
			base_txt = "Miniera Alpina: assembla fisicamente il 'Mining Robot MK1' sulla Piazzola Robot 1 (4 Rame, 3 Silicio, 2 Circuiti, € 450)."
		"unlock_drone_tech":
			base_txt = "Raccogli risorse dal Mining Robot MK1 e sblocca 'Hardware & Avionica Droni Lv.1' (15 🔬 RC, attuali: %d RC) su TO-OS." % research_credits
		"assemble_drone":
			var step_info := get_current_drone_step_info()
			base_txt = "Lab Droni Torino (Borgo Po): completa '%s' sul Banco Assemblaggio 3D (%d/7 fasi) per sbloccare Uni, Poste EV, Pizzeria & Campo Grano!" % [str(step_info.get("title", "Assemblaggio Drone")), drone_assembly_step]
		"campus_lecture":
			base_txt = "Campus Einaudi Sbloccato (oltre Ponte Po): entra in Aula %d evidenziata e mostra il Drone/invenzioni agli studenti per 🧪 Punti Scienza!" % active_campus_aula
		"campus_exam":
			base_txt = "Appello d'Esame al Campus Einaudi: entra in Aula %d evidenziata e blocca con [E] gli studenti che copiano (+🧪 Scienza & Connessioni Uni)!" % active_campus_aula
		"expand_departments":
			base_txt = "TO-Drone MK1 operativo! Ora puoi fare lezione al Campus, costruire il Furgone Poste Nord, investire nella Pizzeria €20k o fondare i Dipartimenti all'Incubatore!"
		"tech_giant":
			base_txt = "Fase 4 Tech Giant (%d/3 Dipartimenti · %d 🧪 SP): gestisci Campus, Poste Nord EV, Pizzeria d'Asporto & Rotta Grano Drone!" % [unlocked_departments.size(), science_points]
		_:
			return ""
	if drone_built:
		var sub_g: String = get_persistent_sub_objective_guidance()
		if sub_g != "":
			return base_txt + "\n" + sub_g
	return base_txt

func set_tracked_sub_project(proj_id: String) -> void:
	if proj_id == "" or TIMED_PROJECTS.has(proj_id):
		tracked_sub_project = proj_id
		if is_instance_valid(EventBus):
			EventBus.tech_ops_updated.emit()

func get_active_sub_project_id() -> String:
	if tracked_sub_project != "" and TIMED_PROJECTS.has(tracked_sub_project):
		if not is_timed_project_completed(tracked_sub_project) and not is_timed_project_active(tracked_sub_project):
			return tracked_sub_project
	if not drone_built:
		return ""
	if not wheat_harvester_built and not is_timed_project_active("proj_harvester"):
		return "proj_harvester"
	if wheat_harvester_built and not drone_wheat_route_built and not is_timed_project_active("proj_drone_wheat"):
		return "proj_drone_wheat"
	if takeaway_owned and not takeaway_app_done and not is_timed_project_active("proj_takeaway_app"):
		return "proj_takeaway_app"
	if not drone_heavy_upgraded and not is_timed_project_active("proj_drone_heavy"):
		return "proj_drone_heavy"
	return ""

func get_missing_parts_for_project(proj_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not TIMED_PROJECTS.has(proj_id):
		return out
	var pdef: Dictionary = TIMED_PROJECTS[proj_id]
	var req_arr: Array = pdef.get("req_parts", [])
	for rp in req_arr:
		var rps: String = str(rp)
		if not has_part(rps) and FIELD_PARTS.has(rps):
			var fp: Dictionary = FIELD_PARTS[rps]
			out.append(fp.duplicate())
	return out

func get_active_parts_checklist() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if not drone_built:
		return rows
	var order: Array[String] = ["proj_harvester", "proj_drone_wheat", "proj_takeaway_app", "proj_drone_heavy", "proj_robot_turbo"]
	if tracked_sub_project != "" and (tracked_sub_project in order):
		order.erase(tracked_sub_project)
		order.insert(0, tracked_sub_project)
	for pid in order:
		if is_timed_project_completed(pid):
			continue
		var pdef: Dictionary = TIMED_PROJECTS.get(pid, {})
		var ptitle: String = str(pdef.get("title", pid))
		var req_arr: Array = pdef.get("req_parts", [])
		for rp in req_arr:
			var rps: String = str(rp)
			if not FIELD_PARTS.has(rps):
				continue
			var fp: Dictionary = FIELD_PARTS[rps]
			var got: bool = has_part(rps)
			rows.append({
				"proj_id": pid,
				"proj_title": ptitle,
				"part_id": rps,
				"part_title": str(fp.get("title", rps)),
				"npc": str(fp.get("npc", "Torino")),
				"poi": str(fp.get("poi", "studio")),
				"collected": got
			})
	return rows

func get_persistent_sub_objective_guidance(proj_override: String = "") -> String:
	if not drone_built:
		return ""
	var pid: String = proj_override if proj_override != "" else get_active_sub_project_id()
	if pid != "" and TIMED_PROJECTS.has(pid):
		var pdef: Dictionary = TIMED_PROJECTS[pid]
		var ptitle: String = str(pdef.get("title", pid))
		var missing: Array[Dictionary] = get_missing_parts_for_project(pid)
		if not missing.is_empty():
			var who_list: Array[String] = []
			for mp in missing:
				who_list.append("passa da %s per «%s»" % [str(mp.get("npc", "")), str(mp.get("title", ""))])
			return "🔧 %s — DA CHI PASSARE: %s." % [ptitle, "; ".join(who_list)]
		if pid == "proj_drone_wheat":
			if not wheat_harvester_built:
				return "🔧 %s — Completa prima la Trebbiatrice Grano al Campo Grano OGR." % ptitle
			if not is_drone_held():
				return "🔧 %s — Ricambio pronto ✔! Premi [3] per prendere il Drone in mano e vai alla Piazzola Trebbiatrice (Campo Grano OGR)." % ptitle
			return "🔧 %s — Drone in mano ✔ e Ricambio pronto ✔! Premi [E] sulla Piazzola Trebbiatrice al Campo Grano OGR." % ptitle
		return "🔧 %s — Pezzi speciali ritirati ✔! Avvia il cantiere sul posto (€ %.0f · %d 🔬 RC)." % [ptitle, float(pdef.get("cost_eur", 0.0)), int(pdef.get("cost_rc", 0))]
	if not are_all_ogr_pavilions_unlocked():
		var p_ok: String = "✔" if takeaway_owned else "Manca Pizzeria €20k"
		return "🏛 Sblocco 4 Padiglioni OGR: Pizzeria d'Asporto (%s) + Skill Rettorato Campus (%d/3 sbloccate)." % [p_ok, campus_networking_unlocked.size()]
	if not is_ogr_project_unlocked("ogr_proj_auto"):
		return "🏛 4 Padiglioni OGR Aperti! Entra nel POD 02 alle OGR e sblocca 'Auto a Guida Autonoma' (€ 50.000) per aprire Galleria & Bus verso Mappa 2 (Città)!"
	return "🏙 Galleria & Bus Mappa 2 (Città) Aperti! Esplora Alloggio, Ufficio con Ascensore, Garage Auto Autonoma, Pizzeria, CM Trap e Scooter (€ 15.000)!"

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

func get_equipped_tool() -> String:
	if active_vehicle == "bike":
		return ""
	if equipped_tool == "pickaxe" and has_pickaxe:
		return "pickaxe"
	if equipped_tool == "scythe" and has_scythe:
		return "scythe"
	if equipped_tool == "drone" and drone_built:
		return "drone"
	return ""

func is_pickaxe_equipped() -> bool:
	return get_equipped_tool() == "pickaxe"

func is_scythe_equipped() -> bool:
	return get_equipped_tool() == "scythe"

func is_drone_held() -> bool:
	return get_equipped_tool() == "drone"

func can_hold_drone() -> bool:
	return drone_built

func set_equipped_tool(tool_id: String) -> void:
	if tool_id == "pickaxe" and not has_pickaxe:
		tool_id = ""
	elif tool_id == "scythe" and not has_scythe:
		tool_id = ""
	elif tool_id == "drone" and not drone_built:
		tool_id = ""
	if tool_id != "" and active_vehicle == "bike":
		equipped_tool = ""
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("In Sella alla Bici", "Scendi dalla bici ([F]) per impugnare attrezzi o il Drone.", "info")
	else:
		equipped_tool = tool_id
	if is_instance_valid(EventBus):
		EventBus.held_tool_changed.emit(get_equipped_tool())
		EventBus.tech_ops_updated.emit()
		EventBus.backpack_updated.emit()

func acquire_pickaxe(auto_equip: bool = true) -> void:
	var newly_acquired := not has_pickaxe
	has_pickaxe = true
	if auto_equip and active_vehicle != "bike":
		equipped_tool = "pickaxe"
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
		EventBus.held_tool_changed.emit(get_equipped_tool())
		EventBus.tech_ops_updated.emit()
		EventBus.backpack_updated.emit()

func set_pickaxe_equipped(val: bool) -> void:
	if not has_pickaxe:
		if equipped_tool == "pickaxe":
			equipped_tool = ""
	elif val:
		set_equipped_tool("pickaxe")
		return
	elif equipped_tool == "pickaxe":
		equipped_tool = ""
	if is_instance_valid(EventBus):
		EventBus.held_tool_changed.emit(get_equipped_tool())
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
	set_pickaxe_equipped(not is_pickaxe_equipped())
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_click()
	return is_pickaxe_equipped()

func acquire_scythe(auto_equip: bool = true) -> void:
	var newly := not has_scythe
	has_scythe = true
	if auto_equip and active_vehicle != "bike":
		equipped_tool = "scythe"
	if newly and is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if newly and is_instance_valid(EventBus):
		EventBus.notification_posted.emit(
			"Falce Agricola Equipaggiata [2]",
			"Avvicinati alle spighe del Campo Grano dietro il Mercato OGR e premi [Click Sx] o [E] per mietere!",
			"success"
		)
	if is_instance_valid(EventBus):
		EventBus.held_tool_changed.emit(get_equipped_tool())
		EventBus.wheat_farm_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.backpack_updated.emit()

func toggle_scythe_equipped() -> bool:
	if not has_scythe:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Nessuna Falce", "Prendi la Falce alla rastrelliera del Campo Grano dietro il Mercato OGR!", "info")
		return false
	set_equipped_tool("" if is_scythe_equipped() else "scythe")
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_click()
	return is_scythe_equipped()

func toggle_drone_held() -> bool:
	if not drone_built:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Drone Non Ancora Assemblato", "Completa prima le 7 fasi del TO-Drone MK1 al Lab Droni (Borgo Po)!", "info")
		return false
	set_equipped_tool("" if is_drone_held() else "drone")
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_click()
	if is_drone_held() and is_instance_valid(EventBus):
		EventBus.notification_posted.emit(
			"🚁 TO-Drone MK1 in Mano [3]",
			"Cammina con il Drone al Campo Grano (dietro Mercato OGR) per sbloccare la rotta automatica verso la Pizzeria d'Asporto!",
			"info"
		)
	return is_drone_held()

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

func get_material_sell_price(mat_id: String) -> float:
	if not MATERIALS.has(mat_id):
		return 0.0
	return float(MATERIALS[mat_id].get("sell_price", 20.0))

func sell_stored_material(mat_id: String, qty: int = 1) -> float:
	if qty <= 0 or not MATERIALS.has(mat_id):
		return 0.0
	var avail := get_stored_count(mat_id)
	if avail < qty:
		return 0.0
	var price := get_material_sell_price(mat_id) * float(qty)
	materials_storage[mat_id] = avail - qty
	EconomyManager.earn(price, "Vendita Stock Magazzino: %dx %s" % [qty, get_material_short(mat_id)])
	SoundManager.play_cash_register()
	EventBus.materials_changed.emit()
	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return price

func sell_carried_material(mat_id: String, qty: int = 1) -> float:
	if qty <= 0 or not MATERIALS.has(mat_id):
		return 0.0
	var avail := get_carried_count(mat_id)
	if avail < qty:
		return 0.0
	var price := get_material_sell_price(mat_id) * float(qty)
	carried_materials[mat_id] = avail - qty
	total_materials_delivered += qty
	EconomyManager.earn(price, "Vendita Zaino/Cassa: %dx %s" % [qty, get_material_short(mat_id)])
	SoundManager.play_cash_register()
	EventBus.materials_changed.emit()
	EventBus.backpack_updated.emit()
	EventBus.tech_ops_updated.emit()
	SaveManager.request_auto_save()
	return price

func sell_material(mat_id: String, qty: int = 1, from_carried: bool = false) -> float:
	if from_carried:
		return sell_carried_material(mat_id, qty)
	return sell_stored_material(mat_id, qty)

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
			"🚁 TO-DRONE MK1 COMPLETATO (7/7)!",
			"Sbloccati: 🎓 Campus Einaudi, 📮 Poste Nord EV, 🍕 Pizzeria d'Asporto (€20k), 📢 Cartelloni & 🌾 Campo Grano OGR!",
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

	evaluate_story_sms(true)
	EventBus.tech_ops_updated.emit()
	if is_instance_valid(EventBus) and EventBus.has_signal("takeaway_updated"):
		EventBus.takeaway_updated.emit()
	if is_instance_valid(EventBus) and EventBus.has_signal("wheat_farm_updated"):
		EventBus.wheat_farm_updated.emit()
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
	if drone_heavy_upgraded:
		mult += 0.35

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
		if vehicle_id == "scooter":
			scooter_fuel_liters = SCOOTER_FUEL_MAX_LITERS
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
		if vehicle_id in ["bike", "scooter"] and is_instance_valid(GameManager.player_node) and GameManager.player_node.has_method("dismount_and_park_bike"):
			GameManager.player_node.call("dismount_and_park_bike")
			SaveManager.request_auto_save()
			return true
		active_vehicle = "foot"
		EventBus.notification_posted.emit("Mobilità Urbana", "Sei sceso dal mezzo: ti muovi ora a piedi.", "info")
	else:
		if has_fuel_nozzle_in_hand or is_refueling_scooter:
			if is_instance_valid(SoundManager):
				SoundManager.play_ui_error()
			EventBus.notification_posted.emit("Pistola Benzina Attiva", "Finisci il rifornimento allo scooter e riaggancia la pompa prima di salire!", "warning")
			return false
		active_vehicle = vehicle_id
		if active_vehicle in ["bike", "scooter"]:
			equipped_tool = ""
		if active_vehicle == "scooter" and scooter_fuel_liters <= 0.05:
			EventBus.notification_posted.emit("⛽ Serbatoio Vuoto!", "Lo Scooter Nero ha esaurito la benzina: rifornisci alla Stazione TO-Oil & 7/11!", "warning")
		else:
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
	if active_vehicle == "scooter":
		return 0.30
	if active_vehicle == "company_ev":
		return 0.35
	return 1.0

func unlock_and_toggle_vehicle(vehicle_id: String) -> bool:
	return buy_or_toggle_vehicle(vehicle_id)

func get_scooter_fuel_pct() -> float:
	return clampf((scooter_fuel_liters / SCOOTER_FUEL_MAX_LITERS) * 100.0, 0.0, 100.0)

func consume_scooter_fuel(delta: float, speed_mps: float) -> void:
	if delta <= 0.0 or active_vehicle != "scooter" or scooter_fuel_liters <= 0.0:
		return
	var load_ratio := clampf(speed_mps / 12.2, 0.05, 1.35)
	var burn := delta * 0.028 * load_ratio
	var prev := scooter_fuel_liters
	scooter_fuel_liters = maxf(0.0, scooter_fuel_liters - burn)
	if prev > 0.0 and scooter_fuel_liters <= 0.0:
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("⛽ Benzina Finita!", "Lo Scooter si è spento! Raggiungi il Benzinaio TO-Oil & 7/11 e fai rifornimento.", "warning")
			EventBus.tech_ops_updated.emit()
	elif prev > 2.4 and scooter_fuel_liters <= 2.4:
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("⛽ Riserva Carburante (20%)", "Meno di 2.4L rimasti: passa alla Pompa Benzina 7/11!", "warning")

func pickup_fuel_nozzle(pump_id: String = "pump_1") -> bool:
	if is_refueling_scooter:
		stop_refueling_scooter()
		return false
	if has_fuel_nozzle_in_hand:
		hangup_fuel_nozzle()
		return true
	if active_vehicle in ["bike", "scooter"]:
		if is_instance_valid(GameManager.player_node) and GameManager.player_node.has_method("dismount_and_park_bike"):
			GameManager.player_node.call("dismount_and_park_bike")
		else:
			active_vehicle = "foot"
	has_fuel_nozzle_in_hand = true
	active_fuel_pump_id = pump_id
	if equipped_tool != "":
		equipped_tool = ""

	if is_instance_valid(SoundManager):
		SoundManager.play_ui_click()
	if is_instance_valid(EventBus):
		if EventBus.has_signal("held_tool_changed"):
			EventBus.held_tool_changed.emit(get_equipped_tool())
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"⛽ Pistola Benzina Presa",
			"Avvicinati al tuo Scooter Nero GT parcheggiato al distributore e premi [E] per fare quanto carburante vuoi! Poi paga dentro al 7/11.",
			"info"
		)
	return true

func hangup_fuel_nozzle() -> void:
	if is_refueling_scooter:
		stop_refueling_scooter()
		return
	if not has_fuel_nozzle_in_hand:
		return
	has_fuel_nozzle_in_hand = false
	active_fuel_pump_id = ""
	if unpaid_fuel_eur > 0.0 and fuel_payment_timer <= 0.0:
		fuel_payment_timer = FUEL_PAYMENT_GRACE_SECONDS
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_click()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit("⛽ Pistola Riagganciata", "Ricorda di pagare alla Cassa dentro il 7/11 se hai erogato benzina!", "info")

func start_refueling_scooter() -> bool:
	if not has_vehicle("scooter"):
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		EventBus.notification_posted.emit("Nessuno Scooter", "Acquista prima lo Scooter Nero GT (€ 15.000) da MotoShop GT!", "warning")
		return false
	if not has_fuel_nozzle_in_hand:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		EventBus.notification_posted.emit("Prendi la Pompa Prima!", "Prendi prima la pistola erogatrice [E] alla colonnina del benzinaio.", "warning")
		return false
	if scooter_fuel_liters >= SCOOTER_FUEL_MAX_LITERS - 0.02:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_click()
		EventBus.notification_posted.emit("⛽ Serbatoio Già Pieno", "Lo Scooter Nero è già al 100%% (%.1f/%.1f L)." % [scooter_fuel_liters, SCOOTER_FUEL_MAX_LITERS], "info")
		return false
	is_refueling_scooter = true
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"⛽ Rifornimento Avviato...",
			"Attendi il pieno automatico o premi di nuovo [E] sullo Scooter per fermarti al livello che preferisci!",
			"info"
		)
	return true

func stop_refueling_scooter() -> void:
	var was_ref := is_refueling_scooter
	is_refueling_scooter = false
	has_fuel_nozzle_in_hand = false
	active_fuel_pump_id = ""
	if unpaid_fuel_eur > 0.01 and fuel_payment_timer <= 0.0:
		fuel_payment_timer = FUEL_PAYMENT_GRACE_SECONDS
		_fuel_alert_half_sent = false
	if was_ref and is_instance_valid(SoundManager):
		SoundManager.play_ui_click()
	if was_ref and is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		if unpaid_fuel_eur > 0.01:
			EventBus.notification_posted.emit(
				"⛽ Erogazione Terminata (€ %0.2f)" % unpaid_fuel_eur,
				"Hai fatto %.2f L (€ %0.2f). Entra nel negozio 7/11 a fianco e paga alla cassa entro 2:00 o riceverai una MULTA da € %.0f!" % [unpaid_fuel_liters, unpaid_fuel_eur, FUEL_FINE_AMOUNT],
				"warning"
			)

func toggle_refueling_scooter() -> bool:
	if is_refueling_scooter:
		stop_refueling_scooter()
		return false
	return start_refueling_scooter()

func _tick_fuel_system(delta: float) -> void:
	if delta <= 0.0:
		return
	if is_refueling_scooter:
		if scooter_fuel_liters >= SCOOTER_FUEL_MAX_LITERS - 0.001:
			scooter_fuel_liters = SCOOTER_FUEL_MAX_LITERS
			stop_refueling_scooter()
		else:
			var add_l := minf(SCOOTER_FUEL_MAX_LITERS - scooter_fuel_liters, FUEL_FLOW_LITERS_PER_SEC * delta)
			scooter_fuel_liters += add_l
			unpaid_fuel_liters += add_l
			unpaid_fuel_eur = snappedf(unpaid_fuel_liters * FUEL_PRICE_PER_LITER, 0.01)
			if fuel_payment_timer <= 0.0:
				fuel_payment_timer = FUEL_PAYMENT_GRACE_SECONDS
				_fuel_alert_half_sent = false
			if scooter_fuel_liters >= SCOOTER_FUEL_MAX_LITERS - 0.001:
				scooter_fuel_liters = SCOOTER_FUEL_MAX_LITERS
				stop_refueling_scooter()
	elif unpaid_fuel_eur > 0.01:
		fuel_payment_timer = maxf(0.0, fuel_payment_timer - delta)
		if fuel_payment_timer <= 30.0 and not _fuel_alert_half_sent and fuel_payment_timer > 0.0:
			_fuel_alert_half_sent = true
			if is_instance_valid(EventBus):
				EventBus.notification_posted.emit("⏳ Ultimi 30s per Pagare la Benzina!", "Corri alla Cassa dentro il 7/11 (€ %0.2f) o parte la multa!" % unpaid_fuel_eur, "warning")
		if fuel_payment_timer <= 0.0:
			trigger_fuel_fine()

func pay_fuel_bill() -> bool:
	if is_refueling_scooter:
		stop_refueling_scooter()
	if unpaid_fuel_eur <= 0.01:
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Cassa Carburante 7/11", "Nessun rifornimento da pagare al momento.", "info")
		return false
	var due := snappedf(unpaid_fuel_eur, 0.01)
	if not EconomyManager.can_afford(due):
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Fondi Insufficienti", "Servono € %0.2f alla cassa 7/11 per saldare la benzina!" % due, "warning")
		return false
	EconomyManager.spend(due, "Carburante Scooter TO-Oil / 7/11 (%.2f L)" % unpaid_fuel_liters)
	unpaid_fuel_eur = 0.0
	unpaid_fuel_liters = 0.0
	fuel_payment_timer = 0.0
	has_fuel_nozzle_in_hand = false
	active_fuel_pump_id = ""
	_fuel_alert_half_sent = false
	if is_instance_valid(SoundManager):
		SoundManager.play_cash_register()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"✔ Carburante Pagato (€ %0.2f)" % due,
			"Ricevuta 7/11 emessa. Buon viaggio per la Città con il tuo Scooter Nero!",
			"success"
		)
	SaveManager.request_auto_save()
	return true

func trigger_fuel_fine() -> void:
	if unpaid_fuel_eur <= 0.01:
		return
	var fuel_due := snappedf(unpaid_fuel_eur, 0.01)
	var total_penalty := fuel_due + FUEL_FINE_AMOUNT
	EconomyManager.balance -= total_penalty
	if EconomyManager.has_method("record_ledger_entry"):
		EconomyManager.record_ledger_entry(-total_penalty, "Multa Mancato Pagamento Benzina 7/11 (+€ %.0f sanzione)" % FUEL_FINE_AMOUNT)
	EventBus.funds_changed.emit(EconomyManager.balance, -total_penalty, "Multa Polizia Municipale · Mancato Pagamento Benzina")
	GameManager.reputation_points = maxi(0, GameManager.reputation_points - 8)
	fuel_fine_count += 1
	unpaid_fuel_eur = 0.0
	unpaid_fuel_liters = 0.0
	fuel_payment_timer = 0.0
	is_refueling_scooter = false
	has_fuel_nozzle_in_hand = false
	active_fuel_pump_id = ""
	_fuel_alert_half_sent = false
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_error()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"🚨 MULTA MANCATO PAGAMENTO BENZINA!",
			"Non hai pagato dentro il 7/11 entro 2 minuti! Addebitati € %0.2f (€ %0.2f benzina + € %.0f multa) e -8 Reputazione." % [total_penalty, fuel_due, FUEL_FINE_AMOUNT],
			"error"
		)
	SaveManager.request_auto_save()

func sync_player_map_location(world_x: float) -> void:
	var new_map := 2 if world_x > 300.0 else 1
	if new_map != current_map_id:
		current_map_id = new_map
		if is_instance_valid(EventBus):
			EventBus.tech_ops_updated.emit()

func get_city2_objective_text() -> String:
	var base := "Obiettivi Città 2: nessun obiettivo attivo per ora. Esplora Concessionario MotoShop, Benzinaio 7/11, Torre Alloggio, Ufficio, Garage, Pizzeria, CM Trap e Campetto!"
	if unpaid_fuel_eur > 0.01:
		base += "\n⚠ DEBITO BENZINA (€ %0.2f): paga alla Cassa 7/11 entro %ds o scatta la multa!" % [unpaid_fuel_eur, int(ceilf(fuel_payment_timer))]
	return base

func fast_travel_to_bus_stop(stop_id: String) -> bool:
	var norm_id := stop_id
	if not BUS_STOPS.has(norm_id) and norm_id.begins_with("stop_"):
		norm_id = "bus_" + norm_id.substr(5)
	if not BUS_STOPS.has(norm_id):
		return false
	if norm_id == "bus_citta" and not is_map2_unlocked():
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		EventBus.notification_posted.emit(
			"Linea GTT Città Bloccata",
			"Sblocca prima il Progetto Auto a Guida Autonoma (€ 50.000) nel POD 02 delle OGR Tech Hub!",
			"warning"
		)
		return false
	var stop: Dictionary = BUS_STOPS[norm_id]
	if not has_vehicle("bus_pass"):
		var ticket_cost := 2.00
		if not EconomyManager.can_afford(ticket_cost):
			SoundManager.play_ui_error()
			EventBus.notification_posted.emit("Biglietto GTT (€ 2,00)", "Fondi insufficienti per la corsa urbana GTT (€ 2,00).", "warning")
			return false
		EconomyManager.spend(ticket_cost, "Biglietto Corsa Singola GTT -> " + str(stop["name"]))
	current_map_id = 2 if norm_id == "bus_citta" else 1
	if is_instance_valid(GameManager.player_node):
		GameManager.player_node.global_position = stop["pos"]
	SoundManager.play_ui_success()
	EventBus.tech_ops_updated.emit()
	EventBus.notification_posted.emit(
		"🚌 Linea Elettrica GTT Torino",
		"Arrivato a: %s." % str(stop["name"]),
		"info"
	)
	return true

func travel_by_bus(stop_id: String) -> bool:
	return fast_travel_to_bus_stop(stop_id)

func are_all_ogr_pavilions_unlocked() -> bool:
	return takeaway_owned and campus_networking_unlocked.size() >= 3

func is_ogr_project_unlocked(proj_id: String) -> bool:
	return proj_id in unlocked_ogr_projects

func is_map2_unlocked() -> bool:
	return is_ogr_project_unlocked("ogr_proj_auto")

func can_unlock_ogr_project(proj_id: String) -> Dictionary:
	if not OGR_PAVILION_PROJECTS.has(proj_id):
		return {"allowed": false, "reason": "Progetto OGR sconosciuto."}
	if is_ogr_project_unlocked(proj_id):
		return {"allowed": false, "reason": "Progetto già sbloccato!"}
	if not are_all_ogr_pavilions_unlocked():
		return {
			"allowed": false,
			"reason": "Sblocca prima la Pizzeria d'Asporto Oltre-Po (€ 20.000) e tutte e 3 le Skill del Rettorato Campus Einaudi (%d/3)!" % campus_networking_unlocked.size()
		}
	var pdef: Dictionary = OGR_PAVILION_PROJECTS[proj_id]
	var cost: float = float(pdef.get("cost_eur", 50000.0))
	if not EconomyManager.can_afford(cost):
		return {"allowed": false, "reason": "Fondi insufficienti: servono € %0.0f per entrare in «%s»." % [cost, str(pdef["title"])]}
	return {"allowed": true, "reason": ""}

func unlock_ogr_project(proj_id: String) -> bool:
	var chk: Dictionary = can_unlock_ogr_project(proj_id)
	if not bool(chk.get("allowed", false)):
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Accesso Padiglione OGR", str(chk.get("reason", "")), "warning")
		return false
	var pdef: Dictionary = OGR_PAVILION_PROJECTS[proj_id]
	var cost: float = float(pdef.get("cost_eur", 50000.0))
	if not EconomyManager.spend(cost, "Ingresso Padiglione OGR: " + str(pdef["title"])):
		return false
	unlocked_ogr_projects.append(proj_id)
	if proj_id == "ogr_proj_auto":
		GameManager.reputation_points += 40
	elif proj_id == "ogr_proj_robot_warehouse":
		GameManager.reputation_points += 65
	elif proj_id == "ogr_proj_aerospace":
		GameManager.reputation_points += 120
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		if proj_id == "ogr_proj_auto":
			EventBus.notification_posted.emit(
				"🚘 Auto a Guida Autonoma & Mappa 2 Sbloccate!",
				"Hai sbloccato il POD 02 (€ 50.000)! La Galleria del Moncenisio e la Fermata GTT verso la Città Direzionale (Mappa 2) sono ora aperte!",
				"success"
			)
		else:
			EventBus.notification_posted.emit(
				"🏛 Progetto OGR Sbloccato!",
				"Hai acquisito l'accesso a «%s» (€ %.0f)!" % [str(pdef["title"]), cost],
				"success"
			)
	SaveManager.request_auto_save()
	return true

func travel_to_map2(via: String = "tunnel") -> bool:
	if not is_map2_unlocked():
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"Galleria Chiusa",
				"Acquista prima il Progetto Auto a Guida Autonoma (€ 50.000) nel POD 02 delle OGR Tech Hub!",
				"warning"
			)
		return false
	current_map_id = 2
	if is_instance_valid(GameManager.player_node):
		if via == "bus":
			GameManager.player_node.global_position = BUS_STOPS["bus_citta"]["pos"]
		else:
			GameManager.player_node.global_position = CITY_ORIGIN + Vector3(0.0, 0.25, -56.0)
			GameManager.player_node.rotation.y = PI
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"🏙 Mappa 2 · Città Direzionale",
			"Benvenuto nella Città 2! Esplora MotoShop (€15k Scooter Nero), Benzinaio 7/11, Torre Alloggio, Ufficio, Garage, Pizzeria, CM Trap e Campetto.",
			"success"
		)
	return true

func travel_to_map1(via: String = "tunnel") -> bool:
	current_map_id = 1
	if is_instance_valid(GameManager.player_node):
		if via == "bus":
			GameManager.player_node.global_position = BUS_STOPS["bus_sancarlo"]["pos"]
		else:
			GameManager.player_node.global_position = Vector3(51.0, 0.25, -48.5)
			GameManager.player_node.rotation.y = PI
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"🏔 Rientro a Torino Borgo (Mappa 1)",
			"Sei tornato a Torino attraverso la Galleria del Moncenisio.",
			"info"
		)
	return true

# ==============================================================================
# SIMULAZIONE NEL TEMPO & DURANTE IL SONNO
# ==============================================================================

func _on_time_tick(_h: int, _m: int, _d: int) -> void:
	_tick_robots(1)
	_tick_drone_mission(1)
	tick_poste_route_minutes(1)
	_tick_timed_jobs(1)
	_tick_wheat_farm(1)
	_tick_takeaway_minutes(1)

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
	_process_daily_takeaway_and_staff(new_day)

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
	_tick_timed_jobs(mins)
	_tick_wheat_farm(mins)
	_tick_takeaway_minutes(mins)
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
	_tick_poste_parcel(delta)
	_tick_campus_exam_invigilation(delta)
	_tick_fuel_system(delta)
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
	tot += float(mini(6, completed_poste_parcels)) * 35.0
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

func start_poste_parcel_mission(mission_id: String = "") -> Dictionary:
	if not can_unlock_poste_career():
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"Appalto Poste Bloccato",
				"Completa prima il TO-Drone MK1 (7/7) al Lab Droni di Borgo Po!",
				"warning"
			)
		return {}
	if not active_poste_parcel.is_empty():
		return active_poste_parcel
	var chosen: Dictionary = POSTE_PARCEL_MISSIONS[completed_poste_parcels % POSTE_PARCEL_MISSIONS.size()]
	if mission_id != "":
		for m in POSTE_PARCEL_MISSIONS:
			if str(m["id"]) == mission_id:
				chosen = m
				break
	var stops: Array = chosen.get("stops", []).duplicate(true)
	if stops.is_empty():
		return {}
	active_poste_parcel = {
		"id": str(chosen["id"]),
		"title": str(chosen["title"]),
		"eur": float(chosen.get("eur", 460.0)),
		"rc": int(chosen.get("rc", 10)),
		"sp": int(chosen.get("sp", 6)),
		"rep": int(chosen.get("rep", 12)),
		"stops": stops,
		"stop_idx": 0,
		"time_left": 180.0
	}
	var first_stop: Dictionary = stops[0]
	var pos0: Vector3 = first_stop.get("pos", Vector3.ZERO)
	if is_instance_valid(GameManager):
		GameManager.set_waypoint("poste_parcel", "📦 Tap. 1/%d: %s" % [stops.size(), str(first_stop["name"])], pos0)
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_click()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"📦 Contratto Poste: " + str(chosen["title"]),
			"Raggiungi le %d tappe in città entro 180s (Tappa 1: %s)!" % [stops.size(), str(first_stop["name"])],
			"info"
		)
	return active_poste_parcel

func _tick_poste_parcel(delta: float) -> void:
	if active_poste_parcel.is_empty() or delta <= 0.0:
		return
	var left: float = float(active_poste_parcel.get("time_left", 0.0)) - delta
	active_poste_parcel["time_left"] = left
	var stops: Array = active_poste_parcel.get("stops", [])
	var sidx: int = int(active_poste_parcel.get("stop_idx", 0))
	if sidx < stops.size() and is_instance_valid(GameManager.player_node):
		var st_def: Dictionary = stops[sidx]
		var target_pos: Vector3 = st_def.get("pos", Vector3.ZERO)
		var flat_d: float = Vector2(GameManager.player_node.global_position.x - target_pos.x, GameManager.player_node.global_position.z - target_pos.z).length()
		if flat_d <= 4.2:
			sidx += 1
			if sidx >= stops.size():
				complete_poste_parcel_mission()
				return
			active_poste_parcel["stop_idx"] = sidx
			var nxt: Dictionary = stops[sidx]
			var nxt_pos: Vector3 = nxt.get("pos", Vector3.ZERO)
			if is_instance_valid(GameManager):
				GameManager.set_waypoint("poste_parcel", "📦 Tap. %d/%d: %s" % [sidx + 1, stops.size(), str(nxt["name"])], nxt_pos)
			if is_instance_valid(SoundManager):
				SoundManager.play_ui_success()
			if is_instance_valid(EventBus):
				EventBus.tech_ops_updated.emit()
				EventBus.notification_posted.emit(
					"📦 Tappa %d/%d Completata!" % [sidx, stops.size()],
					"Prossima fermata: %s (%ds rimasti)" % [str(nxt["name"]), int(ceilf(left))],
					"success"
				)
			return
	if left <= 0.0:
		var failed_title := str(active_poste_parcel.get("title", "Consegna Poste"))
		active_poste_parcel.clear()
		if is_instance_valid(GameManager):
			GameManager.clear_waypoint()
		if is_instance_valid(EventBus):
			EventBus.tech_ops_updated.emit()
			EventBus.notification_posted.emit("Giro Pacchi Scaduto", "Consegna multi-tappa '%s' scaduta." % failed_title, "warning")

func complete_poste_parcel_mission() -> Dictionary:
	if active_poste_parcel.is_empty():
		return {"ok": false}
	var mtitle := str(active_poste_parcel.get("title", "Poste Nord"))
	var eur: float = float(active_poste_parcel.get("eur", 460.0)) * get_poste_route_payout_mult()
	var rc: int = int(active_poste_parcel.get("rc", 10))
	var sp: int = int(active_poste_parcel.get("sp", 6))
	var rep: int = int(active_poste_parcel.get("rep", 12))
	active_poste_parcel.clear()
	completed_poste_parcels += 1
	EconomyManager.earn(eur, "Appalto Giro Pacchi Poste: " + mtitle)
	add_research_credits(rc, "Logistica Multi-Tappa Poste Nord")
	if sp > 0:
		add_science_points(sp, "Telemetria Flotta EV Poste Nord")
	GameManager.reputation_points += rep
	if is_instance_valid(GameManager):
		GameManager.clear_waypoint()
	if is_instance_valid(SoundManager):
		SoundManager.play_cash_register()
	if is_instance_valid(EventBus):
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"📮 Giro Pacchi Completato!",
			"%s: +€ %0.0f · +%d RC · +%d SP · Contratto EV (+€%d/g)!" % [mtitle, eur, rc, sp, mini(6, completed_poste_parcels) * 35],
			"success"
		)
	SaveManager.request_auto_save()
	return {"ok": true, "eur": eur, "rc": rc, "sp": sp}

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
		Vector3(-42.6, 0.9, 30.8),
		Vector3(-37.6, 0.9, -8.8),
		Vector3(73.2, 0.9, 34.4),
		Vector3(70.5, 0.9, 11.8),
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

func can_unlock_campus_career() -> bool:
	return drone_built

func hold_campus_lecture(aula_id: int, invention_id: String = "inv_webforge") -> Dictionary:
	if not can_unlock_campus_career():
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"Campus Einaudi Bloccato",
				"Completa prima il TO-Drone MK1 al Lab Droni di Borgo Po per avviare lezioni e ottenere 🧪 Punti Scienza!",
				"warning"
			)
		return {"ok": false, "reason": "drone_required"}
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
	if not can_unlock_campus_career():
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Campus Bloccato", "Completa prima il TO-Drone MK1 per accedere agli appelli al Campus Einaudi!", "info")
		return false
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

# ==============================================================================
# v2.1: RICAMBI NPC, CANTIERI A TEMPO (3-6H), GRANO OGR, PIZZERIA D'ASPORTO & STAFF ESTERNO
# ==============================================================================

func has_part(part_id: String) -> bool:
	return part_id in collected_parts

func can_unlock_takeaway_and_farm() -> bool:
	return drone_built

func can_offer_part(part_id: String) -> bool:
	if not FIELD_PARTS.has(part_id) or has_part(part_id):
		return false
	match part_id:
		"part_lidar_lens", "part_carbon_props":
			return drone_built and not drone_heavy_upgraded and not is_timed_project_active("proj_drone_heavy")
		"part_titanium_gears":
			var need_turbo: bool = is_robot_built(1) and not is_timed_project_completed("proj_robot_turbo") and not is_timed_project_active("proj_robot_turbo")
			var need_harv: bool = drone_built and not wheat_harvester_built and not is_timed_project_active("proj_harvester")
			return need_turbo or need_harv
		"part_agro_sensor":
			return drone_built and not wheat_harvester_built and not is_timed_project_active("proj_harvester")
		"part_servo_controller":
			return drone_built and wheat_harvester_built and not drone_wheat_route_built and not is_timed_project_active("proj_drone_wheat")
		"part_pos_modem":
			return drone_built and takeaway_owned and not takeaway_app_done and not is_timed_project_active("proj_takeaway_app")
	return false

func collect_part(part_id: String, source_label: String = "") -> bool:
	if not FIELD_PARTS.has(part_id) or (part_id in collected_parts):
		return false
	collected_parts.append(part_id)
	var pdef: Dictionary = FIELD_PARTS[part_id]
	var pname := str(pdef.get("title", part_id))
	var src := source_label if source_label != "" else str(pdef.get("npc", "Torino"))
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.timed_jobs_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"🔧 Ricambio Ritirato: " + pname,
			"Recuperato presso %s (%d/%d ricambi speciali)." % [src, collected_parts.size(), FIELD_PARTS_ORDER.size()],
			"success"
		)
	SaveManager.request_auto_save()
	return true

func is_timed_project_completed(proj_id: String) -> bool:
	return proj_id in completed_timed_jobs

func is_timed_project_active(proj_id: String) -> bool:
	return active_timed_jobs.has(proj_id)

func can_start_timed_project(proj_id: String) -> Dictionary:
	if not TIMED_PROJECTS.has(proj_id):
		return {"allowed": false, "reason": "Progetto sconosciuto."}
	if is_timed_project_completed(proj_id):
		return {"allowed": false, "reason": "Progetto già completato!"}
	if is_timed_project_active(proj_id):
		var rem := int(active_timed_jobs[proj_id].get("remaining_mins", 0))
		return {"allowed": false, "reason": "Già in corso: %d min rimanenti (%0.1fh)." % [rem, float(rem) / 60.0]}
	var pdef: Dictionary = TIMED_PROJECTS[proj_id]
	if proj_id == "proj_harvester":
		if not can_unlock_takeaway_and_farm():
			return {"allowed": false, "reason": "Completa prima il TO-Drone MK1 al Lab Droni per sbloccare il Campo Grano OGR."}
		if wheat_harvester_built:
			return {"allowed": false, "reason": "Trebbiatrice già costruita."}
	if proj_id == "proj_drone_wheat":
		if drone_wheat_route_built:
			return {"allowed": false, "reason": "Rotta Drone già attiva."}
		if not wheat_harvester_built:
			return {"allowed": false, "reason": "Costruisci prima la Trebbiatrice Grano al campo."}
		if not drone_built:
			return {"allowed": false, "reason": "Assembla prima il TO-Drone MK1 al Lab Droni."}
		if not is_drone_held():
			return {"allowed": false, "reason": "Devi avere il TO-Drone MK1 in mano ([3]) davanti al Campo Grano!"}
	if proj_id == "proj_drone_heavy" and not drone_built:
		return {"allowed": false, "reason": "Assembla prima il TO-Drone MK1 al Lab Droni."}
	if proj_id == "proj_robot_turbo" and not is_robot_built(1) and not is_robot_built(2):
		return {"allowed": false, "reason": "Costruisci prima almeno un Mining Robot alla Miniera Alpina."}
	if proj_id in ["proj_takeaway_web", "proj_takeaway_app", "proj_takeaway_radio"] and not takeaway_owned:
		return {"allowed": false, "reason": "Acquista prima la Pizzeria d'Asporto Oltre-Po (€ 20.000)."}

	var missing_parts: Array[String] = []
	for rp in pdef.get("req_parts", []):
		var rps := str(rp)
		if not has_part(rps):
			var fp: Dictionary = FIELD_PARTS.get(rps, {})
			missing_parts.append("%s (da %s)" % [str(fp.get("title", rps)), str(fp.get("npc", "Torino"))])
	if not missing_parts.is_empty():
		return {"allowed": false, "reason": "Devi prima ritirare: " + ", ".join(missing_parts)}

	var req_rc := int(pdef.get("cost_rc", 0))
	if research_credits < req_rc:
		return {"allowed": false, "reason": "Servono %d 🔬 Crediti di Ricerca (hai %d RC)." % [req_rc, research_credits]}
	var req_eur := float(pdef.get("cost_eur", 0.0))
	if not EconomyManager.can_afford(req_eur):
		return {"allowed": false, "reason": "Fondi insufficienti: servono € %0.2f." % req_eur}
	var req_mats: Dictionary = pdef.get("materials", {})
	if not req_mats.is_empty() and not has_stored_materials(req_mats):
		return {"allowed": false, "reason": "Materiali insufficienti nel magazzino Miniera Alpina."}
	return {"allowed": true, "reason": ""}

func start_timed_project(proj_id: String) -> bool:
	if TIMED_PROJECTS.has(proj_id) and not is_timed_project_completed(proj_id):
		tracked_sub_project = proj_id
	var chk := can_start_timed_project(proj_id)
	if not bool(chk.get("allowed", false)):
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.tech_ops_updated.emit()
			EventBus.notification_posted.emit("Cantiere Non Avviabile", str(chk.get("reason", "")), "warning")
		return false

	var pdef: Dictionary = TIMED_PROJECTS[proj_id]
	var req_eur := float(pdef.get("cost_eur", 0.0))
	var req_rc := int(pdef.get("cost_rc", 0))
	var req_mats: Dictionary = pdef.get("materials", {})
	if req_eur > 0.0 and not EconomyManager.spend(req_eur, "Avvio Cantiere: " + str(pdef["title"])):
		return false
	if req_rc > 0:
		research_credits -= req_rc
		if is_instance_valid(EventBus):
			EventBus.research_credits_changed.emit(research_credits, -req_rc, str(pdef["title"]))
	if not req_mats.is_empty():
		consume_stored_materials(req_mats)
	for rp in pdef.get("req_parts", []):
		collected_parts.erase(str(rp))

	var dur := maxi(60, int(pdef.get("duration_mins", 180)))
	active_timed_jobs[proj_id] = {
		"id": proj_id,
		"title": str(pdef["title"]),
		"remaining_mins": dur,
		"total_mins": dur
	}
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.timed_jobs_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"⏳ Cantiere Avviato (%0.1fh)" % (float(dur) / 60.0),
			"%s richiederà %d minuti di gioco (~%0.1fh). Continua pure le tue attività!" % [str(pdef["title"]), dur, float(dur) / 60.0],
			"info"
		)
	SaveManager.request_auto_save()
	return true

func _tick_timed_jobs(minutes: int) -> void:
	if minutes <= 0 or active_timed_jobs.is_empty():
		return
	var done_ids: Array[String] = []
	for pid in active_timed_jobs.keys():
		var job: Dictionary = active_timed_jobs[pid]
		var rem := int(job.get("remaining_mins", 0)) - minutes
		if rem <= 0:
			done_ids.append(str(pid))
		else:
			job["remaining_mins"] = rem
			active_timed_jobs[pid] = job
	for pid in done_ids:
		_complete_timed_project(pid)
	if not done_ids.is_empty() and is_instance_valid(EventBus):
		EventBus.timed_jobs_updated.emit()
		EventBus.tech_ops_updated.emit()

func _complete_timed_project(proj_id: String) -> void:
	var job: Dictionary = active_timed_jobs.get(proj_id, {})
	active_timed_jobs.erase(proj_id)
	if not (proj_id in completed_timed_jobs):
		completed_timed_jobs.append(proj_id)
	if tracked_sub_project == proj_id:
		tracked_sub_project = ""

	var title := str(job.get("title", TIMED_PROJECTS.get(proj_id, {}).get("title", proj_id)))
	match proj_id:
		"proj_harvester":
			wheat_harvester_built = true
			GameManager.reputation_points += 12
		"proj_drone_wheat":
			drone_wheat_route_built = true
			GameManager.reputation_points += 16
		"proj_takeaway_web":
			takeaway_website_done = true
			GameManager.reputation_points += 8
		"proj_takeaway_app":
			takeaway_app_done = true
			GameManager.reputation_points += 12
		"proj_takeaway_radio":
			takeaway_radio_done = true
			GameManager.reputation_points += 10
		"proj_drone_heavy":
			drone_heavy_upgraded = true
			GameManager.reputation_points += 12
		"proj_robot_turbo":
			for slot in [1, 2]:
				if is_robot_built(slot):
					var r: Dictionary = robots[slot]
					r["level"] = mini(3, int(r.get("level", 1)) + 1)
					r["hopper_cap"] = int(r.get("hopper_cap", 18)) + 10
					r["condition"] = 100.0
					r["jammed"] = false
			GameManager.reputation_points += 10

	if is_instance_valid(SoundManager):
		SoundManager.play_cash_register()
	if is_instance_valid(EventBus):
		EventBus.wheat_farm_updated.emit()
		EventBus.takeaway_updated.emit()
		EventBus.timed_jobs_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit("✔ Lavoro Completato!", title + " è ora attivo e operativo!", "success")
		EventBus.operational_alert.emit("job_done_" + proj_id, "Cantiere Terminato", title + " completato!", "success")
	SaveManager.request_auto_save()

func get_timed_jobs_list() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for pid in TIMED_PROJECTS_ORDER:
		var pdef: Dictionary = TIMED_PROJECTS[pid]
		var act: Dictionary = active_timed_jobs.get(pid, {})
		var rem := int(act.get("remaining_mins", 0)) if not act.is_empty() else 0
		var tot := int(act.get("total_mins", pdef.get("duration_mins", 180)))
		out.append({
			"id": pid,
			"title": str(pdef["title"]),
			"done": is_timed_project_completed(pid),
			"active": is_timed_project_active(pid),
			"remaining_mins": rem,
			"total_mins": tot,
			"progress": (float(tot - rem) / float(maxi(1, tot))) if is_timed_project_active(pid) else (1.0 if is_timed_project_completed(pid) else 0.0)
		})
	return out

# --- Campo Grano dietro Mercato OGR ---

func harvest_wheat_manual(chunk: int = 25) -> Dictionary:
	if not can_unlock_takeaway_and_farm():
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Campo Grano Bloccato", "Completa prima il TO-Drone MK1 al Lab Droni di Borgo Po per accedere al Campo Grano OGR!", "warning")
		return {"ok": false, "gained": 0}
	if not has_scythe:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Serve la Falce", "Raccogli prima la Falce [2] dalla rastrelliera del Campo Grano!", "warning")
		return {"ok": false, "gained": 0}
	if carried_grain >= CARRIED_GRAIN_MAX:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Sacco Grano Pieno", "Hai già %d/%d unità di grano/farina: portalo alla Pizzeria d'Asporto Oltre-Po!" % [carried_grain, CARRIED_GRAIN_MAX], "warning")
		return {"ok": false, "gained": 0}
	var avail := int(floor(wheat_ready))
	if avail < 5:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_click()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Spighe in Crescita", "Il grano ricresce continuamente (100/24h). Attualmente maturo: %.0f/100." % wheat_ready, "info")
		return {"ok": false, "gained": 0}
	var take := mini(avail, mini(chunk, CARRIED_GRAIN_MAX - carried_grain))
	wheat_ready = maxf(0.0, wheat_ready - float(take))
	carried_grain += take
	if is_instance_valid(NeedsManager):
		NeedsManager.apply_effects(0.0, -2.0)
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.wheat_farm_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"🌾 Mietuto +%d Grano!" % take,
			"Sacco farina trasportato: %d/%d · Spighe residue al campo: %.0f/100." % [carried_grain, CARRIED_GRAIN_MAX, wheat_ready],
			"success"
		)
	SaveManager.request_auto_save()
	return {"ok": true, "gained": take, "carried": carried_grain}

func collect_grain_from_silo(chunk: int = 80) -> int:
	var avail := int(floor(field_silo_grain))
	if avail <= 0 or carried_grain >= CARRIED_GRAIN_MAX:
		return 0
	var take := mini(avail, mini(chunk, CARRIED_GRAIN_MAX - carried_grain))
	field_silo_grain = maxf(0.0, field_silo_grain - float(take))
	carried_grain += take
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.wheat_farm_updated.emit()
		EventBus.tech_ops_updated.emit()
	return take

func deliver_grain_to_takeaway() -> Dictionary:
	if not takeaway_owned:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Pizzeria Non Ancora Tua", "Acquista prima la Pizzeria d'Asporto Oltre-Po (€ 20.000)!", "warning")
		return {"ok": false, "delivered": 0}
	if carried_grain <= 0:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_click()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Nessuna Farina Trasportata", "Vai al Campo Grano dietro il Mercato OGR e mieti con la Falce [2]!", "info")
		return {"ok": false, "delivered": 0}
	var room := int(floor(TAKEAWAY_GRAIN_MAX - takeaway_grain))
	if room <= 0:
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Deposito Pizzeria Pieno", "Capacità massima raggiunta (%0.0f/500)!" % takeaway_grain, "info")
		return {"ok": false, "delivered": 0}
	var deliv := mini(carried_grain, room)
	carried_grain -= deliv
	takeaway_grain = minf(TAKEAWAY_GRAIN_MAX, takeaway_grain + float(deliv))
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.wheat_farm_updated.emit()
		EventBus.takeaway_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"🍕 Farina Consegnata (+%d)!" % deliv,
			"Stock Pizzeria d'Asporto: %.0f / %.0f (consumo 80/giorno)." % [takeaway_grain, TAKEAWAY_GRAIN_MAX],
			"success"
		)
	_sync_operational_alerts()
	SaveManager.request_auto_save()
	return {"ok": true, "delivered": deliv, "takeaway_grain": takeaway_grain}

func _tick_wheat_farm(minutes: int) -> void:
	if minutes <= 0:
		return
	var agro_mult := 1.25 if (is_external_staff_hired("agro_pietro") and not is_external_staff_on_strike("agro_pietro")) else 1.0
	var max_field := 100.0 if agro_mult <= 1.0 else 125.0
	var growth_per_min := (WHEAT_YIELD_PER_DAY * agro_mult) / 1440.0
	wheat_ready = minf(max_field, wheat_ready + growth_per_min * float(minutes))

	if wheat_harvester_built and wheat_ready >= 1.0 and field_silo_grain < WHEAT_SILO_MAX:
		var harvest_amt := minf(wheat_ready, WHEAT_SILO_MAX - field_silo_grain)
		wheat_ready -= harvest_amt
		field_silo_grain = minf(WHEAT_SILO_MAX, field_silo_grain + harvest_amt)

	if drone_wheat_route_built and takeaway_owned and field_silo_grain >= 0.5 and takeaway_grain < TAKEAWAY_GRAIN_MAX:
		var flow := minf(field_silo_grain, minf(float(minutes) * (2.5 / 60.0) * 60.0, TAKEAWAY_GRAIN_MAX - takeaway_grain))
		field_silo_grain -= flow
		takeaway_grain = minf(TAKEAWAY_GRAIN_MAX, takeaway_grain + flow)

# --- Pizzeria d'Asporto (€ 20.000), Mario/Lorenzo, Fama (0..200), Cartelloni & Staff Esterno ---

func buy_takeaway_pizzeria() -> bool:
	if not can_unlock_takeaway_and_farm():
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"Investimento Pizzeria Bloccato",
				"Completa prima il TO-Drone MK1 (7/7) al Lab Droni di Borgo Po per sbloccare l'acquisto della Pizzeria d'Asporto!",
				"warning"
			)
		return false
	if takeaway_owned:
		return false
	if not EconomyManager.can_afford(TAKEAWAY_PURCHASE_PRICE):
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"Fondi Insufficienti (€ 20.000)",
				"La Pizzeria d'Asporto Oltre-Po costa € 20.000,00 (saldo attuale: € %0.2f)." % EconomyManager.balance,
				"warning"
			)
		return false
	EconomyManager.spend(TAKEAWAY_PURCHASE_PRICE, "Acquisto Locale Pizzeria d'Asporto Oltre-Po")
	takeaway_owned = true
	takeaway_grain = maxf(takeaway_grain, 40.0) # Piccola scorta iniziale d'avvio
	GameManager.reputation_points += 25
	if is_instance_valid(SoundManager):
		SoundManager.play_cash_register()
	if is_instance_valid(EventBus):
		EventBus.takeaway_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"🍕 Pizzeria d'Asporto Acquistata (€ 20.000)!",
			"Assumi un Pizzaiolo (Lorenzo €24/h o Mario Esposito €45/h), porta farina dal Campo Grano OGR e promuovi per salire a Fama 200!",
			"success"
		)
	_sync_operational_alerts()
	SaveManager.request_auto_save()
	return true

func buy_and_eat_takeaway_pizza() -> bool:
	if not takeaway_owned:
		return false
	if is_pizzaiolo_on_strike():
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Forno Spento (Sciopero!)", "Salda prima gli arretrati del pizzaiolo nell'app Staff Esterno!", "warning")
		return false
	if takeaway_pizzaiolo_id == "":
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Nessun Pizzaiolo!", "Assumi prima Lorenzo o Mario Esposito in questa Pizzeria d'Asporto!", "warning")
		return false
	if takeaway_grain < 0.5:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Farina Esaurita!", "Porta prima grano/farina dal Campo OGR!", "warning")
		return false
	if not EconomyManager.can_afford(5.0):
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Fondi Insufficienti (€ 5,00)", "Servono € 5,00 per acquistare una pizza calda al banco.", "warning")
		return false
	EconomyManager.spend(5.0, "Pizza Calda (Pizzeria d'Asporto Oltre-Po)")
	takeaway_grain = maxf(0.0, takeaway_grain - 0.5)
	if is_instance_valid(NeedsManager):
		NeedsManager.apply_effects(38.0, 16.0)
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.takeaway_updated.emit()
		EventBus.notification_posted.emit("🍕 Pizza Sfornata al Momento!", "Buon appetito! +38 Fame · +16 Energia (€ 5,00).", "success")
	return true

func hire_takeaway_pizzaiolo(pid: String) -> bool:
	if not takeaway_owned or not TAKEAWAY_PIZZAIOLI.has(pid):
		return false
	if pid == "mario" and is_instance_valid(ContractManager) and not ContractManager.is_contract_completed("pizzeria_da_mario"):
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Mario Occupato", "Completa prima il contratto Sito Web di Mario alla vecchia Pizzeria Da Mario!", "warning")
		return false
	takeaway_pizzaiolo_id = pid
	var target_sid := "pizzaiolo_" + pid
	var other_sid := "pizzaiolo_lorenzo" if pid == "mario" else "pizzaiolo_mario"
	if external_staff.has(other_sid):
		external_staff[other_sid]["hired"] = false
		external_staff[other_sid]["unpaid_days"] = 0
		external_staff[other_sid]["on_strike"] = false
	var st := _get_or_create_ext_staff(target_sid)
	st["hired"] = true
	st["unpaid_days"] = 0
	st["on_strike"] = false
	external_staff[target_sid] = st
	var pdef: Dictionary = TAKEAWAY_PIZZAIOLI[pid]
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.takeaway_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"👨‍🍳 Pizzaiolo Assunto: " + str(pdef["name"]),
			"%s · Base € %0.0f/h in-game (scalata con Fama 0-200)." % [str(pdef["desc"]), float(pdef["hourly_rate"])],
			"success"
		)
	_sync_operational_alerts()
	SaveManager.request_auto_save()
	return true

func _get_or_create_ext_staff(staff_id: String) -> Dictionary:
	if external_staff.has(staff_id) and external_staff[staff_id] is Dictionary:
		return external_staff[staff_id]
	var st := {"id": staff_id, "hired": false, "unpaid_days": 0, "on_strike": false, "total_paid": 0.0}
	external_staff[staff_id] = st
	return st

func hire_external_staff(staff_id: String) -> bool:
	if not EXTERNAL_STAFF_DEFS.has(staff_id):
		return false
	var def: Dictionary = EXTERNAL_STAFF_DEFS[staff_id]
	if str(def.get("kind", "")) == "pizzaiolo":
		return hire_takeaway_pizzaiolo(str(def.get("code", "lorenzo")))
	if staff_id == "rider_marco" and not takeaway_app_done:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Serve App Asporto", "Sviluppa prima l'App Cibo d'Asporto per assumere il Rider con Scooter!", "warning")
		return false
	var st := _get_or_create_ext_staff(staff_id)
	st["hired"] = true
	st["unpaid_days"] = 0
	st["on_strike"] = false
	external_staff[staff_id] = st
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.takeaway_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit("Staff Esterno Assunto", "%s operativo (€ %0.0f/giorno)." % [str(def["name"]), float(def["wage"])], "success")
	_sync_operational_alerts()
	SaveManager.request_auto_save()
	return true

func fire_external_staff(staff_id: String) -> bool:
	if not external_staff.has(staff_id):
		return false
	external_staff[staff_id]["hired"] = false
	external_staff[staff_id]["on_strike"] = false
	if staff_id == "pizzaiolo_" + takeaway_pizzaiolo_id:
		takeaway_pizzaiolo_id = ""
	if is_instance_valid(EventBus):
		EventBus.takeaway_updated.emit()
		EventBus.tech_ops_updated.emit()
	_sync_operational_alerts()
	return true

func is_external_staff_hired(staff_id: String) -> bool:
	return external_staff.has(staff_id) and bool(external_staff[staff_id].get("hired", false))

func is_external_staff_on_strike(staff_id: String) -> bool:
	return is_external_staff_hired(staff_id) and bool(external_staff[staff_id].get("on_strike", false))

func is_pizzaiolo_on_strike() -> bool:
	if takeaway_pizzaiolo_id == "":
		return false
	return is_external_staff_on_strike("pizzaiolo_" + takeaway_pizzaiolo_id)

func pay_external_staff_arrear(staff_id: String) -> bool:
	if not is_external_staff_hired(staff_id):
		return false
	var def: Dictionary = EXTERNAL_STAFF_DEFS[staff_id]
	var st: Dictionary = external_staff[staff_id]
	var days_owed := maxi(1, int(st.get("unpaid_days", 0)))
	var total_owed := float(def.get("wage", 100.0)) * float(days_owed)
	if not EconomyManager.can_afford(total_owed):
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Fondi Insufficienti", "Servono € %0.2f per saldare %s." % [total_owed, str(def["name"])], "warning")
		return false
	EconomyManager.spend(total_owed, "Stipendio Staff Esterno: " + str(def["name"]))
	st["unpaid_days"] = 0
	st["on_strike"] = false
	st["total_paid"] = float(st.get("total_paid", 0.0)) + total_owed
	external_staff[staff_id] = st
	if is_instance_valid(SoundManager):
		SoundManager.play_cash_register()
	if is_instance_valid(EventBus):
		EventBus.takeaway_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit("Stipendio Saldato!", "%s è tornato pienamente operativo (+€ %0.0f versati)." % [str(def["name"]), total_owed], "success")
	_sync_operational_alerts()
	SaveManager.request_auto_save()
	return true

func pay_all_external_arrears() -> int:
	var paid_cnt := 0
	for sid in EXTERNAL_STAFF_DEFS.keys():
		if is_external_staff_hired(sid) and int(external_staff[sid].get("unpaid_days", 0)) > 0:
			if pay_external_staff_arrear(sid):
				paid_cnt += 1
	return paid_cnt

func get_external_staff_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for sid in ["pizzaiolo_lorenzo", "pizzaiolo_mario", "rider_marco", "agro_pietro"]:
		var def: Dictionary = EXTERNAL_STAFF_DEFS[sid]
		var st: Dictionary = _get_or_create_ext_staff(sid)
		rows.append({
			"id": sid,
			"name": str(def["name"]),
			"role": str(def["role"]),
			"wage": float(def["wage"]),
			"kind": str(def["kind"]),
			"hired": bool(st.get("hired", false)),
			"unpaid_days": int(st.get("unpaid_days", 0)),
			"on_strike": bool(st.get("on_strike", false)),
			"total_paid": float(st.get("total_paid", 0.0))
		})
	return rows

func get_active_billboard_count(day_override: int = -1) -> int:
	var cur_d := day_override if day_override >= 0 else (CalendarSystem.current_day if is_instance_valid(CalendarSystem) else 1)
	var cnt := 0
	for bid in BILLBOARD_IDS:
		var exp_d := int(billboard_expiry_days.get(bid, 0))
		if exp_d > cur_d:
			cnt += 1
	return cnt

func is_billboard_active(bb_id: String, day_override: int = -1) -> bool:
	var cur_d := day_override if day_override >= 0 else (CalendarSystem.current_day if is_instance_valid(CalendarSystem) else 1)
	return int(billboard_expiry_days.get(bb_id, 0)) > cur_d

func place_billboard(bb_id: String) -> bool:
	if not can_unlock_takeaway_and_farm():
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Cartelloni Non Ancora Disponibili", "Completa prima il TO-Drone MK1 al Lab Droni di Borgo Po!", "warning")
		return false
	if not (bb_id in BILLBOARD_IDS):
		return false
	if not EconomyManager.can_afford(POSTER_COST_EUR):
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit("Fondi Cartellone (€ 45)", "Servono € %0.0f per stampare e affiggere il cartellone." % POSTER_COST_EUR, "warning")
		return false
	EconomyManager.spend(POSTER_COST_EUR, "Affissione Cartellone Pizzeria (%s)" % bb_id)
	var cur_d := CalendarSystem.current_day if is_instance_valid(CalendarSystem) else 1
	billboard_expiry_days[bb_id] = cur_d + POSTER_DURATION_DAYS
	if is_instance_valid(NeedsManager):
		NeedsManager.apply_effects(0.0, -3.0)
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		EventBus.takeaway_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit(
			"📢 Cartellone Affisso (+5 Fama · 3 Giorni)!",
			"Fama Pizzeria attuale: %d/200 (scade Giorno %d)." % [get_takeaway_fame(), cur_d + POSTER_DURATION_DAYS],
			"success"
		)
	_sync_operational_alerts()
	SaveManager.request_auto_save()
	return true

func get_takeaway_fame_breakdown() -> Dictionary:
	var posters := get_active_billboard_count() * POSTER_FAME_BONUS
	var web := 20 if takeaway_website_done else 0
	var app := 30 if takeaway_app_done else 0
	var radio := 30 if takeaway_radio_done else 0
	var total := clampi(roundi(takeaway_base_fame + float(posters + web + app + radio)), 0, 200)
	return {
		"base": roundi(takeaway_base_fame),
		"posters": posters,
		"poster_count": get_active_billboard_count(),
		"website": web,
		"app": app,
		"radio": radio,
		"total": total,
		"mult": float(total) / 100.0
	}

func get_takeaway_fame() -> int:
	return int(get_takeaway_fame_breakdown()["total"])

func get_takeaway_hourly_rate() -> float:
	if not takeaway_owned or takeaway_pizzaiolo_id == "" or is_pizzaiolo_on_strike():
		return 0.0
	var pdef: Dictionary = TAKEAWAY_PIZZAIOLI.get(takeaway_pizzaiolo_id, {})
	var base := float(pdef.get("hourly_rate", 0.0))
	if takeaway_app_done and is_external_staff_hired("rider_marco") and not is_external_staff_on_strike("rider_marco"):
		base += 8.0
	return base

func get_takeaway_effective_hourly_income() -> float:
	var rate := get_takeaway_hourly_rate()
	if rate <= 0.0:
		return 0.0
	return snappedf(rate * (float(get_takeaway_fame()) / 100.0), 0.01)

func _tick_takeaway_minutes(minutes: int) -> void:
	if minutes <= 0 or not takeaway_owned:
		return
	_takeaway_minute_accum += minutes
	var changed := false
	while _takeaway_minute_accum >= 60:
		_takeaway_minute_accum -= 60
		if takeaway_pizzaiolo_id == "":
			continue
		if is_pizzaiolo_on_strike() or takeaway_grain < TAKEAWAY_GRAIN_PER_HOUR:
			takeaway_customers_unsatisfied += 1
			takeaway_base_fame = maxf(0.0, takeaway_base_fame - 4.0)
			changed = true
			continue
		takeaway_grain = maxf(0.0, takeaway_grain - TAKEAWAY_GRAIN_PER_HOUR)
		var eur := get_takeaway_effective_hourly_income()
		if eur > 0.0:
			EconomyManager.earn(eur, "Incasso Orario Pizzeria d'Asporto (Fama %d)" % get_takeaway_fame())
			total_takeaway_earned += eur
			takeaway_customers_served += 1
			if takeaway_base_fame < 100.0:
				takeaway_base_fame = minf(100.0, takeaway_base_fame + 1.0)
			changed = true
	if changed:
		_sync_operational_alerts()
		if is_instance_valid(EventBus):
			EventBus.takeaway_updated.emit()

func _process_daily_takeaway_and_staff(new_day: int) -> void:
	var expired_cnt := 0
	for bid in BILLBOARD_IDS:
		var exp_d := int(billboard_expiry_days.get(bid, 0))
		if exp_d > 0 and exp_d <= new_day:
			billboard_expiry_days.erase(bid)
			expired_cnt += 1
	if expired_cnt > 0 and is_instance_valid(EventBus):
		EventBus.notification_posted.emit(
			"📢 %d Cartellone/i Pizzeria Scaduti!" % expired_cnt,
			"La campagna cartelli dura 3 giorni: riaffiggili in città per recuperare +%d Fama cad.!" % POSTER_FAME_BONUS,
			"warning"
		)

	var ext_paid_today: float = 0.0
	var ext_paid_names: Array[String] = []
	for sid in EXTERNAL_STAFF_DEFS.keys():
		if not is_external_staff_hired(sid):
			continue
		var def: Dictionary = EXTERNAL_STAFF_DEFS[sid]
		var st: Dictionary = external_staff[sid]
		var wage := float(def.get("wage", 120.0))
		if int(st.get("unpaid_days", 0)) == 0 and EconomyManager.can_afford(wage):
			EconomyManager.spend(wage, "Stipendio Giornaliero %s (Giorno %d)" % [str(def["name"]), new_day])
			st["total_paid"] = float(st.get("total_paid", 0.0)) + wage
			ext_paid_today += wage
			ext_paid_names.append(str(def["name"]).split(" ")[0])
		else:
			st["unpaid_days"] = int(st.get("unpaid_days", 0)) + 1
			if int(st["unpaid_days"]) > 2:
				st["on_strike"] = true
				if is_instance_valid(EventBus):
					EventBus.notification_posted.emit(
						"✊ SCIOPERO: " + str(def["name"]),
						"Mancato pagamento stipendio da oltre 2 giorni! Salda dall'app 'Staff Est.' sullo Smartphone.",
						"error"
					)
		external_staff[sid] = st
	if ext_paid_today > 0.0 and is_instance_valid(EventBus):
		EventBus.notification_posted.emit(
			"💸 Paghe Staff Esterno (-€ %0.0f)" % ext_paid_today,
			"Addebitati € %0.2f per %s (Giorno %d)." % [ext_paid_today, ", ".join(ext_paid_names), new_day],
			"warning"
		)
	_sync_operational_alerts()
	if is_instance_valid(EventBus):
		EventBus.takeaway_updated.emit()
		EventBus.tech_ops_updated.emit()

func simulate_staff_unpaid_day(staff_id: String) -> int:
	if not is_external_staff_hired(staff_id):
		return 0
	var st: Dictionary = external_staff[staff_id]
	st["unpaid_days"] = int(st.get("unpaid_days", 0)) + 1
	if int(st["unpaid_days"]) > 2:
		st["on_strike"] = true
	external_staff[staff_id] = st
	_sync_operational_alerts()
	if is_instance_valid(EventBus):
		EventBus.takeaway_updated.emit()
		EventBus.tech_ops_updated.emit()
	return int(st["unpaid_days"])

func get_operational_alerts() -> Array[Dictionary]:
	var alerts: Array[Dictionary] = []
	if takeaway_owned:
		if takeaway_pizzaiolo_id == "":
			alerts.append({"id": "no_pizzaiolo", "severity": "warning", "title": "Pizzeria Senza Pizzaiolo", "detail": "Assumi Lorenzo (€160/g) o Mario Esposito (€400/g) dall'app Staff Est. o in sede!"})
		elif is_pizzaiolo_on_strike():
			alerts.append({"id": "staff_strike", "severity": "critical", "title": "Sciopero Pizzaiolo (>2gg senza paga!)", "detail": "La Fama sta scendendo! Salda gli arretrati nell'app 'Staff Esterno'."})
		if takeaway_grain <= 0.1:
			alerts.append({"id": "grain_empty", "severity": "critical", "title": "Farina Esaurita (0/500)!", "detail": "Clienti insoddisfatti: la Fama cala! Porta grano dal Campo OGR o attiva Drone Rotta."})
		elif takeaway_grain < 25.0:
			alerts.append({"id": "grain_low", "severity": "warning", "title": "Farina Quasi Finita (%.0f/500)" % takeaway_grain, "detail": "Consumo: 80/giorno. Rifornisci dal Campo Grano dietro Mercato OGR."})
		if get_active_billboard_count() == 0:
			alerts.append({"id": "posters_none", "severity": "info", "title": "Nessun Cartellone Attivo (0/4)", "detail": "I cartelloni danno +5 Fama ciascuno per 3 giorni nei 4 borghi."})
	for sid in EXTERNAL_STAFF_DEFS.keys():
		if is_external_staff_hired(sid) and not is_external_staff_on_strike(sid) and int(external_staff[sid].get("unpaid_days", 0)) > 0:
			var sname := str(EXTERNAL_STAFF_DEFS[sid]["name"])
			var ud := int(external_staff[sid]["unpaid_days"])
			alerts.append({"id": "unpaid_" + sid, "severity": "warning", "title": "Arretrato " + sname, "detail": "%d giorn%s non pagati (sciopero al 3° giorno!)." % [ud, "o" if ud == 1 else "i"]})
	if drone_built and (takeaway_owned or has_scythe) and wheat_ready >= 98.0 and not wheat_harvester_built:
		alerts.append({"id": "wheat_ripe", "severity": "info", "title": "Campo Grano Maturo (%.0f/100)" % wheat_ready, "detail": "Usa la Falce [2] dietro il Mercato OGR o costruisci la Trebbiatrice!"})
	return alerts

func _sync_operational_alerts() -> void:
	if not is_instance_valid(EventBus):
		return
	var cur := get_operational_alerts()
	var keys: Array[String] = []
	for al in cur:
		var aid := str(al["id"])
		keys.append(aid)
		if not (aid in _last_alert_keys):
			EventBus.operational_alert.emit(aid, str(al["title"]), str(al["detail"]), str(al["severity"]))
	_last_alert_keys = keys

# ==============================================================================
# v2.2: APP STORE TELEFONO, SMS GUIDATI NPC, SKILL CONSIGLIATA, CAPITOLI & BANCA
# ==============================================================================

func can_see_store_app(app_id: String) -> bool:
	for a in STORE_APP_CATALOG:
		if str(a["id"]) == app_id:
			var stg := str(a.get("unlock_stage", "base"))
			match stg:
				"base":
					return true
				"story_1":
					return is_instance_valid(ContractManager) and ContractManager.is_contract_completed("pizzeria_da_mario")
				"post_drone":
					return drone_built
				"takeaway_owned":
					return takeaway_owned
	return false

func is_phone_app_installed(app_id: String) -> bool:
	return (app_id in BASE_PHONE_APPS) or (app_id in installed_phone_apps)

func install_phone_app(app_id: String) -> bool:
	if is_phone_app_installed(app_id):
		return false
	if not can_see_store_app(app_id):
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_error()
		return false
	installed_phone_apps.append(app_id)
	if is_instance_valid(SoundManager):
		SoundManager.play_ui_success()
	if is_instance_valid(EventBus):
		var app_title := app_id.capitalize()
		for a in STORE_APP_CATALOG:
			if str(a["id"]) == app_id:
				app_title = str(a["title"])
				break
		EventBus.phone_app_installed.emit(app_id)
		EventBus.tech_ops_updated.emit()
		EventBus.notification_posted.emit("📲 App Installata!", app_title + " aggiunta alla Home del tuo TO-Phone!", "success")
	SaveManager.request_auto_save()
	return true

func get_store_app_catalog() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for a in STORE_APP_CATALOG:
		var aid := str(a["id"])
		var item := a.duplicate(true)
		item["unlocked"] = can_see_store_app(aid)
		item["installed"] = is_phone_app_installed(aid)
		out.append(item)
	return out

func get_phone_messages() -> Array[Dictionary]:
	if phone_messages.is_empty():
		evaluate_story_sms(false)
	return phone_messages

func get_unread_phone_messages_count() -> int:
	var cnt := 0
	for m in get_phone_messages():
		if not bool(m.get("read", false)):
			cnt += 1
	return cnt

func mark_phone_messages_read() -> void:
	var changed := false
	for m in phone_messages:
		if not bool(m.get("read", false)):
			m["read"] = true
			changed = true
	if changed and is_instance_valid(EventBus):
		EventBus.phone_messages_updated.emit()

func _push_story_sms(sms_id: String, sender: String, role: String, title: String, body: String, poi_id: String, notify_new: bool) -> void:
	if sms_id in triggered_story_sms:
		return
	triggered_story_sms.append(sms_id)
	var cur_d: int = CalendarSystem.current_day if is_instance_valid(CalendarSystem) else 1
	var cur_h: int = CalendarSystem.current_hour if is_instance_valid(CalendarSystem) else 9
	phone_messages.insert(0, {
		"id": sms_id,
		"sender": sender,
		"role": role,
		"title": title,
		"body": body,
		"day": cur_d,
		"hour": cur_h,
		"read": false,
		"poi_id": poi_id
	})
	if notify_new and is_instance_valid(EventBus):
		EventBus.phone_messages_updated.emit()
		EventBus.notification_posted.emit("💬 Nuovo SMS da " + sender, title, "contract")

func evaluate_story_sms(notify_new: bool = true) -> void:
	var p1_done: bool = is_instance_valid(ContractManager) and ContractManager.is_contract_completed("pizzeria_da_mario")
	var p2_done: bool = is_instance_valid(ContractManager) and ContractManager.is_contract_completed("caffe_san_carlo")
	var p3_done: bool = is_instance_valid(ContractManager) and ContractManager.is_contract_completed("elettronica_to")
	var bellini_done: bool = is_instance_valid(ContractManager) and (ContractManager.is_contract_completed("factory_bellini") or bool(ContractManager.factory_state.get("completed", false)))
	var tier: int = GameManager.company_tier if is_instance_valid(GameManager) else 1

	_push_story_sms("sms_mario_start", "Mario Esposito", "Pizzeria Da Mario", "Mi serve il sito web in Via Po!", "Ehi! Qui alla Pizzeria Da Mario in Piazza Sud siamo fermi senza sito web. Vieni a trovarmi e sviluppalo con WebForge!", "pizzeria_mario", notify_new)

	if p1_done and not p2_done:
		_push_story_sms("sms_elena_pos", "Elena", "Caffe San Carlo", "Cerco un Touch POS & scarica App Banca!", "Complimenti per la pizzeria di Mario! Passa al Caffe San Carlo per il Touch Web POS. Ps: nello Store del telefono trovi gia l'app Banca!", "caffe_san_carlo", notify_new)
	if p2_done and not p3_done:
		_push_story_sms("sms_davide_cloud", "Davide", "Elettronica TO", "Progetto Cloud Cluster + Server Rack!", "Ottimo lavoro con Elena! Vieni in negozio: ti affido la migrazione Cloud e ti vendo il Server Rack 19 per lo Studio!", "elettronica_to", notify_new)
	if p1_done and p2_done and p3_done and (tier >= 2 or GameManager.reputation_points >= 65) and not bellini_done:
		_push_story_sms("sms_bellini_factory", "Ing. Gianluca Bellini", "Officina Valdocco", "Maxi-Appalto Officina Bellini pronto!", "Sei arrivato al Tier 2! Vieni in Viale Est a Borgo Valdocco: perlustra 4 zone e installa Router Wi-Fi, Server e 2 PC per aprire le OGR!", "officina_bellini", notify_new)
	if bellini_done:
		_push_story_sms("sms_viale_ogr", "Ing. Andrea Viale", "OGR Tech Hub Torino", "Cancelli OGR aperti! Prossimo target: TO-Drone!", "Benvenuto alle OGR! Trovi i nuovi bandi Enterprise su TO-OS e la Miniera Alpina a Nord-Ovest (oltre Parco Valentino) per estrarre i metalli del Robot e del TO-Drone MK1!", "miniera_alpina", notify_new)
	if total_materials_delivered >= 6 and not is_robot_built(1):
		_push_story_sms("sms_robot_tech", "Ing. Dario Ferrero", "Miniera Alpina", "Sblocca Automazione Robot Lv.1 su TO-OS!", "Hai gia raffinato abbastanza materiali! Apri Conoscenza R&D su TO-OS, ricerca Automazione & Robotica Lv.1 e monta il Mining Robot MK1 qui in cava!", "miniera_alpina", notify_new)
	if is_robot_built(1) and not drone_built:
		_push_story_sms("sms_chiara_drone", "Dr.ssa Chiara Conti", "Lab Droni Torino", "Ti aspetto al Lab Droni di Borgo Po!", "Il Robot lavora per te in cava! Ricerca Avionica Droni Lv.1 su TO-OS e assembla passo passo il TO-Drone MK1 qui a Borgo Po!", "lab_droni", notify_new)
	if drone_built:
		_push_story_sms("sms_post_drone_unlock", "Prof.ssa Marchetti & Chiara", "Rettorato / Lab Droni", "Drone OK! Campus, Poste, Pizzeria & Grano Sbloccati!", "Straordinario! Collaudato il TO-Drone MK1 ora trovi nello Store del Telefono le app Campus Einaudi, Poste EV e Pizzeria €20k + Campo Grano OGR!", "campus_einaudi", notify_new)
	if drone_built and not takeaway_owned and is_instance_valid(EconomyManager) and EconomyManager.balance >= 18000.0:
		_push_story_sms("sms_mario_takeaway", "Mario Esposito", "Maestro Pizzaiolo", "Pronto per comprare la Pizzeria Oltre-Po?", "Vedo che sei quasi a € 20.000! La Pizzeria d'Asporto tra Campus e Mole e in vendita: se la compri posso trasferirmi la a €45/h!", "pizzeria_asporto", notify_new)
	if takeaway_owned and not wheat_harvester_built:
		_push_story_sms("sms_viale_wheat", "Ing. Andrea Viale", "OGR Agro Tech", "Automatizza il Campo Grano col tuo Drone!", "Prendi la Falce dietro il Mercato OGR per mietere grano, poi costruisci la Trebbiatrice e collegala col TO-Drone in mano [3]!", "campo_grano", notify_new)

	var chap := get_macro_chapter_info()
	var cidx := int(chap.get("chapter_idx", 1))
	if cidx != _last_chapter_idx and _last_chapter_idx > 0 and is_instance_valid(EventBus):
		EventBus.chapter_changed.emit(cidx, str(chap.get("title", "")))
	_last_chapter_idx = cidx

func get_recommended_skill_info() -> Dictionary:
	if current_map_id == 2:
		return {}
	var has_mario := is_instance_valid(ContractManager) and ContractManager.is_contract_completed("pizzeria_da_mario")
	var has_elena := is_instance_valid(ContractManager) and ContractManager.is_contract_completed("caffe_san_carlo")
	var has_davide := is_instance_valid(ContractManager) and ContractManager.is_contract_completed("elettronica_to")
	var ogr_open := is_post_ogr_unlocked()
	if not has_mario or not has_elena or not has_davide or not ogr_open:
		return {
			"source": "knowledge" if is_instance_valid(KnowledgeManager) and KnowledgeManager.is_unlocked() else "story",
			"id": "web_architecture" if (is_instance_valid(KnowledgeManager) and KnowledgeManager.is_unlocked()) else "",
			"title": "Architettura Web & Hardware Base",
			"icon": "🌐",
			"reason": "Completa prima i 3 contratti base (Mario, Elena, Davide) e l'Officina Bellini per sbloccare l'Albero R&D!",
			"cost_label": "Pre-R&D"
		}
	if not is_robot_built(1) and get_tech_rank("tech_automation") < 1:
		return {
			"source": "tech_ops",
			"id": "tech_automation",
			"title": "Automazione & Robotica Lv.1",
			"icon": "🤖",
			"reason": "Necessaria ORA per costruire il Mining Robot MK1 alla Miniera Alpina e automatizzare i metalli!",
			"cost_label": "12 🔬 RC"
		}
	if not drone_built and get_tech_rank("tech_extraction") < 1:
		return {
			"source": "tech_ops",
			"id": "tech_extraction",
			"title": "Estrazione & Raffinazione Lv.1",
			"icon": "⛏",
			"reason": "Sblocca subito Terre Rare e Compositi indispensabili per le 7 fasi del TO-Drone MK1!",
			"cost_label": "10 🔬 RC"
		}
	if not drone_built and get_tech_rank("tech_drone_avionics") < 1:
		return {
			"source": "tech_ops",
			"id": "tech_drone_avionics",
			"title": "Hardware & Avionica Droni Lv.1",
			"icon": "🚁",
			"reason": "Necessaria per brevettare il telaio al Lab Droni di Borgo Po e sbloccare Uni, Poste e Pizzeria!",
			"cost_label": "15 🔬 RC"
		}
	if not conveyor_installed and get_tech_rank("tech_automation") < 2:
		return {
			"source": "tech_ops",
			"id": "tech_automation",
			"title": "Automazione & Robotica Lv.2",
			"icon": "🤖",
			"reason": "Sblocca il Nastro Trasportatore automatico dai Robot verso la Raffineria Miniera (+RC automatici)!",
			"cost_label": "26 🔬 RC"
		}
	if is_instance_valid(KnowledgeManager) and KnowledgeManager.is_unlocked():
		if KnowledgeManager.get_rank("cloud_devops") < 2:
			return {
				"source": "knowledge",
				"id": "cloud_devops",
				"title": "Cloud, DevOps & Cluster",
				"icon": "☁",
				"reason": "Aumenta la rendita passiva del Server Rack (+10%/liv.) e apre contratti Enterprise/OGR ad alto budget!",
				"cost_label": "€ 420 / € 900"
			}
		if KnowledgeManager.get_rank("ai_automation") < 2:
			return {
				"source": "knowledge",
				"id": "ai_automation",
				"title": "AI & Automazione Industriale",
				"icon": "🤖",
				"reason": "Sblocca bandi B2B Edge GPU/AI (+12%/liv.) per scalare rapidamente verso € 20.000 (Pizzeria Oltre-Po)!",
				"cost_label": "€ 520 / € 1100"
			}
	return {
		"source": "tech_ops",
		"id": "tech_cloud_infra",
		"title": "Networking & Cloud Cluster",
		"icon": "☁",
		"reason": "Massimizza +45% rendita Server Rack e +30% compensi B2B Enterprise!",
		"cost_label": "14+ 🔬 RC"
	}

func is_skill_recommended(source: String, skill_id: String) -> bool:
	var rec: Dictionary = get_recommended_skill_info()
	return str(rec.get("source", "")) == source and str(rec.get("id", "")) == skill_id and skill_id != ""

func get_macro_chapter_info() -> Dictionary:
	if current_map_id == 2:
		return {
			"chapter_idx": 1,
			"total_chapters": 1,
			"title": "CITTÀ DIREZIONALE (MAPPA 2)",
			"step_text": get_city2_objective_text(),
			"progress": 1.0,
			"overall_progress": 1.0,
			"reward_hint": "Esplorazione libera · MotoShop GT & Benzinaio 7/11 attivi",
			"recommended_skill": {},
			"target_poi": "citta_scooter",
			"checklist": [
				{"label": "Nessun obiettivo richiesto in Città 2 per ora", "done": true},
				{"label": "Esplora Alloggio Alto, Ufficio, Garage, MotoShop, 7/11, Pizzeria, CM Trap, Campetto & Palestra", "done": true}
			]
		}
	var has_mario: bool = is_instance_valid(ContractManager) and ContractManager.is_contract_completed("pizzeria_da_mario")
	var has_hw: bool = is_instance_valid(GameManager) and not GameManager.studio_upgrades_installed.is_empty()
	var has_elena: bool = is_instance_valid(ContractManager) and ContractManager.is_contract_completed("caffe_san_carlo")
	var has_davide: bool = is_instance_valid(ContractManager) and ContractManager.is_contract_completed("elettronica_to")
	var tier: int = GameManager.company_tier if is_instance_valid(GameManager) else 1
	var bellini_done: bool = is_instance_valid(ContractManager) and (ContractManager.is_contract_completed("factory_bellini") or bool(ContractManager.factory_state.get("completed", false)))
	var ogr_open: bool = is_post_ogr_unlocked()
	var robot_built: bool = is_robot_built(1)
	var rec_skill: Dictionary = get_recommended_skill_info()

	var checklist: Array[Dictionary] = [
		{"label": "1. Primi 3 Contratti Via Po & Hardware", "done": has_mario and has_hw and has_elena and has_davide},
		{"label": "2. Appalto Officina Bellini (Valdocco)", "done": tier >= 2 and bellini_done},
		{"label": "3. Miniera Alpina & Mining Robot MK1", "done": ogr_open and robot_built},
		{"label": "4. Assembla & Collauda TO-Drone MK1", "done": drone_built},
		{"label": "5. Campus Einaudi Uni & Punti Scienza", "done": drone_built and campus_lectures_completed >= 1 and campus_exams_completed >= 1},
		{"label": "6. Furgone EV & Logistica Poste Nord", "done": drone_built and poste_van_built},
		{"label": "7. Pizzeria €20k, Campo Grano & Drone Rotta", "done": takeaway_owned and wheat_harvester_built and drone_wheat_route_built},
		{"label": "8. Impero TorinoTech (Dipartimenti & Tier 4)", "done": unlocked_departments.size() >= 3 and tier >= 4}
	]
	var done_cnt := 0
	for it in checklist:
		if bool(it["done"]):
			done_cnt += 1
	var overall: float = float(done_cnt) / float(checklist.size())
	var q_text: String = QuestManager.get_objective() if is_instance_valid(QuestManager) else get_post_ogr_objective_text()
	if q_text.find("\n") != -1:
		q_text = q_text.split("\n")[0]

	var ch_idx := 1
	var ch_title := "CAP. 1/8 · L'Inizio a Borgo San Carlo"
	var ch_prog := 0.0
	var poi := "pizzeria_mario"
	var rew := "Sblocca Tier 2 & App Store Banca"
	if not (has_mario and has_hw and has_elena and has_davide):
		ch_idx = 1
		ch_title = "CAP. 1/8 · I Primi 3 Clienti & Studio"
		var c1 := (1 if has_mario else 0) + (1 if has_hw else 0) + (1 if has_elena else 0) + (1 if has_davide else 0)
		ch_prog = float(c1) / 4.0
		poi = GameManager.get_recommended_quest_poi_id() if is_instance_valid(GameManager) else "pizzeria_mario"
		rew = "Tier 2 · Officina Bellini"
	elif tier < 2 or not bellini_done:
		ch_idx = 2
		ch_title = "CAP. 2/8 · Maxi-Appalto Officina Bellini"
		var fac: Dictionary = ContractManager.get_factory_progress_summary() if is_instance_valid(ContractManager) else {}
		ch_prog = 0.25 if tier < 2 else (0.35 + 0.15 * float(int(fac.get("pillars_done", 0))))
		poi = "officina_bellini"
		rew = "Apre Cancelli OGR Tech Hub & Miniera Alpina"
	elif not robot_built:
		ch_idx = 3
		ch_title = "CAP. 3/8 · OGR, Miniera Alpina & Robot MK1"
		ch_prog = clampf(float(total_materials_delivered) / 8.0, 0.1, 0.85)
		poi = "miniera_alpina"
		rew = "Automazione Estrattiva · R&D Robotica"
	elif not drone_built:
		ch_idx = 4
		ch_title = "CAP. 4/8 · Costruzione TO-Drone MK1"
		ch_prog = float(drone_assembly_step) / 7.0
		poi = "lab_droni"
		rew = "Sblocca Uni, Poste Nord EV, Pizzeria €20k & Grano!"
	elif campus_lectures_completed == 0 or campus_exams_completed == 0 or science_points < 25:
		ch_idx = 5
		ch_title = "CAP. 5/8 · Campus Universitario Einaudi"
		ch_prog = (0.45 if campus_lectures_completed > 0 else 0.0) + (0.45 if campus_exams_completed > 0 else 0.0)
		poi = "campus_einaudi"
		rew = "+🧪 Punti Scienza, Connessioni Uni & Tier 3"
	elif not poste_van_built:
		ch_idx = 6
		ch_title = "CAP. 6/8 · Poste Torino Nord & Furgone EV"
		ch_prog = float(poste_van_step) / 6.0
		poi = "ufficio_postale"
		rew = "Flotta EV (+€120/g) & Consegne Multi-Tappa"
	elif not takeaway_owned or not wheat_harvester_built or not drone_wheat_route_built:
		ch_idx = 7
		ch_title = "CAP. 7/8 · Pizzeria Oltre-Po & Filiera Grano"
		var s7 := (1 if takeaway_owned else 0) + (1 if takeaway_pizzaiolo_id != "" else 0) + (1 if wheat_harvester_built else 0) + (1 if drone_wheat_route_built else 0)
		ch_prog = float(s7) / 4.0
		poi = "pizzeria_asporto" if (not takeaway_owned or takeaway_pizzaiolo_id == "") else "campo_grano"
		rew = "Rendita Passiva €24-90/h & Rotta Drone Autonoma"
	else:
		ch_idx = 8
		ch_title = "CAP. 8/8 · Impero Tech Company & Torino Master"
		ch_prog = clampf((float(unlocked_departments.size()) / 3.0) * 0.6 + (0.4 if tier >= 4 else 0.0), 0.1, 1.0)
		poi = "incubatore_i3p"
		rew = "Massimo Livello Aziendale & Dipartimenti CEO"

	return {
		"chapter_idx": ch_idx,
		"total_chapters": 8,
		"title": ch_title,
		"step_text": q_text,
		"progress": ch_prog,
		"overall_progress": overall,
		"reward_hint": rew,
		"recommended_skill": rec_skill,
		"target_poi": poi,
		"checklist": checklist
	}

func get_external_staff_daily_cost() -> float:
	var tot: float = 0.0
	for sid in EXTERNAL_STAFF_DEFS.keys():
		if is_external_staff_hired(sid):
			tot += float(EXTERNAL_STAFF_DEFS[sid].get("wage", 0.0))
	return tot

func get_finance_breakdown() -> Dictionary:
	var bal: float = EconomyManager.balance if is_instance_valid(EconomyManager) else 0.0
	var income_rows: Array[Dictionary] = []
	var expense_rows: Array[Dictionary] = []
	var tot_in: float = 0.0
	var tot_out: float = 0.0

	if is_instance_valid(ServerRackManager) and (ServerRackManager.is_rack_unlocked or ("server_rack_upgrade" in GameManager.studio_upgrades_installed)):
		var r_eur: float = ServerRackManager.calculate_daily_hosting_revenue()
		if r_eur > 0.0:
			income_rows.append({"label": "Server Rack TO-OS", "daily_eur": r_eur, "detail": "Hosting Domini & Cloud ricorrente"})
			tot_in += r_eur

	if is_instance_valid(EmployeeManager):
		for emp in EmployeeManager.candidates:
			if bool(emp.get("hired", false)):
				var ename := str(emp.get("name", "Dipendente"))
				var sal := float(emp.get("daily_salary", 0.0))
				var rev := float(emp.get("daily_revenue", 0.0))
				var st_dict: Dictionary = EmployeeManager.employee_stats.get(str(emp["id"]), {})
				var done_cnt := int(st_dict.get("completed_count", 0))
				var emp_tot_rev := float(st_dict.get("total_revenue", 0.0))
				var net_base := rev - sal
				var sign_s := "+" if net_base >= 0.0 else "-"
				income_rows.append({
					"label": "Team · " + ename,
					"daily_eur": rev,
					"detail": "Fattura €%.0f/g - Stip. €%.0f/g = %s€%.0f/g netto (%d task = €%.0f)" % [rev, sal, sign_s, absf(net_base), done_cnt, emp_tot_rev]
				})
				tot_in += rev
				expense_rows.append({"label": "Stipendio · " + ename, "daily_eur": sal, "detail": str(emp.get("role", "Team Studio"))})
				tot_out += sal

	var dept_eur: float = calculate_departments_daily_revenue()
	if dept_eur > 0.0:
		income_rows.append({"label": "Dipartimenti Incubatore (%d/3)" % unlocked_departments.size(), "daily_eur": dept_eur, "detail": "+%d RC/g automatici" % calculate_departments_daily_rc()})
		tot_in += dept_eur

	var camp_eur: float = get_campus_daily_revenue()
	if camp_eur > 0.0:
		income_rows.append({"label": "Spin-Off Campus Einaudi", "daily_eur": camp_eur, "detail": "+%d SP/g · %d Conn." % [get_campus_daily_sp(), uni_connections]})
		tot_in += camp_eur

	var poste_eur: float = get_poste_daily_revenue()
	if poste_eur > 0.0:
		income_rows.append({"label": "Poste Torino Nord Flotta EV", "daily_eur": poste_eur, "detail": "Furgone EV + %d Gir%s Pacchi" % [completed_poste_parcels, "o" if completed_poste_parcels == 1 else "i"]})
		tot_in += poste_eur

	if takeaway_owned:
		var tk_hr: float = get_takeaway_effective_hourly_income()
		var tk_daily: float = tk_hr * 24.0
		var pizz_lbl := "Senza Pizzaiolo" if takeaway_pizzaiolo_id == "" else str(TAKEAWAY_PIZZAIOLI.get(takeaway_pizzaiolo_id, {}).get("name", ""))
		if is_pizzaiolo_on_strike():
			pizz_lbl += " (SCIOPERO!)"
		elif takeaway_grain < 1.0:
			pizz_lbl += " (Senza Farina!)"
		income_rows.append({
			"label": "Pizzeria d'Asporto (€%.2f/h)" % tk_hr,
			"daily_eur": tk_daily,
			"detail": "%s · Fama %d/200 · Tot €%.0f" % [pizz_lbl, get_takeaway_fame(), total_takeaway_earned]
		})
		tot_in += tk_daily

	if is_instance_valid(CalendarSystem):
		var overhead: float = CalendarSystem.get_daily_overhead_cost()
		expense_rows.append({"label": "Affitto, Luce & Fibra Studio", "daily_eur": overhead, "detail": "Spese fisse sede Borgo San Carlo"})
		tot_out += overhead

	for sid in EXTERNAL_STAFF_DEFS.keys():
		if is_external_staff_hired(sid):
			var def: Dictionary = EXTERNAL_STAFF_DEFS[sid]
			var wage: float = float(def.get("wage", 0.0))
			var st_s: String = "IN SCIOPERO" if is_external_staff_on_strike(sid) else "Regolare"
			expense_rows.append({"label": "Staff · " + str(def["name"]), "daily_eur": wage, "detail": "%s · %s" % [str(def["role"]), st_s]})
			tot_out += wage

	var ledger_recent: Array[Dictionary] = []
	if is_instance_valid(EconomyManager):
		var cnt_l := mini(10, EconomyManager.ledger.size())
		for li in range(cnt_l):
			ledger_recent.append(EconomyManager.ledger[li])

	return {
		"balance": bal,
		"income_rows": income_rows,
		"expense_rows": expense_rows,
		"total_daily_income": snappedf(tot_in, 0.01),
		"total_daily_expense": snappedf(tot_out, 0.01),
		"net_daily": snappedf(tot_in - tot_out, 0.01),
		"recent_ledger": ledger_recent
	}

func _reset_v21_state() -> void:
	equipped_tool = ""
	collected_parts.clear()
	active_timed_jobs.clear()
	completed_timed_jobs.clear()
	takeaway_owned = false
	takeaway_pizzaiolo_id = ""
	takeaway_grain = 0.0
	takeaway_base_fame = 100.0
	takeaway_website_done = false
	takeaway_app_done = false
	takeaway_radio_done = false
	billboard_expiry_days.clear()
	total_takeaway_earned = 0.0
	takeaway_customers_served = 0
	takeaway_customers_unsatisfied = 0
	_takeaway_minute_accum = 0
	external_staff.clear()
	has_scythe = false
	wheat_ready = 100.0
	carried_grain = 0
	wheat_harvester_built = false
	field_silo_grain = 0.0
	drone_wheat_route_built = false
	drone_heavy_upgraded = false
	_last_alert_keys.clear()
	installed_phone_apps = BASE_PHONE_APPS.duplicate()
	phone_messages.clear()
	triggered_story_sms.clear()
	active_poste_parcel.clear()
	completed_poste_parcels = 0
	_last_chapter_idx = 0
	unlocked_ogr_projects.clear()
	tracked_sub_project = ""
	current_map_id = 1
	scooter_fuel_liters = SCOOTER_FUEL_MAX_LITERS
	has_fuel_nozzle_in_hand = false
	is_refueling_scooter = false
	active_fuel_pump_id = ""
	unpaid_fuel_eur = 0.0
	unpaid_fuel_liters = 0.0
	fuel_payment_timer = 0.0
	fuel_fine_count = 0
	_fuel_alert_half_sent = false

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
	_reset_v21_state()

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
		"pickaxe_equipped": pickaxe_equipped,
		"equipped_tool": equipped_tool,
		"collected_parts": collected_parts.duplicate(),
		"active_timed_jobs": active_timed_jobs.duplicate(true),
		"completed_timed_jobs": completed_timed_jobs.duplicate(),
		"takeaway_owned": takeaway_owned,
		"takeaway_pizzaiolo_id": takeaway_pizzaiolo_id,
		"takeaway_grain": takeaway_grain,
		"takeaway_base_fame": takeaway_base_fame,
		"takeaway_website_done": takeaway_website_done,
		"takeaway_app_done": takeaway_app_done,
		"takeaway_radio_done": takeaway_radio_done,
		"billboard_expiry_days": billboard_expiry_days.duplicate(),
		"total_takeaway_earned": total_takeaway_earned,
		"takeaway_customers_served": takeaway_customers_served,
		"takeaway_customers_unsatisfied": takeaway_customers_unsatisfied,
		"external_staff": external_staff.duplicate(true),
		"has_scythe": has_scythe,
		"wheat_ready": wheat_ready,
		"carried_grain": carried_grain,
		"wheat_harvester_built": wheat_harvester_built,
		"field_silo_grain": field_silo_grain,
		"drone_wheat_route_built": drone_wheat_route_built,
		"drone_heavy_upgraded": drone_heavy_upgraded,
		"installed_phone_apps": installed_phone_apps.duplicate(),
		"phone_messages": phone_messages.duplicate(true),
		"triggered_story_sms": triggered_story_sms.duplicate(),
		"completed_poste_parcels": completed_poste_parcels,
		"unlocked_ogr_projects": unlocked_ogr_projects.duplicate(),
		"tracked_sub_project": tracked_sub_project,
		"current_map_id": current_map_id,
		"scooter_fuel_liters": scooter_fuel_liters,
		"unpaid_fuel_eur": unpaid_fuel_eur,
		"unpaid_fuel_liters": unpaid_fuel_liters,
		"fuel_payment_timer": fuel_payment_timer,
		"fuel_fine_count": fuel_fine_count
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
	has_scythe = bool(data.get("has_scythe", false))

	var saved_tool := str(data.get("equipped_tool", ""))
	if saved_tool == "" and bool(data.get("pickaxe_equipped", false)):
		saved_tool = "pickaxe"
	set_equipped_tool(saved_tool)

	collected_parts.clear()
	for cp in data.get("collected_parts", []):
		var cps := str(cp)
		if FIELD_PARTS.has(cps) and not (cps in collected_parts):
			collected_parts.append(cps)

	active_timed_jobs.clear()
	var atj = data.get("active_timed_jobs", {})
	if atj is Dictionary:
		for jk in atj:
			if atj[jk] is Dictionary:
				active_timed_jobs[str(jk)] = atj[jk].duplicate(true)

	completed_timed_jobs.clear()
	for cj in data.get("completed_timed_jobs", []):
		var cjs := str(cj)
		if TIMED_PROJECTS.has(cjs) and not (cjs in completed_timed_jobs):
			completed_timed_jobs.append(cjs)

	takeaway_owned = bool(data.get("takeaway_owned", false))
	takeaway_pizzaiolo_id = str(data.get("takeaway_pizzaiolo_id", ""))
	takeaway_grain = clampf(float(data.get("takeaway_grain", 0.0)), 0.0, TAKEAWAY_GRAIN_MAX)
	takeaway_base_fame = clampf(float(data.get("takeaway_base_fame", 100.0)), 0.0, 120.0)
	takeaway_website_done = bool(data.get("takeaway_website_done", false))
	takeaway_app_done = bool(data.get("takeaway_app_done", false))
	takeaway_radio_done = bool(data.get("takeaway_radio_done", false))

	billboard_expiry_days.clear()
	var bbd = data.get("billboard_expiry_days", {})
	if bbd is Dictionary:
		for bk in bbd:
			if str(bk) in BILLBOARD_IDS:
				billboard_expiry_days[str(bk)] = int(bbd[bk])

	total_takeaway_earned = maxf(0.0, float(data.get("total_takeaway_earned", 0.0)))
	takeaway_customers_served = maxi(0, int(data.get("takeaway_customers_served", 0)))
	takeaway_customers_unsatisfied = maxi(0, int(data.get("takeaway_customers_unsatisfied", 0)))

	external_staff.clear()
	var esd = data.get("external_staff", {})
	if esd is Dictionary:
		for sk in esd:
			if EXTERNAL_STAFF_DEFS.has(str(sk)) and esd[sk] is Dictionary:
				external_staff[str(sk)] = esd[sk].duplicate(true)

	wheat_ready = clampf(float(data.get("wheat_ready", 100.0)), 0.0, 140.0)
	carried_grain = clampi(int(data.get("carried_grain", 0)), 0, CARRIED_GRAIN_MAX)
	wheat_harvester_built = bool(data.get("wheat_harvester_built", false))
	field_silo_grain = clampf(float(data.get("field_silo_grain", 0.0)), 0.0, WHEAT_SILO_MAX)
	drone_wheat_route_built = bool(data.get("drone_wheat_route_built", false))
	drone_heavy_upgraded = bool(data.get("drone_heavy_upgraded", false))

	installed_phone_apps = BASE_PHONE_APPS.duplicate()
	var ipa = data.get("installed_phone_apps", [])
	if ipa is Array:
		for ap in ipa:
			var aps := str(ap)
			if aps != "" and not (aps in installed_phone_apps):
				installed_phone_apps.append(aps)

	phone_messages.clear()
	var pm = data.get("phone_messages", [])
	if pm is Array:
		for msg in pm:
			if msg is Dictionary:
				phone_messages.append(msg.duplicate(true))

	triggered_story_sms.clear()
	var tsms = data.get("triggered_story_sms", [])
	if tsms is Array:
		for sid in tsms:
			var sids := str(sid)
			if sids != "" and not (sids in triggered_story_sms):
				triggered_story_sms.append(sids)

	completed_poste_parcels = maxi(0, int(data.get("completed_poste_parcels", 0)))
	unlocked_ogr_projects.clear()
	var uop = data.get("unlocked_ogr_projects", [])
	if uop is Array:
		for pid in uop:
			var pids := str(pid)
			if OGR_PAVILION_PROJECTS.has(pids) and not (pids in unlocked_ogr_projects):
				unlocked_ogr_projects.append(pids)
	tracked_sub_project = str(data.get("tracked_sub_project", ""))
	current_map_id = clampi(int(data.get("current_map_id", 1)), 1, 2)
	scooter_fuel_liters = clampf(float(data.get("scooter_fuel_liters", SCOOTER_FUEL_MAX_LITERS)), 0.0, SCOOTER_FUEL_MAX_LITERS)
	unpaid_fuel_eur = maxf(0.0, float(data.get("unpaid_fuel_eur", 0.0)))
	unpaid_fuel_liters = maxf(0.0, float(data.get("unpaid_fuel_liters", 0.0)))
	fuel_payment_timer = maxf(0.0, float(data.get("fuel_payment_timer", 0.0)))
	fuel_fine_count = maxi(0, int(data.get("fuel_fine_count", 0)))
	has_fuel_nozzle_in_hand = false
	is_refueling_scooter = false
	active_fuel_pump_id = ""
	if phone_messages.is_empty():
		evaluate_story_sms(false)

	if is_instance_valid(EventBus):
		EventBus.materials_changed.emit()
		EventBus.campus_updated.emit()
		EventBus.takeaway_updated.emit()
		EventBus.wheat_farm_updated.emit()
		EventBus.timed_jobs_updated.emit()
		EventBus.tech_ops_updated.emit()
		EventBus.phone_messages_updated.emit()
		EventBus.vehicle_changed.emit(active_vehicle)
