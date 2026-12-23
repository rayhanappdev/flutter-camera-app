import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_camera_app/models/app_settings.dart';
import 'package:flutter_camera_app/models/capture_options.dart';
import 'package:flutter_camera_app/models/media_item.dart';
import 'package:flutter_camera_app/models/photo_filter.dart';
import 'package:flutter_camera_app/services/media_service.dart';
import 'package:flutter_camera_app/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  late Directory tempDir;
  late StorageService storage;
  late MediaService media;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lensbd_test_');
    storage = StorageService(documentsDir: tempDir);
    media = MediaService(storage: storage);
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('loadState returns defaults when no file exists', () async {
    final state = await storage.loadState();
    expect(state.settings, const AppSettings());
    expect(state.items, isEmpty);
  });

  test('saveState + loadState round-trip', () async {
    const settings = AppSettings(
      themeMode: ThemeMode.dark,
      resolution: ResolutionSetting.veryHigh,
    );
    final item = MediaItem(
      id: '42',
      path: '${tempDir.path}/photos/IMG_42.jpg',
      type: MediaType.photo,
      capturedAt: DateTime(2026, 12, 23, 10, 30),
      sizeBytes: 1234,
      width: 800,
      height: 600,
      filterId: 'warm',
      isFavourite: true,
    );
    await storage.saveState(settings: settings, items: [item]);
    final loaded = await storage.loadState();
    expect(loaded.settings, settings);
    expect(loaded.items.single.id, '42');
    expect(loaded.items.single.isFavourite, isTrue);
    expect(loaded.items.single.filterId, 'warm');
  });

  test('corrupt state file falls back to defaults', () async {
    final file = File('${tempDir.path}/lensbd_state.json');
    await file.writeAsString('this is not json {{{');
    final state = await storage.loadState();
    expect(state.items, isEmpty);
    expect(state.settings.themeMode, ThemeMode.system);
  });

  test('savePhoto copies, bakes filter and reads metadata', () async {
    final source = File('${tempDir.path}/capture.jpg');
    final image = img.Image(width: 16, height: 10);
    for (final pixel in image) {
      pixel.setRgb(180, 90, 30);
    }
    await source.writeAsBytes(img.encodeJpg(image));

    final item = await media.savePhoto(
      sourcePath: source.path,
      filter: PhotoFilter.mono,
      capturedAt: DateTime(2026, 12, 23, 10, 30, 45, 7),
    );

    expect(item.isPhoto, isTrue);
    expect(item.path, contains('/photos/IMG_20261223_103045_007.jpg'));
    expect(item.width, 16);
    expect(item.height, 10);
    expect(item.filterId, 'mono');
    expect(item.sizeBytes, greaterThan(0));
    expect(await File(item.path).exists(), isTrue);

    // The saved file really is grayscale now.
    final saved = img.decodeJpg(await File(item.path).readAsBytes())!;
    final pixel = saved.getPixel(0, 0);
    expect((pixel.r - pixel.g).abs(), lessThan(4));
    expect((pixel.g - pixel.b).abs(), lessThan(4));
  });

  test('saveVideo copies into videos folder with duration', () async {
    final source = File('${tempDir.path}/clip.mp4');
    await source.writeAsBytes(List<int>.filled(500, 7));

    final item = await media.saveVideo(
      sourcePath: source.path,
      duration: const Duration(seconds: 12),
      capturedAt: DateTime(2026, 12, 23, 11, 0, 0, 3),
    );

    expect(item.isVideo, isTrue);
    expect(item.path, contains('/videos/VID_20261223_110000_003.mp4'));
    expect(item.duration, const Duration(seconds: 12));
    expect(item.sizeBytes, 500);
  });

  test('deleteMedia removes the file', () async {
    final source = File('${tempDir.path}/capture.jpg');
    await source.writeAsBytes(img.encodeJpg(img.Image(width: 4, height: 4)));
    final item = await media.savePhoto(
      sourcePath: source.path,
      filter: PhotoFilter.none,
    );
    expect(await media.exists(item), isTrue);
    expect(await media.deleteMedia(item), isTrue);
    expect(await media.exists(item), isFalse);
    expect(await media.deleteMedia(item), isFalse);
  });
}
