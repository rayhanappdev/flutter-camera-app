import 'package:material_ui/material_ui.dart';

import 'capture_options.dart';

/// User preferences, persisted as JSON in the documents directory.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.gridEnabled = true,
    this.defaultTimer = TimerSetting.off,
    this.resolution = ResolutionSetting.high,
    this.shutterFeedback = true,
    this.defaultFilterId = 'none',
  });

  final ThemeMode themeMode;

  /// Rule-of-thirds grid shown by default when the camera opens.
  final bool gridEnabled;

  /// Self-timer the camera starts with.
  final TimerSetting defaultTimer;

  /// Capture resolution preset.
  final ResolutionSetting resolution;

  /// Haptic + shutter flash animation on capture.
  final bool shutterFeedback;

  /// Filter selected when the camera opens.
  final String defaultFilterId;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? gridEnabled,
    TimerSetting? defaultTimer,
    ResolutionSetting? resolution,
    bool? shutterFeedback,
    String? defaultFilterId,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      gridEnabled: gridEnabled ?? this.gridEnabled,
      defaultTimer: defaultTimer ?? this.defaultTimer,
      resolution: resolution ?? this.resolution,
      shutterFeedback: shutterFeedback ?? this.shutterFeedback,
      defaultFilterId: defaultFilterId ?? this.defaultFilterId,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'themeMode': themeMode.name,
    'gridEnabled': gridEnabled,
    'defaultTimer': defaultTimer.name,
    'resolution': resolution.name,
    'shutterFeedback': shutterFeedback,
    'defaultFilterId': defaultFilterId,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == json['themeMode'],
        orElse: () => ThemeMode.system,
      ),
      gridEnabled: json['gridEnabled'] as bool? ?? true,
      defaultTimer: TimerSetting.fromName(json['defaultTimer'] as String?),
      resolution: ResolutionSetting.fromName(json['resolution'] as String?),
      shutterFeedback: json['shutterFeedback'] as bool? ?? true,
      defaultFilterId: json['defaultFilterId'] as String? ?? 'none',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.gridEnabled == gridEnabled &&
      other.defaultTimer == defaultTimer &&
      other.resolution == resolution &&
      other.shutterFeedback == shutterFeedback &&
      other.defaultFilterId == defaultFilterId;

  @override
  int get hashCode => Object.hash(
    themeMode,
    gridEnabled,
    defaultTimer,
    resolution,
    shutterFeedback,
    defaultFilterId,
  );
}
