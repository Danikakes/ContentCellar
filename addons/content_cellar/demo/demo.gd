extends Control
## Shows off ContentCellar: the same keys, served in whichever language you pick.
## The voice player and the logo use cellar proxy types, so they follow the language on their own.

const DEMO_STACK := "res://addons/content_cellar/demo/demo_stack.tres"


func _ready() -> void:
	# The demo brings its own stack, so it runs in any project whatever the Stack Path setting says.
	ContentCellar.load_stack(DEMO_STACK)
	# No tag: the language comes from a --language= launch argument, Steam, or the OS.
	ContentCellar.setup()
	ContentCellar.language_changed.connect(func(_lang: String) -> void: _refresh())
	%EnBtn.pressed.connect(func() -> void: ContentCellar.set_language("en"))
	%EsBtn.pressed.connect(func() -> void: ContentCellar.set_language("es"))
	%VoiceBtn.pressed.connect(func() -> void: %Player.play())
	_refresh()


func _refresh() -> void:
	%Greeting.text = str(ContentCellar.get_content_or("greeting", ""))
	%Farewell.text = str(ContentCellar.get_content_or("farewell", ""))
