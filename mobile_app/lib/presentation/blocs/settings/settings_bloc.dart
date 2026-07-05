import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/repositories.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._settingsRepo) : super(const SettingsInitial()) {
    on<SettingsLoadRequested>(_onLoad);
    on<SettingsSaveRequested>(_onSave);
  }

  final SettingsRepository _settingsRepo;

  Future<void> _onLoad(
    SettingsLoadRequested event,
    Emitter<SettingsState> emit,
  ) async {
    final settings = await _settingsRepo.getSettings();
    emit(SettingsLoaded(settings));
  }

  Future<void> _onSave(
    SettingsSaveRequested event,
    Emitter<SettingsState> emit,
  ) async {
    await _settingsRepo.saveSettings(event.settings);
    emit(SettingsSaved(event.settings));
  }
}
