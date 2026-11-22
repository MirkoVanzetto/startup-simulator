class_name DavideInteractable
extends Interactable3D
## DavideInteractable - Dialogue initiator for Davide (Hardware technician at Elettronica TO)

func _ready() -> void:
	super._ready()
	prompt_message = "[E] Parla con Davide (Elettronica TO)"

func _on_interact(_player: Node) -> void:
	# Notorietà: la prima chiacchierata con un cliente dà +1 reputazione
	VillageCharacters.play_interact(self)
	FameManager.register_talk("davide")
	var c = ContractManager.get_contract("elettronica_to")
	var status = c.get("status", "locked")
	
	var lines: Array = []
	var choices: Array = []
	
	if not ContractManager.is_contract_completed("caffe_san_carlo"):
		lines = [
			"Ehilà collega! Benvenuto da Elettronica TO.",
			"Abbiamo router Wi-Fi industriali, server Tower Xeon, workstation PC e firewall da installare ai tuoi clienti.",
			"Se vuoi commissioni sistemistiche serie, fatti conoscere nel quartiere: Elena al Caffè San Carlo cercava uno sviluppatore!"
		]
		choices = [
			{"text": "Acquista Componenti Hardware per Clienti (Router, Server, PC)", "action": "open_hardware_shop"},
			{"text": "Grazie Davide, tornerò quando avrò più esperienza!", "action": "close"}
		]
	else:
		match status:
			"available":
				lines = [
					"Ciao! Elena mi ha fatto vedere il Web POS che hai installato al bar, roba da professionisti veri!",
					"Ascolta, qui da Elettronica TO abbiamo un grosso problema: il nostro gestionale interno gira su un vecchio PC locale che si blocca ogni due giorni.",
					"Dobbiamo migrare tutto su architettura Cloud con backup automatico sul tuo rack server, catalogo live e API protette.",
					"Il budget approvato dalla direzione è di € 860,00 netti, più uno sconto permanente del 20% su tutti i nostri componenti hardware!",
					"Ti andrebbe di occuparti dell'infrastruttura?"
				]
				choices = [
					{"text": "Affare fatto Davide! Configuro subito la migrazione e i container su WebForge.", "action": "accept_tech_shop"},
					{"text": "Quali sono i requisiti di affidabilità per il Cloud?", "action": "details_tech_shop"},
					{"text": "Apri catalogo Componenti Hardware (Router, Server, PC)", "action": "open_hardware_shop"}
				]
			"in_progress":
				lines = [
					"Come va con la configurazione del backend e della sincronizzazione?",
					"Assicurati di includere il cluster database ridondato e il backup notturno sul tuo server rack.",
					"Apri WebForge sul tuo portatile per completare l'architettura!"
				]
				choices = [
					{"text": "Apri catalogo Componenti Hardware (Router, Server, PC)", "action": "open_hardware_shop"},
					{"text": "Ci sono quasi Davide, compilo subito la build sul laptop!", "action": "close"}
				]
			"built":
				lines = [
					"Vedo dai log di sistema che l'architettura cloud ha superato gli stress test!",
					"Inviami la consegna tramite la tua email su TO-OS per saldare la fattura da € 860."
				]
				choices = [
					{"text": "Apri catalogo Componenti Hardware (Router, Server, PC)", "action": "open_hardware_shop"},
					{"text": "Vado subito a inviare la release ufficiale!", "action": "close"}
				]
			"completed":
				lines = [
					"Sistema impeccabile! Zero downtime da quando siamo live e il catalogo si aggiorna in real-time!",
					"Hai il tuo sconto permanente del 20% su Router Wi-Fi, Server Xeon, PC Workstation e Firewall!",
					"Ho sentito dire che l'Officina Bellini a Borgo Valdocco (seguendo la strada a Est della Piazzetta) cerca proprio un tecnico bravo per rifare tutta l'infrastruttura!"
				]
				choices = [
					{"text": "Acquista Componenti Hardware (-20% Sconto Partner!)", "action": "open_hardware_shop"},
					{"text": "Ottima dritta Davide, passo presto da Borgo Valdocco!", "action": "close"}
				]
	if is_instance_valid(TechOpsManager) and not TechOpsManager.has_part("part_lidar_lens") and not TechOpsManager.drone_heavy_upgraded:
		choices.insert(0, {"text": "🔧 Ritira Ottica LiDAR Multistrato (ricambio Upgrade Droni Heavy-Lift)", "action": "pickup_part_part_lidar_lens"})
				
	EventBus.dialogue_started.emit("Davide (Tecnico Elettronica TO)", lines, choices)
