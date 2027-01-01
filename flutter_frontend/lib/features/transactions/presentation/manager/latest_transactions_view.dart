import 'package:five_jars_ultra/core/config/router/routes.dart';
import 'package:five_jars_ultra/features/transactions/models/transactions_filters.dart';
import 'package:five_jars_ultra/features/transactions/presentation/manager/latest_transactions_cubit.dart';
import 'package:five_jars_ultra/features/transactions/presentation/manager/latest_transactions_state.dart';
import 'package:five_jars_ultra/features/transactions/presentation/manager/transactions_bloc.dart';
import 'package:five_jars_ultra/features/transactions/presentation/manager/transactions_event.dart';
import 'package:five_jars_ultra/features/transactions/presentation/widgets/latest_transactions_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class LatestTransactionsView extends StatelessWidget {
  const LatestTransactionsView({super.key});

  void _onSeeAll(BuildContext context) {
    // The screen may still be filtered, for example by the history of a jar
    context.read<TransactionsBloc>().add(
      TransactionsFilterChanged(const TransactionsFilters()),
    );
    context.go(AppRoutes.transactions);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LatestTransactionsCubit, LatestTransactionsState>(
      builder: (context, state) => LatestTransactionsCard(
        state: state,
        onSeeAll: () => _onSeeAll(context),
      ),
    );
  }
}
