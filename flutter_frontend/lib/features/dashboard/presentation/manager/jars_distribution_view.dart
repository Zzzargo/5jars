import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_bloc.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_state.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/jars_distribution_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class JarsDistributionView extends StatelessWidget {
  const JarsDistributionView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return BlocBuilder<JarsBloc, JarsState>(
      builder: (context, state) {
        if (state is JarsLoadSuccess && state.jars.isNotEmpty) {
          return JarsDistributionChart(jars: state.jars);
        }

        // Return a "Ghost" or "Empty" version of the chart while loading or if empty
        return Container(
          height: 240,
          decoration: BoxDecoration(
            color: cs.surfaceContainer,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Center(
            child: Text(
              "Waiting for account data...",
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ),
        );
      },
    );
  }
}
