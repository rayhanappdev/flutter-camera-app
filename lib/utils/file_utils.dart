import 'dart:io';

/// Small file helpers shared by the services layer.
class FileUtils {
  FileUtils._();

  /// File name portion of a path (handles both `/` and `\` separators).
  static String baseName(String path) {
    final normalized = path.replaceAll('\\', '/');
    final parts = normalized.split('/').where((p) => p.isNotEmpty).toList();
    return parts.isEmpty ? path : parts.last;
  }

  /// Lower-case extension without the dot, e.g. "jpg". Empty if none.
  static String extension(String path) {
    final name = baseName(path);
    final dot = name.lastIndexOf('.');
    if (dot <= 0 || dot == name.length - 1) return '';
    return name.substring(dot + 1).toLowerCase();
  }

  static bool isPhotoPath(String path) =>
      const {'jpg', 'jpeg', 'png', 'webp', 'heic'}.contains(extension(path));

  static bool isVideoPath(String path) =>
      const {'mp4', 'mov', 'mkv', 'webm', '3gp'}.contains(extension(path));

  /// Timestamped capture file name, e.g. `IMG_20261223_103045_123.jpg`.
  static String captureFileName({required bool isVideo, required DateTime at}) {
    String two(int n) => n.toString().padLeft(2, '0');
    final stamp =
        '${at.year}${two(at.month)}${two(at.day)}_${two(at.hour)}${two(at.minute)}${two(at.second)}_${at.millisecond.toString().padLeft(3, '0')}';
    return isVideo ? 'VID_$stamp.mp4' : 'IMG_$stamp.jpg';
  }

  /// Creates [dir] (recursively) if needed and returns it.
  static Future<Directory> ensureDirectory(Directory dir) async {
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Size of a file in bytes, or 0 when it does not exist.
  static Future<int> sizeOf(String path) async {
    final file = File(path);
    if (!await file.exists()) return 0;
    return file.length();
  }

  /// Deletes a file if present. Returns true when something was removed.
  static Future<bool> deleteIfExists(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
      return true;
    }
    return false;
  }

  /// Joins path segments with `/` (documents dirs always use `/` on
  /// Android/iOS; keeping this dependency-free avoids a `path` import).
  static String join(String first, [String? second, String? third]) {
    final parts = <String>[first, ?second, ?third]
        .map((p) => p.replaceAll(RegExp(r'/+$'), ''))
        .where((p) => p.isNotEmpty)
        .toList();
    return parts.join('/');
  }
}
