import 'package:five_jars_ultra/shared/palette.dart';
import 'package:material_ui/material_ui.dart';

/// The logo: a jar with a honey lid and a 5 cut out of it, so the background
/// shows through
class JarLogo extends StatelessWidget {
  final Color color;
  final double size;

  const JarLogo({super.key, required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    // A dark jar means a light background, where honey is too pale
    final isDarkJar =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark;

    return CustomPaint(
      size: Size.square(size),
      painter: _JarLogoPainter(
        color: color,
        lidColor: isDarkJar ? Palette.logoLidOnLight : Palette.honey,
      ),
    );
  }
}

class _JarLogoPainter extends CustomPainter {
  /// The side of the square in which the shapes below are drawn
  static const double _side = 64;

  static final RRect _lid = RRect.fromLTRBR(
    17,
    6,
    47,
    14,
    const Radius.circular(3.5),
  );

  static final RRect _body = RRect.fromLTRBR(
    10,
    18,
    54,
    59,
    const Radius.circular(12),
  );

  static final Path _five = Path()
    ..moveTo(40, 27)
    ..lineTo(27.5, 27)
    ..lineTo(26, 38.5)
    ..cubicTo(28, 37, 30, 36.5, 32.5, 36.5)
    ..cubicTo(37, 36.5, 40, 39, 40, 43)
    ..cubicTo(40, 47, 37, 50, 32, 50)
    ..cubicTo(29, 50, 26.5, 49, 24.5, 47.5);

  final Color color;
  final Color lidColor;

  const _JarLogoPainter({required this.color, required this.lidColor});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _side, size.height / _side);

    canvas.drawRRect(_lid, Paint()..color = lidColor);

    // The 5 is erased from a separate layer, not from what is behind the logo
    canvas.saveLayer(_body.outerRect, Paint());
    canvas.drawRRect(_body, Paint()..color = color);
    canvas.drawPath(
      _five,
      Paint()
        ..blendMode = BlendMode.clear
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(_JarLogoPainter oldDelegate) =>
      color != oldDelegate.color || lidColor != oldDelegate.lidColor;
}
