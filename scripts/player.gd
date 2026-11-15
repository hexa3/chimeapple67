extends Node2D

var velocity_y = 0

func _process(delta):
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		position.x -= 330 * delta
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		position.x += 330 * delta
	if position.x > 480:
		position.x = 0
	if position.x < 0:
		position.x = 480

func _draw():
	draw_circle(Vector2.ZERO, 14, Color.RED)
