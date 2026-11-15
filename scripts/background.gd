extends Node2D

const Constants = preload("res://scripts/constants.gd")

const LAYERS = [
	{"texture": preload("res://assets/forest_far.png"), "speed": 0.15},
	{"texture": preload("res://assets/forest_mid.png"), "speed": 0.35},
	{"texture": preload("res://assets/forest_near.png"), "speed": 0.6},
]

var cam_top = 0
var score = 0

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _draw():
	var t = clamp(score / 3000.0, 0, 1)
	draw_rect(Rect2(0, cam_top - 20, Constants.WIDTH, 840), Color(0.05, 0.1, 0.08).lerp(Color(0.1, 0.09, 0.2), t))
	var tint = Color.WHITE.lerp(Color(0.75, 0.7, 1.0), t)
	for layer in LAYERS:
		var off = fposmod(-cam_top * layer["speed"], 800.0)
		for i in range(-1, 2):
			draw_texture_rect(layer["texture"], Rect2(0, cam_top + off + i * 800, Constants.WIDTH, 800), false, tint)
