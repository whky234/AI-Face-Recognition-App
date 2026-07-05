import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/entities.dart';
import '../../../domain/repositories/repositories.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc(this._attendanceRepo) : super(const DashboardInitial()) {
    on<DashboardLoadRequested>(_onLoad);
  }

  final AttendanceRepository _attendanceRepo;

  Future<void> _onLoad(
    DashboardLoadRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoading());
    try {
      final stats = await _attendanceRepo.getDashboardStats();
      emit(DashboardLoaded(stats));
    } catch (e) {
      emit(DashboardFailure(e.toString()));
    }
  }
}
