class_name BuildingSystem
extends RefCounted

static func can_build(province_id: String, building_id: String) -> bool:
	var province: Dictionary = GameState.provinces.get(province_id, {})
	var building: Dictionary = GameState.buildings.get(building_id, {})

	if province.is_empty() or building.is_empty():
		return false

	var province_resources: Dictionary = province.get("resources", {})
	var cost: Dictionary = building.get("cost", {})

	for resource_name in cost.keys():
		if int(province_resources.get(resource_name, 0)) < int(cost[resource_name]):
			return false

	return true


static func build_now(province_id: String, building_id: String) -> bool:
	if not can_build(province_id, building_id):
		return false

	var province: Dictionary = GameState.provinces[province_id]
	var building: Dictionary = GameState.buildings[building_id]

	var resources: Dictionary = province.get("resources", {})
	var cost: Dictionary = building.get("cost", {})

	for resource_name in cost.keys():
		resources[resource_name] = int(resources.get(resource_name, 0)) - int(cost[resource_name])

	var buildings: Array = province.get("buildings", [])
	buildings.append(building_id)

	province["resources"] = resources
	province["buildings"] = buildings

	GameState.provinces[province_id] = province
	GameState.emit_signal("province_changed", province_id)
	GameState.emit_signal("state_changed")

	return true
