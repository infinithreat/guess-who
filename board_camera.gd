extends Camera2D

const ZOOM_INCREMENT = 1.05
const ZOOM_MIN = 0.05
const ZOOM_MAX = 10.0	

var zoom_level := 1.0


func _input(_event:InputEvent) -> void:
	if _event is InputEventMouseButton:
		match _event.button_index:
			MOUSE_BUTTON_RIGHT:
					get_tree().get_root().set_input_as_handled()
			MOUSE_BUTTON_WHEEL_UP:
				if Input.is_key_pressed(KEY_SHIFT):
					zoom_level = clamp(zoom_level * pow(ZOOM_INCREMENT,1.0/4), ZOOM_MIN, ZOOM_MAX)
				else:
					zoom_level = clamp(zoom_level * ZOOM_INCREMENT, ZOOM_MIN, ZOOM_MAX)
				zoom = zoom_level * Vector2.ONE
				get_tree().get_root().set_input_as_handled()
			MOUSE_BUTTON_WHEEL_DOWN:
				if Input.is_key_pressed(KEY_SHIFT):
					zoom_level = clamp(zoom_level / pow(ZOOM_INCREMENT,1.0/4), ZOOM_MIN, ZOOM_MAX)
				else:
					zoom_level = clamp(zoom_level / ZOOM_INCREMENT, ZOOM_MIN, ZOOM_MAX)
				zoom = zoom_level * Vector2.ONE
				get_tree().get_root().set_input_as_handled()
	elif _event is InputEventMouseMotion:
		get_tree().get_root().set_input_as_handled()
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			global_position -= _event.relative / zoom_level
	if Input.is_action_just_pressed("C"):
		global_position = Vector2(0,0)
