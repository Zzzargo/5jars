import 'package:five_jars_ultra/core/common/resource.dart';
import 'package:five_jars_ultra/features/auth/presentation/manager/session/auth_session_bloc.dart';
import 'package:five_jars_ultra/features/auth/presentation/manager/session/auth_session_event.dart';
import 'package:five_jars_ultra/features/dashboard/data/users_client.dart';
import 'package:five_jars_ultra/features/settings/presentation/manager/settings_form_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChangeNicknameCubit extends Cubit<SettingsFormState> {
  final UsersClient _usersClient;
  final AuthSessionBloc _sessionBloc;

  ChangeNicknameCubit(this._usersClient, this._sessionBloc)
    : super(const SettingsFormIdle());

  Future<void> save(String nickname) async {
    emit(const SettingsFormSaving());

    final result = await _usersClient.changeNickname(nickname);
    // Logging out closes the cubit
    if (isClosed) return;

    switch (result) {
      case ResourceSuccess(:final data):
        // The welcome message takes the name from the session
        _sessionBloc.add(UserUpdated(data));
        emit(const SettingsFormSaved());

      case ResourceError(:final message):
        emit(SettingsFormFailure(message));
    }
  }
}
