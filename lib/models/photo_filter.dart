/// A photo filter that is shown live on the preview (via a 4x5 colour
/// matrix in a `ColorFiltered` widget) and baked into the saved JPEG by
/// the filter service using the matching adjustment values below.
class PhotoFilter {
  const PhotoFilter({
    required this.id,
    required this.label,
    required this.matrix,
    this.brightness = 1.0,
    this.contrast = 1.0,
    this.saturation = 1.0,
    this.redOffset = 0,
    this.greenOffset = 0,
    this.blueOffset = 0,
    this.grayscale = false,
    this.sepiaAmount = 0.0,
  });

  final String id;
  final String label;

  /// 4x5 colour matrix (row-major, 20 values) for `ColorFilter.matrix`.
  final List<double> matrix;

  /// Adjustment values applied to the saved file (1.0 = neutral).
  final double brightness;
  final double contrast;
  final double saturation;

  /// Per-channel offsets (-255..255) applied to the saved file.
  final int redOffset;
  final int greenOffset;
  final int blueOffset;

  final bool grayscale;

  /// 0 = none, 1 = full sepia.
  final double sepiaAmount;

  bool get isNone => id == 'none';

  static const PhotoFilter none = PhotoFilter(
    id: 'none',
    label: 'None',
    matrix: <double>[
      1, 0, 0, 0, 0, //
      0, 1, 0, 0, 0,
      0, 0, 1, 0, 0,
      0, 0, 0, 1, 0,
    ],
  );

  static const PhotoFilter vivid = PhotoFilter(
    id: 'vivid',
    label: 'Vivid',
    matrix: <double>[
      1.35,
      -0.18,
      -0.17,
      0,
      -12,
      -0.14,
      1.32,
      -0.18,
      0,
      -12,
      -0.14,
      -0.18,
      1.35,
      0,
      -12,
      0,
      0,
      0,
      1,
      0,
    ],
    contrast: 1.12,
    saturation: 1.45,
  );

  static const PhotoFilter mono = PhotoFilter(
    id: 'mono',
    label: 'Mono',
    matrix: <double>[
      0.299,
      0.587,
      0.114,
      0,
      0,
      0.299,
      0.587,
      0.114,
      0,
      0,
      0.299,
      0.587,
      0.114,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ],
    contrast: 1.08,
    grayscale: true,
  );

  static const PhotoFilter warm = PhotoFilter(
    id: 'warm',
    label: 'Warm',
    matrix: <double>[
      1.12,
      0.05,
      0,
      0,
      14,
      0,
      1.02,
      0.02,
      0,
      4,
      0,
      0,
      0.88,
      0.04,
      -16,
      0,
      0,
      0,
      1,
      0,
    ],
    brightness: 1.03,
    saturation: 1.1,
    redOffset: 18,
    greenOffset: 4,
    blueOffset: -20,
  );

  static const PhotoFilter cool = PhotoFilter(
    id: 'cool',
    label: 'Cool',
    matrix: <double>[
      0.9,
      0.02,
      0.06,
      0,
      -12,
      0.02,
      1.0,
      0.05,
      0,
      0,
      0.04,
      0.06,
      1.14,
      0,
      16,
      0,
      0,
      0,
      1,
      0,
    ],
    saturation: 1.05,
    redOffset: -16,
    greenOffset: 2,
    blueOffset: 22,
  );

  static const PhotoFilter vintage = PhotoFilter(
    id: 'vintage',
    label: 'Vintage',
    matrix: <double>[
      0.393,
      0.769,
      0.189,
      0,
      8,
      0.349,
      0.686,
      0.168,
      0,
      4,
      0.272,
      0.534,
      0.131,
      0,
      -6,
      0,
      0,
      0,
      1,
      0,
    ],
    brightness: 1.04,
    contrast: 0.94,
    saturation: 0.82,
    sepiaAmount: 0.85,
  );

  static const PhotoFilter fade = PhotoFilter(
    id: 'fade',
    label: 'Fade',
    matrix: <double>[
      0.86,
      0.06,
      0.06,
      0,
      28,
      0.06,
      0.86,
      0.06,
      0,
      28,
      0.06,
      0.06,
      0.86,
      0,
      28,
      0,
      0,
      0,
      1,
      0,
    ],
    brightness: 1.08,
    contrast: 0.84,
    saturation: 0.78,
  );

  /// All filters in display order.
  static const List<PhotoFilter> all = <PhotoFilter>[
    none,
    vivid,
    mono,
    warm,
    cool,
    vintage,
    fade,
  ];

  static PhotoFilter byId(String? id) =>
      all.firstWhere((f) => f.id == id, orElse: () => none);

  @override
  bool operator ==(Object other) => other is PhotoFilter && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'PhotoFilter($id)';
}
