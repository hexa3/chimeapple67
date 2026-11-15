extends Node2D

const Constants = preload("res://scripts/constants.gd")

const BRANCHES = [
	{"texture": preload("res://assets/branch_left_32x32_4x.png"), "region": Rect2(0, 40, 128, 48)},
	{"texture": preload("res://assets/branch_middle_32x32_4x.png"), "region": Rect2(0, 40, 128, 44)},
	{"texture": preload("res://assets/branch_right_32x32_4x.png"), "region": Rect2(0, 40, 128, 48)},
	{"texture": preload("res://assets/branch_left_64x32_4x.png"), "region": Rect2(32, 36, 192, 52)},
	{"texture": preload("res://assets/branch_middle_64x32_4x.png"), "region": Rect2(32, 36, 192, 44)},
	{"texture": preload("res://assets/branch_right_64x32_4x.png"), "region": Rect2(32, 36, 192, 52)},
]

var width = 100
var kind = "normal"
var dir = 0
var branch

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	branch = BRANCHES.pick_random()

func _process(delta):
	if kind == "moving":
		position.x += dir * delta
		if position.x < 0 or position.x + width > Constants.WIDTH:
			dir = -dir

func _draw():
	var col = Color.WHITE
	if kind == "moving":
		col = Color(0.6, 0.85, 1.0)
	if kind == "breaking":
		col = Color(1.0, 0.5, 0.5)
	if kind == "spring":
		col = Color(1.0, 0.9, 0.2)
	if width > 150:
		# the long start platform, repeat the middle piece
		var floor_branch = BRANCHES[1]
		var r = floor_branch["region"]
		var x = 0.0
		while x < width:
			var seg = min(r.size.x * 0.75, width - x)
			draw_texture_rect_region(floor_branch["texture"], Rect2(x, 0, seg, r.size.y * 0.75), Rect2(r.position.x, r.position.y, seg / 0.75, r.size.y), col)
			x += r.size.x * 0.75
	else:
		var region = branch["region"]
		var s = width / region.size.x
		draw_texture_rect_region(branch["texture"], Rect2(0, 0, width, region.size.y * s), region, col)
