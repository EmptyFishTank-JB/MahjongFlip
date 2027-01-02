extends RefCounted
## The names and colors players can choose from for tile backs and mats.

const MATS := {
	"Linen": Color("a19a8b"), "Charcoal": Color("23262a"), "Felt": Color("14402b"), "Navy": Color("1b3157"),
	"Burgundy": Color("57202d"), "Walnut": Color("4d3423"), "Slate": Color("566069"),
}
## What the mat is made of; the pictures are assets/table/mat_*.png.
const FABRICS := {
	"Foam": "", "Burlap": "burlap", "Cheesecloth": "cheesecloth", "Velvet": "velvet",
	"Silk brocade": "brocade", "Leather": "leather", "Tatami": "tatami",
	"Painted landscape": "landscape", "Painted ladies": "ladies", "Gold cranes": "cranes",
}
## Mats that are one big picture, and its background. Each also has a *_wide picture for
## when the mat lies sideways. The chosen color is only used for the mat's edge.
const PICTURE_MATS := {"landscape": Color("dfca92"), "ladies": Color("eee3c9"), "cranes": Color("7c1722")}
## The color of the tile's lower layer.
const BACKS := {
	"Green": Color("1a8061"), "Blue": Color("2563b0"), "Red": Color("b03030"), "Bamboo": Color("c9a15a"),
	"Purple": Color("7443a6"), "Black": Color("33363b"), "No color": Color("f8f3e4"),
	"Clear glitter": Color("a9c8d4"), "Ruby glitter": Color("8c1a34"), "Ocean glitter": Color("14607f"),
	"Koi pond": Color("0d4652"), "Dragon": Color("6e0f1a"), "Lanterns": Color("3a2350"), "Great wave": Color("16365c"),
	"Blossoms": Color("e79ab4"), "Crane": Color("17545c"), "Mountains": Color("5d5c7a"), "Jade": Color("2f8a68"),
	"Night sky": Color("1b1240"), "Rosewood": Color("4a1d14"),
	"Silk ladies": Color("e6dcc2"), "Scroll ladies": Color("e2d6b8"), "Landscape": Color("4c9a78"), "Black lacquer": Color("191517"), "Pink frosted glass": Color("f08fb0"),
}
## The pictures on the tiles: assets/tile_faces*.png and, for the list of styles,
## assets/table/style_*.png. Add new ones at the end.
const FACES := {"Traditional": "", "Traditional, clear numbers": "clear", "Simple": "simple", "Classic": "classic", "Animals": "animals", "Dim sum": "dim_sum", "Antique bone": "antique", "Butterscotch": "butterscotch", "Silk ladies": "silk_ladies", "Scroll ladies": "scroll_ladies", "Landscape": "landscape", "Black lacquer": "lacquer"}
## Sets made of their own material, which comes with them.
const OWN_BODY := {"antique": "aged_bone", "butterscotch": "butterscotch", "scroll_ladies": "rice_paper", "landscape": "old_ivory"}
## Sets that can't be on anything else: light paint would vanish on ivory. The player's
## own choice waits until they pick another set.
const ONLY_BODY := {"lacquer": "lacquer"}
## The light around picked tiles, in the order highlight.gdshader knows them.
const HIGHLIGHTS := ["Gold", "Soft glow", "Jade", "Festival", "Rainbow", "Flames", "Ripples", "Starlight"]
## What the tiles are made of, in assets/backs.
const BODIES := {"Ivory": "ivory", "Bone": "bone", "Maple": "maple", "Cherry": "cherry", "Marble": "marble", "Aged bone": "aged_bone", "Butterscotch": "butterscotch", "Rice paper": "rice_paper", "Crackled ivory": "old_ivory", "Milk glass": "milk_glass", "Pink milk glass": "pink_milk_glass"}
## Backs made of another material.
const SOLID := ["Bamboo", "Rosewood"]
## Backs with a picture under clear resin.
const PICTURED := [
	"Clear glitter", "Ruby glitter", "Ocean glitter", "Koi pond", "Dragon", "Lanterns", "Great wave",
	"Blossoms", "Crane", "Mountains", "Jade", "Night sky",
]
## Backs painted straight on to ivory, and which.
const PAINTED := {"Silk ladies": "ivory", "Scroll ladies": "ivory", "Landscape": "old_ivory"}


## What the tiles are made of with this set, when the player chose `body`.
static func body_for(faces: String, body: String) -> String:
	return ONLY_BODY.get(faces, body)


## Where a back's pictures are, such as "great_wave".
static func file_name(back: String) -> String:
	return back.to_lower().replace(" ", "_")


## Dresses every tile in this back and material.
static func dress(tile: GDScript, back: String, body: String) -> void:
	var kind := 0
	var picture: Texture2D = null
	if back == "No color":
		kind = 1
	elif back in SOLID:
		kind = 2
	elif back in PICTURED:
		kind = 3
	elif back in PAINTED:
		kind = 4
	elif back == "Black lacquer":
		kind = 5
	elif back == "Pink frosted glass":
		kind = 6
	if kind > 1 and kind < 6:
		picture = load("res://assets/backs/%s.png" % file_name(back))
	tile.set_look({
		"body": load("res://assets/backs/%s.png" % body), "veined": body == "marble", "varied": body in OWN_BODY.values(), "back": BACKS[back], "back_kind": kind,
		"picture": picture, "glitter": back.ends_with("glitter"), "back_body": load("res://assets/backs/%s.png" % ("lacquer" if kind == 5 else PAINTED.get(back, "ivory"))), "dark": body == "lacquer", "jade": back == "Landscape",
		"flecks": load("res://assets/backs/flecks.png"),
	})
