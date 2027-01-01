import 'package:five_jars_ultra/features/transactions/models/transaction_group.dart';
import 'package:five_jars_ultra/features/transactions/models/transaction_type.dart';
import 'package:five_jars_ultra/features/transactions/presentation/transaction_dates.dart';
import 'package:five_jars_ultra/features/transactions/presentation/widgets/transaction_row.dart';
import 'package:five_jars_ultra/shared/app_text_styles.dart';
import 'package:five_jars_ultra/shared/money_format.dart';
import 'package:material_ui/material_ui.dart';

/// The operations, with a title and a card for each day
class TransactionsList extends StatelessWidget {
  final List<TransactionGroup> groups;

  const TransactionsList({super.key, required this.groups});

  /// Keeps the order, so it works both with the newest and the oldest first
  List<List<TransactionGroup>> get _days {
    final days = <List<TransactionGroup>>[];
    for (final group in groups) {
      final isSameDay =
          days.isNotEmpty &&
          DateUtils.isSameDay(
            days.last.last.createdAt.toLocal(),
            group.createdAt.toLocal(),
          );
      isSameDay ? days.last.add(group) : days.add([group]);
    }
    return days;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (groups.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Text(
            'No transactions found',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        for (final day in _days) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
              child: Text(
                formatDay(day.first.createdAt),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
          ),
          DecoratedSliver(
            decoration: BoxDecoration(
              color: cs.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cs.outlineVariant),
            ),
            sliver: SliverList.separated(
              itemCount: day.length,
              itemBuilder: (context, i) => _TransactionItem(
                // So that an open one stays the same when others are added
                key: ValueKey(day[i].transactions.first.correlationId),
                group: day[i],
              ),
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, indent: 16, endIndent: 16),
            ),
          ),
        ],
      ],
    );
  }
}

/// A row that, for an income, opens to show what each jar got
class _TransactionItem extends StatefulWidget {
  final TransactionGroup group;

  const _TransactionItem({super.key, required this.group});

  @override
  State<_TransactionItem> createState() => _TransactionItemState();
}

class _TransactionItemState extends State<_TransactionItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final canExpand =
        group.type == TransactionType.incomeDistribution &&
        group.transactions.length > 1;

    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        expanded: canExpand ? _isExpanded : null,
        child: InkWell(
          onTap: canExpand
              ? () => setState(() => _isExpanded = !_isExpanded)
              : null,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                TransactionRow(
                  group: group,
                  when: formatTime(context, group.createdAt),
                  isExpanded: canExpand ? _isExpanded : null,
                ),
                if (canExpand && _isExpanded) _buildShares(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShares(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontFeatures: AppTextStyles.amountFeatures,
    );

    // The biggest first, as the jars on the dashboard
    final shares = [...widget.group.transactions]
      ..sort((a, b) => b.amount.compareTo(a.amount));

    return Padding(
      // Lines up with the title of the row
      padding: const EdgeInsets.only(left: 32, top: 8),
      child: Column(
        children: [
          for (final share in shares)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      share.jarName,
                      style: style,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(formatMoney(share.amount), style: style),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
