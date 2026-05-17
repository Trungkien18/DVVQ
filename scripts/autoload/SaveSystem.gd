extends Node

const SAVE_PATH := "user://save_001.json"


func save_game() -> void:
	var save_data := {
		"save_version": GameState.save_version,
		"current_year": GameState.current_year,
		"current_month": GameState.current_month,
		"player_character_id": GameState.player_character_id,
		"player_country_id": GameState.player_country_id,
		"countries": GameState.countries,
		"provinces": GameState.provinces,
		"characters": GameState.characters,
		"families": GameState.families
	}

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Không tạo được file save.")
		return

	file.store_string(JSON.stringify(save_data, "\t"))
	print("Đã lưu game: ", SAVE_PATH)


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		push_warning("Chưa có file save.")
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("Không mở được file save.")
		return

	var text := file.get_as_text()
	var save_data = JSON.parse_string(text)

	if typeof(save_data) != TYPE_DICTIONARY:
		push_error("File save bị lỗi.")
		return

	GameState.current_year = int(save_data.get("current_year", 1200))
	GameState.current_month = int(save_data.get("current_month", 1))
	GameState.player_character_id = str(save_data.get("player_character_id", ""))
	GameState.player_country_id = str(save_data.get("player_country_id", ""))

	GameState.countries = save_data.get("countries", {})
	GameState.provinces = save_data.get("provinces", {})
	GameState.characters = save_data.get("characters", {})
	GameState.families = save_data.get("families", {})

	GameState.emit_signal("state_changed")
	print("Đã load game.")
