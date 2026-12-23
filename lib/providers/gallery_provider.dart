import 'package:flutter/foundation.dart';

import '../models/capture_options.dart';
import '../models/media_item.dart';

/// Gallery state: captured items, active filter chip and statistics.
/// Persistence / file deletion are delegated to callbacks from `app.dart`.
class GalleryProvider extends ChangeNotifier {
  GalleryProvider({
    List<MediaItem> initial = const [],
    this._onChanged,
    this._onDeleteFile,
  }) : _items = List.of(initial);

  List<MediaItem> _items;
  GalleryFilter _filter = GalleryFilter.all;
  bool _isLoading = true;

  final Future<void> Function(List<MediaItem> items)? _onChanged;
  final Future<bool> Function(MediaItem item)? _onDeleteFile;

  bool get isLoading => _isLoading;
  GalleryFilter get filter => _filter;
  List<MediaItem> get items => List.unmodifiable(_items);

  /// Items matching the active filter chip, newest first.
  List<MediaItem> get visibleItems {
    switch (_filter) {
      case GalleryFilter.all:
        return items;
      case GalleryFilter.photos:
        return _items.where((i) => i.isPhoto).toList();
      case GalleryFilter.videos:
        return _items.where((i) => i.isVideo).toList();
      case GalleryFilter.favourites:
        return _items.where((i) => i.isFavourite).toList();
    }
  }

  MediaItem? get latest => _items.isEmpty ? null : _items.first;

  StorageStats get stats => StorageStats.fromItems(_items);

  /// Initial load from storage (no persistence callback).
  void load(List<MediaItem> items) {
    _items = List.of(items)
      ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
    _isLoading = false;
    notifyListeners();
  }

  void setFilter(GalleryFilter filter) {
    if (filter == _filter) return;
    _filter = filter;
    notifyListeners();
  }

  void addItem(MediaItem item) {
    _items = [item, ..._items];
    notifyListeners();
    _onChanged?.call(items);
  }

  void toggleFavourite(MediaItem item) {
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index < 0) return;
    final updated = _items[index].copyWith(
      isFavourite: !_items[index].isFavourite,
    );
    _items = List.of(_items)..[index] = updated;
    notifyListeners();
    _onChanged?.call(items);
  }

  bool isFavourite(MediaItem item) =>
      _items.any((i) => i.id == item.id && i.isFavourite);

  /// Removes the item and deletes its file (best effort).
  Future<void> deleteItem(MediaItem item) async {
    _items = _items.where((i) => i.id != item.id).toList();
    notifyListeners();
    await _onDeleteFile?.call(item);
    await _onChanged?.call(items);
  }

  /// Drops records whose files no longer exist (called after load).
  void retainExisting(Set<String> existingPaths) {
    final before = _items.length;
    _items = _items.where((i) => existingPaths.contains(i.path)).toList();
    if (_items.length != before) {
      notifyListeners();
      _onChanged?.call(items);
    }
  }
}
