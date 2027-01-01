class_name ArenaEnemy
extends CharacterBody2D

## Deliberately telegraphed placeholder alien enemy for Combat Sandbox testing.
## Designed to make pre-placed Teleport Node dodges feel tense, readable, and rewarding.

enum EnemyType {
	SLAMMER,
	CHARGER,
}

enum AIState {
	PATROL,
	TELEGRAPH,
	ATTACK,
	RECOVER,
	DEAD,
}

const GRAVITY: float = 1200.0

var enemy_type: EnemyType = EnemyType.SLAMMER
var target_player: Player = null
var spawn_position: Vector2 = Vector2.ZERO
var patrol_min_x: float = 0.0
var patrol_max_x: float = 0.0

var health: HealthComponent = null
var state: AIState = AIState.PATROL

var _state_timer: float = 0.0
var _facing: float = -1.0
var _hit_flash_timer: float = 0.0
var _attack_hit_player: bool = false
var _slam_radius: float = 112.0
var _charge_speed: float = 470.0


func _ready() -> void:
	add_to_group(&"enemies")

	var col: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(28.0, 34.0) if enemy_type == EnemyType.SLAMMER else Vector2(30.0, 26.0)
	col.shape = shape
	add_child(col)

	health = HealthComponent.new()
	health.max_health = 8.0 if enemy_type == EnemyType.SLAMMER else 6.0
	health.invuln_duration = 0.12
	add_child(health)
	health.reset_full()
	health.died.connect(_on_died)

	if spawn_position == Vector2.ZERO:
		spawn_position = global_position


func reset_enemy() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	state = AIState.PATROL
	_state_timer = 0.0
	_hit_flash_timer = 0.0
	_attack_hit_player = false
	visible = true
	if health != null:
		health.reset_full()
	reset_physics_interpolation()
	queue_redraw()


func apply_player_hit(damage: float, knockback: Vector2, _is_melee: bool) -> bool:
	if state == AIState.DEAD or health == null:
		return false
	var applied: bool = health.take_damage(damage, knockback)
	if applied:
		_hit_flash_timer = 0.14
		velocity.x += knockback.x * 0.55
		velocity.y = minf(velocity.y, knockback.y * 0.45)
	return applied


func _physics_process(delta: float) -> void:
	if state == AIState.DEAD:
		return
	if health != null:
		health.tick(delta)
	if _hit_flash_timer > 0.0:
		_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)

	velocity.y = minf(velocity.y + GRAVITY * delta, 720.0)

	match state:
		AIState.PATROL:
			_step_patrol(delta)
		AIState.TELEGRAPH:
			_step_telegraph(delta)
		AIState.ATTACK:
			_step_attack(delta)
		AIState.RECOVER:
			_step_recover(delta)

	move_and_slide()
	if patrol_max_x > patrol_min_x:
		global_position.x = clampf(global_position.x, patrol_min_x, patrol_max_x)
	queue_redraw()


func _step_patrol(delta: float) -> void:
	var speed: float = 82.0 if enemy_type == EnemyType.SLAMMER else 108.0
	if target_player != null and is_instance_valid(target_player):
		var to_player: Vector2 = target_player.global_position - global_position
		if absf(to_player.x) > 10.0 and absf(to_player.x) < 440.0 and absf(to_player.y) < 220.0:
			_facing = signf(to_player.x)
		var trigger_dist: float = 98.0 if enemy_type == EnemyType.SLAMMER else 260.0
		var same_band: bool = (
			absf(to_player.y) < (110.0 if enemy_type == EnemyType.SLAMMER else 64.0)
		)
		if absf(to_player.x) <= trigger_dist and same_band:
			state = AIState.TELEGRAPH
			_state_timer = 0.68 if enemy_type == EnemyType.SLAMMER else 0.62
			_attack_hit_player = false
			velocity.x = 0.0
			return

	velocity.x = move_toward(velocity.x, _facing * speed, 600.0 * delta)
	if patrol_max_x > patrol_min_x:
		if global_position.x <= patrol_min_x + 4.0:
			_facing = 1.0
		elif global_position.x >= patrol_max_x - 4.0:
			_facing = -1.0


func _step_telegraph(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
	_state_timer -= delta
	if _state_timer <= 0.0:
		state = AIState.ATTACK
		_attack_hit_player = false
		if enemy_type == EnemyType.SLAMMER:
			_state_timer = 0.22
		else:
			_state_timer = 0.44
			velocity.x = _facing * _charge_speed


func _step_attack(delta: float) -> void:
	_state_timer -= delta
	if enemy_type == EnemyType.SLAMMER:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		_check_player_overlap_damage(_slam_radius)
	else:
		velocity.x = _facing * _charge_speed
		_check_player_overlap_damage(30.0)
		if is_on_wall():
			_state_timer = 0.0

	if _state_timer <= 0.0:
		state = AIState.RECOVER
		_state_timer = 0.72 if enemy_type == EnemyType.SLAMMER else 0.85


func _step_recover(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 800.0 * delta)
	_state_timer -= delta
	if _state_timer <= 0.0:
		state = AIState.PATROL


func _check_player_overlap_damage(radius: float) -> void:
	if _attack_hit_player or target_player == null or not is_instance_valid(target_player):
		return
	var dist: float = target_player.global_position.distance_to(global_position)
	if dist <= radius:
		var push_dir: float = signf(target_player.global_position.x - global_position.x)
		if push_dir == 0.0:
			push_dir = _facing
		var kb: Vector2 = Vector2(push_dir * 260.0, -240.0)
		if target_player.take_combat_damage(1.0, kb):
			_attack_hit_player = true


func _on_died() -> void:
	state = AIState.DEAD
	visible = false
	velocity = Vector2.ZERO


func _draw() -> void:
	if state == AIState.DEAD:
		return

	# Draw unmistakable red telegraph / active attack zones
	if enemy_type == EnemyType.SLAMMER:
		if state == AIState.TELEGRAPH:
			var fill_ratio: float = clampf(1.0 - (_state_timer / 0.68), 0.0, 1.0)
			draw_circle(Vector2.ZERO, _slam_radius, Color(1.0, 0.2, 0.28, 0.10))
			draw_circle(Vector2.ZERO, _slam_radius * fill_ratio, Color(1.0, 0.24, 0.30, 0.22))
			draw_arc(
				Vector2.ZERO, _slam_radius, 0.0, TAU, 36, Color(1.0, 0.32, 0.38, 0.88), 2.2, true
			)
		elif state == AIState.ATTACK:
			draw_circle(Vector2.ZERO, _slam_radius, Color(1.0, 0.34, 0.22, 0.42))
			draw_arc(
				Vector2.ZERO, _slam_radius, 0.0, TAU, 36, Color(1.0, 0.82, 0.36, 0.95), 4.0, true
			)
	else:
		if state == AIState.TELEGRAPH:
			var charge_len: float = 220.0
			var end_pt: Vector2 = Vector2(_facing * charge_len, 0.0)
			draw_line(Vector2.ZERO, end_pt, Color(1.0, 0.25, 0.32, 0.85), 4.0, true)
			draw_line(
				end_pt,
				end_pt + Vector2(-_facing * 12.0, -8.0),
				Color(1.0, 0.25, 0.32, 0.95),
				3.0,
				true
			)
			draw_line(
				end_pt,
				end_pt + Vector2(-_facing * 12.0, 8.0),
				Color(1.0, 0.25, 0.32, 0.95),
				3.0,
				true
			)
		elif state == AIState.ATTACK:
			draw_line(
				Vector2.ZERO, Vector2(-_facing * 44.0, 0.0), Color(1.0, 0.45, 0.2, 0.8), 10.0, true
			)

	# Alien Sentinel body
	var is_slammer: bool = enemy_type == EnemyType.SLAMMER
	var base_col: Color = Color(0.68, 0.24, 0.56) if is_slammer else Color(0.86, 0.32, 0.24)
	if _hit_flash_timer > 0.0:
		base_col = Color(1.0, 1.0, 1.0)
	elif state == AIState.RECOVER:
		base_col = base_col.darkened(0.32)

	var hull: Rect2 = (
		Rect2(Vector2(-14.0, -17.0), Vector2(28.0, 34.0))
		if is_slammer
		else Rect2(Vector2(-15.0, -13.0), Vector2(30.0, 26.0))
	)
	draw_rect(hull, base_col, true)
	draw_rect(hull, Color(1.0, 0.72, 0.85, 0.6), false, 1.5)

	# Glowing alien eye facing target
	var eye_x: float = 5.0 if _facing >= 0.0 else -9.0
	draw_rect(Rect2(Vector2(eye_x, -6.0), Vector2(5.0, 4.0)), Color(1.0, 0.92, 0.35), true)

	# Overhead health bar
	if health != null and health.max_health > 0.0:
		var bar_w: float = 34.0
		var hp_ratio: float = clampf(health.current_health / health.max_health, 0.0, 1.0)
		var bar_pos: Vector2 = Vector2(-bar_w * 0.5, hull.position.y - 11.0)
		draw_rect(Rect2(bar_pos, Vector2(bar_w, 5.0)), Color(0.08, 0.1, 0.16, 0.9), true)
		draw_rect(
			Rect2(bar_pos, Vector2(bar_w * hp_ratio, 5.0)), Color(0.96, 0.32, 0.42, 0.95), true
		)
