# Contributing to LensBD

Thanks for your interest in improving LensBD!

## Getting started

1. Fork the repository and clone your fork.
2. Run `flutter pub get`.
3. Run the app on a real device for camera work: `flutter run`.
   (Emulators without a camera still exercise the gallery/settings and
   the no-camera state.)

## Before you open a pull request

- `flutter analyze` must report no issues.
- `flutter test` must pass; add tests for new logic (models, services,
  providers) and keep the widget smoke test green.
- Format code with `dart format lib test`.
- Keep the layered structure: `models/` → `services/` → `providers/` →
  `screens/`/`widgets/`. Widgets should not talk to plugins directly.
- Never commit API keys, signing files or personal media.

## Pull requests

- One feature or fix per PR, with a clear title
  (e.g. `feat: add burst mode`, `fix: zoom resets after lens switch`).
- Describe what changed, why, and how you tested it (device model and
  Android/iOS version help a lot for camera changes).
- Screenshots or a short screen recording are welcome for UI changes.

## Reporting bugs

Open an issue with your device, OS version, steps to reproduce and what
you expected to happen. Camera bugs vary a lot by device, so the model
name matters.

— Md Rabbi Rayhan
