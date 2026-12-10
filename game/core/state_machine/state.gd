class_name State
extends Node

## Base node for explicit finite state machines.
## Subclasses override `enter`, `exit`, and `physics_update`.


func get_state_name() -> StringName:
	return StringName(name)


func enter(_owner_node: Node, _previous_state: StringName) -> void:
	pass


func exit(_owner_node: Node, _next_state: StringName) -> void:
	pass


func physics_update(_owner_node: Node, _delta: float) -> StringName:
	return &""
