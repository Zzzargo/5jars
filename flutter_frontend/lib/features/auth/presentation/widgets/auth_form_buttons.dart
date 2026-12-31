import 'package:material_ui/material_ui.dart';

/// The main button of the login and register forms, as wide as the fields
class AuthSubmitButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        // Desktop would make it shorter
        visualDensity: VisualDensity.standard,
      ),
      child: isLoading
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 3),
            )
          : Text(label),
    );
  }
}

/// A question with a link to the other form, for example "Don't have an
/// account? Register"
class AuthSwitchLink extends StatelessWidget {
  final String question;
  final String linkLabel;
  final VoidCallback onPressed;

  const AuthSwitchLink({
    super.key,
    required this.question,
    required this.linkLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textStyle = theme.textTheme.bodyMedium;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          question,
          style: textStyle?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            textStyle: textStyle?.copyWith(fontWeight: FontWeight.w600),
          ),
          child: Text(linkLabel),
        ),
      ],
    );
  }
}
