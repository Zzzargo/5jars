import 'package:five_jars_ultra/features/transactions/models/transaction_group.dart';
import 'package:five_jars_ultra/features/transactions/models/transaction_type.dart';
import 'package:five_jars_ultra/shared/app_text_styles.dart';
import 'package:five_jars_ultra/shared/money_colors.dart';
import 'package:five_jars_ultra/shared/money_format.dart';
import 'package:material_ui/material_ui.dart';

/// One operation: what it was, its jars, its amount and when it was made
class TransactionRow extends StatelessWidget {
  final TransactionGroup group;
  final String when;

  /// Whether its details are shown below, or null if it has none
  final bool? isExpanded;

  const TransactionRow({
    super.key,
    required this.group,
    required this.when,
    this.isExpanded,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final money = MoneyColors.of(context);

    final (icon, iconColor) = switch (group.type) {
      TransactionType.incomeDistribution => (Icons.payments, cs.tertiary),
      TransactionType.deposit => (
        Icons.add_circle_outline_rounded,
        money.moneyIn,
      ),
      TransactionType.withdrawal => (
        Icons.remove_circle_outline_rounded,
        money.moneyOut,
      ),
      TransactionType.transferOut || TransactionType.transferIn => (
        Icons.swap_horiz_rounded,
        cs.onSurfaceVariant,
      ),
    };

    final (sign, amountColor) = switch (group.type) {
      // With both jars, a transfer has no sign or color: the total is the same
      _ when group.isWholeTransfer => ('', cs.onSurface),
      TransactionType.incomeDistribution ||
      TransactionType.deposit ||
      TransactionType.transferIn => ('+', money.moneyIn),
      TransactionType.withdrawal ||
      TransactionType.transferOut => ('-', money.moneyOut),
    };

    final detailsStyle = tt.labelSmall?.copyWith(color: cs.onSurfaceVariant);

    return Row(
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
              Row(
                children: [
                  Flexible(
                    child: Text(
                      group.jars,
                      style: detailsStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isExpanded != null)
                    Icon(
                      isExpanded!
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 16,
                      color: cs.onSurfaceVariant,
                    ),
                ],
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
            Text(when, style: detailsStyle),
          ],
        ),
      ],
    );
  }
}
