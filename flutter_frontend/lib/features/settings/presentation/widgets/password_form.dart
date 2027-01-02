import 'package:five_jars_ultra/core/config/injection_container.dart';
import 'package:five_jars_ultra/core/config/notification_service.dart';
import 'package:five_jars_ultra/features/settings/presentation/manager/change_password_cubit.dart';
import 'package:five_jars_ultra/features/settings/presentation/manager/settings_form_state.dart';
import 'package:five_jars_ultra/features/settings/presentation/widgets/settings_card.dart';
import 'package:five_jars_ultra/shared/widgets/password_field.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PasswordForm extends StatefulWidget {
  const PasswordForm({super.key});

  @override
  State<PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<PasswordForm> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (_formKey.currentState!.validate()) {
      context.read<ChangePasswordCubit>().save(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
    }
  }

  String? _validateNew(String? value) {
    if (value == null || value.isEmpty) return 'Please enter a new password';
    if (value.length < 10) {
      return 'Password must be at least 10 characters long';
    }
    if (value == _currentController.text) {
      return 'The new password must be different from the current one';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChangePasswordCubit, SettingsFormState>(
      listener: (context, state) {
        final notificationService = serviceLocator<NotificationService>();
        if (state is SettingsFormSaved) {
          _currentController.clear();
          _newController.clear();
          _confirmController.clear();
          notificationService.showSuccess('Password changed');
        } else if (state is SettingsFormFailure) {
          // What was typed stays, so that it can be corrected
          notificationService.showError(state.message);
        }
      },
      builder: (context, state) {
        final isSaving = state is SettingsFormSaving;

        return Form(
          key: _formKey,
          child: SettingsCard(
            title: 'Password',
            description: 'Changing it logs you out on all your other devices.',
            saveLabel: 'Change password',
            isSaving: isSaving,
            onSave: _onSave,
            fields: [
              PasswordField(
                controller: _currentController,
                labelText: 'Current password',
                enabled: !isSaving,
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Please enter your current password'
                    : null,
                textInputAction: TextInputAction.next,
              ),
              PasswordField(
                controller: _newController,
                labelText: 'New password',
                enabled: !isSaving,
                validator: _validateNew,
                textInputAction: TextInputAction.next,
              ),
              PasswordField(
                controller: _confirmController,
                labelText: 'Confirm new password',
                enabled: !isSaving,
                validator: (value) => value != _newController.text
                    ? 'Passwords do not match'
                    : null,
                onFieldSubmitted: (_) => _onSave(),
              ),
            ],
          ),
        );
      },
    );
  }
}
