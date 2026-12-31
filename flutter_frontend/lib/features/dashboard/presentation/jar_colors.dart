import 'package:five_jars_ultra/features/dashboard/models/jar_model.dart';
import 'package:five_jars_ultra/shared/palette.dart';
import 'package:material_ui/material_ui.dart';

/// Gives each jar a color, by jar ID. They are given in the order the jars were
/// created, so adding or editing a jar doesn't change the others' colors
Map<String, Color> jarColors(List<JarModel> jars) {
  final oldestFirst = [...jars]
    ..sort((a, b) {
      final byDate = a.createdAt.compareTo(b.createdAt);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });

  return {
    for (final (i, jar) in oldestFirst.indexed)
      jar.id: Palette.jars[i % Palette.jars.length],
  };
}
