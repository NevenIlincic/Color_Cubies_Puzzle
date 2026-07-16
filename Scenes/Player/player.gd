extends Node2D
class_name Player

const SPEED = 5;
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

var is_colliding_with_player: bool = false

#stop areas
var stop_area_marker: StopArea

#color
@export var player_tile_id: int = 0;
@export var splash_color: Color

#particles
@onready var move_trail: GPUParticles2D = $Move_Trail

var current_tile_position: Vector2i

func _unhandled_input(event: InputEvent) -> void:
	if can_read_input:
		if Input.is_action_just_pressed("right"):
			if can_move_right:
				horizontal_direction = 1.0
				can_read_input = false
				move_trail.emitting = true
		if Input.is_action_just_pressed("left"):
			if can_move_left:
				horizontal_direction = -1.0
				can_read_input = false
				move_trail.emitting = true
		if Input.is_action_just_pressed("up"):
			if can_move_up:
				vertical_direction = -1.0
				can_read_input = false
				move_trail.emitting = true
				#move_trail.process_material.gravity = Vector2(0.0, -500.0)
		if Input.is_action_just_pressed("down"):
			if can_move_down:
				vertical_direction = 1.0
				can_read_input = false
				move_trail.emitting = true
			
func _process(delta: float) -> void:
	global_position.x += horizontal_direction * SPEED
	global_position.y += vertical_direction * SPEED
	
	if horizontal_direction == 0.0 and vertical_direction == 0.0:
		can_read_input = true
		move_trail.emitting = false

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
		
		update_move_availability()
		if stop_area_marker != null:
			global_position = stop_area_marker.global_position

	if area.is_in_group("stop_area"):
		var marker: StopArea = area.get_parent()
		stop_area_marker = marker
	
	if area.is_in_group("player_hitbox"):
		if is_colliding_with_player:
			return

		var other_player: Player = area.get_parent()
		other_player.is_colliding_with_player = true
		Signals.spawn_new_player.emit(player_tile_id, other_player.player_tile_id, global_position)
		queue_free()
		other_player.queue_free()
		
func _destroy_player(area: Area2D):
	var other_player: Player = area.get_parent()
	Signals.spawn_new_player.emit(player_tile_id, other_player.player_tile_id, global_position)
	queue_free()
	other_player.queue_free()

func update_move_availability():
	if stop_area_marker != null:
		can_move_left = stop_area_marker.is_left_available
		can_move_right = stop_area_marker.is_right_available
		can_move_up = stop_area_marker.is_up_available
		can_move_down = stop_area_marker.is_down_available
		
#LEFT INDICATOR
func _on_left_indicator_area_entered(area: Area2D) -> void:
	if area.is_in_group("wall_hitbox"):
		left_indicator_active = true
func _on_left_indicator_area_exited(area: Area2D) -> void:
	if area.is_in_group("wall_hitbox"):
		left_indicator_active = false

#RIGHT INDICATOR
func _on_right_indicator_area_entered(area: Area2D) -> void:
	if area.is_in_group("wall_hitbox"):
		right_indicator_active = true
func _on_right_indicator_area_exited(area: Area2D) -> void:
	if area.is_in_group("wall_hitbox"):
		right_indicator_active = false

#TOP INDICATOR
func _on_top_indicator_area_entered(area: Area2D) -> void:
	if area.is_in_group("wall_hitbox"):
		top_indicator_active = true
func _on_top_indicator_area_exited(area: Area2D) -> void:
	if area.is_in_group("wall_hitbox"):
		top_indicator_active = false

#DOWN INDICATOR
func _on_down_indicator_area_entered(area: Area2D) -> void:
	if area.is_in_group("wall_hitbox"):
		down_indicator_active = true
func _on_down_indicator_area_exited(area: Area2D) -> void:
	if area.is_in_group("wall_hitbox"):
		down_indicator_active = false
		
