extends Control

func _ready():
	$MenuContainer/StartButton.pressed.connect(start_game)
	$MenuContainer/ExitButton.pressed.connect(exit_game)
	$MenuContainer/CreditsButton.pressed.connect(open_credits)	
	$MenuContainer/HowToPlayButton.pressed.connect(open_how)	

func start_game():
	GlobalClick.play()
	get_tree().change_scene_to_file("res://scenes/level_1.tscn")

func exit_game():
	GlobalClick.play()
	await GlobalClick.finished
	get_tree().quit()

func open_credits():
	GlobalClick.play()
	get_tree().change_scene_to_file("res://scenes/credits.tscn")

func open_how():
	GlobalClick.play()
	get_tree().change_scene_to_file("res://scenes/how_to_play.tscn")
