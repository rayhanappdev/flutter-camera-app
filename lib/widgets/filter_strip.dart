import 'package:material_ui/material_ui.dart';

import '../models/photo_filter.dart';
import '../theme/app_colors.dart';

/// Horizontal strip of filter chips. Each chip shows a gradient swatch
/// tinted by the filter's colour matrix, so it previews the effect.
class FilterStrip extends StatelessWidget {
  const FilterStrip({
    super.key,
    required this.selected,
    required this.enabled,
    required this.onSelected,
  });

  final PhotoFilter selected;
  final bool enabled;
  final ValueChanged<PhotoFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: PhotoFilter.all.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final filter = PhotoFilter.all[index];
          final isSelected = filter == selected;
          return GestureDetector(
            onTap: enabled ? () => onSelected(filter) : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.accent
                          : Colors.white.withValues(alpha: 0.4),
                      width: isSelected ? 3 : 1.5,
                    ),
                  ),
                  child: ClipOval(
                    child: ColorFiltered(
                      colorFilter: ColorFilter.matrix(filter.matrix),
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF7ED6C5),
                              Color(0xFF0E7C7B),
                              Color(0xFFF2A93B),
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.landscape,
                          color: Colors.white70,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  filter.label,
                  style: TextStyle(
                    color: isSelected ? AppColors.accent : Colors.white,
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
