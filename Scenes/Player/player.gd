extends Node2D
class_name Player

const SPEED = 750;
var horizontal_direction: float = 0.0
var vertical_direction: float = 0.0
var can_read_input: bool = true

#indicators
var left_indicator_active: bool = false
var right_indicator_active: bool = false
var top_indicator_active: bool = false
var down_indicator_active: bool = false

var can_move_up: bool = true
var can_move_down: bool = true
var can_move_left: bool = true
var can_move_right: bool = true

var is_level_completed: bool = false

var is_colliding_with_player: bool = false

#color
@export var player_tile_id: int = 0;
@export var splash_color: Color
@export var available_tile_id_for_mix: Array[int]

#particles
@onready var move_trail: GPUParticles2D = $Move_Trail

var current_tile_position: Vector2i:
	set(value):
		if current_tile_position != value:
			current_tile_position = value
			var level = get_parent()
			if level and level.has_method("handle_tile_change"):
				level.handle_tile_change(self, current_tile_position)

func move_right():
	if can_move_right and not is_level_completed:
		horizontal_direction = 1.0
		can_read_input = false
		move_trail.emitting = true
func move_left():
	if can_move_left and not is_level_completed:
		horizontal_direction = -1.0
		can_read_input = false
		move_trail.emitting = true
func move_up():
	if can_move_up and not is_level_completed:
		vertical_direction = -1.0
		can_read_input = false
		move_trail.emitting = true
func move_down():
	if can_move_down and not is_level_completed:
		vertical_direction = 1.0
		can_read_input = false
		move_trail.emitting = true
		
func _unhandled_input(event: InputEvent) -> void:
	if not Options.is_mobile:
		if can_read_input:
			if Input.is_action_just_pressed("right"):
				move_right()
			if Input.is_action_just_pressed("left"):
				move_left()
			if Input.is_action_just_pressed("up"):
				move_up()
					#move_trail.process_material.gravity = Vector2(0.0, -500.0)
			if Input.is_action_just_pressed("down"):
				move_down()
	else:
		if event is InputEventScreenDrag:
			if can_read_input:
				var delta = event.relative
				if delta.length() < 10.0:
					return
					
				if abs(delta.x) > abs(delta.y):
					if delta.x > 0:
						move_right()
					else:
						move_left()
				else:
					if delta.y > 0:
						move_down()
					else:
						move_up()

			
func _process(delta: float) -> void:
	global_position.x += horizontal_direction * SPEED * delta
	global_position.y += vertical_direction * SPEED * delta
	
	if horizontal_direction == 0.0 and vertical_direction == 0.0:
		can_read_input = true
		move_trail.emitting = false
		
	var level = get_parent()
	if level:
		var map: TileMapLayer = level.map
		var tile_map_pos = map.local_to_map(map.to_local(global_position))
		if tile_map_pos != current_tile_position:
			current_tile_position = tile_map_pos

#PLAYER HITBOX
func _on_hit_box_area_entered(area: Area2D) -> void:
	if area.is_in_group("wall_hitbox"):
		if left_indicator_active:
			horizontal_direction = 0.0
		if right_indicator_active:
			horizontal_direction = 0.0
		if top_indicator_active:
			vertical_direction = 0.0
		if down_indicator_active:
			vertical_direction = 0.0


	if area.is_in_group("stop_area"):
		var marker: StopArea = area.get_parent()
		marker.check_to_stop_player(self)

	if area.is_in_group("redirect_area"):
		var marker: RedirectArea = area.get_parent()
		marker.redirect_player(self)
		can_read_input = false
	
	if area.is_in_group("destroy_area"):
		queue_free()

	if area.is_in_group("player_hitbox"):
		if is_colliding_with_player:
			return

		var other_player: Player = area.get_parent()
		other_player.is_colliding_with_player = true
		Signals.spawn_new_player.emit(self, other_player, global_position)
		queue_free()
		other_player.queue_free()

func _destroy_player(area: Area2D):
	var other_player: Player = area.get_parent()
	Signals.spawn_new_player.emit(player_tile_id, other_player.player_tile_id, global_position)
	queue_free()
	other_player.queue_free()

func stop_player():
	horizontal_direction = 0.0
	vertical_direction = 0.0
	
##LEFT INDICATOR
#func _on_left_indicator_area_entered(area: Area2D) -> void:
	#if area.is_in_group("wall_hitbox"):
		#left_indicator_active = true
#func _on_left_indicator_area_exited(area: Area2D) -> void:
	#if area.is_in_group("wall_hitbox"):
		#left_indicator_active = false

##RIGHT INDICATOR
#func _on_right_indicator_area_entered(area: Area2D) -> void:
	#if area.is_in_group("wall_hitbox"):
		#right_indicator_active = true
#func _on_right_indicator_area_exited(area: Area2D) -> void:
	#if area.is_in_group("wall_hitbox"):
		#right_indicator_active = false
#
##TOP INDICATOR
#func _on_top_indicator_area_entered(area: Area2D) -> void:
	#if area.is_in_group("wall_hitbox"):
		#top_indicator_active = true
#func _on_top_indicator_area_exited(area: Area2D) -> void:
	#if area.is_in_group("wall_hitbox"):
		#top_indicator_active = false
#
##DOWN INDICATOR
#func _on_down_indicator_area_entered(area: Area2D) -> void:
	#if area.is_in_group("wall_hitbox"):
		#down_indicator_active = true
#func _on_down_indicator_area_exited(area: Area2D) -> void:
	#if area.is_in_group("wall_hitbox"):
		#down_indicator_active = false
