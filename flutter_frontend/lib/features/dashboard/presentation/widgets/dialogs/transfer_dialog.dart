import 'package:decimal/decimal.dart';
import 'package:five_jars_ultra/features/dashboard/dtos/transfer_request.dart';
import 'package:five_jars_ultra/features/dashboard/models/jar_model.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/dialogs/form_dialog.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/dialogs/input_fields/amount_field.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/widgets/dialogs/input_fields/form_text_field.dart';
import 'package:material_ui/material_ui.dart';

class TransferDialog extends StatefulWidget {
  final JarModel fromJar;

  /// The jars that can receive the money
  final List<JarModel> otherJars;

  const TransferDialog({
    super.key,
    required this.fromJar,
    required this.otherJars,
  });

  @override
  State<TransferDialog> createState() => _TransferDialogState();
}

class _TransferDialogState extends State<TransferDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _detailsController = TextEditingController();
  String? _toJarId;

  @override
  void initState() {
    super.initState();

    // Nothing to choose from
    if (widget.otherJars.length == 1) {
      _toJarId = widget.otherJars.single.id;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormDialog(
      title: 'Transfer from "${widget.fromJar.name}"',
      confirmText: "Transfer",
      onConfirm: _submitTransferRequest,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _toJarId,
              isExpanded: true, // Lets long names be truncated
              // Looks like the jar's menu
              dropdownColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
              decoration: const InputDecoration(labelText: "To jar"),
              items: widget.otherJars
                  .map(
                    (jar) => DropdownMenuItem(
                      value: jar.id,
                      child: Text(jar.name, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (jarId) => _toJarId = jarId,
              validator: (jarId) => jarId == null ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            AmountField(
              amountController: _amountController,
              available: widget.fromJar.balance,
            ),
            const SizedBox(height: 16),
            FormTextField(
              textController: _detailsController,
              labelText: "Details (Optional)",
            ),
          ],
        ),
      ),
    );
  }

  void _submitTransferRequest() {
    if (_formKey.currentState!.validate()) {
      // Return the request directly from the dialog
      final request = TransferRequest(
        toJarId: _toJarId!,
        amount: Decimal.parse(_amountController.text),
        description: _detailsController.text.trim(),
      );
      Navigator.pop(context, request);
    }
  }
}
