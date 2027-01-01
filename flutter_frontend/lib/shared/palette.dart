import 'package:material_ui/material_ui.dart';

/// Neutral backgrounds, purple for what can be tapped or is selected, honey for
/// income and the logo. Primary is only for filled areas: on dark backgrounds
/// it's too dark for text and icons, which use secondary instead
class Palette {
  Palette._();

  // Dark Theme
  static const Color darkPrimary = Color(0xFF7B2CBF);
  static const Color darkOnPrimary = Colors.white;

  static const Color darkPrimaryContainer = Color(0xFF4A2370);
  static const Color darkOnPrimaryContainer = Color(0xFFEBDDF8);

  static const Color darkSecondary = Color(0xFFC49BF0);
  static const Color darkOnSecondary = Color(0xFF26123B);

  static const Color darkSecondaryContainer = Color(0xFF2E2539);
  static const Color darkOnSecondaryContainer = Color(0xFFEBDDF8);

  static const Color darkTertiary = honey;
  static const Color darkOnTertiary = onHoney;

  static const Color darkTertiaryContainer = Color(0xFF33291A);
  static const Color darkOnTertiaryContainer = Color(0xFFF6CB78);

  static const Color darkSurface = Color(0xFF111013); // Deepest
  static const Color darkSurfaceLowest = Color(0xFF161519); // +1
  static const Color darkSurfaceLow = Color(0xFF18171B); // +2
  static const Color darkSurfaceContainer = Color(0xFF1D1B21); // +3
  static const Color darkOnSurface = Color(0xFFF1EFF4);
  static const Color darkOnSurfaceVariant = Color(0xFFABA6B5);
  static const Color darkSurfaceHigh = Color(0xFF26232B); // +4
  static const Color darkSurfaceHighest = Color(0xFF2D2A33); // +5

  static const Color darkSidebar = darkSurfaceLowest;
  static const Color darkBorder = Color(0xFF4A4653);
  static const Color darkBorderSubtle = Color(0xFF2D2A33);

  static const Color darkShadow = Color(0xFF000000);
  static const Color darkShadowElevated = Color(0x78000000);
  static const Color darkScrim = Color(0xFF000000);

  static const Color darkTextDisplay = Color(0xFFF1EFF4);
  static const Color darkTextBody = Color(0xFFDAD6E0);
  static const Color darkTextDecorations = Color(0xFF8E8899);

  static const Color darkInversePrimary = Color(0xFF7B2CBF);
  static const Color darkInverseSurface = Color(0xFFF1EFF4);
  static const Color darkOnInverseSurface = Color(0xFF1F1B24);

  // ----------------- Light Theme ---------------------------------------------
  static const Color lightPrimary = Color(0xFF7B2CBF);
  static const Color lightOnPrimary = Colors.white;

  static const Color lightPrimaryContainer = Color(0xFFE4D3F4);
  static const Color lightOnPrimaryContainer = Color(0xFF3D1263);

  static const Color lightSecondary = Color(0xFF7B2CBF);
  static const Color lightOnSecondary = Colors.white;

  static const Color lightSecondaryContainer = Color(0xFFE9DFF3);
  static const Color lightOnSecondaryContainer = Color(0xFF3D1263);

  // Darker than honey, which is too bright to be seen on white
  static const Color lightTertiary = Color(0xFFB87508);
  static const Color lightOnTertiary = Colors.white;

  static const Color lightTertiaryContainer = Color(0xFFFCEFD2);
  static const Color lightOnTertiaryContainer = Color(0xFF7A5000);

  static const Color lightSurface = Color(0xFFFAF8F5);
  static const Color lightSurfaceLowest = Color(0xFFF3F0EC);
  static const Color lightSurfaceLow = Color(0xFFFAF8F5);
  static const Color lightSurfaceContainer = Color(0xFFFFFFFF); // Cards
  static const Color lightOnSurface = Color(0xFF1F1B24);
  static const Color lightOnSurfaceVariant = Color(0xFF655F6E);
  static const Color lightSurfaceHigh = Color(0xFFFFFFFF); // Menus
  static const Color lightSurfaceHighest = Color(0xFFECE8E2);

  static const Color lightSidebar = lightSurfaceLowest;
  static const Color lightBorder = Color(0xFFC9C2B9);
  static const Color lightBorderSubtle = Color(0xFFE6E1DA);
  static const Color lightShadow = Color(0x1F000000);
  static const Color lightShadowElevated = Color(0x1F000000);
  static const Color lightScrim = Color(0xFF000000);

  static const Color lightTextDisplay = Color(0xFF1F1B24);
  static const Color lightTextBody = Color(0xFF3D3846);
  static const Color lightTextDecorations = Color(0xFF8E8899);

  static const Color lightInversePrimary = Color(0xFFC49BF0);
  static const Color lightInverseSurface = Color(0xFF1D1B21);
  static const Color lightOnInverseSurface = Color(0xFFF1EFF4);

  // Behind the logo, on the login, register and splash screens
  static const Color primaryDeep = Color(0xFF5A1E91);
  static const Color primaryDeepest = Color(0xFF34115A);

  // For happy moments, like income
  static const Color honey = Color(0xFFF2B84B);
  static const Color onHoney = Color(0xFF2B1D05);
  static const Color logoLidOnLight = Color(0xFFE0A030);

  // Jars. Without red and green, which mean money going out and in, and without
  // yellow, which would look like honey
  static const Color jarViolet = Color(0xFF9A7BE8);
  static const Color jarCoral = Color(0xFFEE8A62);
  static const Color jarSky = Color(0xFF56A5E4);
  static const Color jarPink = Color(0xFFE57BB0);
  static const Color jarTeal = Color(0xFF3FB5AE);
  static const Color jarSlate = Color(0xFF8FA3B8);
  static const Color jarOrchid = Color(0xFFC98BDB);
  static const Color jarClay = Color(0xFFB9977E);
  static const Color onJar = Color(0xFF1F1B24);

  // Semantic Colors. White text is readable on them
  static const Color success = Color(0xFF1B7A48);
  static const Color darkSuccess = Color(0xFF5FD08F);
  static const Color successLight = Color(0xFFD4F5E4);

  static const Color error = Color(0xFFC23030);
  static const Color errorLight = Color(0xFFFFE5E5);
  static const Color onError = Colors.white;

  static const Color darkError = Color(0xFFF58A84);
  static const Color darkOnError = Color(0xFF3B0A08);
  static const Color darkErrorContainer = Color(0xFF4A2022);
  static const Color darkOnErrorContainer = Color(0xFFFBD0CD);

  static const Color lightErrorContainer = Color(0xFFFFE5E5);
  static const Color lightOnErrorContainer = Color(0xFFB91C1C);

  static const Color warning = Color(0xFFB4530F);
  static const Color warningLight = Color(0xFFFFEBDD);

  static const Color info = Color(0xFF2A6FB0);
  static const Color infoLight = Color(0xFFE8F4FD);

  // Misc
  static const Color transparent = Color(0x00000000);
}
