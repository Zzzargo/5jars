import 'package:five_jars_ultra/features/transactions/presentation/manager/latest_transactions_state.dart';
import 'package:five_jars_ultra/features/transactions/presentation/transaction_dates.dart';
import 'package:five_jars_ultra/features/transactions/presentation/widgets/transaction_row.dart';
import 'package:material_ui/material_ui.dart';

class LatestTransactionsCard extends StatelessWidget {
  final LatestTransactionsState state;
  final VoidCallback onSeeAll;

  const LatestTransactionsCard({
    super.key,
    required this.state,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Latest transactions',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: onSeeAll,
                child: Text(
                  'See all',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: cs.secondary,
                  ),
                ),
              ),
            ],
          ),
          ...switch (state) {
            LatestTransactionsLoading() => const [
              Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
            LatestTransactionsLoadFailure(:final message) => [
              _Message(message),
            ],
            LatestTransactionsLoadSuccess(groups: []) => const [
              _Message('No transactions yet'),
            ],
            LatestTransactionsLoadSuccess(:final groups) => [
              for (final group in groups) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: TransactionRow(
                    group: group,
                    when: formatDay(group.createdAt),
                  ),
                ),
              ],
            ],
          },
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;

  const _Message(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
