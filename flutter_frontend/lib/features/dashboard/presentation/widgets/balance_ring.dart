import 'package:decimal/decimal.dart';
import 'package:five_jars_ultra/features/dashboard/models/jar_model.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/jar_colors.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

/// Shows how the money is split between the jars now. It uses their balances,
/// while their icons show the coefficients
class BalanceRing extends StatelessWidget {
  final List<JarModel> jars;
  final double size;

  const BalanceRing({super.key, required this.jars, required this.size});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = jarColors(jars);
    final thickness = size * 0.16;

    PieChartSectionData section(double value, Color color) =>
        PieChartSectionData(
          value: value,
          color: color,
          radius: thickness,
          showTitle: false,
        );

    final sections = [
      for (final jar in jars)
        if (jar.balance > Decimal.zero)
          // Floating point is fine here, it's only the size of a slice
          section(jar.balance.toDouble(), colors[jar.id]!),
    ];

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: PieChart(
          PieChartData(
            startDegreeOffset: -90,
            sectionsSpace: sections.length > 1 ? 3 : 0,
            centerSpaceRadius: size / 2 - thickness,
            // Without money, an empty ring
            sections: sections.isEmpty
                ? [section(1, cs.surfaceContainerHighest)]
                : sections,
          ),
        ),
      ),
    );
  }
}
