extends Marker2D
class_name RedirectArea
@export var redirect_rotation: String #BOTTOM_LEFT, BOTTOM_RIGHT, TOP_LEFT, TOP_RIGHT

func redirect_player(player: Player):
	player.global_position = global_position
	
	match redirect_rotation:
		"BOTTOM_LEFT":
			if player.vertical_direction == 1.0:
				player.vertical_direction = 0.0
				player.horizontal_direction = 1.0
			else:
				player.vertical_direction = -1.0
				player.horizontal_direction = 0.0
		"BOTTOM_RIGHT":
			if player.vertical_direction == 1.0:
				player.vertical_direction = 0.0
				player.horizontal_direction = -1.0
			else:
				player.vertical_direction = -1.0
				player.horizontal_direction = 0.0
		"TOP_LEFT":
			if player.vertical_direction == -1.0:
				player.vertical_direction = 0.0
				player.horizontal_direction = 1.0
			else:
				player.vertical_direction = 1.0
				player.horizontal_direction = 0.0
		"TOP_RIGHT":
			if player.vertical_direction == -1.0:
				player.vertical_direction = 0.0
				player.horizontal_direction = -1.0
			else:
				player.vertical_direction = 1.0
				player.horizontal_direction = 0.0
