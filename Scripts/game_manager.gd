extends Node

class_name GM

var high_scores : Array[Array] = [["BOT 1 ", 10], ["BOT 2 ", 20], ["BOT 3 ", 30]]

var level_points : int

func _ready() -> void:
	load_game()
	sort_high_score()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		save_game()

func sort_high_score() -> void:
	high_scores.sort_custom(func (a : Array,b : Array) -> bool : return a[1] > b[1])
	if high_scores.size() > 5:
		high_scores.resize(5)

func to_int(value : Variant, fallback : int = 0) -> int:
	if value is int:
		var i : int = value
		return i
	if value is float:
		var f : float = value
		return int(f)
	return fallback

func get_best_score() -> int:
	if high_scores.is_empty():
		return 0
	return to_int(high_scores[0][1])

func qualifies_for_high_score(score : int) -> bool:
	if score <= 0:
		return false
	if high_scores.size() < 5:
		return true
	return score > to_int(high_scores[high_scores.size() - 1][1])

func save() -> Dictionary:
	var save_dict : Dictionary = {
		"High Scores" : high_scores
	}
	return save_dict

func save_game() -> void:
	var save_file : FileAccess = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	if save_file == null:
		push_error("Failed to open save file for writing.")
		return
	var json_string : String = JSON.stringify(save())
	save_file.store_line(json_string)
	save_file.close()

func load_game() -> void:
	if not FileAccess.file_exists("user://savegame.save"):
		return
	
	var save_file : FileAccess = FileAccess.open("user://savegame.save", FileAccess.READ)
	if save_file == null:
		push_error("Failed to open save file for reading.")
		return
	var json_string : String = save_file.get_line()
	save_file.close()
	var json : JSON = JSON.new()
	# Check if there is any error while parsing the JSON string, skip in case of failure
	var parse_result : Error = json.parse(json_string)
	if parse_result != OK:
		print("JSON Parse Error: ", json.get_error_message(), " in ", json_string, " at line ", json.get_error_line())
		return
	var saved_data : Variant = json.get_data()
	if saved_data is Dictionary:
		var saved_dict : Dictionary = saved_data
		var raw_scores : Variant = saved_dict.get("High Scores")
		if raw_scores is Array:
			var raw_list : Array = raw_scores
			var validated : Array[Array] = []
			for entry : Variant in raw_list:
				if entry is Array:
					var entry_arr : Array = entry
					if entry_arr.size() >= 2 and entry_arr[0] is String and (entry_arr[1] is int or entry_arr[1] is float):
						validated.append([entry_arr[0], to_int(entry_arr[1])])
			if not validated.is_empty():
				high_scores = validated
