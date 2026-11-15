extends Node2D

const Constants = preload("res://scripts/constants.gd")

const APPLES = [
	preload("res://assets/apple.png"),
	preload("res://assets/apple_rotten_1.png"),
	preload("res://assets/apple_rotten_2.png"),
]

signal landed(platform)

var platforms = []
var velocity_y = 0
var old_y = 0
var active = false
var rot_level = 0:
	set(value):
		rot_level = value
		queue_redraw()

func _process(delta):
	if not active:
		return
	velocity_y += Constants.GRAVITY * delta
	old_y = position.y
	position.y += velocity_y * delta
	for p in platforms:
		if velocity_y > 0 and old_y <= p.position.y and position.y >= p.position.y and position.x > p.position.x and position.x < p.position.x + p.width:
			velocity_y = Constants.BOUNCE
			if p.kind == "spring":
				velocity_y = Constants.SPRING
			landed.emit(p)
			break
	var move = 0.0
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		move -= 1
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		move += 1
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		move = clamp((get_global_mouse_position().x - global_position.x) / 25.0, -1.0, 1.0)
	position.x = fposmod(position.x + move * Constants.MOVE_SPEED * delta, Constants.WIDTH)

func _draw():
	var size = 256 * 0.148
	var rect = Rect2(-size / 2, -size / 2, size, size)
	var apple = APPLES[rot_level]
	draw_texture_rect(apple, rect, false)
	draw_texture_rect(apple, Rect2(rect.position.x - Constants.WIDTH, rect.position.y, size, size), false)
	draw_texture_rect(apple, Rect2(rect.position.x + Constants.WIDTH, rect.position.y, size, size), false)
