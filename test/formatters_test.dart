import 'package:flutter_camera_app/utils/file_utils.dart';
import 'package:flutter_camera_app/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Formatters.fileSize', () {
    test('bytes', () {
      expect(Formatters.fileSize(0), '0 B');
      expect(Formatters.fileSize(512), '512 B');
      expect(Formatters.fileSize(-5), '0 B');
    });
    test('kilobytes and megabytes', () {
      expect(Formatters.fileSize(1536), '1.5 KB');
      expect(Formatters.fileSize(1048576), '1.0 MB');
      expect(Formatters.fileSize(5 * 1024 * 1024), '5.0 MB');
    });
    test('gigabytes', () {
      expect(Formatters.fileSize(2 * 1024 * 1024 * 1024), '2.0 GB');
    });
  });

  group('Formatters.duration', () {
    test('minutes and seconds', () {
      expect(Formatters.duration(Duration.zero), '00:00');
      expect(Formatters.duration(const Duration(seconds: 7)), '00:07');
      expect(
        Formatters.duration(const Duration(minutes: 2, seconds: 5)),
        '02:05',
      );
    });
    test('hours', () {
      expect(
        Formatters.duration(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '01:02:03',
      );
    });
  });

  group('Formatters misc', () {
    test('zoom', () {
      expect(Formatters.zoom(1), '1.0x');
      expect(Formatters.zoom(2.5), '2.5x');
    });
    test('exposure signs', () {
      expect(Formatters.exposure(0.5), '+0.5 EV');
      expect(Formatters.exposure(-1), '-1.0 EV');
      expect(Formatters.exposure(0), '0.0 EV');
    });
    test('dimensions', () {
      expect(Formatters.dimensions(1920, 1080), '1920 × 1080');
      expect(Formatters.dimensions(null, 1080), '—');
      expect(Formatters.dimensions(0, 0), '—');
    });
    test('compact count', () {
      expect(Formatters.compactCount(42), '42');
      expect(Formatters.compactCount(1500), '1.5k');
    });
    test('date', () {
      expect(Formatters.date(DateTime(2026, 12, 23)), '23 Dec 2026');
    });
  });

  group('FileUtils', () {
    test('baseName handles both separators', () {
      expect(FileUtils.baseName('/a/b/IMG_1.jpg'), 'IMG_1.jpg');
      expect(FileUtils.baseName(r'C:\a\VID_1.mp4'), 'VID_1.mp4');
    });
    test('extension', () {
      expect(FileUtils.extension('/a/Photo.JPG'), 'jpg');
      expect(FileUtils.extension('/a/noext'), '');
      expect(FileUtils.extension('/a/.hidden'), '');
    });
    test('photo/video detection', () {
      expect(FileUtils.isPhotoPath('/a/x.png'), isTrue);
      expect(FileUtils.isPhotoPath('/a/x.mp4'), isFalse);
      expect(FileUtils.isVideoPath('/a/x.MP4'), isTrue);
      expect(FileUtils.isVideoPath('/a/x.jpg'), isFalse);
    });
    test('capture file names are timestamped', () {
      final at = DateTime(2026, 12, 23, 10, 30, 45, 123);
      expect(
        FileUtils.captureFileName(isVideo: false, at: at),
        'IMG_20261223_103045_123.jpg',
      );
      expect(
        FileUtils.captureFileName(isVideo: true, at: at),
        'VID_20261223_103045_123.mp4',
      );
    });
    test('join trims trailing slashes', () {
      expect(FileUtils.join('/docs/', 'photos', 'a.jpg'), '/docs/photos/a.jpg');
      expect(FileUtils.join('/docs', 'photos'), '/docs/photos');
    });
  });
}
