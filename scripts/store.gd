extends RefCounted
## The one-time "remove ads" purchase, sold by Google Play through the MahjongStore
## plugin. Without the plugin (on a PC) there's nothing to buy.

signal checked(owned: bool)  # Google's own answer, which also covers refunds
signal priced
signal failed(why: String)  # "offline", "pending", "cancelled" or "error"

var price := ""  # in the player's own money, such as "$2.99"; empty until Google answers
var _plugin: Object


func _init() -> void:
	if Engine.has_singleton("MahjongStore"):
		use(Engine.get_singleton("MahjongStore"))


func use(plugin: Object) -> void:
	_plugin = plugin
	plugin.connect("priced", func(text: String) -> void:
		price = text
		priced.emit())
	plugin.connect("checked", func(owned: bool) -> void: checked.emit(owned))
	plugin.connect("failed", func(why: String) -> void: failed.emit(why))


func exists() -> bool:
	return _plugin != null


func refresh() -> void:
	if _plugin:
		_plugin.refresh()


func buy() -> void:
	if _plugin:
		_plugin.buy()
