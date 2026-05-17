class_name PortraitSystem
extends RefCounted

static func get_portrait_layers(character: Dictionary) -> Dictionary:
	var portrait: Dictionary = character.get("portrait", {})
	var head_identity_id := str(portrait.get("head_identity_id", ""))
	var clothing_asset := str(portrait.get("clothing_asset", ""))
	var headwear_asset := str(portrait.get("headwear_asset", ""))
	var frame_asset := str(portrait.get("frame_asset", ""))

	var age_group := CharacterSystem.get_age_group(character)

	var assets := GameState.portrait_assets
	var heads: Dictionary = assets.get("heads", {})
	var clothing: Dictionary = assets.get("clothing", {})
	var headwear: Dictionary = assets.get("headwear", {})
	var frames: Dictionary = assets.get("frames", {})

	var head_versions: Dictionary = heads.get(head_identity_id, {})

	return {
		"head": head_versions.get(age_group, ""),
		"clothing": clothing.get(clothing_asset, ""),
		"headwear": headwear.get(headwear_asset, ""),
		"frame": frames.get(frame_asset, "")
	}
