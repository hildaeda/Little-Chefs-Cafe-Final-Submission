extends Node3D

@onready var reward = $"MoonRabbit amend"

var elapsed = 0.0
var original_y = 0.0
var original_scale = Vector3.ONE

func _ready():
	original_y = reward.position.y
	original_scale = reward.scale

func play_reward():
	elapsed = 0.0
	reward.scale = original_scale * 0.05

	var tween = create_tween()
	tween.tween_property(
		reward, "scale", original_scale, 0.8
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _process(delta):
	elapsed += delta
	reward.position.y = original_y + sin(elapsed * 2.5) * 0.15
