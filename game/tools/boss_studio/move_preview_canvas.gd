class_name MovePreviewCanvas
extends Control

## Interactive Boss Studio Stage Canvas.
## Renders BossMoveRenderer (Wireframe / Art / Composite), onion skinning,
## draggable hitboxes, projectile sightlines, and a draggable Ghost Player + Teleport Node.

signal hitbox_selected(index: int)
signal hitbox_moved(index: int, new_offset: Vector2)

var boss_def: BossDefinition = null
var move_def: BossMoveDefinition = null
var current_frame: int = 0
var view_mode: BossMoveRenderer.ViewMode = BossMoveRenderer.ViewMode.COMPOSITE
var show_onion_skin: bool = true
var show_ghost_player: bool = true
var selected_hitbox_idx: int = 0

var _ghost_player_offset: Vector2 = Vector2(-115.0, 8.0)
var _ghost_node_offset: Vector2 = Vector2(-190.0, -76.0)
var _dragging_hitbox_idx: int = -1
var _dragging_ghost: String = ""


func _ready() -> void:
	clip_contents = true
	custom_minimum_size = Vector2(460.0, 310.0)


func set_preview_state(
	boss: BossDefinition, move: BossMoveDefinition, frame: int, hb_idx: int
) -> void:
	boss_def = boss
	move_def = move
	current_frame = frame
	selected_hitbox_idx = hb_idx
	queue_redraw()


func _get_stage_origin() -> Vector2:
	return Vector2(size.x * 0.56, size.y * 0.68)


func _simulate_motion_offset(frame: int) -> Vector2:
	if move_def == null:
		return Vector2.ZERO
	var act_start: int = move_def.get_active_start_frame()
	var rec_start: int = move_def.get_recovery_start_frame()
	var clamped_f: int = clampi(frame, 0, move_def.get_total_frames())
	var dt: float = 1.0 / BossMoveDefinition.FPS

	match move_def.motion_mode:
		"charge":
			var active_elapsed: int = clampi(
				clamped_f - act_start, 0, maxi(0, rec_start - act_start)
			)
			return Vector2(-move_def.motion_speed_x * float(active_elapsed) * dt * 0.35, 0.0)
		"leap":
			if clamped_f < act_start:
				return Vector2.ZERO
			var t: float = float(clamped_f - act_start) * dt
			var dx: float = -move_def.motion_speed_x * t * 0.35
			var dy: float = minf(0.0, move_def.motion_speed_y * t + 0.5 * 1200.0 * t * t) * 0.45
			return Vector2(dx, dy)
		"backstep":
			var t: float = minf(float(clamped_f) * dt, 0.28)
			return Vector2(move_def.motion_speed_x * t * 0.45, 0.0)
		_:
			return Vector2.ZERO


func _gui_input(event: InputEvent) -> void:
	if move_def == null:
		return
	var origin: Vector2 = _get_stage_origin() + _simulate_motion_offset(current_frame)

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_begin_drag(mb.position, origin)
			else:
				_dragging_hitbox_idx = -1
				_dragging_ghost = ""
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if _dragging_hitbox_idx >= 0 and _dragging_hitbox_idx < move_def.hitboxes.size():
			var rel: Vector2 = mm.position - origin
			# Stage previews boss facing left (-1), so local offset_x flips sign.
			var new_off: Vector2 = Vector2(roundf(-rel.x), roundf(rel.y))
			move_def.hitboxes[_dragging_hitbox_idx]["offset_x"] = new_off.x
			move_def.hitboxes[_dragging_hitbox_idx]["offset_y"] = new_off.y
			hitbox_moved.emit(_dragging_hitbox_idx, new_off)
			queue_redraw()
		elif _dragging_ghost == "player":
			_ghost_player_offset = mm.position - _get_stage_origin()
			queue_redraw()
		elif _dragging_ghost == "node":
			_ghost_node_offset = mm.position - _get_stage_origin()
			queue_redraw()


func _begin_drag(click_pos: Vector2, boss_origin: Vector2) -> void:
	# 1. Check hitboxes first (unless hitboxes track is padlocked)
	if not move_def.is_track_locked("hitboxes"):
		for i: int in range(move_def.hitboxes.size()):
			var hb: Dictionary = move_def.hitboxes[i]
			var center: Vector2 = (
				boss_origin
				+ Vector2(-float(hb.get("offset_x", 0.0)), float(hb.get("offset_y", 0.0)))
			)
			var pick_r: float = maxf(24.0, float(hb.get("radius", 40.0)))
			if click_pos.distance_to(center) <= pick_r:
				selected_hitbox_idx = i
				_dragging_hitbox_idx = i
				hitbox_selected.emit(i)
				queue_redraw()
				return

	# 2. Check ghost astronaut / ghost teleport node for dodge-distance checking
	if show_ghost_player:
		var base: Vector2 = _get_stage_origin()
		if click_pos.distance_to(base + _ghost_node_offset) <= 22.0:
			_dragging_ghost = "node"
			return
		if click_pos.distance_to(base + _ghost_player_offset) <= 24.0:
			_dragging_ghost = "player"
			return


func _draw() -> void:
	# Dark blueprint background + 32px tile grid
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.045, 0.06, 0.105), true)
	var step: float = 32.0
	var base: Vector2 = _get_stage_origin()
	var floor_y: float = base.y + (boss_def.body_height * 0.5 if boss_def != null else 22.0)

	var x: float = fmod(base.x, step)
	while x < size.x:
		draw_line(Vector2(x, 0.0), Vector2(x, size.y), Color(0.22, 0.34, 0.48, 0.14), 1.0)
		x += step
	var y: float = fmod(floor_y, step)
	while y < size.y:
		draw_line(Vector2(0.0, y), Vector2(size.x, y), Color(0.22, 0.34, 0.48, 0.14), 1.0)
		y += step

	# Arena floor line
	draw_rect(
		Rect2(Vector2(0.0, floor_y), Vector2(size.x, size.y - floor_y)),
		Color(0.12, 0.17, 0.26),
		true
	)
	draw_line(Vector2(0.0, floor_y), Vector2(size.x, floor_y), Color(0.32, 0.78, 0.88, 0.85), 2.0)

	if boss_def == null or move_def == null:
		return

	# Onion-skin ghosts (6 frames before and after current playhead)
	if show_onion_skin:
		var prev_f: int = current_frame - 6
		if prev_f >= 0:
			BossMoveRenderer.draw_boss_frame(
				self,
				base + _simulate_motion_offset(prev_f),
				boss_def,
				move_def,
				prev_f,
				-1.0,
				BossMoveRenderer.ViewMode.WIREFRAME,
				false,
				-1,
				0.24
			)
		var next_f: int = current_frame + 6
		if next_f < move_def.get_total_frames():
			BossMoveRenderer.draw_boss_frame(
				self,
				base + _simulate_motion_offset(next_f),
				boss_def,
				move_def,
				next_f,
				-1.0,
				BossMoveRenderer.ViewMode.WIREFRAME,
				false,
				-1,
				0.18
			)

	var boss_origin: Vector2 = base + _simulate_motion_offset(current_frame)

	# Draw boss at current frame (facing left toward ghost astronaut)
	BossMoveRenderer.draw_boss_frame(
		self,
		boss_origin,
		boss_def,
		move_def,
		current_frame,
		-1.0,
		view_mode,
		false,
		selected_hitbox_idx,
		1.0
	)

	# Draw projectile fan preview rays near spawn frame
	_draw_projectile_previews(boss_origin)

	# Draw draggable Ghost Astronaut + Ghost Teleport Node for dodge fairness verification
	if show_ghost_player:
		_draw_ghost_dodge_overlay(base)


func _draw_projectile_previews(boss_origin: Vector2) -> void:
	for event: Dictionary in move_def.projectiles:
		var spawn_f: int = int(event.get("spawn_frame", move_def.windup_frames))
		if current_frame < spawn_f - 10 or current_frame > spawn_f + 24:
			continue
		var count: int = maxi(1, int(event.get("count", 1)))
		var spread_rad: float = deg_to_rad(float(event.get("spread_deg", 24.0)))
		var speed: float = float(event.get("speed", 420.0))
		var col: Color = Color.from_string(
			str(event.get("color_hex", "#ff8c38")), Color(1.0, 0.55, 0.22)
		)
		var base_dir: Vector2 = Vector2.LEFT
		if str(event.get("pattern", "aimed")) != "horizontal" and show_ghost_player:
			var aim_vec: Vector2 = (_get_stage_origin() + _ghost_player_offset) - boss_origin
			if aim_vec.length() > 8.0:
				base_dir = aim_vec.normalized()

		var elapsed_s: float = maxf(0.0, float(current_frame - spawn_f) / BossMoveDefinition.FPS)
		for k: int in range(count):
			var off_ang: float = 0.0
			if count > 1:
				off_ang = (float(k) / float(count - 1) - 0.5) * spread_rad
			var dir: Vector2 = base_dir.rotated(off_ang)
			draw_line(
				boss_origin, boss_origin + dir * 180.0, Color(col.r, col.g, col.b, 0.35), 1.5, true
			)
			if current_frame >= spawn_f:
				var bolt_pos: Vector2 = boss_origin + dir * (20.0 + speed * elapsed_s * 0.55)
				draw_circle(bolt_pos, 5.0, col)
				draw_circle(bolt_pos, 2.2, Color(1.0, 1.0, 1.0))


func _draw_ghost_dodge_overlay(base: Vector2) -> void:
	var p_pos: Vector2 = base + _ghost_player_offset
	var n_pos: Vector2 = base + _ghost_node_offset
	# Dashed tether between ghost astronaut and ghost teleport node
	draw_line(p_pos, n_pos, Color(0.28, 0.92, 1.0, 0.35), 1.5, true)
	# Ghost astronaut hull (20x28)
	var p_rect: Rect2 = Rect2(p_pos - Vector2(10.0, 14.0), Vector2(20.0, 28.0))
	draw_rect(p_rect, Color(0.30, 0.88, 1.0, 0.22), true)
	draw_rect(p_rect, Color(0.45, 0.95, 1.0, 0.78), false, 1.5)
	# Ghost teleport beacon
	draw_arc(n_pos, 11.0, 0.0, TAU, 20, Color(0.35, 0.96, 1.0, 0.85), 1.6, true)
	draw_circle(n_pos, 3.2, Color(0.70, 0.99, 1.0, 0.95))
