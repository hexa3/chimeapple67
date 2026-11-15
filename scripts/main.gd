extends Node2D

const Constants = preload("res://scripts/constants.gd")
const Background = preload("res://scripts/background.gd")
const Platform = preload("res://scripts/platform.gd")
const Enemy = preload("res://scripts/enemy.gd")
const Hud = preload("res://scripts/hud.gd")
const Lava = preload("res://scripts/lava.gd")
const Sounds = preload("res://scripts/sounds.gd")

var platforms = []
var camera
var background
var player
var cam_top = 0
var next_y = 650
var score = 0
var lava
var hud
var sounds
var lives = 3
var state = 0
var high_score = 0
var enemies = []
var invincible_time = 0.0
var next_life = 1000
var shake = 0.0

func _ready():
	background = Background.new()
	add_child(background)
	camera = Camera2D.new()
	add_child(camera)
	lava = Lava.new()
	add_child(lava)
	player = preload("res://scripts/player.gd").new()
	add_child(player)
	sounds = Sounds.new()
	add_child(sounds)
	hud = Hud.new()
	add_child(hud)
	player.platforms = platforms
	player.landed.connect(on_landed)
	reset()

func reset():
	player.position.x = 240
	player.position.y = 300
	player.velocity_y = 0
	player.old_y = 300
	score = 0
	lives = 3
	invincible_time = 0
	next_life = 1000
	lava.position.y = 900
	cam_top = 0
	for p in platforms:
		p.queue_free()
	for e in enemies:
		e.queue_free()
	platforms.clear()
	enemies.clear()
	add_platform(0, 700, Constants.WIDTH, "normal", 0)
	for i in 8:
		make_platform(650 - i * 90)
	next_y = 650 - 8 * 90
	hud.set_score(0)
	hud.set_best(high_score)
	hud.set_lives(3)

func start_game():
	reset()
	state = 1
	hud.show_playing()
	hud.show_message("BOUNCE!")
	sounds.play("start")

func game_over():
	state = 2
	shake = 12
	high_score = max(high_score, score)
	hud.set_best(high_score)
	hud.show_game_over(score, high_score)
	sounds.play("game_over")

func difficulty():
	return clamp(score / 4000.0, 0, 1)

func make_platform(py):
	var kind = "normal"
	var direction = 0
	var diff = difficulty()
	var width = randf_range(80, 120 - 40 * diff)
	var luck = randf()
	var spring_chance = 0.10
	var breaking_chance = spring_chance + 0.08 + 0.17 * diff
	var moving_chance = breaking_chance + 0.10 + 0.20 * diff
	if luck < spring_chance:
		kind = "spring"
	elif luck < breaking_chance:
		kind = "breaking"
	elif luck < moving_chance:
		kind = "moving"
		direction = 70
		if randf() < 0.5:
			direction = -70
	var plat_x = randf_range(0, Constants.WIDTH - width)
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

func on_landed(p):
	if p.kind == "spring":
		shake = 3
		sounds.play("spring")
	else:
		sounds.play("bounce", 0.06)
	if p.kind == "breaking":
		sounds.play("snap")
		platforms.erase(p)
		p.queue_free()

func _input(event):
	if state == 0:
		if event is InputEventMouseButton and event.pressed:
			start_game()
		if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
			start_game()
	elif state == 2:
		if event is InputEventMouseButton and event.pressed:
			start_game()
		if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
			start_game()

func _process(delta):
	player.active = state == 1
	shake = max(0, shake - delta * 30)
	camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
	background.cam_top = cam_top
	background.score = score
	background.queue_redraw()
	if state != 1:
		return
	invincible_time = max(0, invincible_time - delta)
	check_lava()
	cam_top = min(cam_top, player.position.y - 320)
	camera.position = Vector2(240, cam_top + 400)
	while next_y > cam_top - 400:
		next_y -= randf_range(65, 100 + 70 * difficulty())
		make_platform(next_y)
	lava.position.y -= (45 + 40 * difficulty()) * delta
	lava.position.y = min(lava.position.y, cam_top + Constants.HEIGHT + 120)
	score = max(score, int((700 - player.position.y) / 10))
	if score >= next_life:
		next_life += 1000
		if lives < 5:
			lives += 1
			hud.show_message("+1 LIFE!")
			sounds.play("life")
	remove_old()
	check_enemies()
	hud.set_score(score)
	hud.set_lives(lives)
	player.rot_level = clamp(3 - lives, 0, 2)
	player.visible = state != 2 and (invincible_time <= 0 or int(Time.get_ticks_msec() / 50) % 2 == 0)

func check_lava():
	if player.position.y + Constants.PLAYER_RADIUS > lava.position.y:
		if invincible_time > 0:
			player.position.y = lava.position.y - Constants.PLAYER_RADIUS - 2
			player.velocity_y = -900
			sounds.play("bounce")
		else:
			lives -= 1
			if lives <= 0:
				game_over()
				return
			player.position.y = lava.position.y - Constants.PLAYER_RADIUS - 2
			player.velocity_y = -1350
			lava.position.y = player.position.y + 520
			invincible_time = 1.8
			hud.show_message("BOUNCE BACK!")
			sounds.play("bounce_back")
			shake = 12

func remove_old():
	for p in platforms.duplicate():
		if p.position.y > cam_top + 900:
			platforms.erase(p)
			p.queue_free()
	for e in enemies.duplicate():
		if e.position.y > cam_top + 900:
			enemies.erase(e)
			e.queue_free()

func check_enemies():
	for e in enemies:
		if player.position.distance_to(e.position) < 29:
			if player.velocity_y > 100 and player.position.y < e.position.y - 4:
				enemies.erase(e)
				e.queue_free()
				player.velocity_y = -920
				score += 200
				hud.show_message("STOMP! +200")
				sounds.play("stomp")
				shake = 5
				break
			elif invincible_time <= 0:
				lives -= 1
				invincible_time = 1.5
				player.velocity_y = -500
				hud.show_message("OUCH!")
				shake = 8
				if lives <= 0:
					game_over()
				else:
					sounds.play("hurt")
