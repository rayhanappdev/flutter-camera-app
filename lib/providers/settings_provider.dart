import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/capture_options.dart';

/// Holds [AppSettings] and notifies the app (theme etc.) on change.
/// Persistence is delegated to a callback wired in `app.dart`.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider({AppSettings initial = const AppSettings(), this._onChanged})
    : _settings = initial;

  AppSettings _settings;
  final Future<void> Function(AppSettings settings)? _onChanged;

  AppSettings get settings => _settings;
  ThemeMode get themeMode => _settings.themeMode;

  /// Replaces settings without triggering persistence (initial load).
  void load(AppSettings settings) {
    _settings = settings;
    notifyListeners();
  }

  void _update(AppSettings next) {
    if (next == _settings) return;
    _settings = next;
    notifyListeners();
    _onChanged?.call(next);
  }

  void setThemeMode(ThemeMode mode) =>
      _update(_settings.copyWith(themeMode: mode));

  void setGridEnabled(bool enabled) =>
      _update(_settings.copyWith(gridEnabled: enabled));

  void setDefaultTimer(TimerSetting timer) =>
      _update(_settings.copyWith(defaultTimer: timer));

  void setResolution(ResolutionSetting resolution) =>
      _update(_settings.copyWith(resolution: resolution));

  void setShutterFeedback(bool enabled) =>
      _update(_settings.copyWith(shutterFeedback: enabled));

  void setDefaultFilter(String filterId) =>
      _update(_settings.copyWith(defaultFilterId: filterId));
}
