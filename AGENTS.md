# Repository Guidelines

## Project Structure & Module Organization
永远使用简体中文进行思考和对话,包括提交信息和文档内容。

The Flutter client lives in `lib/`, split into `screens/` (page flows), `widgets/` (shared UI building blocks), and `theme/` (color and typography helpers). Assets sit under `assets/`: character sprites in `assets/characters/`, configuration JSON in `assets/config/`, and environments in `assets/environment/`. Tests mirror their targets under `test/`. Reference specs, prompts, and asset manifests are stocked in `docs/`.

```
lib/
  screens/home_screen.dart
  widgets/npc_walker.dart
assets/
  characters/npc/npc-01.png
  config/npcs.json
docs/
test/widget_test.dart
```

## Build, Test, and Development Commands
- `flutter pub get` — refresh dependencies and regenerate `pubspec.lock`.
- `flutter run` — boot the demo on a simulator or device; validates asset wiring.
- `flutter test` — execute widget/unit suites; required before opening a PR.
- `flutter analyze` & `dart format lib test` — lint + format sweep; run after every code touch.

## Coding Style & Naming Conventions
Stick to Flutter defaults: two-space indentation, trailing commas in multiline widget trees, PascalCase classes, camelCase methods, and snake_case assets (`wizard_customer_walk.png`). Keep gameplay colors, paddings, and font sizes centralized in `lib/theme/`. Sprite sheets must be `128x192` PNG-32 with 32x48 frames ordered ↓←→↑.

## Testing Guidelines
Use `flutter_test` with descriptive `testWidgets` blocks. Name files `<widget>_test.dart`. Target user-facing flows: e.g., verify `NpcWalker` renders once sprites are loaded or that debug menus appear. Snapshot/Golden tests belong in `test/` alongside the widget.

## Commit & Pull Request Guidelines
Adopt Conventional Commits (`feat:`, `fix:`, `chore:`). PRs need: summary bullets, proof of `flutter test`, `flutter analyze`, relevant screenshots for UI tweaks, and links to issues or docs touched (e.g., `docs/asset_generation.md`). Update NPC configs and manifests whenever sprite paths or paths change.

## Debug & Path Recording
Use the HomeScreen「调试工具」菜单 to record NPC paths. Start recording, click scene points to log design-space offsets, then copy the generated list. Saved paths live in `assets/config/npc_paths.json`. Keep shared routes orthogonal-friendly so `NpcWalker` can expand them without diagonal drift.
