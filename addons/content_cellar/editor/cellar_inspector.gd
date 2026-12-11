@tool
extends EditorInspectorPlugin
## Gives the cellar proxy types a key picker fed by the stack: audio keys for audio streams, image
## keys for textures, font keys for fonts, plus a line showing what the key holds in each language.

const Resolver := preload("../cellar_resolver.gd")


func _can_handle(object: Object) -> bool:
	return object is ContentCellarAudioStream or object is ContentCellarTexture or object is ContentCellarFont


func _parse_property(object: Object, type: Variant.Type, name: String, hint: PropertyHint, hint_text: String, usage: int, wide: bool) -> bool:
	if name != "key":
		return false
	Resolver.invalidate()
	var keys: Array[String]
	if object is ContentCellarAudioStream:
		keys = Resolver.audio_keys()
	elif object is ContentCellarFont:
		keys = Resolver.font_keys()
	else:
		keys = Resolver.image_keys()
	var key := str(object.get("key"))
	add_property_editor("key", KeyProperty.new(keys, key))
	add_custom_control(_resolve_label(key))
	return true


func _resolve_label(key: String) -> Control:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 12)
	label.modulate = Color(1, 1, 1, 0.65)
	if key.is_empty():
		label.text = "Pick a key from the stack."
		return label
	var stack := Resolver.editor_stack()
	var parts := PackedStringArray()
	for lang in stack.languages:
		var value: Variant = (stack.entries.get(key, {}) as Dictionary).get(lang)
		parts.append("%s: %s" % [lang, _describe(value)])
	label.text = "   ".join(parts)
	return label


func _describe(value: Variant) -> String:
	if value == null:
		return "missing, falls back"
	if value is String:
		return "\"%s\"" % value
	var res := value as Resource
	if res != null and not res.resource_path.is_empty():
		return res.resource_path.get_file()
	return "(built-in)"


class KeyProperty:
	extends EditorProperty

	var _keys: Array[String]
	var _picker: OptionButton


	func _init(keys: Array[String], current: String) -> void:
		_keys = keys
		_picker = OptionButton.new()
		_picker.add_item("(none)")
		for key in keys:
			_picker.add_item(key)
		var index := keys.find(current)
		_picker.selected = index + 1 if index >= 0 else 0
		_picker.item_selected.connect(_on_selected)
		add_child(_picker)
		add_focusable(_picker)


	func _on_selected(index: int) -> void:
		emit_changed("key", "" if index == 0 else _keys[index - 1])


	func _update_property() -> void:
		var obj := get_edited_object()
		var current := str(obj.get("key")) if obj != null else ""
		var index := _keys.find(current)
		_picker.selected = index + 1 if index >= 0 else 0


	func _set_read_only(read_only: bool) -> void:
		_picker.disabled = read_only
