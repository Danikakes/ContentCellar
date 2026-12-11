@tool
class_name ContentCellarTexture
extends Texture2D
## A texture backed by a cellar key. Assign it to any TextureRect, Sprite2D or other texture
## slot: it draws whatever the key resolves to in the active language, and follows language
## changes while the game runs.

const Resolver := preload("cellar_resolver.gd")

## A stack key whose values are images.
@export var key: String = "":
	set(value):
		if key == value:
			return
		key = value
		emit_changed()

var _hooked := false


func _get_rid() -> RID:
	var tex := _resolve()
	return tex.get_rid() if tex != null else RID()


func _get_width() -> int:
	var tex := _resolve()
	return tex.get_width() if tex != null else 0


func _get_height() -> int:
	var tex := _resolve()
	return tex.get_height() if tex != null else 0


func _has_alpha() -> bool:
	var tex := _resolve()
	return tex.has_alpha() if tex != null else false


func _is_pixel_opaque(x: int, y: int) -> bool:
	var tex := _resolve()
	return tex.is_pixel_opaque(x, y) if tex != null else false


func _draw(to_canvas_item: RID, pos: Vector2, modulate: Color, transpose: bool) -> void:
	var tex := _resolve()
	if tex != null:
		tex.draw(to_canvas_item, pos, modulate, transpose)


func _draw_rect(to_canvas_item: RID, rect: Rect2, tile: bool, modulate: Color, transpose: bool) -> void:
	var tex := _resolve()
	if tex != null:
		tex.draw_rect(to_canvas_item, rect, tile, modulate, transpose)


func _draw_rect_region(to_canvas_item: RID, rect: Rect2, src_rect: Rect2, modulate: Color, transpose: bool, clip_uv: bool) -> void:
	var tex := _resolve()
	if tex != null:
		tex.draw_rect_region(to_canvas_item, rect, src_rect, modulate, transpose, clip_uv)


func _resolve() -> Texture2D:
	_hook_language()
	var value: Variant = Resolver.get_value(key)
	if value is Texture2D and not value is ContentCellarTexture:
		return value as Texture2D
	return null


func _hook_language() -> void:
	if _hooked:
		return
	var lib := Resolver.library()
	if lib != null:
		lib.connect("language_changed", _on_language_changed)
		_hooked = true


func _on_language_changed(_lang: String) -> void:
	emit_changed()
