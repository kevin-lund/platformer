class_name MoveTimelineBar
extends Control

## Interactive 60 FPS Multi-Track Timeline for Boss Studio.
## Displays Timing (Windup/Active/Recovery), Telegraph, Motion, Hitboxes, and Projectiles
## with click-to-focus tracks, opt-in track padlocks, and smooth playhead scrubbing.

signal frame_scrubbed(new_frame: int)
signal track_selected(track_name: String)
signal track_lock_toggled(track_name: String, locked: bool)

const TRACKS: Array[String] = ["timing", "telegraph", "motion", "hitboxes", "projectiles"]
const LABEL_COL_W: float = 112.0
const LOCK_COL_W: float = 26.0
const HEADER_H: float = 20.0
const ROW_H: float = 22.0

var move_def: BossMoveDefinition = null
var playhead_frame: int = 0
var active_track: String = "telegraph"

var _scrubbing: bool = false


func _ready() -> void:
	custom_minimum_size = Vector2(460.0, HEADER_H + float(TRACKS.size()) * ROW_H + 8.0)


func set_timeline_state(move: BossMoveDefinition, frame: int, focused_track: String) -> void:
	move_def = move
	playhead_frame = frame
	active_track = focused_track
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if move_def == null:
		return
	var track_left: float = LABEL_COL_W + LOCK_COL_W

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var row_idx: int = int(floor((mb.position.y - HEADER_H) / ROW_H))
				if row_idx >= 0 and row_idx < TRACKS.size():
					var t_name: String = TRACKS[row_idx]
					if mb.position.x < LOCK_COL_W:
						var next_lock: bool = not move_def.is_track_locked(t_name)
						move_def.set_track_locked(t_name, next_lock)
						track_lock_toggled.emit(t_name, next_lock)
						queue_redraw()
						return
					active_track = t_name
					track_selected.emit(t_name)
				if mb.position.x >= track_left:
					_scrubbing = true
					_scrub_from_x(mb.position.x)
				queue_redraw()
			else:
				_scrubbing = false
	elif event is InputEventMouseMotion and _scrubbing:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_scrub_from_x(mm.position.x)


func _scrub_from_x(mouse_x: float) -> void:
	var track_left: float = LABEL_COL_W + LOCK_COL_W
	var usable_w: float = maxf(10.0, size.x - track_left - 8.0)
	var ratio: float = clampf((mouse_x - track_left) / usable_w, 0.0, 1.0)
	var total: int = move_def.get_total_frames()
	var frame: int = clampi(int(roundf(ratio * float(total - 1))), 0, total - 1)
	playhead_frame = frame
	frame_scrubbed.emit(frame)
	queue_redraw()


func _frame_to_x(frame: int) -> float:
	var track_left: float = LABEL_COL_W + LOCK_COL_W
	var usable_w: float = maxf(10.0, size.x - track_left - 8.0)
	var total: int = maxi(1, move_def.get_total_frames())
	return track_left + (float(frame) / float(total)) * usable_w


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.055, 0.072, 0.12), true)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.24, 0.36, 0.50, 0.7), false, 1.0)
	if move_def == null:
		return

	var font: Font = ThemeDB.fallback_font
	var track_left: float = LABEL_COL_W + LOCK_COL_W
	var total: int = move_def.get_total_frames()

	# Header frame ruler ticks every 10 frames
	var f_tick: int = 0
	while f_tick <= total:
		var tx: float = _frame_to_x(f_tick)
		draw_line(Vector2(tx, 2.0), Vector2(tx, HEADER_H), Color(0.45, 0.58, 0.72, 0.5), 1.0)
		draw_string(
			font,
			Vector2(tx + 3.0, 14.0),
			"%df" % f_tick,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			10,
			Color(0.68, 0.78, 0.88)
		)
		f_tick += 10

	# Track rows
	for i: int in range(TRACKS.size()):
		var t_name: String = TRACKS[i]
		var ry: float = HEADER_H + float(i) * ROW_H
		var is_focused: bool = t_name == active_track
		var is_locked: bool = move_def.is_track_locked(t_name)

		var row_bg: Color = (
			Color(0.14, 0.24, 0.36, 0.72) if is_focused else Color(0.08, 0.10, 0.16, 0.65)
		)
		draw_rect(Rect2(Vector2(1.0, ry), Vector2(size.x - 2.0, ROW_H - 1.0)), row_bg, true)

		# Padlock indicator on far left
		var lock_txt: String = "L" if is_locked else "o"
		var lock_col: Color = Color(1.0, 0.68, 0.28) if is_locked else Color(0.45, 0.54, 0.66)
		draw_string(
			font, Vector2(8.0, ry + 15.0), lock_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, lock_col
		)

		# Track label
		var lbl_col: Color = Color(0.50, 0.95, 1.0) if is_focused else Color(0.80, 0.86, 0.92)
		draw_string(
			font,
			Vector2(LOCK_COL_W + 4.0, ry + 15.0),
			t_name.capitalize(),
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			11,
			lbl_col
		)

		_draw_track_spans(t_name, ry)

	# Vertical column separator & draggable Playhead
	draw_line(
		Vector2(track_left, 0.0), Vector2(track_left, size.y), Color(0.32, 0.45, 0.60, 0.6), 1.0
	)
	var px: float = _frame_to_x(playhead_frame)
	draw_line(Vector2(px, 0.0), Vector2(px, size.y), Color(0.38, 0.96, 1.0, 0.95), 2.0)


func _draw_track_spans(track_name: String, ry: float) -> void:
	var bar_y: float = ry + 4.0
	var bar_h: float = ROW_H - 9.0
	var w_end: int = move_def.get_active_start_frame()
	var a_end: int = move_def.get_recovery_start_frame()
	var total: int = move_def.get_total_frames()

	match track_name:
		"timing":
			_draw_span(0, w_end, bar_y, bar_h, Color(0.95, 0.68, 0.22, 0.85))
			_draw_span(w_end, a_end, bar_y, bar_h, Color(0.96, 0.28, 0.34, 0.90))
			_draw_span(a_end, total, bar_y, bar_h, Color(0.42, 0.50, 0.62, 0.75))
		"telegraph":
			_draw_span(
				0,
				w_end,
				bar_y,
				bar_h,
				Color.from_string(move_def.telegraph_color_hex, Color(1.0, 0.3, 0.38))
			)
		"motion":
			if move_def.motion_mode != "none":
				var m_start: int = 0 if move_def.motion_mode == "backstep" else w_end
				var m_end: int = w_end if move_def.motion_mode == "backstep" else a_end
				_draw_span(m_start, m_end, bar_y, bar_h, Color(0.36, 0.76, 0.98, 0.85))
		"hitboxes":
			for hb: Dictionary in move_def.hitboxes:
				var sf: int = int(hb.get("start_frame", w_end))
				var ef: int = int(hb.get("end_frame", a_end))
				var col: Color = (
					Color(1.0, 0.28, 0.85, 0.9)
					if bool(hb.get("disrupts_teleport_node", false))
					else Color(1.0, 0.32, 0.26, 0.9)
				)
				_draw_span(sf, ef, bar_y, bar_h, col)
		"projectiles":
			for ev: Dictionary in move_def.projectiles:
				var sf: int = int(ev.get("spawn_frame", w_end))
				var cx: float = _frame_to_x(sf)
				var cy: float = ry + ROW_H * 0.5
				var pts: PackedVector2Array = PackedVector2Array(
					[
						Vector2(cx, cy - 6.0),
						Vector2(cx + 6.0, cy),
						Vector2(cx, cy + 6.0),
						Vector2(cx - 6.0, cy),
					]
				)
				draw_colored_polygon(pts, Color(1.0, 0.84, 0.26, 0.95))


func _draw_span(start_f: int, end_f: int, y: float, h: float, col: Color) -> void:
	if end_f <= start_f:
		return
	var x0: float = _frame_to_x(start_f)
	var x1: float = _frame_to_x(end_f)
	draw_rect(Rect2(Vector2(x0, y), Vector2(maxf(2.0, x1 - x0), h)), col, true)
