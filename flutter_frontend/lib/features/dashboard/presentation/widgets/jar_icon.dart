import 'package:material_ui/material_ui.dart';

/// A jar filled up to [fullness], from 0 to 1. It fills up when it appears and
/// when its fullness changes
class JarIcon extends StatelessWidget {
  final Color color;
  final double fullness;
  final double height;

  const JarIcon({
    super.key,
    required this.color,
    required this.fullness,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: fullness),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, fullness, _) => CustomPaint(
        size: Size(height * _JarPainter.box.aspectRatio, height),
        painter: _JarPainter(color: color, fullness: fullness),
      ),
    );
  }
}

class _JarPainter extends CustomPainter {
  /// The size in which the shapes below are drawn
  static const Size box = Size(52, 66);

  static const double _shoulders = 14;
  static const double _bottom = 62;

  static final RRect _lid = RRect.fromLTRBR(
    9,
    4,
    43,
    13,
    const Radius.circular(3),
  );

  static final Path _body = Path()
    ..moveTo(10, _shoulders)
    ..lineTo(42, _shoulders)
    ..cubicTo(46, 18, 48, 21, 48, 26)
    ..lineTo(48, 54)
    ..cubicTo(48, 59, 45, _bottom, 40, _bottom)
    ..lineTo(12, _bottom)
    ..cubicTo(7, _bottom, 4, 59, 4, 54)
    ..lineTo(4, 26)
    ..cubicTo(4, 21, 6, 18, 10, _shoulders)
    ..close();

  final Color color;
  final double fullness;

  const _JarPainter({required this.color, required this.fullness});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / box.width, size.height / box.height);

    final fill = Paint()..color = color;
    canvas.drawRRect(_lid, fill);
    canvas.drawPath(_body, Paint()..color = color.withValues(alpha: 0.16));

    if (fullness > 0) {
      final level = _bottom - (_bottom - _shoulders) * fullness;
      final contents = Path()
        ..moveTo(0, level)
        // One wave
        ..quadraticBezierTo(13, level - 5, 26, level)
        ..quadraticBezierTo(39, level + 5, 52, level)
        ..lineTo(52, box.height)
        ..lineTo(0, box.height)
        ..close();

      canvas.save();
      canvas.clipPath(_body);
      canvas.drawPath(contents, fill);
      canvas.restore();
    }

    canvas.drawPath(
      _body,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(_JarPainter oldDelegate) =>
      color != oldDelegate.color || fullness != oldDelegate.fullness;
}
