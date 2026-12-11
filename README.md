# Content Cellar

Keep every line, voice clip, sound and picture your game uses in one place, and hand each player the right language. Content Cellar is a key-and-value content library for Godot 4, with an editor tab built in.

Content lives in a plain resource file. Each key has a type (text, audio, image, video or font) and holds one value of that type in each language you add. At runtime the game picks a language once, then `get_content("key")` returns the right value. No server and no network: it all ships with your game.

## What you get

- A key-and-value stack saved as a `.tres` resource
- Text, audio, image, video and font keys, with one value per language
- A Content Cellar tab next to 2D, 3D and Script that shows every language of a key at once
- Drag and drop from the FileSystem dock, audio playback, image and font previews
- Coverage bars per language and a marker on every key that's missing a translation
- A single `get_content("key")` call at runtime, and `get_text()` for lines with `{placeholders}`
- Automatic fallback to your first language when a translation is missing
- Language setup from Steam, a launch argument, the OS, or your own code
- Steam names like `schinese`, `latam` and `brazilian` matched to your stack's codes
- Texture, audio and font proxies that follow the active language, including a theme's whole font
- An inspector key picker for those proxies, fed by the stack

## How it works

1. Enable the plugin and open the **Content Cellar** tab.
2. Add languages and keys, then fill in each key's value per language. Drop files straight from the FileSystem dock.
3. Save the stack.
4. At startup, let Content Cellar pick the language:

```gdscript
ContentCellar.setup()                       # Steam, a launch argument, or the OS
ContentCellar.setup({"language": "es"})     # or a code you choose
```

5. Read content anywhere:

```gdscript
$Label.text = ContentCellar.get_content("greeting")
$Voice.stream = ContentCellar.get_content("voice_hello")
$Portrait.texture = ContentCellar.get_content("face")
$Score.text = ContentCellar.get_text("score", {"points": 12})   # "You scored {points}"
```

If a key has no value in the active language, Content Cellar falls back to the first language in the stack. `get_content_or("key", default)` lets you pick your own fallback instead, and `has_content("key")` tells you whether a key exists.

## Steam

With no tag, `setup()` takes the first language it finds:

1. A `--language=` launch argument, such as `--language=latam`. You can set it in Steam's launch options.
2. The game language Steam reports, when [GodotSteam](https://godotsteam.com/) is installed. Call `setup()` after Steam starts up.
3. The OS language.

Steam names its languages its own way, so Content Cellar matches them to your stack:

| Steam | Stack has | Plays |
|---|---|---|
| `brazilian` | `pt_BR` | `pt_BR` |
| `portuguese` | only `pt_BR` | `pt_BR` |
| `latam` | only `es` | `es` |
| `schinese` | `zh_CN` | `zh_CN` |
| `german` | no German | your fallback language |

Codes match in any spelling, so `pt-BR`, `pt_br` and `PT_BR` are the same. You can also pass a Steam name yourself: `ContentCellar.setup({"language": Steam.getCurrentGameLanguage()})`.

## Proxy types

Three proxy resources let scenes follow the language without any code. `ContentCellarTexture` draws whatever its key holds in the active language, `ContentCellarAudioStream` plays it, and `ContentCellarFont` draws text with it. Set a `ContentCellarFont` as your theme's default font and the whole UI switches to your Japanese or Chinese font with the language. Assign them to any texture or stream slot, in the inspector or in code:

```gdscript
var portrait := ContentCellarTexture.new()
portrait.key = "face"
$Portrait.texture = portrait
```

Select a proxy in the inspector and its `key` property becomes a picker fed by the stack (audio keys for streams, image keys for textures, font keys for fonts), with a line showing what each language holds. The proxies follow language changes while the game runs.

## Install

Copy `addons/content_cellar` into your project's `addons/` folder, then enable **Content Cellar** in Project Settings → Plugins. Enabling it adds the `ContentCellar` autoload and the Content Cellar tab for you.

Point it at your stack in **Project Settings → Content Cellar → General → Stack Path**. It defaults to `res://content/content_stack.tres`, and the Content Cellar tab creates it on first save.

## Demo

This repo is also a small demo project. Open it in Godot and run it: the same keys appear in English and Spanish, with a voice line and an image, and buttons to switch language. The demo brings its own stack (`addons/content_cellar/demo/demo_stack.tres`), so it also runs from the plugin folder alone.

## Tests

```sh
godot --headless --path . res://tests/tests.tscn                          # runtime
godot --headless --editor --path . --script res://tests/editor_checks.gd  # Content Cellar tab and inspector
```

## Requirements

- Godot 4.7 or newer (built and tested on 4.7.2)

## License

MIT. See [LICENSE](LICENSE).
