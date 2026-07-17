extends Node2D


func _on_back_label_gui_input(event: InputEvent) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		Signals.show_main_menu.emit()
