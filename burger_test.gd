extends Node3D

@onready var burger = $double_cheese_burger_game
@onready var animation = $double_cheese_burger_game/AnimationPlayer

func _ready():
	animation.play("Scene")
	animation.seek(8.75, true)
	animation.pause()

func _process(delta):
	burger.rotate_y(deg_to_rad(45.0) * delta)
