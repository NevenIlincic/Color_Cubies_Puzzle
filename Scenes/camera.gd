extends Camera2D

func shake_camera():
	offset = Vector2(randf_range(-5, 5), randf_range(-5, 5))
	create_tween().tween_property(self, "offset", Vector2.ZERO, 0.2)
	
func punch_zoom():
	var tween = create_tween()
	# Zumira na 1.2x (približava)
	tween.tween_property(self, "zoom", Vector2(1.01, 1.01), 0.1)
	# Vraća nazad na normalu (1.0)
	tween.tween_property(self, "zoom", Vector2(1.0, 1.0), 0.1)
