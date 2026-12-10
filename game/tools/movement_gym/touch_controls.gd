class_name TouchControls
extends Control

## Toggleable on-screen mobile controls feeding PlayerInputSource cleanly.

signal reset_requested

var _input_source: PlayerInputSource = null


func bind_input(input_source: PlayerInputSource) -> void:
	_input_source = input_source
	_build_buttons()


func _build_buttons() -> void:
	for child: Node in get_children():
		child.queue_free()

	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# Bottom-left movement pad
	var left_pad: HBoxContainer = HBoxContainer.new()
	left_pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	left_pad.position = Vector2(20.0, -96.0)
	left_pad.add_theme_constant_override("separation", 12)
	add_child(left_pad)

	_add_hold_btn(
		left_pad,
		"◀",
		func(down: bool) -> void:
			if _input_source != null:
				_input_source.set_virtual_left(down)
	)
	_add_hold_btn(
		left_pad,
		"▶",
		func(down: bool) -> void:
			if _input_source != null:
				_input_source.set_virtual_right(down)
	)

	# Bottom-right action cluster
	var right_pad: HBoxContainer = HBoxContainer.new()
	right_pad.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	right_pad.offset_left = -350.0
	right_pad.offset_top = -96.0
	right_pad.offset_right = -20.0
	right_pad.offset_bottom = -20.0
	right_pad.alignment = BoxContainer.ALIGNMENT_END
	right_pad.add_theme_constant_override("separation", 10)
	add_child(right_pad)

	_add_tap_btn(right_pad, "RST", func() -> void: reset_requested.emit())
	_add_tap_btn(
		right_pad,
		"NODE",
		func() -> void:
			if _input_source != null:
				_input_source.trigger_virtual_place_node()
	)
	_add_tap_btn(
		right_pad,
		"WARP",
		func() -> void:
			if _input_source != null:
				_input_source.trigger_virtual_teleport()
	)
	_add_hold_btn(
		right_pad,
		"JUMP",
		func(down: bool) -> void:
			if _input_source != null:
				_input_source.set_virtual_jump(down)
	)


func _add_hold_btn(parent: Control, text: String, on_change: Callable) -> void:
	var btn: Button = _styled_touch_button(text)
	btn.button_down.connect(func() -> void: on_change.call(true))
	btn.button_up.connect(func() -> void: on_change.call(false))
	btn.mouse_exited.connect(
		func() -> void:
			if btn.button_pressed:
				on_change.call(false)
	)
	parent.add_child(btn)


func _add_tap_btn(parent: Control, text: String, on_tap: Callable) -> void:
	var btn: Button = _styled_touch_button(text)
	btn.button_down.connect(on_tap)
	parent.add_child(btn)


func _styled_touch_button(text: String) -> Button:
	var btn: Button = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(72.0, 68.0)
	btn.focus_mode = Control.FOCUS_NONE
	btn.modulate = Color(1.0, 1.0, 1.0, 0.78)
	return btn
