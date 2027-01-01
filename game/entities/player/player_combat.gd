class_name PlayerCombat
extends Node2D

## Composed combat controller for the Player: close-range momentum-scaled energy blade
## and cursor-aimed plasma blaster. Cleanly decoupled via signals and PlayerCombatConfig.

signal melee_performed(direction: Vector2, computed_damage: float)
signal melee_hit_landed(target: Node, damage: float)
signal ranged_fired(direction: Vector2)

var config: PlayerCombatConfig = null
var projectile_container: Node = null

var _melee_cooldown_timer: float = 0.0
var _melee_active_timer: float = 0.0
var _ranged_cooldown_timer: float = 0.0
var _slash_dir: Vector2 = Vector2.RIGHT
var _slash_damage: float = 2.0
var _slash_was_boosted: bool = false
var _hit_ids_this_swing: Array[int] = []


func tick_combat(player: Player, delta: float) -> void:
	if config == null:
		return
	_melee_cooldown_timer = maxf(0.0, _melee_cooldown_timer - delta)
	_ranged_cooldown_timer = maxf(0.0, _ranged_cooldown_timer - delta)

	if player.input_source.is_melee_just_pressed() and _melee_cooldown_timer <= 0.0:
		_start_melee_slash(player)

	if player.input_source.is_ranged_just_pressed() and _ranged_cooldown_timer <= 0.0:
		_fire_ranged_bolt(player)

	if _melee_active_timer > 0.0:
		_melee_active_timer = maxf(0.0, _melee_active_timer - delta)
		_check_melee_hits(player)
		queue_redraw()
	elif _slash_damage > 0.0:
		queue_redraw()


func reset_combat() -> void:
	_melee_cooldown_timer = 0.0
	_melee_active_timer = 0.0
	_ranged_cooldown_timer = 0.0
	_hit_ids_this_swing.clear()
	queue_redraw()


func _start_melee_slash(player: Player) -> void:
	var aim: Vector2 = player.input_source.get_aim_direction(player, player.facing)
	var slash_x: float = 1.0 if aim.x >= 0.0 else -1.0
	if absf(aim.x) < 0.25 and absf(aim.y) > 0.65:
		_slash_dir = Vector2(0.0, signf(aim.y))
	else:
		_slash_dir = Vector2(slash_x, clampf(aim.y * 0.45, -0.45, 0.45)).normalized()
		player.facing = slash_x

	var speed: float = player.velocity.length()
	_slash_damage = config.compute_melee_damage(speed)
	_slash_was_boosted = _slash_damage > config.melee_damage + 0.65
	_melee_active_timer = config.melee_active_time
	_melee_cooldown_timer = config.melee_cooldown
	_hit_ids_this_swing.clear()

	_check_melee_hits(player)
	melee_performed.emit(_slash_dir, _slash_damage)
	queue_redraw()


func _check_melee_hits(player: Player) -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var swing_center: Vector2 = player.global_position + _slash_dir * (config.melee_range * 0.58)
	var hit_radius: float = maxf(config.melee_range * 0.55, config.melee_arc_height * 0.62)

	for enemy_node: Node in tree.get_nodes_in_group(&"enemies"):
		if not (enemy_node is Node2D):
			continue
		var id: int = enemy_node.get_instance_id()
		if _hit_ids_this_swing.has(id):
			continue
		var enemy_2d: Node2D = enemy_node as Node2D
		if enemy_2d.global_position.distance_to(swing_center) <= hit_radius + 18.0:
			if enemy_2d.has_method("apply_player_hit"):
				var kb_x: float = signf(_slash_dir.x) if absf(_slash_dir.x) > 0.1 else player.facing
				var kb: Vector2 = Vector2(kb_x * config.melee_knockback_x, -140.0)
				var hit_ok: bool = enemy_2d.call("apply_player_hit", _slash_damage, kb, true)
				if hit_ok:
					_hit_ids_this_swing.append(id)
					if config.melee_recharges_node:
						player.teleport_controller.notify_grounded()
					melee_hit_landed.emit(enemy_2d, _slash_damage)


func _fire_ranged_bolt(player: Player) -> void:
	var aim: Vector2 = player.input_source.get_aim_direction(player, player.facing)
	if absf(aim.x) > 0.1:
		player.facing = signf(aim.x)

	var bolt: PlasmaProjectile = PlasmaProjectile.new()
	bolt.from_player = true
	bolt.damage = config.ranged_damage
	bolt.lifetime = config.ranged_lifetime
	bolt.velocity = aim * config.ranged_projectile_speed
	bolt.global_position = player.global_position + aim * 16.0

	var host: Node = _resolve_projectile_host(player)
	if host != null:
		host.add_child(bolt)
		bolt.global_position = player.global_position + aim * 16.0

	if config.ranged_recoil_speed > 0.0:
		player.velocity -= aim * config.ranged_recoil_speed

	_ranged_cooldown_timer = config.ranged_cooldown
	ranged_fired.emit(aim)


func _resolve_projectile_host(player: Player) -> Node:
	if projectile_container != null and is_instance_valid(projectile_container):
		return projectile_container
	return player.get_parent()


func _draw() -> void:
	if _melee_active_timer <= 0.0 or config == null:
		return
	var ratio: float = clampf(_melee_active_timer / maxf(config.melee_active_time, 0.01), 0.0, 1.0)
	var base_angle: float = _slash_dir.angle()
	var sweep: float = 1.25
	var arc_color: Color = (
		Color(1.0, 0.78, 0.22, ratio * 0.95)
		if _slash_was_boosted
		else Color(0.32, 0.96, 1.0, ratio * 0.92)
	)
	var radius: float = config.melee_range * 0.85
	draw_arc(
		Vector2.ZERO,
		radius,
		base_angle - sweep * 0.5,
		base_angle + sweep * 0.5,
		20,
		arc_color,
		8.0 * ratio + 2.0,
		true
	)
	draw_arc(
		Vector2.ZERO,
		radius * 0.72,
		base_angle - sweep * 0.42,
		base_angle + sweep * 0.42,
		16,
		Color(1.0, 1.0, 1.0, ratio * 0.75),
		3.0,
		true
	)
