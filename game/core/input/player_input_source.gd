class_name PlayerInputSource
extends Node

## Abstracts player inputs across keyboard/gamepad, mouse (with switchable scheme),
## virtual touch buttons, and synthetic test inputs so gameplay never couples to UI.

enum MouseScheme {
	NODE_WARP,
	COMBAT_ATTACK,
}

var use_synthetic_input: bool = false
var mouse_scheme: MouseScheme = MouseScheme.NODE_WARP

var _virtual_left: bool = false
var _virtual_right: bool = false
var _virtual_jump_held: bool = false
var _virtual_jump_just_pressed: bool = false
var _virtual_jump_just_released: bool = false
var _virtual_place_just_pressed: bool = false
var _virtual_teleport_just_pressed: bool = false
var _virtual_melee_just_pressed: bool = false
var _virtual_ranged_just_pressed: bool = false
var _mouse_place_just_pressed: bool = false
var _mouse_teleport_just_pressed: bool = false
var _mouse_melee_just_pressed: bool = false
var _mouse_ranged_just_pressed: bool = false


func _unhandled_input(event: InputEvent) -> void:
	if use_synthetic_input:
		return
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.pressed:
			if mouse_scheme == MouseScheme.NODE_WARP:
				if mouse_event.button_index == MOUSE_BUTTON_LEFT:
					_mouse_place_just_pressed = true
				elif mouse_event.button_index == MOUSE_BUTTON_RIGHT:
					_mouse_teleport_just_pressed = true
			else:
				if mouse_event.button_index == MOUSE_BUTTON_LEFT:
					_mouse_melee_just_pressed = true
				elif mouse_event.button_index == MOUSE_BUTTON_RIGHT:
					_mouse_ranged_just_pressed = true


func get_move_axis() -> float:
	var virtual_axis: float = 0.0
	if _virtual_left:
		virtual_axis -= 1.0
	if _virtual_right:
		virtual_axis += 1.0
	if use_synthetic_input or virtual_axis != 0.0:
		return clampf(virtual_axis, -1.0, 1.0)
	return Input.get_axis(&"move_left", &"move_right")


func is_jump_pressed() -> bool:
	if use_synthetic_input:
		return _virtual_jump_held
	return _virtual_jump_held or Input.is_action_pressed(&"jump")


func is_jump_just_pressed() -> bool:
	if use_synthetic_input:
		return _virtual_jump_just_pressed
	return _virtual_jump_just_pressed or Input.is_action_just_pressed(&"jump")


func is_jump_just_released() -> bool:
	if use_synthetic_input:
		return _virtual_jump_just_released
	return _virtual_jump_just_released or Input.is_action_just_released(&"jump")


func is_place_node_just_pressed() -> bool:
	if use_synthetic_input:
		return _virtual_place_just_pressed
	return (
		_virtual_place_just_pressed
		or _mouse_place_just_pressed
		or Input.is_action_just_pressed(&"place_node")
	)


func is_teleport_just_pressed() -> bool:
	if use_synthetic_input:
		return _virtual_teleport_just_pressed
	return (
		_virtual_teleport_just_pressed
		or _mouse_teleport_just_pressed
		or Input.is_action_just_pressed(&"teleport")
	)


func is_melee_just_pressed() -> bool:
	if use_synthetic_input:
		return _virtual_melee_just_pressed
	return (
		_virtual_melee_just_pressed
		or _mouse_melee_just_pressed
		or Input.is_action_just_pressed(&"melee_attack")
	)


func is_ranged_just_pressed() -> bool:
	if use_synthetic_input:
		return _virtual_ranged_just_pressed
	return (
		_virtual_ranged_just_pressed
		or _mouse_ranged_just_pressed
		or Input.is_action_just_pressed(&"ranged_attack")
	)


func get_aim_direction(origin_node: Node2D, fallback_facing: float) -> Vector2:
	if use_synthetic_input or DisplayServer.is_touchscreen_available() or origin_node == null:
		return Vector2(1.0 if fallback_facing >= 0.0 else -1.0, 0.0)
	var mouse_world: Vector2 = origin_node.get_global_mouse_position()
	var delta: Vector2 = mouse_world - origin_node.global_position
	if delta.length() < 8.0:
		return Vector2(1.0 if fallback_facing >= 0.0 else -1.0, 0.0)
	return delta.normalized()


func set_virtual_left(pressed: bool) -> void:
	_virtual_left = pressed


func set_virtual_right(pressed: bool) -> void:
	_virtual_right = pressed


func set_virtual_jump(pressed: bool) -> void:
	if pressed and not _virtual_jump_held:
		_virtual_jump_just_pressed = true
	elif not pressed and _virtual_jump_held:
		_virtual_jump_just_released = true
	_virtual_jump_held = pressed


func trigger_virtual_place_node() -> void:
	_virtual_place_just_pressed = true


func trigger_virtual_teleport() -> void:
	_virtual_teleport_just_pressed = true


func trigger_virtual_melee() -> void:
	_virtual_melee_just_pressed = true


func trigger_virtual_ranged() -> void:
	_virtual_ranged_just_pressed = true


func clear_frame_triggers() -> void:
	_virtual_jump_just_pressed = false
	_virtual_jump_just_released = false
	_virtual_place_just_pressed = false
	_virtual_teleport_just_pressed = false
	_virtual_melee_just_pressed = false
	_virtual_ranged_just_pressed = false
	_mouse_place_just_pressed = false
	_mouse_teleport_just_pressed = false
	_mouse_melee_just_pressed = false
	_mouse_ranged_just_pressed = false
