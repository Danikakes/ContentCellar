# Your first steps

By the end of this page, a label in your game shows a greeting in English or Spanish.

## Fill in the stack

1. Open the **Content Cellar** tab at the top of the editor.
2. Next to **Languages** in the sidebar, click **+** and type `es`. The stack now has `en` and `es`.
3. Click **Add key**, name it `greeting`, leave the type on **Text** and click **OK**.
4. Every language gets its own box. Type `Hello!` in the `en` box and `¡Hola!` in the `es` box.
5. Click **Save**, or press ++ctrl+s++.

An empty box shows, greyed out, the line players will see instead. A warning marker next to a key means a
language is missing it, and the bars under **Languages** show how much of each language is written. The star
marks the fallback language. Click another language's star to make it the fallback.

For a voice line, picture, video or font, pick that type when you add the key. Then drag a file from the
FileSystem dock onto a language, or click its folder button. Audio keys get **Play** and **Stop** buttons, images
show a preview, and fonts show a sample line.

## Read it in your game

Pick the language once at startup, then read content anywhere:

```gdscript
func _ready() -> void:
    ContentCellar.setup()   # Steam, a launch argument, or the OS
    $Label.text = ContentCellar.get_content("greeting")
```

For lines with something to fill in, write `{placeholders}` in the Content Cellar tab and use `get_text()`:

```gdscript
# "You scored {points}" in the stack
$Score.text = ContentCellar.get_text("score", {"points": 12})
```

To follow language changes while the game runs, listen for `language_changed`:

```gdscript
ContentCellar.language_changed.connect(func(_lang: String) -> void:
    $Label.text = ContentCellar.get_content("greeting"))
```

## Try the demo

Open `addons/content_cellar/demo/demo.tscn` and run it. It shows text, a voice line and an image in English and
Spanish, with buttons to switch.

Next: [Languages and Steam](../guides/languages.md).
