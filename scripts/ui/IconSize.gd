class_name IconSize
extends RefCounted
## One size rule for the icons of organizations, parties, audiences, and countries on every screen (2026-12-28, Cameron: icons were too small
## to see). A screen asks for the size it would like; it never gets less than the Balance tab's smallest, and icons grow and shrink with the
## player's text-size setting, as the words beside them do.


static func px(wanted: float) -> float:
	return scaled(wanted, Levers.num("icon_size_smallest"), TextScale.factor(Layout.text_size_setting, DataDB.balance))


## The rule itself, with nothing looked up.
static func scaled(wanted: float, smallest: float, text_factor: float) -> float:
	return roundf(maxf(wanted, smallest) * text_factor)
