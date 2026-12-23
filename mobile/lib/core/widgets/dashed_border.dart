import 'package:material_ui/material_ui.dart';

/// Fayl qo'yiladigan joyning uzuq chiziqli hoshiyasi, Flutter'da tayyori yo'q.
class DashedBorder extends CustomPainter {
  const DashedBorder({required this.color, required this.radius});

  static const _dash = 4.0;
  static const _gap = 3.0;

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    final frame = (Offset.zero & size).deflate(paint.strokeWidth / 2);
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius(frame, Radius.circular(radius)));
    for (final line in outline.computeMetrics()) {
      for (var start = 0.0; start < line.length; start += _dash + _gap) {
        canvas.drawPath(line.extractPath(start, start + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorder old) =>
      old.color != color || old.radius != radius;
}
