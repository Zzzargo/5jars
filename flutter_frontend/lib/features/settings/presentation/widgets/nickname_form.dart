import 'package:five_jars_ultra/core/config/injection_container.dart';
import 'package:five_jars_ultra/core/config/notification_service.dart';
import 'package:five_jars_ultra/features/auth/presentation/manager/session/auth_session_bloc.dart';
import 'package:five_jars_ultra/features/auth/presentation/manager/session/auth_session_state.dart';
import 'package:five_jars_ultra/features/settings/presentation/manager/change_nickname_cubit.dart';
import 'package:five_jars_ultra/features/settings/presentation/manager/settings_form_state.dart';
import 'package:five_jars_ultra/features/settings/presentation/widgets/settings_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class NicknameForm extends StatefulWidget {
  const NicknameForm({super.key});

  @override
  State<NicknameForm> createState() => _NicknameFormState();
}

class _NicknameFormState extends State<NicknameForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nicknameController;

  @override
  void initState() {
    super.initState();
    _nicknameController = TextEditingController(
      text: _nicknameOf(context.read<AuthSessionBloc>().state),
    );
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  static String _nicknameOf(AuthSessionState state) => switch (state) {
    AuthSessionAuthenticated(:final user) => user.nickname,
    _ => '',
  };

  void _onSave() {
    if (_formKey.currentState!.validate()) {
      context.read<ChangeNicknameCubit>().save(_nicknameController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final savedNickname = _nicknameOf(context.watch<AuthSessionBloc>().state);

    return BlocConsumer<ChangeNicknameCubit, SettingsFormState>(
      listener: (context, state) {
        final notificationService = serviceLocator<NotificationService>();
        if (state is SettingsFormSaved) {
          notificationService.showSuccess('Name changed');
        } else if (state is SettingsFormFailure) {
          notificationService.showError(state.message);
        }
      },
      builder: (context, state) {
        final isSaving = state is SettingsFormSaving;

        return Form(
          key: _formKey,
          // Rebuilds on typing, because there is nothing to save until the
          // name is different
          child: ListenableBuilder(
            listenable: _nicknameController,
            builder: (context, _) {
              final isChanged =
                  _nicknameController.text.trim() != savedNickname;

              return SettingsCard(
                title: 'Name',
                description:
                    'How the app greets you. Your username stays the same.',
                saveLabel: 'Save',
                isSaving: isSaving,
                onSave: isChanged ? _onSave : null,
                fields: [
                  TextFormField(
                    controller: _nicknameController,
                    enabled: !isSaving,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    // The limits are the same as the backend's
                    validator: (value) {
                      final length = value?.trim().length ?? 0;
                      if (length == 0) return 'Please enter your name';
                      if (length < 2 || length > 50) {
                        return 'Name must have between 2 and 50 characters';
                      }
                      return null;
                    },
                    onFieldSubmitted: (_) {
                      if (isChanged) _onSave();
                    },
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
