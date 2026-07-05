part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested(this.username, this.password);
  final String username;
  final String password;
  @override
  List<Object?> get props => [username];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
