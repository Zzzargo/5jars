import 'package:decimal/decimal.dart';
import 'package:five_jars_ultra/features/dashboard/dtos/jar_request.dart';
import 'package:five_jars_ultra/features/dashboard/models/jar_color.dart';
import 'package:five_jars_ultra/features/dashboard/models/jar_model.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_bloc.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_event.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/dialogs/jar_dialog.dart';
import 'package:five_jars_ultra/shared/widgets/dashed_border.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// An empty place for one more jar, shown after the others. It can't be used
/// when they already take all the income
class AddJarCard extends StatelessWidget {
  final List<JarModel> jars;

  const AddJarCard({super.key, required this.jars});

  void _onNewJar(BuildContext context) async {
    // Read it now: the keyboard can push this card off the screen, which
    // removes it, and the new jar would be lost
    final jarsBloc = context.read<JarsBloc>();

    final JarRequest? request = await showDialog<JarRequest>(
      context: context,
      builder: (context) =>
          JarDialog(suggestedColor: JarColor.suggestedFor(jars)),
    );

    // If the user didn't cancel and the request is valid
    if (request != null) {
      jarsBloc.add(NewJarRequested(request));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    final coefLeft = jars.fold(
      Decimal.one,
      (left, jar) => left - jar.coefficient,
    );
    final isFull = coefLeft <= Decimal.zero;

    final (title, details) = isFull
        ? ('All income is assigned', 'To add a jar, lower the share of another')
        : (
            jars.isEmpty ? 'Add your first jar' : 'Add a jar',
            '${coefLeft * Decimal.fromInt(100)}% of income left',
          );
    final radius = BorderRadius.circular(16);

    return Padding(
      // Lines up with the jars' cards
      padding: theme.cardTheme.margin ?? EdgeInsets.zero,
      child: CustomPaint(
        foregroundPainter: DashedBorder(color: cs.outline, radius: 16),
        child: Material(
          type: MaterialType.transparency,
          child: Semantics(
            button: true,
            enabled: !isFull,
            child: InkWell(
              onTap: isFull ? null : () => _onNewJar(context),
              borderRadius: radius,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!isFull) ...[
                      Icon(Icons.add_rounded, color: cs.secondary, size: 28),
                      const SizedBox(width: 12),
                    ],
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: isFull
                            ? CrossAxisAlignment.center
                            : CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: tt.titleSmall?.copyWith(
                              color: isFull
                                  ? cs.onSurfaceVariant
                                  : cs.secondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            details,
                            textAlign: isFull ? TextAlign.center : null,
                            style: tt.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
