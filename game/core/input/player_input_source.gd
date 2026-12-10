class_name PlayerInputSource
extends Node

## Abstracts player inputs across keyboard/gamepad, virtual touch buttons,
## and synthetic test inputs so gameplay simulation never couples to UI.

var use_synthetic_input: bool = false

var _virtual_left: bool = false
var _virtual_right: bool = false
var _virtual_jump_held: bool = false
var _virtual_jump_just_pressed: bool = false
var _virtual_jump_just_released: bool = false
var _virtual_place_just_pressed: bool = false
var _virtual_teleport_just_pressed: bool = false
var _mouse_place_just_pressed: bool = false
var _mouse_teleport_just_pressed: bool = false


func _unhandled_input(event: InputEvent) -> void:
	if use_synthetic_input:
		return
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.pressed:
			if mouse_event.button_index == MOUSE_BUTTON_LEFT:
				_mouse_place_just_pressed = true
			elif mouse_event.button_index == MOUSE_BUTTON_RIGHT:
				_mouse_teleport_just_pressed = true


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


func clear_frame_triggers() -> void:
	_virtual_jump_just_pressed = false
	_virtual_jump_just_released = false
	_virtual_place_just_pressed = false
	_virtual_teleport_just_pressed = false
	_mouse_place_just_pressed = false
	_mouse_teleport_just_pressed = false
