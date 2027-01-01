import 'package:decimal/decimal.dart';
import 'package:five_jars_ultra/features/dashboard/models/jar_model.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/balance_ring.dart';
import 'package:five_jars_ultra/shared/app_text_styles.dart';
import 'package:five_jars_ultra/shared/money_colors.dart';
import 'package:five_jars_ultra/shared/money_format.dart';
import 'package:five_jars_ultra/shared/palette.dart';
import 'package:material_ui/material_ui.dart';

/// The money in all jars, how it's split between them, and the main action
class TotalBalanceCard extends StatelessWidget {
  /// On narrower screens, as of phones, the button is below, at full width
  static const double _compactWidth = 450;

  final List<JarModel> jars;
  final VoidCallback onDistributeIncome;

  const TotalBalanceCard({
    super.key,
    required this.jars,
    required this.onDistributeIncome,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // LayoutBuilder would be more exact, but it doesn't work inside
    // IntrinsicHeight, which the dashboard needs
    final isCompact = MediaQuery.sizeOf(context).width < _compactWidth;

    return Container(
      padding: EdgeInsets.all(isCompact ? 20 : 28),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: isCompact ? _buildCompact(context) : _buildWide(context),
    );
  }

  Widget _buildCompact(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _buildTotal(context, fontSize: 28)),
            const SizedBox(width: 16),
            BalanceRing(jars: jars, size: 92),
          ],
        ),
        const SizedBox(height: 20),
        _buildButton(),
      ],
    );
  }

  Widget _buildWide(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTotal(context, fontSize: 40),
              const SizedBox(height: 24),
              _buildButton(),
            ],
          ),
        ),
        const SizedBox(width: 24),
        BalanceRing(jars: jars, size: 152),
      ],
    );
  }

  Widget _buildTotal(BuildContext context, {required double fontSize}) {
    final theme = Theme.of(context);
    final total = jars.fold(Decimal.zero, (sum, jar) => sum + jar.balance);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'In all your jars',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        // Big totals shrink instead of being cut off
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatMoney(total),
            style: TextStyle(
              color: MoneyColors.of(context).balance,
              fontFamily: AppTextStyles.bodyFont,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              fontFeatures: AppTextStyles.amountFeatures,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildButton() {
    return ElevatedButton.icon(
      onPressed: onDistributeIncome,
      icon: const Icon(Icons.payments, color: Palette.honey),
      label: const Text('Distribute Income'),
    );
  }
}
