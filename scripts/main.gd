extends Node2D

var platforms = []
var camera
var player
var cam_top = 0
var next_y = 650
var score = 0
var lava_y = 900
var lives = 3
var state = 0
var high_score = 0
var enemies = []
var invincible_time = 0.0

func _ready():
	camera = Camera2D.new()
	add_child(camera)
	player = preload("res://scripts/player.gd").new()
	add_child(player)
	reset()

func reset():
	player.position.x = 240
	player.position.y = 300
	player.velocity_y = 0
	score = 0
	lives = 3
	invincible_time = 0
	lava_y = 900
	cam_top = 0
	platforms.clear()
	enemies.clear()
	platforms.append({"x": 0, "y": 700, "w": 480, "kind": "normal", "dir": 0})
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
	platforms.append({"x": plat_x, "y": py, "w": width, "kind": kind, "dir": direction})
	if score > 300 and kind == "normal" and randf() < 0.15 + 0.15 * diff:
		enemies.append({"x": plat_x + width / 2, "y": py - 60, "dir": 1})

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
	if state != 1:
		queue_redraw()
		return
	invincible_time = max(0, invincible_time - delta)
	player.velocity_y += 1400 * delta
	var old_y = player.position.y
	player.position.y += player.velocity_y * delta
	if player.position.y + 14 > lava_y:
		if invincible_time > 0:
			player.position.y = lava_y - 16
			player.velocity_y = -900
		else:
			lives -= 1
			if lives <= 0:
				state = 2
				high_score = max(high_score, score)
			player.position.y = lava_y - 16
			player.velocity_y = -1350
			lava_y = player.position.y + 520
			invincible_time = 1.8
	for p in platforms:
		if player.velocity_y > 0 and old_y <= p["y"] and player.position.y >= p["y"] and player.position.x > p["x"] and player.position.x < p["x"] + p["w"]:
			player.velocity_y = -720
			if p["kind"] == "spring":
				player.velocity_y = -1150
			if p["kind"] == "breaking":
				platforms.erase(p)
				break
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		player.position.x -= 330 * delta
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		player.position.x += 330 * delta
	if player.position.x > 480:
		player.position.x = 0
	if player.position.x < 0:
		player.position.x = 480
	cam_top = min(cam_top, player.position.y - 320)
	camera.position = Vector2(240, cam_top + 400)
	while next_y > cam_top - 400:
		next_y -= randf_range(65, 100 + 70 * difficulty())
		make_platform(0, next_y)
	lava_y -= (45 + 40 * difficulty()) * delta
	score = max(score, int((700 - player.position.y) / 10))
	for p in platforms:
		if p["kind"] == "moving":
			p["x"] += p["dir"] * delta
			if p["x"] < 0 or p["x"] + p["w"] > 480:
				p["dir"] = -p["dir"]
	for p in platforms.duplicate():
		if p["y"] > cam_top + 900:
			platforms.erase(p)
	for e in enemies:
		e["x"] += e["dir"] * 60 * delta
		if e["x"] < 20 or e["x"] > 460:
			e["dir"] = -e["dir"]
	for e in enemies.duplicate():
		if e["y"] > cam_top + 900:
			enemies.erase(e)
	for e in enemies:
		if Vector2(player.position.x, player.position.y).distance_to(Vector2(e["x"], e["y"])) < 29:
			if player.velocity_y > 100 and player.position.y < e["y"] - 4:
				enemies.erase(e)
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
	for p in platforms:
		var col = Color.WHITE
		if p["kind"] == "moving":
			col = Color(0.6, 0.85, 1.0)
		if p["kind"] == "breaking":
			col = Color(1.0, 0.5, 0.5)
		if p["kind"] == "spring":
			col = Color(1.0, 0.9, 0.2)
		draw_rect(Rect2(p["x"], p["y"], p["w"], 10), col)
	for e in enemies:
		draw_circle(Vector2(e["x"], e["y"]), 15, Color.PURPLE)
	draw_rect(Rect2(0, lava_y, 480, 1000), Color("e63946"))
	draw_string(ThemeDB.fallback_font, Vector2(10, cam_top + 30), str(score) + " m", HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
	draw_string(ThemeDB.fallback_font, Vector2(10, cam_top + 60), "lives: " + str(lives), HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	if state == 0:
		draw_string(ThemeDB.fallback_font, Vector2(90, cam_top + 300), "BOUNCE BACK", HORIZONTAL_ALIGNMENT_LEFT, -1, 40)
		draw_string(ThemeDB.fallback_font, Vector2(110, cam_top + 350), "click or space to start", HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	if state == 2:
		draw_string(ThemeDB.fallback_font, Vector2(110, cam_top + 300), "GAME OVER", HORIZONTAL_ALIGNMENT_LEFT, -1, 40)
		draw_string(ThemeDB.fallback_font, Vector2(150, cam_top + 350), str(score) + " m", HORIZONTAL_ALIGNMENT_LEFT, -1, 30)
		draw_string(ThemeDB.fallback_font, Vector2(150, cam_top + 390), "best " + str(high_score), HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
