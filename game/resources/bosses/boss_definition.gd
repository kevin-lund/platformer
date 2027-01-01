class_name BossDefinition
extends Resource

## Data-driven Boss definition backed by `boss.json` + per-move `moves/<slug>.json`.
## Keeps macro phase/move-tree config separate from individual move files.

var id: String = "warden_mk1"
var display_name: String = "Alien Warden Mk.I"
var description: String = ""
var max_health: float = 30.0
var body_width: float = 36.0
var body_height: float = 44.0
var base_color_hex: String = "#9d347d"
var move_ids: PackedStringArray = PackedStringArray()
var phases: Array[Dictionary] = []

## Runtime dictionary mapping move_id (String) -> BossMoveDefinition.
var moves: Dictionary = {}


func get_move(move_id: String) -> BossMoveDefinition:
	if moves.has(move_id):
		return moves[move_id] as BossMoveDefinition
	return null


func add_or_update_move(move: BossMoveDefinition) -> void:
	if move == null:
		return
	moves[move.id] = move
	if not move_ids.has(move.id):
		move_ids.append(move.id)


func get_ordered_moves() -> Array[BossMoveDefinition]:
	var result: Array[BossMoveDefinition] = []
	for mid: String in move_ids:
		if moves.has(mid):
			result.append(moves[mid] as BossMoveDefinition)
	return result


func get_phase_index_for_hp_ratio(hp_ratio: float) -> int:
	var best_idx: int = 0
	for i: int in range(phases.size()):
		var threshold: float = float(phases[i].get("hp_threshold", 1.0))
		if hp_ratio <= threshold:
			best_idx = i
	return best_idx


func get_phase_move_entries(phase_index: int) -> Array[Dictionary]:
	if phase_index >= 0 and phase_index < phases.size():
		var raw_entries: Variant = phases[phase_index].get("moves", [])
		if raw_entries is Array:
			var typed: Array[Dictionary] = []
			for item: Variant in raw_entries as Array:
				if item is Dictionary:
					typed.append(item as Dictionary)
			if not typed.is_empty():
				return typed
	# Fallback: equal weights across all loaded moves
	var fallback: Array[Dictionary] = []
	for mid: String in move_ids:
		fallback.append({"move_id": mid, "weight": 1.0, "min_dist": 0.0, "max_dist": 9999.0})
	return fallback


func to_dict() -> Dictionary:
	var ids: Array[String] = []
	for mid: String in move_ids:
		ids.append(mid)
	return {
		"id": id,
		"display_name": display_name,
		"description": description,
		"max_health": max_health,
		"body_width": body_width,
		"body_height": body_height,
		"base_color_hex": base_color_hex,
		"move_ids": ids,
		"phases": phases.duplicate(true),
	}


static func load_from_directory(dir_path: String) -> BossDefinition:
	var clean_dir: String = dir_path.trim_suffix("/")
	var boss_file: String = "%s/boss.json" % clean_dir
	if not FileAccess.file_exists(boss_file):
		return null
	var text: String = FileAccess.get_file_as_string(boss_file)
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return null
	var data: Dictionary = parsed as Dictionary

	var boss: BossDefinition = BossDefinition.new()
	boss.id = str(data.get("id", "unknown_boss"))
	boss.display_name = str(data.get("display_name", boss.id))
	boss.description = str(data.get("description", ""))
	boss.max_health = float(data.get("max_health", 30.0))
	boss.body_width = float(data.get("body_width", 36.0))
	boss.body_height = float(data.get("body_height", 44.0))
	boss.base_color_hex = str(data.get("base_color_hex", "#9d347d"))

	var raw_ids: Variant = data.get("move_ids", [])
	if raw_ids is Array:
		for item: Variant in raw_ids as Array:
			var mid: String = str(item)
			boss.move_ids.append(mid)
			var move_path: String = "%s/moves/%s.json" % [clean_dir, mid]
			var move_def: BossMoveDefinition = BossMoveDefinition.from_json_file(move_path)
			if move_def != null:
				boss.moves[mid] = move_def

	var raw_phases: Variant = data.get("phases", [])
	if raw_phases is Array:
		for item: Variant in raw_phases as Array:
			if item is Dictionary:
				boss.phases.append((item as Dictionary).duplicate(true))

	return boss
