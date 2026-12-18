extends TextureRect

var marked: bool = false

func _ready(): 
	set_self_modulate(Color(1,1,1,0))

func _gui_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if marked:
				set_self_modulate(Color(1,1,1,0))
			else:
				set_self_modulate(Color(1,0,0,0.5))
			marked = !marked
