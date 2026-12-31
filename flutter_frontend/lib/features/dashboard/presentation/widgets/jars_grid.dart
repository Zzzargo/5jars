import 'package:five_jars_ultra/features/dashboard/models/jar_model.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/jar_colors.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/jar_fullness.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/jar_card.dart';
import 'package:material_ui/material_ui.dart';

class JarsGrid extends StatelessWidget {
  final List<JarModel> jars;

  const JarsGrid({super.key, required this.jars});

  @override
  Widget build(BuildContext context) {
    if (jars.isEmpty) {
      return const SliverToBoxAdapter(
        child: Center(child: Text('No jars found. Add one to start!')),
      );
    }

    final colors = jarColors(jars);
    final fullness = jarFullness(jars);

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 450,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        mainAxisExtent: 120, // Fixed height for each card to prevent overflow
      ),
      delegate: SliverChildBuilderDelegate((context, index) {
        final jar = jars[index];
        return JarCard(
          jar: jar,
          color: colors[jar.id]!,
          fullness: fullness[jar.id]!,
        );
      }, childCount: jars.length),
    );
  }
}
