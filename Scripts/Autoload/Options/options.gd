extends Node

#CAMERA SHAKE
var is_camera_shake_beat: bool = true
var is_camera_shake_collision: bool = true

#EFFECT SOUND
var is_effect_sound_on: bool = true

#TILE GLOW
var is_tile_glow_on: bool = true

#LEVEL INFO
var last_unlocked_level: int = 1

var is_mobile: bool = false

#CRAZYSDK
var is_crazy_sdk_already_initialized: bool = false

var is_playgama_sdk_already_initialized: bool = false

#SOUND
var is_audio_muted: bool = false

#CAMERA SHAKE
#func turn_camera_shake_on():
	#is_camera_shake_beat = true
#func turn_camera_shake_off():
	#is_camera_shake_beat = false

func _ready() -> void:
	check_is_mobile()

func check_is_mobile():
	is_mobile = check_is_mobile_web()
	#if os == "Android" or os == "iOS":
		#is_mobile = true
	#else:
		#is_mobile = false
		
func check_is_mobile_web() -> bool:
	if OS.has_feature("web"):
		var window = JavaScriptBridge.get_interface("window")
		if window:
			var user_agent = window.navigator.userAgent
			if "Mobi" in user_agent or "Android" in user_agent or "iPhone" in user_agent or "iPad" in user_agent:
				return true
	return false

func turn_on_off_camera_shake_beat(is_turned_on: bool):
	is_camera_shake_beat = is_turned_on
	

func turn_on_off_camera_shake_collision(is_turned_on: bool):
	is_camera_shake_collision = is_turned_on

func turn_on_off_effect_sounds(is_turned_on):
	is_effect_sound_on = is_turned_on

func turn_on_off_tile_glow(is_turned_on: bool):
	is_tile_glow_on = is_turned_on

func initialize_crazy_games_sdk():
	is_crazy_sdk_already_initialized = true
	Signals.load_saved_data.emit()

func initialize_playgama_sdk():
	is_playgama_sdk_already_initialized = true

func mute_unmute_audio(is_muted: bool, is_platform_call: bool):
	if not is_platform_call:
		is_audio_muted = is_muted
		_mute_unmute_audio(is_muted)
	else:
		if not is_audio_muted:
			_mute_unmute_audio(is_muted)
		else:
			_mute_unmute_audio(true)
func _mute_unmute_audio(is_muted: bool):
	var master_bus = AudioServer.get_bus_index("Master")
	var background_bus = AudioServer.get_bus_index("Background")
	AudioServer.set_bus_mute(master_bus, is_muted)
	AudioServer.set_bus_mute(background_bus, is_muted)
	
