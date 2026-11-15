extends Node2D

const Constants = preload("res://scripts/constants.gd")

func _ready():
	z_index = 1

func _process(delta):
	queue_redraw()

func _draw():
	var points = PackedVector2Array()
	var t = Time.get_ticks_msec() / 1000.0
	for i in 25:
		var x = i * Constants.WIDTH / 24.0
		points.append(Vector2(x, sin(t * 3.0 + i * 0.7) * 6.0))
	points.append(Vector2(Constants.WIDTH, 1000))
	points.append(Vector2(0, 1000))
	draw_colored_polygon(points, Color("e63946"))
