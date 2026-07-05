part of 'users_bloc.dart';

sealed class UsersEvent extends Equatable {
  const UsersEvent();
  @override
  List<Object?> get props => [];
}

class UsersLoadRequested extends UsersEvent {
  const UsersLoadRequested();
}

class UsersDeleteRequested extends UsersEvent {
  const UsersDeleteRequested(this.userId);
  final String userId;
  @override
  List<Object?> get props => [userId];
}

class UsersUpdateRequested extends UsersEvent {
  const UsersUpdateRequested({
    required this.userId,
    required this.employeeId,
    required this.name,
    required this.department,
    this.email,
    this.phone,
  });

  final String userId;
  final String employeeId;
  final String name;
  final String department;
  final String? email;
  final String? phone;

  @override
  List<Object?> get props => [userId, employeeId, name];
}
