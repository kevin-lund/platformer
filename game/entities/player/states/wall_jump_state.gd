class_name PlayerWallJumpState
extends State


func physics_update(owner_node: Node, delta: float) -> StringName:
	var player: Player = owner_node as Player
	var lock_ratio: float = player.get_wall_jump_control_scale()
	player.apply_horizontal_movement(delta, false, lock_ratio)
	if player.is_jump_just_released() and player.velocity.y < 0.0:
		player.velocity.y *= player.movement_config.jump_cut_multiplier
	player.apply_gravity(delta)
	player.try_corner_correction(delta)
	player.move_and_slide_with_assist(delta)

	if player.is_on_floor() and player.velocity.y >= 0.0:
		return &"Run" if absf(player.get_move_input()) > 0.01 else &"Idle"
	if player.wall_jump_lock_timer <= 0.0 and player.consume_wall_jump_if_ready():
		return &"WallJump"
	if player.wall_jump_lock_timer <= 0.0 and player.should_enter_wall_slide():
		return &"WallSlide"
	if player.velocity.y >= 0.0 and player.wall_jump_lock_timer <= 0.0:
		return &"Fall"
	return &""
