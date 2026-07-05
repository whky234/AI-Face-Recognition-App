import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/api_repository_impl.dart';
import '../../../domain/entities/entities.dart';

part 'reports_event.dart';
part 'reports_state.dart';

enum ReportType { daily, weekly, monthly }

class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  ReportsBloc(this._reportRepo) : super(const ReportsInitial()) {
    on<ReportsLoadRequested>(_onLoad);
  }

  final ApiReportRepository _reportRepo;

  Future<void> _onLoad(ReportsLoadRequested event, Emitter<ReportsState> emit) async {
    emit(const ReportsLoading());
    try {
      final type = switch (event.type) {
        ReportType.daily => 'daily',
        ReportType.weekly => 'weekly',
        ReportType.monthly => 'monthly',
      };
      final records = await _reportRepo.getReports(type);
      emit(ReportsLoaded(records, event.type));
    } catch (e) {
      emit(ReportsFailure(e.toString()));
    }
  }

  static String formatCsv(List<AttendanceEntity> records) {
    final buf = StringBuffer('Date,Time,Employee ID,Name,Department,Confidence\n');
    for (final r in records) {
      buf.writeln(
        '${r.attendanceDate.toIso8601String().substring(0, 10)},'
        '${r.checkInTime.hour}:${r.checkInTime.minute},'
        '${r.employeeId ?? ""},${r.userName ?? ""},${r.department ?? ""},'
        '${(r.confidence * 100).toStringAsFixed(1)}%',
      );
    }
    return buf.toString();
  }
}
