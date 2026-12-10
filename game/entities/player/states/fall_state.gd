class_name PlayerFallState
extends State


func physics_update(owner_node: Node, delta: float) -> StringName:
	var player: Player = owner_node as Player
	player.apply_horizontal_movement(delta, false, 1.0)
	player.apply_gravity(delta)
	player.move_and_slide_with_assist(delta)

	if player.consume_ground_jump_if_ready():
		return &"Jump"
	if player.consume_wall_jump_if_ready():
		return &"WallJump"
	if player.is_on_floor():
		return &"Run" if absf(player.get_move_input()) > 0.01 else &"Idle"
	if player.should_enter_wall_slide():
		return &"WallSlide"
	return &""
