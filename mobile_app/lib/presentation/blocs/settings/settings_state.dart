part of 'settings_bloc.dart';

sealed class SettingsState extends Equatable {
  const SettingsState();
  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {
  const SettingsInitial();
}

class SettingsLoaded extends SettingsState {
  const SettingsLoaded(this.settings);
  final Map<String, dynamic> settings;
  @override
  List<Object?> get props => [settings];
}

class SettingsSaved extends SettingsState {
  const SettingsSaved(this.settings);
  final Map<String, dynamic> settings;
  @override
  List<Object?> get props => [settings];
}
