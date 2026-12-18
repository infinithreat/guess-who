extends VBoxContainer

const CHECKBOX_SCENE = preload("res://enable_disable_checkbox.tscn")

# Called when the node enters the scene tree for the first time.\
func _ready() -> void:
	var file
	var json_as_text
	var pack_json
	
	for pack in global.packs:
		
		
		file = "res://character_packs/" + pack + "/pack_description.json"
		json_as_text = FileAccess.get_file_as_string(file)
		pack_json = JSON.parse_string(json_as_text)
		
		var new_box = CHECKBOX_SCENE.instantiate()
		new_box.get_node("CheckBox").pack_name = pack
		var pack_count: int = 0
		
		if (pack_json.has("uncategorized")):
			pack_count += pack_json["uncategorized"].size()
		if (pack_json.has("subpacks")):
			for subpack in pack_json["subpacks"]:
				pack_count += subpack["characters"].size()
		if (pack_json.has("multi_subpack_characters")):
			for character in pack_json["multi_subpack_characters"]:
				for subpack in character["subpacks"]:
					pack_count -= 1
						
			pack_count += pack_json["multi_subpack_characters"].size()
				
		if (pack_count == 1):
			new_box.get_node("CheckBox").text = (pack_json["pack_display_name"] + ": " + 
			"1 Character")
		else:
			new_box.get_node("CheckBox").text = (pack_json["pack_display_name"] + ": " + 
			String.num_int64(pack_count) + " Characters")
		if (global.disabled_packs.has(pack)):
			new_box.get_node("CheckBox").button_pressed = false
		else:
			new_box.get_node("CheckBox").button_pressed = true
		
		self.add_child(new_box)
		new_box.get_node("CheckBox").add_to_group("checkboxes")
		
		if (pack_json.has("subpacks")):
			var temp = MarginContainer.new()
			var temp2 = VBoxContainer.new()
			temp2.add_theme_constant_override("separation", 12)
			temp.add_theme_constant_override("margin_left",50)
			self.add_child(temp)
			temp.add_child(temp2)
			for subpack in pack_json["subpacks"]:
				new_box = CHECKBOX_SCENE.instantiate()
				new_box.get_node("CheckBox").pack_name = pack + "/" + subpack["name"]
				var subpack_count = subpack["characters"].size()
				if (subpack_count == 1):
					new_box.get_node("CheckBox").text = (subpack["name"] + ": " + 
					"1 Character")
				else:
					new_box.get_node("CheckBox").text = (subpack["name"] + ": " + 
					String.num_int64(subpack_count) + " Characters")
				if (global.disabled_packs.has(pack + "/" + subpack["name"])):
					new_box.get_node("CheckBox").button_pressed = false
				else:
					new_box.get_node("CheckBox").button_pressed = true
				temp2.add_child(new_box)
				new_box.get_node("CheckBox").add_to_group("checkboxes")
		
		
	
