class_name SettingsRows
extends RefCounted
## The player's settings as buttons (text size, Image Scroll, Image Pan), in
## one place so the Office's Administration menu and a stage's own menu show
## the same ones (2026-11-10). Each tap changes the setting through Layout,
## which saves it, and then calls `on_changed` so the menu can redraw.


static func buttons(on_changed: Callable) -> Array[Control]:
	return [text_size_button(on_changed), image_scroll_button(on_changed), image_pan_button(on_changed), haptics_button(on_changed), impact_button(on_changed), scroll_speed_button(on_changed)]


## "Text size: Normal": one tap cycles Small, Normal, Large and applies it at once.
static func text_size_button(on_changed: Callable) -> Button:
	return _button("TextSizeButton", text_size_label(), Layout.cycle_text_size, on_changed)


## "Image Scroll: On": one tap turns dragging event pictures on or off.
static func image_scroll_button(on_changed: Callable) -> Button:
	var state := Text.say("settings.on") if Layout.image_scroll_enabled else Text.say("settings.off")
	return _button("ImageScrollButton", Text.say("office.image_scroll", {"state": state}),
		Layout.toggle_image_scroll, on_changed)


## "Image Pan: On": one tap turns tilting event pictures on or off.
static func image_pan_button(on_changed: Callable) -> Button:
	var state := Text.say("settings.on") if Layout.image_pan_enabled else Text.say("settings.off")
	return _button("ImagePanButton", Text.say("office.image_pan", {"state": state}),
		Layout.toggle_image_pan, on_changed)


## "Haptics: On": one tap turns the short buzz on confirming buttons on or off.
static func haptics_button(on_changed: Callable) -> Button:
	var state := Text.say("settings.on") if Layout.haptics_enabled else Text.say("settings.off")
	return _button("HapticsButton", Text.say("office.haptics", {"state": state}),
		Layout.toggle_haptics, on_changed)


## "Battle moves: Full": one tap cycles Full, Short, Off (BattleImpact).
static func impact_button(on_changed: Callable) -> Button:
	return _button("ImpactButton", Text.say("office.impact", {"level": impact_word()}), Layout.cycle_impact, on_changed)


static func impact_word() -> String:
	match Layout.impact_setting:
		BattleImpact.SHORT: return Text.say("impact.short")
		BattleImpact.OFF: return Text.say("settings.off")
	return Text.say("impact.full")


## "Scroll speed: 1": one tap goes up a level (1 is the original speed, 5 the fastest, then back to 1).
static func scroll_speed_button(on_changed: Callable) -> Button:
	return _button("ScrollSpeedButton", Text.say("office.scroll_speed", {"level": Layout.scroll_speed_level}),
		Layout.cycle_scroll_speed, on_changed)


static func text_size_label() -> String:
	return Text.say("office.text_size", {"size": text_size_word()})


## The word for the text size in use ("Normal"), without its label: the Administration screen shows it as a value.
static func text_size_word() -> String:
	var word := Text.say("text_size.normal")
	match Layout.text_size_setting:
		TextScale.SMALL: word = Text.say("text_size.small")
		TextScale.LARGE: word = Text.say("text_size.large")
	return word


## "On" or "Off" for a switch.
static func on_off_word(enabled: bool) -> String:
	return Text.say("settings.on") if enabled else Text.say("settings.off")


static func _button(node_name: String, label: String, flip: Callable, on_changed: Callable) -> Button:
	var button := UiKit.action_button(label, "", func() -> void:
		flip.call()
		on_changed.call(), 100.0)
	button.name = node_name
	button.custom_minimum_size.x = UiKit.LINE_WIDTH
	return button
