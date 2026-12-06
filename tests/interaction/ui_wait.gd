class_name UiWait
extends RefCounted
## Waiting for the screen instead of sleeping (2026-12-06).
##
## WHY THIS EXISTS
## Most flaky click tests failed the same way: the test waited a fixed time (half a second, say) for a
## pop-up to finish fitting its contents, then pressed a button. On a quiet machine half a second is plenty;
## on a loaded one (the gate runs four games at once) it is not, and the click landed on a neighbouring
## button. A fixed wait is a guess about speed. These helpers wait for the thing itself:
##
##   await UiWait.until(get_tree(), func(): return panel.visible)      # wait for a fact, up to 5 seconds
##   await UiWait.settled(get_tree(), button)                          # wait for a control to stop moving
##
## A test that waits this way is also faster on a quiet machine, since it stops waiting the moment the
## screen is ready. `settled` is called by the shared click helpers of the drivers, so every click first
## lets its target come to rest.

## Frames a control's rectangle must stay unchanged before it counts as settled.
const QUIET_FRAMES := 4
## The most a wait will take before giving up (seconds).
const DEFAULT_TIMEOUT := 5.0


## Waits until `condition` returns true, checking every frame. Returns true if it did, false if the timeout ran out
## (the caller reports the failure in its own words, so the message names what was expected).
static func until(tree: SceneTree, condition: Callable, timeout: float = DEFAULT_TIMEOUT) -> bool:
	var deadline: int = Time.get_ticks_msec() + int(timeout * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if condition.call():
			return true
		await tree.process_frame
	return bool(condition.call())


## Waits until `control` is on screen and its rectangle has not moved or resized for QUIET_FRAMES frames in a row.
## A freed, hidden or missing control returns at once (the caller already reports that case). Returns true when the
## control came to rest, false when it kept moving until the timeout.
static func settled(tree: SceneTree, control: Variant, timeout: float = 1.0) -> bool:
	if not (control is Control) or not is_instance_valid(control):
		return false
	var target: Control = control
	var deadline: int = Time.get_ticks_msec() + int(timeout * 1000.0)
	var last: Rect2 = Rect2()
	var quiet: int = 0
	while Time.get_ticks_msec() < deadline:
		await tree.process_frame
		if not is_instance_valid(target) or not target.is_inside_tree() or not target.is_visible_in_tree():
			return false
		var now: Rect2 = target.get_global_rect()
		if now == last:
			quiet += 1
			if quiet >= QUIET_FRAMES:
				return true
		else:
			quiet = 0
			last = now
	return false


## Waits `seconds` of real time. Only for the rare case with nothing to wait for (an animation of a known length);
## prefer `until` or `settled`.
static func pause(tree: SceneTree, seconds: float) -> void:
	await tree.create_timer(seconds).timeout
