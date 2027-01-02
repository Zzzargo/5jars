import 'package:material_ui/material_ui.dart';

/// A password input with a button that shows or hides the text
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final bool enabled;
  final TextStyle? style;
  final FormFieldValidator<String>? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  const PasswordField({
    super.key,
    required this.controller,
    required this.labelText,
    this.enabled = true,
    this.style,
    this.validator,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _isObscured = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      style: widget.style,
      obscureText: _isObscured,
      obscuringCharacter: '•',
      decoration: InputDecoration(
        labelText: widget.labelText,
        prefixIcon: const Icon(Icons.lock_outline),
        // Tab goes to the next field, not to this button
        suffixIcon: ExcludeFocus(
          child: IconButton(
            tooltip: _isObscured ? 'Show password' : 'Hide password',
            icon: Icon(
              _isObscured
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            // React gang has been here
            onPressed: () => setState(() => _isObscured = !_isObscured),
          ),
        ),
      ),
      validator: widget.validator,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
    );
  }
}
