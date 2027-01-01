import 'package:five_jars_ultra/features/dashboard/dtos/money_op_request.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_bloc.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_event.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_state.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/dialogs/distribute_income_dialog.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/total_balance_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TotalBalanceView extends StatelessWidget {
  const TotalBalanceView({super.key});

  void _onDistributeIncome(BuildContext context) async {
    final MoneyOpRequest? request = await showDialog<MoneyOpRequest>(
      context: context,
      builder: (context) => const DistributeIncomeDialog(),
    );

    // If the user didn't cancel and the request is valid
    if (request != null && context.mounted) {
      context.read<JarsBloc>().add(DistributeIncomeRequested(request));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JarsBloc, JarsState>(
      // Keep the card while a new jar is saved, so the page doesn't jump
      buildWhen: (_, state) => state is! JarsLoading,
      builder: (context, state) => switch (state) {
        JarsLoadSuccess(:final jars) => TotalBalanceCard(
          jars: jars,
          onDistributeIncome: () => _onDistributeIncome(context),
        ),
        // JarsView, below, shows the loading and the error
        _ => const SizedBox.shrink(),
      },
    );
  }
}
