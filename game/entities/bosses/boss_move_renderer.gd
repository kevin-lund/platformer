class_name BossMoveRenderer
extends RefCounted

## Shared visual renderer used by both BossActor (live arena) and MovePreviewCanvas
## (Boss Studio) so wireframes, telegraphs, hitboxes, and custom art stay 100% consistent.

enum ViewMode {
	WIREFRAME,
	FULL_ART,
	COMPOSITE,
}


static func draw_boss_frame(
	canvas: CanvasItem,
	origin: Vector2,
	boss: BossDefinition,
	move: BossMoveDefinition,
	frame: int,
	facing: float,
	view_mode: ViewMode,
	hit_flash: bool = false,
	selected_hitbox_idx: int = -1,
	alpha_mult: float = 1.0
) -> void:
	var dir: float = 1.0 if facing >= 0.0 else -1.0
	var body_w: float = boss.body_width if boss != null else 36.0
	var body_h: float = boss.body_height if boss != null else 44.0
	var hull: Rect2 = Rect2(origin - Vector2(body_w * 0.5, body_h * 0.5), Vector2(body_w, body_h))

	# 1. Telegraph (drawn behind boss during windup frames)
	if move != null and frame >= 0 and frame < move.windup_frames:
		_draw_telegraph(canvas, origin, move, frame, dir, alpha_mult)

	# 2. Art / Boss silhouette
	var show_art: bool = view_mode == ViewMode.FULL_ART or view_mode == ViewMode.COMPOSITE
	var show_wire: bool = view_mode == ViewMode.WIREFRAME or view_mode == ViewMode.COMPOSITE

	if show_art and move != null and move.runtime_texture != null:
		_draw_imported_art(canvas, origin, move, dir, hit_flash, alpha_mult)
	else:
		_draw_procedural_body(
			canvas,
			hull,
			origin,
			boss,
			move,
			dir,
			hit_flash,
			view_mode == ViewMode.WIREFRAME,
			alpha_mult
		)

	# 3. Hurtbox outline (green) in Wireframe / Composite modes
	if show_wire:
		canvas.draw_rect(hull, Color(0.26, 0.96, 0.52, 0.85 * alpha_mult), false, 1.8)

	# 4. Active Hitboxes (red / magenta for node-disrupting hitboxes)
	if move != null:
		for i: int in range(move.hitboxes.size()):
			var hb: Dictionary = move.hitboxes[i]
			var s_frame: int = int(hb.get("start_frame", move.windup_frames))
			var e_frame: int = int(hb.get("end_frame", move.get_recovery_start_frame()))
			var is_active: bool = frame >= s_frame and frame < e_frame
			var is_selected: bool = i == selected_hitbox_idx
			if is_active or (show_wire and is_selected):
				_draw_hitbox(canvas, origin, hb, dir, is_active, is_selected, show_wire, alpha_mult)


static func _draw_telegraph(
	canvas: CanvasItem,
	origin: Vector2,
	move: BossMoveDefinition,
	frame: int,
	dir: float,
	alpha_mult: float
) -> void:
	var progress: float = clampf(float(frame) / float(maxi(1, move.windup_frames)), 0.0, 1.0)
	var base: Color = Color.from_string(move.telegraph_color_hex, Color(1.0, 0.24, 0.32))
	var fill_col: Color = Color(base.r, base.g, base.b, 0.14 * alpha_mult)
	var prog_col: Color = Color(base.r, base.g, base.b, (0.20 + 0.18 * progress) * alpha_mult)
	var edge_col: Color = Color(base.r, base.g, base.b, 0.90 * alpha_mult)

	match move.telegraph_style:
		"ring":
			canvas.draw_circle(origin, move.telegraph_radius, fill_col)
			if move.telegraph_show_fill:
				canvas.draw_circle(origin, move.telegraph_radius * progress, prog_col)
			canvas.draw_arc(origin, move.telegraph_radius, 0.0, TAU, 36, edge_col, 2.2, true)
		"lane":
			var length: float = move.telegraph_length
			var half_w: float = move.telegraph_width * 0.5
			var x_start: float = origin.x if dir > 0.0 else origin.x - length
			var lane_rect: Rect2 = Rect2(
				Vector2(x_start, origin.y - half_w), Vector2(length, move.telegraph_width)
			)
			canvas.draw_rect(lane_rect, fill_col, true)
			if move.telegraph_show_fill:
				var fill_len: float = length * progress
				var fx: float = origin.x if dir > 0.0 else origin.x - fill_len
				canvas.draw_rect(
					Rect2(Vector2(fx, origin.y - half_w), Vector2(fill_len, move.telegraph_width)),
					prog_col,
					true
				)
			canvas.draw_rect(lane_rect, edge_col, false, 2.0)
			var tip: Vector2 = origin + Vector2(dir * length, 0.0)
			canvas.draw_line(origin, tip, edge_col, 2.4, true)
			canvas.draw_line(tip, tip + Vector2(-dir * 12.0, -8.0), edge_col, 2.4, true)
			canvas.draw_line(tip, tip + Vector2(-dir * 12.0, 8.0), edge_col, 2.4, true)
		"arc":
			var base_angle: float = 0.0 if dir > 0.0 else PI
			var half_span: float = 0.58
			canvas.draw_arc(
				origin,
				move.telegraph_radius,
				base_angle - half_span,
				base_angle + half_span,
				24,
				edge_col,
				3.0,
				true
			)
			if move.telegraph_show_fill:
				canvas.draw_arc(
					origin,
					move.telegraph_radius * progress,
					base_angle - half_span,
					base_angle + half_span,
					20,
					prog_col,
					5.0,
					true
				)
			canvas.draw_line(
				origin,
				origin + Vector2.from_angle(base_angle - half_span) * move.telegraph_radius,
				edge_col,
				1.6,
				true
			)
			canvas.draw_line(
				origin,
				origin + Vector2.from_angle(base_angle + half_span) * move.telegraph_radius,
				edge_col,
				1.6,
				true
			)
		_:
			# burst
			var r: float = move.telegraph_radius
			canvas.draw_circle(origin, r * (0.45 + 0.55 * progress), prog_col)
			canvas.draw_arc(origin, r, 0.0, TAU, 28, edge_col, 2.2, true)
			for k: int in range(8):
				var ang: float = float(k) * (TAU / 8.0)
				var inner: Vector2 = origin + Vector2.from_angle(ang) * (r * 0.45)
				var outer: Vector2 = (
					origin + Vector2.from_angle(ang) * (r * (0.65 + 0.35 * progress))
				)
				canvas.draw_line(inner, outer, edge_col, 2.0, true)


static func _draw_imported_art(
	canvas: CanvasItem,
	origin: Vector2,
	move: BossMoveDefinition,
	dir: float,
	hit_flash: bool,
	alpha_mult: float
) -> void:
	var tex: Texture2D = move.runtime_texture
	if tex == null:
		return
	var tex_size: Vector2 = tex.get_size() * maxf(0.05, move.art_scale)
	var draw_pos: Vector2 = origin + Vector2(move.art_offset_x * dir, move.art_offset_y)
	var rect: Rect2 = Rect2(draw_pos - tex_size * 0.5, tex_size)
	if dir < 0.0:
		rect = Rect2(
			Vector2(draw_pos.x + tex_size.x * 0.5, draw_pos.y - tex_size.y * 0.5),
			Vector2(-tex_size.x, tex_size.y)
		)
	var modulate: Color = (
		Color(1.0, 1.0, 1.0, alpha_mult) if hit_flash else Color(1.0, 1.0, 1.0, alpha_mult)
	)
	canvas.draw_texture_rect(tex, rect, false, modulate)


static func _draw_procedural_body(
	canvas: CanvasItem,
	hull: Rect2,
	origin: Vector2,
	boss: BossDefinition,
	move: BossMoveDefinition,
	dir: float,
	hit_flash: bool,
	wireframe_only: bool,
	alpha_mult: float
) -> void:
	var col_hex: String = (
		move.art_tint_hex
		if move != null and move.art_tint_hex != ""
		else (boss.base_color_hex if boss != null else "#9d347d")
	)
	var body_col: Color = Color.from_string(col_hex, Color(0.62, 0.22, 0.52))
	if hit_flash:
		body_col = Color(1.0, 1.0, 1.0)
	body_col.a = (0.28 if wireframe_only else 0.94) * alpha_mult
	canvas.draw_rect(hull, body_col, true)
	canvas.draw_rect(hull, Color(1.0, 0.78, 0.92, 0.65 * alpha_mult), false, 1.5)

	# Glowing alien sentinel visor/core
	var eye_x: float = origin.x + (6.0 if dir >= 0.0 else -13.0)
	canvas.draw_rect(
		Rect2(Vector2(eye_x, origin.y - 10.0), Vector2(7.0, 5.0)),
		Color(1.0, 0.92, 0.38, alpha_mult),
		true
	)


static func _draw_hitbox(
	canvas: CanvasItem,
	origin: Vector2,
	hb: Dictionary,
	dir: float,
	is_active: bool,
	is_selected: bool,
	show_wire: bool,
	alpha_mult: float
) -> void:
	var center: Vector2 = (
		origin + Vector2(float(hb.get("offset_x", 0.0)) * dir, float(hb.get("offset_y", 0.0)))
	)
	var disrupts: bool = bool(hb.get("disrupts_teleport_node", false))
	var base: Color = Color(1.0, 0.25, 0.85) if disrupts else Color(1.0, 0.28, 0.24)
	var fill_a: float = (0.42 if is_active else 0.14) * alpha_mult
	var edge_a: float = (0.98 if is_selected else (0.90 if is_active else 0.55)) * alpha_mult
	var stroke: float = 3.0 if is_selected else (2.4 if is_active else 1.5)

	if str(hb.get("shape", "circle")) == "box":
		var size: Vector2 = Vector2(float(hb.get("width", 48.0)), float(hb.get("height", 36.0)))
		var rect: Rect2 = Rect2(center - size * 0.5, size)
		canvas.draw_rect(rect, Color(base.r, base.g, base.b, fill_a), true)
		if show_wire or is_active:
			canvas.draw_rect(rect, Color(base.r, base.g, base.b, edge_a), false, stroke)
	else:
		var r: float = float(hb.get("radius", 48.0))
		canvas.draw_circle(center, r, Color(base.r, base.g, base.b, fill_a))
		if show_wire or is_active:
			canvas.draw_arc(
				center, r, 0.0, TAU, 32, Color(base.r, base.g, base.b, edge_a), stroke, true
			)
