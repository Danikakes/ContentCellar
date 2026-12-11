@tool
extends Control
## The Content Cellar tab: keys on the left, and every language's value for the selected key on the right.
## The layout lives in cellar_editor.tscn, with language_row.tscn and language_entry.tscn for the parts
## that repeat. This script fills them in, wires them up and saves the CellarStack.

const Resolver := preload("../cellar_resolver.gd")
const Style := preload("cellar_style.gd")
const LanguageRow := preload("language_row.tscn")
const LanguageEntry := preload("language_entry.tscn")
const LOGO := "res://addons/content_cellar/logo.svg"

const TYPE_LABELS := {
	"text": "Text", "audio": "Audio", "image": "Image", "video": "Video", "font": "Font", "other": "Other",
}
const TYPE_FILES := {
	"audio": "*.wav,*.ogg,*.mp3 ; Audio files",
	"image": "*.png,*.jpg,*.jpeg,*.webp,*.svg,*.bmp,*.tga,*.ktx,*.dds ; Images",
	"video": "*.ogv ; Ogg Theora video",
	"font": "*.ttf,*.otf,*.woff,*.woff2,*.pfb,*.pfm,*.fnt,*.font ; Fonts",
}
const TYPE_HINTS := {
	"text": "Type each language's line. An empty box falls back to the fallback language.",
	"audio": "Drop a voice line or sound on a language, or click its folder. Play to hear it.",
	"image": "Drop a picture on a language, or click its folder.",
	"video": "Drop an .ogv video on a language, or click its folder.",
	"font": "Drop a font on a language, or click its folder. Use a ContentCellarFont to swap a theme's font.",
	"other": "Older value type. Change the type to one of the others to keep working with this key.",
}

var stack: CellarStack

var _path := ""
var _key := ""
var _dirty := false
var _filter := ""
var _dialog_action := ""
var _confirm_action := Callable()
var _browse_lang := ""
var _rows: Dictionary = {}


func _ready() -> void:
	# When this scene is open for editing, stay inert so nothing set here is saved into it.
	if Engine.is_editor_hint() and is_inside_tree() and get_tree().edited_scene_root == self:
		return
	Style.scale_tree(self)
	_style()
	_wire()
	load_stack(Resolver.stack_path())


## Loads a stack file. An empty path means the one in Project Settings.
func load_stack(path: String) -> void:
	if path.is_empty():
		path = Resolver.stack_path()
	_path = path
	%PathEdit.text = path
	stack = load(path) as CellarStack if ResourceLoader.exists(path) else null
	if stack == null:
		stack = CellarStack.new()
	_key = ""
	_dirty = false
	Resolver.invalidate()
	_refresh_all()


func save_if_dirty() -> void:
	if _dirty:
		_save()


func select_key(key: String) -> void:
	_key = key
	_refresh_all()


# --- setup ---


func _wire() -> void:
	%SaveBtn.pressed.connect(_save)
	%Search.text_changed.connect(func(_t: String) -> void: _rebuild_keys())
	for btn: Button in %Filters.get_children():
		var type: String = btn.get_meta("type", "")
		btn.pressed.connect(func() -> void:
			_filter = type
			_rebuild_keys())
	%KeyTree.set_column_expand(1, false)
	%KeyTree.set_column_custom_minimum_width(1, Style.px(26))
	%KeyTree.item_selected.connect(_on_tree_selected)
	%KeyTree.item_activated.connect(_on_rename_key)
	%AddKey.pressed.connect(_on_add_key)
	%AddLang.pressed.connect(_on_add_lang)
	%PathEdit.text_submitted.connect(func(text: String) -> void: _request_load(text.strip_edges()))
	%LoadBtn.pressed.connect(func() -> void: _request_load(%PathEdit.text.strip_edges()))
	%TypeMenu.get_popup().id_pressed.connect(_on_type_picked)
	%RenameKey.pressed.connect(_on_rename_key)
	%DeleteKey.pressed.connect(_on_delete_key)
	%FileDialog.file_selected.connect(_on_file_picked)
	%KeyDialog.register_text_enter(%DialogEdit)
	%KeyDialog.confirmed.connect(_on_dialog_confirmed)
	%Confirm.confirmed.connect(func() -> void:
		if _confirm_action.is_valid():
			_confirm_action.call()
		_confirm_action = Callable())


## Colours and icons from the editor theme. The layout itself is in the scene.
func _style() -> void:
	for panel: PanelContainer in [%Header, %Sidebar, %Main]:
		panel.add_theme_stylebox_override("panel", Style.panel(self))
	%KeyTree.add_theme_stylebox_override("panel", Style.box(Style.inset(self), Color.TRANSPARENT, 6, 4))
	%Logo.texture = Style.svg(LOGO, 34.0 / 211.8)
	%Logo.modulate = Style.accent(self).lightened(0.3)
	for label: Label in [%Title, %KeyTitle]:
		Style.make_bold(label)
	for label: Label in [%KeysLabel, %LangLabel, %StackLabel]:
		Style.make_bold(label)
		Style.make_dim(label)
	for label: Label in [%Subtitle, %KeyCount, %EmptyState, %Hint]:
		Style.make_dim(label)
	%Dirty.add_theme_color_override("font_color", Style.warning(self))
	Style.style_primary(%SaveBtn)
	%SaveBtn.icon = Style.icon(self, "save", Color.WHITE)
	%Search.right_icon = Style.icon(self, "search")
	for btn: Button in %Filters.get_children():
		var type: String = btn.get_meta("type", "")
		if not type.is_empty():
			btn.icon = Style.icon(self, type)
		Style.style_toggle(btn)
	%AddKey.icon = Style.icon(self, "add")
	%AddLang.icon = Style.icon(self, "add")
	%LoadBtn.icon = Style.icon(self, "folder")
	%RenameKey.icon = Style.icon(self, "edit")
	%DeleteKey.icon = Style.icon(self, "remove")
	for i in CellarStack.TYPES.size():
		var icon := Style.icon(self, CellarStack.TYPES[i])
		%TypeMenu.get_popup().set_item_icon(i, icon)
		%DialogType.set_item_icon(i, icon)


# --- refreshing ---


func _refresh_all() -> void:
	if stack == null:
		return
	if not stack.entries.has(_key):
		_key = ""
	_rebuild_langs()
	_rebuild_keys()
	_rebuild_rows()
	_update_header()


func _update_header() -> void:
	var keys := stack.entries.size()
	var langs := stack.languages.size()
	%Subtitle.text = "%s  ·  %d %s  ·  %d %s" % [
		_path, keys, "key" if keys == 1 else "keys", langs, "language" if langs == 1 else "languages"]
	%Dirty.visible = _dirty


func _rebuild_keys() -> void:
	var tree: Tree = %KeyTree
	tree.clear()
	var root := tree.create_item()
	var search: String = %Search.text.strip_edges().to_lower()
	var shown := 0
	var has_other := false
	for key in stack.keys():
		var k := String(key)
		var type := stack.get_type(k)
		has_other = has_other or type == CellarStack.TYPE_OTHER
		if not _filter.is_empty() and type != _filter:
			continue
		if not search.is_empty() and not k.to_lower().contains(search):
			continue
		var item := root.create_child()
		item.set_text(0, k)
		item.set_metadata(0, k)
		item.set_icon(0, Style.icon(self, type))
		_mark_item(item, k)
		if k == _key:
			item.select(0)
		shown += 1
	if shown == 0:
		var note := root.create_child()
		note.set_text(0, "No keys yet." if stack.entries.is_empty() else "No keys match.")
		note.set_selectable(0, false)
		note.set_selectable(1, false)
		note.set_custom_color(0, Style.dim(self))
	%FilterOther.visible = has_other or _filter == CellarStack.TYPE_OTHER
	var total := stack.entries.size()
	%KeyCount.text = str(total) if shown == total else "%d of %d" % [shown, total]


func _mark_item(item: TreeItem, key: String) -> void:
	var missing := stack.missing_languages(key)
	if missing.is_empty():
		item.set_icon(1, null)
		item.set_tooltip_text(0, key)
		item.set_tooltip_text(1, "")
	else:
		var tip := "Missing in " + ", ".join(missing)
		item.set_icon(1, Style.icon(self, "warning", Style.warning(self)))
		item.set_tooltip_text(0, tip)
		item.set_tooltip_text(1, tip)


func _update_selected_item() -> void:
	var item: TreeItem = %KeyTree.get_selected()
	if item != null and str(item.get_metadata(0)) == _key:
		_mark_item(item, _key)


func _rebuild_langs() -> void:
	_clear(%LangList)
	var total := stack.entries.size()
	for lang in stack.languages:
		var entry := LanguageEntry.instantiate()
		%LangList.add_child(entry)
		var written := roundi(stack.coverage(lang) * total)
		entry.setup(lang, written, total, lang == stack.get_fallback(), stack.languages.size() > 1)
		entry.fallback_pressed.connect(_make_fallback)
		entry.remove_pressed.connect(_on_remove_lang)


func _rebuild_rows() -> void:
	_clear(%Rows)
	_rows.clear()
	var has_key := not _key.is_empty()
	%KeyTitle.text = _key if has_key else "No key selected"
	for node: Control in [%TypeMenu, %RenameKey, %DeleteKey, %RowsScroll, %Status]:
		node.visible = has_key
	%EmptyState.visible = not has_key
	if not has_key:
		%Hint.text = "Click a key to edit it in every language at once."
		return
	var type := stack.get_type(_key)
	%TypeMenu.text = TYPE_LABELS.get(type, "Other")
	%TypeMenu.icon = Style.icon(self, type)
	for lang in stack.languages:
		var row := LanguageRow.instantiate()
		%Rows.add_child(row)
		row.accepts = _accepts.bind(type)
		row.setup(lang, type, (stack.entries[_key] as Dictionary).get(lang), lang == stack.get_fallback())
		row.text_edited.connect(_on_text_edited)
		row.resource_dropped.connect(_set_resource)
		row.browse_pressed.connect(_browse)
		row.clear_pressed.connect(_set_resource.bind(null))
		row.play_pressed.connect(func(stream: AudioStream) -> void:
			%Player.stream = stream
			%Player.play())
		row.stop_pressed.connect(%Player.stop)
		_rows[lang] = row
	_update_fallback_text()
	_update_status()
	%Hint.text = TYPE_HINTS.get(type, "")


## The greyed-out line in empty text boxes and the note under missing files.
func _update_fallback_text() -> void:
	for lang in _rows:
		var row: Node = _rows[lang]
		var source := _fallback_source(lang)
		if row.type == "text":
			row.set_placeholder("Not written yet." if source.is_empty()
				else "Not written yet. Players see the %s line: %s" % [source, str(stack.entries[_key][source])])
		else:
			var value: Variant = (stack.entries[_key] as Dictionary).get(lang)
			row.set_detail(_detail(row.type, value as Resource, source))


func _update_status() -> void:
	var missing := stack.missing_languages(_key)
	if missing.is_empty():
		%Status.text = "Written in every language."
		%Status.add_theme_color_override("font_color", Style.success(self))
	elif missing.has(stack.get_fallback()):
		%Status.text = "Missing in %s, including the fallback, so some players see nothing." % ", ".join(missing)
		%Status.add_theme_color_override("font_color", Style.warning(self))
	else:
		%Status.text = "Missing in %s. Players there see the %s value." % [", ".join(missing), stack.get_fallback()]
		%Status.add_theme_color_override("font_color", Style.warning(self))


# --- editing ---


func _on_tree_selected() -> void:
	var item: TreeItem = %KeyTree.get_selected()
	if item == null or item.get_metadata(0) == null:
		return
	var key := str(item.get_metadata(0))
	if key == _key:
		return
	_key = key
	_rebuild_rows()


func _on_text_edited(lang: String, text: String) -> void:
	var had := stack.has_value(_key, lang)
	stack.set_value(_key, lang, text)
	_mark_dirty()
	_update_fallback_text()
	if stack.has_value(_key, lang) != had:
		_rows[lang].set_filled(not had)
		_update_status()
		_update_selected_item()
		_rebuild_langs()


func _is_proxy(res: Resource) -> bool:
	return res is ContentCellarAudioStream or res is ContentCellarTexture or res is ContentCellarFont


func _accepts(res: Resource, type: String) -> bool:
	return not _is_proxy(res) and CellarStack.fits(type, res)


func _set_resource(lang: String, res: Resource) -> void:
	var type := stack.get_type(_key)
	if res != null:
		if _is_proxy(res):
			%Hint.text = "Pick the file itself, not a cellar proxy."
			return
		if not CellarStack.fits(type, res):
			%Hint.text = "That file isn't %s." % _a_type(type)
			return
	stack.set_value(_key, lang, res)
	if not stack.types.has(_key):
		stack.set_type(_key, type)
	_mark_dirty()
	_rebuild_rows()
	_rebuild_langs()
	_update_selected_item()


func _browse(lang: String) -> void:
	_browse_lang = lang
	var type := stack.get_type(_key)
	var filters := PackedStringArray()
	if TYPE_FILES.has(type):
		filters.append(TYPE_FILES[type])
	filters.append("*.tres,*.res ; Resources")
	%FileDialog.filters = filters
	%FileDialog.title = "Pick %s for %s" % [_a_type(type), lang]
	%FileDialog.popup_file_dialog()


func _on_file_picked(path: String) -> void:
	var res := load(path) as Resource
	if res == null:
		%Hint.text = "Couldn't load that file."
		return
	_set_resource(_browse_lang, res)


func _on_type_picked(id: int) -> void:
	var new_type: String = CellarStack.TYPES[id]
	if _key.is_empty() or new_type == stack.get_type(_key):
		return
	var count := (stack.entries[_key] as Dictionary).size()
	if count == 0:
		_change_type(new_type)
		return
	_ask("Change type", "Change '%s' to %s? Its %d %s will be cleared." % [
		_key, TYPE_LABELS[new_type], count, "value" if count == 1 else "values"], "Change",
		_change_type.bind(new_type))


func _change_type(type: String) -> void:
	stack.set_type(_key, type)
	_mark_dirty()
	_refresh_all()


func _on_add_key() -> void:
	%DialogType.selected = maxi(CellarStack.TYPES.find(_filter), 0)
	_open_dialog("add_key", "Add key", "A unique name, like greeting or voice_hello, and the kind of value it holds.", "", true)


func _on_rename_key() -> void:
	if not _key.is_empty():
		_open_dialog("rename_key", "Rename key", "A new name for '%s'. Code that reads the old name will need updating." % _key, _key, false)


func _on_delete_key() -> void:
	if _key.is_empty():
		return
	_ask("Delete key", "Delete '%s' and every language's value for it?" % _key, "Delete", func() -> void:
		stack.remove_key(_key)
		_key = ""
		_mark_dirty()
		_refresh_all())


func _on_add_lang() -> void:
	_open_dialog("add_lang", "Add language", "A language code, like es, ja or pt_BR. Steam players are matched to it on their own.", "", false)


func _on_remove_lang(lang: String) -> void:
	if stack.languages.size() <= 1:
		return
	_ask("Remove language", "Remove '%s' and every value written in it?" % lang, "Remove", func() -> void:
		stack.remove_language(lang)
		_mark_dirty()
		_refresh_all())


func _make_fallback(lang: String) -> void:
	if lang == stack.get_fallback():
		return
	stack.set_fallback(lang)
	_mark_dirty()
	_refresh_all()
	%Hint.text = "%s is now the fallback language." % lang


func _open_dialog(action: String, title: String, prompt: String, initial: String, show_type: bool) -> void:
	_dialog_action = action
	%KeyDialog.title = title
	%DialogLabel.text = prompt
	%DialogEdit.text = initial
	%DialogType.visible = show_type
	%KeyDialog.reset_size()
	%KeyDialog.popup_centered()
	%DialogEdit.grab_focus()
	%DialogEdit.select_all()


func _on_dialog_confirmed() -> void:
	var text: String = %DialogEdit.text.strip_edges()
	if text.is_empty():
		return
	match _dialog_action:
		"add_key":
			if stack.entries.has(text):
				%Hint.text = "There's already a key called '%s'." % text
				return
			var type: String = CellarStack.TYPES[%DialogType.selected]
			stack.add_key(text, type)
			_key = text
			if not _filter.is_empty() and _filter != type:
				_filter = ""
				%FilterAll.button_pressed = true
			if not text.to_lower().contains(%Search.text.strip_edges().to_lower()):
				%Search.text = ""
		"rename_key":
			if text == _key:
				return
			if stack.entries.has(text):
				%Hint.text = "There's already a key called '%s'." % text
				return
			stack.rename_key(_key, text)
			_key = text
		"add_lang":
			text = text.replace("-", "_")
			if text.contains(" "):
				%Hint.text = "Language codes have no spaces, like en or pt_BR."
				return
			if stack.languages.has(text):
				%Hint.text = "The stack already has %s." % text
				return
			stack.add_language(text)
	_mark_dirty()
	_refresh_all()


func _ask(title: String, text: String, ok: String, action: Callable) -> void:
	%Confirm.title = title
	%Confirm.dialog_text = text
	%Confirm.ok_button_text = ok
	_confirm_action = action
	%Confirm.reset_size()
	%Confirm.popup_centered()


func _request_load(path: String) -> void:
	if not _dirty:
		load_stack(path)
		return
	_ask("Unsaved changes", "Load %s and lose your unsaved changes?" % (path if not path.is_empty() else "the stack"),
		"Load", load_stack.bind(path))


func _save() -> void:
	if stack == null:
		return
	if _path.is_empty():
		_path = Resolver.DEFAULT_STACK_PATH
		%PathEdit.text = _path
	var dir := _path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_recursive_absolute(dir)
	var err := ResourceSaver.save(stack, _path)
	if err != OK:
		%Hint.text = "Couldn't save (error %d)." % err
		return
	stack.take_over_path(_path)
	_dirty = false
	Resolver.invalidate()
	if Engine.is_editor_hint():
		EditorInterface.get_resource_filesystem().update_file(_path)
	_update_header()
	%Hint.text = "Saved to " + _path


func _mark_dirty() -> void:
	_dirty = true
	_update_header()


# --- text helpers ---


## The language a missing value falls back to: its base ("es" for "es_419"), then the fallback.
func _fallback_source(lang: String) -> String:
	var base := lang.get_slice("_", 0)
	if base != lang and stack.has_value(_key, base):
		return base
	var fallback := stack.get_fallback()
	if fallback != lang and stack.has_value(_key, fallback):
		return fallback
	return ""


func _detail(type: String, res: Resource, source: String) -> String:
	if res == null:
		var lead := "Missing, falls back to %s. " % source if not source.is_empty() else ""
		return lead + "Drop a file here or click the folder."
	match type:
		"audio":
			return "%.2f s" % (res as AudioStream).get_length()
		"image":
			var tex := res as Texture2D
			return "%d × %d" % [tex.get_width(), tex.get_height()]
		"font":
			var font_name := (res as Font).get_font_name()
			return font_name if not font_name.is_empty() else "Font"
	return res.get_class()


func _a_type(type: String) -> String:
	match type:
		"audio":
			return "an audio file"
		"image":
			return "an image"
		"video":
			return "a video"
		"font":
			return "a font"
	return "a resource"


func _clear(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
