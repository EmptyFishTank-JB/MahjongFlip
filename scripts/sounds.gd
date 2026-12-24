extends Node
## Sound effects, music and vibration. The files come from tools/make_sounds.py
## and tools/make_music.py.

const MUSIC := preload("res://assets/sounds/music.wav")
const FILES := {
	"pick": preload("res://assets/sounds/pick.wav"),
	"flip": preload("res://assets/sounds/flip.wav"),
	"toss": preload("res://assets/sounds/toss.wav"),
	"match": preload("res://assets/sounds/match.wav"),
	"miss": preload("res://assets/sounds/miss.wav"),
	"win": preload("res://assets/sounds/win.wav"),
}

var enabled := true
var vibration := true
var music := false:
	set(value):
		if music != value:
			music = value
			if value:
				_music.play()
			else:
				_music.stop()
var _music := AudioStreamPlayer.new()
var _players: Dictionary = {}


func _init() -> void:
	_music.stream = MUSIC
	_music.volume_db = -12.0
	_music.finished.connect(func() -> void:
		if music:
			_music.play())
	add_child(_music)
	for sound: String in FILES:
		var player := AudioStreamPlayer.new()
		player.stream = FILES[sound]
		player.max_polyphony = 3
		add_child(player)
		_players[sound] = player


func play(sound: String) -> void:
	if enabled:
		_players[sound].play()


## `strength` is 0 to 1. Does nothing on a PC.
func buzz(milliseconds: int, strength: float) -> void:
	if vibration:
		Input.vibrate_handheld(milliseconds, strength)
