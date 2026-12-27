extends Control
## Screens, turn flow and saving.

const Rules := preload("res://scripts/game_rules.gd")
const Layout := preload("res://scripts/tile_layout.gd")
const Board := preload("res://scripts/board.gd")
const Collection := preload("res://scripts/collection.gd")
const PickDisplay := preload("res://scripts/pick_display.gd")
const Tile := preload("res://scripts/tile_3d.gd")
const Stage := preload("res://scripts/tile_stage.gd")
const Scores := preload("res://scripts/scores.gd")
const Sounds := preload("res://scripts/sounds.gd")
const Store := preload("res://scripts/store.gd")
const Tally := preload("res://scripts/tally.gd")
const Looks := preload("res://scripts/looks.gd")
const Trim := preload("res://scripts/mat_trim.gd")
const BRUSH: FontFile = preload("res://assets/table/letters_brush.ttf")
const CLEAR: FontFile = preload("res://assets/table/letters_clear.ttf")
const Ads := preload("res://scripts/ads.gd")
const Table := preload("res://scripts/table.gd")
const Flourish := preload("res://scripts/flourish.gd")
const Decor := preload("res://scripts/decor.gd")
const Intro := preload("res://scripts/intro.gd")
const HOLIDAYS := {"Automatic": "auto", "Off": "", "Christmas": "christmas", "Halloween": "halloween"}
const GOLD := Color("d9a94e")
const CHINESE_NAME := preload("res://assets/table/name.png")
const MISS_SECONDS := 1.8  # how long everyone gets to memorise a miss
const MATCH_SECONDS := 0.8
const FLIP_BACK_SECONDS := 0.5  # until missed tiles lie still again
const BACKGROUND_COLORS := {
	"Forest": Color("0f1f1c"), "Black": Color("050606"), "Midnight": Color("0e1730"),
	"Plum": Color("25142d"), "Cocoa": Color("261a13"), "Graphite": Color("2c2f33"),
}
const CLOCKS := {"Off": 0, "Count up": -1, "5 min": 300, "10 min": 600}
const COLORS: Array[Color] = [Color("4aa3ff"), Color("ff6b5e"), Color("5fd38a"), Color("ffc845")]
const DIMMED := 0.75  # how dark it gets behind a pop-up
const DIMMED_SETTINGS := 0.375  # lighter, to see the choices on the table behind
const SINK := 14.0  # how far a menu tile goes down when pressed
const LETTER_ROOM := 64.0  # the height of a menu tile's lettering, whatever the font
const HELP := """Find all the pairs.

On your turn, pick 2 tiles. Each can be a face-down tile, which flips over, or one that is already face-up.

Picks are final. You can't change your mind, even if you spot a better match.

Match: you keep the pair.
No match: tiles you flipped go face-down again. Tiles that were already face-up stay up.

Either way, your turn is over.

Any flower matches any flower, and any season matches any season.

Pinch to zoom, drag to move around. Swipe a collection to see more of it."""

const CREDITS := """Mahjong Flip
A game by EmptyFishTank

Made with Godot Engine
Copyright 2014-present Godot Engine contributors
Copyright 2007-2014 Juan Linietsky, Ariel Manzur

Lettering
Yuji Boku, by The Yuji Project Authors
LXGW WenKai TC, by The LXGW WenKai Project Authors
Open Sans, by The Open Sans Project Authors

On Android, also AndroidX libraries, by The Android Open Source Project, under the Apache License 2.0

Thank you for playing!"""

var save_path := "user://game.save"
var stats_path := "user://stats.cfg"
var rules := Rules.new()
var spots: Array[Vector3] = []
var _game_id := 0  # goes up when a game is left, so its pending timers do nothing
var _resolving := false
var _matched: Array = []  # a solo pair still on show while the next turn is open
var _stat_clock := 0  # 0 off, -1 counting up, otherwise seconds allowed
var _clock_second := -1

var _table := Table.new()
var _chinese := TextureRect.new()
var _flourish := Flourish.new()
var _intro: Intro  # the studio's logo, only while the app opens
var _margin := MarginContainer.new()
var _menu_area := MarginContainer.new()  # leaves room for the ad
var _menu := VBoxContainer.new()
var _title := BoxContainer.new()
var _title_gap := Control.new()
var _menu_buttons := GridContainer.new()
var _game := Control.new()  # parts are placed by _arrange()
var _info := VBoxContainer.new()
var _collections := GridContainer.new()
var _display := PickDisplay.new()
var _sounds := Sounds.new()
var _ads := Ads.new()
var _board := Board.new()
var _status := Label.new()
var _picked := Label.new()
var _chips := HBoxContainer.new()
var _continue := _button("Continue game", continue_game)
var _help := _button("How to play", _show_help)
var _remove_ads := _button("Remove ads", _show_shop)
var _store := Store.new()
var _restoring := false  # the player asked, so "nothing found" needs saying
var _in_shop := false  # the "remove ads" pop-up is open
var _overlay := ColorRect.new()
var _card := PanelContainer.new()
var _card_column := VBoxContainer.new()
var _overlay_title := Label.new()
var _overlay_text := Label.new()
var _overlay_center := CenterContainer.new()
var _overlay_top := 0.0
var _was_wide := false
var _again := Callable()  # shows the open end-of-game screen again, after turning the phone
var _preview_scale := 1.0
var _preview := Board.new()  # how the chosen looks turn out
var _overlay_rows := GridContainer.new()  # settings and game setup
var _overlay_buttons := GridContainer.new()


func _ready() -> void:
	add_child(_sounds)
	Ads.removed = _stat("store", "no_ads", false)
	_update_old_stats()
	_apply_settings()
	_build_ui()
	_board.tile_tapped.connect(_on_tile_tapped)
	get_viewport().size_changed.connect(_on_screen_changed)
	_on_screen_changed()
	show_menu()
	_open()
	_store.checked.connect(_on_store_checked)
	_store.priced.connect(func() -> void:
		if _in_shop:
			_show_shop())
	_store.failed.connect(_on_store_failed)
	_store.refresh()


## The studio's tile turns over, then makes way for the menu.
func _open() -> void:
	_ads.held = true
	_intro = Intro.new()
	_intro.flipped.connect(_sounds.play.bind("flip"))
	_intro.finished.connect(func() -> void:
		_intro = null
		_ads.held = false)
	_intro.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_intro)


func _process(delta: float) -> void:
	_dodge_keyboard()
	if not _game.visible or _overlay.visible or _resolving or _board.is_tossing() or rules.is_over():
		return
	var forfeited: Array[int] = rules.flipped.duplicate()
	var picked: Array[int] = rules.picks.duplicate()
	var player := rules.current
	if rules.tick(minf(delta, 0.25)):
		_out_of_time(player, picked, forfeited)
	elif _stat_clock != 0 and int(rules.used[player]) != _clock_second:
		_clock_second = int(rules.used[player])
		_refresh_chips()


func _out_of_time(player: int, picked: Array[int], flipped: Array[int]) -> void:
	for tile in picked:
		_board.tiles[tile].marked = false
		if tile in flipped:
			_board.tiles[tile].flip_to(false)
	_sounds.play("miss")
	_sounds.buzz(250, 0.8)
	if rules.is_over():
		_finish_game()
		_refresh()
		return
	_save()
	_refresh()
	_set_status("%s is out of time" % _player_name(player), player)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and _game.visible and not rules.is_over():
		_save()
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _intro:
			_intro.skip()
		elif _overlay.visible and not rules.is_over():
			_overlay.hide()
		elif _game.visible:
			show_menu()
		else:
			get_tree().quit()


# --- Turn flow ---

func new_game(players: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	rules.start(players, rng, _stat("game", "half", false), maxf(_stat("game", "clock", 0), 0.0))
	spots = Layout.generate(rules.kinds.size(), rng)
	_enter_game(true)
	_sounds.play("toss")
	_save()


func continue_game() -> void:
	if not _load():
		show_menu()
		return
	_enter_game(false)
	for tile in rules.picks:
		_board.tiles[tile].marked = true
	if rules.turn_complete():
		_finish_turn()


func _enter_game(toss: bool) -> void:
	_stat_clock = -1 if _stat("game", "clock", 0) == -1 and rules.limit == 0.0 else int(rules.limit)
	_game_id += 1
	_resolving = false
	_matched = []
	_overlay.hide()
	_menu.hide()
	_game.show()
	_scatter()
	_flourish.clear()
	_build_collections()
	_display.show_kinds([])
	_display.apply_style()
	_board.setup(rules.kinds, rules.face_up, rules.claimed_by, spots, toss)
	_refresh()


func _on_tile_tapped(index: int) -> void:
	if _resolving or not rules.pick(index):
		return
	_matched = []
	_board.tiles[index].marked = true
	if index in rules.flipped:
		_board.tiles[index].flip_to(true)
		_sounds.play("flip")
	else:
		_sounds.play("pick")
	_sounds.buzz(25, 0.4)
	_save()
	_refresh()
	if rules.turn_complete():
		_finish_turn()


func _finish_turn() -> void:
	_resolving = true
	var game := _game_id
	var matched := rules.is_match()
	var picked := rules.picks.duplicate()
	var flipped := rules.flipped.duplicate()
	get_tree().create_timer(0.35).timeout.connect(func() -> void:  # after the flip lands
		if game == _game_id:
			_sounds.play("match" if matched else "miss")
			if matched:
				_sounds.buzz(120, 0.9)
				for tile: int in picked:
					_flourish.sparkle(_board.get_global_transform() * _board.screen_of(tile)))
	if matched and rules.player_count == 1 and rules.pairs_claimed() + 1 < rules.pair_count():
		_finish_quickly(picked)
		return
	_set_status("Match!" if matched else "No match", rules.current)
	await get_tree().create_timer(MATCH_SECONDS if matched else MISS_SECONDS).timeout
	if game != _game_id:
		return
	rules.resolve()
	for tile in picked:
		_board.tiles[tile].marked = false
		if matched:
			_board.claim(tile)
		elif tile in flipped:
			_board.tiles[tile].flip_to(false)
	if not matched and not flipped.is_empty():
		_sounds.play("flip")
	if not matched and rules.player_count == 1:
		_save()
		await get_tree().create_timer(FLIP_BACK_SECONDS).timeout
		if game != _game_id:
			return
	_resolving = false
	if rules.is_over():
		_finish_game()
	else:
		_save()
	_refresh()


## Playing alone, a match opens the next turn at once. The pair is claimed straight
## away, but stays on show for a moment while the player carries on.
func _finish_quickly(pair: Array) -> void:
	var game := _game_id
	rules.resolve()
	_resolving = false
	_matched = pair
	_save()
	_refresh()
	_set_status("Match!", 0)
	await get_tree().create_timer(MATCH_SECONDS).timeout
	if game != _game_id:
		return
	for tile: int in pair:
		if _board.tiles.has(tile):
			_board.tiles[tile].marked = false
			_board.claim(tile)
	if _matched == pair:  # nothing picked since
		_matched = []
		_refresh()


func _finish_game() -> void:
	if rules.is_cleared():
		_sounds.play("win")
		_flourish.shower()
		_sounds.buzz(400, 1.0)
	DirAccess.remove_absolute(save_path)
	var place := -1
	if rules.player_count == 1 and rules.is_cleared():
		var board := _solo_scores(_is_half())
		place = Scores.add(board, rules.turns, Scores.today(), rules.used[0], _stat("solo", "name", ""))
		_set_stat("solo", "scores_half" if _is_half() else "scores", board)
	_show_result(place)


## `place` is this game's place on the solo scoreboard, or -1.
func _show_result(place: int) -> void:
	var title := ""
	var text := ""
	var buttons := [["Play again", new_game.bind(rules.player_count)], ["Menu", show_menu]]
	if rules.player_count == 1:
		if rules.is_cleared():
			title = "New best!" if place == 0 else "All clear!"
			text = "You found all %d pairs in %d turns." % [rules.pair_count(), rules.turns]
			if place > 0:
				text += " That's number %d on your scoreboard." % (place + 1)
		else:
			title = "Time's up!"
			text = "You found %d of %d pairs." % [rules.scores[0], rules.pair_count()]
		buttons.insert(1, ["Scoreboard", _show_result_scores.bind(place)])
	else:
		var names: Array[String] = []
		for p in rules.winners():
			names.append(_player_name(p))
		title = names[0] + " wins!" if names.size() == 1 else "It's a tie!"
		if names.size() > 1:
			text = " and ".join(names) + " share first place."
	_show_overlay(title, text, buttons, _show_result.bind(place))
	_add_stats()
	if place >= 0:
		_add_score_name(place)


## Whose result this is on the solo scoreboard. The last name used is filled in.
func _add_score_name(place: int) -> void:
	var half := _is_half()
	var row := _settings_row("Your name")
	row.add_child(_name_box(_solo_scores(half)[place].get("name", ""), func(text: String) -> void:
		var board := _solo_scores(half)
		board[place].name = text
		_set_stat("solo", "scores_half" if half else "scores", board)
		_set_stat("solo", "name", text)))


func _show_result_scores(place: int) -> void:
	_show_board(_is_half(), [["Back", _show_result.bind(place)]], _show_result_scores.bind(place), place)


## A table with one column per player. In landscape it's split in two, side by side.
func _add_stats() -> void:
	var table := _stats_table()
	var players := range(rules.player_count)
	if rules.player_count > 1:
		_add_stat_row(table, "", players.map(_player_name if rules.player_count == 2 else _short_name))
		_add_stat_row(table, "Pairs", rules.scores)
	if not rules.stats.is_empty():  # a game begun before stats were kept
		var stats := rules.stats
		_add_stat_row(table, "Turns", players.map(rules.turns_taken))
		_add_stat_row(table, "Wrong matches", stats.map(func(s: Dictionary) -> int: return s.misses))
		_add_stat_row(table, "Success rate", players.map(func(p: int) -> String:
			return "%d%%" % roundi(100.0 * rules.scores[p] / rules.turns_taken(p)) if rules.turns_taken(p) > 0 else "-"))
		_add_stat_row(table, "Best streak", stats.map(func(s: Dictionary) -> int: return s.best_streak))
		_add_stat_row(table, "Missed chances", stats.map(func(s: Dictionary) -> int: return s.chances))
		if _is_landscape():
			table = _stats_table()
			if rules.player_count > 1:
				_add_stat_row(table, "", players.map(_player_name if rules.player_count == 2 else _short_name))
		_add_stat_row(table, "Tiles flipped", stats.map(func(s: Dictionary) -> int: return s.flips))
		_add_stat_row(table, "First flip", stats.map(func(s: Dictionary) -> String: return _turn_text(s.first_flip)))
		_add_stat_row(table, "First match", stats.map(func(s: Dictionary) -> String: return _turn_text(s.first_match)))
		_add_stat_row(table, "Between matches", players.map(func(p: int) -> String: return _seconds_text(rules.match_gap(p))))
		_add_stat_row(table, "Time per turn", players.map(func(p: int) -> String:
			return _seconds_text(rules.used[p] / rules.turns_taken(p) if rules.turns_taken(p) > 0 else -1.0)))
	_add_stat_row(table, "Total time", rules.used.map(Scores.clock))


func _stats_table() -> GridContainer:
	var table := GridContainer.new()
	table.columns = rules.player_count + 1
	table.size_flags_horizontal = SIZE_EXPAND_FILL
	table.add_theme_constant_override("h_separation", 12)
	table.add_theme_constant_override("v_separation", 4)
	_overlay_rows.add_child(table)
	table.size_flags_vertical = SIZE_SHRINK_BEGIN
	return table


func _add_stat_row(table: GridContainer, title: String, values: Array) -> void:
	var name_label := Label.new()
	name_label.text = title
	name_label.add_theme_font_size_override("font_size", 32)
	name_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.75))
	table.add_child(name_label)
	for p in values.size():
		var label := Label.new()
		label.text = str(values[p])
		label.size_flags_horizontal = SIZE_EXPAND_FILL
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.add_theme_font_size_override("font_size", 32)
		label.add_theme_color_override("font_color", COLORS[p] if rules.player_count > 1 else Color.WHITE)
		table.add_child(label)


func _turn_text(turn: int) -> String:
	return "Turn %d" % turn if turn > 0 else "-"


func _seconds_text(seconds: float) -> String:
	if seconds < 0.0:
		return "-"
	return "%.1fs" % seconds if seconds < 60.0 else Scores.clock(seconds)


func _is_half() -> bool:
	return rules.kinds.size() < 144


func _solo_scores(half: bool) -> Array:
	var board: Array = _stat("solo", "scores_half" if half else "scores", [])
	if half:
		return board
	var old_best: int = _stat("solo", "best_turns", 0)  # all that versions before 0.3 kept
	if board.is_empty() and old_best > 0:
		Scores.add(board, old_best, "")
	return board


func _best_solo() -> int:
	var board := _solo_scores(_is_half())
	return board[0].turns if not board.is_empty() else 0


func _stat(section: String, key: String, fallback: Variant) -> Variant:
	var stats := ConfigFile.new()
	stats.load(stats_path)
	return stats.get_value(section, key, fallback)


func _set_stat(section: String, key: String, value: Variant) -> void:
	var stats := ConfigFile.new()
	stats.load(stats_path)
	stats.set_value(section, key, value)
	stats.save(stats_path)


func _show_scores(half := false) -> void:
	_show_board(half, [
		["Show %d tiles" % (144 if half else 72), _show_scores.bind(not half)],
		["Close", _overlay.hide],
	], _show_scores.bind(half))


## The solo scoreboard, with the newest result (if any) picked out in gold.
func _show_board(half: bool, buttons: Array, again: Callable, newest := -1) -> void:
	var rows := Scores.as_rows(_solo_scores(half))
	_show_overlay("Solo best: %d tiles" % (72 if half else 144), "No finished solo games yet." if rows.is_empty() else "", buttons, again)
	if rows.is_empty():
		return
	var table := GridContainer.new()
	table.columns = 5
	table.size_flags_horizontal = SIZE_EXPAND_FILL
	table.add_theme_constant_override("h_separation", 24)
	table.add_theme_constant_override("v_separation", 6)
	_overlay_rows.columns = 1
	_overlay_rows.add_child(table)
	for i in rows.size():
		for column in 5:
			var label := Label.new()
			label.text = rows[i][column]
			label.add_theme_font_size_override("font_size", 34)
			label.add_theme_color_override("font_color", Color("ffd23f") if i == newest else Color.WHITE)
			if column == 1:  # names take whatever room is left
				label.size_flags_horizontal = SIZE_EXPAND_FILL
				label.clip_text = true
				label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			elif column != 0:
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			table.add_child(label)


# --- Settings ---

func _apply_settings() -> void:
	Stage.flat = _stat("look", "flat", false)
	Looks.dress(Tile, _back(), Looks.body_for(_faces(), _body()))
	_sounds.enabled = _stat("sound", "effects", true)
	_sounds.vibration = _stat("sound", "vibration", true)
	Tile.set_faces(_faces(), clampi(_stat("look", "wear", 0), 0, 2))
	_sounds.track = _stat("sound", "track", "")
	_sounds.music = _stat("sound", "music", false)
	_board.foam_color = Looks.MATS.get(_stat("look", "board", ""), Looks.MATS.Linen)
	Board.fabric = _known(Looks.FABRICS, _stat("look", "fabric", ""), "")
	Trim.style = _known(Trim.BORDERS, _stat("look", "border", ""), "")
	Trim.stitching = _known(Trim.STITCHES, _stat("look", "stitching", "simple"), "simple")
	var background: Color = BACKGROUND_COLORS.get(_stat("look", "background", ""), BACKGROUND_COLORS.Forest)
	RenderingServer.set_default_clear_color(background)
	Table.style = _stat("look", "table", "wood")
	Flourish.season = _stat("look", "season", "")
	_flourish.burst = _burst()
	var holiday: String = _known(HOLIDAYS, _stat("look", "holiday", "auto"), "auto")
	Decor.holiday = Decor.on(Time.get_date_dict_from_system()) if holiday == "auto" else holiday
	Tile.highlight = maxi(0, Looks.HIGHLIGHTS.find(_stat("look", "highlight", "Gold")))
	_table.apply_style(background)
	Tally.faces = _faces()
	_style_buttons()
	_card.queue_redraw()
	for label: Label in [_status, _picked]:  # readable on wood grain
		label.add_theme_constant_override("outline_size", 14 if Table.style != "" else 0)
		label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	_scatter()
	if theme != null:  # already built
		_arrange()
		_place_ad()


func _show_settings() -> void:
	_show_overlay("Settings", "", [["Tiles", _show_tiles], ["Mat", _show_mat], ["Effects", _show_effects], ["Sound & music", _show_sound_settings], ["Done", _overlay.hide]])
	_overlay.color.a = DIMMED_SETTINGS
	_add_choice("View", "look", "flat", {"3D": false, "Flat": true}, false)
	_add_choice("Table", "look", "table", {"Plain": "", "Wood": "wood", "Felt": "felt"}, "wood")
	_add_choice("Season", "look", "season", {"None": "", "Spring": "spring", "Summer": "summer", "Autumn": "autumn", "Winter": "winter"}, "")
	_add_stepper("Holidays", "holiday", HOLIDAYS.keys(), HOLIDAYS.values(), _known(HOLIDAYS, _stat("look", "holiday", "auto"), "auto"), _show_settings)
	_add_choice("Collections", "look", "collections_right", {"Left": false, "Right": true}, false)
	if _stat("look", "table", "wood") != "wood":  # wood has its own colour
		_add_swatches("Background", "background", BACKGROUND_COLORS, "Forest")


func _show_tiles() -> void:
	_show_overlay("Tiles", "", [["Back", _show_settings], ["Done", _overlay.hide]])
	_overlay.color.a = DIMMED_SETTINGS
	_add_stepper("Tile backs", "back", Looks.BACKS.keys(), Looks.BACKS.keys(), _back(), _show_tiles)
	if _faces() in Looks.ONLY_BODY:  # nothing to choose, and the player's own choice stays
		_add_stepper("Tile type", "body", [Looks.FACES.find_key(_faces())], [_body()], _body(), _show_tiles)
	else:
		_add_stepper("Tile type", "body", Looks.BODIES.keys(), Looks.BODIES.values(), _body(), _show_tiles)
	var faces := _button(Looks.FACES.find_key(_faces()) + "  >", _show_faces)
	faces.add_theme_font_size_override("font_size", 36)
	faces.custom_minimum_size.y = 100
	faces.size_flags_horizontal = SIZE_EXPAND_FILL
	_settings_row("Faces").add_child(faces)
	_add_choice("Wear", "look", "wear", {"New": 0, "Light": 1, "Heavy": 2}, 0, _show_tiles)
	_show_preview(1.6)


## A list to browse, with a row of tiles for each style.
func _show_faces() -> void:
	_show_overlay("Tile faces", "", [["Back", _show_tiles], ["Done", _overlay.hide]])
	_overlay.color.a = DIMMED_SETTINGS
	var wide := _is_landscape()
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 24  # a shaky tap still counts as a tap
	scroll.custom_minimum_size.y = 620 if wide else 1050
	scroll.size_flags_horizontal = SIZE_EXPAND_FILL
	var list := VBoxContainer.new()
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 18)
	scroll.add_child(list)
	_overlay_rows.add_child(scroll)
	for style_name: String in Looks.FACES:
		var style: String = Looks.FACES[style_name]
		var row := _button("", func() -> void:
			_set_stat("look", "faces", style)
			var body: String = _stat("look", "body", "ivory")
			if not body in Looks.OWN_BODY.values():
				_set_stat("look", "chosen_body", body)  # to go back to after a set with its own
			_set_stat("look", "body", Looks.OWN_BODY.get(style, _stat("look", "chosen_body", "ivory")))
			_apply_settings()
			_click()
			_mark_faces(list), true)
		row.mouse_filter = MOUSE_FILTER_PASS  # so a drag that starts here scrolls
		row.custom_minimum_size.y = 236 if wide else 286
		var inside := BoxContainer.new()
		inside.vertical = not wide
		inside.mouse_filter = MOUSE_FILTER_IGNORE
		inside.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 24)
		row.add_child(inside)
		var label := Label.new()
		label.text = style_name
		label.add_theme_font_size_override("font_size", 36)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.custom_minimum_size.x = 260
		inside.add_child(label)
		var tiles := TextureRect.new()
		tiles.texture = load("res://assets/table/style_%s.png" % (style if style != "" else "traditional"))
		tiles.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tiles.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tiles.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		tiles.size_flags_horizontal = SIZE_EXPAND_FILL
		tiles.size_flags_vertical = SIZE_EXPAND_FILL
		tiles.mouse_filter = MOUSE_FILTER_IGNORE
		inside.add_child(tiles)
		list.add_child(row)
	_mark_faces(list)
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(scroll) and scroll.is_inside_tree():
		scroll.ensure_control_visible(list.get_child(Looks.FACES.values().find(_faces())))


## Puts the gold edge around the chosen style.
func _mark_faces(list: Control) -> void:
	for i in list.get_child_count():
		var chosen: bool = Looks.FACES.values()[i] == _faces()
		var box := _panel(Color("23876a") if chosen else Color("2b4a43"), 6)
		box.border_color = Color("ffd23f") if chosen else Color(1, 1, 1, 0.25)
		box.set_border_width_all(7 if chosen else 2)
		for state in ["normal", "hover", "pressed"]:
			list.get_child(i).add_theme_stylebox_override(state, box)


func _show_mat() -> void:
	_show_overlay("Mat", "", [["Back", _show_settings], ["Done", _overlay.hide]])
	_overlay.color.a = DIMMED_SETTINGS
	_add_swatches("Color", "board", Looks.MATS, "Linen", _show_mat)
	for list: Array in [["Mat type", "fabric", Looks.FABRICS, Board.fabric], ["Border", "border", Trim.BORDERS, Trim.style], ["Stitching", "stitching", Trim.STITCHES, Trim.stitching]]:
		_add_stepper(list[0], list[1], list[2].keys(), list[2].values(), list[3], _show_mat)
	var places: Array[Vector3] = []
	var chance := RandomNumberGenerator.new()
	chance.seed = 5  # the same tiles every time, so only the mat changes
	for row in 3:  # past the widest border; the last ones run off the edges
		for column in 12:
			places.append(Vector3(168 + column * 130, 196 + row * 158, chance.randf_range(-0.16, 0.16)))
	_show_preview(1.0, places)


func _show_effects() -> void:
	_show_overlay("Effects", "", [["Back", _show_settings], ["Done", _overlay.hide]])
	_overlay.color.a = DIMMED_SETTINGS
	_add_stepper("Highlight", "highlight", Looks.HIGHLIGHTS, Looks.HIGHLIGHTS, Looks.HIGHLIGHTS[Tile.highlight], _show_effects)
	_add_stepper("Matches", "burst", Flourish.BURSTS.keys(), Flourish.BURSTS.keys(), _burst(), _show_effects)
	_show_preview(1.6)
	for tile: int in [0, 2]:
		_preview.tiles[tile].marked = true
	await get_tree().process_frame
	await get_tree().process_frame
	if _preview.is_visible_in_tree() and _overlay_title.text == "Effects":
		_flourish.clear()
		for tile: int in [0, 2]:
			_flourish.sparkle(_preview.get_global_transform() * _preview.screen_of(tile))


func _burst() -> String:
	var fallback := "Stars" if _stat("look", "sparkles", true) else "None"  # from before there were styles
	var chosen: String = _stat("look", "burst", fallback)
	return chosen if Flourish.BURSTS.has(chosen) else fallback


## A close-up of the mat with a few tiles on it, or with tiles at these `places`.
func _show_preview(closeness: float, places: Array[Vector3] = []) -> void:
	_preview_scale = closeness
	_preview.show()
	_preview.foam_color = _board.foam_color
	if places.is_empty():
		for i in 6:
			places.append(Vector3(75 + i * 128, 100 + 22 * (i % 2), [-0.12, 0.08, 0.2, -0.06, -0.22, 0.1][i]))
	var kinds: Array[int] = []
	var up: Array[bool] = []
	var claimed: Array[int] = []
	for i in places.size():
		kinds.append([31, 0, 9, 34, 0, 20, 4, 0, 27, 38, 13, 0, 32][i % 13])
		up.append(kinds[i] != 0)
		claimed.append(-1)
	_preview.setup(kinds, up, claimed, places, false)
	_fit_preview()


func _fit_preview() -> void:
	var tall := _overlay_title.text == "Mat"  # room for a border and more tiles
	_preview.custom_minimum_size.y = (300 if tall else 210) if _is_landscape() else (480 if tall else 330)
	if _preview.is_visible_in_tree() and _preview.size.x > 0.0:
		_preview.show_corner(_preview_scale)


func _back() -> String:
	var back: String = _stat("look", "back", "Green")
	return back if Looks.BACKS.has(back) else "Green"


func _body() -> String:
	return _known(Looks.BODIES, _stat("look", "body", ""), "ivory")


func _known(choices: Dictionary, value: Variant, fallback: Variant) -> Variant:
	return value if value in choices.values() else fallback


func _show_sound_settings() -> void:
	_show_overlay("Sound & music", "", [["Back", _show_settings], ["Done", _overlay.hide]])
	_overlay.color.a = DIMMED_SETTINGS
	_add_choice("Sound", "sound", "effects", {"On": true, "Off": false}, true, _show_sound_settings)
	_add_choice("Vibration", "sound", "vibration", {"On": true, "Off": false}, true, _show_sound_settings)
	_add_choice("Music", "sound", "music", {"On": true, "Off": false}, false, _show_sound_settings)
	var tracks := {"All": ""}
	for track: String in Sounds.TRACKS:
		tracks[track] = track
	_add_choice("Track", "sound", "track", tracks, "", func() -> void:  # picking one plays it
		_set_stat("sound", "music", true)
		_apply_settings()
		_show_sound_settings())


## Version 0.6 only had a switch for the simple ones.
func _faces() -> String:
	return _known(Looks.FACES, _stat("look", "faces", "simple" if _stat("look", "simple_faces", false) else ""), "")


## Up to version 0.17 clear numbers were a switch of their own.
func _update_old_stats() -> void:
	if _stat("look", "clear_numbers", false):
		if _faces() == "":
			_set_stat("look", "faces", "clear")
		_set_stat("look", "clear_numbers", false)


func _add_choice(title: String, section: String, key: String, choices: Dictionary, fallback: Variant, refresh := _show_settings) -> void:
	var row := _settings_row(title)
	for text: String in choices:
		var chosen: bool = _stat(section, key, fallback) == choices[text]
		row.add_child(_option(text, Color("23876a") if chosen else Color("2b4a43"), chosen, section, key, choices[text], refresh))


func _add_swatches(title: String, key: String, colors: Dictionary, fallback: String, refresh := _show_settings) -> void:
	var row := _settings_row(title)
	for color_name: String in colors:
		var chosen: bool = _stat("look", key, fallback) == color_name
		row.add_child(_option("", colors[color_name], chosen, "look", key, color_name, refresh))


## Steps through a longer list with arrows.
func _add_stepper(title: String, key: String, names: Array, values: Array, chosen: Variant, refresh: Callable) -> void:
	var row := _settings_row(title)
	var at := values.find(chosen)
	for step: int in [-1, 1]:
		var arrow := _option("<" if step < 0 else ">", Color("23876a"), false, "look", key, values[posmod(at + step, values.size())], refresh)
		arrow.size_flags_horizontal = SIZE_FILL
		arrow.custom_minimum_size.x = 110
		row.add_child(arrow)
	var name_label := Label.new()
	name_label.text = names[at]
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.size_flags_horizontal = SIZE_EXPAND_FILL
	name_label.add_theme_font_size_override("font_size", 36)
	row.add_child(name_label)
	row.move_child(name_label, 2)


func _settings_row(title: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var label := Label.new()
	label.text = title
	label.custom_minimum_size.x = 220
	label.add_theme_font_size_override("font_size", 38)
	row.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(label)
	_overlay_rows.add_child(row)
	return row


func _option(text: String, color: Color, chosen: bool, section: String, key: String, value: Variant, refresh: Callable) -> Button:
	var button := _button(text, func() -> void:
		_set_stat(section, key, value)
		_apply_settings()
		_click()
		refresh.call(), true)
	button.add_theme_font_size_override("font_size", 32)
	button.custom_minimum_size.y = 100
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	var box := _panel(color, 6)
	box.border_color = Color("ffd23f") if chosen else Color(1, 1, 1, 0.25)
	box.set_border_width_all(7 if chosen else 2)
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, box)
	return button


# --- Saving: after every pick, so closing the app never undoes a peek ---

func _save() -> void:
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_var({"version": 1, "rules": rules.to_dict(), "spots": spots})


func _load() -> bool:
	if not FileAccess.file_exists(save_path):
		return false
	var file := FileAccess.open(save_path, FileAccess.READ)
	var data: Variant = file.get_var() if file else null
	if not data is Dictionary or data.get("version") != 1:
		return false
	rules.from_dict(data.rules)
	spots.assign(data.spots)
	return true


# --- Screens ---

func show_menu() -> void:
	if _game.visible and not rules.is_over():
		_save()  # keeps the clock
	_game_id += 1
	_overlay.hide()
	_game.hide()
	_menu.show()
	Tally.next()
	for button: Button in _menu_buttons.get_children():
		button.queue_redraw()
	_scatter()
	_continue.visible = FileAccess.file_exists(save_path)
	_remove_ads.visible = _store.exists() and not Ads.removed


## Lays the menu's tiles around whatever it shows right now.
func _scatter() -> void:
	var taken := Rect2()
	if _menu.is_visible_in_tree():
		for part: Control in _menu.get_children():
			if part.visible and part.size.y > 0.0:
				taken = part.get_global_rect() if not taken.has_area() else taken.merge(part.get_global_rect())
	var busy: Array[Rect2] = []
	if _game.visible:
		var from := _game.global_position
		for part: Rect2 in [_info.get_rect(), _collections.get_rect(), _board.mat_rect()]:
			busy.append(Rect2(from + part.position, part.size))
	_table.scatter(taken, _ads.get_global_rect() if _ads.visible else Rect2(), busy)


## Names, set size and clock, before a new game.
func _show_setup(players: int) -> void:
	var warning := "Starting a new game ends your unfinished one." if FileAccess.file_exists(save_path) else ""
	_show_overlay("Solo" if players == 1 else "%d players" % players, warning, [
		["Start", new_game.bind(players)],
		["Cancel", _overlay.hide],
	])
	if players > 1:
		for p in players:
			_add_name_field(p)
	var again := _show_setup.bind(players)
	_add_choice("Tiles", "game", "half", {"144": false, "72": true}, false, again)
	_add_choice("Clock", "game", "clock", CLOCKS, 0, again)


func _add_name_field(player: int) -> void:
	var row := _settings_row("Player %d" % (player + 1))
	row.get_child(0).add_theme_color_override("font_color", COLORS[player])
	row.add_child(_name_box(_stat("names", str(player), ""), func(text: String) -> void: _set_stat("names", str(player), text)))


func _name_box(text: String, changed: Callable) -> LineEdit:
	var field := LineEdit.new()
	field.placeholder_text = "Name (optional)"
	field.text = text
	field.max_length = 12
	field.size_flags_horizontal = SIZE_EXPAND_FILL
	field.custom_minimum_size.y = 100
	field.add_theme_font_size_override("font_size", 36)
	field.text_changed.connect(func(now: String) -> void: changed.call(now.strip_edges()))
	field.text_submitted.connect(func(_text: String) -> void: field.release_focus())
	return field


func _player_name(player: int) -> String:
	var chosen: String = _stat("names", str(player), "")
	return chosen if chosen != "" else "Player %d" % (player + 1)


func _short_name(player: int) -> String:
	var chosen: String = _stat("names", str(player), "")
	return chosen if chosen != "" else "P%d" % (player + 1)


func _build_collections() -> void:
	for old in _collections.get_children():
		_collections.remove_child(old)
		old.queue_free()
	for p in rules.player_count:
		var collection := Collection.new()
		collection.title = "Collected" if rules.player_count == 1 else _player_name(p)
		collection.color = COLORS[p]
		collection.size_flags_horizontal = SIZE_EXPAND_FILL
		collection.size_flags_vertical = SIZE_EXPAND_FILL
		_collections.add_child(collection)
	_arrange()


func _refresh() -> void:
	for p in rules.player_count:
		_collections.get_child(p).show_kinds(rules.collected[p])
	var shown := rules.picks if _matched.is_empty() else _matched
	_display.show_kinds(shown.map(func(tile: int) -> int: return rules.kinds[tile]))
	var names: Array[String] = []
	for tile: int in shown:
		names.append(Rules.tile_name(rules.kinds[tile]))
	_picked.text = "  +  ".join(names)
	_refresh_chips()
	if not _resolving and not rules.is_over():
		var prompt := "pick a tile" if rules.picks.is_empty() else "pick one more"
		if rules.player_count > 1:
			prompt = "%s: %s" % [_player_name(rules.current), prompt]
		else:
			prompt = prompt[0].to_upper() + prompt.substr(1)
		_set_status(prompt, rules.current)


func _refresh_chips() -> void:
	for chip in _chips.get_children():
		_chips.remove_child(chip)  # at once, so it no longer counts towards the width
		chip.queue_free()
	if rules.player_count == 1:
		var best := _best_solo()
		_add_chip("Turn %d" % (rules.turns + (0 if rules.is_over() else 1)), COLORS[0], true)
		_add_chip("Pairs %d/%d" % [rules.scores[0], rules.pair_count()], COLORS[0], false)
		if best > 0:
			_add_chip("Best %d" % best, COLORS[0], false)
		if _stat_clock != 0:
			_add_chip(_clock_text(0), COLORS[0], false)
		return
	for p in rules.player_count:
		var text := "%s\n%d" % [_short_name(p), rules.scores[p]]
		if _stat_clock != 0:
			text += "  |  " + _clock_text(p)
		_add_chip(text, COLORS[p], p == rules.current)


## Time left, or time used when counting up.
func _clock_text(player: int) -> String:
	if rules.limit > 0.0:
		return Scores.clock(ceilf(rules.limit - rules.used[player]))
	return Scores.clock(rules.used[player])


func _set_status(text: String, player: int) -> void:
	_status.text = text
	_status.add_theme_color_override("font_color", COLORS[player])


func _add_chip(text: String, color: Color, active: bool) -> void:
	var chip := Label.new()
	chip.text = text
	chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chip.size_flags_horizontal = SIZE_EXPAND_FILL
	chip.add_theme_font_size_override("font_size", 36)
	chip.clip_text = true
	chip.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	chip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	chip.add_theme_color_override("font_color", Color("10201d") if active else color)
	chip.add_theme_stylebox_override("normal", _panel(color if active else Color(1, 1, 1, 0.08), 14))
	_chips.add_child(chip)


func _show_overlay(title: String, text: String, buttons: Array, again := Callable()) -> void:
	_again = again
	_in_shop = false
	_overlay.color.a = DIMMED
	_preview.hide()
	_overlay_title.text = title
	_overlay_text.text = text
	_overlay_text.visible = text != ""
	for row in _overlay_rows.get_children():
		_overlay_rows.remove_child(row)
		row.queue_free()
	for old in _overlay_buttons.get_children():
		_overlay_buttons.remove_child(old)
		old.queue_free()
	for entry: Array in buttons:
		var button := _button(entry[0], entry[1])
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		_overlay_buttons.add_child(button)
	_overlay.show()
	_place_ad()


# --- Building the interface ---

func _build_ui() -> void:
	var look := Theme.new()
	look.default_font_size = 44
	look.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	theme = look
	_style_buttons()

	_table.set_anchors_preset(PRESET_FULL_RECT)
	_table.logo_tapped.connect(_show_credits)
	_table.logo.button_down.connect(_click)
	add_child(_table)
	_margin.set_anchors_preset(PRESET_FULL_RECT)
	for part: Control in [_margin, _menu_area, _menu]:  # so taps reach the studio's tile
		part.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_margin)

	_menu.alignment = BoxContainer.ALIGNMENT_CENTER
	_menu.size_flags_horizontal = SIZE_SHRINK_CENTER
	_menu.custom_minimum_size.x = 720
	_menu.add_theme_constant_override("separation", 26)
	_margin.add_child(_menu_area)
	_menu_area.add_child(_menu)
	var title := Label.new()
	title.text = "Mahjong Flip"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 112)
	_title.alignment = BoxContainer.ALIGNMENT_CENTER
	_title.add_theme_constant_override("separation", 26)
	_menu.add_child(_title)
	_title.add_child(title)
	_menu.sort_children.connect(_scatter, CONNECT_DEFERRED)
	_chinese.texture = CHINESE_NAME
	_chinese.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_chinese.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_chinese.custom_minimum_size.y = 130
	_title.add_child(_chinese)
	_title_gap.custom_minimum_size.y = 60
	_menu.add_child(_title_gap)
	_menu.add_child(_continue)
	_menu_buttons.add_theme_constant_override("h_separation", 26)
	_menu_buttons.add_theme_constant_override("v_separation", 26)
	_menu.add_child(_menu_buttons)
	for players in range(1, 5):
		var text := "Solo" if players == 1 else "%d players" % players
		var button := _button(text, _show_setup.bind(players))
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		var tally := Tally.new(players)
		button.add_child(tally)
		button.draw.connect(_place_tally.bind(button, tally))
		_menu_buttons.add_child(button)
	for button: Button in [_button("Solo scoreboard", _show_scores), _button("Settings", _show_settings)]:
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		_menu_buttons.add_child(button)
	var last := HBoxContainer.new()
	last.add_theme_constant_override("separation", 26)
	_menu.add_child(last)
	for button: Button in [_help, _remove_ads]:
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		last.add_child(button)
	_style_buttons()  # now that they exist

	_margin.add_child(_game)
	_game.resized.connect(_arrange)
	_info.minimum_size_changed.connect(_arrange)
	_info.add_theme_constant_override("separation", 10)
	_game.add_child(_info)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	_info.add_child(top)
	_chips.size_flags_horizontal = SIZE_EXPAND_FILL
	_chips.add_theme_constant_override("separation", 10)
	var menu_button := _button("Menu", show_menu)
	for state in ["normal", "hover", "pressed"]:
		menu_button.add_theme_stylebox_override(state, _panel(Color("2b4a43"), 14))
	menu_button.add_theme_font_size_override("font_size", 42)
	top.add_child(_chips)
	top.add_child(menu_button)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_font_size_override("font_size", 56)
	_info.add_child(_status)
	_picked.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_picked.custom_minimum_size.y = 64  # keeps the mat still while empty
	_picked.clip_text = true
	_info.add_child(_picked)
	_game.add_child(_board)
	_collections.add_theme_constant_override("h_separation", 12)
	_collections.add_theme_constant_override("v_separation", 12)
	_game.add_child(_collections)
	_game.add_child(_display)
	_overlay.visibility_changed.connect(_place_ad)
	_menu.visibility_changed.connect(_place_ad)

	_overlay.color = Color(0, 0, 0, DIMMED)
	_overlay.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_overlay)
	_overlay_center.set_anchors_preset(PRESET_FULL_RECT)
	_overlay.add_child(_overlay_center)
	_overlay_center.add_child(_card)
	_card.add_child(_card_column)
	_card.draw.connect(_draw_frame)
	add_child(_ads)
	_flourish.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_flourish)
	_overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_title.add_theme_font_size_override("font_size", 72)
	_card_column.add_child(_overlay_title)
	_overlay_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_column.add_child(_overlay_text)
	_overlay_rows.add_theme_constant_override("h_separation", 44)
	_overlay_rows.add_theme_constant_override("v_separation", 22)
	_preview.mouse_filter = MOUSE_FILTER_IGNORE
	_preview.hide()
	_preview.resized.connect(_fit_preview)
	_card_column.add_child(_preview)
	_card_column.add_child(_overlay_rows)
	_overlay_rows.child_order_changed.connect(_fit_columns)
	_overlay_buttons.child_order_changed.connect(_fit_columns)
	_overlay_buttons.add_theme_constant_override("h_separation", 20)
	_overlay_buttons.add_theme_constant_override("v_separation", 20)
	_card_column.add_child(_overlay_buttons)


## Green buttons with a thin gold edge.
func _style_buttons() -> void:
	if theme == null:  # not built yet
		return
	var colors := {"normal": Color("23876a"), "hover": Color("2b9a7a"), "pressed": Color("176350")}
	for state: String in colors:
		var box := _panel(colors[state].darkened(0.18), 26)
		box.border_color = Color(GOLD, 0.8)
		box.set_border_width_all(3)
		theme.set_stylebox(state, "Button", box)
	for button: Button in _menu_buttons.get_children() + [_continue, _help, _remove_ads]:
		_style_as_tile(button, Color("b3261e") if button == _continue else Color("22262a"))


## Makes a menu button a long blank tile with carved lettering. It sinks when pressed.
func _style_as_tile(button: Button, ink: Color) -> void:
	var dark := _faces() in Looks.ONLY_BODY
	if dark:
		ink = Color("ff5a45") if button == _continue else Color("f0c869")
	var states := ["normal", "hover", "pressed"]
	var inks := ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]
	# The same lettering as the tile faces: brush, clear, or the classic set's plain font.
	var lettering: Array = {"": [BRUSH, 0.35, 48], "antique": [BRUSH, 0.35, 48], "butterscotch": [BRUSH, 0.35, 48], "silk_ladies": [BRUSH, 0.35, 48], "scroll_ladies": [BRUSH, 0.35, 48], "landscape": [BRUSH, 0.35, 48], "lacquer": [BRUSH, 0.35, 48], "classic": [ThemeDB.fallback_font, 0.7, 44]}.get(_faces(), [CLEAR, 0.9, 48])
	var bold := FontVariation.new()
	bold.base_font = lettering[0]
	bold.variation_embolden = lettering[1]
	# Every font takes the same room, so the tiles around the menu stay put.
	var extra := (bold.get_height(lettering[2]) - LETTER_ROOM) / 2.0
	for state: String in states:
		var sink := SINK if state == "pressed" else 0.0
		var box := StyleBoxTexture.new()
		box.texture = load("res://assets/table/button_%s%s.png" % ["dark_" if dark else "", Looks.file_name(_back())])
		box.texture_margin_left = 24
		box.texture_margin_right = 24
		box.texture_margin_top = 24
		box.texture_margin_bottom = 56
		box.expand_margin_top = -sink
		box.modulate_color = Color(0.86, 0.85, 0.83) if state == "pressed" else Color.WHITE
		box.content_margin_left = Tally.CENTER + Tally.REACH + 6 if _is_landscape() and button.get_index() < 4 and button.get_parent() == _menu_buttons else 10.0
		box.content_margin_right = 10
		box.content_margin_top = 14 + sink - extra
		box.content_margin_bottom = 45 - sink - extra
		button.add_theme_stylebox_override(state, box)
	for part: String in inks:
		button.add_theme_color_override(part, ink)
	button.add_theme_color_override("font_shadow_color", Color.BLACK if dark else Color.WHITE)
	button.add_theme_constant_override("shadow_offset_x", 1)
	button.add_theme_constant_override("shadow_offset_y", 2)
	button.add_theme_font_override("font", bold)
	button.add_theme_font_size_override("font_size", lettering[2])


## Counts the players at the ends of a menu tile, and sinks along with it.
func _place_tally(button: Button, tally: Tally) -> void:
	var pressed := button.get_draw_mode() in [BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED]
	tally.middle = (button.size.y - 31) / 2 + (SINK if pressed else 0.0)
	tally.both_ends = not _is_landscape()
	tally.queue_redraw()


## A gold frame inside the pop-up's edge, with interlocking squares at the corners.
func _draw_frame() -> void:
	var area := Rect2(Vector2.ZERO, _card.size)
	var edge := StyleBoxFlat.new()
	edge.draw_center = false
	edge.border_color = GOLD
	edge.set_border_width_all(4)
	edge.set_corner_radius_all(20)
	_card.draw_style_box(edge, area)
	_card.draw_rect(area.grow(-19), Color(GOLD, 0.6), false, 2.0)
	for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		var way := Vector2.ONE - corner * 2.0
		for square: Array in [[10.0, 18.0], [19.0, 13.0]]:
			var from: Vector2 = area.size * corner + way * square[0]
			_card.draw_rect(Rect2(from, way * square[1]).abs(), GOLD, false, 2.0)


## Slides the card up when the phone's keyboard would cover the name being typed.
func _dodge_keyboard() -> void:
	var up := 0.0
	var field := get_viewport().gui_get_focus_owner()
	if field is LineEdit and _overlay.visible and OS.has_feature("mobile"):
		var keyboard := DisplayServer.virtual_keyboard_get_height() * get_viewport_rect().size.y / get_window().size.y
		if keyboard > 0.0:
			var bottom: float = field.get_global_rect().end.y - _overlay_center.position.y
			up = maxf(bottom + 24.0 - (get_viewport_rect().size.y - keyboard), 0.0)
	_overlay_center.offset_top = _overlay_top - up  # setting position instead would go wrong while rotating
	_overlay_center.offset_bottom = -up


## Selling "remove ads". The note says what just happened, if anything.
func _show_shop(note := "") -> void:
	if Ads.removed:
		_show_overlay("Thank you!", "The ads are gone for good.", [["Done", _overlay.hide]])
		return
	var text := "Pay once and every ad is gone for good. No subscription.\n\nIt belongs to your Google Play account, so it comes along to a new phone."
	var buttons := [["Restore purchase", _restore], ["Not now", _overlay.hide]]
	if _store.price != "":
		buttons.push_front(["Remove ads for " + _store.price, _store.buy])
	else:
		text += "\n\nGoogle Play isn't offering it right now. Please try again later."
	_show_overlay("Remove ads", text + ("\n\n" + note if note != "" else ""), buttons)
	_in_shop = true


func _restore() -> void:
	_show_shop("Checking with Google Play...")
	_restoring = true
	_store.refresh()


## Google's answer is the final word, but it stays saved for playing offline.
func _on_store_checked(owned: bool) -> void:
	var asked := _restoring
	_restoring = false
	if owned != Ads.removed:
		Ads.removed = owned
		_set_stat("store", "no_ads", owned)
		_remove_ads.visible = _store.exists() and not owned
		_on_screen_changed()  # hands the ad's space back
		if _overlay.visible and _again.is_valid():
			_again.call()
	if _in_shop and (owned or asked):
		_show_shop("" if owned else "This Google Play account hasn't bought it yet.")


func _on_store_failed(why: String) -> void:
	_restoring = false
	var notes := {
		"offline": "Couldn't reach Google Play. Check your connection and try again.",
		"pending": "Your payment is still being processed. The ads go away once it's done.",
		"error": "Google Play couldn't finish that. Please try again.",
	}
	if _in_shop and why in notes:
		_show_shop(notes[why])


func _show_help() -> void:
	_show_overlay("How to play", HELP, [["Credits", _show_credits], ["Got it", _overlay.hide]])


func _show_credits() -> void:
	_show_overlay("Credits", CREDITS, [["Licenses", _show_licenses], ["Done", _overlay.hide]])


## The full terms of everything the game is built with, as they ask for.
func _show_licenses() -> void:
	_show_overlay("Licenses", "", [["Back", _show_credits], ["Done", _overlay.hide]])
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y = 620 if _is_landscape() else 1100
	scroll.size_flags_horizontal = SIZE_EXPAND_FILL
	var list := VBoxContainer.new()
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 40)
	scroll.add_child(list)
	_overlay_rows.add_child(scroll)
	var parts := ""
	for part: Dictionary in Engine.get_copyright_info():
		parts += "%s\n" % part.name
		for piece: Dictionary in part.parts:
			parts += "%s\nLicense: %s\n" % ["\n".join(PackedStringArray(piece.copyright)), piece.license]
		parts += "\n"
	var texts := ["Fonts\n\n" + FileAccess.get_file_as_string("res://assets/credits/fonts.txt"), "Godot Engine\n\n" + Engine.get_license_text(), "Parts of Godot Engine\n\n" + parts]
	var licenses := Engine.get_license_info()
	for title: String in licenses:
		texts.append("%s\n\n%s" % [title, licenses[title]])
	for text: String in texts:
		var label := Label.new()
		label.text = text.strip_edges()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 26)
		label.custom_minimum_size.x = 100
		list.add_child(label)


## Clicks and buzzes as soon as a finger lands on it, like the tiles. Choices do so
## themselves (`quiet`), once the new setting counts.
func _button(text: String, action: Callable, quiet := false) -> Button:
	var button := Button.new()
	button.text = text
	if not quiet:
		button.button_down.connect(_click)
	button.pressed.connect(action)
	return button


func _click() -> void:
	_sounds.play("pick")
	_sounds.buzz(25, 0.4)


func _panel(color: Color, padding: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(20)
	box.set_content_margin_all(padding)
	return box


func _is_landscape() -> bool:
	var window := get_window().size
	return window.x > window.y


func _on_screen_changed() -> void:
	var wide := _is_landscape()
	var base := Vector2i(1920, 1080) if wide else Vector2i(1080, 1920)
	if get_window().content_scale_size != base:
		get_window().content_scale_size = base
	_menu.custom_minimum_size.x = 1290 if wide else 720
	_menu_buttons.columns = 3 if wide else 1
	_title.vertical = not wide
	_title_gap.visible = not wide
	_chinese.custom_minimum_size.x = 460 if wide else 0
	_card.custom_minimum_size.x = 1700 if wide else 960
	_fit_columns()
	_card.add_theme_stylebox_override("panel", _panel(Color("16302a"), 34 if wide else 50))
	_card_column.add_theme_constant_override("separation", 18 if wide else 34)
	_overlay_text.add_theme_font_size_override("font_size", 32 if wide else 40)
	_style_buttons()  # the words move over for the decorations in landscape
	_apply_safe_area()
	_arrange()
	_place_ad()
	if wide != _was_wide:
		_was_wide = wide
		if _overlay.visible and _again.is_valid():
			_again.call()


## Landscape puts settings in two columns and buttons side by side.
func _fit_columns() -> void:
	if not is_inside_tree():  # the app is closing
		return
	var wide := _is_landscape()
	_overlay_rows.columns = 2 if wide and _overlay_rows.get_child_count() > 1 else 1
	_overlay_buttons.columns = maxi(1, _overlay_buttons.get_child_count()) if wide else 1


## The part of the screen clear of notches.
func _content() -> Rect2:
	var from := Vector2(_margin.get_theme_constant("margin_left"), _margin.get_theme_constant("margin_top"))
	var to := Vector2(_margin.get_theme_constant("margin_right"), _margin.get_theme_constant("margin_bottom"))
	return Rect2(from, get_viewport_rect().size - from - to)


## Width of the left side in landscape.
func _side(area: Vector2) -> float:
	var mat := Board.room()
	return area.x - minf(area.y * mat.y / mat.x, area.x * 0.58) - 20


## The same on every screen, so moving between them keeps the same ad.
func _ad_width() -> float:
	var area := _content().size
	return _side(area) + 20 - Ads.GAP if _is_landscape() else area.x  # clear of the mat too


## The ad is always at the top, away from the phone's home button: on the menu,
## during a game and on the end-of-game screen, but never over other pop-ups.
func _place_ad() -> void:
	if not _ads.is_inside_tree():  # still starting up
		return
	var area := _content()
	var room := _ads.room(_ad_width())
	_menu_area.add_theme_constant_override("margin_top", int(room))
	var ended := _overlay.visible and _again.is_valid()
	_overlay_top = area.position.y + room if ended and room > 0.0 else 0.0
	var spot := Rect2(area.position, Vector2(_ad_width(), room - Ads.GAP))
	if room == 0.0 or (_overlay.visible and not ended):
		spot = Rect2()
	elif _is_landscape() and (ended or _menu.visible):
		spot.position.x = (get_viewport_rect().size.x - spot.size.x) / 2.0
	elif _is_landscape() and _stat("look", "collections_right", false):
		spot.position.x = area.end.x - spot.size.x  # follows the collections
	if spot == Rect2(_ads.position, _ads.size) and _ads.visible:
		return
	_ads.place(spot)
	_scatter()


## Portrait: ad, info, mat, collections from top to bottom.
## Landscape: ad, info and collections on the left, mat on the right, or the
## other way round if the player prefers.
func _arrange() -> void:
	var area := _game.size
	var wide := _is_landscape()
	var ad := _ads.room(_ad_width())
	var info_height := _info.get_combined_minimum_size().y
	var mat := Board.room()
	_board.turned = wide
	_collections.columns = rules.player_count
	if wide:
		var side := _side(area)
		var mat_width := area.x - side - 20
		var swapped: bool = _stat("look", "collections_right", false)
		var left := mat_width + 20 if swapped else 0.0
		_place(_board, Rect2(0.0 if swapped else side + 20, 0, mat_width, area.y))
		_place(_info, Rect2(left, ad, side, info_height))
		_place(_collections, Rect2(left, ad + info_height + 12, side, area.y - info_height - 12 - ad))
	else:
		var spare := area.y - ad - info_height - area.x * mat.y / mat.x - 24
		var shelf := clampf(spare, 420, 760)
		_place(_info, Rect2(0, ad, area.x, info_height))
		_place(_board, Rect2(0, ad + info_height + 12, area.x, area.y - ad - info_height - shelf - 24))
		_place(_collections, Rect2(0, area.y - shelf, area.x, shelf))
	_place(_display, _collections.get_rect())
	if _game.visible:
		_scatter.call_deferred()


func _place(part: Control, rect: Rect2) -> void:
	part.position = rect.position
	part.size = rect.size


## Keeps content clear of notches and rounded corners.
func _apply_safe_area() -> void:
	var insets := [0.0, 0.0, 0.0, 0.0]
	if OS.has_feature("mobile"):
		var screen := Vector2(DisplayServer.window_get_size())
		var safe := Rect2(DisplayServer.get_display_safe_area())
		var to_canvas := get_viewport_rect().size.x / screen.x
		insets = [
			safe.position.x * to_canvas, safe.position.y * to_canvas,
			(screen.x - safe.end.x) * to_canvas, (screen.y - safe.end.y) * to_canvas,
		]
		if _is_landscape():  # the camera can end up on either side
			insets[0] = maxf(insets[0], insets[2])
			insets[2] = insets[0]
	var sides := ["margin_left", "margin_top", "margin_right", "margin_bottom"]
	for i in 4:
		_margin.add_theme_constant_override(sides[i], int(maxf(insets[i], 0.0)) + 16)
