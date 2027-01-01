import 'package:five_jars_ultra/shared/palette.dart';
import 'package:material_ui/material_ui.dart';

class AppTextStyles {
  AppTextStyles._();

  /// For the logo and titles. Too wide for small or long texts
  static const String titleFont = 'Montserrat';

  /// For everything else
  static const String bodyFont = 'Inter';

  /// Gives all digits the same width, so that amounts line up
  static const List<FontFeature> amountFeatures = [
    FontFeature.tabularFigures(),
  ];

  static const TextTheme _base = TextTheme(
    displayLarge: TextStyle(
      fontFamily: titleFont,
      fontSize: 58,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.5,
    ),
    displayMedium: TextStyle(
      fontFamily: titleFont,
      fontSize: 45,
      fontWeight: FontWeight.w700,
      letterSpacing: -1.0,
    ),
    displaySmall: TextStyle(
      fontFamily: titleFont,
      fontSize: 36,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.5,
    ),

    headlineLarge: TextStyle(
      fontFamily: titleFont,
      fontSize: 32,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.3,
    ),
    headlineMedium: TextStyle(
      fontFamily: titleFont,
      fontSize: 28,
      fontWeight: FontWeight.w600,
    ),
    headlineSmall: TextStyle(
      fontFamily: titleFont,
      fontSize: 24,
      fontWeight: FontWeight.w500,
    ),

    titleLarge: TextStyle(
      fontFamily: bodyFont,
      fontSize: 22,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),
    titleMedium: TextStyle(
      fontFamily: bodyFont,
      fontSize: 18,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
    ),
    titleSmall: TextStyle(
      fontFamily: bodyFont,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
    ),

    bodyLarge: TextStyle(
      fontFamily: bodyFont,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.15,
      height: 1.6,
    ),
    bodyMedium: TextStyle(
      fontFamily: bodyFont,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.2,
      height: 1.5,
    ),
    bodySmall: TextStyle(
      fontFamily: bodyFont,
      fontSize: 11,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.3,
      height: 1.5,
    ),

    labelLarge: TextStyle(
      fontFamily: bodyFont,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.3,
    ),
    labelMedium: TextStyle(
      fontFamily: bodyFont,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
    ),
    labelSmall: TextStyle(
      fontFamily: bodyFont,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
    ),
  );

  static TextTheme dark() => _base.apply(
    bodyColor: Palette.darkTextBody,
    displayColor: Palette.darkTextDisplay,
    decorationColor: Palette.darkTextDecorations,
  );

  static TextTheme light() => _base.apply(
    bodyColor: Palette.lightTextBody,
    displayColor: Palette.lightTextDisplay,
    decorationColor: Palette.lightTextDecorations,
  );
}
