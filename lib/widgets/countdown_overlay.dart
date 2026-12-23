import 'package:material_ui/material_ui.dart';

/// Big self-timer countdown number over the preview, tap to cancel.
class CountdownOverlay extends StatelessWidget {
  const CountdownOverlay({
    super.key,
    required this.remaining,
    required this.onCancel,
  });

  final int remaining;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onCancel,
      child: Container(
        color: Colors.black.withValues(alpha: 0.25),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Text(
                '$remaining',
                key: ValueKey<int>(remaining),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 110,
                  fontWeight: FontWeight.w800,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 16)],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap anywhere to cancel',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
