class_name BossStudioPanel
extends PanelContainer

## Boss Studio Phase 1 Workspace — full-screen overlay docked inside the browser app.
## Features: Per-move authoring, Wireframe/Art/Composite views, 60 FPS Timeline with
## track padlocks, draggable Hitboxes, browser PNG upload, instant "Loop This Move" /
## "Fight Full Boss" arena testing, and zero-checkbox "Ask AGY (Copy Context)" export.

signal close_requested
signal loop_move_requested(move_id: String, slow_mo: bool, god_mode: bool)
signal fight_boss_requested(slow_mo: bool, god_mode: bool)
signal view_mode_changed(mode: BossMoveRenderer.ViewMode)
signal export_text_requested(title: String, body: String)

var boss_def: BossDefinition = null

var _selected_move_id: String = ""
var _recently_viewed_moves: Array[String] = []
var _active_track: String = "telegraph"
var _playhead_frame: int = 0
var _is_playing: bool = true
var _playback_speed: float = 1.0
var _frame_accum: float = 0.0
var _view_mode: BossMoveRenderer.ViewMode = BossMoveRenderer.ViewMode.COMPOSITE
var _slow_mo_fight: bool = false
var _god_mode_fight: bool = false

var _move_list: ItemList = null
var _preview_canvas: MovePreviewCanvas = null
var _timeline_bar: MoveTimelineBar = null
var _inspector: MoveTrackInspector = null
var _fairness_label: Label = null
var _play_btn: Button = null
var _status_label: Label = null
var _js_png_callback: Variant = null


func bind_boss(definition: BossDefinition) -> void:
	boss_def = definition
	_build_ui()
	if boss_def != null and not boss_def.move_ids.is_empty():
		_select_move(boss_def.move_ids[0])


func get_selected_move() -> BossMoveDefinition:
	if boss_def == null or _selected_move_id == "":
		return null
	return boss_def.get_move(_selected_move_id)


func build_agy_context_brief() -> String:
	## Zero-checkbox implicit editor context brief for Antigravity.
	var move: BossMoveDefinition = get_selected_move()
	if boss_def == null or move == null:
		return ""
	var locks_list: Array[String] = []
	for t: String in move.locked_tracks:
		locks_list.append(t)
	var recent_str: String = ", ".join(_recently_viewed_moves)
	var locks_str: String = ", ".join(locks_list)
	var header_lines: PackedStringArray = [
		"```yaml",
		"# Boss Studio — Automatic Editor Context (paste with your natural-language request)",
		"active_boss: %s" % boss_def.id,
		"selected_move: %s" % move.id,
		"recently_viewed_moves: [%s]" % recent_str,
		"active_track: %s" % _active_track,
		"playhead_frame: %d" % _playhead_frame,
		"locked_tracks: [%s]" % locks_str,
		"move_file: game/resources/bosses/%s/moves/%s.json" % [boss_def.id, move.id],
		"```",
		"",
		"# Current Move JSON (`%s.json`)" % move.id,
		"```json",
		move.to_json_text(),
		"```",
	]
	return "\n".join(header_lines)


func _process(delta: float) -> void:
	if not visible or not _is_playing:
		return
	var move: BossMoveDefinition = get_selected_move()
	if move == null:
		return
	_frame_accum += delta * BossMoveDefinition.FPS * _playback_speed
	if _frame_accum >= 1.0:
		var steps: int = int(floor(_frame_accum))
		_frame_accum -= float(steps)
		_playhead_frame = (_playhead_frame + steps) % move.get_total_frames()
		_sync_preview_and_timeline()


func _build_ui() -> void:
	for child: Node in get_children():
		child.queue_free()

	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.045, 0.06, 0.11, 0.96)
	style.border_color = Color(0.32, 0.78, 0.92, 0.65)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	add_theme_stylebox_override("panel", style)

	var outer: VBoxContainer = VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	add_child(outer)

	_build_top_header(outer)

	var cols: HBoxContainer = HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 10)
	outer.add_child(cols)

	_build_left_column(cols)
	_build_center_column(cols)
	_build_right_column(cols)


func _build_top_header(parent: VBoxContainer) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)

	var title: Label = Label.new()
	var bname: String = boss_def.display_name if boss_def != null else "No Boss"
	title.text = "BOSS STUDIO  —  %s" % bname
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color(0.45, 0.95, 1.0))
	row.add_child(title)

	row.add_child(_make_btn("Ask AGY (Copy Context)", _on_ask_agy_pressed))
	row.add_child(_make_btn("Copy Move JSON", _on_copy_json_pressed))
	row.add_child(_make_btn("Close (F2)", func() -> void: close_requested.emit()))


func _build_left_column(cols: HBoxContainer) -> void:
	var left: VBoxContainer = VBoxContainer.new()
	left.custom_minimum_size = Vector2(210.0, 0.0)
	left.add_theme_constant_override("separation", 6)
	cols.add_child(left)

	var moves_lbl: Label = Label.new()
	moves_lbl.text = "MOVES"
	moves_lbl.add_theme_font_size_override("font_size", 12)
	moves_lbl.add_theme_color_override("font_color", Color(1.0, 0.84, 0.38))
	left.add_child(moves_lbl)

	_move_list = ItemList.new()
	_move_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_move_list.focus_mode = Control.FOCUS_NONE
	_move_list.item_selected.connect(_on_move_list_selected)
	left.add_child(_move_list)
	_refresh_move_list()

	var crud_row: HBoxContainer = HBoxContainer.new()
	crud_row.add_theme_constant_override("separation", 4)
	left.add_child(crud_row)
	crud_row.add_child(_make_btn("+ New Move", _on_new_move_pressed))
	crud_row.add_child(_make_btn("Clone", _on_clone_move_pressed))

	left.add_child(HSeparator.new())
	var play_lbl: Label = Label.new()
	play_lbl.text = "LIVE ARENA TEST"
	play_lbl.add_theme_font_size_override("font_size", 12)
	play_lbl.add_theme_color_override("font_color", Color(0.55, 0.96, 1.0))
	left.add_child(play_lbl)

	left.add_child(_make_btn("▶ Loop This Move", _on_loop_move_pressed))
	left.add_child(_make_btn("⚔ Fight Full Boss", _on_fight_boss_pressed))

	var slow_chk: CheckBox = CheckBox.new()
	slow_chk.text = "0.5x Slow-Mo Fight"
	slow_chk.focus_mode = Control.FOCUS_NONE
	slow_chk.add_theme_font_size_override("font_size", 12)
	slow_chk.toggled.connect(func(on: bool) -> void: _slow_mo_fight = on)
	left.add_child(slow_chk)

	var god_chk: CheckBox = CheckBox.new()
	god_chk.text = "God Mode (No Damage)"
	god_chk.focus_mode = Control.FOCUS_NONE
	god_chk.add_theme_font_size_override("font_size", 12)
	god_chk.toggled.connect(func(on: bool) -> void: _god_mode_fight = on)
	left.add_child(god_chk)

	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.add_theme_font_size_override("font_size", 11)
	_status_label.add_theme_color_override("font_color", Color(0.72, 0.84, 0.94))
	_status_label.text = "Drag hitboxes or ghost player directly on the stage."
	left.add_child(_status_label)


func _build_center_column(cols: HBoxContainer) -> void:
	var center: VBoxContainer = VBoxContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.add_theme_constant_override("separation", 6)
	cols.add_child(center)

	# View mode & overlay toggles
	var view_bar: HBoxContainer = HBoxContainer.new()
	view_bar.add_theme_constant_override("separation", 6)
	center.add_child(view_bar)
	view_bar.add_child(
		_make_btn("Wireframe", func() -> void: _set_view_mode(BossMoveRenderer.ViewMode.WIREFRAME))
	)
	view_bar.add_child(
		_make_btn("Art", func() -> void: _set_view_mode(BossMoveRenderer.ViewMode.FULL_ART))
	)
	view_bar.add_child(
		_make_btn("Composite", func() -> void: _set_view_mode(BossMoveRenderer.ViewMode.COMPOSITE))
	)

	var onion_chk: CheckBox = CheckBox.new()
	onion_chk.text = "Onion Skin"
	onion_chk.button_pressed = true
	onion_chk.focus_mode = Control.FOCUS_NONE
	onion_chk.toggled.connect(
		func(on: bool) -> void:
			_preview_canvas.show_onion_skin = on
			_preview_canvas.queue_redraw()
	)
	view_bar.add_child(onion_chk)

	var ghost_chk: CheckBox = CheckBox.new()
	ghost_chk.text = "Ghost Dodge"
	ghost_chk.button_pressed = true
	ghost_chk.focus_mode = Control.FOCUS_NONE
	ghost_chk.toggled.connect(
		func(on: bool) -> void:
			_preview_canvas.show_ghost_player = on
			_preview_canvas.queue_redraw()
	)
	view_bar.add_child(ghost_chk)

	# Interactive Stage Canvas
	_preview_canvas = MovePreviewCanvas.new()
	_preview_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preview_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_preview_canvas.hitbox_selected.connect(_on_canvas_hitbox_selected)
	_preview_canvas.hitbox_moved.connect(_on_canvas_hitbox_moved)
	center.add_child(_preview_canvas)

	# Fairness & Transport Bar
	var transport: HBoxContainer = HBoxContainer.new()
	transport.add_theme_constant_override("separation", 6)
	center.add_child(transport)

	_play_btn = _make_btn("Pause", _on_toggle_play)
	transport.add_child(_play_btn)
	transport.add_child(_make_btn("-1f", func() -> void: _step_frame(-1)))
	transport.add_child(_make_btn("+1f", func() -> void: _step_frame(1)))
	transport.add_child(_make_btn("0.25x", func() -> void: _playback_speed = 0.25))
	transport.add_child(_make_btn("1.0x", func() -> void: _playback_speed = 1.0))

	_fairness_label = Label.new()
	_fairness_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fairness_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fairness_label.add_theme_font_size_override("font_size", 11)
	_fairness_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.42))
	transport.add_child(_fairness_label)

	# Multi-Track 60 FPS Timeline Bar
	_timeline_bar = MoveTimelineBar.new()
	_timeline_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_timeline_bar.frame_scrubbed.connect(_on_timeline_scrubbed)
	_timeline_bar.track_selected.connect(_on_track_selected)
	_timeline_bar.track_lock_toggled.connect(_on_track_lock_toggled)
	center.add_child(_timeline_bar)


func _build_right_column(cols: HBoxContainer) -> void:
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(280.0, 0.0)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cols.add_child(scroll)

	_inspector = MoveTrackInspector.new()
	_inspector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspector.move_modified.connect(_on_inspector_modified)
	_inspector.track_focused.connect(_on_track_selected)
	_inspector.import_png_requested.connect(_on_import_png_requested)
	scroll.add_child(_inspector)


func _refresh_move_list() -> void:
	if _move_list == null or boss_def == null:
		return
	_move_list.clear()
	for mid: String in boss_def.move_ids:
		var m: BossMoveDefinition = boss_def.get_move(mid)
		if m != null:
			_move_list.add_item("%s  (%s)" % [m.display_name, m.id])


func _select_move(move_id: String) -> void:
	if boss_def == null or boss_def.get_move(move_id) == null:
		return
	_selected_move_id = move_id
	_playhead_frame = 0
	var existing_idx: int = _recently_viewed_moves.find(move_id)
	if existing_idx != -1:
		_recently_viewed_moves.remove_at(existing_idx)
	_recently_viewed_moves.push_front(move_id)
	while _recently_viewed_moves.size() > 3:
		_recently_viewed_moves.pop_back()

	var list_idx: int = boss_def.move_ids.find(move_id)
	if _move_list != null and list_idx >= 0:
		_move_list.select(list_idx)

	_inspector.bind_move(get_selected_move(), 0)
	_sync_preview_and_timeline()


func _sync_preview_and_timeline() -> void:
	var move: BossMoveDefinition = get_selected_move()
	if move == null:
		return
	_playhead_frame = clampi(_playhead_frame, 0, move.get_total_frames() - 1)
	_preview_canvas.view_mode = _view_mode
	_preview_canvas.set_preview_state(
		boss_def, move, _playhead_frame, _inspector.selected_hitbox_idx
	)
	_timeline_bar.set_timeline_state(move, _playhead_frame, _active_track)
	_fairness_label.text = (
		"%s  [f%d/%d]" % [move.get_fairness_summary(), _playhead_frame, move.get_total_frames()]
	)


func _set_view_mode(mode: BossMoveRenderer.ViewMode) -> void:
	_view_mode = mode
	view_mode_changed.emit(mode)
	_sync_preview_and_timeline()


func _step_frame(delta_f: int) -> void:
	var move: BossMoveDefinition = get_selected_move()
	if move == null:
		return
	_is_playing = false
	_play_btn.text = "Play"
	var total: int = move.get_total_frames()
	_playhead_frame = posmod(_playhead_frame + delta_f, total)
	_sync_preview_and_timeline()


func _make_btn(text: String, callback: Callable) -> Button:
	var btn: Button = Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(callback)
	return btn


func _on_move_list_selected(index: int) -> void:
	if boss_def != null and index >= 0 and index < boss_def.move_ids.size():
		_select_move(boss_def.move_ids[index])


func _on_new_move_pressed() -> void:
	if boss_def == null:
		return
	var num: int = boss_def.move_ids.size() + 1
	var new_move: BossMoveDefinition = BossMoveDefinition.new()
	new_move.id = "custom_move_%d" % num
	new_move.display_name = "Custom Move %d" % num
	boss_def.add_or_update_move(new_move)
	_refresh_move_list()
	_select_move(new_move.id)
	_status_label.text = "Created %s" % new_move.id


func _on_clone_move_pressed() -> void:
	var current: BossMoveDefinition = get_selected_move()
	if boss_def == null or current == null:
		return
	var new_id: String = "%s_v2" % current.id
	var suffix: int = 2
	while boss_def.get_move(new_id) != null:
		suffix += 1
		new_id = "%s_v%d" % [current.id, suffix]
	var cloned: BossMoveDefinition = current.duplicate_move(
		new_id, "%s v%d" % [current.display_name, suffix]
	)
	boss_def.add_or_update_move(cloned)
	_refresh_move_list()
	_select_move(cloned.id)
	_status_label.text = "Cloned to %s" % cloned.id


func _on_loop_move_pressed() -> void:
	if _selected_move_id != "":
		loop_move_requested.emit(_selected_move_id, _slow_mo_fight, _god_mode_fight)


func _on_fight_boss_pressed() -> void:
	fight_boss_requested.emit(_slow_mo_fight, _god_mode_fight)


func _on_toggle_play() -> void:
	_is_playing = not _is_playing
	_play_btn.text = "Pause" if _is_playing else "Play"


func _on_timeline_scrubbed(new_frame: int) -> void:
	_is_playing = false
	_play_btn.text = "Play"
	_playhead_frame = new_frame
	_sync_preview_and_timeline()


func _on_track_selected(track_name: String) -> void:
	_active_track = track_name
	_timeline_bar.set_timeline_state(get_selected_move(), _playhead_frame, _active_track)


func _on_track_lock_toggled(track_name: String, locked: bool) -> void:
	_inspector.rebuild_ui()
	_status_label.text = (
		"%s track %s." % [track_name.capitalize(), "LOCKED" if locked else "unlocked"]
	)


func _on_canvas_hitbox_selected(idx: int) -> void:
	_active_track = "hitboxes"
	_inspector.bind_move(get_selected_move(), idx)
	_sync_preview_and_timeline()


func _on_canvas_hitbox_moved(idx: int, _new_offset: Vector2) -> void:
	_inspector.bind_move(get_selected_move(), idx)
	_sync_preview_and_timeline()


func _on_inspector_modified() -> void:
	_sync_preview_and_timeline()


func _on_ask_agy_pressed() -> void:
	var brief: String = build_agy_context_brief()
	DisplayServer.clipboard_set(brief)
	_status_label.text = "Copied implicit AGY context for %s." % _selected_move_id
	export_text_requested.emit("Ask AGY — Paste With Your Natural-Language Prompt", brief)


func _on_copy_json_pressed() -> void:
	var move: BossMoveDefinition = get_selected_move()
	if move == null:
		return
	var txt: String = move.to_json_text()
	DisplayServer.clipboard_set(txt)
	_status_label.text = "Copied %s.json to clipboard." % move.id
	export_text_requested.emit("%s.json — Paste to Commit" % move.id, txt)


func _on_import_png_requested() -> void:
	if not OS.has_feature("web"):
		_status_label.text = (
			"Browser PNG picker is Web-only " + "(set art.sprite_path in JSON locally)."
		)
		return
	_js_png_callback = JavaScriptBridge.create_callback(_on_web_png_loaded)
	var window_obj: JavaScriptObject = JavaScriptBridge.get_interface("window")
	window_obj.set("_bossStudioPngCb", _js_png_callback)
	var js_code: String = (
		"(function(){var i=document.createElement('input');"
		+ "i.type='file';i.accept='image/png,image/webp';"
		+ "i.onchange=function(e){var f=e.target.files[0];if(!f)return;"
		+ "var r=new FileReader();r.onload=function(){"
		+ "var b64=r.result.split(',')[1]||'';"
		+ "if(window._bossStudioPngCb)window._bossStudioPngCb(b64,f.name);};"
		+ "r.readAsDataURL(f);};i.click();})();"
	)
	JavaScriptBridge.eval(js_code)
	_status_label.text = "Select a PNG/WebP image in the file dialog..."


func _on_web_png_loaded(args: Array) -> void:
	var move: BossMoveDefinition = get_selected_move()
	if move == null or args.is_empty():
		return
	var b64: String = str(args[0])
	var raw_bytes: PackedByteArray = Marshalls.base64_to_raw(b64)
	var img: Image = Image.new()
	var err: Error = img.load_png_from_buffer(raw_bytes)
	if err != OK:
		err = img.load_webp_from_buffer(raw_bytes)
	if err == OK:
		move.runtime_texture = ImageTexture.create_from_image(img)
		_status_label.text = "Imported art: %s" % (str(args[1]) if args.size() > 1 else "image")
		_inspector.rebuild_ui()
		_sync_preview_and_timeline()
	else:
		_status_label.text = "Could not decode image (use PNG or WebP)."
