class_name CountrySystem
extends RefCounted

static func get_country(country_id: String) -> Dictionary:
	return GameState.countries.get(country_id, {})


static func get_country_name(country_id: String) -> String:
	var country := get_country(country_id)
	return str(country.get("display_name", country.get("name", country_id)))


static func get_country_color(country_id: String) -> Color:
	var country := get_country(country_id)
	var color_text := str(country.get("color", "#FFFFFF"))
	return Color(color_text)


static func get_country_ruler(country_id: String) -> Dictionary:
	var country := get_country(country_id)
	var ruler_id := str(country.get("ruler_id", ""))
	return GameState.characters.get(ruler_id, {})
