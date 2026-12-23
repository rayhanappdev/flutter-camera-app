import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../utils/formatters.dart';

/// Zoom slider + quick preset chips (0.5x / 1x / 2x / max) and the
/// exposure-offset slider, shown in a translucent panel over the preview.
class ZoomExposureControl extends StatelessWidget {
  const ZoomExposureControl({
    super.key,
    required this.zoom,
    required this.minZoom,
    required this.maxZoom,
    required this.exposure,
    required this.minExposure,
    required this.maxExposure,
    required this.showExposure,
    required this.onZoomChanged,
    required this.onExposureChanged,
  });

  final double zoom;
  final double minZoom;
  final double maxZoom;
  final double exposure;
  final double minExposure;
  final double maxExposure;
  final bool showExposure;
  final ValueChanged<double> onZoomChanged;
  final ValueChanged<double> onExposureChanged;

  List<double> get _presets {
    final values = <double>{
      minZoom,
      1.0,
      2.0,
      maxZoom,
    }.where((v) => v >= minZoom && v <= maxZoom).toList()..sort();
    return values;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      decoration: BoxDecoration(
        color: AppColors.overlayScrim,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.zoom_in, color: Colors.white, size: 18),
              const SizedBox(width: 6),
              Text(
                Formatters.zoom(zoom),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Expanded(
                child: Slider(
                  value: zoom.clamp(minZoom, maxZoom),
                  min: minZoom,
                  max: maxZoom > minZoom ? maxZoom : minZoom + 1,
                  onChanged: maxZoom > minZoom ? onZoomChanged : null,
                ),
              ),
              for (final preset in _presets)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: GestureDetector(
                    onTap: () => onZoomChanged(preset),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: (zoom - preset).abs() < 0.05
                            ? AppColors.accent
                            : Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        Formatters.zoom(preset),
                        style: TextStyle(
                          color: (zoom - preset).abs() < 0.05
                              ? Colors.black87
                              : Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (showExposure)
            Row(
              children: [
                const Icon(Icons.exposure, color: Colors.white, size: 18),
                const SizedBox(width: 6),
                Text(
                  Formatters.exposure(exposure),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: exposure.clamp(minExposure, maxExposure),
                    min: minExposure,
                    max: maxExposure,
                    onChanged: onExposureChanged,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
