extends Panel
## The strip where the banner ad goes. The ad itself is an Android view that the
## MahjongAds plugin lays exactly over this strip, so nothing else may use it.
## Without the plugin (on a PC, or in tests) there is no ad and no strip.

const PREVIEW_HEIGHT := 160.0  # about what a phone's banner takes
const GAP := 40.0  # keeps the ad well away from things players tap

static var removed := false  # the player paid for no ads
static var preview := false  # shows an empty strip where there's no plugin

var held := false:  # keeps its room but stays away, during the opening
	set(value):
		held = value
		_sync()
var _plugin: Object
var _sent := []


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0, 0, 0, 0.25)
	add_theme_stylebox_override("panel", box)
	if Engine.has_singleton("MahjongAds"):
		_plugin = Engine.get_singleton("MahjongAds")
	hide()


## Room to leave for an ad this wide, with the gap. Zero when there are no ads.
func room(width: float) -> float:
	if removed:
		return 0.0
	if _plugin:
		var scale_up := _pixels()
		return _plugin.bannerHeight(int(width * scale_up)) / scale_up + GAP
	return PREVIEW_HEIGHT + GAP if preview else 0.0


## An empty rectangle means no ad right now.
func place(rect: Rect2) -> void:
	position = rect.position
	size = rect.size
	visible = rect.has_area() and not removed and (_plugin != null or preview)
	_sync()


## Screen pixels per game unit.
func _pixels() -> float:
	return get_window().size.x / get_viewport_rect().size.x


## Tells Android where the ad goes, when that has changed.
func _sync() -> void:
	if _plugin == null or not is_inside_tree():
		return
	var now := [false, 0, 0, 0]
	if is_visible_in_tree() and not held:
		var at := get_global_rect().position * _pixels()
		now = [true, int(at.x), int(at.y), int(size.x * _pixels())]
	if now == _sent:
		return
	_sent = now
	if now[0]:
		_plugin.showBanner(now[1], now[2], now[3])
	else:
		_plugin.hideBanner()
