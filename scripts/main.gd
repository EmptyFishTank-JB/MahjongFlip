extends Control
## Screens, turn flow and saving.

const Rules := preload("res://scripts/game_rules.gd")
const Layout := preload("res://scripts/tile_layout.gd")
const Board := preload("res://scripts/board.gd")
const MISS_SECONDS := 1.8  # how long everyone gets to memorise a miss
const MATCH_SECONDS := 0.8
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
var _game := VBoxContainer.new()
var _board := Board.new()
var _status := Label.new()
var _picked := Label.new()
var _chips := HBoxContainer.new()
var _continue: Button
var _overlay := ColorRect.new()
var _overlay_title := Label.new()
var _overlay_text := Label.new()
var _overlay_buttons := VBoxContainer.new()


func _ready() -> void:
	_build_ui()
	_board.tile_tapped.connect(_on_tile_tapped)
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()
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
	_board.setup(rules.kinds, rules.face_up, rules.claimed_by, spots, toss)
	_refresh()


func _on_tile_tapped(index: int) -> void:
	if _resolving or not rules.pick(index):
		return
	_board.tiles[index].marked = true
	if index in rules.flipped:
		_board.tiles[index].flip_to(true)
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
	_resolving = false
	if rules.is_over():
		_finish_game()
	else:
		_save()
	_refresh()


func _finish_game() -> void:
	DirAccess.remove_absolute(save_path)
	var title := ""
	var text := ""
	if rules.player_count == 1:
		var best := _best_solo()
		title = "All clear!"
		text = "You found all %d pairs in %d turns." % [Rules.PAIR_COUNT, rules.turns]
		if best == 0 or rules.turns < best:
			text += "\nThat's your best yet!"
			var stats := ConfigFile.new()
			stats.set_value("solo", "best_turns", rules.turns)
			stats.save(stats_path)
		else:
			text += "\nYour best is %d." % best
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


func _best_solo() -> int:
	var stats := ConfigFile.new()
	stats.load(stats_path)
	return stats.get_value("solo", "best_turns", 0)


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


func _refresh() -> void:
	var names: Array[String] = []
	for tile in rules.picks:
		names.append(Rules.tile_name(rules.kinds[tile]))
	_picked.text = "  +  ".join(names)
	for chip in _chips.get_children():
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
	chip.add_theme_stylebox_override("normal", _panel(color if active else Color("1b332e"), 14))
	_chips.add_child(chip)


func _show_overlay(title: String, text: String, buttons: Array) -> void:
	_overlay_title.text = title
	_overlay_text.text = text
	for old in _overlay_buttons.get_children():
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
	for players in range(1, 5):
		var text := "Solo" if players == 1 else "%d players" % players
		_menu.add_child(_button(text, _start_pressed.bind(players)))
	_menu.add_child(_button("How to play", _show_help))

	_game.add_theme_constant_override("separation", 14)
	_margin.add_child(_game)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	_game.add_child(top)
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
	_game.add_child(_status)
	_picked.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_picked.custom_minimum_size.y = 64  # keeps the mat still while empty
	_game.add_child(_picked)
	_board.size_flags_vertical = SIZE_EXPAND_FILL
	_game.add_child(_board)

	_overlay.color = Color(0, 0, 0, 0.75)
	_overlay.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(PRESET_FULL_RECT)
	_overlay.add_child(center)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _panel(Color("16302a"), 50))
	card.custom_minimum_size.x = 900
	center.add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 34)
	card.add_child(column)
	_overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_title.add_theme_font_size_override("font_size", 72)
	column.add_child(_overlay_title)
	_overlay_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_overlay_text.add_theme_font_size_override("font_size", 40)
	column.add_child(_overlay_text)
	_overlay_buttons.add_theme_constant_override("separation", 20)
	column.add_child(_overlay_buttons)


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
	var sides := ["margin_left", "margin_top", "margin_right", "margin_bottom"]
	for i in 4:
		_margin.add_theme_constant_override(sides[i], int(maxf(insets[i], 0.0)) + 16)
