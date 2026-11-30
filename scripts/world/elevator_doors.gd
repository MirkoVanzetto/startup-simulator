extends Node3D
class_name ElevatorDoors

## Animates brushed-steel sliding elevator doors when the player approaches.
var door_l: Node3D = null
var door_r: Node3D = null
var slide_axis: Vector3 = Vector3.FORWARD
var open_dist: float = 0.46
var detect_radius: float = 2.8
var _base_l: Vector3 = Vector3.ZERO
var _base_r: Vector3 = Vector3.ZERO
var _open_t: float = 0.0


func setup(left_door: Node3D, right_door: Node3D, axis: Vector3, dist: float = 0.46) -> void:
	door_l = left_door
	door_r = right_door
	slide_axis = axis.normalized()
	open_dist = dist
	if door_l:
		_base_l = door_l.position
	if door_r:
		_base_r = door_r.position


func _process(delta: float) -> void:
	if not is_instance_valid(door_l) or not is_instance_valid(door_r):
		return
	var target_open := 0.0
	var gm := get_node_or_null("/root/GameManager")
	if gm != null and is_instance_valid(gm.get("player_node")):
		var p_node := gm.get("player_node") as Node3D
		if p_node and p_node.global_position.distance_to(global_position) < detect_radius:
			target_open = 1.0
	_open_t = move_toward(_open_t, target_open, delta * 2.6)
	var offset := slide_axis * (open_dist * _open_t)
	door_l.position = _base_l - offset
	door_r.position = _base_r + offset
