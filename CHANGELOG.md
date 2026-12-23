# Changelog

All notable changes to LensBD are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.0.0] - 2026-12-23

### Added
- Live camera preview with front/back switching, photo capture and
  video recording with an elapsed-time indicator.
- Flash modes (off/auto/on/torch), pinch + slider zoom with presets,
  tap-to-focus/expose, exposure-offset slider and resolution presets.
- Self-timer (3s/10s) with countdown overlay, rule-of-thirds grid and
  4:3 / 16:9 / 1:1 aspect-ratio composition guides.
- Seven live photo filters (None, Vivid, Mono, Warm, Cool, Vintage,
  Fade) baked into the saved JPEG via the `image` package.
- Built-in gallery: grid, All/Photos/Videos/Favourites filters, storage
  statistics, detail view with metadata, favourites and delete.
- Settings: system/light/dark theme, camera defaults, shutter feedback,
  storage summary and About section — persisted as JSON on device.
- Graceful no-camera and permission-denied states with retry; camera
  released/reopened on app pause/resume.
- Android camera/microphone permissions and iOS usage descriptions.
- Unit and widget test suite (58 tests).
