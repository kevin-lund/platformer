extends SceneTree

## Headless automated test runner for Milestone 1.
## Run with: godot --headless --path game --script res://tests/run_tests.gd

var _failures: Array[String] = []
var _passed: int = 0
var _has_run: bool = false


func _process(_delta: float) -> bool:
	if _has_run:
		return false
	_has_run = true
	_run_and_exit()
	return false


func _run_and_exit() -> void:
	await _run_all_tests()
	print("========================================")
	print("Tests passed: %d | Failed: %d" % [_passed, _failures.size()])
	for msg: String in _failures:
		printerr("FAIL: ", msg)
	quit(0 if _failures.is_empty() else 1)


func _run_all_tests() -> void:
	_test_resource_presets_and_jump_math()
	_test_overspeed_momentum_preservation()
	_test_teleport_anywhere_and_strict_conservation()
	_test_teleport_pseudo_double_jump_and_consumption()
	await _test_teleport_coyote_time_from_ground_only()
	_test_teleport_ground_recharge_requirement()
	_test_mouse_unhandled_input_controls()
	_test_combat_melee_ranged_and_node_recharge()
	_test_boss_definition_actor_and_studio_brief()
	_test_teleport_multi_node_extensibility()
	_test_experimental_surface_redirect_flag()
	_test_coyote_time_and_jump_buffer()
	_test_movement_gym_scene_smoke()


func _assert_true(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
	else:
		_failures.append(label)


func _assert_near(actual: float, expected: float, eps: float, label: String) -> void:
	if absf(actual - expected) <= eps:
		_passed += 1
	else:
		_failures.append("%s (expected %.4f, got %.4f)" % [label, expected, actual])


func _spawn_player_harness() -> Dictionary:
	var container: Node2D = Node2D.new()
	root.add_child(container)
	var player_scene: PackedScene = load("res://entities/player/player.tscn") as PackedScene
	var player: Player = player_scene.instantiate() as Player
	container.add_child(player)
	player.movement_config = PlayerMovementConfig.new()
	player.teleport_config = TeleportNodeConfig.new()
	player.teleport_config.place_cooldown = 0.0
	player.teleport_config.teleport_cooldown = 0.0
	player.teleport_config.teleport_hitstop = 0.0
	player.teleport_controller.config = player.teleport_config
	player.teleport_controller.node_container = container
	player.input_source.use_synthetic_input = true
	return {"container": container, "player": player}


func _teardown_harness(harness: Dictionary) -> void:
	var container: Node = harness["container"] as Node
	if is_instance_valid(container):
		container.free()


func _test_resource_presets_and_jump_math() -> void:
	var default_cfg: PlayerMovementConfig = (
		load("res://resources/player_movement_default.tres") as PlayerMovementConfig
	)
	var heavy_cfg: PlayerMovementConfig = (
		load("res://resources/player_movement_heavy.tres") as PlayerMovementConfig
	)
	var floaty_cfg: PlayerMovementConfig = (
		load("res://resources/player_movement_floaty.tres") as PlayerMovementConfig
	)
	var teleport_cfg: TeleportNodeConfig = (
		load("res://resources/teleport_node_default.tres") as TeleportNodeConfig
	)

	_assert_true(default_cfg != null, "Default movement .tres loads")
	_assert_true(heavy_cfg != null, "Heavy movement .tres loads")
	_assert_true(floaty_cfg != null, "Floaty movement .tres loads")
	_assert_true(teleport_cfg != null, "Default teleport .tres loads")
	_assert_true(
		not teleport_cfg.experimental_surface_redirect,
		"Surface redirect starts disabled by default"
	)

	var v0: float = default_cfg.get_jump_velocity()
	var g: float = default_cfg.get_jump_gravity()
	var theoretical_height: float = (v0 * v0) / (2.0 * g)
	_assert_near(
		theoretical_height,
		default_cfg.jump_height,
		0.01,
		"Derived jump velocity and gravity match configured jump_height"
	)
	_assert_true(
		default_cfg.to_tres_text().contains("PlayerMovementConfig"),
		"PlayerMovementConfig exports valid .tres text"
	)


func _test_overspeed_momentum_preservation() -> void:
	var harness: Dictionary = _spawn_player_harness()
	var player: Player = harness["player"] as Player
	player.movement_config.max_run_speed = 280.0
	player.movement_config.overspeed_air_drag = 120.0
	player.velocity = Vector2(520.0, 0.0)
	player.input_source.set_virtual_right(true)

	player.apply_horizontal_movement(1.0 / 60.0, false, 1.0)
	_assert_true(
		player.velocity.x > 515.0,
		"Air overspeed is preserved smoothly instead of clamped to max_run_speed"
	)
	_teardown_harness(harness)


func _test_teleport_anywhere_and_strict_conservation() -> void:
	var harness: Dictionary = _spawn_player_harness()
	var player: Player = harness["player"] as Player

	# Place node in mid-air while moving; velocity must remain completely untouched
	player.global_position = Vector2(100.0, 200.0)
	var pre_place_vel: Vector2 = Vector2(310.0, -240.0)
	player.velocity = pre_place_vel
	player.input_source.trigger_virtual_place_node()
	player.step_physics(0.0)
	_assert_true(
		player.teleport_controller.get_active_node_count() == 1,
		"Mid-air node placement creates 1 active node"
	)
	_assert_near(
		player.velocity.distance_to(pre_place_vel),
		0.0,
		0.001,
		"Placing a node does not alter player velocity"
	)

	# Relocating before warp replaces the single node cleanly
	player.global_position = Vector2(260.0, 120.0)
	player.input_source.trigger_virtual_place_node()
	player.step_physics(0.0)
	_assert_true(
		player.teleport_controller.get_active_node_count() == 1,
		"Re-placing with max_nodes=1 replaces existing node cleanly"
	)

	# Warp with diagonal wall-kick-like velocity -> exact (vx, vy) conserved
	player.global_position = Vector2(40.0, 340.0)
	var carry_vel: Vector2 = Vector2(390.0, -470.0)
	player.velocity = carry_vel
	player.input_source.trigger_virtual_teleport()
	player.step_physics(0.0)

	_assert_near(player.global_position.x, 260.0, 0.01, "Teleport moves player to node X")
	_assert_near(player.global_position.y, 120.0, 0.01, "Teleport moves player to node Y")
	_assert_near(player.velocity.x, carry_vel.x, 0.01, "Teleport strictly conserves vx")
	_assert_near(player.velocity.y, carry_vel.y, 0.01, "Teleport strictly conserves vy")
	_assert_true(
		player.teleport_controller.get_active_node_count() == 0, "Teleport consumes the active node"
	)
	_teardown_harness(harness)


func _test_teleport_pseudo_double_jump_and_consumption() -> void:
	var harness: Dictionary = _spawn_player_harness()
	var player: Player = harness["player"] as Player

	# Simulate apex node at y=100, then player jumps from floor y=300 and immediately warps
	player.teleport_controller.place_node(Vector2(200.0, 100.0))
	player.global_position = Vector2(200.0, 300.0)
	player.coyote_timer = 0.1
	player.input_source.set_virtual_jump(true)
	player.input_source.trigger_virtual_teleport()
	player.step_physics(1.0 / 60.0)

	_assert_near(player.global_position.y, 100.0, 1.0, "Pseudo double-jump warps to apex node")
	_assert_true(
		player.velocity.y < -400.0,
		"Pseudo double-jump carries full upward jump velocity out of apex node"
	)
	_assert_true(
		player.coyote_timer == 0.0,
		"Mid-air teleport clears coyote_timer so no spurious floor jump is granted"
	)
	_assert_true(
		player.get_current_state_name() == &"Jump",
		"Upward mid-air teleport transitions cleanly into Jump state"
	)
	_teardown_harness(harness)


func _load_gym_scene() -> PackedScene:
	return load("res://tools/movement_gym/movement_gym.tscn") as PackedScene


func _test_teleport_coyote_time_from_ground_only() -> void:
	# Use MovementGym which already has real StaticBody2D floors at y = 640 (tile 20)
	var gym_scene: PackedScene = _load_gym_scene()
	var gym: MovementGym = gym_scene.instantiate() as MovementGym
	root.add_child(gym)
	var player: Player = gym.player
	player.input_source.use_synthetic_input = true
	player.teleport_config.place_cooldown = 0.0
	player.teleport_config.teleport_cooldown = 0.0
	player.teleport_config.teleport_hitstop = 0.0
	player.teleport_config.teleport_coyote_time = 0.14

	# Wait for PhysicsServer2D to register the newly created StaticBody2D floors
	player.reset_to_position(Vector2(160.0, 624.0), true)
	await physics_frame
	await physics_frame
	for _i: int in range(10):
		player.step_physics(1.0 / 60.0)
	_assert_true(player.is_on_floor(), "Player settles onto floor before ground-teleport test")

	# Teleport from ground to a mid-air node -> grants teleport_coyote_time
	player.teleport_controller.place_node(Vector2(160.0, 420.0))
	player.input_source.trigger_virtual_teleport()
	player.step_physics(1.0 / 60.0)
	_assert_near(
		player.coyote_timer,
		0.14,
		0.001,
		"Teleporting from ground grants configured teleport_coyote_time"
	)

	# Pressing jump shortly after warping into mid-air succeeds using teleport coyote time
	player.input_source.set_virtual_jump(true)
	player.step_physics(1.0 / 60.0)
	_assert_true(
		player.velocity.y < -400.0 and player.get_current_state_name() == &"Jump",
		"Player can jump shortly after warping into mid-air from the ground"
	)

	# Teleporting from mid-air does NOT grant teleport_coyote_time
	player.input_source.set_virtual_jump(false)
	player.teleport_controller.notify_grounded()
	player.teleport_controller.place_node(Vector2(220.0, 380.0))
	player.input_source.trigger_virtual_teleport()
	player.step_physics(1.0 / 60.0)
	_assert_near(
		player.coyote_timer,
		0.0,
		0.001,
		"Teleporting from mid-air does not grant teleport coyote time"
	)
	gym.free()


func _test_teleport_ground_recharge_requirement() -> void:
	var harness: Dictionary = _spawn_player_harness()
	var player: Player = harness["player"] as Player
	player.teleport_config.require_ground_recharge_after_teleport = true

	var rejected_count: Array[int] = [0]
	var recharged_count: Array[int] = [0]
	player.teleport_controller.place_rejected_ungrounded.connect(
		func() -> void: rejected_count[0] += 1
	)
	player.teleport_controller.place_recharged.connect(func() -> void: recharged_count[0] += 1)

	# Place node, teleport in mid-air -> discharged until touching ground
	player.teleport_controller.place_node(Vector2(200.0, 120.0))
	player.velocity = Vector2(120.0, -250.0)
	player.input_source.trigger_virtual_teleport()
	player.step_physics(0.0)

	_assert_true(
		not player.teleport_controller.is_place_ready(),
		"Teleporting discharges node placement when ground recharge is required"
	)
	_assert_true(
		not player.visuals.is_place_charged,
		"Astronaut visuals reflect depleted state immediately after warp"
	)

	# Attempting to place another node before touching ground is rejected
	var placed_while_airborne: bool = player.teleport_controller.place_node(Vector2(220.0, 100.0))
	_assert_true(not placed_while_airborne, "Cannot place a new node in mid-air before landing")
	_assert_true(rejected_count[0] == 1, "Rejected placement emits place_rejected_ungrounded")
	_assert_true(
		player.teleport_controller.get_active_node_count() == 0,
		"No node is created while discharged"
	)

	# Touching ground recharges and allows placing again
	player.teleport_controller.notify_grounded()
	_assert_true(
		player.teleport_controller.is_place_ready(), "Touching ground recharges node placement"
	)
	_assert_true(recharged_count[0] == 1, "Ground recharge emits place_recharged")
	_assert_true(
		player.teleport_controller.place_node(Vector2(240.0, 260.0)),
		"Can place a new node after touching ground"
	)

	# Disabling the toggle allows immediate mid-air re-placement
	player.teleport_config.require_ground_recharge_after_teleport = false
	player.teleport_controller.consume_next_node()
	_assert_true(
		player.teleport_controller.place_node(Vector2(250.0, 140.0)),
		"Disabling ground recharge toggle allows immediate mid-air re-placement"
	)
	_teardown_harness(harness)


func _test_mouse_unhandled_input_controls() -> void:
	var input_src: PlayerInputSource = PlayerInputSource.new()
	input_src.use_synthetic_input = false

	var left_click: InputEventMouseButton = InputEventMouseButton.new()
	left_click.button_index = MOUSE_BUTTON_LEFT
	left_click.pressed = true
	input_src._unhandled_input(left_click)
	_assert_true(
		input_src.is_place_node_just_pressed(), "Unhandled left mouse click triggers place_node"
	)

	var right_click: InputEventMouseButton = InputEventMouseButton.new()
	right_click.button_index = MOUSE_BUTTON_RIGHT
	right_click.pressed = true
	input_src._unhandled_input(right_click)
	_assert_true(
		input_src.is_teleport_just_pressed(), "Unhandled right mouse click triggers teleport"
	)

	input_src.clear_frame_triggers()
	_assert_true(
		not input_src.is_place_node_just_pressed(),
		"Mouse place trigger clears cleanly at end of physics frame"
	)
	_assert_true(
		not input_src.is_teleport_just_pressed(),
		"Mouse teleport trigger clears cleanly at end of physics frame"
	)

	# Switch to MouseScheme.COMBAT_ATTACK -> LMB melee, RMB ranged
	input_src.mouse_scheme = PlayerInputSource.MouseScheme.COMBAT_ATTACK
	input_src._unhandled_input(left_click)
	input_src._unhandled_input(right_click)
	_assert_true(input_src.is_melee_just_pressed(), "COMBAT_ATTACK scheme maps LMB to melee_attack")
	_assert_true(
		input_src.is_ranged_just_pressed(), "COMBAT_ATTACK scheme maps RMB to ranged_attack"
	)
	input_src.free()


func _test_combat_melee_ranged_and_node_recharge() -> void:
	var combat_cfg: PlayerCombatConfig = (
		load("res://resources/player_combat_default.tres") as PlayerCombatConfig
	)
	_assert_true(combat_cfg != null, "Default combat .tres loads")
	_assert_true(
		combat_cfg.compute_melee_damage(500.0) > combat_cfg.compute_melee_damage(0.0),
		"High movement speed increases melee damage via momentum scaling"
	)

	var harness: Dictionary = _spawn_player_harness()
	var container: Node2D = harness["container"] as Node2D
	var player: Player = harness["player"] as Player
	player.combat.projectile_container = container
	player.global_position = Vector2(200.0, 200.0)
	player.facing = 1.0

	var enemy: ArenaEnemy = ArenaEnemy.new()
	enemy.enemy_type = ArenaEnemy.EnemyType.SLAMMER
	enemy.spawn_position = Vector2(240.0, 200.0)
	enemy.global_position = enemy.spawn_position
	container.add_child(enemy)

	# Discharge teleport node first, then land a melee slash -> recharges node and damages enemy
	player.teleport_controller.is_place_charged = false
	var hp_before: float = enemy.health.current_health
	player.velocity = Vector2(400.0, 0.0)
	player.input_source.trigger_virtual_melee()
	player.step_physics(1.0 / 60.0)

	_assert_true(enemy.health.current_health < hp_before, "Melee slash damages nearby ArenaEnemy")
	_assert_true(
		player.teleport_controller.is_place_ready(),
		"Landing a melee hit recharges depleted teleport node"
	)

	# Fire a ranged plasma bolt -> spawns PlasmaProjectile and applies subtle recoil
	var children_before: int = container.get_child_count()
	player.velocity = Vector2.ZERO
	player.input_source.trigger_virtual_ranged()
	player.step_physics(1.0 / 60.0)
	_assert_true(
		container.get_child_count() > children_before,
		"Ranged attack spawns a PlasmaProjectile in projectile_container"
	)
	_assert_true(
		player.velocity.x < 0.0, "Ranged attack applies consistent recoil opposite aim direction"
	)

	# Player takes combat damage cleanly and respects invulnerability window
	var player_hp_before: float = player.health.current_health
	var took_first: bool = player.take_combat_damage(1.0, Vector2(-180.0, -150.0))
	var took_second_during_invuln: bool = player.take_combat_damage(1.0, Vector2.ZERO)
	_assert_true(
		took_first and player.health.current_health == player_hp_before - 1.0, "Player takes damage"
	)
	_assert_true(
		not took_second_during_invuln, "Player invulnerability blocks immediate repeat hit"
	)
	_teardown_harness(harness)


func _test_boss_definition_actor_and_studio_brief() -> void:
	var boss_def: BossDefinition = BossDefinition.load_from_directory(
		"res://resources/bosses/warden_mk1"
	)
	_assert_true(boss_def != null, "warden_mk1 BossDefinition loads from per-move JSON directory")
	_assert_true(boss_def.id == "warden_mk1", "BossDefinition id is warden_mk1")
	_assert_true(boss_def.move_ids.size() == 4, "warden_mk1 loads all 4 starter moves")
	_assert_true(boss_def.phases.size() == 2, "warden_mk1 loads 2 combat phases")

	# Verify JSON round-trip, fairness readout, and opt-in track padlock
	var slam: BossMoveDefinition = boss_def.get_move("shockwave_slam")
	_assert_true(slam != null, "shockwave_slam move loaded")
	slam.set_track_locked("hitboxes", true)
	var roundtrip: BossMoveDefinition = BossMoveDefinition.from_dict(slam.to_dict())
	_assert_true(
		roundtrip.is_track_locked("hitboxes"),
		"BossMoveDefinition preserves locked_tracks across JSON round-trip"
	)
	_assert_true(
		(
			roundtrip.get_fairness_summary().contains("Telegraph:")
			and roundtrip.get_fairness_summary().contains("Punish:")
		),
		"BossMoveDefinition computes readable Fairness/Punish summary"
	)
	slam.set_track_locked("hitboxes", false)

	# Verify BossActor runtime: single-move projectile loop, phase transition, node disruption
	var harness: Dictionary = _spawn_player_harness()
	var container: Node2D = harness["container"] as Node2D
	var player: Player = harness["player"] as Player
	player.global_position = Vector2(200.0, 200.0)

	var boss: BossActor = BossActor.new()
	boss.spawn_position = Vector2(360.0, 200.0)
	boss.global_position = boss.spawn_position
	boss.target_player = player
	boss.projectile_container = container
	container.add_child(boss)
	boss.load_boss(boss_def)

	# 1. Single-move loop on plasma_fan spawns enemy projectiles
	var children_before: int = container.get_child_count()
	boss.start_single_move_loop("plasma_fan")
	for _i: int in range(60):
		boss._physics_process(1.0 / 60.0)
	_assert_true(
		container.get_child_count() > children_before,
		"BossActor single-move loop on plasma_fan spawns projectiles"
	)

	# 2. Dropping HP below 55% triggers Phase 2 transition
	var half_hp: float = boss_def.max_health * 0.55
	boss.apply_player_hit(half_hp, Vector2.ZERO, true)
	_assert_true(
		boss.current_phase_idx == 1, "BossActor transitions to Phase 2 below 55% HP threshold"
	)

	# 3. Active hitbox with disrupts_teleport_node clears player's active teleport node
	var leap: BossMoveDefinition = boss_def.get_move("leap_crash")
	_assert_true(leap != null, "leap_crash move loaded")
	player.teleport_controller.place_node(boss.global_position + Vector2(-10.0, 10.0))
	_assert_true(
		player.teleport_controller.get_active_node_count() == 1,
		"Player places teleport node inside leap_crash impact zone"
	)
	boss.current_move = leap
	boss.current_frame = leap.windup_frames + 14
	boss._process_move_hitboxes()
	_assert_true(
		player.teleport_controller.get_active_node_count() == 0,
		"leap_crash hitbox with disrupts_teleport_node clears player's teleport node"
	)

	# 4. Verify BossStudioPanel zero-checkbox implicit AGY context brief
	var studio: BossStudioPanel = BossStudioPanel.new()
	container.add_child(studio)
	studio.bind_boss(boss_def)
	var brief: String = studio.build_agy_context_brief()
	_assert_true(
		brief.contains("active_boss: warden_mk1"),
		"AGY context brief includes active_boss identifier"
	)
	_assert_true(
		brief.contains("selected_move: ") and brief.contains("recently_viewed_moves: ["),
		"AGY context brief includes implicit selected_move and recently_viewed_moves"
	)
	_assert_true(
		brief.contains("active_track: ") and brief.contains("locked_tracks: ["),
		"AGY context brief includes active_track and locked_tracks"
	)
	_teardown_harness(harness)


func _test_teleport_multi_node_extensibility() -> void:
	var harness: Dictionary = _spawn_player_harness()
	var player: Player = harness["player"] as Player
	player.teleport_config.max_nodes = 2

	player.teleport_controller.place_node(Vector2(100.0, 100.0))
	player.teleport_controller.place_node(Vector2(300.0, 150.0))
	_assert_true(
		player.teleport_controller.get_active_node_count() == 2,
		"max_nodes=2 allows two simultaneous nodes"
	)
	var first_pop: Dictionary = player.teleport_controller.consume_next_node()
	_assert_true(first_pop.get("valid", false), "First consume succeeds")
	_assert_near((first_pop["position"] as Vector2).x, 300.0, 0.01, "Consumes newest node first")
	_assert_true(
		player.teleport_controller.get_active_node_count() == 1,
		"One node remains after first consume"
	)
	_teardown_harness(harness)


func _test_experimental_surface_redirect_flag() -> void:
	var ctrl: TeleportNodeController = TeleportNodeController.new()
	var cfg: TeleportNodeConfig = TeleportNodeConfig.new()
	ctrl.config = cfg

	var falling: Vector2 = Vector2(0.0, 500.0)
	var pure_out: Vector2 = ctrl.compute_post_teleport_velocity(falling, Vector2.RIGHT)
	_assert_near(pure_out.x, 0.0, 0.01, "Pure mode keeps vx unchanged even with surface normal")
	_assert_near(pure_out.y, 500.0, 0.01, "Pure mode keeps vy unchanged even with surface normal")

	cfg.experimental_surface_redirect = true
	var redirected: Vector2 = ctrl.compute_post_teleport_velocity(falling, Vector2.RIGHT)
	_assert_near(
		redirected.x, 500.0, 0.01, "Experimental redirect rotates speed magnitude along normal"
	)
	_assert_near(redirected.y, 0.0, 0.01, "Experimental redirect zeroes orthogonal component")
	ctrl.free()


func _test_coyote_time_and_jump_buffer() -> void:
	var harness: Dictionary = _spawn_player_harness()
	var player: Player = harness["player"] as Player
	player.coyote_timer = 0.08
	player.jump_buffer_timer = 0.08
	var jumped_ok: bool = player.consume_ground_jump_if_ready()
	_assert_true(jumped_ok, "Jump succeeds during coyote window with buffered jump")
	_assert_near(
		player.velocity.y,
		player.movement_config.get_jump_velocity(),
		0.01,
		"Coyote jump applies exact configured jump velocity"
	)
	_teardown_harness(harness)


func _test_movement_gym_scene_smoke() -> void:
	var gym_scene: PackedScene = _load_gym_scene()
	_assert_true(gym_scene != null, "movement_gym.tscn loads cleanly")
	var gym: MovementGym = gym_scene.instantiate() as MovementGym
	root.add_child(gym)
	_assert_true(gym.player != null, "MovementGym initializes Player")
	_assert_true(
		gym.world_builder.get_station_spawns().size() == 5,
		"MovementGym builds all 5 test stations including Boss Arena"
	)
	_assert_true(
		(
			gym.world_builder.get_boss_actor() != null
			and gym.world_builder.get_boss_definition() != null
		),
		"Station 5 spawns data-driven BossActor with BossDefinition"
	)
	gym.free()
