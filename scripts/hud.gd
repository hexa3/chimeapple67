extends CanvasLayer

var score_label
var lives_label

func _ready():
	score_label = Label.new()
	score_label.position = Vector2(10, 8)
	score_label.add_theme_font_size_override("font_size", 24)
	add_child(score_label)
	lives_label = Label.new()
	lives_label.position = Vector2(10, 40)
	lives_label.add_theme_font_size_override("font_size", 20)
	add_child(lives_label)

func set_score(s):
	score_label.text = str(s) + " m"

func set_lives(l):
	lives_label.text = "lives: " + str(l)
