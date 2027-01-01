class_name TelemetryOverlay
extends Node2D

## Decoupled world-space feel telemetry: color-coded pre/post-warp motion arcs,
## live velocity vector arrow, and last-warp conservation diagnostics.

const MAX_TRAIL_POINTS: int = 120
const TRAIL_SAMPLE_INTERVAL: float = 0.02

var overlay_enabled: bool = true
var last_warp_text: String = "Last Warp: (none yet)"

var _player: Player = null
var _trail: Array[Dictionary] = []
var _sample_accum: float = 0.0
var _post_warp_highlight: float = 0.0


func bind_player(player: Player) -> void:
	_player = player
	if _player != null and not _player.teleported.is_connected(_on_player_teleported):
		_player.teleported.connect(_on_player_teleported)


func clear_trail() -> void:
	_trail.clear()
	_post_warp_highlight = 0.0
	queue_redraw()


func format_hud_summary() -> String:
	if _player == null:
		return ""
	var vel: Vector2 = _player.velocity
	var nodes_active: int = _player.teleport_controller.get_active_node_count()
	var max_nodes: int = _player.teleport_config.max_nodes if _player.teleport_config != null else 1
	var node_status: String = "READY"
	if nodes_active > 0:
		node_status = "ACTIVE (%d/%d)" % [nodes_active, max_nodes]
	elif not _player.teleport_controller.is_place_ready():
		node_status = "NEEDS GROUND"
	var hp_cur: int = int(roundf(_player.health.current_health)) if _player.health != null else 0
	var hp_max: int = int(roundf(_player.health.max_health)) if _player.health != null else 0
	return (
		"HP: %d/%d | State: %-9s | Vel: (%6.1f, %6.1f) |v|=%5.1f | Node: %-12s | Coyote: %.2fs\n%s"
		% [
			hp_cur,
			hp_max,
			String(_player.get_current_state_name()),
			vel.x,
			vel.y,
			vel.length(),
			node_status,
			maxf(_player.coyote_timer, _player.wall_coyote_timer),
			last_warp_text,
		]
	)


func _physics_process(delta: float) -> void:
	if _player == null:
		return
	if _post_warp_highlight > 0.0:
		_post_warp_highlight = maxf(0.0, _post_warp_highlight - delta)

	_sample_accum += delta
	if _sample_accum >= TRAIL_SAMPLE_INTERVAL:
		_sample_accum = 0.0
		(
			_trail
			. append(
				{
					"pos": _player.global_position,
					"post_warp": _post_warp_highlight > 0.0,
					"break": false,
				}
			)
		)
		while _trail.size() > MAX_TRAIL_POINTS:
			_trail.pop_front()

	if overlay_enabled:
		queue_redraw()


func _process(_delta: float) -> void:
	if overlay_enabled and _player != null:
		queue_redraw()


func _draw() -> void:
	if not overlay_enabled or _player == null:
		return

	# Draw motion arc trail (cyan pre-warp, gold/magenta post-warp)
	for i: int in range(1, _trail.size()):
		var prev_pt: Dictionary = _trail[i - 1]
		var curr_pt: Dictionary = _trail[i]
		if curr_pt.get("break", false):
			continue
		var age_ratio: float = float(i) / float(max(_trail.size(), 1))
		var is_post: bool = curr_pt.get("post_warp", false)
		var col: Color = (
			Color(1.0, 0.55, 0.92, age_ratio * 0.85)
			if is_post
			else Color(0.28, 0.88, 1.0, age_ratio * 0.65)
		)
		draw_line(prev_pt["pos"] as Vector2, curr_pt["pos"] as Vector2, col, 2.0, true)

	# Draw live velocity vector arrow on the player
	var vel: Vector2 = _player.velocity
	if vel.length() > 8.0:
		var origin: Vector2 = _player.global_position
		var tip: Vector2 = origin + vel * 0.14
		var vec_color: Color = Color(1.0, 0.86, 0.28, 0.95)
		draw_line(origin, tip, vec_color, 2.2, true)
		var dir: Vector2 = vel.normalized()
		var side: Vector2 = Vector2(-dir.y, dir.x)
		draw_line(tip, tip - dir * 8.0 + side * 4.5, vec_color, 2.0, true)
		draw_line(tip, tip - dir * 8.0 - side * 4.5, vec_color, 2.0, true)


func _on_player_teleported(
	_from_pos: Vector2, to_pos: Vector2, vel_before: Vector2, vel_after: Vector2
) -> void:
	_post_warp_highlight = 1.6
	_trail.append({"pos": to_pos, "post_warp": true, "break": true})
	last_warp_text = (
		"Last Warp: (%6.1f, %6.1f) -> (%6.1f, %6.1f)  [Δ=%.2f]"
		% [
			vel_before.x,
			vel_before.y,
			vel_after.x,
			vel_after.y,
			vel_before.distance_to(vel_after),
		]
	)
