class_name NameSystem
extends RefCounted


static func get_full_name(character: Dictionary) -> String:
	var family_id: String = str(character.get("family_id", ""))
	var family: Dictionary = GameState.families.get(family_id, {})

	var surname: String = str(family.get("surname", ""))
	var middle_name: String = str(character.get("middle_name", ""))
	var given_name: String = str(character.get("given_name", ""))

	var parts: Array[String] = []

	if surname != "":
		parts.append(surname)

	if middle_name != "":
		parts.append(middle_name)

	if given_name != "":
		parts.append(given_name)

	return " ".join(parts)


static func get_full_name_by_id(character_id: String) -> String:
	var character: Dictionary = GameState.characters.get(character_id, {})

	if character.is_empty():
		return ""

	return get_full_name(character)


static func is_name_valid(middle_name: String, given_name: String) -> bool:
	middle_name = middle_name.strip_edges()
	given_name = given_name.strip_edges()

	if middle_name == "":
		return false

	if given_name == "":
		return false

	return true


static func is_name_available(
	family_id: String,
	middle_name: String,
	given_name: String,
	ignore_character_id: String = ""
) -> bool:
	if not is_name_valid(middle_name, given_name):
		return false

	middle_name = middle_name.strip_edges()
	given_name = given_name.strip_edges()

	for character_id in GameState.characters.keys():
		var current_character_id: String = str(character_id)

		if current_character_id == ignore_character_id:
			continue

		var character: Dictionary = GameState.characters[current_character_id]

		if bool(character.get("dead", false)):
			continue

		if str(character.get("family_id", "")) != family_id:
			continue

		var other_middle_name: String = str(character.get("middle_name", ""))
		var other_given_name: String = str(character.get("given_name", ""))

		if other_middle_name == middle_name and other_given_name == given_name:
			return false

	return true


static func random_name(
	culture_group: String,
	gender: String,
	family_id: String,
	ignore_character_id: String = ""
) -> Dictionary:
	var culture_pool: Dictionary = GameState.name_pools.get(culture_group, {})
	var gender_pool: Dictionary = culture_pool.get(gender, {})

	var middle_names: Array = gender_pool.get("middle_names", [])
	var given_names: Array = gender_pool.get("given_names", [])

	if middle_names.is_empty() or given_names.is_empty():
		return {
			"middle_name": "Văn",
			"given_name": "An"
		}

	var max_try: int = 30

	for i in range(max_try):
		var middle_name: String = str(middle_names.pick_random())
		var given_name: String = str(given_names.pick_random())

		if is_name_available(family_id, middle_name, given_name, ignore_character_id):
			return {
				"middle_name": middle_name,
				"given_name": given_name
			}

	return {
		"middle_name": str(middle_names.pick_random()),
		"given_name": str(given_names.pick_random())
	}
