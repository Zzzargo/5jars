import 'package:five_jars_ultra/shared/app_text_styles.dart';
import 'package:five_jars_ultra/shared/palette.dart';
import 'package:five_jars_ultra/shared/widgets/jar_logo.dart';
import 'package:material_ui/material_ui.dart';

class Branding extends StatelessWidget {
  final Color? fillColor;
  final bool isCompact;

  const Branding({super.key, this.fillColor, this.isCompact = false});

  @override
  Widget build(BuildContext context) {
    final color = fillColor ?? Palette.lightOnPrimary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        JarLogo(size: 100, color: color),
        if (!isCompact) const SizedBox(height: 12),
        // Shrinks the name on narrow phones instead of wrapping it
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'Five Jars',
            style: TextStyle(
              fontFamily: AppTextStyles.titleFont,
              fontSize: 56,
              color: color,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
        if (!isCompact) const SizedBox(height: 12),
        Text(
          'Every coin has its jar',
          style: TextStyle(
            fontSize: 20,
            color: color.withValues(alpha: 0.85),
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
