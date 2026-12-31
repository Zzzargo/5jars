import 'package:material_ui/material_ui.dart';

/// Paints a dashed rounded border, which Flutter's own borders can't do
class DashedBorder extends CustomPainter {
  static const double _strokeWidth = 1.5;
  static const double _dash = 6;
  static const double _gap = 5;

  final Color color;
  final double radius;

  const DashedBorder({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final border = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(_strokeWidth / 2),
          Radius.circular(radius),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;

    for (final line in border.computeMetrics()) {
      for (double start = 0; start < line.length; start += _dash + _gap) {
        canvas.drawPath(line.extractPath(start, start + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorder oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius;
}
