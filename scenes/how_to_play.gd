extends Control

func _ready():
	$MainMenu.pressed.connect(return_to_menu)
	$StartGame.pressed.connect(start_game)
	
func return_to_menu():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	
func start_game():
	get_tree().change_scene_to_file("res://scenes/level_1.tscn")	
