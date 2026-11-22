class_name TouretInteractable
extends Interactable3D
## TouretInteractable - Storica fontanella torinese ("Toret") con erogazione acqua e recupero +10 Energia.

@export var fountain_id: String = "toret"
@export var fountain_label: String = "Toret"
@export var energy_restore: float = 10.0
@export var cooldown_seconds: float = 15.0

var _cooldown_remaining: float = 0.0
var _last_displayed_sec: int = -1

func _ready() -> void:
	super._ready()
	prompt_message = get_prompt()

func _process(delta: float) -> void:
	if is_instance_valid(GameManager) and GameManager.current_state == GameManager.GameState.PAUSED:
		return
	if _cooldown_remaining > 0.0:
		_cooldown_remaining = maxf(0.0, _cooldown_remaining - maxf(delta, 0.0))
		var cur_sec := int(ceilf(_cooldown_remaining))
		if cur_sec != _last_displayed_sec:
			_last_displayed_sec = cur_sec
			_sync_live_prompt_if_targeted()

func get_cooldown_remaining() -> float:
	return _cooldown_remaining

func get_prompt() -> String:
	if not is_interactable:
		return ""
	if _cooldown_remaining > 0.0:
		return "%s · Acqua fresca tra %ds" % [fountain_label, int(ceilf(_cooldown_remaining))]
	if is_instance_valid(NeedsManager) and NeedsManager.get_energy() >= 99.9:
		return "[E] Bevi dal %s (Energia già al 100%%)" % fountain_label
	return "[E] Bevi dal %s (+%d Energia)" % [fountain_label, int(roundf(energy_restore))]

func _on_interact(_player: Node) -> void:
	if _cooldown_remaining > 0.0:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_click()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"Acqua in Ricarica",
				"Attendi ancora %ds prima di bere di nuovo da %s." % [int(ceilf(_cooldown_remaining)), fountain_label],
				"info"
			)
		return

	var energy_before := NeedsManager.get_energy() if is_instance_valid(NeedsManager) else 100.0
	if energy_before >= 99.9:
		if is_instance_valid(SoundManager):
			SoundManager.play_ui_click()
		if is_instance_valid(EventBus):
			EventBus.notification_posted.emit(
				"Energia già al Massimo",
				"Sei già al 100%% di energia! Torna al %s quando sarai più stanco." % fountain_label,
				"info"
			)
		return

	if is_instance_valid(NeedsManager):
		NeedsManager.apply_effects(0.0, energy_restore)
	var energy_after := NeedsManager.get_energy() if is_instance_valid(NeedsManager) else 100.0
	var gained := maxi(1, int(roundf(energy_after - energy_before)))

	_cooldown_remaining = cooldown_seconds
	_last_displayed_sec = int(ceilf(_cooldown_remaining))

	if is_instance_valid(SoundManager) and SoundManager.has_method("play_drink_water"):
		SoundManager.play_drink_water()

	if is_instance_valid(EventBus):
		EventBus.notification_posted.emit(
			"Acqua Fresca del Toret",
			"Hai bevuto dalla fontanella %s: +%d Energia!" % [fountain_label, gained],
			"success"
		)
	_sync_live_prompt_if_targeted()

func _sync_live_prompt_if_targeted() -> void:
	if is_instance_valid(EventBus) and is_instance_valid(GameManager) and is_instance_valid(GameManager.player_node):
		if GameManager.player_node.get("current_target") == self:
			EventBus.prompt_changed.emit(get_prompt())
