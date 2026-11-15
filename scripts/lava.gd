extends Node2D

const Constants = preload("res://scripts/constants.gd")

func _draw():
	draw_rect(Rect2(0, 0, Constants.WIDTH, 1000), Color("e63946"))
