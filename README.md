# Mahjong Flip

A memory game with a full set of mahjong tiles, for 1 to 4 players on one
device. Built with Godot 4.8 for Android.

## Rules

- All 144 tiles (no jokers) are tossed on a mat. Some land face-up, some face-down.
- A turn is two picks. Each is a face-down tile, which flips over, or one that
  is already face-up. Picks can't be taken back.
- Match: the player keeps the pair. Any flower matches any flower, and any
  season matches any season.
- No match: tiles flipped this turn go face-down again in the same spot. Tiles
  that were already face-up stay up.
- The turn always passes. There are no extra turns.
- Solo play counts turns and keeps your 10 best results.
- Tiles can be shown in 3D or flat. Board and background colours and sound are in Settings.
- The end screen shows stats for each player, such as wrong matches, flips and time
  between matches.
- Three music tracks, which fade from one to the next, or loop one.
- Twenty tile backs, from plain colours to koi, a dragon and glitter under clear resin
- Tiles of ivory, bone, maple, cherry or marble (each marble tile has its own veins)
- Eight highlights for picked tiles and nine effects for a match, or none. Fireworks end a game with a whole show
- Mats in seven colours, seven materials, eight borders and five stitches
- Six sets of tile faces, all etched, to browse in a list: traditional, traditional with
  clear numbers, simple, classic, animals and dim sum. Each comes new, lightly worn or heavily worn
- Lucky Chinese coins on the table all year
- Holiday decorations for Christmas (December) and Halloween (October):
  figures like a tree or a carved pumpkin. They come out by themselves, or can be picked or turned off in settings
- The half set has 72 tiles, for shorter games.
- Optional clock, like chess: each player's time only runs while they choose. With
  a limit, a player who runs out misses their remaining turns but keeps their pairs.
- Works in portrait and landscape.

## Run it

    godot --path .

## Test it

    godot_console --headless --path . --script res://tests/run_tests.gd
    godot_console --path . --script res://tests/play_through.gd -- turns
    godot_console --path . --script res://tests/play_through.gd -- solo

Add `--resolution 1040x480` before `--script` to run the play-through in landscape.

## Build for Android

Needs the Godot 4.8 export templates, Java 17, and the Android SDK with
`platform-tools`, `build-tools/36.1.0` and `platforms/android-36`. Set the Java
and SDK paths in Godot's editor settings, then:

    godot_console --headless --path . --install-android-build-template --export-debug Android build/mahjong-flip-debug.apk

The first build downloads Gradle and Android libraries (about 700 MB). Later builds can
leave out `--install-android-build-template`.

## Layout

- `scripts/game_rules.gd`: rules only, no graphics
- `scripts/tile_layout.gd`: tosses the tiles without overlaps
- `scripts/tile_3d.gd`: the 3D tile and its animation
- `scripts/tile_stage.gd`: camera and light, plus the 3D / Flat look
- `scripts/pick_display.gd`: large view of the picked tiles
- `scripts/sounds.gd`: sound effects and music, made by `tools/make_sounds.py`
  and `tools/make_music.py`
- `scripts/scores.gd`: solo scoreboard
- `scripts/table.gd`: the wood or felt table and the menu's loose tiles; `tools/bake_table.gd`
  paints its pictures into `assets/table/`
- `scripts/flourish.gd`: the burst for a match, petals (or the season's leaves or snow) for a win
- `tools/bake_buttons.gd`: photographs long blank tiles for the menu buttons
- `scripts/tally.gd`: decorations on the menu that count the players
- `scripts/ads.gd`: keeps a strip free for the banner ad
- `scripts/store.gd`: the one-time "remove ads" purchase (Play product `remove_ads`)
- `addons/mahjong_ads/`: our Android plugin that shows the banner and sells its removal, and the export step that
  adds it. Debug builds show Google's test
  ads; only release builds use the real AdMob IDs (both are in `export.gd`)
- `tools/`: draws the tile art and bakes it into `assets/tile_faces*.png`
- `scripts/board.gd`: the mat, tapping, zooming and panning
- `scripts/collection.gd`: a player's claimed pairs, stacked in swipeable blocks
- `scripts/intro.gd`: the opening, where the studio's tile turns over (made by `tools/make_logo.py`)
- `scripts/main.gd`: screens, turn flow and saving
- `tabletop-simulator/`: the earlier Tabletop Simulator version (untested)

## To do

- Test on phones, then a signed release build for Google Play
- Banner ads and a "remove ads" purchase

## Credits

Tile characters use a subset of [Yuji Boku](https://github.com/Kinutafontfactory/Yuji)
under the SIL Open Font License (`assets/fonts/OFL.txt`). The menu's lettering (`assets/table/letters_*.ttf`) uses the same
brush font and the clear font below.
The clear corner numbers and season labels are drawn with a subset of
[LXGW WenKai TC](https://github.com/lxgw/LxgwWenkaiTC) under the same licence
(`assets/fonts/OFL-clear-numbers.txt`). The classic set's numbers and letters are drawn
with Godot's built-in font, Open Sans.
