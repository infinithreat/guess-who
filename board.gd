extends Node2D

const CELL_SCENE = preload("res://Cell.tscn")
var pack_names: Array[String]
var pack_sizes: Array[int]
var weighted_sizes: Array[float]
var count: int = 0
var weighted_sum: float = 0
var grid_cells: Array[Cell]
var series_state: int = 1
var file
var json_as_text
var pack_json

# Called when the node enters the scene tree for the first time.
func _ready():
	
	# Initial script to get total count + all series counts
	for pack in global.packs:
		if (!global.disabled_packs.has(pack)):
			pack_names.append(pack)
			
			file = "res://character_packs/" + pack + "/pack_description.json"
			json_as_text = FileAccess.get_file_as_string(file)
			print(pack)
			pack_json = JSON.parse_string(json_as_text)
			
			var pack_count: int = 0
			
			if (pack_json.has("uncategorized")):
				pack_count += pack_json["uncategorized"].size()
			if (pack_json.has("subpacks")):
				var enabled = false
				for subpack in pack_json["subpacks"]:
					if (!global.disabled_packs.has(pack + "/" + subpack["name"])):
						enabled = true
						pack_count += subpack["characters"].size()
				if (!enabled && !pack_json.has("uncategorized")):
					pack_names.erase(pack)
					global.disabled_packs.append(pack)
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
			
			if pack_count > 0:
				count += pack_count
				pack_sizes.append(pack_count)
					
				if pack_count == 1:
					weighted_sum += log(2)
					weighted_sizes.append(log(2))
				else:
					weighted_sum += log(pack_count)
					weighted_sizes.append(log(pack_count))
					
			else:
				print("There was an error counting the size of " + pack + 
				". (pack_count returned " + String.num_int64(pack_count) + ")")
				return
			
	if count < global.ROWS*global.COLUMNS:
		print("Insufficient number of characters for this grid size.")
		return
	
	# Generate grid of cells
	for i in range(global.ROWS):
		for j in range(global.COLUMNS):
			var new_cell = CELL_SCENE.instantiate()
			new_cell.position = Vector2(450*(j-global.COLUMNS/2.0)+25,450*(i-global.ROWS/2.0)+25)
			grid_cells.append(new_cell)
			self.add_child(new_cell)
			
	$GoToSelect.position = Vector2(-250, 450*(global.ROWS/2.0)+100)
	
	print(count)
	
	generate_new_board()
						
# Generates a list of characters and updates cells accordingly
func generate_new_board():
	var rng = RandomNumberGenerator.new()
	var rng_output
	var added_characters: Array[String]
	series_state = 1
	var womp: int = 0
	
	for cell in grid_cells:
		var generated = false
				
		while (!generated):
			# Generate a random character
			rng_output = rng.randf_range(0,weighted_sum)
			
			var reject = false
			var temp = rng_output
			for i in range(weighted_sizes.size()):
				
				if temp < weighted_sizes[i]:
					file = "res://character_packs/" + pack_names[i] + "/pack_description.json"
					json_as_text = FileAccess.get_file_as_string(file)
					pack_json = JSON.parse_string(json_as_text)
					
					var range = pack_sizes[i]-1
					
					if (pack_json.has("multi_subpack_characters")):
						for character in pack_json["multi_subpack_characters"]:
							var included = false
							for subpack in character["subpacks"]:
								if (!global.disabled_packs.has(pack_names[i] + "/" + subpack)):
									range += 1
									included = true
							if (!included):
								range += 1
						range -= pack_json["multi_subpack_characters"].size()
					
					var rng_output_2 = rng.randi_range(0,range)
					var temp2 = rng_output_2
					var found = false
					
					if pack_json.has("uncategorized"):
						if temp2 < pack_json["uncategorized"].size():
							cell.fill_info(pack_json["uncategorized"][temp2], pack_names[i], 
							pack_json["pack_display_name"])
							found = true
						else:
							temp2 -= pack_json["uncategorized"].size()
					if pack_json.has("subpacks") && !found:
						for subpack in pack_json["subpacks"]:
							if (!global.disabled_packs.has(pack_names[i] + "/" + subpack["name"])):
								if temp2 < subpack["characters"].size():
									cell.fill_info(subpack["characters"][temp2], pack_names[i], 
									pack_json["pack_display_name"])
									if pack_json.has("multi_subpack_characters"):
										for character in pack_json["multi_subpack_characters"]:
											if character["name"] == cell.display_name:
												var dupes: int = 0
												for character_subpack in character["subpacks"]:
													if (!global.disabled_packs.has(cell.series_name
													+ "/" + character_subpack)):
														dupes += 1
												if !(rng.randi_range(1,dupes) == 1):
													reject = true
									break
								else:
									temp2 -= subpack["characters"].size()
						
					if (added_characters.has(cell.series_name + "/" + cell.display_name) || reject):
						break
					else:
						added_characters.append(cell.series_name + "/" + cell.display_name)
						generated = true
						break
				else:
					temp -= weighted_sizes[i]
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if Input.is_action_just_pressed("Space"):
		if series_state == 0:
			for cell in grid_cells:
				cell.label_unseries()
			series_state = 1
		elif series_state == 1:
			for cell in grid_cells:
				cell.label_series()
			series_state = 2
		else:
			for cell in grid_cells:
				cell.label_off()
			series_state = 0
	if Input.is_action_just_pressed("R"):
		generate_new_board()
