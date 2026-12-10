class_name TeleportNodeConfig
extends Resource

## Tunable parameters for the momentum-conserving Teleport Node mechanic.
## Saved in `.tres` files and mutated live by the Movement Gym tuning UI.

@export var max_nodes: int = 1
@export var place_cooldown: float = 0.04
@export var teleport_cooldown: float = 0.05
@export var teleport_input_buffer: float = 0.10
@export var teleport_hitstop: float = 0.03
@export var teleport_coyote_time: float = 0.12
@export var camera_warp_smoothing: float = 18.0
@export var require_ground_recharge_after_teleport: bool = true
@export var experimental_surface_redirect: bool = false


func copy_from(other: TeleportNodeConfig) -> void:
	max_nodes = other.max_nodes
	place_cooldown = other.place_cooldown
	teleport_cooldown = other.teleport_cooldown
	teleport_input_buffer = other.teleport_input_buffer
	teleport_hitstop = other.teleport_hitstop
	teleport_coyote_time = other.teleport_coyote_time
	camera_warp_smoothing = other.camera_warp_smoothing
	require_ground_recharge_after_teleport = other.require_ground_recharge_after_teleport
	experimental_surface_redirect = other.experimental_surface_redirect


func to_tres_text() -> String:
	var recharge_str: String = "true" if require_ground_recharge_after_teleport else "false"
	var redirect_str: String = "true" if experimental_surface_redirect else "false"
	var lines: PackedStringArray = [
		'[gd_resource type="Resource" script_class="TeleportNodeConfig" load_steps=2 format=3]',
		"",
		'[ext_resource type="Script" path="res://resources/teleport_node_config.gd" id="1"]',
		"",
		"[resource]",
		'script = ExtResource("1")',
		"max_nodes = %d" % max_nodes,
		"place_cooldown = %.3f" % place_cooldown,
		"teleport_cooldown = %.3f" % teleport_cooldown,
		"teleport_input_buffer = %.3f" % teleport_input_buffer,
		"teleport_hitstop = %.3f" % teleport_hitstop,
		"teleport_coyote_time = %.3f" % teleport_coyote_time,
		"camera_warp_smoothing = %.2f" % camera_warp_smoothing,
		"require_ground_recharge_after_teleport = %s" % recharge_str,
		"experimental_surface_redirect = %s" % redirect_str,
	]
	return "\n".join(lines)
