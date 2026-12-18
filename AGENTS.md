# Agent guidelines

Rules for AI coding agents working on **Thronglets: Infinite**. Architecture lives in [ARCHITECTURE.md](ARCHITECTURE.md); setup and checks in [DEVELOPMENT.md](DEVELOPMENT.md).

## Visuals live in scenes, not code

Build anything graphic (UI, HUD panels, popups, effects, sprites, layout) as a `.tscn` scene under `scenes/`, so it can be tuned visually in the Godot editor.

- Set positions, sizes, anchors, margins, colors, fonts, textures and theme overrides as node properties in the scene.
- If a scene for that element already exists, extend it instead of creating another one.
- Scripts instantiate the scene, connect signals and drive runtime behaviour. They do not build node trees with `Node.new()` / `add_child()` for static visuals, and they do not hold visual constants (pixel offsets, colors, font sizes) that could live in the scene.
- When a value must change at runtime, expose it with `@export` or a theme property so the default is still editable in the editor.
- When changing existing code that builds visuals by hand, move it into a scene as part of the change, or flag it if that is out of scope.
