# Content Cellar: Every Line, in Every Language

**Keep your game's text, voice lines, sounds and pictures in one place, and hand each player their language.**

Content Cellar is a key-and-value content library for Godot 4. Each key has a type (text, audio, image, video or
font) and holds one value of that type per language. You fill it in from a Content Cellar tab next to 2D, 3D and Script.
At startup the game picks a language from Steam, a launch argument or the OS, and `get_content("key")` returns the
right value from then on. It all ships with your game, with no server.

[Get Content Cellar on itch.io](https://danikakes.itch.io/contentcellar){ .md-button .md-button--primary } [Godot Asset Library](https://godotengine.org/asset-library/asset?filter=Content%20Cellar){ .md-button } [Contribute](https://github.com/Danikakes/ContentCellar){ .md-button } [Gumroad](https://danikakes.gumroad.com/l/contentcellar){ .md-button } [More plugins](https://danikakes.dev/){ .md-button }

Content Cellar is free and open source under the MIT Licence.

<div class="grid cards" markdown>

- **[Installation](getting-started/installation.md)**: add Content Cellar to your project.
- **[Your first steps](getting-started/first-steps.md)**: from an empty stack to a line on screen.
- **[Languages and Steam](guides/languages.md)**: how the starting language is picked and matched.
- **[Troubleshooting](reference/troubleshooting.md)**: when something doesn't work as expected.

</div>

## What you get

- A key-and-value stack saved as a `.tres` resource
- Text, audio, image, video and font keys, with one value per language
- A Content Cellar tab that shows every language of a key at once
- Drag and drop from the FileSystem dock, audio playback, image and font previews
- Coverage bars per language and a marker on every key that's missing a translation
- A single `get_content("key")` call at runtime, and `get_text()` for lines with placeholders
- Automatic fallback to your first language when a value is missing
- The starting language from Steam, a launch argument, the OS or your own code
- Steam names like `schinese`, `latam` and `brazilian` matched to your stack's codes
- Texture, audio and font proxies that follow the language in scenes, with no code
- A font proxy that switches your whole theme to a Chinese, Japanese or Korean font
- An inspector key picker for those proxies, fed by the stack

## Requirements

- Godot 4.7 or newer
- GodotSteam, only if you want the language Steam reports

## More from Danikakes

Content Cellar, UE2GD, GoDNA and the rest of my Godot plugins are all on [danikakes.dev](https://danikakes.dev/).
My Unreal tools are on [Fab](https://www.fab.com/sellers/Danikakes).

[Visit danikakes.dev](https://danikakes.dev/){ .md-button } [Danikakes on Fab](https://www.fab.com/sellers/Danikakes){ .md-button }
