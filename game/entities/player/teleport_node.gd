class_name TeleportNode
extends Node2D

## Visual and spatial representation of a placed teleportation beacon.
## Stores optional surface_normal for the experimental surface-redirect mode.

var surface_normal: Vector2 = Vector2.ZERO
var _pulse_time: float = 0.0


func _process(delta: float) -> void:
	_pulse_time += delta
	queue_redraw()


func _draw() -> void:
	var pulse: float = 0.5 + 0.5 * sin(_pulse_time * 5.0)
	var outer_radius: float = 14.0 + pulse * 3.5

	# Subtle astronaut arrival footprint outline (20x28 hull)
	var hull_rect: Rect2 = Rect2(Vector2(-10.0, -14.0), Vector2(20.0, 28.0))
	draw_rect(hull_rect, Color(0.25, 0.92, 1.0, 0.10 + pulse * 0.06), true)
	draw_rect(hull_rect, Color(0.35, 0.95, 1.0, 0.45), false, 1.5)

	# Outer glowing ring
	draw_arc(
		Vector2.ZERO,
		outer_radius,
		0.0,
		TAU,
		28,
		Color(0.2, 0.9, 1.0, 0.35 + pulse * 0.35),
		1.8,
		true
	)

	# Diamond beacon core
	var core_size: float = 6.5
	var diamond: PackedVector2Array = PackedVector2Array(
		[
			Vector2(0.0, -core_size),
			Vector2(core_size, 0.0),
			Vector2(0.0, core_size),
			Vector2(-core_size, 0.0),
		]
	)
	draw_colored_polygon(diamond, Color(0.55, 0.98, 1.0, 0.95))
	draw_circle(Vector2.ZERO, 2.4, Color(1.0, 1.0, 1.0, 1.0))

	# Optional surface-normal indicator when experimental redirect detects a surface
	if surface_normal != Vector2.ZERO:
		draw_line(Vector2.ZERO, surface_normal * 20.0, Color(1.0, 0.78, 0.25, 0.85), 2.0, true)
