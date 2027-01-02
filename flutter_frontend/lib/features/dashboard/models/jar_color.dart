import 'package:five_jars_ultra/features/dashboard/models/jar_model.dart';
import 'package:five_jars_ultra/shared/palette.dart';
import 'package:material_ui/material_ui.dart';

/// The colors a jar can have, in the same order as the backend's `JarColor`.
/// Only their names are saved, so the shades can change at any time
enum JarColor {
  violet('VIOLET', 'Violet', Palette.jarViolet),
  coral('CORAL', 'Coral', Palette.jarCoral),
  sky('SKY', 'Sky', Palette.jarSky),
  pink('PINK', 'Pink', Palette.jarPink),
  teal('TEAL', 'Teal', Palette.jarTeal),
  slate('SLATE', 'Slate', Palette.jarSlate),
  orchid('ORCHID', 'Orchid', Palette.jarOrchid),
  clay('CLAY', 'Clay', Palette.jarClay);

  const JarColor(this.apiValue, this.displayName, this.shade);

  final String apiValue;
  final String displayName;
  final Color shade;

  /// An unknown color, as from a newer backend, isn't worth failing for. Default=violet
  static JarColor fromApi(String? value) =>
      values.firstWhere((c) => c.apiValue == value, orElse: () => violet);

  /// For a new jar: the first unused color or, once all are taken, the first of
  /// those used the least. The backend does the same if it gets no color
  static JarColor suggestedFor(List<JarModel> jars) {
    int uses(JarColor color) => jars.where((j) => j.color == color).length;

    return values.reduce((a, b) => uses(b) < uses(a) ? b : a);
  }
}
