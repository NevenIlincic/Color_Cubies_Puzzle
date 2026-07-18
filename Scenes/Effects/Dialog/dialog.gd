extends Node2D


var text_1: String = "Welcome to Color Cubies. Move your cubies by using [wave amp=30.0 freq=5.0]WASD[/wave]. When cubie stops, you can move it again. (press SPACE)"
var text_2: String = "[wave]TAB[/wave] will show you how map should be painted in order to complete the level. Also it will show you which cubies can mix. \
If you make wrong move, you can restart the level by pressing [wave]R[/wave].

Have fun! (press SPACE)"
@onready var dialog_text_change_sound: AudioStreamPlayer2D = $Dialog_Text_Change_Sound

@onready var rich_text_label: RichTextLabel = $RichTextLabel

var texts: Array[String]
var text_index: int = 0
func _ready() -> void:
	texts = [text_1, text_2]

func show_text():
	if text_index < len(texts):
		dialog_text_change_sound.play()
		rich_text_label.text = texts[text_index]
		text_index += 1
	else:
		hide_text()

func hide_text():
	visible = false
