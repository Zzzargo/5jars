import 'package:five_jars_ultra/features/transactions/models/transaction_group.dart';
import 'package:five_jars_ultra/features/transactions/models/transaction_type.dart';
import 'package:five_jars_ultra/features/transactions/presentation/manager/latest_transactions_state.dart';
import 'package:five_jars_ultra/shared/app_text_styles.dart';
import 'package:five_jars_ultra/shared/money_colors.dart';
import 'package:five_jars_ultra/shared/money_format.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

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
              for (final group in groups) _TransactionRow(group),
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

class _TransactionRow extends StatelessWidget {
  final TransactionGroup group;

  const _TransactionRow(this.group);

  String _formatDate(DateTime utcDate) {
    final date = utcDate.toLocal();
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    if (DateUtils.isSameDay(date, now)) return 'Today';
    if (DateUtils.isSameDay(date, yesterday)) return 'Yesterday';
    return DateFormat(
      date.year == now.year ? 'MMM d' : 'MMM d, yyyy',
    ).format(date);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final money = MoneyColors.of(context);

    // A transfer has no sign or color: the total stays the same
    final (icon, iconColor, sign, amountColor) = switch (group.type) {
      TransactionType.incomeDistribution => (
        Icons.payments,
        cs.tertiary,
        '+',
        money.moneyIn,
      ),
      TransactionType.deposit => (
        Icons.add_circle_outline_rounded,
        money.moneyIn,
        '+',
        money.moneyIn,
      ),
      TransactionType.withdrawal => (
        Icons.remove_circle_outline_rounded,
        money.moneyOut,
        '-',
        money.moneyOut,
      ),
      TransactionType.transferOut || TransactionType.transferIn => (
        Icons.swap_horiz_rounded,
        cs.onSurfaceVariant,
        '',
        cs.onSurface,
      ),
    };

    final detailsStyle = tt.labelSmall?.copyWith(color: cs.onSurfaceVariant);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group.title,
                  style: tt.bodyMedium?.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  group.jars,
                  style: detailsStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$sign${formatMoney(group.amount)}',
                style: tt.bodyMedium?.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.w600,
                  fontFeatures: AppTextStyles.amountFeatures,
                ),
              ),
              Text(_formatDate(group.createdAt), style: detailsStyle),
            ],
          ),
        ],
      ),
    );
  }
}
