class_name BossMoveDefinition
extends Resource

## Data-driven definition for a single boss move, serialized 1:1 with
## `game/resources/bosses/<boss_id>/moves/<move_id>.json`.
## Clean top-level tracks enable opt-in track padlocks and factual Scope Receipts.

const FPS: float = 60.0

var id: String = "new_move"
var display_name: String = "New Move"
var description: String = ""
var locked_tracks: PackedStringArray = PackedStringArray()

# Track: timing (60 FPS integer frames)
var windup_frames: int = 38
var active_frames: int = 14
var recovery_frames: int = 40

# Track: motion
var motion_mode: String = "none"  # none | charge | leap | backstep
var motion_speed_x: float = 0.0
var motion_speed_y: float = 0.0
var track_player_until_frame: int = 24

# Track: telegraph
var telegraph_style: String = "ring"  # ring | lane | arc | burst
var telegraph_color_hex: String = "#ff3b52"
var telegraph_radius: float = 110.0
var telegraph_length: float = 220.0
var telegraph_width: float = 34.0
var telegraph_show_fill: bool = true

# Track: hitboxes (Array of Dictionaries)
var hitboxes: Array[Dictionary] = []

# Track: projectiles (Array of Dictionaries)
var projectiles: Array[Dictionary] = []

# Track: art
var art_sprite_path: String = ""
var art_tint_hex: String = "#b03d8e"
var art_scale: float = 1.0
var art_offset_x: float = 0.0
var art_offset_y: float = 0.0

# Runtime-only imported Texture2D (e.g., from browser PNG upload or res:// path)
var runtime_texture: Texture2D = null


func get_total_frames() -> int:
	return maxi(1, windup_frames + active_frames + recovery_frames)


func get_active_start_frame() -> int:
	return maxi(0, windup_frames)


func get_recovery_start_frame() -> int:
	return maxi(0, windup_frames + active_frames)


func get_fairness_summary() -> String:
	return (
		"Telegraph: %.2fs (%df)  |  Active: %.2fs (%df)  |  Punish: %.2fs (%df)"
		% [
			float(windup_frames) / FPS,
			windup_frames,
			float(active_frames) / FPS,
			active_frames,
			float(recovery_frames) / FPS,
			recovery_frames,
		]
	)


func is_track_locked(track_name: String) -> bool:
	return locked_tracks.has(track_name)


func set_track_locked(track_name: String, locked: bool) -> void:
	var idx: int = locked_tracks.find(track_name)
	if locked and idx == -1:
		locked_tracks.append(track_name)
	elif not locked and idx != -1:
		locked_tracks.remove_at(idx)


func duplicate_move(new_id: String, new_display_name: String) -> BossMoveDefinition:
	var clone: BossMoveDefinition = BossMoveDefinition.from_dict(to_dict())
	clone.id = new_id
	clone.display_name = new_display_name
	clone.runtime_texture = runtime_texture
	return clone


func to_dict() -> Dictionary:
	var locks: Array[String] = []
	for t: String in locked_tracks:
		locks.append(t)
	return {
		"id": id,
		"display_name": display_name,
		"description": description,
		"locked_tracks": locks,
		"timing":
		{
			"windup_frames": windup_frames,
			"active_frames": active_frames,
			"recovery_frames": recovery_frames,
		},
		"motion":
		{
			"mode": motion_mode,
			"speed_x": motion_speed_x,
			"speed_y": motion_speed_y,
			"track_player_until_frame": track_player_until_frame,
		},
		"telegraph":
		{
			"style": telegraph_style,
			"color_hex": telegraph_color_hex,
			"radius": telegraph_radius,
			"length": telegraph_length,
			"width": telegraph_width,
			"show_fill": telegraph_show_fill,
		},
		"hitboxes": hitboxes.duplicate(true),
		"projectiles": projectiles.duplicate(true),
		"art":
		{
			"sprite_path": art_sprite_path,
			"tint_hex": art_tint_hex,
			"scale": art_scale,
			"offset_x": art_offset_x,
			"offset_y": art_offset_y,
		},
	}


func to_json_text() -> String:
	return JSON.stringify(to_dict(), "  ")


static func from_dict(data: Dictionary) -> BossMoveDefinition:
	var move: BossMoveDefinition = BossMoveDefinition.new()
	move.id = str(data.get("id", "unnamed_move"))
	move.display_name = str(data.get("display_name", move.id))
	move.description = str(data.get("description", ""))

	var raw_locks: Variant = data.get("locked_tracks", [])
	if raw_locks is Array:
		var locks: PackedStringArray = PackedStringArray()
		for item: Variant in raw_locks as Array:
			locks.append(str(item))
		move.locked_tracks = locks

	var timing: Dictionary = data.get("timing", {}) as Dictionary
	move.windup_frames = int(timing.get("windup_frames", 38))
	move.active_frames = int(timing.get("active_frames", 14))
	move.recovery_frames = int(timing.get("recovery_frames", 40))

	var motion: Dictionary = data.get("motion", {}) as Dictionary
	move.motion_mode = str(motion.get("mode", "none"))
	move.motion_speed_x = float(motion.get("speed_x", 0.0))
	move.motion_speed_y = float(motion.get("speed_y", 0.0))
	move.track_player_until_frame = int(motion.get("track_player_until_frame", 24))

	var tele: Dictionary = data.get("telegraph", {}) as Dictionary
	move.telegraph_style = str(tele.get("style", "ring"))
	move.telegraph_color_hex = str(tele.get("color_hex", "#ff3b52"))
	move.telegraph_radius = float(tele.get("radius", 110.0))
	move.telegraph_length = float(tele.get("length", 220.0))
	move.telegraph_width = float(tele.get("width", 34.0))
	move.telegraph_show_fill = bool(tele.get("show_fill", true))

	move.hitboxes.clear()
	var raw_hb: Variant = data.get("hitboxes", [])
	if raw_hb is Array:
		for item: Variant in raw_hb as Array:
			if item is Dictionary:
				move.hitboxes.append((item as Dictionary).duplicate(true))

	move.projectiles.clear()
	var raw_proj: Variant = data.get("projectiles", [])
	if raw_proj is Array:
		for item: Variant in raw_proj as Array:
			if item is Dictionary:
				move.projectiles.append((item as Dictionary).duplicate(true))

	var art: Dictionary = data.get("art", {}) as Dictionary
	move.art_sprite_path = str(art.get("sprite_path", ""))
	move.art_tint_hex = str(art.get("tint_hex", "#b03d8e"))
	move.art_scale = float(art.get("scale", 1.0))
	move.art_offset_x = float(art.get("offset_x", 0.0))
	move.art_offset_y = float(art.get("offset_y", 0.0))
	if move.art_sprite_path != "" and ResourceLoader.exists(move.art_sprite_path):
		var loaded: Resource = load(move.art_sprite_path)
		if loaded is Texture2D:
			move.runtime_texture = loaded as Texture2D

	return move


static func from_json_file(file_path: String) -> BossMoveDefinition:
	if not FileAccess.file_exists(file_path):
		return null
	var text: String = FileAccess.get_file_as_string(file_path)
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		return from_dict(parsed as Dictionary)
	return null
