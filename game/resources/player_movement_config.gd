class_name PlayerMovementConfig
extends Resource

## Tunable physics and feel parameters for Player movement.
## Saved in `.tres` files and mutated live by the Movement Gym tuning UI.

@export var preset_name: String = "Default"

@export_group("Run & Momentum")
@export var max_run_speed: float = 290.0
@export var ground_acceleration: float = 2400.0
@export var ground_deceleration: float = 2600.0
@export var ground_turn_acceleration: float = 3600.0
@export var air_acceleration: float = 1700.0
@export var air_deceleration: float = 950.0
@export var overspeed_air_drag: float = 160.0
@export var overspeed_ground_drag: float = 680.0

@export_group("Jump & Gravity")
@export var jump_height: float = 116.0
@export var jump_time_to_apex: float = 0.36
@export var fall_gravity_multiplier: float = 1.55
@export var max_fall_speed: float = 700.0
@export var jump_cut_multiplier: float = 0.45
@export var apex_gravity_multiplier: float = 0.55
@export var apex_velocity_threshold: float = 65.0

@export_group("Wall Slide & Wall Kick")
@export var wall_slide_max_speed: float = 135.0
@export var wall_jump_horizontal_speed: float = 350.0
@export var wall_jump_vertical_speed: float = 500.0
@export var wall_jump_control_lock: float = 0.11

@export_group("Forgiveness & Assist")
@export var coyote_time: float = 0.11
@export var wall_coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12
@export var corner_correction_pixels: float = 8.0


func get_jump_gravity() -> float:
	var t: float = maxf(jump_time_to_apex, 0.05)
	return (2.0 * maxf(jump_height, 8.0)) / (t * t)


func get_jump_velocity() -> float:
	var t: float = maxf(jump_time_to_apex, 0.05)
	return -(2.0 * maxf(jump_height, 8.0)) / t


func get_fall_gravity() -> float:
	return get_jump_gravity() * maxf(fall_gravity_multiplier, 0.2)


func copy_from(other: PlayerMovementConfig) -> void:
	preset_name = other.preset_name
	max_run_speed = other.max_run_speed
	ground_acceleration = other.ground_acceleration
	ground_deceleration = other.ground_deceleration
	ground_turn_acceleration = other.ground_turn_acceleration
	air_acceleration = other.air_acceleration
	air_deceleration = other.air_deceleration
	overspeed_air_drag = other.overspeed_air_drag
	overspeed_ground_drag = other.overspeed_ground_drag
	jump_height = other.jump_height
	jump_time_to_apex = other.jump_time_to_apex
	fall_gravity_multiplier = other.fall_gravity_multiplier
	max_fall_speed = other.max_fall_speed
	jump_cut_multiplier = other.jump_cut_multiplier
	apex_gravity_multiplier = other.apex_gravity_multiplier
	apex_velocity_threshold = other.apex_velocity_threshold
	wall_slide_max_speed = other.wall_slide_max_speed
	wall_jump_horizontal_speed = other.wall_jump_horizontal_speed
	wall_jump_vertical_speed = other.wall_jump_vertical_speed
	wall_jump_control_lock = other.wall_jump_control_lock
	coyote_time = other.coyote_time
	wall_coyote_time = other.wall_coyote_time
	jump_buffer_time = other.jump_buffer_time
	corner_correction_pixels = other.corner_correction_pixels


func to_tres_text() -> String:
	var lines: PackedStringArray = [
		'[gd_resource type="Resource" script_class="PlayerMovementConfig" load_steps=2 format=3]',
		"",
		'[ext_resource type="Script" path="res://resources/player_movement_config.gd" id="1"]',
		"",
		"[resource]",
		'script = ExtResource("1")',
		'preset_name = "%s"' % preset_name,
		"max_run_speed = %.2f" % max_run_speed,
		"ground_acceleration = %.2f" % ground_acceleration,
		"ground_deceleration = %.2f" % ground_deceleration,
		"ground_turn_acceleration = %.2f" % ground_turn_acceleration,
		"air_acceleration = %.2f" % air_acceleration,
		"air_deceleration = %.2f" % air_deceleration,
		"overspeed_air_drag = %.2f" % overspeed_air_drag,
		"overspeed_ground_drag = %.2f" % overspeed_ground_drag,
		"jump_height = %.2f" % jump_height,
		"jump_time_to_apex = %.3f" % jump_time_to_apex,
		"fall_gravity_multiplier = %.3f" % fall_gravity_multiplier,
		"max_fall_speed = %.2f" % max_fall_speed,
		"jump_cut_multiplier = %.3f" % jump_cut_multiplier,
		"apex_gravity_multiplier = %.3f" % apex_gravity_multiplier,
		"apex_velocity_threshold = %.2f" % apex_velocity_threshold,
		"wall_slide_max_speed = %.2f" % wall_slide_max_speed,
		"wall_jump_horizontal_speed = %.2f" % wall_jump_horizontal_speed,
		"wall_jump_vertical_speed = %.2f" % wall_jump_vertical_speed,
		"wall_jump_control_lock = %.3f" % wall_jump_control_lock,
		"coyote_time = %.3f" % coyote_time,
		"wall_coyote_time = %.3f" % wall_coyote_time,
		"jump_buffer_time = %.3f" % jump_buffer_time,
		"corner_correction_pixels = %.2f" % corner_correction_pixels,
	]
	return "\n".join(lines)
