import 'package:five_jars_ultra/shared/palette.dart';
import 'package:material_ui/material_ui.dart';

class BrandingBackground extends StatelessWidget {
  final Widget child;
  final BorderRadius? borderRadius;

  const BrandingBackground({super.key, required this.child, this.borderRadius});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        // Purple up to the edges, because the text on top is white
        gradient: RadialGradient(
          center: const Alignment(0.0, -0.6),
          radius: 1.2,
          colors: isDark
              ? const [Palette.primaryDeep, Palette.primaryDeepest]
              : const [Palette.lightPrimary, Palette.primaryDeep],
          stops: const [0, 0.9],
        ),
      ),
      child: child,
    );
  }
}
