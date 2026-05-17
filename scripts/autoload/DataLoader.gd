extends Node

func load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Không tìm thấy file JSON: " + path)
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Không mở được file JSON: " + path)
		return {}

	var text := file.get_as_text()
	var result = JSON.parse_string(text)

	if typeof(result) != TYPE_DICTIONARY:
		push_error("JSON không phải Dictionary: " + path)
		return {}

	return result


func load_country(country_id: String) -> Dictionary:
	var path := "res://data/countries/%s.json" % country_id
	return load_json(path)


func load_many_countries(country_ids: Array) -> Dictionary:
	var countries := {}

	for country_id in country_ids:
		var country := load_country(str(country_id))
		if not country.is_empty():
			countries[country_id] = country

	return countries
