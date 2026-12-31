extends Node3D

@onready var chef = $"3D Rat Chef"

var elapsed = 0.0
var original_y = 0.0

func _ready():
	original_y = chef.position.y

func _process(delta):
	elapsed += delta
	chef.position.y = original_y + sin(elapsed * 2.0) * 0.08
