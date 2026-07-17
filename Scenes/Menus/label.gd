extends Label

@onready var label_hover_sound: AudioStreamPlayer2D = $"../Label_Hover_Sound"

func _on_mouse_entered() -> void:
	label_hover_sound.play()
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.2).set_trans(Tween.TRANS_BACK)

func _on_mouse_exited() -> void:
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.2)
