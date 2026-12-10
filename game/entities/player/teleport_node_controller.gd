class_name TeleportNodeController
extends Node

## Manages placement, ordered slot storage (ready for multi-node expansion),
## consumption, and momentum-conserving teleportation for the Player.

signal node_placed(node_position: Vector2, active_count: int)
signal node_consumed(target_position: Vector2, active_count: int)
signal nodes_cleared
signal place_rejected_ungrounded
signal place_recharged

var config: TeleportNodeConfig = null
var node_container: Node = null
var is_place_charged: bool = true

var _nodes: Array[TeleportNode] = []
var _place_cooldown_timer: float = 0.0
var _teleport_cooldown_timer: float = 0.0
var _teleport_buffer_timer: float = 0.0


func tick_timers(delta: float) -> void:
	_place_cooldown_timer = maxf(0.0, _place_cooldown_timer - delta)
	_teleport_cooldown_timer = maxf(0.0, _teleport_cooldown_timer - delta)
	_teleport_buffer_timer = maxf(0.0, _teleport_buffer_timer - delta)


func buffer_teleport_request() -> void:
	var buffer_time: float = config.teleport_input_buffer if config != null else 0.1
	_teleport_buffer_timer = buffer_time


func has_buffered_teleport() -> bool:
	return _teleport_buffer_timer > 0.0


func get_active_node_count() -> int:
	_prune_invalid_nodes()
	return _nodes.size()


func get_active_node_positions() -> Array[Vector2]:
	_prune_invalid_nodes()
	var positions: Array[Vector2] = []
	for node: TeleportNode in _nodes:
		positions.append(node.global_position)
	return positions


func is_place_ready() -> bool:
	return is_place_charged or not _requires_ground_recharge()


func can_place_node() -> bool:
	return _place_cooldown_timer <= 0.0 and is_place_ready()


func can_teleport() -> bool:
	_prune_invalid_nodes()
	return not _nodes.is_empty() and _teleport_cooldown_timer <= 0.0


func notify_grounded() -> void:
	if not is_place_charged:
		is_place_charged = true
		place_recharged.emit()


func place_node(world_position: Vector2, detected_surface_normal: Vector2 = Vector2.ZERO) -> bool:
	if not is_place_ready():
		place_rejected_ungrounded.emit()
		return false
	if _place_cooldown_timer > 0.0:
		return false
	_prune_invalid_nodes()

	var max_slots: int = maxi(1, config.max_nodes if config != null else 1)
	if _nodes.size() >= max_slots:
		var oldest: TeleportNode = _nodes.pop_front()
		if is_instance_valid(oldest):
			oldest.queue_free()

	var new_node: TeleportNode = TeleportNode.new()
	new_node.name = "TeleportBeacon"
	new_node.global_position = world_position
	var show_normal: bool = config != null and config.experimental_surface_redirect
	new_node.surface_normal = detected_surface_normal if show_normal else Vector2.ZERO

	var host: Node = _resolve_container()
	if host != null:
		host.add_child(new_node)
		new_node.global_position = world_position
	_nodes.append(new_node)

	_place_cooldown_timer = config.place_cooldown if config != null else 0.04
	_teleport_cooldown_timer = config.teleport_cooldown if config != null else 0.05
	node_placed.emit(world_position, _nodes.size())
	return true


func consume_next_node() -> Dictionary:
	## Pops the next active node (LIFO for most recently placed anchor) and returns
	## `{ "valid": true, "position": Vector2, "surface_normal": Vector2 }`.
	if not can_teleport():
		return {"valid": false}

	var target_node: TeleportNode = _nodes.pop_back()
	var target_pos: Vector2 = target_node.global_position
	var normal: Vector2 = target_node.surface_normal
	if is_instance_valid(target_node):
		target_node.queue_free()

	if _requires_ground_recharge():
		is_place_charged = false

	_teleport_buffer_timer = 0.0
	_teleport_cooldown_timer = config.teleport_cooldown if config != null else 0.05
	node_consumed.emit(target_pos, _nodes.size())
	return {
		"valid": true,
		"position": target_pos,
		"surface_normal": normal,
	}


func compute_post_teleport_velocity(incoming_velocity: Vector2, surface_normal: Vector2) -> Vector2:
	## Baseline rule: strict raw `(vx, vy)` momentum conservation.
	## Optional Movement Gym experiment: redirect speed magnitude along surface_normal.
	if (
		config != null
		and config.experimental_surface_redirect
		and surface_normal != Vector2.ZERO
		and incoming_velocity.length() > 0.01
	):
		return surface_normal.normalized() * incoming_velocity.length()
	return incoming_velocity


func clear_all_nodes() -> void:
	for node: TeleportNode in _nodes:
		if is_instance_valid(node):
			node.queue_free()
	_nodes.clear()
	_teleport_buffer_timer = 0.0
	is_place_charged = true
	nodes_cleared.emit()


func _requires_ground_recharge() -> bool:
	return config != null and config.require_ground_recharge_after_teleport


func _resolve_container() -> Node:
	if node_container != null and is_instance_valid(node_container):
		return node_container
	var parent_node: Node = get_parent()
	if parent_node != null and parent_node.get_parent() != null:
		return parent_node.get_parent()
	return get_tree().current_scene if get_tree() != null else null


func _prune_invalid_nodes() -> void:
	var kept: Array[TeleportNode] = []
	for node: TeleportNode in _nodes:
		if is_instance_valid(node):
			kept.append(node)
	_nodes = kept
