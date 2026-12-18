extends Button


func _pressed():
	
	var file
	var json_as_text
	var pack_json
	var pack_count: int = 0
	
	for pack in global.packs:
		if (!global.disabled_packs.has(pack)):
			file = "res://character_packs/" + pack + "/pack_description.json"
			json_as_text = FileAccess.get_file_as_string(file)
			pack_json = JSON.parse_string(json_as_text)
			
			if (pack_json.has("uncategorized")):
				pack_count += pack_json["uncategorized"].size()
			if (pack_json.has("subpacks")):
				for subpack in pack_json["subpacks"]:
					if (!global.disabled_packs.has(pack + "/" + subpack["name"])):
						pack_count += subpack["characters"].size()
			if (pack_json.has("multi_subpack_characters")):
				for character in pack_json["multi_subpack_characters"]:
					var included = false
					for subpack in character["subpacks"]:
						if (!global.disabled_packs.has(pack + "/" + subpack)):
							pack_count -= 1
							included = true
					if (!included):
						pack_count -= 1
						
				pack_count += pack_json["multi_subpack_characters"].size()
			
	if pack_count >= global.ROWS*global.COLUMNS:
		get_tree().change_scene_to_file("res://board.tscn")
	else:
		print("Insufficient number of characters for this grid size. (counted " + String.num_int64(pack_count) + ")")
	
