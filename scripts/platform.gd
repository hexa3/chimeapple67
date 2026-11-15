extends Node2D

const Constants = preload("res://scripts/constants.gd")

var width = 100
var kind = "normal"
var dir = 0

func _process(delta):
	if kind == "moving":
		position.x += dir * delta
		if position.x < 0 or position.x + width > Constants.WIDTH:
			dir = -dir

func _draw():
	var col = Color.WHITE
	if kind == "moving":
		col = Color(0.6, 0.85, 1.0)
	if kind == "breaking":
		col = Color(1.0, 0.5, 0.5)
	if kind == "spring":
		col = Color(1.0, 0.9, 0.2)
	draw_rect(Rect2(0, 0, width, 10), col)
