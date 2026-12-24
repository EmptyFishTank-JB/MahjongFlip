# Mahjong-Flip (麻将翻牌) — Tabletop Simulator Mod

A memory-match game: tiles are shuffled in a bag, tossed across a foam mat and
flattened to a mix of face-up/face-down, and players take turns
flipping/claiming pairs. Fully scripted —
turn order, flip animations, and pair detection are all handled by
[MahjongFlip.ttslua](MahjongFlip.ttslua). Players interact only via right-click menus.

## Rules this script enforces

- A turn = selecting exactly **2 tiles** (right-click a tile → **Select Tile**).
- A selection can be a face-down tile (it flips face-up as part of the pick)
  or an **already face-up** tile still sitting on the mat.
- Selections are committed the instant you make them — no changing your mind.
- **Match** → both tiles move to your score pile; turn passes to the next player (no bonus turn).
- **No match** → any tile(s) that were face-down and got flipped *this turn*
  flip back down in their exact spot. Tiles that were already face-up are left alone.
- Turn always passes after resolution, win or lose.
- Game ends when every tile has been claimed; the script announces the winner (or a tie).

## One-time setup in Tabletop Simulator

1. **Get a tile set.** TTS's built-in classic games include a Mahjong set.
   From the main menu: **Play → Games → Mahjong** to load it, then in that
   scene select the tile objects you actually want in play (drag-select or
   right-click → Select Similar), right-click → **Save Object** (or drag to
   your Saved Objects bar) so you have a reusable tile-set object you can
   drop into a blank table.
   - **Leave the Joker tiles out.** This ruleset doesn't use them — don't
     select/save them, and don't tag them `MahjongTile` in step 3. They just
     stay behind in the box/tray and never enter the bag or the mat.
   - Verify each tile's **Name** field (right-click → **Notes**, or the
     object's tooltip) identifies its type consistently, e.g. two "5 Bamboo"
     tiles both named exactly `5 Bamboo`. The script matches pairs by
     `getName()` (falling back to `getDescription()`). If the stock set
     doesn't already label tiles this way, you'll need to rename them once —
     ask me and I can help script a bulk-rename pass if the tiles have a
     consistent underlying index.

2. **Start a blank table**, then bring in:
   - The tile set from step 1.
   - A **Bag** (Objects → Components → Bag) to hold and shuffle tiles.
   - A **mat**: any flat rectangular object sized to 17"×21". A plain
     **Custom Board** works — use a black felt/foam texture, or just a solid
     black color swatch, sized `17 x 21` (TTS uses inches for board/tile
     sizing). Place it centered on the table.

3. **Tag your objects** (right-click an object → **Tags** → add tag):
   | Object | Tag |
   |---|---|
   | Every non-Joker tile, tagged together | `MahjongTile` |
   | The foam mat | `MahjongMat` |
   | The bag | `TileBag` |

   Joker tiles get no tag and never go in the bag — the script only ever
   touches objects tagged `MahjongTile`, so anything left untagged (or left
   in the box) simply isn't part of the game.

4. **Install the script.** Menu bar → **Scripting → Global** (or the `...`
   → Scripting icon), select all existing text, delete it, paste in the
   entire contents of [MahjongFlip.ttslua](MahjongFlip.ttslua), then click
   **Save & Play**.

5. **Seat your players** (right-click an empty seat → Sit Down, or use the
   player color tabs) so Turns has someone to hand control to.

## Playing

- Right-click the **bag** → **Shuffle & Scatter Tiles**. All tiles get
  shuffled and dropped onto the mat at random positions — just like a real
  toss-and-flatten, they land in a **mix of face-up and face-down**, and it
  doesn't matter which. Once they settle, they're locked in place (so nobody
  can nudge them out of their recorded spot). Only a tile that's face-down
  when checked must go back face-down if it's not part of a match; anything
  already face-up just stays put.
- On your turn, right-click a tile → **Select Tile**, twice.
- Chat log announces matches, misses, and whose turn is next.
- Right-click the **mat** → **Reset Game (gather tiles to bag)** any time to
  clear the board and scatter again.

## Tuning

Constants at the top of `MahjongFlip.ttslua`:
- `SCORE_PILE_BASE` — where each seat color's claimed pairs stack up. Defaults
  are guesses; adjust `x`/`z` to match your table so piles land in front of
  each player.
- `MARGIN`, `DROP_HEIGHT`, `SETTLE_WAIT` — control how the scatter animation
  looks/times out. Increase `SETTLE_WAIT` if you have a lot of tiles and
  they're still bouncing when the script records their resting spot.

## Known limitations

- Pair-matching relies on the tile objects' `Name` (or `Description`) field
  being set consistently per tile type. If your tile set instead encodes type
  only in its 3D model/texture with blank names, pairing won't work until
  names are added — flag this and I can help automate it once I know the
  asset's structure.
- There's no native "on flip" event in TTS, so all flipping is driven by the
  script itself (via the right-click menu) rather than by physically dragging
  and pressing F — that's intentional here, it's what makes "flip back to the
  exact same spot" reliable, but it does mean players click a menu item
  instead of grabbing tiles by hand.
