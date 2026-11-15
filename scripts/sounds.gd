extends Node

const SOUNDS = {
	"bounce": {"stream": preload("res://assets/sounds/bounce.wav"), "volume": -10},
	"spring": {"stream": preload("res://assets/sounds/spring.wav"), "volume": -4},
	"snap": {"stream": preload("res://assets/sounds/snap.wav"), "volume": -4},
	"stomp": {"stream": preload("res://assets/sounds/stomp.wav"), "volume": -4},
	"hurt": {"stream": preload("res://assets/sounds/hurt.wav"), "volume": -4},
	"bounce_back": {"stream": preload("res://assets/sounds/bounce_back.wav"), "volume": -2},
	"game_over": {"stream": preload("res://assets/sounds/game_over.wav"), "volume": -2},
	"life": {"stream": preload("res://assets/sounds/life.wav"), "volume": -4},
	"start": {"stream": preload("res://assets/sounds/start.wav"), "volume": -4},
}

var players = {}

func _ready():
	for sound_name in SOUNDS:
		var p = AudioStreamPlayer.new()
		p.stream = SOUNDS[sound_name]["stream"]
		p.volume_db = SOUNDS[sound_name]["volume"]
		add_child(p)
		players[sound_name] = p

func play(sound_name, pitch_variation = 0.0):
	var p = players.get(sound_name)
	if p == null:
		return
	p.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	p.play()
