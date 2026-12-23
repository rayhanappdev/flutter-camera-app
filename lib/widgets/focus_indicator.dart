import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Animated focus ring shown where the user tapped to focus.
/// [normalized] is the tap point in 0..1 preview coordinates.
class FocusIndicator extends StatelessWidget {
  const FocusIndicator({super.key, required this.normalized});

  final Offset normalized;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          const ringSize = 72.0;
          final left = normalized.dx * size.width - ringSize / 2;
          final top = normalized.dy * size.height - ringSize / 2;
          return Stack(
            children: [
              Positioned(
                left: left,
                top: top,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1.4, end: 1.0),
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Container(
                    width: ringSize,
                    height: ringSize,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.accent, width: 2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.center_focus_strong,
                        color: AppColors.accent,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
