# Changelog

## 0.1.0

- **First release.** A key-and-value stack with one value per language, edited from the Content Cellar tab
- **Steam languages.** `setup()` reads the game language from GodotSteam or a `--language=` launch argument
- **Five key types.** Text, audio, image, video and font, each checked when you add a file
- **Proxies.** `ContentCellarTexture`, `ContentCellarAudioStream` and `ContentCellarFont` follow the language with no code
- **Content Cellar tab.** Every language of a key at once, drag and drop, previews and coverage per language
