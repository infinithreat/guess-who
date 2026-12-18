class_name Cell
extends Control

var character_dict: Dictionary
var file_name
var display_name
var series_name
var series_display_name
var grayscale: bool = false

func fill_info(dict: Dictionary, series_file: String, series_display: String):
	character_dict = dict
	file_name = dict["file_name"]
	display_name = dict["display_name"]
	series_name = series_file
	if (dict.has("pack_display_override")):
		series_display_name = dict["pack_display_override"]
	else:
		series_display_name = series_display
	$CharacterSprite.texture = load("res://character_packs/" + series_name + "/images/" + file_name + ".png")
	grayscale = false
	$Label.text = display_name
	$Label.visible_characters = -1
	$Marker.set_self_modulate(Color(1,1,1,0))
	$Marker.marked = false

func label_off():
	$Label.visible_characters = 0

func label_series():
	$Label.visible_characters = -1
	$Label.text = display_name + " (" + series_display_name + ")"
	
	
func label_unseries():
	$Label.visible_characters = -1
	$Label.text = display_name
