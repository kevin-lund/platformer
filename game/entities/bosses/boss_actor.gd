class_name BossActor
extends CharacterBody2D

## Data-driven 60 FPS Boss runtime executing any BossDefinition + BossMoveDefinition.
## Supports Full Fight (phase-aware weighted AI), Loop Single Move (for rapid dodge tuning),
## and Idle Dummy modes, plus Wireframe/Art/Composite live rendering.

signal move_started(move_id: String)
signal frame_changed(move_id: String, frame: int)
signal phase_changed(phase_index: int)
signal defeated

enum RunMode {
	FULL_FIGHT,
	LOOP_SINGLE_MOVE,
	IDLE_DUMMY,
}

const GRAVITY: float = 1200.0

var boss_def: BossDefinition = null
var target_player: Player = null
var projectile_container: Node = null
var spawn_position: Vector2 = Vector2.ZERO
var arena_min_x: float = 0.0
var arena_max_x: float = 0.0

var run_mode: RunMode = RunMode.FULL_FIGHT
var loop_move_id: String = ""
var view_mode: BossMoveRenderer.ViewMode = BossMoveRenderer.ViewMode.COMPOSITE
var player_god_mode: bool = false

var health: HealthComponent = null
var current_phase_idx: int = 0
var current_move: BossMoveDefinition = null
var current_frame: int = -1

var _facing: float = -1.0
var _between_moves_timer: float = 0.55
var _last_move_id: String = ""
var _hit_flash_timer: float = 0.0
var _hit_player_ids_this_move: Array[String] = []
var _spawned_proj_indices: Array[int] = []
var _col_shape: CollisionShape2D = null
var _is_dead: bool = false


func _ready() -> void:
	add_to_group(&"enemies")

	_col_shape = CollisionShape2D.new()
	var rect_shape: RectangleShape2D = RectangleShape2D.new()
	rect_shape.size = Vector2(36.0, 44.0)
	_col_shape.shape = rect_shape
	add_child(_col_shape)

	health = HealthComponent.new()
	health.max_health = 30.0
	health.invuln_duration = 0.08
	add_child(health)
	health.died.connect(_on_died)

	if spawn_position == Vector2.ZERO:
		spawn_position = global_position


func load_boss(definition: BossDefinition) -> void:
	boss_def = definition
	if boss_def == null:
		return
	var shape: RectangleShape2D = _col_shape.shape as RectangleShape2D
	if shape != null:
		shape.size = Vector2(boss_def.body_width, boss_def.body_height)
	reset_boss()


func reset_boss() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	_is_dead = false
	visible = true
	current_phase_idx = 0
	current_move = null
	current_frame = -1
	_between_moves_timer = 0.45
	_last_move_id = ""
	_hit_flash_timer = 0.0
	_hit_player_ids_this_move.clear()
	_spawned_proj_indices.clear()
	if health != null and boss_def != null:
		health.reset_full(boss_def.max_health)
	reset_physics_interpolation()
	queue_redraw()


func start_single_move_loop(move_id: String) -> void:
	run_mode = RunMode.LOOP_SINGLE_MOVE
	loop_move_id = move_id
	reset_boss()
	_between_moves_timer = 0.30


func start_full_fight() -> void:
	run_mode = RunMode.FULL_FIGHT
	reset_boss()


func apply_player_hit(damage: float, knockback: Vector2, _is_melee: bool) -> bool:
	if _is_dead or health == null:
		return false
	var applied: bool = health.take_damage(damage, knockback)
	if applied:
		_hit_flash_timer = 0.12
		velocity.x += knockback.x * 0.25
		_check_phase_transition()
	return applied


func _physics_process(delta: float) -> void:
	if _is_dead or boss_def == null:
		return
	if health != null:
		health.tick(delta)
	if _hit_flash_timer > 0.0:
		_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)

	velocity.y = minf(velocity.y + GRAVITY * delta, 780.0)

	if run_mode == RunMode.IDLE_DUMMY:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
	elif current_move == null:
		_step_between_moves(delta)
	else:
		_step_active_move(delta)

	move_and_slide()
	if arena_max_x > arena_min_x:
		global_position.x = clampf(global_position.x, arena_min_x, arena_max_x)
	queue_redraw()


func _step_between_moves(delta: float) -> void:
	_face_player()
	# Gentle positioning drift during Full Fight
	if run_mode == RunMode.FULL_FIGHT and target_player != null:
		var dx: float = target_player.global_position.x - global_position.x
		var drift: float = signf(dx) * 85.0 if absf(dx) > 95.0 else 0.0
		velocity.x = move_toward(velocity.x, drift, 700.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)

	_between_moves_timer -= delta
	if _between_moves_timer <= 0.0:
		_pick_and_start_move()


func _pick_and_start_move() -> void:
	var chosen: BossMoveDefinition = null
	if run_mode == RunMode.LOOP_SINGLE_MOVE:
		chosen = boss_def.get_move(loop_move_id)
	else:
		chosen = _select_weighted_phase_move()

	if chosen == null:
		_between_moves_timer = 0.5
		return

	current_move = chosen
	current_frame = 0
	_last_move_id = chosen.id
	_hit_player_ids_this_move.clear()
	_spawned_proj_indices.clear()
	_face_player()
	move_started.emit(chosen.id)


func _select_weighted_phase_move() -> BossMoveDefinition:
	var entries: Array[Dictionary] = boss_def.get_phase_move_entries(current_phase_idx)
	if entries.is_empty():
		return null
	var dist: float = 180.0
	if target_player != null:
		dist = absf(target_player.global_position.x - global_position.x)

	var candidates: Array[Dictionary] = []
	for entry: Dictionary in entries:
		var mid: String = str(entry.get("move_id", ""))
		if boss_def.get_move(mid) == null:
			continue
		var min_d: float = float(entry.get("min_dist", 0.0))
		var max_d: float = float(entry.get("max_dist", 9999.0))
		if dist >= min_d and dist <= max_d:
			candidates.append(entry)

	if candidates.is_empty():
		candidates = entries

	# Avoid repeating the exact same move twice when alternatives exist
	if candidates.size() > 1 and _last_move_id != "":
		var filtered: Array[Dictionary] = []
		for entry: Dictionary in candidates:
			if str(entry.get("move_id", "")) != _last_move_id:
				filtered.append(entry)
		if not filtered.is_empty():
			candidates = filtered

	var total_weight: float = 0.0
	for entry: Dictionary in candidates:
		total_weight += maxf(0.1, float(entry.get("weight", 1.0)))

	var roll: float = randf() * total_weight
	var acc: float = 0.0
	for entry: Dictionary in candidates:
		acc += maxf(0.1, float(entry.get("weight", 1.0)))
		if roll <= acc:
			return boss_def.get_move(str(entry.get("move_id", "")))
	return boss_def.get_move(str(candidates[0].get("move_id", "")))


func _step_active_move(delta: float) -> void:
	if current_frame <= current_move.track_player_until_frame:
		_face_player()

	_apply_move_motion(delta)
	_process_move_projectiles()
	_process_move_hitboxes()

	frame_changed.emit(current_move.id, current_frame)
	current_frame += 1

	if current_frame >= current_move.get_total_frames():
		current_move = null
		current_frame = -1
		_between_moves_timer = 0.45 if run_mode == RunMode.LOOP_SINGLE_MOVE else 0.55


func _apply_move_motion(delta: float) -> void:
	var active_start: int = current_move.get_active_start_frame()
	var recovery_start: int = current_move.get_recovery_start_frame()
	var in_active: bool = current_frame >= active_start and current_frame < recovery_start

	match current_move.motion_mode:
		"charge":
			if in_active:
				velocity.x = _facing * current_move.motion_speed_x
			else:
				velocity.x = move_toward(velocity.x, 0.0, 1100.0 * delta)
		"leap":
			if current_frame == active_start:
				velocity.x = _facing * current_move.motion_speed_x
				velocity.y = current_move.motion_speed_y
			elif not in_active:
				velocity.x = move_toward(velocity.x, 0.0, 950.0 * delta)
		"backstep":
			if current_frame == 0:
				velocity.x = -_facing * current_move.motion_speed_x
			else:
				velocity.x = move_toward(velocity.x, 0.0, 720.0 * delta)
		_:
			velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)


func _process_move_projectiles() -> void:
	for i: int in range(current_move.projectiles.size()):
		if _spawned_proj_indices.has(i):
			continue
		var event: Dictionary = current_move.projectiles[i]
		if current_frame == int(event.get("spawn_frame", current_move.windup_frames)):
			_spawned_proj_indices.append(i)
			_spawn_projectile_volley(event)


func _spawn_projectile_volley(event: Dictionary) -> void:
	var host: Node = projectile_container if projectile_container != null else get_parent()
	if host == null:
		return

	var base_dir: Vector2 = Vector2(_facing, 0.0)
	var pattern: String = str(event.get("pattern", "aimed"))
	if (pattern == "aimed" or pattern == "fan") and target_player != null:
		var delta_vec: Vector2 = target_player.global_position - global_position
		if delta_vec.length() > 4.0:
			base_dir = delta_vec.normalized()

	var count: int = maxi(1, int(event.get("count", 1)))
	var spread_rad: float = deg_to_rad(float(event.get("spread_deg", 24.0)))
	var speed: float = float(event.get("speed", 420.0))
	var dmg: float = float(event.get("damage", 1.0))
	var col: Color = Color.from_string(
		str(event.get("color_hex", "#ff8c38")), Color(1.0, 0.55, 0.22)
	)

	for k: int in range(count):
		var offset_angle: float = 0.0
		if count > 1:
			var t: float = float(k) / float(count - 1) - 0.5
			offset_angle = t * spread_rad
		var dir: Vector2 = base_dir.rotated(offset_angle)
		var bolt: PlasmaProjectile = PlasmaProjectile.new()
		bolt.from_player = false
		bolt.damage = 0.0 if player_god_mode else dmg
		bolt.velocity = dir * speed
		bolt.bolt_color = col
		bolt.lifetime = 2.0
		host.add_child(bolt)
		bolt.global_position = global_position + dir * 20.0


func _process_move_hitboxes() -> void:
	if target_player == null or not is_instance_valid(target_player):
		return
	for hb: Dictionary in current_move.hitboxes:
		var s_frame: int = int(hb.get("start_frame", current_move.windup_frames))
		var e_frame: int = int(hb.get("end_frame", current_move.get_recovery_start_frame()))
		if current_frame < s_frame or current_frame >= e_frame:
			continue

		var hb_id: String = str(hb.get("id", "hb"))
		var center: Vector2 = (
			global_position
			+ Vector2(float(hb.get("offset_x", 0.0)) * _facing, float(hb.get("offset_y", 0.0)))
		)

		# Optional teleport-node disruption check!
		if bool(hb.get("disrupts_teleport_node", false)):
			var positions: Array[Vector2] = (
				target_player.teleport_controller.get_active_node_positions()
			)
			for npos: Vector2 in positions:
				if _point_in_hitbox(npos, center, hb):
					target_player.teleport_controller.clear_all_nodes()
					break

		if _hit_player_ids_this_move.has(hb_id):
			continue
		if _point_in_hitbox(target_player.global_position, center, hb):
			var push_dir: float = signf(target_player.global_position.x - global_position.x)
			if push_dir == 0.0:
				push_dir = _facing
			var kb: Vector2 = Vector2(
				push_dir * float(hb.get("knockback_x", 260.0)), float(hb.get("knockback_y", -240.0))
			)
			var dmg: float = 0.0 if player_god_mode else float(hb.get("damage", 1.0))
			if dmg <= 0.0:
				target_player.velocity = kb
				_hit_player_ids_this_move.append(hb_id)
			elif target_player.take_combat_damage(dmg, kb):
				_hit_player_ids_this_move.append(hb_id)


func _point_in_hitbox(point: Vector2, center: Vector2, hb: Dictionary) -> bool:
	if str(hb.get("shape", "circle")) == "box":
		var half_w: float = float(hb.get("width", 48.0)) * 0.5 + 10.0
		var half_h: float = float(hb.get("height", 36.0)) * 0.5 + 14.0
		return absf(point.x - center.x) <= half_w and absf(point.y - center.y) <= half_h
	var radius: float = float(hb.get("radius", 48.0)) + 10.0
	return point.distance_to(center) <= radius


func _check_phase_transition() -> void:
	if boss_def == null or health == null or health.max_health <= 0.0:
		return
	var ratio: float = health.current_health / health.max_health
	var new_phase: int = boss_def.get_phase_index_for_hp_ratio(ratio)
	if new_phase != current_phase_idx:
		current_phase_idx = new_phase
		phase_changed.emit(current_phase_idx)


func _face_player() -> void:
	if target_player == null or not is_instance_valid(target_player):
		return
	var dx: float = target_player.global_position.x - global_position.x
	if absf(dx) > 6.0:
		_facing = signf(dx)


func _on_died() -> void:
	_is_dead = true
	visible = false
	velocity = Vector2.ZERO
	defeated.emit()


func _draw() -> void:
	if _is_dead or boss_def == null:
		return
	BossMoveRenderer.draw_boss_frame(
		self,
		Vector2.ZERO,
		boss_def,
		current_move,
		current_frame,
		_facing,
		view_mode,
		_hit_flash_timer > 0.0
	)

	# Boss overhead HP bar + phase badge
	if health != null and health.max_health > 0.0:
		var bar_w: float = 56.0
		var hp_ratio: float = clampf(health.current_health / health.max_health, 0.0, 1.0)
		var bar_pos: Vector2 = Vector2(-bar_w * 0.5, -boss_def.body_height * 0.5 - 16.0)
		draw_rect(Rect2(bar_pos, Vector2(bar_w, 6.0)), Color(0.06, 0.08, 0.14, 0.92), true)
		var bar_col: Color = (
			Color(1.0, 0.28, 0.58, 0.95) if current_phase_idx > 0 else Color(0.95, 0.36, 0.42, 0.95)
		)
		draw_rect(Rect2(bar_pos, Vector2(bar_w * hp_ratio, 6.0)), bar_col, true)
		draw_rect(Rect2(bar_pos, Vector2(bar_w, 6.0)), Color(1.0, 0.82, 0.92, 0.6), false, 1.0)
