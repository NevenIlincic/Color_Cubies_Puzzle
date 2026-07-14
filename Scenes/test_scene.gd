extends Node2D

var players: Array[Node]
@onready var map: TileMapLayer = $Map
var last_colored_cell: Vector2i = Vector2i(-999, -999)
@onready var camera: Camera2D = $Camera

#SPLASH EFFECT
const SPLASH_SCENE = preload("uid://bcgjarvo8plw2")
var particle_pool: Array[SplashEffect] = []

func _ready() -> void:
	players = get_tree().get_nodes_in_group("player")
	Signals.spawn_new_player.connect(spawn_new_player)

func _process(delta: float) -> void:
	for player in players:
		if player:
			var tile_map_pos = map.local_to_map(map.to_local(player.global_position))
			var cell_center = map.to_global(map.map_to_local(tile_map_pos))
			
			var distance_to_center = player.global_position.distance_to(cell_center)
			
			if player.global_position.distance_to(cell_center) < 20.0:
				if tile_map_pos != last_colored_cell:
					map.set_cell(tile_map_pos, 0, Vector2i(0, 0), player.player_tile_id)
					last_colored_cell = tile_map_pos

func spawn_new_player(tile_id_1: int, tile_id_2: int, spawn_position: Vector2):
	call_deferred("_spawn_new_player", tile_id_1, tile_id_2, spawn_position)

func _spawn_new_player(tile_id_1: int, tile_id_2: int, spawn_position: Vector2):
	var tile_id_sum: int = tile_id_1 + tile_id_2
	var has_item: bool = false
	var splash_color = Color.WHITE
	if PlayerManager.colors_info.has(tile_id_sum):
		has_item = true
		var new_player: Player = PlayerManager.colors_info[tile_id_sum].instantiate()
		add_child(new_player)
		new_player.global_position = spawn_position
		players.append(new_player)
		snap_to_grid(new_player)
		
		#Set splash color
		splash_color = new_player.splash_color
		
		var start_tile = map.local_to_map(map.to_local(spawn_position))
		map.set_cell(start_tile, 0, Vector2i(0, 0), new_player.player_tile_id)
		last_colored_cell = start_tile
		
	shake_camera()
	spawn_paint_particles(spawn_position, splash_color)

func snap_to_grid(player: Player):
	var tile_pos = map.local_to_map(map.to_local(player.global_position))
	var cell_center = map.to_global(map.map_to_local(tile_pos))
	player.global_position = cell_center

func shake_camera():
	camera.offset = Vector2(randf_range(-5, 5), randf_range(-5, 5))
	create_tween().tween_property(camera, "offset", Vector2.ZERO, 0.2)
	
func get_particle_from_pool() -> SplashEffect:
	for p in particle_pool:
		if not p.emitting:
			return p
			
	var new_p = SPLASH_SCENE.instantiate()
	add_child(new_p)
	particle_pool.append(new_p)
	return new_p

func spawn_paint_particles(pos: Vector2, color: Color):
	var p: SplashEffect = get_particle_from_pool()
	p.global_position = pos
	p.process_material.set("color", color)
	p.play_effect()
