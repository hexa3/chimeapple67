extends Node2D

const Constants = preload("res://scripts/constants.gd")

var dir = 1

func _process(delta):
	position.x += dir * 60 * delta
	if position.x < 20 or position.x > Constants.WIDTH - 20:
		dir = -dir

func _draw():
	draw_circle(Vector2.ZERO, 15, Color.PURPLE)
