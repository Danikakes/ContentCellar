@tool
extends PanelContainer
## One language's value for the selected key in the Content Cellar tab: a text box, or a file with a preview.
## Takes a file dropped from the FileSystem dock, or a resource dragged from the inspector.

signal text_edited(lang: String, text: String)
signal resource_dropped(lang: String, res: Resource)
signal browse_pressed(lang: String)
signal clear_pressed(lang: String)
signal play_pressed(stream: AudioStream)
signal stop_pressed

const Style := preload("cellar_style.gd")

var lang := ""
var type := "text"
## Called with a Resource; true when it may be dropped on this row.
var accepts := Callable()
var _resource: Resource


func _ready() -> void:
	%TextValue.text_changed.connect(func() -> void: text_edited.emit(lang, %TextValue.text))
	%PlayBtn.pressed.connect(func() -> void: play_pressed.emit(_resource as AudioStream))
	%StopBtn.pressed.connect(func() -> void: stop_pressed.emit())
	%BrowseBtn.pressed.connect(func() -> void: browse_pressed.emit(lang))
	%ClearBtn.pressed.connect(func() -> void: clear_pressed.emit(lang))


## Fills the row. value is the language's own value, or null when it falls back.
func setup(p_lang: String, p_type: String, value: Variant, is_fallback: bool) -> void:
	lang = p_lang
	type = p_type
	Style.scale_tree(self)
	%Code.text = lang
	Style.make_bold(%Code)
	%FallbackTag.visible = is_fallback
	%FallbackTag.add_theme_color_override("font_color", Style.accent(self).lightened(0.3))
	var is_text := type == "text"
	%TextValue.visible = is_text
	%Media.visible = not is_text
	if is_text:
		%TextValue.text = str(value) if value != null else ""
	else:
		_show_resource(value as Resource)
	set_filled(value != null)


## The greyed-out text an empty text box shows.
func set_placeholder(text: String) -> void:
	%TextValue.placeholder_text = text


## The small line under a file's name.
func set_detail(text: String) -> void:
	%Detail.text = text


## Outlines the row in the warning colour while the language has no value of its own.
func set_filled(filled: bool) -> void:
	var bg := Style.inset(self)
	var edge := Style.base(self).lightened(0.12)
	if not filled:
		edge = Color(Style.warning(self), 0.45)
		bg = bg.lerp(Style.warning(self), 0.04)
	var sb := Style.box(bg, edge, 6, 10)
	sb.border_width_left = Style.px(3)
	add_theme_stylebox_override("panel", sb)


func _show_resource(res: Resource) -> void:
	_resource = res
	%Thumb.visible = type == "image"
	%Thumb.texture = res as Texture2D
	%PlayBtn.visible = type == "audio"
	%StopBtn.visible = type == "audio"
	%PlayBtn.disabled = res == null
	%StopBtn.disabled = res == null
	%PlayBtn.icon = Style.icon(self, "play")
	%StopBtn.icon = Style.icon(self, "stop")
	%BrowseBtn.icon = Style.icon(self, "folder")
	%ClearBtn.icon = Style.icon(self, "close")
	%ClearBtn.tooltip_text = "Clear %s" % lang
	%ClearBtn.disabled = res == null
	if res != null:
		%FileName.text = res.resource_path.get_file() if not res.resource_path.is_empty() else "Built-in " + res.get_class()
		%FileName.tooltip_text = res.resource_path
		%FileName.mouse_filter = MOUSE_FILTER_PASS
	else:
		Style.make_dim(%FileName)
	Style.make_dim(%Detail)
	%Sample.visible = type == "font" and res is Font
	if %Sample.visible:
		%Sample.add_theme_font_override("font", res as Font)


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	if type == "text" or not accepts.is_valid():
		return false
	var res := resource_from(data)
	return res != null and accepts.call(res)


func _drop_data(_at: Vector2, data: Variant) -> void:
	var res := resource_from(data)
	if res != null:
		resource_dropped.emit(lang, res)


## The resource in a drag from the FileSystem dock (one file) or the inspector, or null.
static func resource_from(data: Variant) -> Resource:
	if not data is Dictionary:
		return null
	if data.get("type") == "resource":
		return data.get("resource") as Resource
	if data.get("type") == "files":
		var files: Array = Array(data.get("files", []))
		if files.size() == 1 and ResourceLoader.exists(str(files[0])):
			return load(str(files[0]))
	return null
