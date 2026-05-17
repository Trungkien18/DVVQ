extends Node

signal state_changed
signal month_changed(year: int, month: int)
signal province_changed(province_id: String)

var save_version := 1

var current_year := 1200
var current_month := 1

var player_character_id := ""
var player_country_id := ""

var scenario: Dictionary = {}
var countries: Dictionary = {}
var provinces: Dictionary = {}
var characters: Dictionary = {}
var families: Dictionary = {}
var buildings: Dictionary = {}
var name_pools: Dictionary = {}
var portrait_assets: Dictionary = {}

var selected_province_id := ""


func reset() -> void:
	current_year = 1200
	current_month = 1
	player_character_id = ""
	player_country_id = ""

	scenario.clear()
	countries.clear()
	provinces.clear()
	characters.clear()
	families.clear()
	buildings.clear()
	name_pools.clear()
	portrait_assets.clear()
	selected_province_id = ""

	emit_signal("state_changed")


func set_selected_province(province_id: String) -> void:
	if not provinces.has(province_id):
		push_warning("Tỉnh không tồn tại: " + province_id)
		return

	selected_province_id = province_id
	emit_signal("province_changed", province_id)
	emit_signal("state_changed")


func get_selected_province() -> Dictionary:
	if selected_province_id == "":
		return {}

	return provinces.get(selected_province_id, {})


func advance_month() -> void:
	current_month += 1

	if current_month > 12:
		current_month = 1
		current_year += 1

	emit_signal("month_changed", current_year, current_month)
	emit_signal("state_changed")
