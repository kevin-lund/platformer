class_name PlayerRunState
extends State


func physics_update(owner_node: Node, delta: float) -> StringName:
	var player: Player = owner_node as Player
	player.apply_horizontal_movement(delta, true, 1.0)
	player.apply_gravity(delta)
	player.move_and_slide_with_assist(delta)

	if player.consume_ground_jump_if_ready():
		return &"Jump"
	if not player.is_on_floor():
		return &"Fall"
	if absf(player.get_move_input()) <= 0.01 and absf(player.velocity.x) <= 4.0:
		player.velocity.x = 0.0
		return &"Idle"
	return &""
