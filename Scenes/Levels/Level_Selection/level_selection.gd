extends TextureButton

@export var level_number: int

@onready var color_rect: ColorRect = $ColorRect

func _on_color_rect_mouse_entered() -> void:
	color_rect.color = Color.DIM_GRAY


func _on_color_rect_mouse_exited() -> void:
	color_rect.color = Color.WHITE
