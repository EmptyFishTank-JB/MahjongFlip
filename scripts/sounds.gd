extends Node
## Sound effects, music and vibration. The files come from tools/make_sounds.py
## and tools/make_music.py.

## Each track loops seamlessly. The volumes even out how loud they are.
const TRACKS := {
	"Garden": [preload("res://assets/sounds/music_garden.wav"), 0.25],
	"Rain": [preload("res://assets/sounds/music_rain.wav"), 0.18],
	"Lantern": [preload("res://assets/sounds/music_lantern.wav"), 0.13],
}
const TRACK_SECONDS := 180.0  # before fading into the next one
const FADE_SECONDS := 6.0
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
		music = value
		_choose_track()
var track := "":  # empty plays them all in turn
	set(value):
		track = value
		_choose_track()
var playing := ""  # the current track's name
var _decks: Array[AudioStreamPlayer] = [AudioStreamPlayer.new(), AudioStreamPlayer.new()]
var _fades: Array[Tween] = [null, null]
var _deck := 0
var _played := 0.0
var _players: Dictionary = {}


func _init() -> void:
	for deck in _decks:
		add_child(deck)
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


func _process(delta: float) -> void:
	if playing == "" or track != "":
		return
	_played += delta
	if _played >= TRACK_SECONDS:
		var names := TRACKS.keys()
		_fade_to(names[(names.find(playing) + 1) % names.size()], FADE_SECONDS)


func _choose_track() -> void:
	var wanted := ""
	if music:
		wanted = track if track in TRACKS else playing
		if wanted == "":
			wanted = TRACKS.keys()[0]
	if wanted != playing:
		_fade_to(wanted, 1.0)


## Fades the current track out while `next` fades in. Empty means silence.
func _fade_to(next: String, seconds: float) -> void:
	var old := _deck
	_fade(old, 0.0, seconds).tween_callback(_decks[old].stop)
	playing = next
	_played = 0.0
	if next == "":
		return
	_deck = 1 - _deck
	_decks[_deck].stream = TRACKS[next][0]
	_decks[_deck].volume_linear = 0.0
	_decks[_deck].play()
	_fade(_deck, TRACKS[next][1], seconds)


func _fade(deck: int, volume: float, seconds: float) -> Tween:
	if _fades[deck]:
		_fades[deck].kill()
	_fades[deck] = create_tween()
	_fades[deck].tween_property(_decks[deck], "volume_linear", volume, seconds)
	return _fades[deck]
