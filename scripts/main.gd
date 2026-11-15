extends Node2D

var x = 240
var y = 300
var velocity_y = 0
var platforms = []
var camera
var cam_top = 0
var next_y = 650
var score = 0
var lava_y = 900
var lives = 3

func _ready():
	camera = Camera2D.new()
	add_child(camera)
	platforms.append([0, 700, 480])
	for i in 8:
		platforms.append([randf_range(0, 380), 650 - i * 90, 100])
	next_y = 650 - 8 * 90

func _process(delta):
	velocity_y += 1400 * delta
	var old_y = y
	y += velocity_y * delta
	if y + 14 > lava_y:
		lives -= 1
		if lives <= 0:
			get_tree().reload_current_scene()
		y = lava_y - 16
		velocity_y = -1350
		lava_y = y + 520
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
	cam_top = min(cam_top, y - 320)
	camera.position = Vector2(240, cam_top + 400)
	while next_y > cam_top - 400:
		next_y -= randf_range(65, 100)
		platforms.append([randf_range(0, 380), next_y, 100])
	lava_y -= 45 * delta
	score = max(score, int((700 - y) / 10))
	for p in platforms:
		if p[1] > cam_top + 900:
			platforms.erase(p)
	queue_redraw()

func _draw():
	draw_rect(Rect2(0, cam_top, 480, 800), Color(0.05, 0.1, 0.08))
	for p in platforms:
		draw_rect(Rect2(p[0], p[1], p[2], 10), Color.WHITE)
	draw_rect(Rect2(0, lava_y, 480, 1000), Color("e63946"))
	draw_string(ThemeDB.fallback_font, Vector2(10, cam_top + 30), str(score) + " m", HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
	draw_string(ThemeDB.fallback_font, Vector2(10, cam_top + 60), "lives: " + str(lives), HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	draw_circle(Vector2(x, y), 14, Color.RED)
