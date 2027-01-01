import 'package:decimal/decimal.dart';
import 'package:five_jars_ultra/core/config/injection_container.dart';
import 'package:five_jars_ultra/core/config/router/routes.dart';
import 'package:five_jars_ultra/features/dashboard/dtos/jar_request.dart';
import 'package:five_jars_ultra/features/dashboard/dtos/money_op_request.dart';
import 'package:five_jars_ultra/features/dashboard/dtos/transfer_request.dart';
import 'package:five_jars_ultra/features/dashboard/models/jar_color.dart';
import 'package:five_jars_ultra/features/dashboard/models/jar_model.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_bloc.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_event.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_state.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/dialogs/delete_jar_dialog.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/dialogs/deposit_dialog.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/dialogs/jar_dialog.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/dialogs/transfer_dialog.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/dialogs/withdraw_dialog.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/jar_icon.dart';
import 'package:five_jars_ultra/features/transactions/models/transactions_filters.dart';
import 'package:five_jars_ultra/features/transactions/presentation/manager/transactions_bloc.dart';
import 'package:five_jars_ultra/features/transactions/presentation/manager/transactions_event.dart';
import 'package:five_jars_ultra/shared/app_text_styles.dart';
import 'package:five_jars_ultra/shared/app_theme.dart';
import 'package:five_jars_ultra/shared/money_colors.dart';
import 'package:five_jars_ultra/shared/money_format.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class JarCard extends StatelessWidget {
  final JarModel jar;

  /// How full to draw the jar, from 0 to 1
  final double fullness;
  final VoidCallback? onTap;

  const JarCard({
    super.key,
    required this.jar,
    this.fullness = 0.5,
    this.onTap,
  });

  void _onDeposit(BuildContext context) async {
    final MoneyOpRequest? request = await showDialog<MoneyOpRequest>(
      context: context,
      builder: (context) => const DepositDialog(),
    );

    if (request != null && context.mounted) {
      context.read<JarsBloc>().add(JarDepositRequested(jar.id, request));
    }
  }

  void _onWithdraw(BuildContext context) async {
    final MoneyOpRequest? request = await showDialog<MoneyOpRequest>(
      context: context,
      builder: (context) => const WithdrawDialog(),
    );

    if (request != null && context.mounted) {
      context.read<JarsBloc>().add(JarWithdrawRequested(jar.id, request));
    }
  }

  @override
  Widget build(BuildContext context) {
    final coef = jar.coefficient * Decimal.fromInt(100);

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    // Let the InkWell ripple respect the card's border radius
    final cardRadius =
        (theme.cardTheme.shape as RoundedRectangleBorder?)?.borderRadius
            .resolve(Directionality.of(context)) ??
        BorderRadius.zero;

    return Card(
      // clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: cardRadius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Row(
                  children: [
                    JarIcon(color: jar.color.shade, fullness: fullness),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Tooltip(
                            // Hovering over the jar name shows the full name in case it's truncated
                            message: jar.name,
                            waitDuration: const Duration(milliseconds: 500),
                            // preferBelow: false,
                            verticalOffset: 12,
                            child: Text(
                              jar.name,
                              style: tt.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Tooltip(
                            // There isn't always room for the whole phrase
                            message: '$coef% of income',
                            waitDuration: const Duration(milliseconds: 500),
                            verticalOffset: 12,
                            child: Text(
                              '$coef%',
                              style: tt.labelSmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Balance
                  Text(
                    formatMoney(jar.balance),
                    style: tt.labelLarge?.copyWith(
                      color: MoneyColors.of(context).balance,
                      fontFeatures: AppTextStyles.amountFeatures,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CardActionIconButton(
                        icon: Icons.add_circle_outline_rounded,
                        tooltip: 'Deposit',
                        onPressed: () => _onDeposit(context),
                      ),
                      _CardActionIconButton(
                        icon: Icons.remove_circle_outline_rounded,
                        tooltip: 'Withdraw',
                        onPressed: () => _onWithdraw(context),
                      ),
                      _JarActionsMenu(jar: jar),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardActionIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const _CardActionIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: 20),
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
    );
  }
}

enum _JarAction { history, transfer, edit, delete }

class _JarActionsMenu extends StatelessWidget {
  final JarModel jar;

  const _JarActionsMenu({required this.jar});

  List<JarModel> _otherJars(BuildContext context) {
    final state = context.read<JarsBloc>().state;
    if (state is! JarsLoadSuccess) return [];
    return state.jars.where((j) => j.id != jar.id).toList();
  }

  void _onTransfer(BuildContext context) async {
    final otherJars = _otherJars(context);
    final TransferRequest? request = await showDialog<TransferRequest>(
      context: context,
      builder: (context) => TransferDialog(fromJar: jar, otherJars: otherJars),
    );

    if (request != null && context.mounted) {
      context.read<JarsBloc>().add(JarTransferRequested(jar.id, request));
    }
  }

  void _onEdit(BuildContext context) async {
    final JarRequest? request = await showDialog<JarRequest>(
      context: context,
      builder: (context) => JarDialog(jar: jar),
    );

    if (request != null && context.mounted) {
      context.read<JarsBloc>().add(JarEditRequested(jar.id, request));
    }
  }

  void _onDelete(BuildContext context) async {
    final bool? isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => DeleteJarDialog(jar: jar),
    );

    if (isConfirmed == true && context.mounted) {
      context.read<JarsBloc>().add(JarDeleteRequested(jar.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return PopupMenuButton<_JarAction>(
      tooltip: 'Jar actions',
      icon: Icon(Icons.more_vert_rounded, color: cs.onSurfaceVariant),
      offset: const Offset(0, 10),
      // Use the theme's surface container for a proper elevated feel
      color: cs.surfaceContainerHigh,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (action) {
        switch (action) {
          case _JarAction.history:
            // Update the fiters and make the data load
            serviceLocator<TransactionsBloc>().add(
              TransactionsFilterChanged(TransactionsFilters(jarId: jar.id)),
            );

            // Go to the transactions screen
            context.go(AppRoutes.transactions);
            break;

          case _JarAction.transfer:
            _onTransfer(context);
            break;
          case _JarAction.edit:
            _onEdit(context);
            break;
          case _JarAction.delete:
            _onDelete(context);
            break;
        }
      },
      itemBuilder: (context) => [
        _menuItem(
          context,
          value: _JarAction.history,
          icon: Icons.history_rounded,
          label: 'History',
          tt: tt,
          cs: cs,
        ),
        // Moving money needs another jar
        if (_otherJars(context).isNotEmpty)
          _menuItem(
            context,
            value: _JarAction.transfer,
            icon: Icons.swap_horiz_rounded,
            label: 'Transfer',
            tt: tt,
            cs: cs,
          ),
        _menuItem(
          context,
          value: _JarAction.edit,
          icon: Icons.edit_outlined,
          label: 'Edit',
          tt: tt,
          cs: cs,
        ),

        const PopupMenuDivider(height: 1),

        _menuItem(
          context,
          value: _JarAction.delete,
          icon: Icons.delete_outline_rounded,
          label: 'Delete',
          color: cs.error,
          tt: tt,
          cs: cs,
        ),
      ],
    );
  }

  PopupMenuItem<_JarAction> _menuItem(
    BuildContext context, {
    required _JarAction value,
    required IconData icon,
    required String label,
    required TextTheme tt,
    required ColorScheme cs,
    Color? color,
  }) {
    final itemColor = color ?? cs.onSurface;

    return PopupMenuItem<_JarAction>(
      value: value,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 18, color: itemColor),
          const SizedBox(width: 10),
          Text(label, style: tt.bodyMedium?.copyWith(color: itemColor)),
        ],
      ),
    );
  }
}

@Preview(name: 'Jar Card')
Widget jarCardPreview() => const _JarCardPreviewWrapper();

class _JarCardPreviewWrapper extends StatefulWidget {
  const _JarCardPreviewWrapper();

  @override
  State<_JarCardPreviewWrapper> createState() => _JarCardPreviewWrapperState();
}

class _JarCardPreviewWrapperState extends State<_JarCardPreviewWrapper> {
  Decimal jarBalance = Decimal.parse('228.51');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: JarCard(
              onTap: () => setState(() => jarBalance += Decimal.parse('50.00')),
              jar: JarModel(
                id: '1',
                name: 'Savings Jar',
                balance: jarBalance,
                coefficient: Decimal.parse('0.2'),
                color: JarColor.violet,
                createdAt: DateTime.now(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
