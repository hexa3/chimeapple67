extends Node2D

const Platform = preload("res://scripts/platform.gd")
const Enemy = preload("res://scripts/enemy.gd")
const Lava = preload("res://scripts/lava.gd")

var platforms = []
var camera
var player
var cam_top = 0
var next_y = 650
var score = 0
var lava
var lives = 3
var state = 0
var high_score = 0
var enemies = []
var invincible_time = 0.0

func _ready():
	camera = Camera2D.new()
	add_child(camera)
	lava = Lava.new()
	add_child(lava)
	player = preload("res://scripts/player.gd").new()
	add_child(player)
	reset()

func reset():
	player.position.x = 240
	player.position.y = 300
	player.velocity_y = 0
	player.old_y = 300
	score = 0
	lives = 3
	invincible_time = 0
	lava.position.y = 900
	cam_top = 0
	platforms.clear()
	enemies.clear()
	add_platform(0, 700, 480, "normal", 0)
	for i in 8:
		make_platform(0, 650 - i * 90)
	next_y = 650 - 8 * 90

func difficulty():
	return clamp(score / 4000.0, 0, 1)

func make_platform(px, py):
	var kind = "normal"
	var direction = 0
	var luck = randf()
	var diff = difficulty()
	var width = randf_range(80, 120 - 40 * diff)
	if luck < 0.1:
		kind = "spring"
	elif luck < 0.18 + 0.17 * diff + 0.1:
		kind = "breaking"
	elif luck < 0.38 + 0.37 * diff + 0.1:
		kind = "moving"
		direction = 70
		if randf() < 0.5:
			direction = -70
	var plat_x = randf_range(0, 480 - width)
	add_platform(plat_x, py, width, kind, direction)
	if score > 300 and kind == "normal" and randf() < 0.15 + 0.15 * diff:
		add_enemy(plat_x + width / 2, py - 60)

func add_platform(px, py, width, kind, direction):
	var p = Platform.new()
	p.position = Vector2(px, py)
	p.width = width
	p.kind = kind
	p.dir = direction
	add_child(p)
	platforms.append(p)

func add_enemy(ex, ey):
	var e = Enemy.new()
	e.position = Vector2(ex, ey)
	add_child(e)
	enemies.append(e)

func _input(event):
	if state == 0:
		if event is InputEventMouseButton and event.pressed:
			state = 1
		if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
			state = 1
	elif state == 2:
		if event is InputEventMouseButton and event.pressed:
			reset()
			state = 1

func _process(delta):
	player.active = state == 1
	if state != 1:
		queue_redraw()
		return
	invincible_time = max(0, invincible_time - delta)
	var old_y = player.old_y
	if player.position.y + 14 > lava.position.y:
		if invincible_time > 0:
			player.position.y = lava.position.y - 16
			player.velocity_y = -900
		else:
			lives -= 1
			if lives <= 0:
				state = 2
				high_score = max(high_score, score)
			player.position.y = lava.position.y - 16
			player.velocity_y = -1350
			lava.position.y = player.position.y + 520
			invincible_time = 1.8
	for p in platforms:
		if player.velocity_y > 0 and old_y <= p.position.y and player.position.y >= p.position.y and player.position.x > p.position.x and player.position.x < p.position.x + p.width:
			player.velocity_y = -720
			if p.kind == "spring":
				player.velocity_y = -1150
			if p.kind == "breaking":
				platforms.erase(p)
				p.queue_free()
				break
	cam_top = min(cam_top, player.position.y - 320)
	camera.position = Vector2(240, cam_top + 400)
	while next_y > cam_top - 400:
		next_y -= randf_range(65, 100 + 70 * difficulty())
		make_platform(0, next_y)
	lava.position.y -= (45 + 40 * difficulty()) * delta
	score = max(score, int((700 - player.position.y) / 10))
	for p in platforms.duplicate():
		if p.position.y > cam_top + 900:
			platforms.erase(p)
			p.queue_free()
	for e in enemies:
		e.position.x += e.dir * 60 * delta
		if e.position.x < 20 or e.position.x > 460:
			e.dir = -e.dir
	for e in enemies.duplicate():
		if e.position.y > cam_top + 900:
			enemies.erase(e)
			e.queue_free()
	for e in enemies:
		if Vector2(player.position.x, player.position.y).distance_to(Vector2(e.position.x, e.position.y)) < 29:
			if player.velocity_y > 100 and player.position.y < e.position.y - 4:
				enemies.erase(e)
				e.queue_free()
				player.velocity_y = -920
				score += 200
				break
			elif invincible_time <= 0:
				lives -= 1
				invincible_time = 1.5
				player.velocity_y = -500
				if lives <= 0:
					state = 2
					high_score = max(high_score, score)
	player.visible = state != 2 and (invincible_time <= 0 or int(Time.get_ticks_msec() / 50) % 2 == 0)
	queue_redraw()

func _draw():
	draw_rect(Rect2(0, cam_top, 480, 800), Color(0.05, 0.1, 0.08))
	draw_string(ThemeDB.fallback_font, Vector2(10, cam_top + 30), str(score) + " m", HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
	draw_string(ThemeDB.fallback_font, Vector2(10, cam_top + 60), "lives: " + str(lives), HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	if state == 0:
		draw_string(ThemeDB.fallback_font, Vector2(90, cam_top + 300), "BOUNCE BACK", HORIZONTAL_ALIGNMENT_LEFT, -1, 40)
		draw_string(ThemeDB.fallback_font, Vector2(110, cam_top + 350), "click or space to start", HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	if state == 2:
		draw_string(ThemeDB.fallback_font, Vector2(110, cam_top + 300), "GAME OVER", HORIZONTAL_ALIGNMENT_LEFT, -1, 40)
		draw_string(ThemeDB.fallback_font, Vector2(150, cam_top + 350), str(score) + " m", HORIZONTAL_ALIGNMENT_LEFT, -1, 30)
		draw_string(ThemeDB.fallback_font, Vector2(150, cam_top + 390), "best " + str(high_score), HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
