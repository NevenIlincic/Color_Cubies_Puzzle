extends Node2D

@onready var camera: Camera2D = $Camera
@onready var map: TileMapLayer = $Map
@onready var wall_tile_map: TileMapLayer = $Wall_TileMap

#LABELS
@onready var start_label: Label = $Main_Menu_Labels/Start_Label
@onready var options_label: Label = $Main_Menu_Labels/Options_Label
@onready var quit_label: Label = $Main_Menu_Labels/Quit_Label
@onready var levels_label: Label = $Main_Menu_Labels/Levels_Label
@onready var clear_save_label: Label = $Main_Menu_Labels/Clear_Save_Label

var random_generator: RandomNumberGenerator;
var random_positions: Array[Vector2i] = []

#MENU NODES
@onready var main_menu_labels: Node2D = $Main_Menu_Labels
@onready var level_node: Node2D = $Level_Node
@onready var options_node: Node2D = $Options_Node

#SOUNDS
@onready var tile_coloring_sound: AudioStreamPlayer2D = $Tile_Coloring_Sound
@onready var player_colliding_sound: AudioStreamPlayer2D = $Player_Colliding_Sound
@onready var player_moving_sound: AudioStreamPlayer2D = $Player_Moving_Sound
@onready var label_hover_sound: AudioStreamPlayer2D = $Label_Hover_Sound
@onready var button_click_sound: AudioStreamPlayer2D = $Button_Click_Sound

var players: Array[Node]

const SPLASH_SCENE = preload("uid://bcgjarvo8plw2")
var particle_pool: Array[SplashEffect] = []
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	players = get_tree().get_nodes_in_group("player")
	if not BackgroundAudioManager.playing:
		BackgroundAudioManager.play_background_sound()
		
	Signals.spawn_circle_glow.connect(on_beat_punch)
	Signals.spawn_new_player.connect(spawn_new_player)
	Signals.show_main_menu.connect(_show_main_menu)
	
	#PlayGamaSDK
	if not Options.is_playgama_sdk_already_initialized:
		Bridge.storage.get(["completed_levels", "is_camera_shake_beat", "is_camera_shake_collision", "is_effect_sound_on", "is_tile_glow"], Callable(self, "_on_storage_get_completed"))
		Bridge.advertisement.set_minimum_delay_between_interstitial(30)
		Bridge.platform.language
		Bridge.platform.send_message(Bridge.PlatformMessage.GAME_READY)
		Options.initialize_playgama_sdk()
	Bridge.platform.connect("audio_state_changed", Callable(self, "_on_audio_state_changed"))
	Bridge.platform.connect("pause_state_changed", Callable(self, "_on_pause_state_changed"))
	
	if not Bridge.platform.is_audio_enabled:
		Options.mute_unmute_audio(true, true)
		quit_label.text = "PLATFORM AUDIO DISABLED"
	else:
		if Options.is_audio_muted:
			Options.mute_unmute_audio(true, false)
			quit_label.text = "UNMUTE AUDIO"
		else:
			Options.mute_unmute_audio(false, false)
			quit_label.text = "MUTE AUDIO"

func pause_game():
	get_tree().paused = true
	Options.mute_unmute_audio(true, true)
func unpause_game():
	get_tree().paused = false
	if Bridge.platform.is_audio_enabled and not Options.is_audio_muted:
		Options.mute_unmute_audio(false, true)
	else:
		Options.mute_unmute_audio(true, true)
	

func _on_pause_state_changed(is_paused):
	if is_paused:
		pause_game()
	else:
		unpause_game()
	
func _on_storage_get_completed(success, data):
	if success:
		if data[0] != null:
			LevelManager.load_completed_levels(data[0])
		else:
			LevelManager.completed_levels = {}
		if data[1] != null:
			Options.turn_on_off_camera_shake_beat("true" == data[1])
		else:
			Options.turn_on_off_camera_shake_beat(true)
		if data[2] != null:
			Options.turn_on_off_camera_shake_collision("true" == data[2])
		else:
			Options.turn_on_off_camera_shake_collision(true)
		if data[3] != null:
			Options.turn_on_off_effect_sounds("true" == data[3])
		else:
			Options.turn_on_off_effect_sounds(true)
		if data[4] != null:
			Options.turn_on_off_tile_glow("true" == data[4])
		else:
			Options.turn_on_off_tile_glow(true)
		
		Signals.change_options_display.emit()
		
func _on_audio_state_changed(is_enabled_sound: bool):
	Options.mute_unmute_audio(!is_enabled_sound, true)
	if is_enabled_sound:
		if Options.is_audio_muted:
			quit_label.text = "UNMUTE AUDIO"
		else:
			quit_label.text = "MUTE AUDIO"
	else:
		quit_label.text = "PLATFORM AUDIO DISABLED"

func _show_main_menu():
	main_menu_labels.visible = true
	level_node.visible = false
	options_node.visible = false


func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		get_tree().quit() # default behavior

func _process(delta: float) -> void:
	pass
	#for player in players:
		#if not player: continue
		#
		#var tile_map_pos = map.local_to_map(map.to_local(player.global_position))
		#
		#if tile_map_pos != player.current_tile_position:
			#handle_tile_change(player, tile_map_pos)
			#player.current_tile_position = tile_map_pos
		#change_tile_map_cell_color(player)
			
func spawn_new_player(player_1: Player, player_2: Player, spawn_position: Vector2):
	call_deferred("_spawn_new_player", player_1, player_2, spawn_position)

func on_beat_punch():
	camera.punch_zoom()
	
	if Options.is_tile_glow_on:
		var tween = create_tween()
		
		tween.tween_property(wall_tile_map, "modulate", Color(2.5, 2.5, 2.5, 1.0), 0.01) # Svetli
		tween.tween_property(wall_tile_map, "modulate", Color(1, 1, 1, 1), 0.3) # Vraća se
	
func return_random_tile_pos() -> Vector2i:
	var x = random_generator.randi_range(0, 18)
	var y = random_generator.randi_range(0,9)
	return Vector2i(x, y)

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
	else:
		if Options.is_effect_sound_on:
			player_moving_sound.play()
#func change_tile_map_cell_color(player):
	#var tile_map_pos = map.local_to_map(map.to_local(player.global_position))
	#var cell_center = map.to_global(map.map_to_local(tile_map_pos))
	#var distance_to_center = player.global_position.distance_to(cell_center)
	#var current_alt_id = map.get_cell_alternative_tile(tile_map_pos)
	#
	#if player.global_position.distance_to(cell_center) < 10.0:
		#if player.current_tile_position == tile_map_pos:
			#return
		#if current_alt_id != player.player_tile_id:
			#var tile_index = player.player_tile_id
			#if current_alt_id in player.available_tile_id_for_mix:
				#tile_index = current_alt_id + player.player_tile_id
				#
			#map.set_cell(tile_map_pos, 0, Vector2i(0, 0), tile_index)
			#TileGlowManager.spawn_paint_particles(cell_center, tile_index, self, false)
#
			#player.current_tile_position = tile_map_pos
			#tile_coloring_sound.play()
		#else:
			#if player.current_tile_position != tile_map_pos:
				#player.current_tile_position = tile_map_pos
				#player_moving_sound.play()


func _spawn_new_player(player_1: Player, player_2: Player, spawn_position: Vector2):
	var has_item: bool = false
	var splash_color = Color.WHITE
	if player_2.player_tile_id in player_1.available_tile_id_for_mix:
		var tile_id_sum: int = player_1.player_tile_id + player_2.player_tile_id
		has_item = true
		var new_player: Player = PlayerManager.colors_info[tile_id_sum].instantiate()
		add_child(new_player)
		new_player.global_position = spawn_position
		players.append(new_player)
		snap_to_grid(new_player)
		
		#Set splash color
		splash_color = new_player.splash_color
		var start_tile = map.local_to_map(map.to_local(spawn_position))
		var cell_center = map.to_global(map.map_to_local(start_tile))
		map.set_cell(start_tile, 0, Vector2i(0, 0), new_player.player_tile_id)
		TileGlowManager.spawn_paint_particles(cell_center, start_tile, new_player.player_tile_id, self, false)

	camera.shake_camera()
	spawn_paint_particles(spawn_position, splash_color)
	if Options.is_effect_sound_on:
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



func _on_start_label_mouse_entered() -> void:
	label_hover_sound.play()
	var tween = create_tween()
	tween.tween_property(start_label, "scale", Vector2(1.2, 1.2), 0.2).set_trans(Tween.TRANS_BACK)

func _on_start_label_mouse_exited() -> void:
	var tween = create_tween()
	tween.tween_property(start_label, "scale", Vector2(1.0, 1.0), 0.2)


func _on_options_label_mouse_entered() -> void:
	label_hover_sound.play()
	var tween = create_tween()
	tween.tween_property(options_label, "scale", Vector2(1.2, 1.2), 0.2).set_trans(Tween.TRANS_BACK)
func _on_options_label_mouse_exited() -> void:
	var tween = create_tween()
	tween.tween_property(options_label, "scale", Vector2(1.0, 1.0), 0.2)


func _on_quit_label_mouse_entered() -> void:
	label_hover_sound.play()
	var tween = create_tween()
	tween.tween_property(quit_label, "scale", Vector2(1.2, 1.2), 0.2).set_trans(Tween.TRANS_BACK)


func _on_quit_label_mouse_exited() -> void:
	var tween = create_tween()
	tween.tween_property(quit_label, "scale", Vector2(1.0, 1.0), 0.2)


func _on_start_label_gui_input(event: InputEvent) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		TileGlowManager.clear_pool()
		var level_path: String = str("res://Scenes/Levels/Playable_Levels/Level_",	Options.last_unlocked_level, ".tscn")
		get_tree().change_scene_to_file(level_path)


func _on_quit_label_gui_input(event: InputEvent) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if Bridge.platform.is_audio_enabled:
			button_click_sound.play()
			Options.mute_unmute_audio(!Options.is_audio_muted, false)
			if Options.is_audio_muted:
				quit_label.text = "UNMUTE AUDIO"
			else:
				quit_label.text = "MUTE AUDIO"
		#get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)


func _on_levels_label_mouse_entered() -> void:
	label_hover_sound.play()
	var tween = create_tween()
	tween.tween_property(levels_label, "scale", Vector2(1.2, 1.2), 0.2).set_trans(Tween.TRANS_BACK)


func _on_levels_label_mouse_exited() -> void:
	var tween = create_tween()
	tween.tween_property(levels_label, "scale", Vector2(1.0, 1.0), 0.2)


func _on_levels_label_gui_input(event: InputEvent) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		button_click_sound.play()
		main_menu_labels.visible = false
		level_node.visible = true
		options_node.visible = false

func _on_options_label_gui_input(event: InputEvent) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		button_click_sound.play()
		options_node.visible = true
		main_menu_labels.visible = false
		level_node.visible = false
		


func _on_clear_save_label_gui_input(event: InputEvent) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if Options.is_crazy_sdk_already_initialized:
			LevelManager.completed_levels = {}
			#CrazyGames.Data.data_remove_item("completed_levels")
			Signals.change_level_display.emit()


func _on_clear_save_label_mouse_entered() -> void:
	label_hover_sound.play()
	var tween = create_tween()
	tween.tween_property(clear_save_label, "scale", Vector2(1.2, 1.2), 0.2).set_trans(Tween.TRANS_BACK)


func _on_clear_save_label_mouse_exited() -> void:
	var tween = create_tween()
	tween.tween_property(clear_save_label, "scale", Vector2(1.0, 1.0), 0.2)
