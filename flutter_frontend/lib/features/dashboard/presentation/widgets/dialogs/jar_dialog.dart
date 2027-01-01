import 'package:decimal/decimal.dart';
import 'package:five_jars_ultra/features/dashboard/dtos/jar_request.dart';
import 'package:five_jars_ultra/features/dashboard/models/jar_color.dart';
import 'package:five_jars_ultra/features/dashboard/models/jar_model.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/dialogs/form_dialog.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/dialogs/input_fields/coefficient_field.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/dialogs/input_fields/form_text_field.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/dialogs/input_fields/jar_color_field.dart';
import 'package:material_ui/material_ui.dart';

/// Creates a new jar or, if one is given, edits it
class JarDialog extends StatefulWidget {
  final JarModel? jar;

  /// Selected at first for a new jar
  final JarColor suggestedColor;

  const JarDialog({super.key, this.jar, this.suggestedColor = JarColor.violet});

  @override
  State<JarDialog> createState() => _JarDialogState();
}

class _JarDialogState extends State<JarDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _coeffController = TextEditingController();
  late JarColor _color = widget.jar?.color ?? widget.suggestedColor;

  @override
  void initState() {
    super.initState();

    final jar = widget.jar;
    if (jar != null) {
      _nameController.text = jar.name;
      _descController.text = jar.description ?? '';
      _coeffController.text = (jar.coefficient * Decimal.fromInt(100))
          .toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _coeffController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.jar != null;

    return FormDialog(
      title: isEditing ? "Edit Jar" : "New Jar",
      confirmText: isEditing ? "Save" : "Create",
      onConfirm: _submitJarRequest,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FormTextField(
              textController: _nameController,
              labelText: "Name",
              isRequired: true,
            ),
            const SizedBox(height: 16),
            FormTextField(
              textController: _descController,
              labelText: "Description (Optional)",
            ),
            const SizedBox(height: 16),
            CoefficientField(coefficientController: _coeffController),
            const SizedBox(height: 16),
            JarColorField(
              selected: _color,
              onChanged: (color) => setState(() => _color = color),
            ),
          ],
        ),
      ),
    );
  }

  void _submitJarRequest() {
    if (_formKey.currentState!.validate()) {
      // Return the request directly from the dialog
      final request = JarRequest(
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        coefficient:
            Decimal.parse(_coeffController.text) * Decimal.parse('0.01'),
        color: _color,
      );
      Navigator.pop(context, request);
    }
  }
}
