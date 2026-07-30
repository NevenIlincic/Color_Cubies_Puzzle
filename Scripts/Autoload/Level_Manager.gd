extends Node

var completed_levels: Dictionary = {}

var num_level_resets: int = 0

func _ready() -> void:
	Signals.load_saved_data.connect(_on_sdk_initialization)
	
func _on_sdk_initialization():
	pass
	#if CrazyGames.is_initialised:
		#load_completed_levels()
		#Signals.change_level_display.emit()
	
func check_is_last_level_unlocked() -> bool:
	if len(completed_levels) >= 9:
		return true
	return false

func add_to_completed_levels(level_number: int):
	if not completed_levels.has(level_number):
		completed_levels[level_number] = true
		save_completed_levels()

func check_is_level_completed(level_number: int):
	if completed_levels.has(level_number):
		return true
	return false

func check_for_interstitial_ad_on_reset():
	num_level_resets += 1
	if num_level_resets >= 5:
		if Bridge.advertisement.is_interstitial_supported:
			call_deferred("_show_interstitial_deferred")

func _show_interstitial_deferred():
	Bridge.advertisement.show_interstitial()
#PlayGamaSDK
func load_completed_levels(json_string: String):
	if json_string != null and json_string != "":
		var parsed_data = JSON.parse_string(json_string)
		
		if parsed_data is Dictionary:
			completed_levels.clear()
			for key in parsed_data.keys():
				var int_key = key.to_int()
				completed_levels[int_key] = parsed_data[key]
	
	Signals.change_level_display.emit()
				
func save_completed_levels():
	var json_string = JSON.stringify(completed_levels)
	#CrazyGames.Data.data_set_item("completed_levels", json_string)
	Bridge.storage.set("completed_levels", json_string, Callable(self, "_on_storage_set_completed"))

#PlayGamaSDK
func _on_storage_set_completed(sucess):
	pass # Ne implementiraj nista
