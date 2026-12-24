extends Node
## Plays the short sound effects. tools/make_sounds.py creates the files.

const FILES := {
	"pick": preload("res://assets/sounds/pick.wav"),
	"flip": preload("res://assets/sounds/flip.wav"),
	"toss": preload("res://assets/sounds/toss.wav"),
	"match": preload("res://assets/sounds/match.wav"),
	"miss": preload("res://assets/sounds/miss.wav"),
	"win": preload("res://assets/sounds/win.wav"),
}

var enabled := true
var _players: Dictionary = {}


func _init() -> void:
	for sound: String in FILES:
		var player := AudioStreamPlayer.new()
		player.stream = FILES[sound]
		player.max_polyphony = 3
		add_child(player)
		_players[sound] = player


func play(sound: String) -> void:
	if enabled:
		_players[sound].play()
