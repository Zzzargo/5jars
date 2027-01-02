import 'package:five_jars_ultra/core/common/resource.dart';
import 'package:five_jars_ultra/features/auth/data/auth_client.dart';
import 'package:five_jars_ultra/features/settings/presentation/manager/settings_form_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChangePasswordCubit extends Cubit<SettingsFormState> {
  final AuthClient _authClient;

  ChangePasswordCubit(this._authClient) : super(const SettingsFormIdle());

  Future<void> save({
    required String currentPassword,
    required String newPassword,
  }) async {
    emit(const SettingsFormSaving());

    final result = await _authClient.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    // Logging out closes the cubit
    if (isClosed) return;

    switch (result) {
      case ResourceSuccess():
        emit(const SettingsFormSaved());

      case ResourceError(:final message):
        emit(SettingsFormFailure(message));
    }
  }
}
