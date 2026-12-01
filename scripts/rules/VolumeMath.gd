class_name VolumeMath
extends RefCounted
## Sound sliders as numbers (2026-12-01, Cameron's audio plan of 2026-10-26: five sliders, each 0 to 100).
##
## Pure: no audio server, no settings file. A slider's level (a whole number from 0 to 100) becomes the decibels a bus
## is set to, and 0 means silent. The buses and the saved settings live elsewhere (Audio, Layout); this only does sums.

## The five sliders, in the order the Sound card lists them. Each key names one bus (see Audio.BUS_FOR_SLIDER).
const KEYS: Array[String] = ["master", "music", "cues", "effects", "interface"]

const MIN_LEVEL := 0
const MAX_LEVEL := 100

## What a bus is set to when its slider is at 0. Godot treats -80 dB as silence.
const SILENT_DB := -80.0


## A saved or typed value as a level from 0 to 100; `fallback` stands in for anything that is not a number.
static func clean(value: Variant, fallback: int) -> int:
	if value is int or value is float:
		return clampi(int(round(float(value))), MIN_LEVEL, MAX_LEVEL)
	return clampi(fallback, MIN_LEVEL, MAX_LEVEL)


## Decibels for a level: 100 is full volume (0 dB), 50 is half the loudness amplitude (about -6 dB), 0 is silent.
static func to_db(level: int) -> float:
	var clamped := clampi(level, MIN_LEVEL, MAX_LEVEL)
	if clamped <= MIN_LEVEL:
		return SILENT_DB
	return linear_to_db(float(clamped) / float(MAX_LEVEL))


## True when the slider is at 0, so the bus can be muted outright instead of just turned very low.
static func is_silent(level: int) -> bool:
	return clampi(level, MIN_LEVEL, MAX_LEVEL) <= MIN_LEVEL
