extends Node2D

var x = 240
var y = 300
var velocity_y = 0

func _ready():
	pass

func _process(delta):
	velocity_y += 1400 * delta
	y += velocity_y * delta
	if y > 700:
		velocity_y = -720
	if Input.is_key_pressed(KEY_LEFT):
		x -= 330 * delta
	if Input.is_key_pressed(KEY_RIGHT):
		x += 330 * delta
	queue_redraw()

func _draw():
	draw_rect(Rect2(0, 0, 480, 800), Color(0.05, 0.1, 0.08))
	draw_circle(Vector2(x, y), 14, Color.RED)
