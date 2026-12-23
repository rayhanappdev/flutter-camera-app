import 'package:material_ui/material_ui.dart';

import '../models/capture_options.dart';
import '../theme/app_colors.dart';

/// Floating control bar over the preview: flash, timer, grid, aspect.
class CameraTopBar extends StatelessWidget {
  const CameraTopBar({
    super.key,
    required this.flash,
    required this.timer,
    required this.gridEnabled,
    required this.aspectGuide,
    required this.enabled,
    required this.onFlashTap,
    required this.onTimerTap,
    required this.onGridTap,
    required this.onAspectTap,
  });

  final FlashSetting flash;
  final TimerSetting timer;
  final bool gridEnabled;
  final AspectGuide aspectGuide;
  final bool enabled;
  final VoidCallback onFlashTap;
  final VoidCallback onTimerTap;
  final VoidCallback onGridTap;
  final VoidCallback onAspectTap;

  IconData get _flashIcon {
    switch (flash) {
      case FlashSetting.off:
        return Icons.flash_off;
      case FlashSetting.auto:
        return Icons.flash_auto;
      case FlashSetting.always:
        return Icons.flash_on;
      case FlashSetting.torch:
        return Icons.highlight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.overlayScrim,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _TopBarButton(
            icon: _flashIcon,
            label: flash.label,
            active: flash != FlashSetting.off,
            enabled: enabled,
            onTap: onFlashTap,
          ),
          _TopBarButton(
            icon: Icons.timer_outlined,
            label: timer.label,
            active: timer != TimerSetting.off,
            enabled: enabled,
            onTap: onTimerTap,
          ),
          _TopBarButton(
            icon: Icons.grid_3x3,
            label: 'Grid',
            active: gridEnabled,
            enabled: enabled,
            onTap: onGridTap,
          ),
          _TopBarButton(
            icon: Icons.aspect_ratio,
            label: aspectGuide.label,
            active: aspectGuide != AspectGuide.full,
            enabled: enabled,
            onTap: onAspectTap,
          ),
        ],
      ),
    );
  }
}

class _TopBarButton extends StatelessWidget {
  const _TopBarButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.accent : Colors.white;
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
