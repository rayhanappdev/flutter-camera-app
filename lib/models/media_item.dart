import '../utils/file_utils.dart';

enum MediaType { photo, video }

/// One captured photo or video, with the metadata shown in the gallery.
class MediaItem {
  const MediaItem({
    required this.id,
    required this.path,
    required this.type,
    required this.capturedAt,
    required this.sizeBytes,
    this.width,
    this.height,
    this.durationMs,
    this.filterId = 'none',
    this.isFavourite = false,
  });

  /// Unique id (microseconds since epoch at capture time).
  final String id;

  /// Absolute path of the file inside the app documents directory.
  final String path;
  final MediaType type;
  final DateTime capturedAt;
  final int sizeBytes;

  /// Pixel dimensions for photos (null for videos / unknown).
  final int? width;
  final int? height;

  /// Video length in milliseconds (null for photos).
  final int? durationMs;

  /// Id of the [PhotoFilter] baked into the photo ('none' for videos).
  final String filterId;
  final bool isFavourite;

  bool get isPhoto => type == MediaType.photo;
  bool get isVideo => type == MediaType.video;

  String get fileName => FileUtils.baseName(path);

  Duration? get duration =>
      durationMs == null ? null : Duration(milliseconds: durationMs!);

  double? get aspectRatio {
    if (width == null || height == null || height == 0) return null;
    return width! / height!;
  }

  MediaItem copyWith({
    int? sizeBytes,
    int? width,
    int? height,
    int? durationMs,
    bool? isFavourite,
  }) {
    return MediaItem(
      id: id,
      path: path,
      type: type,
      capturedAt: capturedAt,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      width: width ?? this.width,
      height: height ?? this.height,
      durationMs: durationMs ?? this.durationMs,
      filterId: filterId,
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'path': path,
    'type': type.name,
    'capturedAt': capturedAt.toIso8601String(),
    'sizeBytes': sizeBytes,
    'width': width,
    'height': height,
    'durationMs': durationMs,
    'filterId': filterId,
    'isFavourite': isFavourite,
  };

  factory MediaItem.fromJson(Map<String, dynamic> json) {
    return MediaItem(
      id: json['id'] as String? ?? '',
      path: json['path'] as String? ?? '',
      type: json['type'] == 'video' ? MediaType.video : MediaType.photo,
      capturedAt:
          DateTime.tryParse(json['capturedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      durationMs: (json['durationMs'] as num?)?.toInt(),
      filterId: json['filterId'] as String? ?? 'none',
      isFavourite: json['isFavourite'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) => other is MediaItem && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'MediaItem($fileName, ${type.name})';
}

/// Aggregated gallery statistics for the gallery header / settings.
class StorageStats {
  const StorageStats({
    required this.photoCount,
    required this.videoCount,
    required this.favouriteCount,
    required this.totalBytes,
  });

  final int photoCount;
  final int videoCount;
  final int favouriteCount;
  final int totalBytes;

  int get totalCount => photoCount + videoCount;

  static const StorageStats empty = StorageStats(
    photoCount: 0,
    videoCount: 0,
    favouriteCount: 0,
    totalBytes: 0,
  );

  factory StorageStats.fromItems(List<MediaItem> items) {
    var photos = 0;
    var videos = 0;
    var favourites = 0;
    var bytes = 0;
    for (final item in items) {
      if (item.isPhoto) {
        photos++;
      } else {
        videos++;
      }
      if (item.isFavourite) favourites++;
      bytes += item.sizeBytes;
    }
    return StorageStats(
      photoCount: photos,
      videoCount: videos,
      favouriteCount: favourites,
      totalBytes: bytes,
    );
  }
}
