class_name MoveTrackInspector
extends VBoxContainer

## Right-hand Track Inspector for Boss Studio.
## Edits timing, telegraph, motion, hitboxes, projectiles, and art tracks on a
## BossMoveDefinition while respecting opt-in track padlocks (`locked_tracks`).

signal move_modified
signal track_focused(track_name: String)
signal import_png_requested

const MOTION_MODES: Array[String] = ["none", "charge", "leap", "backstep"]
const TELEGRAPH_STYLES: Array[String] = ["ring", "lane", "arc", "burst"]
const TELEGRAPH_COLORS: Array[Dictionary] = [
	{"name": "Crimson", "hex": "#ff384e"},
	{"name": "Ember", "hex": "#ff5528"},
	{"name": "Amber", "hex": "#ffb732"},
	{"name": "Magenta", "hex": "#ff2f92"},
	{"name": "Cyan", "hex": "#2ee8ff"},
]
const PROJ_PATTERNS: Array[String] = ["aimed", "fan", "horizontal"]

var move_def: BossMoveDefinition = null
var selected_hitbox_idx: int = 0
var selected_proj_idx: int = 0

var _suppress: bool = false


func bind_move(move: BossMoveDefinition, hb_idx: int = 0) -> void:
	move_def = move
	selected_hitbox_idx = hb_idx
	if move_def != null and not move_def.hitboxes.is_empty():
		selected_hitbox_idx = clampi(selected_hitbox_idx, 0, move_def.hitboxes.size() - 1)
	else:
		selected_hitbox_idx = -1
	if move_def != null and not move_def.projectiles.is_empty():
		selected_proj_idx = clampi(selected_proj_idx, 0, move_def.projectiles.size() - 1)
	else:
		selected_proj_idx = -1
	rebuild_ui()


func rebuild_ui() -> void:
	for child: Node in get_children():
		child.queue_free()
	if move_def == null:
		return

	_suppress = true
	add_theme_constant_override("separation", 6)
	_build_timing_section()
	_build_telegraph_section()
	_build_motion_section()
	_build_hitboxes_section()
	_build_projectiles_section()
	_build_art_section()
	_suppress = false


func _build_timing_section() -> void:
	var locked: bool = move_def.is_track_locked("timing")
	_add_header("Timing (60 FPS)", "timing", locked)
	_add_int_slider(
		"Windup Frames",
		move_def.windup_frames,
		6,
		90,
		locked,
		func(v: int) -> void:
			move_def.windup_frames = v
			_emit_mod("timing")
	)
	_add_int_slider(
		"Active Frames",
		move_def.active_frames,
		4,
		60,
		locked,
		func(v: int) -> void:
			move_def.active_frames = v
			_emit_mod("timing")
	)
	_add_int_slider(
		"Recovery (Punish)",
		move_def.recovery_frames,
		6,
		90,
		locked,
		func(v: int) -> void:
			move_def.recovery_frames = v
			_emit_mod("timing")
	)


func _build_telegraph_section() -> void:
	var locked: bool = move_def.is_track_locked("telegraph")
	_add_header("Telegraph", "telegraph", locked)
	_add_option_row(
		"Style",
		TELEGRAPH_STYLES,
		maxi(0, TELEGRAPH_STYLES.find(move_def.telegraph_style)),
		locked,
		func(idx: int) -> void:
			move_def.telegraph_style = TELEGRAPH_STYLES[idx]
			_emit_mod("telegraph")
	)

	var color_names: Array[String] = []
	var color_idx: int = 0
	for i: int in range(TELEGRAPH_COLORS.size()):
		color_names.append(TELEGRAPH_COLORS[i]["name"] as String)
		if (
			(TELEGRAPH_COLORS[i]["hex"] as String).to_lower()
			== move_def.telegraph_color_hex.to_lower()
		):
			color_idx = i
	_add_option_row(
		"Color",
		color_names,
		color_idx,
		locked,
		func(idx: int) -> void:
			move_def.telegraph_color_hex = TELEGRAPH_COLORS[idx]["hex"] as String
			_emit_mod("telegraph")
	)

	_add_float_slider(
		"Radius",
		move_def.telegraph_radius,
		24.0,
		220.0,
		2.0,
		locked,
		func(v: float) -> void:
			move_def.telegraph_radius = v
			_emit_mod("telegraph")
	)
	_add_float_slider(
		"Lane Length",
		move_def.telegraph_length,
		60.0,
		420.0,
		5.0,
		locked,
		func(v: float) -> void:
			move_def.telegraph_length = v
			_emit_mod("telegraph")
	)
	_add_float_slider(
		"Lane Width",
		move_def.telegraph_width,
		16.0,
		110.0,
		2.0,
		locked,
		func(v: float) -> void:
			move_def.telegraph_width = v
			_emit_mod("telegraph")
	)


func _build_motion_section() -> void:
	var locked: bool = move_def.is_track_locked("motion")
	_add_header("Motion", "motion", locked)
	_add_option_row(
		"Mode",
		MOTION_MODES,
		maxi(0, MOTION_MODES.find(move_def.motion_mode)),
		locked,
		func(idx: int) -> void:
			move_def.motion_mode = MOTION_MODES[idx]
			_emit_mod("motion")
	)
	_add_float_slider(
		"Speed X",
		move_def.motion_speed_x,
		0.0,
		720.0,
		10.0,
		locked,
		func(v: float) -> void:
			move_def.motion_speed_x = v
			_emit_mod("motion")
	)
	_add_float_slider(
		"Leap Vel Y",
		move_def.motion_speed_y,
		-760.0,
		0.0,
		10.0,
		locked,
		func(v: float) -> void:
			move_def.motion_speed_y = v
			_emit_mod("motion")
	)
	_add_int_slider(
		"Aim Lock Frame",
		move_def.track_player_until_frame,
		0,
		60,
		locked,
		func(v: int) -> void:
			move_def.track_player_until_frame = v
			_emit_mod("motion")
	)


func _build_hitboxes_section() -> void:
	var locked: bool = move_def.is_track_locked("hitboxes")
	_add_header("Hitboxes (Drag on Canvas)", "hitboxes", locked)

	var btn_row: HBoxContainer = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 4)
	add_child(btn_row)
	btn_row.add_child(_make_btn("+ Circle", locked, func() -> void: _add_hitbox("circle")))
	btn_row.add_child(_make_btn("+ Box", locked, func() -> void: _add_hitbox("box")))
	btn_row.add_child(_make_btn("Del", locked or selected_hitbox_idx < 0, _delete_selected_hitbox))

	if move_def.hitboxes.is_empty():
		var empty_lbl: Label = Label.new()
		empty_lbl.text = "No hitboxes on this move."
		empty_lbl.add_theme_font_size_override("font_size", 11)
		add_child(empty_lbl)
		return

	if selected_hitbox_idx < 0 or selected_hitbox_idx >= move_def.hitboxes.size():
		selected_hitbox_idx = 0
	var hb: Dictionary = move_def.hitboxes[selected_hitbox_idx]

	var hb_names: Array[String] = []
	for i: int in range(move_def.hitboxes.size()):
		hb_names.append("#%d %s" % [i + 1, str(move_def.hitboxes[i].get("id", "hb"))])
	_add_option_row(
		"Active HB",
		hb_names,
		selected_hitbox_idx,
		false,
		func(idx: int) -> void:
			selected_hitbox_idx = idx
			rebuild_ui()
			_emit_mod("hitboxes")
	)

	_add_float_slider(
		"Offset X",
		float(hb.get("offset_x", 0.0)),
		-160.0,
		160.0,
		2.0,
		locked,
		func(v: float) -> void:
			hb["offset_x"] = v
			_emit_mod("hitboxes")
	)
	_add_float_slider(
		"Offset Y",
		float(hb.get("offset_y", 0.0)),
		-140.0,
		140.0,
		2.0,
		locked,
		func(v: float) -> void:
			hb["offset_y"] = v
			_emit_mod("hitboxes")
	)
	if str(hb.get("shape", "circle")) == "box":
		_add_float_slider(
			"Box Width",
			float(hb.get("width", 48.0)),
			12.0,
			220.0,
			2.0,
			locked,
			func(v: float) -> void:
				hb["width"] = v
				_emit_mod("hitboxes")
		)
		_add_float_slider(
			"Box Height",
			float(hb.get("height", 36.0)),
			12.0,
			180.0,
			2.0,
			locked,
			func(v: float) -> void:
				hb["height"] = v
				_emit_mod("hitboxes")
		)
	else:
		_add_float_slider(
			"Radius",
			float(hb.get("radius", 48.0)),
			12.0,
			180.0,
			2.0,
			locked,
			func(v: float) -> void:
				hb["radius"] = v
				_emit_mod("hitboxes")
		)

	var total: int = move_def.get_total_frames()
	_add_int_slider(
		"Start Frame",
		int(hb.get("start_frame", move_def.windup_frames)),
		0,
		total,
		locked,
		func(v: int) -> void:
			hb["start_frame"] = v
			_emit_mod("hitboxes")
	)
	_add_int_slider(
		"End Frame",
		int(hb.get("end_frame", move_def.get_recovery_start_frame())),
		1,
		total,
		locked,
		func(v: int) -> void:
			hb["end_frame"] = v
			_emit_mod("hitboxes")
	)

	var disrupt_chk: CheckBox = CheckBox.new()
	disrupt_chk.text = "Disrupts player's Teleport Node"
	disrupt_chk.button_pressed = bool(hb.get("disrupts_teleport_node", false))
	disrupt_chk.disabled = locked
	disrupt_chk.focus_mode = Control.FOCUS_NONE
	disrupt_chk.add_theme_font_size_override("font_size", 11)
	disrupt_chk.toggled.connect(
		func(on: bool) -> void:
			if _suppress:
				return
			hb["disrupts_teleport_node"] = on
			_emit_mod("hitboxes")
	)
	add_child(disrupt_chk)


func _build_projectiles_section() -> void:
	var locked: bool = move_def.is_track_locked("projectiles")
	_add_header("Projectiles", "projectiles", locked)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	add_child(row)
	row.add_child(_make_btn("+ Volley", locked, _add_projectile))
	row.add_child(_make_btn("Del", locked or selected_proj_idx < 0, _delete_selected_proj))

	if move_def.projectiles.is_empty():
		var lbl: Label = Label.new()
		lbl.text = "No projectiles on this move."
		lbl.add_theme_font_size_override("font_size", 11)
		add_child(lbl)
		return

	if selected_proj_idx < 0 or selected_proj_idx >= move_def.projectiles.size():
		selected_proj_idx = 0
	var ev: Dictionary = move_def.projectiles[selected_proj_idx]

	_add_option_row(
		"Pattern",
		PROJ_PATTERNS,
		maxi(0, PROJ_PATTERNS.find(str(ev.get("pattern", "fan")))),
		locked,
		func(idx: int) -> void:
			ev["pattern"] = PROJ_PATTERNS[idx]
			_emit_mod("projectiles")
	)
	_add_int_slider(
		"Spawn Frame",
		int(ev.get("spawn_frame", move_def.windup_frames)),
		0,
		move_def.get_total_frames(),
		locked,
		func(v: int) -> void:
			ev["spawn_frame"] = v
			_emit_mod("projectiles")
	)
	_add_int_slider(
		"Bolt Count",
		int(ev.get("count", 3)),
		1,
		9,
		locked,
		func(v: int) -> void:
			ev["count"] = v
			_emit_mod("projectiles")
	)
	_add_float_slider(
		"Spread (deg)",
		float(ev.get("spread_deg", 28.0)),
		0.0,
		140.0,
		2.0,
		locked,
		func(v: float) -> void:
			ev["spread_deg"] = v
			_emit_mod("projectiles")
	)
	_add_float_slider(
		"Bolt Speed",
		float(ev.get("speed", 420.0)),
		160.0,
		820.0,
		10.0,
		locked,
		func(v: float) -> void:
			ev["speed"] = v
			_emit_mod("projectiles")
	)


func _build_art_section() -> void:
	var locked: bool = move_def.is_track_locked("art")
	_add_header("Art & Sprite Import", "art", locked)

	var btn_row: HBoxContainer = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 4)
	add_child(btn_row)
	btn_row.add_child(_make_btn("Import PNG", locked, func() -> void: import_png_requested.emit()))
	btn_row.add_child(
		_make_btn("Clear Art", locked or move_def.runtime_texture == null, _clear_move_art)
	)
	_add_float_slider(
		"Art Scale",
		move_def.art_scale,
		0.15,
		3.0,
		0.05,
		locked,
		func(v: float) -> void:
			move_def.art_scale = v
			_emit_mod("art")
	)


func _clear_move_art() -> void:
	if move_def == null:
		return
	move_def.runtime_texture = null
	move_def.art_sprite_path = ""
	_emit_mod("art")
	rebuild_ui()


func _add_hitbox(shape_type: String) -> void:
	var hb: Dictionary = {
		"id": "hb_%d" % (move_def.hitboxes.size() + 1),
		"shape": shape_type,
		"offset_x": 30.0,
		"offset_y": 0.0,
		"radius": 52.0,
		"width": 56.0,
		"height": 42.0,
		"start_frame": move_def.get_active_start_frame(),
		"end_frame": move_def.get_recovery_start_frame(),
		"damage": 1.0,
		"knockback_x": 280.0,
		"knockback_y": -240.0,
		"disrupts_teleport_node": false,
	}
	move_def.hitboxes.append(hb)
	selected_hitbox_idx = move_def.hitboxes.size() - 1
	rebuild_ui()
	_emit_mod("hitboxes")


func _delete_selected_hitbox() -> void:
	if selected_hitbox_idx < 0 or selected_hitbox_idx >= move_def.hitboxes.size():
		return
	move_def.hitboxes.remove_at(selected_hitbox_idx)
	selected_hitbox_idx = mini(selected_hitbox_idx, move_def.hitboxes.size() - 1)
	rebuild_ui()
	_emit_mod("hitboxes")


func _add_projectile() -> void:
	(
		move_def
		. projectiles
		. append(
			{
				"spawn_frame": move_def.get_active_start_frame(),
				"pattern": "fan",
				"count": 3,
				"spread_deg": 28.0,
				"speed": 420.0,
				"damage": 1.0,
				"color_hex": "#ff8c38",
			}
		)
	)
	selected_proj_idx = move_def.projectiles.size() - 1
	rebuild_ui()
	_emit_mod("projectiles")


func _delete_selected_proj() -> void:
	if selected_proj_idx < 0 or selected_proj_idx >= move_def.projectiles.size():
		return
	move_def.projectiles.remove_at(selected_proj_idx)
	selected_proj_idx = mini(selected_proj_idx, move_def.projectiles.size() - 1)
	rebuild_ui()
	_emit_mod("projectiles")


func _add_header(title: String, track_key: String, locked: bool) -> void:
	add_child(HSeparator.new())
	var lbl: Label = Label.new()
	lbl.text = "%s%s" % [title.to_upper(), "  [LOCKED]" if locked else ""]
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override(
		"font_color", Color(1.0, 0.56, 0.30) if locked else Color(1.0, 0.84, 0.38)
	)
	lbl.gui_input.connect(
		func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
				track_focused.emit(track_key)
	)
	add_child(lbl)


func _add_int_slider(
	label_text: String, val: int, min_v: int, max_v: int, disabled: bool, on_change: Callable
) -> void:
	_add_float_slider(
		label_text,
		float(val),
		float(min_v),
		float(max_v),
		1.0,
		disabled,
		func(fv: float) -> void: on_change.call(int(roundf(fv)))
	)


func _add_float_slider(
	label_text: String,
	val: float,
	min_v: float,
	max_v: float,
	step_v: float,
	disabled: bool,
	on_change: Callable
) -> void:
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	add_child(box)

	var top: HBoxContainer = HBoxContainer.new()
	box.add_child(top)

	var name_lbl: Label = Label.new()
	name_lbl.text = label_text
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.add_theme_font_size_override("font_size", 11)
	top.add_child(name_lbl)

	var val_lbl: Label = Label.new()
	val_lbl.text = ("%.2f" % val) if step_v < 1.0 else ("%.0f" % val)
	val_lbl.add_theme_font_size_override("font_size", 11)
	val_lbl.add_theme_color_override("font_color", Color(0.55, 0.95, 1.0))
	top.add_child(val_lbl)

	var slider: HSlider = HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step_v
	slider.value = val
	slider.editable = not disabled
	slider.focus_mode = Control.FOCUS_NONE
	slider.value_changed.connect(
		func(nv: float) -> void:
			if _suppress:
				return
			val_lbl.text = ("%.2f" % nv) if step_v < 1.0 else ("%.0f" % nv)
			on_change.call(nv)
	)
	box.add_child(slider)


func _add_option_row(
	label_text: String, items: Array[String], selected_idx: int, disabled: bool, on_select: Callable
) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	add_child(row)
	var lbl: Label = Label.new()
	lbl.text = label_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 11)
	row.add_child(lbl)

	var opt: OptionButton = OptionButton.new()
	opt.focus_mode = Control.FOCUS_NONE
	opt.disabled = disabled
	for item: String in items:
		opt.add_item(item)
	opt.selected = clampi(selected_idx, 0, maxi(0, items.size() - 1))
	opt.item_selected.connect(
		func(idx: int) -> void:
			if not _suppress:
				on_select.call(idx)
	)
	row.add_child(opt)


func _make_btn(text: String, disabled: bool, callback: Callable) -> Button:
	var btn: Button = Button.new()
	btn.text = text
	btn.disabled = disabled
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(callback)
	return btn


func _emit_mod(track_name: String) -> void:
	track_focused.emit(track_name)
	move_modified.emit()
