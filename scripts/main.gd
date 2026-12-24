extends Control
## Screens, turn flow and saving.

const Rules := preload("res://scripts/game_rules.gd")
const Layout := preload("res://scripts/tile_layout.gd")
const Board := preload("res://scripts/board.gd")
const Collection := preload("res://scripts/collection.gd")
const PickDisplay := preload("res://scripts/pick_display.gd")
const Stage := preload("res://scripts/tile_stage.gd")
const Scores := preload("res://scripts/scores.gd")
const Sounds := preload("res://scripts/sounds.gd")
const MISS_SECONDS := 1.8  # how long everyone gets to memorise a miss
const MATCH_SECONDS := 0.8
const BOARD_COLORS := {
	"Charcoal": Color("23262a"), "Felt": Color("14402b"), "Navy": Color("1b3157"),
	"Burgundy": Color("57202d"), "Walnut": Color("4d3423"), "Slate": Color("566069"),
}
const BACKGROUND_COLORS := {
	"Forest": Color("0f1f1c"), "Black": Color("050606"), "Midnight": Color("0e1730"),
	"Plum": Color("25142d"), "Cocoa": Color("261a13"), "Graphite": Color("2c2f33"),
}
const COLORS: Array[Color] = [Color("4aa3ff"), Color("ff6b5e"), Color("5fd38a"), Color("ffc845")]
const HELP := """Find all 72 pairs.

On your turn, pick 2 tiles. Each can be a face-down tile, which flips over, or one that is already face-up.

Picks are final. You can't change your mind, even if you spot a better match.

Match: you keep the pair.
No match: tiles you flipped go face-down again. Tiles that were already face-up stay up.

Either way, your turn is over.

Any flower matches any flower, and any season matches any season.

Pinch to zoom, drag to move around."""

var save_path := "user://game.save"
var stats_path := "user://stats.cfg"
var rules := Rules.new()
var spots: Array[Vector3] = []
var _game_id := 0  # goes up when a game is left, so its pending timers do nothing
var _resolving := false

var _margin := MarginContainer.new()
var _menu := VBoxContainer.new()
var _menu_buttons := GridContainer.new()
var _game := Control.new()  # parts are placed by _arrange()
var _info := VBoxContainer.new()
var _collections := GridContainer.new()
var _display := PickDisplay.new()
var _sounds := Sounds.new()
var _board := Board.new()
var _status := Label.new()
var _picked := Label.new()
var _chips := HBoxContainer.new()
var _continue: Button
var _overlay := ColorRect.new()
var _card := PanelContainer.new()
var _card_column := VBoxContainer.new()
var _overlay_title := Label.new()
var _overlay_text := Label.new()
var _overlay_rows := VBoxContainer.new()  # settings
var _overlay_buttons := VBoxContainer.new()


func _ready() -> void:
	add_child(_sounds)
	_apply_settings()
	_build_ui()
	_board.tile_tapped.connect(_on_tile_tapped)
	get_viewport().size_changed.connect(_on_screen_changed)
	_on_screen_changed()
	show_menu()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _overlay.visible and not rules.is_over():
			_overlay.hide()
		elif _game.visible:
			show_menu()
		else:
			get_tree().quit()


# --- Turn flow ---

func new_game(players: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	rules.start(players, rng)
	spots = Layout.generate(Rules.TILE_COUNT, rng)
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
	_game_id += 1
	_resolving = false
	_overlay.hide()
	_menu.hide()
	_game.show()
	_build_collections()
	_display.show_kinds([])
	_display.apply_style()
	_board.setup(rules.kinds, rules.face_up, rules.claimed_by, spots, toss)
	_refresh()


func _on_tile_tapped(index: int) -> void:
	if _resolving or not rules.pick(index):
		return
	_board.tiles[index].marked = true
	if index in rules.flipped:
		_board.tiles[index].flip_to(true)
		_sounds.play("flip")
	else:
		_sounds.play("pick")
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
			_sounds.play("match" if matched else "miss"))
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
	_resolving = false
	if rules.is_over():
		_finish_game()
	else:
		_save()
	_refresh()


func _finish_game() -> void:
	_sounds.play("win")
	DirAccess.remove_absolute(save_path)
	var title := ""
	var text := ""
	if rules.player_count == 1:
		var board := _solo_scores()
		var place := Scores.add(board, rules.turns, Scores.today())
		_set_stat("solo", "scores", board)
		title = "New best!" if place == 0 else "All clear!"
		text = "You found all %d pairs in %d turns.\n\n" % [Rules.PAIR_COUNT, rules.turns]
		text += Scores.as_text(board, place)
	else:
		var winners := rules.winners()
		var names: Array[String] = []
		for p in winners:
			names.append("Player %d" % (p + 1))
		title = names[0] + " wins!" if winners.size() == 1 else "It's a tie!"
		if winners.size() > 1:
			text = " and ".join(names) + " share first place.\n\n"
		for p in rules.player_count:
			text += "Player %d: %d pairs\n" % [p + 1, rules.scores[p]]
	_show_overlay(title, text, [
		["Play again", new_game.bind(rules.player_count)],
		["Menu", show_menu],
	])


func _solo_scores() -> Array:
	var board: Array = _stat("solo", "scores", [])
	var old_best: int = _stat("solo", "best_turns", 0)  # all that versions before 0.3 kept
	if board.is_empty() and old_best > 0:
		Scores.add(board, old_best, "")
	return board


func _best_solo() -> int:
	var board := _solo_scores()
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


func _show_scores() -> void:
	_show_overlay("Solo scoreboard", Scores.as_text(_solo_scores()), [["Close", _overlay.hide]])


# --- Settings ---

func _apply_settings() -> void:
	Stage.flat = _stat("look", "flat", false)
	_sounds.enabled = _stat("sound", "effects", true)
	_board.foam_color = BOARD_COLORS.get(_stat("look", "board", ""), BOARD_COLORS.Charcoal)
	RenderingServer.set_default_clear_color(
		BACKGROUND_COLORS.get(_stat("look", "background", ""), BACKGROUND_COLORS.Forest))


func _show_settings() -> void:
	_show_overlay("Settings", "", [["Done", _overlay.hide]])
	_add_choice("Tiles", "look", "flat", {"3D": false, "Flat": true}, false)
	_add_swatches("Board", "board", BOARD_COLORS, "Charcoal")
	_add_swatches("Background", "background", BACKGROUND_COLORS, "Forest")
	_add_choice("Sound", "sound", "effects", {"On": true, "Off": false}, true)


func _add_choice(title: String, section: String, key: String, choices: Dictionary, fallback: Variant) -> void:
	var row := _settings_row(title)
	for text: String in choices:
		var chosen: bool = _stat(section, key, fallback) == choices[text]
		row.add_child(_option(text, Color("23876a") if chosen else Color("2b4a43"), chosen, section, key, choices[text]))


func _add_swatches(title: String, key: String, colors: Dictionary, fallback: String) -> void:
	var row := _settings_row(title)
	for color_name: String in colors:
		var chosen: bool = _stat("look", key, fallback) == color_name
		row.add_child(_option("", colors[color_name], chosen, "look", key, color_name))


func _settings_row(title: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var label := Label.new()
	label.text = title
	label.custom_minimum_size.x = 270
	row.add_child(label)
	_overlay_rows.add_child(row)
	return row


func _option(text: String, color: Color, chosen: bool, section: String, key: String, value: Variant) -> Button:
	var button := _button(text, func() -> void:
		_set_stat(section, key, value)
		_apply_settings()
		_sounds.play("pick")
		_show_settings())
	button.custom_minimum_size.y = 100
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	var box := _panel(color, 14)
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
	_game_id += 1
	_overlay.hide()
	_game.hide()
	_menu.show()
	_continue.visible = FileAccess.file_exists(save_path)


func _start_pressed(players: int) -> void:
	if not FileAccess.file_exists(save_path):
		new_game(players)
		return
	_show_overlay("Start a new game?", "Your unfinished game will be lost.", [
		["Start new game", new_game.bind(players)],
		["Cancel", _overlay.hide],
	])


func _build_collections() -> void:
	for old in _collections.get_children():
		_collections.remove_child(old)
		old.queue_free()
	for p in rules.player_count:
		var collection := Collection.new()
		collection.title = "Collected" if rules.player_count == 1 else "Player %d" % (p + 1)
		collection.color = COLORS[p]
		collection.size_flags_horizontal = SIZE_EXPAND_FILL
		collection.size_flags_vertical = SIZE_EXPAND_FILL
		_collections.add_child(collection)
	_arrange()


func _refresh() -> void:
	for p in rules.player_count:
		_collections.get_child(p).show_kinds(rules.collected[p])
	_display.show_kinds(rules.picks.map(func(tile: int) -> int: return rules.kinds[tile]))
	var names: Array[String] = []
	for tile in rules.picks:
		names.append(Rules.tile_name(rules.kinds[tile]))
	_picked.text = "  +  ".join(names)
	for chip in _chips.get_children():
		_chips.remove_child(chip)  # at once, so it no longer counts towards the width
		chip.queue_free()
	if rules.player_count == 1:
		var best := _best_solo()
		_add_chip("Turn %d" % (rules.turns + (0 if rules.is_over() else 1)), COLORS[0], true)
		_add_chip("Pairs %d/%d" % [rules.scores[0], Rules.PAIR_COUNT], COLORS[0], false)
		if best > 0:
			_add_chip("Best %d" % best, COLORS[0], false)
	else:
		for p in rules.player_count:
			_add_chip("P%d: %d" % [p + 1, rules.scores[p]], COLORS[p], p == rules.current)
	if not _resolving and not rules.is_over():
		var prompt := "pick a tile" if rules.picks.is_empty() else "pick one more"
		if rules.player_count > 1:
			prompt = "Player %d: %s" % [rules.current + 1, prompt]
		_set_status(prompt[0].to_upper() + prompt.substr(1), rules.current)


func _set_status(text: String, player: int) -> void:
	_status.text = text
	_status.add_theme_color_override("font_color", COLORS[player])


func _add_chip(text: String, color: Color, active: bool) -> void:
	var chip := Label.new()
	chip.text = text
	chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chip.size_flags_horizontal = SIZE_EXPAND_FILL
	chip.add_theme_font_size_override("font_size", 42)
	chip.add_theme_color_override("font_color", Color("10201d") if active else color)
	chip.add_theme_stylebox_override("normal", _panel(color if active else Color(1, 1, 1, 0.08), 14))
	_chips.add_child(chip)


func _show_overlay(title: String, text: String, buttons: Array) -> void:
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
		_overlay_buttons.add_child(_button(entry[0], entry[1]))
	_overlay.show()


# --- Building the interface ---

func _build_ui() -> void:
	var look := Theme.new()
	look.default_font_size = 44
	look.set_stylebox("normal", "Button", _panel(Color("23876a"), 26))
	look.set_stylebox("hover", "Button", _panel(Color("2b9a7a"), 26))
	look.set_stylebox("pressed", "Button", _panel(Color("176350"), 26))
	look.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	theme = look

	_margin.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_margin)

	_menu.alignment = BoxContainer.ALIGNMENT_CENTER
	_menu.size_flags_horizontal = SIZE_SHRINK_CENTER
	_menu.custom_minimum_size.x = 720
	_menu.add_theme_constant_override("separation", 26)
	_margin.add_child(_menu)
	var title := Label.new()
	title.text = "Mahjong Flip"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 112)
	_menu.add_child(title)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 60
	_menu.add_child(spacer)
	_continue = _button("Continue game", continue_game)
	_menu.add_child(_continue)
	_menu_buttons.add_theme_constant_override("h_separation", 26)
	_menu_buttons.add_theme_constant_override("v_separation", 26)
	_menu.add_child(_menu_buttons)
	for players in range(1, 5):
		var text := "Solo" if players == 1 else "%d players" % players
		var button := _button(text, _start_pressed.bind(players))
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		_menu_buttons.add_child(button)
	for button: Button in [_button("Solo scoreboard", _show_scores), _button("Settings", _show_settings)]:
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		_menu_buttons.add_child(button)
	_menu.add_child(_button("How to play", _show_help))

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

	_overlay.color = Color(0, 0, 0, 0.75)
	_overlay.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(PRESET_FULL_RECT)
	_overlay.add_child(center)
	center.add_child(_card)
	_card.add_child(_card_column)
	_overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_title.add_theme_font_size_override("font_size", 72)
	_card_column.add_child(_overlay_title)
	_overlay_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_column.add_child(_overlay_text)
	_overlay_rows.add_theme_constant_override("separation", 24)
	_card_column.add_child(_overlay_rows)
	_overlay_buttons.add_theme_constant_override("separation", 20)
	_card_column.add_child(_overlay_buttons)


func _show_help() -> void:
	_show_overlay("How to play", HELP, [["Got it", _overlay.hide]])


func _button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.pressed.connect(action)
	return button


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
	_menu.custom_minimum_size.x = 1000 if wide else 720
	_menu_buttons.columns = 2 if wide else 1
	_card.custom_minimum_size.x = 1700 if wide else 900
	_card.add_theme_stylebox_override("panel", _panel(Color("16302a"), 34 if wide else 50))
	_card_column.add_theme_constant_override("separation", 18 if wide else 34)
	_overlay_text.add_theme_font_size_override("font_size", 32 if wide else 40)
	_apply_safe_area()
	_arrange()


## Portrait: info, mat, collections from top to bottom.
## Landscape: info and collections on the left, mat on the right.
func _arrange() -> void:
	var area := _game.size
	var wide := _is_landscape()
	var info_height := _info.get_combined_minimum_size().y
	var mat := Layout.MAT + Vector2(40, 40)
	_board.turned = wide
	_collections.columns = 1 if rules.player_count <= 2 else 2
	if wide:
		var mat_width := minf(area.y * mat.y / mat.x, area.x * 0.58)
		var side := area.x - mat_width - 20
		_place(_board, Rect2(side + 20, 0, mat_width, area.y))
		_place(_info, Rect2(0, 0, side, info_height))
		_place(_collections, Rect2(0, info_height + 12, side, area.y - info_height - 12))
	else:
		var spare := area.y - info_height - area.x * mat.y / mat.x - 24
		var shelf := clampf(spare, 300, 760)
		_place(_info, Rect2(0, 0, area.x, info_height))
		_place(_board, Rect2(0, info_height + 12, area.x, area.y - info_height - shelf - 24))
		_place(_collections, Rect2(0, area.y - shelf, area.x, shelf))
	_place(_display, _collections.get_rect())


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
