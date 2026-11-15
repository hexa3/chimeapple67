extends Node2D

var x = 240
var y = 300
var velocity_y = 0

func _ready():
	pass

func _process(delta):
	velocity_y += 1400 * delta
	var old_y = y
	y += velocity_y * delta
	if y > 700:
		velocity_y = -720
	if velocity_y > 0 and old_y <= 500 and y >= 500 and x > 100 and x < 200:
		velocity_y = -720
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		x -= 330 * delta
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		x += 330 * delta
	if x > 480:
		x = 0
	if x < 0:
		x = 408
	queue_redraw()

func _draw():
	draw_rect(Rect2(0, 0, 480, 800), Color(0.05, 0.1, 0.08))
	draw_rect(Rect2(100, 500, 100, 10), Color.WHITE)
	draw_circle(Vector2(x, y), 14, Color.RED)
