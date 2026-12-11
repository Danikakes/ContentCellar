@tool
class_name ContentCellarFont
extends FontVariation
## A font backed by a cellar key. Use it as a theme's default font, or in any font slot: it draws
## with the font the key holds in the active language, and swaps when the language changes. Handy
## when Chinese, Japanese or Korean need a different font from the rest.

const Resolver := preload("cellar_resolver.gd")

## A stack key whose values are fonts.
@export var key: String = "":
	set(value):
		if key == value:
			return
		key = value
		_refresh()

var _hooked := false


func _init() -> void:
	# Autoloads may not exist yet when a theme loads at startup, so look again a frame later.
	_refresh.call_deferred()


## The resolved font is set again on every load, so it's never saved into the scene or theme.
func _validate_property(property: Dictionary) -> void:
	if property.name == "base_font":
		property.usage = PROPERTY_USAGE_NONE


func _refresh() -> void:
	_hook_language()
	var value: Variant = Resolver.get_value(key)
	var font: Font = value as Font if value is Font and not value is ContentCellarFont else null
	if base_font != font:
		base_font = font


func _hook_language() -> void:
	if _hooked:
		return
	var lib := Resolver.library()
	if lib != null:
		lib.connect("language_changed", _on_language_changed)
		_hooked = true


func _on_language_changed(_lang: String) -> void:
	_refresh()
