import 'dart:io';

import '../models/media_item.dart';
import '../models/photo_filter.dart';
import '../utils/file_utils.dart';
import 'filter_service.dart';
import 'storage_service.dart';

/// Moves captured files into the app gallery folders, applies photo
/// filters, reads metadata and deletes media.
class MediaService {
  MediaService({
    required this._storage,
    this._filterService = const FilterService(),
  });

  final StorageService _storage;
  final FilterService _filterService;

  /// Copies the photo at [sourcePath] into the gallery, bakes [filter]
  /// into it, and returns its metadata record.
  Future<MediaItem> savePhoto({
    required String sourcePath,
    required PhotoFilter filter,
    DateTime? capturedAt,
  }) async {
    final at = capturedAt ?? DateTime.now();
    final dir = await _storage.photosDir();
    final destination = FileUtils.join(
      dir.path,
      FileUtils.captureFileName(isVideo: false, at: at),
    );
    await File(sourcePath).copy(destination);

    // Bake the live-preview filter into the saved file (best effort).
    await _filterService.applyToFile(destination, filter);

    final file = File(destination);
    final bytes = await file.readAsBytes();
    final dimensions = _filterService.dimensionsOf(bytes);
    return MediaItem(
      id: at.microsecondsSinceEpoch.toString(),
      path: destination,
      type: MediaType.photo,
      capturedAt: at,
      sizeBytes: bytes.length,
      width: dimensions?.width,
      height: dimensions?.height,
      filterId: filter.id,
    );
  }

  /// Copies the recorded video at [sourcePath] into the gallery.
  Future<MediaItem> saveVideo({
    required String sourcePath,
    required Duration duration,
    DateTime? capturedAt,
  }) async {
    final at = capturedAt ?? DateTime.now();
    final dir = await _storage.videosDir();
    final destination = FileUtils.join(
      dir.path,
      FileUtils.captureFileName(isVideo: true, at: at),
    );
    await File(sourcePath).copy(destination);
    return MediaItem(
      id: at.microsecondsSinceEpoch.toString(),
      path: destination,
      type: MediaType.video,
      capturedAt: at,
      sizeBytes: await FileUtils.sizeOf(destination),
      durationMs: duration.inMilliseconds,
    );
  }

  /// Deletes the underlying file. Returns true when a file was removed.
  Future<bool> deleteMedia(MediaItem item) =>
      FileUtils.deleteIfExists(item.path);

  /// True when the file behind [item] still exists on disk.
  Future<bool> exists(MediaItem item) => File(item.path).exists();
}
