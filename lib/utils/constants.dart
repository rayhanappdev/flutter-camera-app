/// App-wide constants for LensBD.
class AppConstants {
  AppConstants._();

  static const String appName = 'LensBD';
  static const String appTagline = 'Flutter Camera App';
  static const String author = 'Md Rabbi Rayhan';
  static const String version = '1.0.0';

  /// Sub-folders (inside the app documents directory) for captured media.
  static const String photosFolder = 'photos';
  static const String videosFolder = 'videos';

  /// JSON file that persists settings + media metadata.
  static const String stateFileName = 'lensbd_state.json';

  /// JPEG quality used when a filter is baked into a saved photo.
  static const int filteredJpegQuality = 92;
}
