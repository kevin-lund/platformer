class_name PlayerVisuals
extends Node2D

## Procedural futuristic astronaut visual placeholder with velocity cues,
## squash/stretch, beacon backpack status light, and warp flash line.

var facing: float = 1.0
var has_active_node: bool = false
var is_place_charged: bool = true
var current_state: StringName = &"Idle"
var current_velocity: Vector2 = Vector2.ZERO

var _squash_scale: Vector2 = Vector2.ONE
var _warp_flash_timer: float = 0.0
var _warp_from_global: Vector2 = Vector2.ZERO
var _warp_to_global: Vector2 = Vector2.ZERO
var _recharge_pulse_timer: float = 0.0
var _reject_blink_timer: float = 0.0
var _hurt_flash_timer: float = 0.0


func trigger_jump_squash() -> void:
	_squash_scale = Vector2(0.78, 1.24)


func trigger_land_squash(impact_speed: float) -> void:
	var strength: float = clampf(impact_speed / 650.0, 0.12, 0.35)
	_squash_scale = Vector2(1.0 + strength, 1.0 - strength * 0.85)


func trigger_warp_flash(from_global: Vector2, to_global: Vector2) -> void:
	_warp_from_global = from_global
	_warp_to_global = to_global
	_warp_flash_timer = 0.18
	_squash_scale = Vector2(1.18, 0.86)


func trigger_recharge_pulse() -> void:
	_recharge_pulse_timer = 0.28


func trigger_depleted_reject() -> void:
	_reject_blink_timer = 0.22


func trigger_hurt_flash() -> void:
	_hurt_flash_timer = 0.35
	_squash_scale = Vector2(1.25, 0.78)


func _process(delta: float) -> void:
	_squash_scale = _squash_scale.lerp(Vector2.ONE, minf(1.0, delta * 16.0))
	if _warp_flash_timer > 0.0:
		_warp_flash_timer = maxf(0.0, _warp_flash_timer - delta)
	if _recharge_pulse_timer > 0.0:
		_recharge_pulse_timer = maxf(0.0, _recharge_pulse_timer - delta)
	if _reject_blink_timer > 0.0:
		_reject_blink_timer = maxf(0.0, _reject_blink_timer - delta)
	if _hurt_flash_timer > 0.0:
		_hurt_flash_timer = maxf(0.0, _hurt_flash_timer - delta)
	queue_redraw()


func _draw() -> void:
	# Warp beam connecting departure -> arrival in local coordinates
	if _warp_flash_timer > 0.0:
		var alpha: float = _warp_flash_timer / 0.18
		var local_from: Vector2 = to_local(_warp_from_global)
		var local_to: Vector2 = to_local(_warp_to_global)
		draw_line(
			local_from, local_to, Color(0.35, 0.96, 1.0, alpha * 0.9), 3.0 * alpha + 1.0, true
		)
		draw_circle(local_to, 18.0 * (1.2 - alpha), Color(0.55, 0.98, 1.0, alpha * 0.45))

	# Expanding recharge ring when boots touch ground and restore node charge
	if _recharge_pulse_timer > 0.0:
		var ratio: float = 1.0 - (_recharge_pulse_timer / 0.28)
		var ring_radius: float = 10.0 + ratio * 20.0
		var ring_alpha: float = (1.0 - ratio) * 0.85
		draw_arc(
			Vector2.ZERO, ring_radius, 0.0, TAU, 28, Color(1.0, 0.82, 0.30, ring_alpha), 2.4, true
		)

	# Crimson hurt impact flash
	if _hurt_flash_timer > 0.0:
		var hurt_alpha: float = clampf(_hurt_flash_timer / 0.35, 0.0, 1.0)
		draw_circle(Vector2.ZERO, 18.0, Color(1.0, 0.22, 0.28, hurt_alpha * 0.45))

	# Speed wake behind astronaut when moving fast
	var speed: float = current_velocity.length()
	if speed > 310.0:
		var wake_dir: Vector2 = -current_velocity.normalized()
		var wake_alpha: float = clampf((speed - 310.0) / 360.0, 0.1, 0.65)
		draw_line(
			Vector2.ZERO,
			wake_dir * clampf(speed * 0.06, 12.0, 34.0),
			Color(0.95, 0.45, 0.95, wake_alpha),
			3.0,
			true
		)

	# Apply bottom-anchored squash & stretch around feet (y = +14)
	var foot_y: float = 14.0
	draw_set_transform_matrix(
		(
			Transform2D(0.0, Vector2(0.0, foot_y))
			* Transform2D(0.0, _squash_scale, 0.0, Vector2.ZERO)
			* Transform2D(0.0, Vector2(0.0, -foot_y))
		)
	)

	var dir: float = 1.0 if facing >= 0.0 else -1.0
	var depleted: bool = not is_place_charged and not has_active_node

	# Backpack / quantum beacon pack
	var pack_x: float = -10.0 if dir > 0.0 else 4.0
	var pack_rect: Rect2 = Rect2(Vector2(pack_x, -6.0), Vector2(6.0, 12.0))
	draw_rect(pack_rect, Color(0.24, 0.28, 0.38) if depleted else Color(0.32, 0.38, 0.50), true)

	# Status light: cyan = active node, amber = charged & ready, dark/crimson = needs ground
	var light_color: Color = Color(1.0, 0.72, 0.25)
	if has_active_node:
		light_color = Color(0.25, 0.96, 1.0)
	elif depleted:
		light_color = (
			Color(1.0, 0.24, 0.32) if _reject_blink_timer > 0.0 else Color(0.35, 0.22, 0.28)
		)
	draw_circle(Vector2(pack_x + 3.0, -2.0), 2.3, light_color)

	# Floating depleted hollow ring above helmet when ground touch is needed
	if depleted:
		var warn_col: Color = (
			Color(1.0, 0.30, 0.38, 0.95)
			if _reject_blink_timer > 0.0
			else Color(0.62, 0.68, 0.80, 0.72)
		)
		draw_arc(Vector2(0.0, -21.0), 4.5, 0.0, TAU, 18, warn_col, 1.5, true)
		draw_line(Vector2(-3.0, -24.0), Vector2(3.0, -18.0), warn_col, 1.5, true)

	# Boots / legs
	draw_rect(Rect2(Vector2(-6.0, 8.0), Vector2(5.0, 6.0)), Color(0.28, 0.34, 0.46), true)
	draw_rect(Rect2(Vector2(1.0, 8.0), Vector2(5.0, 6.0)), Color(0.28, 0.34, 0.46), true)

	# Spacesuit torso (chest stripe dims noticeably when beacon battery is depleted)
	var suit_col: Color = Color(0.76, 0.80, 0.88) if depleted else Color(0.90, 0.93, 0.98)
	var stripe_col: Color = Color(0.42, 0.46, 0.58) if depleted else Color(0.95, 0.42, 0.25)
	draw_rect(Rect2(Vector2(-7.0, -3.0), Vector2(14.0, 12.0)), suit_col, true)
	draw_rect(Rect2(Vector2(-7.0, 2.0), Vector2(14.0, 3.0)), stripe_col, true)

	# Helmet
	draw_circle(
		Vector2(0.0, -7.5), 7.5, Color(0.82, 0.86, 0.93) if depleted else Color(0.95, 0.97, 1.0)
	)

	# Visor: glowing cyan when charged/active, dimmed slate when depleted
	var visor_x: float = 0.0 if dir > 0.0 else -6.5
	var visor_rect: Rect2 = Rect2(Vector2(visor_x, -10.5), Vector2(6.5, 5.5))
	var visor_col: Color = Color(0.24, 0.36, 0.48) if depleted else Color(0.14, 0.85, 0.98)
	draw_rect(visor_rect, visor_col, true)
	if not depleted:
		draw_rect(
			Rect2(Vector2(visor_x + 1.0, -9.8), Vector2(2.5, 1.5)),
			Color(0.85, 0.99, 1.0, 0.85),
			true
		)

	# Wall-slide spark indicator
	if current_state == &"WallSlide":
		var spark_x: float = 9.0 if dir < 0.0 else -9.0
		draw_circle(Vector2(spark_x, 0.0), 2.6, Color(1.0, 0.85, 0.35, 0.9))
