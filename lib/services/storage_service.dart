import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/app_settings.dart';
import '../models/media_item.dart';
import '../utils/constants.dart';
import '../utils/file_utils.dart';

/// Persists settings + media metadata as one JSON file in the app
/// documents directory, and owns the photos/videos folders.
///
/// The documents directory can be injected for tests.
class StorageService {
  StorageService({Directory? documentsDir}) : _injectedDir = documentsDir;

  final Directory? _injectedDir;
  Directory? _documentsDir;

  Future<Directory> documentsDir() async {
    if (_documentsDir != null) return _documentsDir!;
    final dir = _injectedDir ?? await getApplicationDocumentsDirectory();
    _documentsDir = await FileUtils.ensureDirectory(dir);
    return _documentsDir!;
  }

  Future<Directory> photosDir() async {
    final docs = await documentsDir();
    return FileUtils.ensureDirectory(
      Directory(FileUtils.join(docs.path, AppConstants.photosFolder)),
    );
  }

  Future<Directory> videosDir() async {
    final docs = await documentsDir();
    return FileUtils.ensureDirectory(
      Directory(FileUtils.join(docs.path, AppConstants.videosFolder)),
    );
  }

  Future<File> _stateFile() async {
    final docs = await documentsDir();
    return File(FileUtils.join(docs.path, AppConstants.stateFileName));
  }

  /// Loads the whole persisted state. Returns defaults when the file is
  /// missing or unreadable — the app must never crash on a bad state file.
  Future<({AppSettings settings, List<MediaItem> items})> loadState() async {
    try {
      final file = await _stateFile();
      if (!await file.exists()) {
        return (settings: const AppSettings(), items: <MediaItem>[]);
      }
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        return (settings: const AppSettings(), items: <MediaItem>[]);
      }
      final settingsJson = decoded['settings'];
      final settings = settingsJson is Map<String, dynamic>
          ? AppSettings.fromJson(settingsJson)
          : const AppSettings();
      final rawItems = decoded['items'];
      final items = <MediaItem>[];
      if (rawItems is List) {
        for (final entry in rawItems) {
          if (entry is Map<String, dynamic>) {
            items.add(MediaItem.fromJson(entry));
          }
        }
      }
      items.sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
      return (settings: settings, items: items);
    } catch (_) {
      return (settings: const AppSettings(), items: <MediaItem>[]);
    }
  }

  /// Writes settings + items atomically enough for a local app
  /// (write to a temp file, then rename over the state file).
  Future<void> saveState({
    required AppSettings settings,
    required List<MediaItem> items,
  }) async {
    final file = await _stateFile();
    final payload = jsonEncode(<String, dynamic>{
      'settings': settings.toJson(),
      'items': items.map((i) => i.toJson()).toList(),
    });
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(payload, flush: true);
    await temp.rename(file.path);
  }
}
