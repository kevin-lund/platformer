class_name PlayerCombatConfig
extends Resource

## Tunable combat parameters for melee slash, ranged plasma blaster, and health.
## Saved in `.tres` files and mutated live by the Movement Gym tuning UI.

@export_group("Health & Defense")
@export var max_health: int = 5
@export var hurt_invuln_time: float = 0.75
@export var hurt_knockback_x: float = 240.0
@export var hurt_knockback_y: float = -220.0

@export_group("Melee Energy Blade")
@export var melee_damage: float = 2.0
@export var melee_momentum_bonus_scale: float = 0.004
@export var melee_range: float = 54.0
@export var melee_arc_height: float = 44.0
@export var melee_active_time: float = 0.12
@export var melee_cooldown: float = 0.28
@export var melee_knockback_x: float = 220.0
@export var melee_recharges_node: bool = true

@export_group("Ranged Plasma Blaster")
@export var ranged_damage: float = 1.0
@export var ranged_projectile_speed: float = 680.0
@export var ranged_cooldown: float = 0.32
@export var ranged_lifetime: float = 1.20
@export var ranged_recoil_speed: float = 65.0


func compute_melee_damage(player_speed: float) -> float:
	return melee_damage + maxf(0.0, player_speed) * maxf(0.0, melee_momentum_bonus_scale)


func copy_from(other: PlayerCombatConfig) -> void:
	max_health = other.max_health
	hurt_invuln_time = other.hurt_invuln_time
	hurt_knockback_x = other.hurt_knockback_x
	hurt_knockback_y = other.hurt_knockback_y
	melee_damage = other.melee_damage
	melee_momentum_bonus_scale = other.melee_momentum_bonus_scale
	melee_range = other.melee_range
	melee_arc_height = other.melee_arc_height
	melee_active_time = other.melee_active_time
	melee_cooldown = other.melee_cooldown
	melee_knockback_x = other.melee_knockback_x
	melee_recharges_node = other.melee_recharges_node
	ranged_damage = other.ranged_damage
	ranged_projectile_speed = other.ranged_projectile_speed
	ranged_cooldown = other.ranged_cooldown
	ranged_lifetime = other.ranged_lifetime
	ranged_recoil_speed = other.ranged_recoil_speed


func to_tres_text() -> String:
	var melee_recharge_str: String = "true" if melee_recharges_node else "false"
	var lines: PackedStringArray = [
		'[gd_resource type="Resource" script_class="PlayerCombatConfig" load_steps=2 format=3]',
		"",
		'[ext_resource type="Script" path="res://resources/player_combat_config.gd" id="1"]',
		"",
		"[resource]",
		'script = ExtResource("1")',
		"max_health = %d" % max_health,
		"hurt_invuln_time = %.3f" % hurt_invuln_time,
		"hurt_knockback_x = %.2f" % hurt_knockback_x,
		"hurt_knockback_y = %.2f" % hurt_knockback_y,
		"melee_damage = %.2f" % melee_damage,
		"melee_momentum_bonus_scale = %.4f" % melee_momentum_bonus_scale,
		"melee_range = %.2f" % melee_range,
		"melee_arc_height = %.2f" % melee_arc_height,
		"melee_active_time = %.3f" % melee_active_time,
		"melee_cooldown = %.3f" % melee_cooldown,
		"melee_knockback_x = %.2f" % melee_knockback_x,
		"melee_recharges_node = %s" % melee_recharge_str,
		"ranged_damage = %.2f" % ranged_damage,
		"ranged_projectile_speed = %.2f" % ranged_projectile_speed,
		"ranged_cooldown = %.3f" % ranged_cooldown,
		"ranged_lifetime = %.2f" % ranged_lifetime,
		"ranged_recoil_speed = %.2f" % ranged_recoil_speed,
	]
	return "\n".join(lines)
