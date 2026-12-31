extends Control

func _ready():
	$MainMenuButton.pressed.connect(return_to_menu)

func return_to_menu():
	GlobalClick.play()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
