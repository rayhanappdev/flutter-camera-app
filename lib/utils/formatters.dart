import 'package:intl/intl.dart';

/// Human-friendly formatting helpers (pure functions, unit tested).
class Formatters {
  Formatters._();

  /// 512 -> "512 B", 1536 -> "1.5 KB", 1048576 -> "1.0 MB", ...
  static String fileSize(int bytes) {
    if (bytes < 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    const units = ['KB', 'MB', 'GB', 'TB'];
    var value = bytes / 1024;
    var unitIndex = 0;
    while (value >= 1024 && unitIndex < units.length - 1) {
      value /= 1024;
      unitIndex++;
    }
    return '${value.toStringAsFixed(1)} ${units[unitIndex]}';
  }

  /// Duration -> "00:07" or "01:02:03" when it reaches an hour.
  static String duration(Duration d) {
    final totalSeconds = d.inSeconds < 0 ? 0 : d.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    if (hours > 0) return '${two(hours)}:${two(minutes)}:${two(seconds)}';
    return '${two(minutes)}:${two(seconds)}';
  }

  /// Zoom factor -> "1.0x", "2.5x".
  static String zoom(double value) => '${value.toStringAsFixed(1)}x';

  /// Exposure offset -> "+0.5 EV" / "-1.0 EV" / "0.0 EV".
  static String exposure(double value) {
    final sign = value > 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(1)} EV';
  }

  /// e.g. "23 Dec 2026, 10:30 AM"
  static String dateTime(DateTime date) =>
      DateFormat('d MMM yyyy, h:mm a').format(date);

  /// e.g. "23 Dec 2026"
  static String date(DateTime date) => DateFormat('d MMM yyyy').format(date);

  /// "1920 × 1080" or "—" when unknown.
  static String dimensions(int? width, int? height) {
    if (width == null || height == null || width <= 0 || height <= 0) {
      return '—';
    }
    return '$width × $height';
  }

  /// Compact count: 999 -> "999", 1500 -> "1.5k".
  static String compactCount(int count) {
    if (count < 1000) return '$count';
    return '${(count / 1000).toStringAsFixed(1)}k';
  }
}
