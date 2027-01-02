/// The state of one form of the settings screen
sealed class SettingsFormState {
  const SettingsFormState();
}

final class SettingsFormIdle extends SettingsFormState {
  const SettingsFormIdle();
}

final class SettingsFormSaving extends SettingsFormState {
  const SettingsFormSaving();
}

final class SettingsFormSaved extends SettingsFormState {
  const SettingsFormSaved();
}

final class SettingsFormFailure extends SettingsFormState {
  final String message;
  const SettingsFormFailure(this.message);
}
