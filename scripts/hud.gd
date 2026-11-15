extends CanvasLayer

var score_label
var best_label
var lives_box
var life_icon
var shown_lives = -1
var title_stuff = []
var over_stuff = []
var over_score
var over_best
var over_hint
var msg
var msg_tween
var msg_top = 160

func _ready():
	score_label = make_label("0 m", 16, 8, 224, 30, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	best_label = make_label("BEST 0", 16, 46, 224, 16, Color(0.82, 0.78, 0.68), HORIZONTAL_ALIGNMENT_LEFT)
	lives_box = HBoxContainer.new()
	lives_box.position = Vector2(264, 18)
	lives_box.size = Vector2(200, 22)
	lives_box.alignment = BoxContainer.ALIGNMENT_END
	lives_box.add_theme_constant_override("separation", 4)
	lives_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lives_box)
	life_icon = make_life_icon()
	title_stuff.append(make_dim(0.6))
	title_stuff.append(centered("Chime's Apple", 225, 54, Color(1, 0.82, 0.4)))
	title_stuff.append(centered("Never stop bouncing.", 305, 20, Color.WHITE))
	title_stuff.append(centered("Fall in lava? You BOUNCE BACK higher.", 337, 18, Color(1, 0.62, 0)))
	title_stuff.append(centered("Move: arrows / A D / drag mouse or finger", 420, 18, Color(0.82, 0.78, 0.68)))
	title_stuff.append(centered("Click or press SPACE to start", 492, 24, Color.WHITE))
	over_stuff.append(make_dim(0.65))
	over_stuff.append(centered("YOU RAN OUT OF BOUNCES", 268, 30, Color(0.89, 0.24, 0.2)))
	over_score = centered("", 318, 60, Color.WHITE)
	over_best = centered("", 392, 22, Color(1, 0.82, 0.4))
	over_hint = centered("Bounce back! Click or press SPACE", 478, 22, Color.WHITE)
	over_stuff.append(over_score)
	over_stuff.append(over_best)
	over_stuff.append(over_hint)
	msg = make_label("", 0, msg_top, 480, 40, Color(1, 0.85, 0.2), HORIZONTAL_ALIGNMENT_CENTER)
	msg.modulate.a = 0
	show_title()

func make_label(t, x, y, width, size, color, align):
	var l = Label.new()
	var settings = LabelSettings.new()
	settings.font_size = size
	settings.font_color = color
	settings.shadow_size = 1
	settings.shadow_color = Color(0, 0, 0, 0.5)
	settings.shadow_offset = Vector2(2, 2)
	l.label_settings = settings
	l.text = t
	l.position = Vector2(x, y)
	l.size = Vector2(width, 0)
	l.horizontal_alignment = align
	add_child(l)
	return l

func centered(t, y, size, color):
	return make_label(t, 0, y, 480, size, color, HORIZONTAL_ALIGNMENT_CENTER)

func make_dim(alpha):
	var dim = ColorRect.new()
	dim.color = Color(0, 0, 0, alpha)
	dim.size = Vector2(480, 800)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	return dim

func make_life_icon():
	var grad = Gradient.new()
	grad.offsets = PackedFloat32Array([0, 0.78, 0.8, 0.96, 1])
	var red = Color(0.89, 0.24, 0.2)
	var dark = Color(0.16, 0.12, 0.09)
	grad.colors = PackedColorArray([red, red, dark, dark, Color(0.16, 0.12, 0.09, 0)])
	var tex = GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 22
	tex.height = 22
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1, 0.5)
	return tex

func show_message(t):
	if msg_tween:
		msg_tween.kill()
	msg.text = t
	msg.position.y = msg_top
	msg.modulate.a = 1
	msg_tween = create_tween()
	msg_tween.tween_property(msg, "position:y", msg_top - 28, 1.4)
	msg_tween.parallel().tween_property(msg, "modulate:a", 0.0, 0.5).set_delay(0.9)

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
	over_best.text = "BEST " + str(best) + " m"
	msg.modulate.a = 0
	for l in over_stuff:
		l.visible = true
	over_hint.visible = false
	await get_tree().create_timer(0.5).timeout
	over_hint.visible = true

func set_score(s):
	score_label.text = str(s) + " m"

func set_best(b):
	best_label.text = "BEST " + str(b)

func set_lives(count):
	if count == shown_lives:
		return
	shown_lives = count
	for child in lives_box.get_children():
		child.queue_free()
	for i in count:
		var dot = TextureRect.new()
		dot.texture = life_icon
		lives_box.add_child(dot)
