import 'package:material_ui/material_ui.dart';
import 'package:flutter_camera_app/models/app_settings.dart';
import 'package:flutter_camera_app/models/capture_options.dart';
import 'package:flutter_camera_app/models/media_item.dart';
import 'package:flutter_camera_app/models/photo_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PhotoFilter', () {
    test('has at least six filters with unique ids', () {
      expect(PhotoFilter.all.length, greaterThanOrEqualTo(6));
      final ids = PhotoFilter.all.map((f) => f.id).toSet();
      expect(ids.length, PhotoFilter.all.length);
    });
    test('every matrix is a 4x5 colour matrix', () {
      for (final filter in PhotoFilter.all) {
        expect(filter.matrix.length, 20, reason: filter.id);
      }
    });
    test('none filter is the identity matrix', () {
      expect(PhotoFilter.none.isNone, isTrue);
      expect(PhotoFilter.none.matrix[0], 1);
      expect(PhotoFilter.none.matrix[6], 1);
      expect(PhotoFilter.none.matrix[12], 1);
      expect(PhotoFilter.none.matrix[18], 1);
    });
    test('mono matrix rows are luminance weights', () {
      final m = PhotoFilter.mono.matrix;
      expect(m[0] + m[1] + m[2], closeTo(1.0, 0.001));
      expect(m[0], m[5]);
      expect(PhotoFilter.mono.grayscale, isTrue);
    });
    test('byId falls back to none', () {
      expect(PhotoFilter.byId('vivid'), PhotoFilter.vivid);
      expect(PhotoFilter.byId('nope'), PhotoFilter.none);
      expect(PhotoFilter.byId(null), PhotoFilter.none);
    });
  });

  group('capture option enums', () {
    test('flash cycles through all modes', () {
      expect(FlashSetting.off.next, FlashSetting.auto);
      expect(FlashSetting.torch.next, FlashSetting.off);
    });
    test('timer seconds', () {
      expect(TimerSetting.off.seconds, 0);
      expect(TimerSetting.threeSeconds.seconds, 3);
      expect(TimerSetting.tenSeconds.seconds, 10);
      expect(TimerSetting.tenSeconds.next, TimerSetting.off);
    });
    test('aspect guide ratios', () {
      expect(AspectGuide.full.ratio, isNull);
      expect(AspectGuide.square.ratio, 1.0);
      expect(AspectGuide.sixteenNine.ratio, closeTo(1.778, 0.001));
    });
    test('fromName fallbacks', () {
      expect(FlashSetting.fromName('torch'), FlashSetting.torch);
      expect(FlashSetting.fromName('bad'), FlashSetting.off);
      expect(ResolutionSetting.fromName('max'), ResolutionSetting.max);
      expect(ResolutionSetting.fromName(null), ResolutionSetting.high);
    });
  });

  group('MediaItem', () {
    final item = MediaItem(
      id: '1',
      path: '/docs/photos/IMG_1.jpg',
      type: MediaType.photo,
      capturedAt: DateTime(2026, 12, 23, 10, 30),
      sizeBytes: 2048,
      width: 1920,
      height: 1080,
      filterId: 'vivid',
      isFavourite: true,
    );

    test('derived properties', () {
      expect(item.isPhoto, isTrue);
      expect(item.isVideo, isFalse);
      expect(item.fileName, 'IMG_1.jpg');
      expect(item.aspectRatio, closeTo(1.778, 0.001));
      expect(item.duration, isNull);
    });

    test('JSON round-trip preserves everything', () {
      final restored = MediaItem.fromJson(item.toJson());
      expect(restored.id, item.id);
      expect(restored.path, item.path);
      expect(restored.type, item.type);
      expect(restored.capturedAt, item.capturedAt);
      expect(restored.sizeBytes, item.sizeBytes);
      expect(restored.width, item.width);
      expect(restored.height, item.height);
      expect(restored.filterId, 'vivid');
      expect(restored.isFavourite, isTrue);
    });

    test('video duration round-trip', () {
      final video = MediaItem(
        id: '2',
        path: '/docs/videos/VID_1.mp4',
        type: MediaType.video,
        capturedAt: DateTime(2026, 12, 23),
        sizeBytes: 9999,
        durationMs: 65000,
      );
      final restored = MediaItem.fromJson(video.toJson());
      expect(restored.isVideo, isTrue);
      expect(restored.duration, const Duration(seconds: 65));
    });

    test('copyWith toggles favourite only', () {
      final copy = item.copyWith(isFavourite: false);
      expect(copy.isFavourite, isFalse);
      expect(copy.path, item.path);
      expect(copy.sizeBytes, item.sizeBytes);
    });
  });

  group('StorageStats', () {
    test('aggregates counts and bytes', () {
      final items = [
        MediaItem(
          id: '1',
          path: '/p/a.jpg',
          type: MediaType.photo,
          capturedAt: DateTime(2026),
          sizeBytes: 100,
          isFavourite: true,
        ),
        MediaItem(
          id: '2',
          path: '/v/b.mp4',
          type: MediaType.video,
          capturedAt: DateTime(2026),
          sizeBytes: 300,
        ),
      ];
      final stats = StorageStats.fromItems(items);
      expect(stats.photoCount, 1);
      expect(stats.videoCount, 1);
      expect(stats.favouriteCount, 1);
      expect(stats.totalBytes, 400);
      expect(stats.totalCount, 2);
    });
    test('empty stats', () {
      expect(StorageStats.fromItems(const []).totalCount, 0);
      expect(StorageStats.empty.totalBytes, 0);
    });
  });

  group('AppSettings', () {
    test('defaults', () {
      const settings = AppSettings();
      expect(settings.themeMode, ThemeMode.system);
      expect(settings.gridEnabled, isTrue);
      expect(settings.resolution, ResolutionSetting.high);
    });
    test('JSON round-trip', () {
      const settings = AppSettings(
        themeMode: ThemeMode.dark,
        gridEnabled: false,
        defaultTimer: TimerSetting.tenSeconds,
        resolution: ResolutionSetting.ultraHigh,
        shutterFeedback: false,
        defaultFilterId: 'warm',
      );
      expect(AppSettings.fromJson(settings.toJson()), settings);
    });
    test('bad JSON falls back to defaults', () {
      final settings = AppSettings.fromJson(const {
        'themeMode': 'purple',
        'resolution': 'huge',
      });
      expect(settings.themeMode, ThemeMode.system);
      expect(settings.resolution, ResolutionSetting.high);
    });
  });
}
