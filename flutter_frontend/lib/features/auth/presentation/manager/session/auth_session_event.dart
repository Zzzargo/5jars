import 'package:five_jars_ultra/features/auth/models/user_model.dart';

sealed class AuthSessionEvent {}

final class AppStarted extends AuthSessionEvent {}

// Triggered when LoginBloc or RegisterBloc succeeds
final class UserLoggedIn extends AuthSessionEvent {
  final UserModel user;
  UserLoggedIn(this.user);
}

// Triggered when the logged in user changes their own data
final class UserUpdated extends AuthSessionEvent {
  final UserModel user;
  UserUpdated(this.user);
}

final class UserLoggedOut extends AuthSessionEvent {}
