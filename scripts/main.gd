extends Node2D

var x = 240
var y = 300
var velocity_y = 0
var platforms = []
var camera

func _ready():
	camera = Camera2D.new()
	add_child(camera)
	platforms.append([0, 700, 480])
	for i in 8:
		platforms.append([randf_range(0, 380), 650 - i * 90, 100])

func _process(delta):
	velocity_y += 1400 * delta
	var old_y = y
	y += velocity_y * delta
	if y > 700:
		velocity_y = -720
	for p in platforms:
		if velocity_y > 0 and old_y <= p[1] and y >= p[1] and x > p[0] and x < p[0] + p[2]:
			velocity_y = -720
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		x -= 330 * delta
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		x += 330 * delta
	if x > 480:
		x = 0
	if x < 0:
		x = 408
	camera.position = Vector2(240, y)
	queue_redraw()

func _draw():
	draw_rect(Rect2(0, camera.position.y - 400, 480, 800), Color(0.05, 0.1, 0.08))
	for p in platforms:
		draw_rect(Rect2(p[0], p[1], p[2], 10), Color.WHITE)
	draw_circle(Vector2(x, y), 14, Color.RED)
