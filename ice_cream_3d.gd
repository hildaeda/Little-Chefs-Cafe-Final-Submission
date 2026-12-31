extends Node3D

@onready var ice_cream = $ice_cream_game

func _process(delta):
	ice_cream.rotate_y(deg_to_rad(45.0) * delta)
