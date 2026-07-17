extends Camera2D

func shake_camera():
	if Options.is_camera_shake_collision:
		offset = Vector2(randf_range(-5, 5), randf_range(-5, 5))
		create_tween().tween_property(self, "offset", Vector2.ZERO, 0.2)
	
func punch_zoom():
	if Options.is_camera_shake_beat:
		var tween = create_tween()
		tween.tween_property(self, "zoom", Vector2(1.01, 1.01), 0.1)
		tween.tween_property(self, "zoom", Vector2(1.0, 1.0), 0.1)
