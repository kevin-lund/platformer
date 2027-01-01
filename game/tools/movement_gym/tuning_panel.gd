class_name TuningPanel
extends PanelContainer

## Live Parameter Tuning Drawer for PlayerMovementConfig and TeleportNodeConfig.
## Cleanly decoupled from Player simulation — mutates typed Resources directly.

signal export_text_requested(title: String, body: String)

var _movement_config: PlayerMovementConfig = null
var _teleport_config: TeleportNodeConfig = null
var _combat_config: PlayerCombatConfig = null
var _presets: Array[PlayerMovementConfig] = []
var _default_teleport: TeleportNodeConfig = null
var _default_combat: PlayerCombatConfig = null
var _active_preset_idx: int = 0

var _preset_selector: OptionButton = null
var _slider_bindings: Array[Dictionary] = []
var _ground_recharge_check: CheckBox = null
var _surface_redirect_check: CheckBox = null
var _melee_recharge_check: CheckBox = null
var _status_label: Label = null
var _suppress_callbacks: bool = false


func bind_configs(
	movement_cfg: PlayerMovementConfig,
	teleport_cfg: TeleportNodeConfig,
	combat_cfg: PlayerCombatConfig,
	presets: Array[PlayerMovementConfig],
	default_teleport: TeleportNodeConfig,
	default_combat: PlayerCombatConfig
) -> void:
	_movement_config = movement_cfg
	_teleport_config = teleport_cfg
	_combat_config = combat_cfg
	_presets = presets
	_default_teleport = default_teleport
	_default_combat = default_combat
	_build_ui()
	_refresh_controls_from_configs()


func _build_ui() -> void:
	for child: Node in get_children():
		child.queue_free()
	_slider_bindings.clear()

	custom_minimum_size = Vector2(360.0, 0.0)
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.08, 0.14, 0.92)
	style.border_color = Color(0.28, 0.72, 0.86, 0.55)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	add_theme_stylebox_override("panel", style)

	var root_box: VBoxContainer = VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 8)
	add_child(root_box)

	var header: Label = Label.new()
	header.text = "LIVE PHYSICS, TELEPORT & COMBAT TUNER"
	header.add_theme_font_size_override("font_size", 14)
	header.add_theme_color_override("font_color", Color(0.45, 0.94, 1.0))
	root_box.add_child(header)

	_build_preset_controls(root_box)

	_status_label = Label.new()
	_status_label.text = "Changes apply live. Press Tab to hide drawer."
	_status_label.add_theme_font_size_override("font_size", 11)
	_status_label.add_theme_color_override("font_color", Color(0.68, 0.78, 0.88))
	root_box.add_child(_status_label)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_box.add_child(scroll)

	var list: VBoxContainer = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)

	_build_movement_sliders(list)
	_build_teleport_sliders(list)
	_build_combat_sliders(list)


func _build_preset_controls(parent: VBoxContainer) -> void:
	var preset_row: HBoxContainer = HBoxContainer.new()
	preset_row.add_theme_constant_override("separation", 6)
	parent.add_child(preset_row)

	_preset_selector = OptionButton.new()
	_preset_selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_selector.focus_mode = Control.FOCUS_NONE
	for preset: PlayerMovementConfig in _presets:
		_preset_selector.add_item(preset.preset_name)
	_preset_selector.item_selected.connect(_on_preset_selected)
	preset_row.add_child(_preset_selector)

	var reset_btn: Button = _make_button("Reset", _on_reset_pressed)
	preset_row.add_child(reset_btn)

	var copy_btn: Button = _make_button("Copy .tres", _on_copy_preset_pressed)
	preset_row.add_child(copy_btn)


func _build_movement_sliders(list: VBoxContainer) -> void:
	_add_section_header(list, "Run & Momentum")
	_add_slider(list, _movement_config, "max_run_speed", "Max Run Speed", 120.0, 520.0, 5.0)
	_add_slider(list, _movement_config, "ground_acceleration", "Ground Accel", 400.0, 5000.0, 50.0)
	_add_slider(list, _movement_config, "ground_deceleration", "Ground Decel", 400.0, 5000.0, 50.0)
	_add_slider(
		list, _movement_config, "ground_turn_acceleration", "Ground Turn Accel", 600.0, 6500.0, 50.0
	)
	_add_slider(list, _movement_config, "air_acceleration", "Air Accel", 300.0, 4000.0, 50.0)
	_add_slider(list, _movement_config, "air_deceleration", "Air Decel", 0.0, 3000.0, 50.0)
	_add_slider(
		list, _movement_config, "overspeed_air_drag", "Overspeed Air Drag", 0.0, 1200.0, 10.0
	)
	_add_slider(
		list, _movement_config, "overspeed_ground_drag", "Overspeed Ground Drag", 0.0, 2400.0, 20.0
	)

	_add_section_header(list, "Jump & Gravity")
	_add_slider(list, _movement_config, "jump_height", "Jump Height (px)", 48.0, 240.0, 2.0)
	_add_slider(list, _movement_config, "jump_time_to_apex", "Time to Apex (s)", 0.16, 0.70, 0.01)
	_add_slider(
		list, _movement_config, "fall_gravity_multiplier", "Fall Gravity Mult", 0.7, 3.0, 0.05
	)
	_add_slider(list, _movement_config, "max_fall_speed", "Max Fall Speed", 280.0, 1200.0, 10.0)
	_add_slider(
		list, _movement_config, "jump_cut_multiplier", "Short-Hop Cut Mult", 0.15, 0.90, 0.01
	)
	_add_slider(
		list, _movement_config, "apex_gravity_multiplier", "Apex Hang Gravity", 0.2, 1.0, 0.05
	)

	_add_section_header(list, "Wall-Slide & Wall-Kick")
	_add_slider(
		list, _movement_config, "wall_slide_max_speed", "Wall Slide Max Speed", 40.0, 320.0, 5.0
	)
	_add_slider(
		list,
		_movement_config,
		"wall_jump_horizontal_speed",
		"Wall-Kick Horiz Speed",
		160.0,
		600.0,
		5.0
	)
	_add_slider(
		list,
		_movement_config,
		"wall_jump_vertical_speed",
		"Wall-Kick Vert Speed",
		240.0,
		760.0,
		5.0
	)
	_add_slider(
		list, _movement_config, "wall_jump_control_lock", "Wall-Kick Lock (s)", 0.0, 0.30, 0.01
	)

	_add_section_header(list, "Forgiveness & Assist")
	_add_slider(list, _movement_config, "coyote_time", "Coyote Time (s)", 0.0, 0.25, 0.01)
	_add_slider(list, _movement_config, "wall_coyote_time", "Wall Coyote (s)", 0.0, 0.25, 0.01)
	_add_slider(list, _movement_config, "jump_buffer_time", "Jump Buffer (s)", 0.0, 0.25, 0.01)
	_add_slider(
		list, _movement_config, "corner_correction_pixels", "Corner Nudge (px)", 0.0, 14.0, 1.0
	)


func _build_teleport_sliders(list: VBoxContainer) -> void:
	_add_section_header(list, "Teleport Node")
	_add_slider(list, _teleport_config, "max_nodes", "Max Active Nodes", 1.0, 3.0, 1.0, true)
	_add_slider(list, _teleport_config, "place_cooldown", "Place Cooldown (s)", 0.0, 0.30, 0.01)
	_add_slider(
		list, _teleport_config, "teleport_cooldown", "Teleport Cooldown (s)", 0.0, 0.30, 0.01
	)
	_add_slider(list, _teleport_config, "teleport_hitstop", "Warp Hitstop (s)", 0.0, 0.12, 0.005)
	_add_slider(
		list, _teleport_config, "teleport_coyote_time", "Teleport Coyote (s)", 0.0, 0.30, 0.01
	)
	_add_slider(
		list, _teleport_config, "camera_warp_smoothing", "Camera Warp Speed", 0.0, 35.0, 1.0
	)

	_ground_recharge_check = CheckBox.new()
	_ground_recharge_check.text = "Require ground touch to recharge node"
	_ground_recharge_check.focus_mode = Control.FOCUS_NONE
	_ground_recharge_check.add_theme_font_size_override("font_size", 12)
	_ground_recharge_check.toggled.connect(_on_ground_recharge_toggled)
	list.add_child(_ground_recharge_check)

	_surface_redirect_check = CheckBox.new()
	_surface_redirect_check.text = "[Experiment] Redirect velocity along surface normal"
	_surface_redirect_check.focus_mode = Control.FOCUS_NONE
	_surface_redirect_check.add_theme_font_size_override("font_size", 12)
	_surface_redirect_check.toggled.connect(_on_surface_redirect_toggled)
	list.add_child(_surface_redirect_check)


func _build_combat_sliders(list: VBoxContainer) -> void:
	if _combat_config == null:
		return
	_add_section_header(list, "Combat (Melee & Ranged)")
	_add_slider(list, _combat_config, "melee_damage", "Melee Base Damage", 0.5, 6.0, 0.5)
	_add_slider(
		list, _combat_config, "melee_momentum_bonus_scale", "Momentum Dmg Scale", 0.0, 0.015, 0.001
	)
	_add_slider(list, _combat_config, "melee_cooldown", "Melee Cooldown (s)", 0.08, 0.80, 0.02)
	_add_slider(list, _combat_config, "ranged_damage", "Ranged Bolt Damage", 0.5, 5.0, 0.5)
	_add_slider(list, _combat_config, "ranged_projectile_speed", "Bolt Speed", 260.0, 1200.0, 20.0)
	_add_slider(list, _combat_config, "ranged_cooldown", "Ranged Cooldown (s)", 0.08, 0.90, 0.02)
	_add_slider(list, _combat_config, "ranged_recoil_speed", "Ranged Recoil", 0.0, 320.0, 5.0)

	_melee_recharge_check = CheckBox.new()
	_melee_recharge_check.text = "Melee hit recharges teleport node"
	_melee_recharge_check.focus_mode = Control.FOCUS_NONE
	_melee_recharge_check.add_theme_font_size_override("font_size", 12)
	_melee_recharge_check.toggled.connect(_on_melee_recharge_toggled)
	list.add_child(_melee_recharge_check)


func _add_section_header(parent: VBoxContainer, title: String) -> void:
	var sep: HSeparator = HSeparator.new()
	parent.add_child(sep)
	var label: Label = Label.new()
	label.text = title.to_upper()
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.38))
	parent.add_child(label)


func _add_slider(
	parent: VBoxContainer,
	target_res: Resource,
	prop: String,
	label_text: String,
	min_val: float,
	max_val: float,
	step_val: float,
	is_int: bool = false
) -> void:
	var row: VBoxContainer = VBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	parent.add_child(row)

	var top: HBoxContainer = HBoxContainer.new()
	row.add_child(top)

	var name_lbl: Label = Label.new()
	name_lbl.text = label_text
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.add_theme_font_size_override("font_size", 12)
	top.add_child(name_lbl)

	var val_lbl: Label = Label.new()
	val_lbl.add_theme_font_size_override("font_size", 12)
	val_lbl.add_theme_color_override("font_color", Color(0.55, 0.95, 1.0))
	top.add_child(val_lbl)

	var slider: HSlider = HSlider.new()
	slider.min_value = min_val
	slider.max_value = max_val
	slider.step = step_val
	slider.focus_mode = Control.FOCUS_NONE
	row.add_child(slider)

	var binding: Dictionary = {
		"res": target_res,
		"prop": prop,
		"slider": slider,
		"label": val_lbl,
		"is_int": is_int,
		"step": step_val,
	}
	_slider_bindings.append(binding)
	slider.value_changed.connect(
		func(new_value: float) -> void:
			if _suppress_callbacks:
				return
			if is_int:
				target_res.set(prop, int(roundf(new_value)))
			else:
				target_res.set(prop, new_value)
			_update_value_label(val_lbl, new_value, is_int, step_val)
	)


func _refresh_controls_from_configs() -> void:
	_suppress_callbacks = true
	for binding: Dictionary in _slider_bindings:
		var res: Resource = binding["res"] as Resource
		var prop: String = binding["prop"] as String
		var slider: HSlider = binding["slider"] as HSlider
		var val_lbl: Label = binding["label"] as Label
		var is_int: bool = binding["is_int"] as bool
		var step_val: float = binding["step"] as float
		var value: float = float(res.get(prop))
		slider.value = value
		_update_value_label(val_lbl, value, is_int, step_val)
	if _ground_recharge_check != null and _teleport_config != null:
		_ground_recharge_check.button_pressed = (
			_teleport_config.require_ground_recharge_after_teleport
		)
	if _surface_redirect_check != null and _teleport_config != null:
		_surface_redirect_check.button_pressed = _teleport_config.experimental_surface_redirect
	if _melee_recharge_check != null and _combat_config != null:
		_melee_recharge_check.button_pressed = _combat_config.melee_recharges_node
	_suppress_callbacks = false


func _update_value_label(lbl: Label, val: float, is_int: bool, step_val: float) -> void:
	if is_int:
		lbl.text = "%d" % int(roundf(val))
	elif step_val < 0.01:
		lbl.text = "%.3f" % val
	elif step_val < 1.0:
		lbl.text = "%.2f" % val
	else:
		lbl.text = "%.0f" % val


func _make_button(text: String, callback: Callable) -> Button:
	var btn: Button = Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(callback)
	return btn


func _on_preset_selected(index: int) -> void:
	if index < 0 or index >= _presets.size():
		return
	_active_preset_idx = index
	_movement_config.copy_from(_presets[index])
	_refresh_controls_from_configs()
	_status_label.text = "Loaded preset: %s" % _movement_config.preset_name


func _on_reset_pressed() -> void:
	if _active_preset_idx >= 0 and _active_preset_idx < _presets.size():
		_movement_config.copy_from(_presets[_active_preset_idx])
	if _default_teleport != null:
		_teleport_config.copy_from(_default_teleport)
	if _default_combat != null and _combat_config != null:
		_combat_config.copy_from(_default_combat)
	_refresh_controls_from_configs()
	_status_label.text = "Reset to preset defaults."


func _on_copy_preset_pressed() -> void:
	var combined: String = (
		"# --- player_movement_default.tres ---\n"
		+ _movement_config.to_tres_text()
		+ "\n\n# --- teleport_node_default.tres ---\n"
		+ _teleport_config.to_tres_text()
	)
	if _combat_config != null:
		combined += "\n\n# --- player_combat_default.tres ---\n" + _combat_config.to_tres_text()
	DisplayServer.clipboard_set(combined)
	_status_label.text = "Copied .tres to clipboard (and opened preview)."
	export_text_requested.emit("Tuned Preset (.tres) — Paste Into Chat to Save", combined)


func _on_ground_recharge_toggled(enabled: bool) -> void:
	if _suppress_callbacks or _teleport_config == null:
		return
	_teleport_config.require_ground_recharge_after_teleport = enabled
	_status_label.text = (
		"Must touch ground to recharge node." if enabled else "Unlimited mid-air re-placement."
	)


func _on_surface_redirect_toggled(enabled: bool) -> void:
	if _suppress_callbacks or _teleport_config == null:
		return
	_teleport_config.experimental_surface_redirect = enabled
	_status_label.text = (
		"Surface redirect ON (experimental)." if enabled else "Pure (vx, vy) conservation active."
	)


func _on_melee_recharge_toggled(enabled: bool) -> void:
	if _suppress_callbacks or _combat_config == null:
		return
	_combat_config.melee_recharges_node = enabled
	_status_label.text = (
		"Melee hits recharge teleport node." if enabled else "Melee hits do not recharge node."
	)
