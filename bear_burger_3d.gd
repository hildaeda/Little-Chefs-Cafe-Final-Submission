extends Node3D

@onready var burger = $BearBurger

func _ready():
	var original_scale = burger.scale
	burger.scale = Vector3.ZERO

	var tween = create_tween()
	tween.tween_property(
		burger, "scale", original_scale, 0.8
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _process(delta):
	burger.rotate_y(delta * 0.8)
