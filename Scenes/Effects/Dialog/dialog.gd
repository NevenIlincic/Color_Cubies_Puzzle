extends Node2D

var last_tap_time: int = 0
const DOUBLE_TAP_MAX_DELAY: int = 300

var text_1: String = "Welcome to Color Cubies. Move your cubies by using [wave amp=30.0 freq=5.0]WASD[/wave]. When cubie stops, you can move it again. (press SPACE)"
var text_2: String = "[wave]TAB[/wave] will show you how map should be painted in order to complete the level. Also it will show you which cubies can mix. \
If you make wrong move, you can restart the level by pressing [wave amp=30.0 freq=5.0]R[/wave].

Have fun! (press SPACE)"

var text_1_mobile: String = "Welcome to Color Cubies. Move your cubies by [wave amp=30.0 freq=5.0]DRAGGING ON SCREEN[/wave] in the direction you want. (double TAP anywhere on screen)"
var text_2_mobile: String ="[wave amp=30.0 freq=5.0] MAP [/wave] icon will show you how map should be painted in order to complete the level. Also it will show you which cubies can mix. \
If you make wrong move, you can restart the level by pressing [wave amp=30.0 freq=5.0]RESTART[/wave] icon.

Have fun! (double TAP anywhere on screen)"
@onready var dialog_text_change_sound: AudioStreamPlayer2D = $Dialog_Text_Change_Sound

@onready var rich_text_label: RichTextLabel = $RichTextLabel

var texts: Array[String]
var text_index: int = 0
func _ready() -> void:
	if Options.is_mobile:
		texts = [text_1_mobile, text_2_mobile]
	else:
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

func _unhandled_input(event: InputEvent) -> void:
	var is_pressed = false
	
	if Options.is_mobile:
		if event is InputEventScreenTouch and event.pressed:
			is_pressed = true

	if is_pressed:
		var current_time = Time.get_ticks_msec()
		var time_diff = current_time - last_tap_time
		
		if time_diff > 0 and time_diff <= DOUBLE_TAP_MAX_DELAY:
			var tap_position = event.position
			show_text()

			last_tap_time = 0
		else:
			last_tap_time = current_time
