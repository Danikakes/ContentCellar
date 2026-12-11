extends Node
## Headless checks for the stack, the proxy types and language switching.
## Run from the project folder: godot --headless --path . res://tests/tests.tscn


var _failures := 0


func _ready() -> void:
	var lib := get_node("/root/ContentCellar")
	var stack := CellarStack.new()
	stack.languages = ["en", "es"]
	stack.set_value("greeting", "en", "Hello")
	stack.set_value("greeting", "es", "Hola")
	var wav := load("res://addons/content_cellar/demo/assets/voice_greeting.wav") as AudioStream
	var tone := _make_tone(1.0)
	stack.set_value("voice", "en", wav)
	stack.set_value("voice", "es", tone)
	var icon := load("res://addons/content_cellar/logo.svg") as Texture2D
	stack.set_value("logo", "en", icon)
	lib.stack = stack

	_check("exact language", stack.get_value("greeting", "es") == "Hola")
	_check("fallback language", stack.get_value("greeting", "fr") == "Hello")
	_check("base language", stack.get_value("greeting", "es_419") == "Hola")

	lib.set_language("en")
	var audio := ContentCellarAudioStream.new()
	audio.key = "voice"
	_check("audio length en", is_equal_approx(audio.get_length(), wav.get_length()))
	var player := AudioStreamPlayer.new()
	add_child(player)
	player.stream = audio
	player.play()
	await get_tree().process_frame
	await get_tree().process_frame
	_check("audio playing", player.playing)
	_check("audio position advances", player.get_playback_position() > 0.0)
	player.stop()

	lib.set_language("es")
	_check("audio follows language", is_equal_approx(audio.get_length(), tone.get_length()))

	var tex := ContentCellarTexture.new()
	tex.key = "logo"
	_check("texture size", tex.get_size() == icon.get_size())
	_check("texture rid", tex.get_rid().is_valid())
	_check("texture fallback", tex.get_rid() == icon.get_rid())

	var silent := ContentCellarAudioStream.new()
	_check("empty key is silent", silent.instantiate_playback() == null)

	_check_language_matching(lib)
	await _check_font_proxy(lib)
	_check("get_text fills placeholders", _get_text_works(lib))

	print("FAILURES: ", _failures)
	get_tree().quit(1 if _failures > 0 else 0)


## Steam names and codes in any spelling land on the language the stack uses.
func _check_language_matching(lib: Node) -> void:
	var saved: CellarStack = lib.stack
	var stack := CellarStack.new()
	stack.languages = ["en", "es_419", "pt_BR", "zh_CN", "ko"]
	stack.set_value("greeting", "en", "Hello")
	stack.set_value("greeting", "pt_BR", "Olá")
	lib.stack = stack
	var cases := {
		"english": "en", "latam": "es_419", "spanish": "es_419", "brazilian": "pt_BR",
		"portuguese": "pt_BR", "schinese": "zh_CN", "koreana": "ko", "pt-br": "pt_BR",
		"PT_br": "pt_BR", "es-419": "es_419", "en_US": "en", "german": "de", "fr-ca": "fr_CA",
	}
	for tag in cases:
		lib.setup({"language": tag})
		_check("language %s -> %s (got %s)" % [tag, cases[tag], lib.get_language()], lib.get_language() == cases[tag])
	lib.setup({"language": "brazilian"})
	_check("steam name reads content", lib.get_content("greeting") == "Olá")
	lib.setup({"language": "german"})
	_check("unknown language falls back", lib.get_content("greeting") == "Hello")
	_check("blank tag is ignored", _blank_tag_skipped(lib))
	_check("no launch argument here", lib.launch_language() == "")
	_check("no Steam here", lib.steam_language() == "")
	lib.stack = saved


func _blank_tag_skipped(lib: Node) -> bool:
	lib.setup({"language": "ko"})
	lib.setup({"language": "  "})
	return lib.get_language() != "ko" or OS.get_locale_language() == "ko"


func _check_font_proxy(lib: Node) -> void:
	var saved: CellarStack = lib.stack
	var latin := SystemFont.new()
	var japanese := SystemFont.new()
	var stack := CellarStack.new()
	stack.languages = ["en", "ja"]
	stack.add_key("ui_font", "font")
	stack.set_value("ui_font", "en", latin)
	stack.set_value("ui_font", "ja", japanese)
	lib.stack = stack
	lib.set_language("en")
	var font := ContentCellarFont.new()
	font.key = "ui_font"
	await get_tree().process_frame
	_check("font proxy uses the active language", font.base_font == latin)
	lib.set_language("ja")
	_check("font proxy follows language changes", font.base_font == japanese)
	var stored := true
	for prop in font.get_property_list():
		if prop.name == "base_font":
			stored = prop.usage & PROPERTY_USAGE_STORAGE != 0
	_check("resolved font isn't saved", not stored)
	lib.stack = saved


func _get_text_works(lib: Node) -> bool:
	var saved: CellarStack = lib.stack
	var stack := CellarStack.new()
	stack.set_value("score", "en", "You scored {points}")
	lib.stack = stack
	lib.set_language("en")
	var ok: bool = lib.get_text("score", {"points": 12}) == "You scored 12" and lib.get_text("nope") == ""
	lib.stack = saved
	return ok


func _check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_failures += 1


func _make_tone(seconds: float) -> AudioStreamWAV:
	var tone := AudioStreamWAV.new()
	tone.format = AudioStreamWAV.FORMAT_16_BITS
	tone.mix_rate = 22050
	tone.stereo = false
	var frames := int(seconds * 22050.0)
	var data := PackedByteArray()
	data.resize(frames * 2)
	for i in frames:
		data.encode_s16(i * 2, int(sin(i * TAU * 440.0 / 22050.0) * 12000.0))
	tone.data = data
	return tone
