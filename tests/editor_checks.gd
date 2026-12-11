extends SceneTree
## Checks for the editor side: key types, the Content Cellar tab and the inspector key picker.
## Run from the project folder (--editor is needed, as Godot only builds inspector parts in the editor):
##   godot --headless --editor --path . --script res://tests/editor_checks.gd

const Resolver := preload("res://addons/content_cellar/cellar_resolver.gd")
const Inspector := preload("res://addons/content_cellar/editor/cellar_inspector.gd")
const EditorScene := preload("res://addons/content_cellar/editor/cellar_editor.tscn")
const LanguageRow := preload("res://addons/content_cellar/editor/language_row.gd")
const WAV := "res://addons/content_cellar/demo/assets/voice_greeting.wav"
const ICON := "res://addons/content_cellar/logo.svg"
const CHECK_STACK := "user://editor_checks_stack.tres"

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_stack_types()
	_check_picker()
	await _check_cellar_tab()
	print("FAILURES: ", _failures)
	quit(1 if _failures > 0 else 0)


func _check_stack_types() -> void:
	var wav := load(WAV) as AudioStream
	var stack := CellarStack.new()
	stack.languages = ["en", "es"]
	stack.add_key("voice", "audio")
	_check("new key keeps its type while empty", stack.get_type("voice") == "audio")
	stack.set_value("legacy", "en", wav)
	_check("untyped key takes its value's type", stack.get_type("legacy") == "audio")
	stack.set_value("hello", "en", "Hello")
	stack.set_value("hello", "es", "")
	_check("empty text counts as missing", not stack.has_value("hello", "es"))
	_check("missing languages", stack.missing_languages("hello") == (["es"] as Array[String]))
	_check("coverage", is_equal_approx(stack.coverage("en"), 2.0 / 3.0))
	stack.set_type("hello", "font")
	_check("changing type clears values that don't fit", not stack.has_value("hello", "en"))
	stack.rename_key("voice", "voice_hi")
	_check("rename keeps the type", stack.get_type("voice_hi") == "audio" and not stack.types.has("voice"))
	stack.set_fallback("es")
	_check("set fallback moves it first", stack.get_fallback() == "es" and stack.languages == (["es", "en"] as Array[String]))
	_check("fits", CellarStack.fits("audio", wav) and not CellarStack.fits("image", wav) and CellarStack.fits("image", null))
	_check("video and font types", CellarStack.type_of_value(SystemFont.new()) == "font")


## The inspector applies emit_changed through this signal; stand in for it here.
func _attach(prop: EditorProperty, obj: Object) -> void:
	prop.property_changed.connect(func(p: StringName, v: Variant, _f: StringName, _c: bool) -> void:
		obj.set(p, v))


func _check_picker() -> void:
	var stack := CellarStack.new()
	stack.languages = ["en"]
	stack.set_value("voice", "en", load(WAV))
	stack.set_value("logo", "en", load(ICON))
	stack.set_value("title_font", "en", SystemFont.new())
	stack.set_value("proxy_voice", "en", ContentCellarAudioStream.new())
	stack.set_value("proxy_logo", "en", ContentCellarTexture.new())
	stack.set_value("proxy_font", "en", ContentCellarFont.new())
	var saved := Resolver._editor_stack
	Resolver._editor_stack = stack
	Resolver._editor_path = Resolver.stack_path()
	_check("proxy keys stay out of the audio picker", Resolver.audio_keys() == (["voice"] as Array[String]))
	_check("proxy keys stay out of the image picker", Resolver.image_keys() == (["logo"] as Array[String]))
	_check("proxy keys stay out of the font picker", Resolver.font_keys() == (["title_font"] as Array[String]))

	var stream := ContentCellarAudioStream.new()
	var prop := Inspector.KeyProperty.new(Resolver.audio_keys(), "")
	prop.set_object_and_property(stream, "key")
	_attach(prop, stream)
	prop._on_selected(1)
	_check("picker writes the chosen key", stream.key == "voice")
	prop._on_selected(0)
	_check("(none) clears the key", stream.key == "")
	stream.key = "voice"
	prop._update_property()
	_check("picker follows outside changes", prop._picker.selected == 1)
	prop.free()
	Resolver._editor_stack = saved


func _check_cellar_tab() -> void:
	var stack := CellarStack.new()
	stack.languages = ["en", "es"]
	stack.set_value("greeting", "en", "Hello")
	stack.set_value("greeting", "es", "Hola")
	stack.set_value("logo", "en", load(ICON))
	stack.add_key("voice", "audio")
	ResourceSaver.save(stack, CHECK_STACK)

	var tab: Control = EditorScene.instantiate()
	root.add_child(tab)
	await process_frame
	tab.load_stack(CHECK_STACK)
	_check("tab layout comes from the scene", tab.get_node("%Sidebar") is PanelContainer and tab.get_node("%KeyDialog") is ConfirmationDialog)
	_check("tab lists every key", tab.get_node("%KeyTree").get_root().get_child_count() == 3)
	_check("tab lists every language", tab.get_node("%LangList").get_child_count() == 2)

	tab.select_key("greeting")
	_check("one row per language", tab.get_node("%Rows").get_child_count() == 2 and tab._rows.size() == 2)
	var es_edit: TextEdit = tab._rows["es"].get_node("%TextValue")
	es_edit.text = ""
	es_edit.text_changed.emit()
	_check("clearing a line makes it fall back", not tab.stack.has_value("greeting", "es"))
	_check("the empty box shows the fallback line", es_edit.placeholder_text.contains("Hello"))
	_check("edits mark the stack unsaved", tab._dirty)

	tab.select_key("voice")
	_check("empty audio key stays audio", tab.get_node("%TypeMenu").text == "Audio")
	tab._set_resource("en", load(ICON))
	_check("wrong file type is refused", not tab.stack.has_value("voice", "en"))
	tab._set_resource("en", load(WAV))
	_check("audio file is accepted", tab.stack.has_value("voice", "en"))
	var drop: Resource = LanguageRow.resource_from({"type": "files", "files": PackedStringArray([WAV])})
	_check("files dropped from the FileSystem dock load", drop is AudioStream)

	tab._dialog_action = "add_lang"
	tab.get_node("%DialogEdit").text = "pt-BR"
	tab._on_dialog_confirmed()
	_check("added language uses an underscore", tab.stack.languages.has("pt_BR"))
	_check("language list grows", tab.get_node("%LangList").get_child_count() == 3)

	tab._dialog_action = "add_key"
	tab.get_node("%DialogEdit").text = "menu_font"
	tab.get_node("%DialogType").selected = CellarStack.TYPES.find("font")
	tab._on_dialog_confirmed()
	_check("new key gets the picked type", tab.stack.get_type("menu_font") == "font" and tab._key == "menu_font")

	tab.select_key("logo")
	tab._change_type("video")
	_check("type change clears values", tab.stack.get_type("logo") == "video" and not tab.stack.has_value("logo", "en"))

	tab._make_fallback("es")
	_check("fallback can change", tab.stack.get_fallback() == "es")

	tab._save()
	_check("save clears the unsaved flag", not tab._dirty)
	var reloaded := ResourceLoader.load(CHECK_STACK, "", ResourceLoader.CACHE_MODE_IGNORE) as CellarStack
	_check("saved stack round-trips", reloaded != null and reloaded.get_type("menu_font") == "font")
	tab.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(CHECK_STACK))


func _check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_failures += 1
