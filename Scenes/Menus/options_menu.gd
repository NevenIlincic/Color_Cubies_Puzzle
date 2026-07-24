extends Node2D

@onready var button_click_sound: AudioStreamPlayer2D = $Button_Click_Sound

#SPRITES
@onready var checked_out_collision: Sprite2D = $Options/Camera_Options/Shake_On_Collision_Color_Rect/Checked_Out_Collision
@onready var checked_out_effects: Sprite2D = $Options/Sound_Options/Effects_Sound_Color_Rect/Checked_Out_Effects
@onready var checked_out_beat: Sprite2D = $Options/Camera_Options/Shake_On_Beat_Color_Rect/Checked_Out_Beat
@onready var checked_out_tile_glow: Sprite2D = $Options/Effects_Options/Tile_Glow_On_Beat_Color_Rect/Checked_Out_Tile_Glow

func _ready() -> void:
	set_checked_out_sprites()
	Signals.change_options_display.connect(set_checked_out_sprites)


func set_checked_out_sprites():
	checked_out_collision.visible = Options.is_camera_shake_collision
	checked_out_effects.visible = Options.is_effect_sound_on
	checked_out_beat.visible = Options.is_camera_shake_beat
	checked_out_tile_glow.visible = Options.is_tile_glow_on
	
func _on_back_label_gui_input(event: InputEvent) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		button_click_sound.play()
		Signals.show_main_menu.emit()

var last_click_time: int = 0
const CLICK_COOLDOWN: int = 250 # Vreme u milisekundama (0.25 sekundi)

func _on_shake_on_beat_color_rect_gui_input(event: InputEvent) -> void:
	var current_time = Time.get_ticks_msec()
	if current_time - last_click_time < CLICK_COOLDOWN:
		return

	if Options.is_mobile:
		if event is InputEventScreenTouch and event.pressed:
			last_click_time = current_time
			execute_shake_on_beat_action()

	else:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			last_click_time = current_time
			execute_shake_on_beat_action()
func execute_shake_on_beat_action():
	button_click_sound.play()
	Options.turn_on_off_camera_shake_beat(!Options.is_camera_shake_beat)
	checked_out_beat.visible = Options.is_camera_shake_beat
	Bridge.storage.set("is_camera_shake_beat", Options.is_camera_shake_beat, Callable(self, "_on_storage_set_completed"))

func _on_shake_on_collision_color_rect_gui_input(event: InputEvent) -> void:
	var current_time = Time.get_ticks_msec()
	if current_time - last_click_time < CLICK_COOLDOWN:
		return
		
	if Options.is_mobile:
		if event is InputEventScreenTouch and event.pressed:
			last_click_time = current_time
			execute_shake_on_collision_action()

	else:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			last_click_time = current_time
			execute_shake_on_collision_action()
func execute_shake_on_collision_action():
	button_click_sound.play()
	Options.turn_on_off_camera_shake_collision(!Options.is_camera_shake_collision)
	checked_out_collision.visible = Options.is_camera_shake_collision
	Bridge.storage.set("is_camera_shake_collision", Options.is_camera_shake_collision, Callable(self, "_on_storage_set_completed"))

func _on_effects_sound_color_rect_gui_input(event: InputEvent) -> void:
	var current_time = Time.get_ticks_msec()
	if current_time - last_click_time < CLICK_COOLDOWN:
		return
		
	if Options.is_mobile:
		if event is InputEventScreenTouch and event.pressed:
			last_click_time = current_time
			execute_effects_sound_action()

	else:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			last_click_time = current_time
			execute_effects_sound_action()
func execute_effects_sound_action():
	button_click_sound.play()
	Options.turn_on_off_effect_sounds(!Options.is_effect_sound_on)
	checked_out_effects.visible = Options.is_effect_sound_on
	Bridge.storage.set("is_effect_sound_on", Options.is_effect_sound_on, Callable(self, "_on_storage_set_completed"))

func _on_tile_glow_on_beat_color_rect_gui_input(event: InputEvent) -> void:
	var current_time = Time.get_ticks_msec()
	if current_time - last_click_time < CLICK_COOLDOWN:
		return
		
	if Options.is_mobile:
		if event is InputEventScreenTouch and event.pressed:
			last_click_time = current_time
			execute_tile_glow_on_beat_action()

	else:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			last_click_time = current_time
			execute_tile_glow_on_beat_action()
func execute_tile_glow_on_beat_action():
	button_click_sound.play()
	Options.turn_on_off_tile_glow(!Options.is_tile_glow_on)
	checked_out_tile_glow.visible = Options.is_tile_glow_on		
	Bridge.storage.set("is_tile_glow", Options.is_tile_glow_on, Callable(self, "_on_storage_set_completed"))

func _on_storage_set_completed(success):
	pass
