import 'package:material_ui/material_ui.dart';

import '../models/capture_options.dart';
import '../theme/app_colors.dart';

/// Big animated shutter button: white ring for photo, red for video,
/// rounded square while recording.
class ShutterButton extends StatefulWidget {
  const ShutterButton({
    super.key,
    required this.mode,
    required this.isRecording,
    required this.enabled,
    required this.onPressed,
  });

  final CaptureMode mode;
  final bool isRecording;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  State<ShutterButton> createState() => _ShutterButtonState();
}

class _ShutterButtonState extends State<ShutterButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isVideo = widget.mode == CaptureMode.video;
    final innerColor = isVideo ? AppColors.recording : Colors.white;
    return GestureDetector(
      onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed();
            }
          : null,
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 110),
        child: Opacity(
          opacity: widget.enabled ? 1.0 : 0.45,
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
            ),
            padding: const EdgeInsets.all(5),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              decoration: BoxDecoration(
                color: innerColor,
                borderRadius: BorderRadius.circular(
                  widget.isRecording ? 14 : 40,
                ),
              ),
              child: widget.isRecording
                  ? const Icon(Icons.stop, color: Colors.white, size: 30)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
