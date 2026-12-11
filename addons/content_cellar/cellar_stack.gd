@tool
class_name CellarStack
extends Resource
## A shelf of content found by key, in every language you add. Each key has a type (text, audio,
## image, video or font) and holds one value of that type per language.

## The types a key can have, in the order the editor lists them.
const TYPES: Array[String] = ["text", "audio", "image", "video", "font"]
## Values that fit none of TYPES, kept so older stacks still load. New keys can't use it.
const TYPE_OTHER := "other"

## Language codes such as "en" or "es". The first one is the fallback.
@export var languages: Array[String] = ["en"]

## key -> { language -> value }. Keys are unique.
@export var entries: Dictionary = {}

## key -> type, one of TYPES. Keys missing here get their type from their values.
@export var types: Dictionary = {}


func add_key(key: String, type: String = "text") -> void:
	if key.is_empty() or entries.has(key):
		return
	entries[key] = {}
	types[key] = type if TYPES.has(type) else "text"


func remove_key(key: String) -> void:
	entries.erase(key)
	types.erase(key)


func rename_key(old_key: String, new_key: String) -> void:
	if new_key.is_empty() or old_key == new_key or not entries.has(old_key) or entries.has(new_key):
		return
	entries[new_key] = entries[old_key]
	entries.erase(old_key)
	if types.has(old_key):
		types[new_key] = types[old_key]
		types.erase(old_key)


## The key's type: the stored one, else the type of its first value, else "text".
func get_type(key: String) -> String:
	var stored: String = types.get(key, "")
	if not stored.is_empty():
		return stored
	if entries.has(key):
		for lang in languages:
			var found := type_of_value((entries[key] as Dictionary).get(lang))
			if not found.is_empty():
				return found
	return "text"


## Changes a key's type. Values that don't fit the new type are cleared.
func set_type(key: String, type: String) -> void:
	if not entries.has(key) or not (TYPES.has(type) or type == TYPE_OTHER):
		return
	types[key] = type
	var by_lang: Dictionary = entries[key]
	for lang in by_lang.keys():
		if not fits(type, by_lang[lang]):
			by_lang.erase(lang)


## The type a value belongs to, or "" for null.
static func type_of_value(value: Variant) -> String:
	if value == null:
		return ""
	if value is String or value is StringName:
		return "text"
	if value is AudioStream:
		return "audio"
	if value is Texture2D:
		return "image"
	if value is VideoStream:
		return "video"
	if value is Font:
		return "font"
	return TYPE_OTHER


## True when a value can be stored under a type. Null always fits: it means "not set".
static func fits(type: String, value: Variant) -> bool:
	if value == null:
		return true
	if type == TYPE_OTHER:
		return value is Resource
	return type_of_value(value) == type


func add_language(lang: String) -> void:
	if not lang.is_empty() and not languages.has(lang):
		languages.append(lang)


func remove_language(lang: String) -> void:
	if languages.size() <= 1 or not languages.has(lang):
		return
	languages.erase(lang)
	for key in entries:
		(entries[key] as Dictionary).erase(lang)


## Makes a language the fallback by moving it to the front.
func set_fallback(lang: String) -> void:
	if not languages.has(lang):
		return
	languages.erase(lang)
	languages.insert(0, lang)


func get_fallback() -> String:
	return languages[0] if not languages.is_empty() else ""


## Sets one language's value. Null, or empty text, clears it so the key falls back.
func set_value(key: String, lang: String, value: Variant) -> void:
	if not entries.has(key):
		entries[key] = {}
	var by_lang: Dictionary = entries[key]
	if value == null or (value is String and value.is_empty()):
		by_lang.erase(lang)
	else:
		by_lang[lang] = value


## The value for a key in a language. Tries the exact language, then its base ("es_419" -> "es"),
## then the fallback. Null when the key is missing.
func get_value(key: String, lang: String) -> Variant:
	if not entries.has(key):
		return null
	var by_lang: Dictionary = entries[key]
	var base := lang.get_slice("_", 0).get_slice("-", 0)
	for candidate in [lang, base, get_fallback()]:
		if not candidate.is_empty() and by_lang.get(candidate) != null:
			return by_lang[candidate]
	return null


func has_value(key: String, lang: String) -> bool:
	return entries.has(key) and (entries[key] as Dictionary).get(lang) != null


## The languages a key has no value in.
func missing_languages(key: String) -> Array[String]:
	var out: Array[String] = []
	for lang in languages:
		if not has_value(key, lang):
			out.append(lang)
	return out


## The share of keys that have a value in a language, from 0.0 to 1.0. An empty stack counts as 1.0.
func coverage(lang: String) -> float:
	if entries.is_empty():
		return 1.0
	var filled := 0
	for key in entries:
		if has_value(key, lang):
			filled += 1
	return float(filled) / entries.size()


func keys() -> Array:
	var sorted := entries.keys()
	sorted.sort()
	return sorted
