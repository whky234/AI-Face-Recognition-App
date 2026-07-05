import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/api_repository_impl.dart';
import '../../../domain/entities/entities.dart';

part 'users_event.dart';
part 'users_state.dart';

class UsersBloc extends Bloc<UsersEvent, UsersState> {
  UsersBloc(this._userRepo) : super(const UsersInitial()) {
    on<UsersLoadRequested>(_onLoad);
    on<UsersDeleteRequested>(_onDelete);
    on<UsersUpdateRequested>(_onUpdate);
  }

  final ApiUserRepository _userRepo;

  Future<void> _onLoad(UsersLoadRequested event, Emitter<UsersState> emit) async {
    emit(const UsersLoading());
    try {
      final users = await _userRepo.getAllUsers();
      emit(UsersLoaded(users));
    } catch (e) {
      emit(UsersFailure(e.toString()));
    }
  }

  Future<void> _onDelete(
    UsersDeleteRequested event,
    Emitter<UsersState> emit,
  ) async {
    final current = state;
    if (current is! UsersLoaded) return;
    emit(const UsersLoading());
    try {
      await _userRepo.deleteUser(event.userId);
      final users = await _userRepo.getAllUsers();
      emit(UsersLoaded(users));
    } catch (e) {
      emit(UsersFailure(e.toString()));
      emit(current);
    }
  }

  Future<void> _onUpdate(
    UsersUpdateRequested event,
    Emitter<UsersState> emit,
  ) async {
    final current = state;
    if (current is! UsersLoaded) return;
    emit(const UsersLoading());
    try {
      await _userRepo.updateUser(
        userId: event.userId,
        employeeId: event.employeeId,
        name: event.name,
        department: event.department,
        email: event.email,
        phone: event.phone,
      );
      final users = await _userRepo.getAllUsers();
      emit(UsersLoaded(users));
    } catch (e) {
      emit(UsersFailure(e.toString()));
      emit(current);
    }
  }
}
