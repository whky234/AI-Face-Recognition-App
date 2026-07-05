import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/datasources/api_client.dart';
import '../../../domain/repositories/repositories.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._authRepo, this._apiClient) : super(const AuthInitial()) {
    on<AuthLoginRequested>(_onLogin);
    on<AuthLogoutRequested>(_onLogout);
  }

  final AuthRepository _authRepo;
  final ApiClient _apiClient;

  Future<void> _onLogin(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final admin = await _authRepo.login(event.username, event.password);
      emit(AuthAuthenticated(admin.username));
    } catch (e) {
      emit(AuthFailure(e.toString()));
      emit(const AuthInitial());
    }
  }

  void _onLogout(AuthLogoutRequested event, Emitter<AuthState> emit) {
    _apiClient.setToken(null);
    emit(const AuthInitial());
  }
}
