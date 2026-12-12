# Installation

## Requirements

- Godot 4.7 or newer

## Install

1. Download Content Cellar from [itch.io](https://danikakes.itch.io/content-cellar) or the [Godot Asset Store](https://store.godotengine.org/asset/danikakes/content-cellar/).
2. Copy the `addons/content_cellar/` folder into your project's `addons/` folder.
3. In Godot, open **Project > Project Settings > Plugins** and enable **Content Cellar**.

Enabling it adds the `ContentCellar` autoload and a **Content Cellar** tab at the top of the editor, next to **2D**, **3D**
and **Script**.

## Where your content is saved

Content Cellar reads one stack file. It's `res://content/content_stack.tres` unless you change
**Project Settings > Content Cellar > General > Stack Path**. The Content Cellar tab creates the file the first time you
save.

!!! tip "Updating"
    Close Godot, replace the `addons/content_cellar/` folder, then open the project again. Your stack lives
    outside that folder, so it isn't touched.

Next: [Your first steps](first-steps.md).
