extends Node2D

func _ready():
	position.y -= 40
	$AnimationPlayer.play("idle")
