# Repository Guidelines

## Project Structure & Module Organization
The game follows a miniature Flutter architecture. Source code lives in `lib/`, grouped into `screens/` (page widgets), `widgets/` (shared UI elements), and `theme/` (color palette and theming helpers). Assets are stored under `assets/`, with backgrounds in `assets/environment/bg/` and supporting manifests in `assets/environment/manifest.json`. Tests reside in `test/` and mirror the widget being exercised. Reference material, prompts, and production checklists sit inside `docs/`.

```
lib/
  app.dart
  screens/home_screen.dart
  widgets/
assets/
  environment/bg/
docs/
test/widget_test.dart
```

## Build, Test, and Development Commands
- `flutter pub get` — install Dart dependencies and update the local lockfile.
- `flutter run` — launch the demo on a connected device or emulator.
- `flutter test` — execute widget and unit tests; required before every PR.
- `flutter analyze` & `dart format lib test` — static analysis and formatting sweep; run prior to committing.

## Coding Style & Naming Conventions
Use Flutter defaults: two-space indentation, trailing commas in multi-line widget trees, and PascalCase for widget classes. Asset paths adopt snake_case (`bg_interior_main_night@1.6x.png`). Always run `dart format` and ensure `flutter analyze` reports zero issues. Shared colors or dimensions belong in `lib/theme/` so multiple widgets stay in sync.

## Testing Guidelines
Tests use the built-in `flutter_test` package. Name files after the target widget (`home_screen_test.dart`) and describe scenarios in plain language. Add snapshot or interaction tests when UI behaviour changes. Keep coverage focused on user-facing flows; flag gaps in the PR checklist if new features ship without tests.

## Commit & Pull Request Guidelines
Follow Conventional Commits (`feat:`, `fix:`, `chore:`). Each PR should include: summary, testing evidence (`flutter test` output), and screenshots or screen recordings for UI updates. Reference related issues and update `docs/asset_generation.md` or manifests when asset status changes. Request review from a teammate owning the affected area before merging.
