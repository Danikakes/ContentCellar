# Troubleshooting

## Everything shows in English, not the player's language

The language comes from the first of these that's set: your tag, a `--language=` launch argument, Steam, then the
OS. Print `ContentCellar.get_language()` after `setup()` to see what was picked. If you use GodotSteam, call
`setup()` after Steam starts up. If the language isn't in your stack, values come from the fallback language.

## `get_content()` returns null

The key isn't in the stack. Check the spelling in the Content Cellar tab, and check that **Stack Path** in Project Settings
points at the file you saved.

## A language shows the fallback value

That key has no value in that language. In the Content Cellar tab, a warning next to the key lists the languages it's missing in.

## A proxy's Key menu is empty

The menu only lists keys whose values match the proxy: images for `ContentCellarTexture`, audio for
`ContentCellarAudioStream` and fonts for `ContentCellarFont`. Give the key a value in at least one language, then
save.

## A file won't drop onto a language

The file has to match the key's type: an image on an image key, a font on a font key and so on. Videos must be
Ogg Theora (`.ogv`), the format Godot plays. To change what a key holds, use the type button next to its name.

## The Content Cellar tab is missing

Enable **Content Cellar** in **Project > Project Settings > Plugins**.

## Still stuck?

Ask on the [Discord server](https://discord.gg/vKyVXppN75) with your Godot version and what you tried.
