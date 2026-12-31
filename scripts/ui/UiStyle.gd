class_name UiStyle
extends RefCounted
## The active UI style (P9, 2026-11-17): which one is equipped, its tokens, and
## putting its theme over the project theme.
##
## A style changes look and arrangement only. Screens ask `current()` while they
## BUILD, so a change shows on the next screen; a battle in progress keeps the
## look it started with because its nodes are already built. Nothing in
## scripts/rules/ reads this (the rules know only UiStyles, the pure half).

static var _index: Dictionary = {}
static var _index_rows := -1
static var _applied := ""
## The overlay the theme wears now. Held on purpose (2026-12-31): merging a new look drops the old one's fonts while screens that are open
## still measure their words with them, and Godot then reports "Parameter fd is null". Holding it keeps those fonts until the swap is done.
static var _worn: Theme = null
## A style being tried on the New Game screen before any run owns it ("" = none). While set it is the style in use.
static var trying := ""
## The campaign skin (P22) a campaign screen is being built in ("" = none) and the player's party colour the skin's accent family takes. While it is
## set the colour and number tokens come from the skin (anything it does not list from Woodblock) and `current()` answers Woodblock, so every
## shape that depends on the style is Woodblock's. Set with begin_scope, always cleared with end_scope.
static var scope := ""
static var scope_accent := Color(0, 0, 0, 0)


## The id of the style whose SHAPES are in use: "living_office", "broadcast" or "woodblock". Abroad that is Living Office's, with the
## city's own colours, fonts and pictures over them (look_id, CityLook).
static func current() -> String:
	if not scope.is_empty():
		return UiStyles.WOODBLOCK
	if not city().is_empty():
		return UiStyles.LIVING_OFFICE
	return trying if not trying.is_empty() else equipped()


## The city's look on every screen now, or "". Abroad it is always the look of the city the player is in, whatever they wear at home; at home
## it is a city's look they have earned and put on (2026-12-25 and 2026-12-27, Cameron). CityLook.abroad() tells the two apart.
static func city() -> String:
	if not scope.is_empty():
		return ""
	var worn := trying
	if trying.is_empty():
		var here := CityLooks.look_of(RunTrips.region_here(GameState)) if Offices.is_abroad(GameState.office_location) else ""
		worn = here if not here.is_empty() else equipped()
	return worn if CityLooks.is_city(worn) else ""


## The style the tokens, fonts and theme are read from: the city's look abroad, else the style in use.
static func look_id() -> String:
	var here := city()
	return here if not here.is_empty() else current()


## The style picked for the run: one being tried on the New Game screen, else the player's own.
static func chosen() -> String:
	return trying if not trying.is_empty() else equipped()


## The player's own style, whatever they are looking at: it comes back when they land at home.
static func equipped() -> String:
	var package_id := str(GameState.active_cosmetics.get(CosmeticPieces.UI_STYLE, ""))
	if package_id.is_empty():
		return default_style()
	return UiStyles.current(DataDB.get_cosmetic_package(package_id), default_style())


## The style shown until a pick exists: the Rules tab's default_ui_style (Woodblock).
static func default_style() -> String:
	var style := str(DataDB.get_rule("default_ui_style", UiStyles.WOODBLOCK))
	return style if style in UiStyles.ALL else UiStyles.WOODBLOCK


static func idx() -> Dictionary:
	if _index_rows != DataDB.ui_styles.size():
		_index = UiStyles.index(DataDB.ui_styles)
		_index_rows = DataDB.ui_styles.size()
	return _index


static func colour(name: String, fallback: Color = Color.MAGENTA, style: String = "") -> Color:
	if style.is_empty() and not scope.is_empty():
		if scope_accent.a > 0.0 and CampaignSkin.accent_family(idx(), scope).has(name):
			return scope_accent
		return UiStyles.colour(idx(), scope, name, fallback)
	return UiStyles.colour(idx(), style if not style.is_empty() else look_id(), name, fallback)


## The plate of a last warning in the look in use: one gaffe from defeat, or Funds that will not fit under the limit. `beside` is the plate
## of the label next to it, whose margins, corners and shadow it keeps so the two stay one size; without one it is a plain small plate.
static func alert_box(beside: StyleBox = null) -> StyleBoxFlat:
	var flat := beside as StyleBoxFlat
	var box: StyleBoxFlat = flat.duplicate() if flat != null else StyleBoxFlat.new()
	box.bg_color = colour("alert_fill", Color(0.64, 0.13, 0.1))
	box.border_color = colour("alert_edge", Color.WHITE)
	box.set_border_width_all(3)
	if flat == null:
		box.set_corner_radius_all(16 if current() == UiStyles.LIVING_OFFICE else 2)
		box.content_margin_left = 10.0
		box.content_margin_right = 10.0
		box.content_margin_top = 3.0
		box.content_margin_bottom = 3.0
	return box


static func number(group: String, name: String, fallback: float = 0.0, style: String = "") -> float:
	if style.is_empty() and not scope.is_empty():
		return UiStyles.number(idx(), scope, group, name, fallback)
	return UiStyles.number(idx(), style if not style.is_empty() else look_id(), group, name, fallback)


## One token of the skin being built (any group), or `fallback`.
static func scoped_token(group: String, name: String, fallback: String = "") -> String:
	return UiStyles.token(idx(), scope, group, name, fallback) if not scope.is_empty() else fallback


## Starts a campaign screen's skin; `accent` is the player's party colour (alpha 0 for none: the skin's own accent shows).
static func begin_scope(skin: String, accent: Color = Color(0, 0, 0, 0)) -> void:
	scope = skin
	scope_accent = accent


static func end_scope() -> void:
	scope = ""
	scope_accent = Color(0, 0, 0, 0)


static func plate_colour() -> Color:
	return UiStyles.plate_colour(idx(), look_id())


static func plate_ink() -> Color:
	return UiStyles.plate_ink(idx(), look_id())


static func ground_colour() -> Color:
	return UiStyles.ground_colour(idx(), look_id())


## True when the look now called for is not the one the theme wears (the player has just flown in or out of a city with a look of its own).
static func look_changed() -> bool:
	return look_id() != _applied


## Merges the active style's overlay into the project theme. Cheap when the
## style has not changed. Returns true when something was applied.
static func sync() -> bool:
	var style := look_id()
	if style == _applied:
		return false
	var theme := ThemeDB.get_project_theme()
	if theme == null:
		return false
	var next := overlay(style)
	theme.merge_with(next)
	_worn = next   # only now may the look before it go
	_applied = style
	BaseImage.reset_cache()
	return true


## The style's theme overlay: the saved theme/cop_theme_<style>.tres that tools/build_theme.gd
## writes, or one built on the spot from the same tokens when the file is missing.
static func overlay(style: String) -> Theme:
	var file := "res://theme/cop_theme_%s.tres" % ("living" if style == UiStyles.LIVING_OFFICE else style)
	if ResourceLoader.exists(file):
		var saved: Variant = load(file)
		if saved is Theme:
			return saved
	return UiStyleTheme.build(style, idx())


## A screenshot of the Office in `style`, for the Office styles tab (assets/ui_styles/), or null.
static func preview(style: String) -> Texture2D:
	var path := "res://assets/ui_styles/preview_%s.png" % style
	if ResourceLoader.exists(path):
		var texture: Variant = load(path)
		if texture is Texture2D:
			return texture
	return null


## Forget what was applied (a new run, or a test that rebuilt the theme).
static func forget() -> void:
	_applied = ""
