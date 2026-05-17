class_name ProvinceSystem
extends RefCounted

static func get_province(province_id: String) -> Dictionary:
	return GameState.provinces.get(province_id, {})


static func get_owner_country_id(province_id: String) -> String:
	var province := get_province(province_id)
	return str(province.get("owner_country", ""))


static func get_tax_income(province_id: String) -> int:
	var province: Dictionary = get_province(province_id)

	var population: float = float(province.get("population", 0))
	var stability: float = float(province.get("stability", 50))
	var province_control: float = float(province.get("control", 50))

	var tax_rate: float = 0.08
	var tax_efficiency: float = 1.0
	var stability_modifier: float = clampf(stability / 100.0, 0.2, 1.2)
	var control_modifier: float = clampf(province_control / 100.0, 0.2, 1.2)

	var result: float = population * tax_rate * tax_efficiency * stability_modifier * control_modifier
	return int(result)


static func get_monthly_food_output(province_id: String) -> int:
	var province := get_province(province_id)
	var resources: Dictionary = province.get("resources", {})
	var base_food := int(resources.get("food", 0))

	var building_bonus := 0

	for building_id in province.get("buildings", []):
		var building: Dictionary = GameState.buildings.get(building_id, {})
		var effects: Dictionary = building.get("effects", {})
		building_bonus += int(effects.get("food_flat", 0))

	return base_food + building_bonus


static func apply_monthly_update(province_id: String) -> void:
	if not GameState.provinces.has(province_id):
		return

	var province: Dictionary = GameState.provinces[province_id]
	var resources: Dictionary = province.get("resources", {})

	var gold_gain := get_tax_income(province_id)
	var food_gain := get_monthly_food_output(province_id)

	resources["gold"] = int(resources.get("gold", 0)) + gold_gain
	resources["food"] = int(resources.get("food", 0)) + food_gain

	var population := int(province.get("population", 0))
	var stability := float(province.get("stability", 50))
	var growth_rate := 0.002 + (stability / 100.0) * 0.002
	var population_gain := int(population * growth_rate)

	province["population"] = population + population_gain
	province["resources"] = resources

	GameState.provinces[province_id] = province
	GameState.emit_signal("province_changed", province_id)
