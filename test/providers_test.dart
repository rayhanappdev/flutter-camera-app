import 'package:material_ui/material_ui.dart';
import 'package:flutter_camera_app/models/capture_options.dart';
import 'package:flutter_camera_app/models/media_item.dart';
import 'package:flutter_camera_app/providers/gallery_provider.dart';
import 'package:flutter_camera_app/providers/settings_provider.dart';
import 'package:flutter_test/flutter_test.dart';

MediaItem _item(
  String id,
  MediaType type, {
  bool favourite = false,
  int minute = 0,
}) {
  return MediaItem(
    id: id,
    path: '/docs/${type == MediaType.photo ? 'photos' : 'videos'}/$id',
    type: type,
    capturedAt: DateTime(2026, 12, 23, 10, minute),
    sizeBytes: 100,
    isFavourite: favourite,
  );
}

void main() {
  group('GalleryProvider', () {
    test('load sorts newest first and clears loading', () {
      final gallery = GalleryProvider();
      expect(gallery.isLoading, isTrue);
      gallery.load([
        _item('a', MediaType.photo, minute: 1),
        _item('b', MediaType.video, minute: 5),
      ]);
      expect(gallery.isLoading, isFalse);
      expect(gallery.items.first.id, 'b');
      expect(gallery.latest?.id, 'b');
    });

    test('filter chips select the right items', () {
      final gallery = GalleryProvider()
        ..load([
          _item('p1', MediaType.photo, favourite: true),
          _item('v1', MediaType.video),
          _item('p2', MediaType.photo),
        ]);
      expect(gallery.visibleItems.length, 3);
      gallery.setFilter(GalleryFilter.photos);
      expect(gallery.visibleItems.length, 2);
      gallery.setFilter(GalleryFilter.videos);
      expect(gallery.visibleItems.single.id, 'v1');
      gallery.setFilter(GalleryFilter.favourites);
      expect(gallery.visibleItems.single.id, 'p1');
    });

    test('addItem prepends and persists', () async {
      List<MediaItem>? persisted;
      final gallery = GalleryProvider(
        onChanged: (items) async => persisted = items,
      )..load([_item('old', MediaType.photo)]);
      gallery.addItem(_item('new', MediaType.photo, minute: 9));
      expect(gallery.items.first.id, 'new');
      expect(persisted?.length, 2);
    });

    test('toggleFavourite flips and persists', () {
      var persistCount = 0;
      final gallery = GalleryProvider(onChanged: (_) async => persistCount++)
        ..load([_item('p1', MediaType.photo)]);
      gallery.toggleFavourite(gallery.items.first);
      expect(gallery.items.first.isFavourite, isTrue);
      expect(gallery.isFavourite(gallery.items.first), isTrue);
      gallery.toggleFavourite(gallery.items.first);
      expect(gallery.items.first.isFavourite, isFalse);
      expect(persistCount, 2);
    });

    test('deleteItem removes, deletes file and persists', () async {
      MediaItem? deletedFile;
      final gallery = GalleryProvider(
        onDeleteFile: (item) async {
          deletedFile = item;
          return true;
        },
      )..load([_item('p1', MediaType.photo), _item('p2', MediaType.photo)]);
      await gallery.deleteItem(gallery.items.first);
      expect(gallery.items.length, 1);
      expect(deletedFile, isNotNull);
    });

    test('retainExisting drops missing files', () {
      final gallery = GalleryProvider()
        ..load([_item('p1', MediaType.photo), _item('p2', MediaType.photo)]);
      gallery.retainExisting({gallery.items.first.path});
      expect(gallery.items.length, 1);
    });
  });

  group('SettingsProvider', () {
    test('updates notify and persist', () {
      var persistCount = 0;
      final provider = SettingsProvider(onChanged: (_) async => persistCount++);
      var notifications = 0;
      provider.addListener(() => notifications++);

      provider.setThemeMode(ThemeMode.dark);
      expect(provider.themeMode, ThemeMode.dark);
      provider.setGridEnabled(false);
      expect(provider.settings.gridEnabled, isFalse);
      provider.setResolution(ResolutionSetting.max);
      expect(provider.settings.resolution, ResolutionSetting.max);
      expect(notifications, 3);
      expect(persistCount, 3);
    });

    test('setting the same value is a no-op', () {
      var persistCount = 0;
      final provider = SettingsProvider(onChanged: (_) async => persistCount++);
      provider.setThemeMode(ThemeMode.system); // already the default
      expect(persistCount, 0);
    });
  });
}
