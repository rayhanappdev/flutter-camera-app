import 'package:material_ui/material_ui.dart';

import '../models/capture_options.dart';

/// Dims the preview outside the selected aspect-ratio frame so the user
/// can compose for 4:3 / 16:9 / 1:1. Guide only — the full frame is saved.
class AspectGuideOverlay extends StatelessWidget {
  const AspectGuideOverlay({super.key, required this.guide});

  final AspectGuide guide;

  @override
  Widget build(BuildContext context) {
    final ratio = guide.ratio;
    if (ratio == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          // Largest rect with [ratio] that fits the preview.
          var width = size.width;
          var height = width / ratio;
          if (height > size.height) {
            height = size.height;
            width = height * ratio;
          }
          final left = (size.width - width) / 2;
          final top = (size.height - height) / 2;
          final frame = Rect.fromLTWH(left, top, width, height);
          return CustomPaint(size: size, painter: _AspectGuidePainter(frame));
        },
      ),
    );
  }
}

class _AspectGuidePainter extends CustomPainter {
  const _AspectGuidePainter(this.frame);

  final Rect frame;

  @override
  void paint(Canvas canvas, Size size) {
    final dim = Paint()..color = Colors.black.withValues(alpha: 0.55);
    // Dim everything outside the frame.
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, frame.top), dim);
    canvas.drawRect(
      Rect.fromLTWH(0, frame.bottom, size.width, size.height - frame.bottom),
      dim,
    );
    canvas.drawRect(Rect.fromLTWH(0, frame.top, frame.left, frame.height), dim);
    canvas.drawRect(
      Rect.fromLTWH(
        frame.right,
        frame.top,
        size.width - frame.right,
        frame.height,
      ),
      dim,
    );
    final border = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRect(frame, border);
  }

  @override
  bool shouldRepaint(covariant _AspectGuidePainter oldDelegate) =>
      oldDelegate.frame != frame;
}
