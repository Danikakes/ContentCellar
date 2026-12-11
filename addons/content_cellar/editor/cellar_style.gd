@tool
extends RefCounted
## Colours, boxes and icons for the Content Cellar tab's scenes, taken from the editor theme so the tab matches
## light and dark themes and stays sharp at any editor scale.

## Icons in editor/icons/ are from @icons by Voxy (MIT, see icons/LICENSE.txt). They're drawn in ICON_COLOR,
## which is swapped for the colour asked for.
const ICON_DIR := "res://addons/content_cellar/editor/icons/"
const ICON_COLOR := "#e0e0e0"

static var _icons: Dictionary = {}


static func editor_scale() -> float:
	return EditorInterface.get_editor_scale() if Engine.is_editor_hint() else 1.0


static func px(value: float) -> int:
	return roundi(value * editor_scale())


## Scales the sizes a scene sets in pixels (minimum sizes, font sizes, gaps and margins) by the
## editor scale, so scenes laid out at 100% look right at any scale. Runs once per node.
static func scale_tree(node: Node) -> void:
	var s := editor_scale()
	if is_equal_approx(s, 1.0):
		return
	_scale_node(node, s)


static func _scale_node(node: Node, s: float) -> void:
	var control := node as Control
	if control != null and not control.has_meta("_cellar_scaled"):
		control.set_meta("_cellar_scaled", true)
		control.custom_minimum_size *= s
		if control.has_theme_font_size_override("font_size"):
			control.add_theme_font_size_override("font_size", roundi(control.get_theme_font_size("font_size") * s))
		for constant in ["separation", "margin_left", "margin_top", "margin_right", "margin_bottom"]:
			if control.has_theme_constant_override(constant):
				control.add_theme_constant_override(constant, roundi(control.get_theme_constant(constant) * s))
	for child in node.get_children():
		_scale_node(child, s)


static func color(c: Control, name: String, fallback: Color) -> Color:
	return c.get_theme_color(name, "Editor") if c.has_theme_color(name, "Editor") else fallback


static func text(c: Control) -> Color:
	return c.get_theme_color("font_color", "Label") if c.has_theme_color("font_color", "Label") else Color(0.88, 0.88, 0.88)


static func dim(c: Control) -> Color:
	return color(c, "disabled_font_color", Color(0.62, 0.62, 0.66))


static func base(c: Control) -> Color:
	return color(c, "base_color", Color(0.13, 0.14, 0.17))


static func inset(c: Control) -> Color:
	return base(c).darkened(0.22)


static func accent(c: Control) -> Color:
	return color(c, "accent_color", Color(0.45, 0.46, 0.72))


static func warning(c: Control) -> Color:
	return color(c, "warning_color", Color(0.95, 0.75, 0.3))


static func success(c: Control) -> Color:
	return color(c, "success_color", Color(0.45, 0.85, 0.55))


static func bold_font(c: Control) -> Font:
	return c.get_theme_font("bold", "EditorFonts") if c.has_theme_font("bold", "EditorFonts") else null


static func make_bold(label: Control) -> void:
	var font := bold_font(label)
	if font != null:
		label.add_theme_font_override("font", font)


static func make_dim(label: Control) -> void:
	label.add_theme_color_override("font_color", dim(label))


## One of the tab's icons, in the editor's text colour unless a tint is given. Cached per tint.
static func icon(c: Control, name: String, tint: Color = Color(0, 0, 0, 0)) -> Texture2D:
	if tint.a == 0.0:
		tint = text(c)
	var id := "%s:%s:%s" % [name, tint.to_html(), editor_scale()]
	if not _icons.has(id):
		_icons[id] = svg(ICON_DIR + name + ".svg", 1.0, tint)
	return _icons[id]


## Rasterises an SVG file at a scale (times the editor scale), recoloured when a tint is given.
static func svg(path: String, scale: float, tint: Color = Color(0, 0, 0, 0)) -> Texture2D:
	var source := FileAccess.get_file_as_string(path)
	if source.is_empty():
		return null
	if tint.a > 0.0:
		source = source.replace(ICON_COLOR, "#" + tint.to_html(false))
	var image := Image.new()
	if image.load_svg_from_string(source, scale * editor_scale()) != OK:
		return null
	return ImageTexture.create_from_image(image)


static func box(bg: Color, border: Color, radius: int, margin_h: int, margin_v: int = -1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(px(1) if border.a > 0.0 else 0)
	sb.set_corner_radius_all(px(radius))
	sb.content_margin_left = px(margin_h)
	sb.content_margin_right = px(margin_h)
	sb.content_margin_top = px(margin_v if margin_v >= 0 else margin_h)
	sb.content_margin_bottom = px(margin_v if margin_v >= 0 else margin_h)
	return sb


static func panel(c: Control) -> StyleBoxFlat:
	return box(base(c).lightened(0.04), base(c).lightened(0.14), 8, 12)


static func style_toggle(btn: Button) -> void:
	var tint := Color(accent(btn), 0.25)
	btn.add_theme_stylebox_override("normal", box(Color.TRANSPARENT, Color.TRANSPARENT, 5, 7, 3))
	btn.add_theme_stylebox_override("hover", box(base(btn).lightened(0.1), Color.TRANSPARENT, 5, 7, 3))
	btn.add_theme_stylebox_override("pressed", box(tint, accent(btn), 5, 7, 3))
	btn.add_theme_stylebox_override("hover_pressed", box(tint.lightened(0.1), accent(btn), 5, 7, 3))


static func style_primary(btn: Button) -> void:
	var a := accent(btn)
	var on := Color.WHITE if a.get_luminance() < 0.6 else Color(0.1, 0.1, 0.1)
	btn.add_theme_stylebox_override("normal", box(a, a, 6, 14, 6))
	btn.add_theme_stylebox_override("hover", box(a.lightened(0.12), a.lightened(0.12), 6, 14, 6))
	btn.add_theme_stylebox_override("pressed", box(a.darkened(0.15), a.darkened(0.15), 6, 14, 6))
	btn.add_theme_stylebox_override("focus", box(Color.TRANSPARENT, a.lightened(0.3), 6, 14, 6))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color",
			"icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color"]:
		btn.add_theme_color_override(state, on)
