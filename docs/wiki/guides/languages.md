# Languages and Steam

Content Cellar picks one language at startup and matches it to your stack, so a Steam name like `brazilian` finds
your `pt_BR` values.

## Picking the language

Call `setup()` once, early, for example in your first scene's `_ready()`. With no tag, it takes the first
language it finds:

1. A `--language=` launch argument, such as `--language=latam`
2. The game language Steam reports, when [GodotSteam](https://godotsteam.com/) is installed and Steam is running
3. The OS language

```gdscript
ContentCellar.setup()
```

You can also choose it yourself, for example from a saved setting:

```gdscript
ContentCellar.setup({"language": "es"})
```

A tag can be named `language`, `lang` or `locale`. A blank tag is skipped, so passing an empty saved setting still
falls through to Steam and the OS.

!!! tip "Steam"
    Start Steam before you call `setup()`, so GodotSteam has the game language ready. To test a language without
    changing your Steam settings, add `--language=german` to the game's launch options in Steam.

## How a language is matched

Steam names its languages its own way, and codes come in many spellings. Content Cellar matches whatever it's given
to a language in your stack:

| Given | Stack has | Uses |
|---|---|---|
| `brazilian` | `pt_BR` | `pt_BR` |
| `portuguese` | only `pt_BR` | `pt_BR` |
| `latam` | `es_419` | `es_419` |
| `latam` | only `es` | `es` |
| `schinese` | `zh_CN` | `zh_CN` |
| `koreana` | `ko` | `ko` |
| `pt-br`, `PT_BR` | `pt_BR` | `pt_BR` |
| `en_US` | `en` | `en` |
| `german` | no German | your fallback language |

It tries the exact language first, then its base (`es_419` to `es`), then a regional language with the same base
(`pt` to `pt_BR`). If your stack uses Steam names as its codes, they match as they are.

## Steam language names

| Steam | Code | Steam | Code |
|---|---|---|---|
| `arabic` | `ar` | `japanese` | `ja` |
| `bulgarian` | `bg` | `koreana` | `ko` |
| `schinese` | `zh_CN` | `norwegian` | `no` |
| `tchinese` | `zh_TW` | `polish` | `pl` |
| `czech` | `cs` | `portuguese` | `pt` |
| `danish` | `da` | `brazilian` | `pt_BR` |
| `dutch` | `nl` | `romanian` | `ro` |
| `english` | `en` | `russian` | `ru` |
| `finnish` | `fi` | `spanish` | `es` |
| `french` | `fr` | `latam` | `es_419` |
| `german` | `de` | `swedish` | `sv` |
| `greek` | `el` | `thai` | `th` |
| `hungarian` | `hu` | `turkish` | `tr` |
| `indonesian` | `id` | `ukrainian` | `uk` |
| `italian` | `it` | `vietnamese` | `vi` |

## Missing values

When a key has no value in the active language, you get the value in your first language, the fallback. The
Content Cellar tab marks these with an empty dot. Clearing a text box counts as missing, so that key falls back too.

To choose a different fallback for one call, use `get_content_or("key", default)`.

## Switching while the game runs

Call `set_language()` from a settings menu. It emits `language_changed`, and the
[proxies](proxies.md) follow on their own.

```gdscript
ContentCellar.set_language("es")
```
