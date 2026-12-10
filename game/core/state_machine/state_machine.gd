class_name StateMachine
extends Node

## Generic typed finite state machine that manages child `State` nodes.

signal state_changed(previous_state: StringName, new_state: StringName)

@export var initial_state_name: StringName = &"Idle"

var _owner_node: Node = null
var _states: Dictionary = {}
var _current_state: State = null


func initialize(owner_node: Node) -> void:
	_owner_node = owner_node
	_states.clear()
	for child: Node in get_children():
		if child is State:
			var state_node: State = child as State
			_states[state_node.get_state_name()] = state_node
	if _states.has(initial_state_name):
		transition_to(initial_state_name)
	elif not _states.is_empty():
		var first_key: StringName = _states.keys()[0]
		transition_to(first_key)


func get_current_state_name() -> StringName:
	if _current_state == null:
		return &""
	return _current_state.get_state_name()


func transition_to(target_state_name: StringName) -> void:
	if target_state_name == &"" or not _states.has(target_state_name):
		return
	var next_state: State = _states[target_state_name] as State
	if next_state == _current_state:
		return
	var prev_name: StringName = get_current_state_name()
	if _current_state != null:
		_current_state.exit(_owner_node, target_state_name)
	_current_state = next_state
	_current_state.enter(_owner_node, prev_name)
	state_changed.emit(prev_name, target_state_name)


func physics_update(delta: float) -> void:
	if _current_state == null:
		return
	var next_name: StringName = _current_state.physics_update(_owner_node, delta)
	if next_name != &"" and next_name != get_current_state_name():
		transition_to(next_name)
