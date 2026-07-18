extends Node2D

@onready var button_click_sound: AudioStreamPlayer2D = $Button_Click_Sound


func _on_back_label_gui_input(event: InputEvent) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		button_click_sound.play()
		Signals.show_main_menu.emit()
