# Scripting API

## ContentCellar

The autoload. Enabling the plugin adds it.

| Method | What it does |
|---|---|
| `setup(tags := {})` | Picks the starting language. See [Languages and Steam](../guides/languages.md) |
| `set_language(code)` | Switches language and emits `language_changed` |
| `get_language()` | The active language code |
| `get_content(key)` | The key's value in the active language, or `null` when the key isn't in the stack |
| `get_content_or(key, default)` | The same, or `default` when it's missing |
| `get_text(key, values := {})` | A text key as a `String`, with `{placeholders}` filled in from `values`. Empty when missing |
| `has_content(key)` | `true` when the stack has the key |
| `load_stack(path)` | Loads a different stack file |
| `launch_language()` | The `--language=` launch argument, or `""` |
| `steam_language()` | The language GodotSteam reports, or `""` |

| Signal | When |
|---|---|
| `language_changed(lang)` | The language changed |

| Property | What it is |
|---|---|
| `stack` | The loaded `CellarStack` |

## CellarStack

The resource the Content Cellar tab saves. You can also build or change one in code.

| Member | What it does |
|---|---|
| `languages` | Language codes. The first one is the fallback |
| `entries` | `key -> { language -> value }` |
| `types` | `key -> type`: `text`, `audio`, `image`, `video` or `font` |
| `add_key(key, type := "text")` | Adds a key of a type |
| `get_type(key)`, `set_type(key, type)` | Reads or changes a key's type. Changing it clears values that don't fit |
| `get_fallback()`, `set_fallback(lang)` | Reads or changes the fallback language |
| `missing_languages(key)` | The languages a key has no value in |
| `coverage(lang)` | The share of keys written in a language, from `0.0` to `1.0` |
| `get_value(key, lang)` | The value for a language, its base, or the fallback |
| `set_value(key, lang, value)` | Sets one language's value. `null` or empty text clears it |
| `has_value(key, lang)` | `true` when that language has its own value |
| `remove_key(key)`, `rename_key(old, new)` | Manage keys |
| `add_language(lang)`, `remove_language(lang)` | Manage languages. The last language can't be removed |
| `keys()` | Every key, sorted |

## Proxies

| Class | Extends | Property |
|---|---|---|
| `ContentCellarTexture` | `Texture2D` | `key`: a key that holds images |
| `ContentCellarAudioStream` | `AudioStream` | `key`: a key that holds audio |
| `ContentCellarFont` | `FontVariation` | `key`: a key that holds fonts |

See [Proxy textures, audio and fonts](../guides/proxies.md).

## Project setting

| Setting | Default |
|---|---|
| `content_cellar/general/stack_path` | `res://content/content_stack.tres` |
