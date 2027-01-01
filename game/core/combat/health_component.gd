class_name HealthComponent
extends Node

## Reusable health and invulnerability component for Player and Enemies.

signal health_changed(current: float, max_hp: float)
signal damaged(amount: float, knockback: Vector2)
signal died

@export var max_health: float = 5.0
@export var invuln_duration: float = 0.5

var current_health: float = 5.0
var invuln_timer: float = 0.0


func _ready() -> void:
	current_health = max_health


func reset_full(new_max: float = -1.0) -> void:
	if new_max > 0.0:
		max_health = new_max
	current_health = max_health
	invuln_timer = 0.0
	health_changed.emit(current_health, max_health)


func tick(delta: float) -> void:
	if invuln_timer > 0.0:
		invuln_timer = maxf(0.0, invuln_timer - delta)


func is_invulnerable() -> bool:
	return invuln_timer > 0.0


func is_dead() -> bool:
	return current_health <= 0.0


func take_damage(amount: float, knockback: Vector2 = Vector2.ZERO) -> bool:
	if amount <= 0.0 or is_dead() or is_invulnerable():
		return false
	current_health = maxf(0.0, current_health - amount)
	if invuln_duration > 0.0:
		invuln_timer = invuln_duration
	health_changed.emit(current_health, max_health)
	damaged.emit(amount, knockback)
	if current_health <= 0.0:
		died.emit()
	return true
