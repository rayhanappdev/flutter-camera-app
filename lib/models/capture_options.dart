import 'package:camera/camera.dart';

/// Photo vs video capture.
enum CaptureMode {
  photo('Photo'),
  video('Video');

  const CaptureMode(this.label);
  final String label;
}

/// Flash behaviour, mirroring the camera plugin's [FlashMode].
enum FlashSetting {
  off('Off', FlashMode.off),
  auto('Auto', FlashMode.auto),
  always('On', FlashMode.always),
  torch('Torch', FlashMode.torch);

  const FlashSetting(this.label, this.pluginMode);
  final String label;
  final FlashMode pluginMode;

  FlashSetting get next =>
      FlashSetting.values[(index + 1) % FlashSetting.values.length];

  static FlashSetting fromName(String? name) => FlashSetting.values.firstWhere(
    (f) => f.name == name,
    orElse: () => FlashSetting.off,
  );
}

/// Self-timer delay before a photo is taken.
enum TimerSetting {
  off('Off', 0),
  threeSeconds('3s', 3),
  tenSeconds('10s', 10);

  const TimerSetting(this.label, this.seconds);
  final String label;
  final int seconds;

  TimerSetting get next =>
      TimerSetting.values[(index + 1) % TimerSetting.values.length];

  static TimerSetting fromName(String? name) => TimerSetting.values.firstWhere(
    (t) => t.name == name,
    orElse: () => TimerSetting.off,
  );
}

/// Composition guide drawn over the preview (visual guide only; the saved
/// photo keeps the sensor's full frame).
enum AspectGuide {
  full('Full', null),
  fourThree('4:3', 4 / 3),
  sixteenNine('16:9', 16 / 9),
  square('1:1', 1.0);

  const AspectGuide(this.label, this.ratio);
  final String label;

  /// Width / height, or null for the full preview.
  final double? ratio;

  AspectGuide get next =>
      AspectGuide.values[(index + 1) % AspectGuide.values.length];

  static AspectGuide fromName(String? name) => AspectGuide.values.firstWhere(
    (a) => a.name == name,
    orElse: () => AspectGuide.full,
  );
}

/// Capture resolution, mirroring the plugin's [ResolutionPreset].
enum ResolutionSetting {
  low('Low', ResolutionPreset.low),
  medium('Medium', ResolutionPreset.medium),
  high('High', ResolutionPreset.high),
  veryHigh('Very high', ResolutionPreset.veryHigh),
  ultraHigh('Ultra high', ResolutionPreset.ultraHigh),
  max('Max', ResolutionPreset.max);

  const ResolutionSetting(this.label, this.preset);
  final String label;
  final ResolutionPreset preset;

  static ResolutionSetting fromName(String? name) => ResolutionSetting.values
      .firstWhere((r) => r.name == name, orElse: () => ResolutionSetting.high);
}

/// Gallery filter chips.
enum GalleryFilter {
  all('All'),
  photos('Photos'),
  videos('Videos'),
  favourites('Favourites');

  const GalleryFilter(this.label);
  final String label;
}
