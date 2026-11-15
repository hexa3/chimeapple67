extends Node2D

const Constants = preload("res://scripts/constants.gd")

const SHEETS = [
	preload("res://assets/bat_crimson_sheet_4x.png"),
	preload("res://assets/bat_purple_sheet_4x.png"),
	preload("res://assets/bat_teal_sheet_4x.png"),
]

var dir = 1
var sheet
var anim_time = 0.0
var bob = 0.0

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sheet = SHEETS.pick_random()
	anim_time = randf() * 0.4
	bob = randf() * TAU

func _process(delta):
	anim_time += delta
	bob += delta * 4
	queue_redraw()
	position.x += dir * 60 * delta
	if position.x < 20 or position.x > Constants.WIDTH - 20:
		dir = -dir

func _draw():
	var frame = int(anim_time * 10) % 4
	var size = 128 * 0.625
	draw_texture_rect_region(sheet, Rect2(-size / 2, -size / 2 + sin(bob) * 4, size, size), Rect2(frame * 128, 0, 128, 128))
