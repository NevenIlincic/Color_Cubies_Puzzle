extends Marker2D
class_name StopArea

@onready var collision_shape_2d: CollisionShape2D = $Hitbox/CollisionShape2D

@export var is_up_available: bool = true
@export var is_down_available: bool = true
@export var is_left_available: bool = true
@export var is_right_available: bool = true

func disable_stop_area(is_disabled: bool):
	collision_shape_2d.disabled = is_disabled

func check_to_stop_player(player: Player):
	player.can_move_up = is_up_available
	player.can_move_down = is_down_available
	player.can_move_left = is_left_available
	player.can_move_right = is_right_available
	
	if player.vertical_direction:
		if not is_up_available and player.vertical_direction == -1.0: #KRECE SE GORE
			stop_player(player)
		if not is_down_available and player.vertical_direction == 1.0:
			stop_player(player)
	if player.horizontal_direction:
		if not is_left_available and player.horizontal_direction == -1.0:
			stop_player(player)
		if not is_right_available and player.horizontal_direction == 1.0:
			stop_player(player)

func stop_player(player: Player):
	player.stop_player()
	player.global_position = global_position

#func allow_player_movement(player: Player):
	#player.can_move_up = true
	#player.can_move_down = true
	#player.can_move_left = true
	#player.can_move_right = true
