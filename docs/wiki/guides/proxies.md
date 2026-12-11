# Proxy textures, audio and fonts

Proxies let a scene follow the language with no code. Assign one to a texture or stream slot, pick a key, and it
shows or plays that key's value in the active language.

## ContentCellarTexture

Use it in any texture slot: `TextureRect`, `Sprite2D`, a button icon and so on. It redraws when the language
changes.

1. Select the node and click its **Texture** slot.
2. Choose **New ContentCellarTexture**.
3. Click the texture to open it, then pick a key from the **Key** menu.

The menu lists the keys that hold an image. Under it, a line shows what each language holds, and which ones fall
back.

## ContentCellarAudioStream

Use it in any `AudioStreamPlayer`, `AudioStreamPlayer2D` or `AudioStreamPlayer3D`. Each time the player starts, it
plays the key's stream in the active language. A sound that's already playing finishes in the language it started
in.

The **Key** menu lists the keys that hold audio.

## ContentCellarFont

Use it as a theme's default font, or in any font slot. It draws with the font the key holds in the active
language, and swaps when the language changes. This is the easy way to give Chinese, Japanese or Korean players a
font that has their characters.

1. Add a **Font** key in the Content Cellar tab and give each language a font. Languages without one fall back.
2. Open your theme, click **Default Font** and choose **New ContentCellarFont**.
3. Click the font to open it, then pick the key from the **Key** menu.

Every control that uses the theme now follows the language. The font it resolves to is never saved into the
theme, so the theme file stays the same whichever language you last ran.

## In code

```gdscript
var portrait := ContentCellarTexture.new()
portrait.key = "face"
$Portrait.texture = portrait

var voice := ContentCellarAudioStream.new()
voice.key = "voice_hello"
$Voice.stream = voice

var ui_font := ContentCellarFont.new()
ui_font.key = "ui_font"
theme.default_font = ui_font
```

In the editor, proxies show your fallback language. In the running game, they use the language `setup()` or
`set_language()` picked.
