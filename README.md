# LensBD — Flutter Camera App

A full-featured camera app built with Flutter: live photo filters that are
**baked into the saved photo**, video recording, zoom & exposure control,
self-timer, composition guides and a built-in gallery — everything stored
privately on the device, no account and no cloud.

Built by **Md Rabbi Rayhan**.

## Features

### Camera
- Live preview with front/back camera switching
- Photo capture and video recording (with elapsed-time indicator)
- Flash modes: off, auto, on, torch
- Pinch-to-zoom plus a zoom slider with quick presets (0.5x / 1x / 2x / max)
- Tap-to-focus and tap-to-expose with an animated focus ring
- Exposure-offset (EV) slider, bounded by the device's real range
- Resolution presets: low, medium, high, very high, ultra high, max
- Self-timer (off / 3s / 10s) with a big countdown overlay, tap to cancel
- Rule-of-thirds grid toggle
- Aspect-ratio composition guides: full, 4:3, 16:9, 1:1
- Animated shutter button, haptic + flash feedback, last-capture thumbnail
- Graceful states: no camera found, permission denied (with retry),
  loading — and the camera is released/reopened on app pause/resume

### Filters
Seven filters — **None, Vivid, Mono, Warm, Cool, Vintage, Fade** — shown
live on the preview through a colour matrix and then actually applied to
the saved JPEG with the [`image`](https://pub.dev/packages/image) package
(brightness/contrast/saturation, per-channel offsets, grayscale, sepia),
respecting EXIF orientation. If processing ever fails, the original photo
is kept.

### Gallery
- Captures saved to the app documents directory (`photos/` and `videos/`)
- Grid with photo thumbnails and video tiles (duration + size badges)
- Filter chips: All / Photos / Videos / Favourites
- Storage statistics: photo, video and favourite counts + total size
- Detail screen: pinch-zoom photo view, metadata (date, size, dimensions,
  filter used, file location), favourite toggle, delete with confirmation
- Favourites and metadata persist across restarts

### Settings
- Theme: system / light / dark (Material 3)
- Default grid on/off, default self-timer, resolution preset,
  default filter, shutter feedback toggle
- Storage summary and an About section
- Settings persist as JSON in the documents directory

## Screenshots

| Camera | Gallery | Settings |
| --- | --- | --- |
| _Add screenshot_ | _Add screenshot_ | _Add screenshot_ |

## Tech stack

- **Flutter** (Material 3) + **Dart**
- [`camera`](https://pub.dev/packages/camera) — preview, photo/video capture
- [`provider`](https://pub.dev/packages/provider) — state management
- [`path_provider`](https://pub.dev/packages/path_provider) — documents directory
- [`image`](https://pub.dev/packages/image) — baking filters into saved photos
- [`intl`](https://pub.dev/packages/intl) — date formatting

## Project structure

```
lib/
├── main.dart                  # Entry point (portrait lock)
├── app.dart                   # Service/provider wiring + bootstrap
├── theme/
│   ├── app_colors.dart        # Brand colours
│   └── app_theme.dart         # Material 3 light/dark themes
├── models/
│   ├── app_settings.dart      # Persisted user preferences
│   ├── capture_options.dart   # Mode/flash/timer/aspect/resolution enums
│   ├── media_item.dart        # Captured media + storage stats
│   └── photo_filter.dart      # Filter matrices + adjustment values
├── services/
│   ├── camera_service.dart    # camera plugin wrapper + error mapping
│   ├── filter_service.dart    # Bakes filters into saved JPEGs
│   ├── media_service.dart     # Saves/deletes captures, reads metadata
│   └── storage_service.dart   # JSON persistence + media folders
├── providers/
│   ├── camera_provider.dart   # Camera UI state, countdown, recording
│   ├── gallery_provider.dart  # Gallery items, filters, favourites
│   └── settings_provider.dart # Settings state
├── screens/
│   ├── home_shell.dart        # Bottom navigation (Camera/Gallery/Settings)
│   ├── camera_screen.dart     # Preview + all capture controls
│   ├── gallery_screen.dart    # Grid, stats, filter chips
│   ├── media_detail_screen.dart
│   └── settings_screen.dart
├── widgets/
│   ├── aspect_guide_overlay.dart
│   ├── camera_top_bar.dart
│   ├── countdown_overlay.dart
│   ├── empty_state.dart
│   ├── filter_strip.dart
│   ├── focus_indicator.dart
│   ├── grid_overlay.dart
│   ├── media_tile.dart
│   ├── mode_switch.dart
│   ├── recording_indicator.dart
│   ├── section_header.dart
│   ├── shutter_button.dart
│   └── zoom_control.dart     # Zoom + exposure panel
└── utils/
    ├── constants.dart
    ├── file_utils.dart
    └── formatters.dart
test/                          # Unit + widget tests (58 tests)
```

## How to run

```bash
git clone https://github.com/rayhanappdev/flutter-camera-app.git
cd flutter-camera-app
flutter pub get
flutter run          # on a real device for the full camera experience
```

Run the tests and static analysis:

```bash
flutter analyze
flutter test
```

## Permissions

- **Android** — `CAMERA` and `RECORD_AUDIO` are declared in
  `android/app/src/main/AndroidManifest.xml`.
- **iOS** — `NSCameraUsageDescription` and `NSMicrophoneUsageDescription`
  are set in `ios/Runner/Info.plist`.

The camera plugin asks the user at runtime; if permission is denied, LensBD
explains what happened and offers a Retry button. On devices or emulators
without a camera, the app still opens and the gallery/settings work.

## Notes & limitations

- Aspect-ratio guides are composition aids; the saved photo keeps the
  sensor's full frame.
- Videos are stored in the app gallery folder; the detail screen shows
  their metadata (open them with the device video player to watch).
- Media lives in the app's private documents directory, not the system
  gallery.

## Author

**Md Rabbi Rayhan** — Flutter developer from Bangladesh.

## License

MIT — see [LICENSE](LICENSE).
