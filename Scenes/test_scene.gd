extends Node2D
class_name Level

var players: Array[Node]
#TILEMAPS
@onready var map: TileMapLayer = $Map
@onready var wall_tile_map: TileMapLayer = $Wall_TileMap
@onready var required_tile_map: TileMapLayer = $Required_TileMap


var last_colored_cell: Vector2i = Vector2i(-999, -999)
@onready var camera: Camera2D = $Camera

#SPLASH EFFECT
const SPLASH_SCENE = preload("uid://bcgjarvo8plw2")
var particle_pool: Array[SplashEffect] = []

var is_level_completed: bool = false

#SOUND
@onready var tile_coloring_sound: AudioStreamPlayer2D = $Tile_Coloring_Sound
@onready var player_colliding_sound: AudioStreamPlayer2D = $Player_Colliding_Sound
@onready var player_moving_sound: AudioStreamPlayer2D = $Player_Moving_Sound
@onready var level_completed_sound: AudioStreamPlayer2D = $Level_Completed_Sound
@onready var thank_you_label: Label = $Thank_You_Label

var required_painted_cells: Dictionary = {}
var checked_cells: Dictionary = {}
var painted_cells_total: int = 0
var wrong_painted_cells_total: int = 0

@onready var pause_menu: Node2D = $Pause_Menu
#LABELS
@onready var letter_label: Label = $Letter_Label
@onready var next_level_label: Label = $Next_Level_Label
@onready var main_menu_label: Label = $Main_Menu_Label

@onready var dialog: Node2D = $Dialog

@export var current_level: int = 1

@onready var mobile_only: Node2D = $Mobile_Only

func _ready() -> void:
	players = get_tree().get_nodes_in_group("player")
	connect_to_signals()
	if not BackgroundAudioManager.playing:
		BackgroundAudioManager.play_background_sound()
	fill_required_painted_cells_dict()
	pause_menu.visible = false
	if current_level == 1:
		dialog.visible = true
		dialog.show_text()
	if Options.is_mobile:
		mobile_only.visible = true
	else:
		mobile_only.visible = false
	
	#PlayGamaSDK
	Bridge.platform.send_message(Bridge.PlatformMessage.LEVEL_STARTED)
	
	#if Options.is_crazy_sdk_already_initialized:
		#CrazyGames.Game.gameplay_start()
func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_pressed("map"):
		pause_menu.visible = true
	if Input.is_action_just_released("map"):
		pause_menu.visible = false
	if Input.is_action_just_pressed("level_restart"):
		if not is_level_completed:
			LevelManager.check_for_interstitial_ad_on_reset()
			TileGlowManager.clear_pool()
			get_tree().reload_current_scene()
	if Input.is_action_just_pressed("next_dialog"):
		dialog.show_text()
func connect_to_signals():
	Signals.spawn_new_player.connect(spawn_new_player)
	Signals.spawn_circle_glow.connect(spawn_wall_glow)
	
	#PlayGamaSDK
	Bridge.platform.connect("audio_state_changed", Callable(self, "_on_audio_state_changed"))
	Bridge.platform.connect("pause_state_changed", Callable(self, "_on_pause_state_changed"))
	Bridge.advertisement.connect("interstitial_state_changed", Callable(self, "_on_interstitial_state_changed"))

func pause_game():
	get_tree().paused = true
	Options.mute_unmute_audio(true, true)
func unpause_game():
	get_tree().paused = false
	Options.mute_unmute_audio(not Bridge.platform.is_audio_enabled, true)
	
func _on_interstitial_state_changed(state):
	match state:
		"opened":
			pause_game()
		"closed":
			LevelManager.num_level_resets = 0
			unpause_game()
		"failed":
			unpause_game()
func _on_pause_state_changed(is_paused):
	if is_paused:
		pause_game()
	else:
		unpause_game()
	##CrazyGamesSDK
	#CrazyGamesBridge.callbacks.ad_started.connect(_on_ad_started)
	#CrazyGamesBridge.callbacks.ad_finished.connect(_on_ad_finished)
	#CrazyGamesBridge.callbacks.ad_error.connect(_on_ad_error)


func _on_audio_state_changed(is_enabled_sound: bool):
	Options.mute_unmute_audio(!is_enabled_sound, true)
#func _on_ad_started():
	#do_when_ad(true, true)
#func _on_ad_finished():
	#do_when_ad(false, false)
#
#func _on_ad_error(_error = ""):
	#do_when_ad(false, true)

func do_when_ad(is_paused: bool, is_muted: bool):
	get_tree().paused = is_paused
	var master_bus = AudioServer.get_bus_index("Master")
	var background_bus = AudioServer.get_bus_index("Background")
	
	AudioServer.set_bus_mute(master_bus, is_muted)
	AudioServer.set_bus_mute(background_bus, is_muted)

func fill_required_painted_cells_dict():
	var total_required: int = 0
	var used_cells = required_tile_map.get_used_cells()
	
	for cell in used_cells:
		var source_id = required_tile_map.get_cell_source_id(cell)
		
		if source_id == 0:
			var atlas_coords = required_tile_map.get_cell_atlas_coords(cell)
			var alt_id = required_tile_map.get_cell_alternative_tile(cell)
			
			if alt_id != 0:
				required_painted_cells[cell] = alt_id
			
			# Ako je ćelija već u "pobedničkoj" boji (npr. alt_id == 2)
			# povećaj brojač odmah na početku
			#if alt_id == 2:
				#correct_painted_count += 1
				
			# Brojimo koliko ukupno ćelija za bojenje imamo
				total_required += 1

func spawn_wall_glow():
	camera.punch_zoom()
	if Options.is_tile_glow_on:
		var used_cells = wall_tile_map.get_used_cells()
		var tween = create_tween()
		
		tween.tween_property(wall_tile_map, "modulate", Color(2.5, 2.5, 2.5, 1.0), 0.01) # Svetli
		tween.tween_property(wall_tile_map, "modulate", Color(1, 1, 1, 1), 0.3) # Vraća se

			
func _process(delta: float) -> void:
	pass
	#for player in players:
		#if not player: continue
		#
		#var local_pos = map.to_local(player.global_position)
		#var tile_map_pos = map.local_to_map(local_pos)
		##var tile_map_pos = map.local_to_map(map.to_local(player.global_position))
		#
		#if tile_map_pos != player.current_tile_position:
			#handle_tile_change(player, tile_map_pos)
			#player.current_tile_position = tile_map_pos

func handle_tile_change(player, tile_map_pos):
	var cell_center = map.to_global(map.map_to_local(tile_map_pos))
	var current_alt_id = map.get_cell_alternative_tile(tile_map_pos)
	
	if current_alt_id != player.player_tile_id:
		var tile_index = player.player_tile_id
		if current_alt_id in player.available_tile_id_for_mix:
			tile_index = current_alt_id + player.player_tile_id
			
		map.set_cell(tile_map_pos, 0, Vector2i(0, 0), tile_index)
		TileGlowManager.spawn_paint_particles(cell_center, tile_map_pos, tile_index, self, false)
		if Options.is_effect_sound_on:
			tile_coloring_sound.play()
		change_painted_cells_counters(tile_map_pos, current_alt_id, tile_index)
	else:
		if Options.is_effect_sound_on:
			player_moving_sound.play()

func change_painted_cells_counters(tile_map_pos: Vector2i, current_alt_id: int, new_alt_id: int):
	if required_painted_cells.has(tile_map_pos):
		if required_painted_cells[tile_map_pos] == new_alt_id: #AKO JE ISPRAVNO OBOJEN IGRAC PRESAO PREKO POTREBNE CELIJE
			painted_cells_total += 1
			check_is_level_completed()
		else:
			if required_painted_cells[tile_map_pos] == current_alt_id: #AKO JE POGRESNO OBOJEN IGRAC PRESAO PREKO ISPRAVNO OBOJENE CELIJE
				painted_cells_total -= 1
	else:
		wrong_painted_cells_total += 1

func check_is_level_completed():
	if (painted_cells_total == len(required_painted_cells) && wrong_painted_cells_total == 0):
		on_level_is_completed()

func on_level_is_completed():
	#PlayGamaSDK
	Bridge.platform.send_message(Bridge.PlatformMessage.LEVEL_COMPLETED)
	LevelManager.add_to_completed_levels(current_level)
	
	Options.last_unlocked_level += 1
	if current_level == 10:
		thank_you_label.visible = true
	else:
		letter_label.play_animation()
		next_level_label.visible = true

	main_menu_label.visible = true
	is_level_completed = true
	level_completed_sound.play()
	
	for player in players:
		if player:
			spawn_paint_particles(player.global_position, Color.WHITE)
			player_colliding_sound.play()
			player.stop_player()
			player.is_level_completed = true
			player.queue_free()
	
	if current_level != 1 and current_level != 3:
		if Bridge.advertisement.is_interstitial_supported:
			call_deferred("_show_interstitial_deferred")
	#var result = await CrazyGames.Ad.request_ad_async("midgame")
func spawn_new_player(player_1: Player, player_2: Player, spawn_position: Vector2):
	call_deferred("_spawn_new_player", player_1, player_2, spawn_position)

func _spawn_new_player(player_1: Player, player_2: Player, spawn_position: Vector2):
	var has_item: bool = false
	var splash_color = Color.WHITE
	if player_2.player_tile_id in player_1.available_tile_id_for_mix:
		var start_tile = map.local_to_map(map.to_local(spawn_position))
		var cell_center = map.to_global(map.map_to_local(start_tile))
		
		var tile_id_sum: int = player_1.player_tile_id + player_2.player_tile_id
		has_item = true
		var new_player: Player = PlayerManager.colors_info[tile_id_sum].instantiate()
		add_child(new_player)
		new_player.global_position = spawn_position
		new_player.current_tile_position = start_tile
		handle_tile_change(new_player, start_tile)
		players.append(new_player)
		snap_to_grid(new_player)
		
		#Set splash color
		splash_color = new_player.splash_color
		map.set_cell(start_tile, 0, Vector2i(0, 0), new_player.player_tile_id)
		TileGlowManager.spawn_paint_particles(cell_center, start_tile, new_player.player_tile_id, self, false)

	camera.shake_camera()
	spawn_paint_particles(spawn_position, splash_color)
	player_colliding_sound.play()

func snap_to_grid(player: Player):
	var tile_pos = map.local_to_map(map.to_local(player.global_position))
	var cell_center = map.to_global(map.map_to_local(tile_pos))
	player.global_position = cell_center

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

func _on_main_menu_label_gui_input(event: InputEvent) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		#if Options.is_crazy_sdk_already_initialized:
			#CrazyGames.Game.gameplay_stop()
		TileGlowManager.clear_particle_pool()
		TileGlowManager.clear_circle_glow_particle_pool()
		get_tree().change_scene_to_file("res://Scenes/Menus/Main_Menu.tscn")


func _on_next_level_label_gui_input(event: InputEvent) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		TileGlowManager.clear_pool()
		var level_path: String = str("res://Scenes/Levels/Playable_Levels/Level_",current_level + 1, ".tscn")
		get_tree().change_scene_to_file(level_path)


func _on_map_color_rect_gui_input(event: InputEvent) -> void:
	if Options.is_mobile:
		if event is InputEventScreenTouch:
			if event.pressed:
				pause_menu.visible = true
			else:
				pause_menu.visible = false


func _on_restart_color_rect_gui_input(event: InputEvent) -> void:
	if Options.is_mobile:
		if event is InputEventScreenTouch and event.pressed:
			if not is_level_completed:
				TileGlowManager.clear_pool()
				get_tree().reload_current_scene()

func _show_interstitial_deferred():
	Bridge.advertisement.show_interstitial()
