class_name GymWorldBuilder
extends Node2D

## Procedurally builds the tile-measured Movement & Teleport Gym stations
## with clean alien-research-facility visuals and world-space signage.

const TILE: float = 32.0
const WORLD_WIDTH: float = 6336.0
const WORLD_HEIGHT: float = 832.0

var _blocks: Array[Rect2] = []
var _station_spawns: Array[Dictionary] = []
var _enemies: Array[ArenaEnemy] = []
var _labels_layer: Node2D = null


func _ready() -> void:
	_labels_layer = Node2D.new()
	_labels_layer.name = "StationSigns"
	add_child(_labels_layer)
	_build_geometry()
	queue_redraw()


func get_station_spawns() -> Array[Dictionary]:
	return _station_spawns


func bind_combat_player(player: Player) -> void:
	for enemy: ArenaEnemy in _enemies:
		enemy.target_player = player


func reset_enemies() -> void:
	for enemy: ArenaEnemy in _enemies:
		enemy.reset_enemy()


func get_enemies() -> Array[ArenaEnemy]:
	return _enemies


func _build_geometry() -> void:
	# Outer boundary walls and main base floor (y = 640 -> tile row 20)
	_add_block_tiles(0, 20, 198, 4)
	_add_block_tiles(-2, -4, 2, 28)
	_add_block_tiles(198, -4, 2, 28)

	_build_station_1_sprint_and_perch()
	_build_station_2_jump_and_pseudo_double_jump()
	_build_station_3_wall_kick_and_carry()
	_build_station_4_drop_shaft_and_corner_assist()
	_build_station_5_combat_arena()


func _build_station_1_sprint_and_perch() -> void:
	_station_spawns.append(
		{"name": "1: Sprint & Perch", "position": Vector2(4.0 * TILE, 19.0 * TILE)}
	)
	_add_sign(
		Vector2(2.0 * TILE, 9.5 * TILE),
		"STATION 1 — SPRINT TRACK & RUNWAY-TO-PERCH",
		(
			"Place a node on the small elevated perch -> Sprint along the floor -> "
			+ "Warp at max speed & leap the wide gap!"
		)
	)

	# Small cramped elevated perch (2 tiles wide) & distant target platform (8-tile gap)
	_add_block_tiles(19, 15, 2, 1)
	_add_block_tiles(29, 15, 5, 1)
	# Step stone to reach perch easily
	_add_block_tiles(15, 17, 2, 1)
	_add_marker_label(Vector2(19.0 * TILE, 14.0 * TILE), "PERCH (Drop Node)")
	_add_marker_label(Vector2(29.2 * TILE, 14.0 * TILE), "TARGET (8-tile gap)")

	# Divider low step between Station 1 & Station 2
	_add_block_tiles(37, 18, 2, 2)


func _build_station_2_jump_and_pseudo_double_jump() -> void:
	_station_spawns.append(
		{"name": "2: Pseudo Double-Jump", "position": Vector2(41.0 * TILE, 19.0 * TILE)}
	)
	_add_sign(
		Vector2(40.0 * TILE, 7.0 * TILE),
		"STATION 2 — JUMP RULER & PSEUDO DOUBLE-JUMP",
		(
			"Jump to apex -> Place mid-air node -> Land -> "
			+ "Jump & immediately Warp to carry fresh upward velocity!"
		)
	)

	# Jump height ruler platforms (2, 3, 4 tiles above floor y=20)
	_add_block_tiles(44, 18, 3, 2)
	_add_marker_label(Vector2(44.4 * TILE, 17.1 * TILE), "2T")

	_add_block_tiles(49, 17, 3, 3)
	_add_marker_label(Vector2(49.4 * TILE, 16.1 * TILE), "3T")

	_add_block_tiles(54, 16, 3, 4)
	_add_marker_label(Vector2(54.4 * TILE, 15.1 * TILE), "4T")

	# Tall 6.5-tile platform designed specifically for Pseudo Double-Jump
	_add_block_tiles(61, 13, 6, 1)
	_add_block_tiles(66, 14, 1, 6)
	_add_marker_label(Vector2(61.2 * TILE, 12.0 * TILE), "7T LEDGE (Pseudo Double-Jump!)")

	# Divider low step between Station 2 & 3
	_add_block_tiles(72, 18, 2, 2)


func _build_station_3_wall_kick_and_carry() -> void:
	_station_spawns.append(
		{"name": "3: Wall-Kick Carry", "position": Vector2(77.0 * TILE, 19.0 * TILE)}
	)
	_add_sign(
		Vector2(76.0 * TILE, 4.5 * TILE),
		"STATION 3 — WALL-KICK CHIMNEY & WALL-KICK CARRY",
		(
			"Climb the chimney, or place a mid-air node near the chasm -> "
			+ "Kick off the wall -> Warp mid-kick!"
		)
	)

	# 4-tile-wide wall-kick chimney
	_add_block_tiles(80, 9, 1, 9)
	_add_block_tiles(85, 8, 1, 12)
	_add_block_tiles(86, 8, 4, 1)
	_add_marker_label(Vector2(80.6 * TILE, 18.8 * TILE), "CHIMNEY")
	_add_marker_label(Vector2(86.2 * TILE, 7.0 * TILE), "TOP")

	# Wall-kick carry gallery: kick off tall wall at x=94, warp into gap to reach x=104 high ledge
	_add_block_tiles(94, 11, 1, 9)
	_add_block_tiles(104, 12, 5, 1)
	_add_marker_label(Vector2(92.0 * TILE, 10.0 * TILE), "KICK WALL")
	_add_marker_label(Vector2(104.2 * TILE, 11.0 * TILE), "CARRY TARGET")

	# Divider between Station 3 & 4
	_add_block_tiles(112, 18, 2, 2)


func _build_station_4_drop_shaft_and_corner_assist() -> void:
	_station_spawns.append(
		{"name": "4: Drop & Corner", "position": Vector2(117.0 * TILE, 19.0 * TILE)}
	)
	_add_sign(
		Vector2(116.0 * TILE, 4.5 * TILE),
		"STATION 4 — DROP SHAFT & CORNER CORRECTION",
		(
			"Test ceiling corner-nudge on the left, or climb the drop shaft and "
			+ "warp mid-fall to verify raw (vx, vy) conservation."
		)
	)

	# Corner correction test ceiling overhang (3.5 tiles above floor)
	_add_block_tiles(120, 16, 4, 1)
	_add_marker_label(Vector2(119.6 * TILE, 15.0 * TILE), "CORNER NUDGE")

	# Tall drop shaft with stair ledges to climb up and drop down
	_add_block_tiles(128, 17, 3, 1)
	_add_block_tiles(132, 14, 3, 1)
	_add_block_tiles(128, 11, 3, 1)
	_add_block_tiles(132, 8, 5, 1)
	# Overhang ledge mid-air for testing downward velocity warp past a ledge
	_add_block_tiles(139, 12, 3, 1)
	_add_marker_label(Vector2(132.2 * TILE, 7.0 * TILE), "DROP DECK (12T HIGH)")
	_add_marker_label(Vector2(138.8 * TILE, 11.0 * TILE), "OVERHANG")

	# Divider between Station 4 & Station 5
	_add_block_tiles(147, 15, 2, 5)


func _build_station_5_combat_arena() -> void:
	_station_spawns.append(
		{"name": "5: Combat Arena", "position": Vector2(153.0 * TILE, 19.0 * TILE)}
	)
	_add_sign(
		Vector2(152.0 * TILE, 4.5 * TILE),
		"STATION 5 — COMBAT SANDBOX (TELEPORT AS PLANNED DODGE)",
		(
			"Plant a safety anchor -> Attack with Melee (F) & Ranged (G) -> "
			+ "Warp out before red telegraphs hit! (Or switch Mouse Mode in top bar)"
		)
	)

	# Arena terrain: two side wall-kick pillars, flanking ledges, and high central perch
	_add_block_tiles(156, 16, 4, 1)
	_add_block_tiles(169, 13, 6, 1)
	_add_block_tiles(184, 16, 4, 1)
	_add_block_tiles(150, 9, 1, 7)
	_add_block_tiles(194, 9, 1, 7)
	_add_marker_label(Vector2(169.4 * TILE, 12.0 * TILE), "HIGH ANCHOR PERCH")
	_add_marker_label(Vector2(163.0 * TILE, 18.8 * TILE), "SLAMMER (AOE TELEGRAPH)")
	_add_marker_label(Vector2(178.0 * TILE, 18.8 * TILE), "CHARGER (LANE RUSH)")

	var slammer: ArenaEnemy = ArenaEnemy.new()
	slammer.name = "ArenaSlammer"
	slammer.enemy_type = ArenaEnemy.EnemyType.SLAMMER
	slammer.spawn_position = Vector2(167.0 * TILE, 18.5 * TILE)
	slammer.global_position = slammer.spawn_position
	slammer.patrol_min_x = 152.0 * TILE
	slammer.patrol_max_x = 178.0 * TILE
	add_child(slammer)
	_enemies.append(slammer)

	var charger: ArenaEnemy = ArenaEnemy.new()
	charger.name = "ArenaCharger"
	charger.enemy_type = ArenaEnemy.EnemyType.CHARGER
	charger.spawn_position = Vector2(182.0 * TILE, 18.5 * TILE)
	charger.global_position = charger.spawn_position
	charger.patrol_min_x = 154.0 * TILE
	charger.patrol_max_x = 192.0 * TILE
	add_child(charger)
	_enemies.append(charger)


func _add_block_tiles(tx: int, ty: int, tw: int, th: int) -> void:
	var rect: Rect2 = Rect2(
		Vector2(float(tx) * TILE, float(ty) * TILE), Vector2(float(tw) * TILE, float(th) * TILE)
	)
	_blocks.append(rect)

	var body: StaticBody2D = StaticBody2D.new()
	body.position = rect.get_center()
	var col: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = rect.size
	col.shape = shape
	body.add_child(col)
	add_child(body)


func _add_sign(pos: Vector2, title_text: String, body_text: String) -> void:
	var box: VBoxContainer = VBoxContainer.new()
	box.position = pos
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var title: Label = Label.new()
	title.text = title_text
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color(0.55, 0.94, 1.0, 0.92))
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(title)

	var desc: Label = Label.new()
	desc.text = body_text
	desc.add_theme_font_size_override("font_size", 13)
	desc.add_theme_color_override("font_color", Color(0.76, 0.84, 0.94, 0.80))
	desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(desc)

	_labels_layer.add_child(box)


func _add_marker_label(pos: Vector2, text: String) -> void:
	var label: Label = Label.new()
	label.position = pos
	label.text = text
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45, 0.85))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_labels_layer.add_child(label)


func _draw() -> void:
	# Subtle alien sky backdrop + tile ruler grid (every 32px, major every 5 tiles)
	var bg_rect: Rect2 = Rect2(
		Vector2(-128.0, -256.0), Vector2(WORLD_WIDTH + 256.0, WORLD_HEIGHT + 384.0)
	)
	draw_rect(bg_rect, Color(0.055, 0.072, 0.122))

	var min_x: int = 0
	var max_x: int = int(WORLD_WIDTH / TILE)
	var min_y: int = -4
	var max_y: int = int(WORLD_HEIGHT / TILE)

	for gx: int in range(min_x, max_x + 1):
		var x: float = float(gx) * TILE
		var is_major: bool = gx % 5 == 0
		var col: Color = Color(0.22, 0.32, 0.46, 0.22 if is_major else 0.09)
		draw_line(Vector2(x, float(min_y) * TILE), Vector2(x, float(max_y) * TILE), col, 1.0)

	for gy: int in range(min_y, max_y + 1):
		var y: float = float(gy) * TILE
		var is_major: bool = gy % 5 == 0
		var col: Color = Color(0.22, 0.32, 0.46, 0.22 if is_major else 0.09)
		draw_line(Vector2(float(min_x) * TILE, y), Vector2(float(max_x) * TILE, y), col, 1.0)

	# Draw solid terrain blocks with crisp top rim & subtle beveled edge
	for rect: Rect2 in _blocks:
		draw_rect(rect, Color(0.14, 0.19, 0.29), true)
		draw_rect(
			Rect2(rect.position, Vector2(rect.size.x, minf(4.0, rect.size.y))),
			Color(0.32, 0.72, 0.82, 0.85),
			true
		)
		draw_rect(rect, Color(0.26, 0.38, 0.54, 0.85), false, 1.5)
