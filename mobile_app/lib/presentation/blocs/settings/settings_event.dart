part of 'settings_bloc.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class SettingsLoadRequested extends SettingsEvent {
  const SettingsLoadRequested();
}

class SettingsSaveRequested extends SettingsEvent {
  const SettingsSaveRequested(this.settings);
  final Map<String, dynamic> settings;
  @override
  List<Object?> get props => [settings];
}
