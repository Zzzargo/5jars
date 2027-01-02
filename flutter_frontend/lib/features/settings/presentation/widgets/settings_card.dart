import 'package:material_ui/material_ui.dart';

/// A section of the settings screen: a title, the fields and a save button
class SettingsCard extends StatelessWidget {
  final String title;
  final String description;
  final List<Widget> fields;
  final String saveLabel;
  final bool isSaving;

  /// Null disables the button
  final VoidCallback? onSave;

  const SettingsCard({
    super.key,
    required this.title,
    required this.description,
    required this.fields,
    required this.saveLabel,
    required this.isSaving,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: tt.titleSmall?.copyWith(
              color: cs.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          for (final field in fields) ...[field, const SizedBox(height: 16)],
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: isSaving ? null : onSave,
              child: isSaving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  : Text(saveLabel),
            ),
          ),
        ],
      ),
    );
  }
}
