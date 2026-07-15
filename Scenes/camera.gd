extends Camera2D

func shake_camera():
	offset = Vector2(randf_range(-5, 5), randf_range(-5, 5))
	create_tween().tween_property(self, "offset", Vector2.ZERO, 0.2)
	
