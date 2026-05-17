extends Node

signal turn_finished


func next_month() -> void:
	for province_id in GameState.provinces.keys():
		ProvinceSystem.apply_monthly_update(province_id)

	GameState.advance_month()
	emit_signal("turn_finished")

	print("Sang tháng: ", GameState.current_month, "/", GameState.current_year)
