import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../models/photo_filter.dart';
import '../utils/constants.dart';

/// Bakes a [PhotoFilter] into a captured photo file using the `image`
/// package, so the saved JPEG matches the live preview.
///
/// Every method is failure-safe: on any error the original bytes/file are
/// kept untouched.
class FilterService {
  const FilterService();

  /// Applies [filter] to an in-memory image. Pure and unit-testable.
  img.Image applyToImage(img.Image source, PhotoFilter filter) {
    if (filter.isNone) return source;
    var result = source;
    if (filter.grayscale) {
      result = img.grayscale(result);
    }
    if (filter.sepiaAmount > 0) {
      result = img.sepia(result, amount: filter.sepiaAmount);
    }
    result = img.adjustColor(
      result,
      brightness: filter.brightness,
      contrast: filter.contrast,
      saturation: filter.saturation,
    );
    if (filter.redOffset != 0 ||
        filter.greenOffset != 0 ||
        filter.blueOffset != 0) {
      result = img.colorOffset(
        result,
        red: filter.redOffset,
        green: filter.greenOffset,
        blue: filter.blueOffset,
      );
    }
    return result;
  }

  /// Applies [filter] to encoded image [bytes] and re-encodes as JPEG.
  /// Returns null when the bytes cannot be decoded.
  Uint8List? applyToBytes(Uint8List bytes, PhotoFilter filter) {
    if (filter.isNone) return bytes;
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    // Respect EXIF orientation so portrait photos stay portrait.
    final oriented = img.bakeOrientation(decoded);
    final filtered = applyToImage(oriented, filter);
    return img.encodeJpg(filtered, quality: AppConstants.filteredJpegQuality);
  }

  /// Applies [filter] to the photo at [path] in place.
  /// Returns true when the filtered version was written.
  Future<bool> applyToFile(String path, PhotoFilter filter) async {
    if (filter.isNone) return false;
    try {
      final file = File(path);
      final bytes = await file.readAsBytes();
      final filtered = applyToBytes(bytes, filter);
      if (filtered == null) return false;
      await file.writeAsBytes(filtered, flush: true);
      return true;
    } catch (_) {
      return false; // Keep the original photo.
    }
  }

  /// Pixel dimensions of an encoded image, or null when undecodable.
  ({int width, int height})? dimensionsOf(Uint8List bytes) {
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return null;
      final oriented = img.bakeOrientation(decoded);
      return (width: oriented.width, height: oriented.height);
    } catch (_) {
      return null;
    }
  }
}
