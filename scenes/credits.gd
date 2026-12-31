extends Control

func _ready():
	$BackButton.pressed.connect(return_to_menu)

func return_to_menu():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
