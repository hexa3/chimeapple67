extends CanvasLayer

var score_label
var lives_label
var title_stuff = []
var over_stuff = []
var over_score
var over_best
var msg

func _ready():
	score_label = Label.new()
	score_label.position = Vector2(10, 8)
	score_label.add_theme_font_size_override("font_size", 24)
	add_child(score_label)
	lives_label = Label.new()
	lives_label.position = Vector2(10, 40)
	lives_label.add_theme_font_size_override("font_size", 20)
	add_child(lives_label)
	title_stuff.append(big_label("BOUNCE BACK", 280, 44))
	title_stuff.append(big_label("click or space to start", 350, 20))
	over_stuff.append(big_label("GAME OVER", 280, 44))
	over_score = big_label("", 350, 30)
	over_best = big_label("", 395, 20)
	over_stuff.append(over_score)
	over_stuff.append(over_best)
	over_stuff.append(big_label("click or space to play again", 440, 18))
	msg = big_label("", 150, 28)
	msg.modulate.a = 0
	show_title()

func show_message(t):
	msg.text = t
	msg.position.y = 150
	msg.modulate.a = 1
	var tw = create_tween()
	tw.tween_property(msg, "position:y", 122, 1.4)
	tw.parallel().tween_property(msg, "modulate:a", 0.0, 0.5).set_delay(0.9)

func big_label(t, y, size):
	var l = Label.new()
	l.text = t
	l.position = Vector2(0, y)
	l.size = Vector2(480, 60)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	add_child(l)
	return l

func show_title():
	for l in title_stuff:
		l.visible = true
	for l in over_stuff:
		l.visible = false

func show_playing():
	for l in title_stuff:
		l.visible = false
	for l in over_stuff:
		l.visible = false

func show_game_over(s, best):
	over_score.text = str(s) + " m"
	over_best.text = "best " + str(best)
	for l in over_stuff:
		l.visible = true

func set_score(s):
	score_label.text = str(s) + " m"

func set_lives(l):
	lives_label.text = "lives: " + str(l)
