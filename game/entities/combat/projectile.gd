class_name PlasmaProjectile
extends Area2D

## Clean sci-fi plasma bolt used by ranged combat.
## Collides against terrain (StaticBody2D) and damages enemy/player targets cleanly.

var velocity: Vector2 = Vector2.RIGHT * 650.0
var damage: float = 1.0
var lifetime: float = 1.2
var from_player: bool = true
var bolt_color: Color = Color(0.28, 0.96, 1.0)

var _age: float = 0.0


func _ready() -> void:
	var shape_node: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 5.0
	shape_node.shape = circle
	add_child(shape_node)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	global_position += velocity * delta
	queue_redraw()


func _draw() -> void:
	var dir: Vector2 = velocity.normalized() if velocity.length() > 0.01 else Vector2.RIGHT
	draw_line(
		-dir * 11.0, dir * 5.0, Color(bolt_color.r, bolt_color.g, bolt_color.b, 0.55), 5.0, true
	)
	draw_circle(Vector2.ZERO, 4.2, bolt_color)
	draw_circle(Vector2.ZERO, 2.0, Color(1.0, 1.0, 1.0))


func _on_body_entered(body: Node2D) -> void:
	if body is StaticBody2D:
		queue_free()
		return
	if from_player and body.has_method("apply_player_hit"):
		var kb: Vector2 = Vector2(signf(velocity.x) * 90.0, -70.0)
		body.call("apply_player_hit", damage, kb, false)
		queue_free()
	elif not from_player and body is Player:
		var player: Player = body as Player
		var kb: Vector2 = Vector2(signf(velocity.x) * 200.0, -180.0)
		player.take_combat_damage(damage, kb)
		queue_free()
