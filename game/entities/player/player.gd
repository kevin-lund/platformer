class_name Player
extends CharacterBody2D

## Composed platformer Player controller.
## Delegates state transitions to StateMachine, teleport slots to TeleportNodeController,
## inputs to PlayerInputSource, and all feel constants to typed `.tres` Resources.

signal state_changed(previous_state: StringName, new_state: StringName)
signal jumped(is_wall_jump: bool)
signal landed(impact_speed: float)
signal teleported(
	from_position: Vector2, to_position: Vector2, velocity_before: Vector2, velocity_after: Vector2
)
signal node_placed(node_position: Vector2, active_count: int)
signal nodes_cleared
signal health_changed(current: float, max_hp: float)
signal player_died

@export var movement_config: PlayerMovementConfig = null
@export var teleport_config: TeleportNodeConfig = null
@export var combat_config: PlayerCombatConfig = null

var facing: float = 1.0
var coyote_timer: float = 0.0
var wall_coyote_timer: float = 0.0
var last_wall_normal_x: float = 0.0
var jump_buffer_timer: float = 0.0
var wall_jump_lock_timer: float = 0.0
var hitstop_timer: float = 0.0

var _was_on_floor: bool = false
var _pre_move_vy: float = 0.0
var _jumped_this_frame: bool = false

@onready var input_source: PlayerInputSource = $InputSource
@onready var state_machine: StateMachine = $StateMachine
@onready var teleport_controller: TeleportNodeController = $TeleportController
@onready var health: HealthComponent = $Health
@onready var combat: PlayerCombat = $Combat
@onready var visuals: PlayerVisuals = $Visuals


func _ready() -> void:
	if movement_config == null:
		movement_config = PlayerMovementConfig.new()
	if teleport_config == null:
		teleport_config = TeleportNodeConfig.new()
	if combat_config == null:
		combat_config = PlayerCombatConfig.new()

	teleport_controller.config = teleport_config
	teleport_controller.node_placed.connect(_on_node_placed)
	teleport_controller.nodes_cleared.connect(_on_nodes_cleared)
	teleport_controller.place_rejected_ungrounded.connect(_on_place_rejected_ungrounded)
	teleport_controller.place_recharged.connect(_on_place_recharged)

	health.invuln_duration = combat_config.hurt_invuln_time
	health.reset_full(float(combat_config.max_health))
	health.health_changed.connect(_on_health_changed)
	health.died.connect(_on_health_died)
	combat.config = combat_config

	state_machine.state_changed.connect(_on_state_changed)
	state_machine.initialize(self)
	_sync_visuals()


func _physics_process(delta: float) -> void:
	step_physics(delta)


func step_physics(delta: float) -> void:
	## Deterministic single physics step (called by `_physics_process` and headless tests).
	teleport_controller.config = teleport_config
	combat.config = combat_config
	health.invuln_duration = combat_config.hurt_invuln_time
	_jumped_this_frame = false
	_sample_frame_inputs()

	if hitstop_timer > 0.0:
		hitstop_timer = maxf(0.0, hitstop_timer - delta)
		input_source.clear_frame_triggers()
		_sync_visuals()
		return

	_tick_timers(delta)
	health.tick(delta)

	if input_source.is_place_node_just_pressed():
		_try_place_node()

	combat.tick_combat(self, delta)

	_pre_move_vy = velocity.y
	state_machine.physics_update(delta)

	if teleport_controller.has_buffered_teleport():
		_try_execute_teleport()

	_detect_landing()
	input_source.clear_frame_triggers()
	_sync_visuals()


func take_combat_damage(amount: float, knockback: Vector2) -> bool:
	if not health.take_damage(amount, knockback):
		return false
	velocity = knockback
	visuals.trigger_hurt_flash()
	return true


func reset_to_position(spawn_position: Vector2, clear_nodes: bool = true) -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	coyote_timer = 0.0
	wall_coyote_timer = 0.0
	jump_buffer_timer = 0.0
	wall_jump_lock_timer = 0.0
	hitstop_timer = 0.0
	_was_on_floor = false
	_jumped_this_frame = false
	if clear_nodes:
		teleport_controller.clear_all_nodes()
	health.reset_full(float(combat_config.max_health))
	combat.reset_combat()
	state_machine.transition_to(&"Idle")
	reset_physics_interpolation()
	_sync_visuals()


func get_current_state_name() -> StringName:
	return state_machine.get_current_state_name()


func get_move_input() -> float:
	return input_source.get_move_axis()


func is_jump_just_released() -> bool:
	return input_source.is_jump_just_released()


func apply_horizontal_movement(delta: float, is_grounded: bool, control_scale: float) -> void:
	var input_x: float = get_move_input()
	if absf(input_x) > 0.01:
		facing = signf(input_x)

	var max_speed: float = movement_config.max_run_speed
	var target_vx: float = input_x * max_speed
	var same_direction: bool = input_x != 0.0 and signf(input_x) == signf(velocity.x)
	var is_overspeed: bool = absf(velocity.x) > max_speed

	if absf(input_x) > 0.01:
		if same_direction and is_overspeed:
			# Preserve carried momentum above max_run_speed with smooth drag (never hard-clamp).
			var drag: float = (
				movement_config.overspeed_ground_drag
				if is_grounded
				else movement_config.overspeed_air_drag
			)
			velocity.x = move_toward(velocity.x, target_vx, drag * delta)
			return

		var reversing: bool = velocity.x != 0.0 and signf(input_x) != signf(velocity.x)
		var accel: float = _resolve_horizontal_accel(is_grounded, reversing) * control_scale
		velocity.x = move_toward(velocity.x, target_vx, accel * delta)
	else:
		var decel: float = _resolve_horizontal_decel(is_grounded, is_overspeed) * control_scale
		velocity.x = move_toward(velocity.x, 0.0, decel * delta)


func apply_gravity(delta: float) -> void:
	var near_apex: bool = absf(velocity.y) <= movement_config.apex_velocity_threshold
	var base_gravity: float = (
		movement_config.get_jump_gravity()
		if velocity.y < 0.0
		else movement_config.get_fall_gravity()
	)
	if near_apex:
		base_gravity *= movement_config.apex_gravity_multiplier
	velocity.y = minf(velocity.y + base_gravity * delta, movement_config.max_fall_speed)


func try_corner_correction(delta: float) -> void:
	var max_nudge: int = int(roundf(movement_config.corner_correction_pixels))
	if max_nudge <= 0 or velocity.y >= 0.0:
		return
	var step: Vector2 = Vector2(0.0, velocity.y * delta)
	if not test_move(global_transform, step):
		return
	for offset: int in range(1, max_nudge + 1):
		var right_xform: Transform2D = global_transform.translated(Vector2(float(offset), 0.0))
		if not test_move(right_xform, step):
			global_position.x += float(offset)
			return
		var left_xform: Transform2D = global_transform.translated(Vector2(-float(offset), 0.0))
		if not test_move(left_xform, step):
			global_position.x -= float(offset)
			return


func move_and_slide_with_assist(_delta: float) -> void:
	move_and_slide()
	_refresh_contact_timers()


func consume_ground_jump_if_ready() -> bool:
	if jump_buffer_timer <= 0.0:
		return false
	if not (is_on_floor() or coyote_timer > 0.0):
		return false
	velocity.y = movement_config.get_jump_velocity()
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	_jumped_this_frame = true
	visuals.trigger_jump_squash()
	jumped.emit(false)
	return true


func consume_wall_jump_if_ready() -> bool:
	if jump_buffer_timer <= 0.0 or is_on_floor():
		return false
	var wall_normal_x: float = _detect_wall_normal_x()
	if wall_normal_x == 0.0 and wall_coyote_timer > 0.0:
		wall_normal_x = last_wall_normal_x
	if wall_normal_x == 0.0:
		return false

	velocity.x = wall_normal_x * movement_config.wall_jump_horizontal_speed
	velocity.y = -movement_config.wall_jump_vertical_speed
	facing = wall_normal_x
	wall_jump_lock_timer = movement_config.wall_jump_control_lock
	wall_coyote_timer = 0.0
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	_jumped_this_frame = true
	visuals.trigger_jump_squash()
	jumped.emit(true)
	return true


func should_enter_wall_slide() -> bool:
	if is_on_floor() or velocity.y < 0.0:
		return false
	var wall_normal_x: float = _detect_wall_normal_x()
	if wall_normal_x == 0.0:
		return false
	var input_x: float = get_move_input()
	# Engage wall slide when pressing into the wall or already sliding smoothly along it
	return (input_x != 0.0 and signf(input_x) == -signf(wall_normal_x)) or is_on_wall()


func get_wall_jump_control_scale() -> float:
	if movement_config.wall_jump_control_lock <= 0.0 or wall_jump_lock_timer <= 0.0:
		return 1.0
	var elapsed: float = movement_config.wall_jump_control_lock - wall_jump_lock_timer
	return clampf(elapsed / movement_config.wall_jump_control_lock, 0.15, 1.0)


func _sample_frame_inputs() -> void:
	if input_source.is_jump_just_pressed():
		jump_buffer_timer = movement_config.jump_buffer_time
	if input_source.is_teleport_just_pressed():
		teleport_controller.buffer_teleport_request()


func _tick_timers(delta: float) -> void:
	coyote_timer = maxf(0.0, coyote_timer - delta)
	wall_coyote_timer = maxf(0.0, wall_coyote_timer - delta)
	jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)
	wall_jump_lock_timer = maxf(0.0, wall_jump_lock_timer - delta)
	teleport_controller.tick_timers(delta)


func _refresh_contact_timers() -> void:
	if is_on_floor():
		coyote_timer = movement_config.coyote_time
		teleport_controller.notify_grounded()
	var wall_normal_x: float = _detect_wall_normal_x()
	if wall_normal_x != 0.0 and not is_on_floor():
		wall_coyote_timer = movement_config.wall_coyote_time
		last_wall_normal_x = wall_normal_x


func _detect_wall_normal_x() -> float:
	if is_on_wall():
		var normal: Vector2 = get_wall_normal()
		if absf(normal.x) > 0.5:
			return signf(normal.x)
	if test_move(global_transform, Vector2(-2.0, 0.0)):
		return 1.0
	if test_move(global_transform, Vector2(2.0, 0.0)):
		return -1.0
	return 0.0


func _detect_nearby_surface_normal() -> Vector2:
	if is_on_floor():
		return Vector2.UP
	var wall_nx: float = _detect_wall_normal_x()
	if wall_nx != 0.0:
		return Vector2(wall_nx, 0.0)
	if test_move(global_transform, Vector2(0.0, -3.0)):
		return Vector2.DOWN
	if test_move(global_transform, Vector2(0.0, 3.0)):
		return Vector2.UP
	return Vector2.ZERO


func _try_place_node() -> void:
	var surface_normal: Vector2 = _detect_nearby_surface_normal()
	teleport_controller.place_node(global_position, surface_normal)


func _try_execute_teleport() -> void:
	var result: Dictionary = teleport_controller.consume_next_node()
	if not result.get("valid", false):
		return

	var departed_from_ground: bool = is_on_floor() and not _jumped_this_frame
	var from_pos: Vector2 = global_position
	var target_pos: Vector2 = result["position"] as Vector2
	var surface_normal: Vector2 = result["surface_normal"] as Vector2
	var velocity_before: Vector2 = velocity
	var velocity_after: Vector2 = teleport_controller.compute_post_teleport_velocity(
		velocity_before, surface_normal
	)

	global_position = _resolve_safe_arrival_position(target_pos)
	velocity = velocity_after
	coyote_timer = maxf(0.0, teleport_config.teleport_coyote_time) if departed_from_ground else 0.0
	wall_coyote_timer = 0.0

	var grounded_at_target: bool = test_move(global_transform, Vector2(0.0, 2.0))
	if grounded_at_target and velocity.y >= 0.0:
		state_machine.transition_to(&"Run" if absf(velocity.x) > 4.0 else &"Idle")
	elif velocity.y < 0.0:
		state_machine.transition_to(&"Jump")
	else:
		state_machine.transition_to(&"Fall")

	reset_physics_interpolation()
	hitstop_timer = maxf(0.0, teleport_config.teleport_hitstop)
	visuals.trigger_warp_flash(from_pos, global_position)
	teleported.emit(from_pos, global_position, velocity_before, velocity_after)


func _resolve_safe_arrival_position(target_pos: Vector2) -> Vector2:
	var target_xform: Transform2D = Transform2D(0.0, target_pos)
	if not test_move(target_xform, Vector2.ZERO):
		return target_pos
	var nudges: Array[Vector2] = [
		Vector2(0.0, -4.0),
		Vector2(0.0, 4.0),
		Vector2(-4.0, 0.0),
		Vector2(4.0, 0.0),
		Vector2(0.0, -10.0),
	]
	for nudge: Vector2 in nudges:
		if not test_move(Transform2D(0.0, target_pos + nudge), Vector2.ZERO):
			return target_pos + nudge
	return target_pos


func _resolve_horizontal_accel(is_grounded: bool, reversing: bool) -> float:
	if is_grounded:
		return (
			movement_config.ground_turn_acceleration
			if reversing
			else movement_config.ground_acceleration
		)
	return movement_config.air_acceleration * (1.25 if reversing else 1.0)


func _resolve_horizontal_decel(is_grounded: bool, is_overspeed: bool) -> float:
	if is_grounded:
		return (
			movement_config.overspeed_ground_drag
			if is_overspeed
			else movement_config.ground_deceleration
		)
	return movement_config.overspeed_air_drag if is_overspeed else movement_config.air_deceleration


func _detect_landing() -> void:
	var now_on_floor: bool = is_on_floor()
	if now_on_floor and not _was_on_floor and _pre_move_vy > 60.0:
		visuals.trigger_land_squash(_pre_move_vy)
		landed.emit(_pre_move_vy)
	_was_on_floor = now_on_floor


func _sync_visuals() -> void:
	if visuals == null:
		return
	visuals.facing = facing
	visuals.has_active_node = teleport_controller.get_active_node_count() > 0
	visuals.is_place_charged = teleport_controller.is_place_ready()
	visuals.current_state = get_current_state_name()
	visuals.current_velocity = velocity


func _on_state_changed(previous_state: StringName, new_state: StringName) -> void:
	state_changed.emit(previous_state, new_state)


func _on_node_placed(node_position: Vector2, active_count: int) -> void:
	node_placed.emit(node_position, active_count)


func _on_nodes_cleared() -> void:
	nodes_cleared.emit()


func _on_place_rejected_ungrounded() -> void:
	if visuals != null:
		visuals.trigger_depleted_reject()


func _on_place_recharged() -> void:
	if visuals != null:
		visuals.trigger_recharge_pulse()


func _on_health_changed(current: float, max_hp: float) -> void:
	health_changed.emit(current, max_hp)


func _on_health_died() -> void:
	player_died.emit()
