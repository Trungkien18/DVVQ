class_name CharacterSystem
extends RefCounted


static func get_character(character_id: String) -> Dictionary:
	return GameState.characters.get(character_id, {})


static func get_player_character() -> Dictionary:
	return get_character(GameState.player_character_id)


static func get_age_group(character: Dictionary) -> String:
	var age: int = int(character.get("age", 18))

	if age < 18:
		return "child"

	if age >= 60:
		return "elder"

	return "adult"


static func rename_character(character_id: String, middle_name: String, given_name: String) -> bool:
	if not GameState.characters.has(character_id):
		push_warning("Không tìm thấy nhân vật: " + character_id)
		return false

	middle_name = middle_name.strip_edges()
	given_name = given_name.strip_edges()

	if not NameSystem.is_name_valid(middle_name, given_name):
		push_warning("Tên lót và tên chính không được để trống.")
		return false

	var character: Dictionary = GameState.characters[character_id]
	var family_id: String = str(character.get("family_id", ""))

	if not NameSystem.is_name_available(family_id, middle_name, given_name, character_id):
		push_warning("Tên này đã tồn tại trong cùng gia tộc.")
		return false

	character["middle_name"] = middle_name
	character["given_name"] = given_name

	GameState.characters[character_id] = character
	GameState.emit_signal("state_changed")

	return true


static func create_character(
	family_id: String,
	culture_group: String,
	gender: String,
	age: int,
	portrait_head_id: String
) -> String:
	var name_data: Dictionary = NameSystem.random_name(culture_group, gender, family_id)
	var character_id: String = _generate_character_id("char")

	var character: Dictionary = {
		"id": character_id,
		"family_id": family_id,
		"middle_name": name_data["middle_name"],
		"given_name": name_data["given_name"],
		"age": age,
		"gender": gender,
		"culture_group": culture_group,
		"father_id": "",
		"mother_id": "",
		"spouse_ids": [],
		"children_ids": [],
		"adopted_children_ids": [],
		"adoptive_parent_ids": [],
		"is_adopted": false,
		"adoption_status": "",
		"title_rank": "",
		"title_style": "",
		"full_title": "",
		"stats": {
			"administration": randi_range(1, 10),
			"military": randi_range(1, 10),
			"diplomacy": randi_range(1, 10),
			"intrigue": randi_range(1, 10),
			"learning": randi_range(1, 10),
			"health": randi_range(3, 10)
		},
		"prestige": 0,
		"legitimacy": 20,
		"power": 0,
		"traits": [],
		"dead": false,
		"portrait": {
			"head_identity_id": portrait_head_id,
			"clothing_asset": "clothing_commoner_male_001",
			"headwear_asset": "",
			"frame_asset": "frame_commoner_001"
		}
	}

	GameState.characters[character_id] = character
	_add_member_to_family(family_id, character_id)

	GameState.emit_signal("state_changed")

	return character_id


static func create_child(
	father_id: String,
	mother_id: String,
	gender: String,
	custom_middle_name: String = "",
	custom_given_name: String = ""
) -> String:
	var father: Dictionary = GameState.characters.get(father_id, {})
	var mother: Dictionary = GameState.characters.get(mother_id, {})

	if father.is_empty() and mother.is_empty():
		push_warning("Không thể tạo con vì thiếu cả cha và mẹ.")
		return ""

	var family_id: String = ""
	var culture_group: String = "dai_viet"

	if not father.is_empty():
		family_id = str(father.get("family_id", ""))
		culture_group = str(father.get("culture_group", "dai_viet"))
	else:
		family_id = str(mother.get("family_id", ""))
		culture_group = str(mother.get("culture_group", "dai_viet"))

	var name_data: Dictionary = {}

	if NameSystem.is_name_valid(custom_middle_name, custom_given_name):
		if not NameSystem.is_name_available(family_id, custom_middle_name, custom_given_name):
			push_warning("Tên con bị trùng trong cùng gia tộc.")
			return ""

		name_data = {
			"middle_name": custom_middle_name.strip_edges(),
			"given_name": custom_given_name.strip_edges()
		}
	else:
		name_data = NameSystem.random_name(culture_group, gender, family_id)

	var child_id: String = _generate_character_id("char_child")

	var child: Dictionary = {
		"id": child_id,
		"family_id": family_id,
		"middle_name": name_data["middle_name"],
		"given_name": name_data["given_name"],
		"age": 0,
		"gender": gender,
		"culture_group": culture_group,
		"father_id": father_id,
		"mother_id": mother_id,
		"spouse_ids": [],
		"children_ids": [],
		"adopted_children_ids": [],
		"adoptive_parent_ids": [],
		"is_adopted": false,
		"adoption_status": "",
		"title_rank": "",
		"title_style": "",
		"full_title": "",
		"stats": {
			"administration": randi_range(1, 4),
			"military": randi_range(1, 4),
			"diplomacy": randi_range(1, 4),
			"intrigue": randi_range(1, 4),
			"learning": randi_range(1, 4),
			"health": randi_range(4, 10)
		},
		"prestige": 0,
		"legitimacy": 30,
		"power": 0,
		"traits": [],
		"dead": false,
		"portrait": {
			"head_identity_id": _get_random_child_face(gender),
			"clothing_asset": "clothing_child_001",
			"headwear_asset": "",
			"frame_asset": "frame_child_001"
		}
	}

	GameState.characters[child_id] = child

	_add_child_to_parent(father_id, child_id)
	_add_child_to_parent(mother_id, child_id)
	_add_member_to_family(family_id, child_id)

	GameState.emit_signal("state_changed")

	return child_id


static func is_player_child(father_id: String, mother_id: String) -> bool:
	return father_id == GameState.player_character_id or mother_id == GameState.player_character_id


static func adopt_child(
	adopter_id: String,
	child_id: String,
	new_middle_name: String = "",
	new_given_name: String = "",
	legalize_into_family: bool = true
) -> bool:
	if not GameState.characters.has(adopter_id):
		push_warning("Không tìm thấy người nhận nuôi: " + adopter_id)
		return false

	if not GameState.characters.has(child_id):
		push_warning("Không tìm thấy con nuôi: " + child_id)
		return false

	if adopter_id == child_id:
		push_warning("Một nhân vật không thể tự nhận chính mình làm con nuôi.")
		return false

	var adopter: Dictionary = GameState.characters[adopter_id]
	var child: Dictionary = GameState.characters[child_id]

	if bool(adopter.get("dead", false)):
		push_warning("Người đã mất không thể nhận con nuôi.")
		return false

	if bool(child.get("dead", false)):
		push_warning("Không thể nhận nhân vật đã mất làm con nuôi.")
		return false

	var adopter_family_id: String = str(adopter.get("family_id", ""))
	var adopter_culture_group: String = str(adopter.get("culture_group", "dai_viet"))
	var old_family_id: String = str(child.get("family_id", ""))
	var target_family_id: String = adopter_family_id if legalize_into_family else old_family_id

	if target_family_id == "":
		target_family_id = adopter_family_id

	_save_birth_identity_if_needed(child)

	if legalize_into_family:
		child["family_id"] = adopter_family_id

	if NameSystem.is_name_valid(new_middle_name, new_given_name):
		if not NameSystem.is_name_available(target_family_id, new_middle_name, new_given_name, child_id):
			push_warning("Tên mới của con nuôi bị trùng trong cùng gia tộc.")
			return false

		child["middle_name"] = new_middle_name.strip_edges()
		child["given_name"] = new_given_name.strip_edges()
	else:
		var current_middle_name: String = str(child.get("middle_name", ""))
		var current_given_name: String = str(child.get("given_name", ""))

		if not NameSystem.is_name_available(target_family_id, current_middle_name, current_given_name, child_id):
			var gender: String = str(child.get("gender", "male"))
			var random_name: Dictionary = NameSystem.random_name(
				adopter_culture_group,
				gender,
				target_family_id,
				child_id
			)

			child["middle_name"] = random_name["middle_name"]
			child["given_name"] = random_name["given_name"]

	child["is_adopted"] = true
	child["adoption_status"] = "formal" if legalize_into_family else "informal"

	var adoptive_parent_ids: Array = child.get("adoptive_parent_ids", [])
	if not adoptive_parent_ids.has(adopter_id):
		adoptive_parent_ids.append(adopter_id)
	child["adoptive_parent_ids"] = adoptive_parent_ids

	_apply_adoption_trait(child)

	GameState.characters[child_id] = child

	_add_adopted_child_to_parent(adopter_id, child_id)

	if legalize_into_family:
		if old_family_id != adopter_family_id:
			_remove_member_from_family(old_family_id, child_id)
		_add_member_to_family(adopter_family_id, child_id)

	GameState.emit_signal("state_changed")

	return true


static func create_adopted_child(
	adopter_id: String,
	gender: String,
	age: int,
	custom_middle_name: String = "",
	custom_given_name: String = "",
	legalize_into_family: bool = true
) -> String:
	if not GameState.characters.has(adopter_id):
		push_warning("Không tìm thấy người nhận nuôi: " + adopter_id)
		return ""

	var adopter: Dictionary = GameState.characters[adopter_id]
	var family_id: String = str(adopter.get("family_id", ""))
	var culture_group: String = str(adopter.get("culture_group", "dai_viet"))

	var name_data: Dictionary = {}

	if NameSystem.is_name_valid(custom_middle_name, custom_given_name):
		if not NameSystem.is_name_available(family_id, custom_middle_name, custom_given_name):
			push_warning("Tên con nuôi bị trùng trong cùng gia tộc.")
			return ""

		name_data = {
			"middle_name": custom_middle_name.strip_edges(),
			"given_name": custom_given_name.strip_edges()
		}
	else:
		name_data = NameSystem.random_name(culture_group, gender, family_id)

	var child_id: String = _generate_character_id("char_adopted")

	var child: Dictionary = {
		"id": child_id,
		"family_id": family_id,
		"birth_family_id": "",
		"birth_middle_name": str(name_data["middle_name"]),
		"birth_given_name": str(name_data["given_name"]),
		"birth_full_name": "",
		"middle_name": name_data["middle_name"],
		"given_name": name_data["given_name"],
		"age": age,
		"gender": gender,
		"culture_group": culture_group,
		"father_id": "",
		"mother_id": "",
		"spouse_ids": [],
		"children_ids": [],
		"adopted_children_ids": [],
		"adoptive_parent_ids": [adopter_id],
		"is_adopted": true,
		"adoption_status": "formal" if legalize_into_family else "informal",
		"title_rank": "",
		"title_style": "",
		"full_title": "",
		"stats": {
			"administration": randi_range(1, 5),
			"military": randi_range(1, 5),
			"diplomacy": randi_range(1, 5),
			"intrigue": randi_range(1, 5),
			"learning": randi_range(1, 5),
			"health": randi_range(4, 10)
		},
		"prestige": 0,
		"legitimacy": 20,
		"power": 0,
		"traits": [],
		"dead": false,
		"portrait": {
			"head_identity_id": _get_random_child_face(gender),
			"clothing_asset": "clothing_child_001",
			"headwear_asset": "",
			"frame_asset": "frame_child_001"
		}
	}

	_apply_adoption_trait(child)

	GameState.characters[child_id] = child

	_add_adopted_child_to_parent(adopter_id, child_id)
	_add_member_to_family(family_id, child_id)

	GameState.emit_signal("state_changed")

	return child_id


static func _save_birth_identity_if_needed(character: Dictionary) -> void:
	if not character.has("birth_family_id"):
		character["birth_family_id"] = str(character.get("family_id", ""))

	if not character.has("birth_middle_name"):
		character["birth_middle_name"] = str(character.get("middle_name", ""))

	if not character.has("birth_given_name"):
		character["birth_given_name"] = str(character.get("given_name", ""))

	if not character.has("birth_full_name"):
		character["birth_full_name"] = NameSystem.get_full_name(character)


static func _apply_adoption_trait(character: Dictionary) -> void:
	var traits: Array = character.get("traits", [])
	var gender: String = str(character.get("gender", "male"))

	traits.erase("adopted_son")
	traits.erase("adopted_daughter")

	if gender == "female":
		traits.append("adopted_daughter")
	else:
		traits.append("adopted_son")

	character["traits"] = traits


static func _add_child_to_parent(parent_id: String, child_id: String) -> void:
	if parent_id == "":
		return

	if not GameState.characters.has(parent_id):
		return

	var parent: Dictionary = GameState.characters[parent_id]
	var children_ids: Array = parent.get("children_ids", [])

	if not children_ids.has(child_id):
		children_ids.append(child_id)

	parent["children_ids"] = children_ids
	GameState.characters[parent_id] = parent


static func _add_adopted_child_to_parent(parent_id: String, child_id: String) -> void:
	if parent_id == "":
		return

	if not GameState.characters.has(parent_id):
		return

	var parent: Dictionary = GameState.characters[parent_id]

	var adopted_children_ids: Array = parent.get("adopted_children_ids", [])
	if not adopted_children_ids.has(child_id):
		adopted_children_ids.append(child_id)

	var children_ids: Array = parent.get("children_ids", [])
	if not children_ids.has(child_id):
		children_ids.append(child_id)

	parent["adopted_children_ids"] = adopted_children_ids
	parent["children_ids"] = children_ids

	GameState.characters[parent_id] = parent


static func _add_member_to_family(family_id: String, character_id: String) -> void:
	if family_id == "":
		return

	if not GameState.families.has(family_id):
		return

	var family: Dictionary = GameState.families[family_id]
	var members: Array = family.get("members", [])

	if not members.has(character_id):
		members.append(character_id)

	family["members"] = members
	GameState.families[family_id] = family


static func _remove_member_from_family(family_id: String, character_id: String) -> void:
	if family_id == "":
		return

	if not GameState.families.has(family_id):
		return

	var family: Dictionary = GameState.families[family_id]
	var members: Array = family.get("members", [])

	members.erase(character_id)

	family["members"] = members
	GameState.families[family_id] = family


static func _get_random_child_face(gender: String) -> String:
	if gender == "female":
		var female_faces: Array[String] = [
			"face_female_001",
			"face_female_002",
			"face_female_003"
		]
		return female_faces.pick_random()

	var male_faces: Array[String] = [
		"face_male_001",
		"face_male_002",
		"face_male_003"
	]

	return male_faces.pick_random()


static func _generate_character_id(prefix: String) -> String:
	var ticks: int = Time.get_ticks_msec()
	var random_part: int = randi() % 100000
	return "%s_%d_%d" % [prefix, ticks, random_part]
