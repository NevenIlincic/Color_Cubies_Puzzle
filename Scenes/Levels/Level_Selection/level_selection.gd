extends TextureButton

@export var level_number: int
@onready var level_selection: TextureButton = $"."

@onready var color_rect: ColorRect = $ColorRect
@onready var level_number_label: Label = $Level_Number_Label
@onready var gray_rect: ColorRect = $Gray_Rect

#SPRITES
@onready var locked: Sprite2D = $Locked
@onready var completed: Sprite2D = $Completed

@export var level_sprite: CompressedTexture2D

func _ready() -> void:
	level_number_label.text = str(level_number)
	level_selection.texture_normal = level_sprite
	check_is_level_playable()
	Signals.change_level_display.connect(_on_data_load)

func _on_data_load():
	check_is_level_playable()

func check_is_level_playable():
	if level_number == 10:
		if not LevelManager.check_is_last_level_unlocked():
			gray_rect.visible = true
			locked.visible = true
		else:
			gray_rect.visible = false
			locked.visible = false
	
	if LevelManager.check_is_level_completed(level_number):
		completed.visible = true
	else:
		completed.visible = false

func _on_color_rect_mouse_entered() -> void:
	color_rect.color = Color.WHITE


func _on_color_rect_mouse_exited() -> void:
	color_rect.color = Color.DIM_GRAY


func _on_pressed() -> void:
	TileGlowManager.clear_pool()
	var level_path: String = str("res://Scenes/Levels/Playable_Levels/Level_", level_number, ".tscn")
	get_tree().change_scene_to_file(level_path)
