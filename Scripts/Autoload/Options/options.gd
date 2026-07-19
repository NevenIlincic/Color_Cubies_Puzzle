extends Node

#CAMERA SHAKE
var is_camera_shake_beat: bool = false
var is_camera_shake_collision: bool = false

#EFFECT SOUND
var is_effect_sound_on: bool = true

#TILE GLOW
var is_tile_glow_on: bool = false

#LEVEL INFO
var last_unlocked_level: int = 1
#CAMERA SHAKE
#func turn_camera_shake_on():
	#is_camera_shake_beat = true
#func turn_camera_shake_off():
	#is_camera_shake_beat = false

func turn_on_off_camera_shake_beat(is_turned_on: bool):
	is_camera_shake_beat = is_turned_on

func turn_on_off_camera_shake_collision(is_turned_on: bool):
	is_camera_shake_collision = is_turned_on

func turn_on_off_effect_sounds(is_turned_on):
	is_effect_sound_on = is_turned_on

func turn_on_off_tile_glow(is_turned_on: bool):
	is_tile_glow_on = is_turned_on
