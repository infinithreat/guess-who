extends Button

var pack_name

func _toggled(toggled_on: bool):
	if toggled_on:
		enable()
	else:
		disable()

func enable():
	global.disabled_packs.erase(pack_name)
	button_pressed = true
	
func disable():
	if (!global.disabled_packs.has(pack_name)):
		global.disabled_packs.append(pack_name)
	button_pressed = false
