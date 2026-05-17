extends Node

const DEFAULT_SCENARIO_PATH := "res://data/scenarios/mvp_1200_five_powers.json"


func load_default_scenario() -> void:
	load_scenario(DEFAULT_SCENARIO_PATH)


func load_scenario(path: String) -> void:
	GameState.reset()

	var scenario := DataLoader.load_json(path)
	if scenario.is_empty():
		push_error("Không load được scenario.")
		return

	GameState.scenario = scenario
	GameState.current_year = int(scenario.get("start_year", 1200))
	GameState.current_month = int(scenario.get("start_month", 1))

	var active_country_ids: Array = scenario.get("active_country_ids", [])
	GameState.countries = DataLoader.load_many_countries(active_country_ids)

	GameState.provinces = DataLoader.load_json("res://data/provinces.json")
	GameState.characters = DataLoader.load_json("res://data/characters.json")
	GameState.families = DataLoader.load_json("res://data/families.json")
	GameState.buildings = DataLoader.load_json("res://data/buildings.json")
	GameState.name_pools = DataLoader.load_json("res://data/name_pools.json")
	GameState.portrait_assets = DataLoader.load_json("res://data/portrait_assets.json")

	var player_start: Dictionary = scenario.get("player_start", {})
	GameState.player_character_id = str(player_start.get("character_id", ""))
	GameState.player_country_id = str(player_start.get("country_id", ""))

	GameState.emit_signal("state_changed")

	print("Đã load scenario: ", scenario.get("name", "Unknown"))
