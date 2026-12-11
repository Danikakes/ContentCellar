@tool
extends RefCounted
## Shared lookup used by the proxy types and the editor tools. At runtime it reads the running
## ContentCellar autoload; in the editor it reads the stack file directly.

## The project setting that names the stack file, and its default.
const SETTING_STACK_PATH := "content_cellar/general/stack_path"
const DEFAULT_STACK_PATH := "res://content/content_stack.tres"

static var _editor_stack: CellarStack
static var _editor_path := ""


static func stack_path() -> String:
	return str(ProjectSettings.get_setting(SETTING_STACK_PATH, DEFAULT_STACK_PATH))


## The running library, or null in the editor and before autoloads exist.
static func library() -> Node:
	if Engine.is_editor_hint():
		return null
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("ContentCellar")


## The value for a key: active language at runtime, fallback language in the editor.
static func get_value(key: String) -> Variant:
	if key.is_empty():
		return null
	var lib := library()
	if lib != null:
		var lib_stack: CellarStack = lib.get("stack")
		if lib_stack != null:
			return lib_stack.get_value(key, str(lib.call("get_language")))
	var stack := editor_stack()
	if stack == null:
		return null
	var lang := stack.languages[0] if not stack.languages.is_empty() else "en"
	return stack.get_value(key, lang)


## The stack file as editor tools see it. Cached until invalidate().
static func editor_stack() -> CellarStack:
	var path := stack_path()
	if _editor_stack == null or _editor_path != path:
		_editor_path = path
		_editor_stack = load(path) as CellarStack if ResourceLoader.exists(path) else null
		if _editor_stack == null:
			_editor_stack = CellarStack.new()
	return _editor_stack


static func invalidate() -> void:
	_editor_stack = null
	_editor_path = ""


## Keys that hold an audio stream in any language. Proxy keys are left out.
static func audio_keys() -> Array[String]:
	return _keys_matching(func(v: Variant) -> bool:
		return v is AudioStream and not v is ContentCellarAudioStream)


## Keys that hold a texture in any language. Proxy keys are left out.
static func image_keys() -> Array[String]:
	return _keys_matching(func(v: Variant) -> bool:
		return v is Texture2D and not v is ContentCellarTexture)


## Keys that hold a font in any language. Proxy keys are left out.
static func font_keys() -> Array[String]:
	return _keys_matching(func(v: Variant) -> bool:
		return v is Font and not v is ContentCellarFont)


static func _keys_matching(matcher: Callable) -> Array[String]:
	var out: Array[String] = []
	var stack := editor_stack()
	if stack == null:
		return out
	for key in stack.keys():
		for lang in stack.languages:
			if matcher.call((stack.entries[key] as Dictionary).get(lang)):
				out.append(String(key))
				break
	return out
