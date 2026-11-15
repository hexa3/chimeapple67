extends Node2D

var velocity_y = 0
var old_y = 0
var active = false

func _process(delta):
	if not active:
		return
	velocity_y += 1400 * delta
	old_y = position.y
	position.y += velocity_y * delta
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
