extends TextureButton

@export var level_number: int

@onready var color_rect: ColorRect = $ColorRect
@onready var level_number_label: Label = $Level_Number_Label

func _ready() -> void:
	level_number_label.text = str(level_number)

func _on_color_rect_mouse_entered() -> void:
	color_rect.color = Color.WHITE


func _on_color_rect_mouse_exited() -> void:
	color_rect.color = Color.DIM_GRAY
