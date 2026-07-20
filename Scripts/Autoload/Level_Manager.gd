extends Node

var completed_levels: Dictionary = {}

func check_is_last_level_unlocked() -> bool:
	if len(completed_levels) >= 9:
		return true
	return false

func add_to_completed_levels(level_number: int):
	if not completed_levels.has(level_number):
		completed_levels[level_number] = true

func check_is_level_completed(level_number: int):
	if completed_levels.has(level_number):
		return true
	return false
