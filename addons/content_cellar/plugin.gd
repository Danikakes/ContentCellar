@tool
extends EditorPlugin
## Adds the Content Cellar tab to the editor's main screen, next to 2D, 3D and Script.

const Resolver := preload("cellar_resolver.gd")
const Style := preload("editor/cellar_style.gd")
const LOGO := "res://addons/content_cellar/logo.svg"
const AUTOLOAD_NAME := "ContentCellar"
const AUTOLOAD_PATH := "res://addons/content_cellar/content_cellar.gd"

var _panel: Control
var _scroll: ScrollContainer
var _inspector: EditorInspectorPlugin


## The autoload is added when the plugin is turned on and removed when it is turned off, not on
## every editor start, so project.godot only changes when you toggle the plugin.
func _enable_plugin() -> void:
	add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)


func _disable_plugin() -> void:
	remove_autoload_singleton(AUTOLOAD_NAME)


func _enter_tree() -> void:
	_panel = preload("editor/cellar_editor.tscn").instantiate()
	# Inside the scroll wrapper, overflow must grow right/down from the top-left
	# corner; the scene's grow-both anchors would centre it and clip both ends.
	_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	# Narrow main-screen areas scroll sideways instead of clipping the dashboard.
	_scroll = DashboardScroll.new()
	_scroll.name = "CellarScroll"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	EditorInterface.get_editor_main_screen().add_child(_scroll)
	_scroll.add_child(_panel)
	_scroll.visible = false
	_panel.visible = false
	_inspector = preload("editor/cellar_inspector.gd").new()
	add_inspector_plugin(_inspector)
	_add_setting()


func _exit_tree() -> void:
	if _inspector != null:
		remove_inspector_plugin(_inspector)
		_inspector = null
	if _scroll != null:
		_scroll.queue_free()
		_scroll = null
		_panel = null


func _has_main_screen() -> bool:
	return true


func _get_plugin_name() -> String:
	return "Content Cellar"


## The shelf logo, drawn at the size of the other main screen icons.
func _get_plugin_icon() -> Texture2D:
	return Style.svg(LOGO, 16.0 / 211.8)


func _make_visible(visible: bool) -> void:
	# Hide the wrapper too: a visible empty scroll container would eat mouse
	# input meant for the 2D/3D viewport underneath.
	if _scroll != null:
		_scroll.visible = visible
	if _panel != null:
		_panel.visible = visible


func _save_external_data() -> void:
	if _panel != null:
		_panel.save_if_dirty()


func _add_setting() -> void:
	if not ProjectSettings.has_setting(Resolver.SETTING_STACK_PATH):
		ProjectSettings.set_setting(Resolver.SETTING_STACK_PATH, Resolver.DEFAULT_STACK_PATH)
	ProjectSettings.set_initial_value(Resolver.SETTING_STACK_PATH, Resolver.DEFAULT_STACK_PATH)
	ProjectSettings.add_property_info({
		"name": Resolver.SETTING_STACK_PATH,
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_FILE,
		"hint_string": "*.tres",
	})


class DashboardScroll:
	extends ScrollContainer

	## A plain ScrollContainer reports its child's minimum size, which would keep
	## the dashboard wider than a narrow main-screen area. Report none so the
	## scrollbar takes over instead of clipping.
	func get_minimum_size() -> Vector2:
		return Vector2.ZERO
