class_name GymCamera
extends Camera2D

## Smooth follow camera with velocity lookahead and tunable teleport catch-up.

var target: Player = null

var _desired_pos: Vector2 = Vector2.ZERO
var _warping: bool = false


func bind_player(player: Player) -> void:
	target = player
	if target == null:
		return
	global_position = target.global_position
	_desired_pos = global_position
	if not target.teleported.is_connected(_on_player_teleported):
		target.teleported.connect(_on_player_teleported)


func snap_to_target() -> void:
	if target == null:
		return
	global_position = target.global_position
	_desired_pos = global_position
	_warping = false


func _process(delta: float) -> void:
	if target == null:
		return
	var lookahead: Vector2 = Vector2(
		clampf(target.velocity.x * 0.22, -95.0, 95.0), clampf(target.velocity.y * 0.08, -45.0, 55.0)
	)
	_desired_pos = target.global_position + lookahead + Vector2(0.0, -32.0)

	var smoothing: float = 10.0
	if _warping and target.teleport_config != null:
		var warp_smooth: float = target.teleport_config.camera_warp_smoothing
		if warp_smooth <= 0.0:
			global_position = _desired_pos
			_warping = false
			return
		smoothing = warp_smooth
		if global_position.distance_to(_desired_pos) < 12.0:
			_warping = false

	global_position = global_position.lerp(_desired_pos, minf(1.0, delta * smoothing))


func _on_player_teleported(
	_from_pos: Vector2, _to_pos: Vector2, _vel_before: Vector2, _vel_after: Vector2
) -> void:
	_warping = true
