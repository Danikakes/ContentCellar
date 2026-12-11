@tool
extends HBoxContainer
## A language in the Content Cellar tab's sidebar: how much of it is written, a star to make it the fallback
## and a button to remove it.

signal fallback_pressed(lang: String)
signal remove_pressed(lang: String)

const Style := preload("cellar_style.gd")

var lang := ""


func _ready() -> void:
	%Star.pressed.connect(func() -> void: fallback_pressed.emit(lang))
	%Remove.pressed.connect(func() -> void: remove_pressed.emit(lang))


func setup(p_lang: String, written: int, total: int, is_fallback: bool, can_remove: bool) -> void:
	lang = p_lang
	Style.scale_tree(self)
	var cover := 1.0 if total == 0 else float(written) / total
	%Code.text = lang
	if is_fallback:
		Style.make_bold(%Code)
	%Coverage.value = cover
	%Coverage.tooltip_text = "%d of %d keys written in %s" % [written, total, lang]
	var fill := Style.success(self) if cover >= 1.0 else Style.accent(self)
	%Coverage.add_theme_stylebox_override("background", Style.box(Style.inset(self), Color.TRANSPARENT, 3, 0))
	%Coverage.add_theme_stylebox_override("fill", Style.box(fill, Color.TRANSPARENT, 3, 0))
	%Percent.text = "%d%%" % floori(cover * 100.0)
	Style.make_dim(%Percent)
	if is_fallback:
		%Star.icon = Style.icon(self, "star", Style.accent(self).lightened(0.3))
		%Star.tooltip_text = "The fallback language. Keys missing elsewhere use it."
	else:
		%Star.icon = Style.icon(self, "star")
		%Star.modulate = Color(1, 1, 1, 0.35)
		%Star.tooltip_text = "Make %s the fallback language" % lang
	%Remove.icon = Style.icon(self, "remove")
	%Remove.tooltip_text = "Remove %s" % lang
	%Remove.disabled = not can_remove
