class_name MovementGym
extends Node2D

## Top-level coordinator for the Movement, Teleport & Boss Studio Gym.
## Wires the decoupled Player simulation to the World, Camera, Telemetry,
## Live Tuning Panel, Boss Studio Workspace, Station Jump bar, and Touch Controls.

const PRESET_DEFAULT: PlayerMovementConfig = preload("res://resources/player_movement_default.tres")
const PRESET_HEAVY: PlayerMovementConfig = preload("res://resources/player_movement_heavy.tres")
const PRESET_FLOATY: PlayerMovementConfig = preload("res://resources/player_movement_floaty.tres")
const TELEPORT_DEFAULT: TeleportNodeConfig = preload("res://resources/teleport_node_default.tres")
const COMBAT_DEFAULT: PlayerCombatConfig = preload("res://resources/player_combat_default.tres")

var _active_station_idx: int = 0
var _station_spawns: Array[Dictionary] = []

var _telemetry_label: Label = null
var _controls_label: Label = null
var _mouse_scheme_btn: Button = null
var _tuner_panel: TuningPanel = null
var _boss_studio: BossStudioPanel = null
var _touch_controls: TouchControls = null
var _export_dialog: AcceptDialog = null
var _export_text_edit: TextEdit = null

@onready var world_builder: GymWorldBuilder = $WorldBuilder
@onready var nodes_layer: Node2D = $NodesLayer
@onready var player: Player = $Player
@onready var gym_camera: GymCamera = $GymCamera
@onready var telemetry_overlay: TelemetryOverlay = $TelemetryOverlay
@onready var ui_layer: CanvasLayer = $UILayer


func _ready() -> void:
	# Duplicate loaded .tres presets into live mutable instances for session tuning.
	var live_movement: PlayerMovementConfig = PlayerMovementConfig.new()
	live_movement.copy_from(PRESET_DEFAULT)
	var live_teleport: TeleportNodeConfig = TeleportNodeConfig.new()
	live_teleport.copy_from(TELEPORT_DEFAULT)
	var live_combat: PlayerCombatConfig = PlayerCombatConfig.new()
	live_combat.copy_from(COMBAT_DEFAULT)

	player.movement_config = live_movement
	player.teleport_config = live_teleport
	player.combat_config = live_combat
	player.teleport_controller.node_container = nodes_layer
	player.combat.projectile_container = nodes_layer
	player.player_died.connect(_on_player_died)

	_station_spawns = world_builder.get_station_spawns()
	world_builder.bind_combat_player(player, nodes_layer)
	gym_camera.bind_player(player)
	telemetry_overlay.bind_player(player)

	_build_hud(live_movement, live_teleport, live_combat)
	_jump_to_station(0)


func _process(_delta: float) -> void:
	if _telemetry_label != null:
		_telemetry_label.visible = telemetry_overlay.overlay_enabled
		if telemetry_overlay.overlay_enabled:
			_telemetry_label.text = telemetry_overlay.format_hud_summary()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key_event: InputEventKey = event as InputEventKey
		if key_event.keycode == KEY_F2:
			_toggle_boss_studio()
			return
		if _boss_studio != null and _boss_studio.visible:
			return
		match key_event.keycode:
			KEY_1:
				_jump_to_station(0)
			KEY_2:
				_jump_to_station(1)
			KEY_3:
				_jump_to_station(2)
			KEY_4:
				_jump_to_station(3)
			KEY_5:
				_jump_to_station(4)

	if _boss_studio != null and _boss_studio.visible:
		return
	if event.is_action_pressed(&"quick_reset"):
		_reset_current_station()
	elif event.is_action_pressed(&"toggle_tuner"):
		_toggle_tuner()


func _build_hud(
	live_movement: PlayerMovementConfig,
	live_teleport: TeleportNodeConfig,
	live_combat: PlayerCombatConfig
) -> void:
	var root: Control = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(root)

	# Top bar: Station quick-jump buttons + Boss Studio & Tool toggles
	var top_bar: HBoxContainer = HBoxContainer.new()
	top_bar.position = Vector2(12.0, 10.0)
	top_bar.add_theme_constant_override("separation", 6)
	root.add_child(top_bar)

	for i: int in range(_station_spawns.size()):
		var station_name: String = _station_spawns[i]["name"] as String
		var station_btn: Button = _make_hud_btn(station_name, func() -> void: _jump_to_station(i))
		top_bar.add_child(station_btn)

	top_bar.add_child(_make_hud_btn("Boss Studio (F2)", _toggle_boss_studio))
	_mouse_scheme_btn = _make_hud_btn("Mouse: Node/Warp", _toggle_mouse_scheme)
	top_bar.add_child(_mouse_scheme_btn)
	top_bar.add_child(_make_hud_btn("Reset (R)", _reset_current_station))
	top_bar.add_child(_make_hud_btn("Telemetry", _toggle_telemetry))
	top_bar.add_child(_make_hud_btn("Touch", _toggle_touch_controls))
	top_bar.add_child(_make_hud_btn("Tuner (Tab)", _toggle_tuner))

	# Telemetry readout box (top-left under buttons)
	var telem_bg: PanelContainer = PanelContainer.new()
	telem_bg.position = Vector2(12.0, 48.0)
	telem_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.07, 0.12, 0.78)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(8)
	telem_bg.add_theme_stylebox_override("panel", style)
	root.add_child(telem_bg)

	_telemetry_label = Label.new()
	_telemetry_label.add_theme_font_size_override("font_size", 12)
	_telemetry_label.add_theme_color_override("font_color", Color(0.84, 0.94, 1.0))
	_telemetry_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	telem_bg.add_child(_telemetry_label)

	# Bottom controls legend
	_controls_label = Label.new()
	_controls_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_controls_label.position = Vector2(14.0, -28.0)
	_controls_label.add_theme_font_size_override("font_size", 12)
	_controls_label.add_theme_color_override("font_color", Color(0.75, 0.85, 0.95, 0.84))
	_controls_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_controls_label)
	_refresh_controls_hint()

	# Right-hand Live Tuning Drawer (offset_top = 48 so top bar stays 100% visible)
	_tuner_panel = TuningPanel.new()
	_tuner_panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	_tuner_panel.offset_left = -376.0
	_tuner_panel.offset_top = 48.0
	_tuner_panel.offset_right = -12.0
	_tuner_panel.offset_bottom = -36.0
	var presets: Array[PlayerMovementConfig] = [PRESET_DEFAULT, PRESET_HEAVY, PRESET_FLOATY]
	_tuner_panel.bind_configs(
		live_movement, live_teleport, live_combat, presets, TELEPORT_DEFAULT, COMBAT_DEFAULT
	)
	_tuner_panel.export_text_requested.connect(_on_export_text_requested)
	root.add_child(_tuner_panel)

	# Full-screen Boss Studio Phase 1 Workspace (hidden until F2 or top-bar button clicked)
	_boss_studio = BossStudioPanel.new()
	_boss_studio.set_anchors_preset(Control.PRESET_FULL_RECT)
	_boss_studio.offset_left = 12.0
	_boss_studio.offset_top = 46.0
	_boss_studio.offset_right = -12.0
	_boss_studio.offset_bottom = -12.0
	_boss_studio.visible = false
	_boss_studio.bind_boss(world_builder.get_boss_definition())
	_boss_studio.close_requested.connect(_close_boss_studio)
	_boss_studio.loop_move_requested.connect(_on_boss_studio_loop_move)
	_boss_studio.fight_boss_requested.connect(_on_boss_studio_fight_full)
	_boss_studio.view_mode_changed.connect(_on_boss_studio_view_mode_changed)
	_boss_studio.export_text_requested.connect(_on_export_text_requested)
	root.add_child(_boss_studio)

	# Mobile Touch Controls (auto-shown on touchscreens, toggleable on desktop)
	_touch_controls = TouchControls.new()
	_touch_controls.bind_input(player.input_source)
	_touch_controls.reset_requested.connect(_reset_current_station)
	_touch_controls.visible = DisplayServer.is_touchscreen_available()
	root.add_child(_touch_controls)

	# Copyable Preset / Brief Export Dialog (fallback for mobile/strict browser clipboards)
	_export_dialog = AcceptDialog.new()
	_export_dialog.size = Vector2i(660, 480)
	_export_text_edit = TextEdit.new()
	_export_text_edit.editable = false
	_export_text_edit.custom_minimum_size = Vector2(620.0, 400.0)
	_export_dialog.add_child(_export_text_edit)
	ui_layer.add_child(_export_dialog)


func _make_hud_btn(text: String, callback: Callable) -> Button:
	var btn: Button = Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(callback)
	return btn


func _jump_to_station(index: int) -> void:
	if index < 0 or index >= _station_spawns.size():
		return
	if _boss_studio != null and _boss_studio.visible:
		_close_boss_studio()
	_active_station_idx = index
	if index < 4:
		Engine.time_scale = 1.0
	var spawn_pos: Vector2 = _station_spawns[index]["position"] as Vector2
	player.reset_to_position(spawn_pos, true)
	world_builder.reset_enemies()
	telemetry_overlay.clear_trail()
	gym_camera.snap_to_target()


func _reset_current_station() -> void:
	_jump_to_station(_active_station_idx)


func _toggle_boss_studio() -> void:
	if _boss_studio == null:
		return
	if _boss_studio.visible:
		_close_boss_studio()
	else:
		_boss_studio.visible = true
		Engine.time_scale = 1.0
		player.set_physics_process(false)
		var boss: BossActor = world_builder.get_boss_actor()
		if boss != null:
			boss.set_physics_process(false)


func _close_boss_studio() -> void:
	if _boss_studio != null:
		_boss_studio.visible = false
	player.set_physics_process(true)
	var boss: BossActor = world_builder.get_boss_actor()
	if boss != null:
		boss.set_physics_process(true)


func _on_boss_studio_loop_move(move_id: String, slow_mo: bool, god_mode: bool) -> void:
	_close_boss_studio()
	_jump_to_station(4)
	Engine.time_scale = 0.5 if slow_mo else 1.0
	var boss: BossActor = world_builder.get_boss_actor()
	if boss != null:
		boss.player_god_mode = god_mode
		boss.start_single_move_loop(move_id)


func _on_boss_studio_fight_full(slow_mo: bool, god_mode: bool) -> void:
	_close_boss_studio()
	_jump_to_station(4)
	Engine.time_scale = 0.5 if slow_mo else 1.0
	var boss: BossActor = world_builder.get_boss_actor()
	if boss != null:
		boss.player_god_mode = god_mode
		boss.start_full_fight()


func _on_boss_studio_view_mode_changed(mode: BossMoveRenderer.ViewMode) -> void:
	var boss: BossActor = world_builder.get_boss_actor()
	if boss != null:
		boss.view_mode = mode
		boss.queue_redraw()


func _toggle_mouse_scheme() -> void:
	if player.input_source.mouse_scheme == PlayerInputSource.MouseScheme.NODE_WARP:
		player.input_source.mouse_scheme = PlayerInputSource.MouseScheme.COMBAT_ATTACK
		_mouse_scheme_btn.text = "Mouse: Attack"
	else:
		player.input_source.mouse_scheme = PlayerInputSource.MouseScheme.NODE_WARP
		_mouse_scheme_btn.text = "Mouse: Node/Warp"
	_refresh_controls_hint()


func _refresh_controls_hint() -> void:
	if _controls_label == null:
		return
	if player.input_source.mouse_scheme == PlayerInputSource.MouseScheme.NODE_WARP:
		_controls_label.text = (
			"Move: A/D  |  Jump: Space/W  |  Node: LMB/E  |  Warp: RMB/Q/Shift  "
			+ "|  Melee: F  |  Shoot: G/Ctrl  |  Boss Studio: F2  |  Reset: R  |  Stations: 1-5"
		)
	else:
		_controls_label.text = (
			"Move: A/D  |  Jump: Space/W  |  Melee: LMB/F  |  Shoot: RMB/G  "
			+ "|  Node: E/X  |  Warp: Q/C/Shift  |  Boss Studio: F2  |  Reset: R  |  Stations: 1-5"
		)


func _toggle_tuner() -> void:
	if _tuner_panel != null:
		_tuner_panel.visible = not _tuner_panel.visible


func _toggle_telemetry() -> void:
	telemetry_overlay.overlay_enabled = not telemetry_overlay.overlay_enabled
	telemetry_overlay.queue_redraw()


func _toggle_touch_controls() -> void:
	if _touch_controls != null:
		_touch_controls.visible = not _touch_controls.visible


func _on_player_died() -> void:
	_reset_current_station()


func _on_export_text_requested(title: String, body: String) -> void:
	_export_dialog.title = title
	_export_text_edit.text = body
	_export_text_edit.select_all()
	_export_dialog.popup_centered()
