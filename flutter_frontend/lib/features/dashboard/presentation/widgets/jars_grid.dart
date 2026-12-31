import 'package:five_jars_ultra/features/dashboard/models/jar_model.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/jar_colors.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/jar_fullness.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/add_jar_card.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/jar_card.dart';
import 'package:material_ui/material_ui.dart';

/// The jars and, after them, the card that adds one more
class JarsGrid extends StatelessWidget {
  static const double _maxCardWidth = 450;
  static const double _spacing = 16;

  final List<JarModel> jars;

  const JarsGrid({super.key, required this.jars});

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        // In one column, as on phones, the last card doesn't have to be as
        // tall as the jars
        if (constraints.crossAxisExtent <= _maxCardWidth) {
          return SliverMainAxisGroup(
            slivers: [
              if (jars.isNotEmpty) _buildGrid(withAddCard: false),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: jars.isEmpty ? 0 : _spacing),
                  child: AddJarCard(jars: jars),
                ),
              ),
            ],
          );
        }

        return _buildGrid(withAddCard: true);
      },
    );
  }

  Widget _buildGrid({required bool withAddCard}) {
    final colors = jarColors(jars);
    final fullness = jarFullness(jars);

    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: _maxCardWidth,
        mainAxisSpacing: _spacing,
        crossAxisSpacing: _spacing,
        mainAxisExtent: 120, // Fixed height for each card to prevent overflow
      ),
      delegate: SliverChildBuilderDelegate((context, index) {
        if (index == jars.length) return AddJarCard(jars: jars);

        final jar = jars[index];
        return JarCard(
          jar: jar,
          color: colors[jar.id]!,
          fullness: fullness[jar.id]!,
        );
      }, childCount: jars.length + (withAddCard ? 1 : 0)),
    );
  }
}
