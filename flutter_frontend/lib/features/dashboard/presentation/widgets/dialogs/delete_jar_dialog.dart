import 'package:decimal/decimal.dart';
import 'package:five_jars_ultra/features/dashboard/models/jar_model.dart';
import 'package:material_ui/material_ui.dart';

/// Asks to confirm the deletion of a jar and returns true if the user agrees.
/// If the jar still has money, it only explains why it can't be deleted
class DeleteJarDialog extends StatelessWidget {
  final JarModel jar;

  const DeleteJarDialog({super.key, required this.jar});

  // Keeps the text from stretching across wide screens
  static const _constraints = BoxConstraints(minWidth: 280, maxWidth: 440);

  @override
  Widget build(BuildContext context) {
    // The backend checks this too, but here the user finds out before trying
    if (jar.balance != Decimal.zero) {
      return AlertDialog(
        constraints: _constraints,
        title: const Text("This jar still has money"),
        content: Text(
          'Only empty jars can be deleted. '
          'Withdraw the money from "${jar.name}" first.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("OK"),
          ),
        ],
      );
    }

    final cs = Theme.of(context).colorScheme;
    final percentage = jar.coefficient * Decimal.fromInt(100);

    return AlertDialog(
      constraints: _constraints,
      title: const Text("Delete Jar"),
      content: Text(
        'Delete "${jar.name}"? Its transactions will stay in your history.\n\n'
        'This frees $percentage% of your income. Give it to other jars, '
        'because income can only be distributed when they add up to 100%.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: cs.error,
            foregroundColor: cs.onError,
          ),
          child: const Text("Delete"),
        ),
      ],
    );
  }
}
