extends Node
## Reads a CellarStack in the language the game picked. Call setup() once at startup with the
## language tag (from Steam, the OS or your own settings), then get_content() anywhere.

signal language_changed(lang: String)

const Resolver := preload("cellar_resolver.gd")

## Steam's API language names (what Steam.getCurrentGameLanguage() returns) mapped to the codes a
## stack uses. Steam's web codes, like "es-419" or "pt-BR", need no table: they are matched as codes.
const STEAM_LANGUAGES := {
	"arabic": "ar", "bulgarian": "bg", "schinese": "zh_CN", "tchinese": "zh_TW",
	"czech": "cs", "danish": "da", "dutch": "nl", "english": "en", "finnish": "fi",
	"french": "fr", "german": "de", "greek": "el", "hungarian": "hu", "indonesian": "id",
	"italian": "it", "japanese": "ja", "koreana": "ko", "norwegian": "no", "polish": "pl",
	"portuguese": "pt", "brazilian": "pt_BR", "romanian": "ro", "russian": "ru",
	"spanish": "es", "latam": "es_419", "swedish": "sv", "thai": "th", "turkish": "tr",
	"ukrainian": "uk", "vietnamese": "vi",
}

var stack: CellarStack
var _language := ""


func _ready() -> void:
	load_stack(Resolver.stack_path())
	if _language.is_empty():
		_language = _default_language()


## Point the library at a stack and load it. A missing file leaves an empty stack.
func load_stack(path: String) -> void:
	var loaded: CellarStack = load(path) as CellarStack if ResourceLoader.exists(path) else null
	stack = loaded if loaded != null else CellarStack.new()


## Pick the language at startup. The first of these that is set wins:
##   1. a tag you pass under "language", "lang" or "locale": a code like "es" or "pt-BR", or a
##      Steam name like "spanish" or "schinese"
##   2. a --language=<code or Steam name> launch argument, which you can set in Steam's launch options
##   3. the game language Steam reports, when GodotSteam is installed and running
##   4. the OS language
## The result is matched against the stack's languages, so "brazilian" finds "pt_BR" and "latam"
## finds "es_419", or "es" when that's all the stack has.
func setup(tags: Dictionary = {}) -> void:
	var tag := ""
	for key in ["language", "lang", "locale"]:
		if tags.has(key) and tags[key] != null and not str(tags[key]).strip_edges().is_empty():
			tag = str(tags[key])
			break
	if tag.is_empty():
		tag = launch_language()
	if tag.is_empty():
		tag = steam_language()
	if tag.is_empty():
		tag = OS.get_locale()
	set_language(tag)


## The --language=<code> launch argument, or "" without one. Read from the user arguments
## (after "--") and the engine's own, so it works however the game was started.
static func launch_language() -> String:
	for arg in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if arg.begins_with("--language="):
			return arg.trim_prefix("--language=").strip_edges()
	return ""


## The game language Steam reports through GodotSteam, like "spanish", or "" when GodotSteam isn't
## installed or Steam isn't running.
static func steam_language() -> String:
	if not Engine.has_singleton("Steam"):
		return ""
	var steam := Engine.get_singleton("Steam")
	if not steam.has_method("getCurrentGameLanguage"):
		return ""
	if steam.has_method("loggedOn") and not steam.call("loggedOn"):
		return ""
	return str(steam.call("getCurrentGameLanguage"))


## Switch language. Emits language_changed, which the proxy types follow on their own.
func set_language(code: String) -> void:
	code = _normalize(code)
	if code.is_empty():
		code = _default_language()
	if code == _language:
		return
	_language = code
	language_changed.emit(code)


func get_language() -> String:
	return _language


## The value for a key in the active language, or null if the key isn't in the stack.
func get_content(key: String) -> Variant:
	return stack.get_value(key, _language) if stack else null


## The value for a key, or a fallback you choose when it's missing.
func get_content_or(key: String, fallback_value: Variant) -> Variant:
	var value: Variant = get_content(key)
	return fallback_value if value == null else value


## A text key as a String, with {placeholders} filled in: get_text("score", {"points": 12}) turns
## "You scored {points}" into "You scored 12". Empty when the key is missing.
func get_text(key: String, values: Dictionary = {}) -> String:
	var value: Variant = get_content(key)
	if value == null:
		return ""
	var text := str(value)
	return text.format(values) if not values.is_empty() else text


## True when the stack has this key, whatever it holds.
func has_content(key: String) -> bool:
	return stack != null and stack.entries.has(key)


## The stack language closest to the OS locale, else the stack's first language.
func _default_language() -> String:
	if stack == null or stack.languages.is_empty():
		return "en"
	var os_lang := _normalize(OS.get_locale())
	return os_lang if stack.languages.has(os_lang) else stack.languages[0]


## Turns a Steam name ("spanish", "brazilian") or a code in any spelling ("PT-br", "pt_BR") into
## the language the stack uses. Tries the exact language, then its base ("es_419" -> "es"), then a
## regional one with the same base ("pt" -> "pt_BR"). Codes the stack has nothing close to come out
## as "xx" or "xx_YY", and lookups for them use the fallback language.
func _normalize(code: String) -> String:
	code = code.strip_edges().replace("-", "_")
	if code.is_empty():
		return ""
	var exact := _stack_language(code)
	if not exact.is_empty():
		return exact # the stack uses this spelling itself, even if it's a Steam name
	code = STEAM_LANGUAGES.get(code.to_lower(), code)
	var parts := code.split("_", false, 1)
	var base := parts[0].to_lower()
	code = base + "_" + parts[1].to_upper() if parts.size() == 2 else base
	for candidate in [_stack_language(code), _stack_language(base)]:
		if not candidate.is_empty():
			return candidate
	if stack != null:
		for lang in stack.languages:
			if lang.get_slice("_", 0).to_lower() == base:
				return lang
	return code


## The stack's own spelling of a language, matched without case, or "".
func _stack_language(code: String) -> String:
	if stack != null:
		for lang in stack.languages:
			if lang.to_lower() == code.to_lower():
				return lang
	return ""
