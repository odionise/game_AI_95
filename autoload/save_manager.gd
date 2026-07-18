extends Node

const SAVE_PATH := "user://ai95_save.json"
const SAVE_VERSION := 1

var data: Dictionary = {}


func _ready() -> void:
	load_data()
	apply_audio_settings()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_data()


func default_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"best_distance_m": 0.0,
		"total_points": 0,
		"tutorial_seen": false,
		"audio": {
			"master": 0.8,
			"music": 0.7,
			"sfx": 0.9,
		},
	}


func load_data() -> void:
	data = default_data()
	if not FileAccess.file_exists(SAVE_PATH):
		save_data()
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Не удалось открыть сохранение. Используются значения по умолчанию.")
		return

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_warning("Сохранение повреждено. Используются значения по умолчанию.")
		return

	var loaded: Dictionary = parsed
	data["best_distance_m"] = maxf(float(loaded.get("best_distance_m", 0.0)), 0.0)
	data["total_points"] = maxi(int(loaded.get("total_points", 0)), 0)
	data["tutorial_seen"] = bool(loaded.get("tutorial_seen", false))

	var loaded_audio: Variant = loaded.get("audio", {})
	if loaded_audio is Dictionary:
		for bus_name: String in ["master", "music", "sfx"]:
			data["audio"][bus_name] = clampf(
				float(loaded_audio.get(bus_name, data["audio"][bus_name])),
				0.0,
				1.0
			)


func save_data() -> bool:
	data["version"] = SAVE_VERSION
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Не удалось записать сохранение: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(data, "\t"))
	return true


func register_run(distance_m: float, points: int) -> bool:
	var is_record := distance_m > get_best_distance_m()
	if is_record:
		data["best_distance_m"] = distance_m
	data["total_points"] = get_total_points() + maxi(points, 0)
	save_data()
	return is_record


func get_best_distance_m() -> float:
	return float(data.get("best_distance_m", 0.0))


func get_total_points() -> int:
	return int(data.get("total_points", 0))


func is_tutorial_seen() -> bool:
	return bool(data.get("tutorial_seen", false))


func mark_tutorial_seen() -> void:
	data["tutorial_seen"] = true
	save_data()


func get_audio_value(bus_name: String) -> float:
	var audio: Dictionary = data.get("audio", {})
	return clampf(float(audio.get(bus_name, 1.0)), 0.0, 1.0)


func set_audio_value(bus_name: String, value: float, save_immediately := false) -> void:
	if ["master", "music", "sfx"].find(bus_name) == -1:
		return
	data["audio"][bus_name] = clampf(value, 0.0, 1.0)
	apply_audio_settings()
	if save_immediately:
		save_data()


func apply_audio_settings() -> void:
	_set_bus_volume_if_present("Master", get_audio_value("master"))
	_set_bus_volume_if_present("Music", get_audio_value("music"))
	_set_bus_volume_if_present("SFX", get_audio_value("sfx"))


func _set_bus_volume_if_present(bus_name: String, linear_value: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		return
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(linear_value, 0.001)))
	AudioServer.set_bus_mute(bus_index, linear_value <= 0.001)
