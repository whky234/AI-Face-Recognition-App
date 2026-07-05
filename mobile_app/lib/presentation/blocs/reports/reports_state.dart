part of 'reports_bloc.dart';

sealed class ReportsState extends Equatable {
  const ReportsState();
  @override
  List<Object?> get props => [];
}

class ReportsInitial extends ReportsState {
  const ReportsInitial();
}

class ReportsLoading extends ReportsState {
  const ReportsLoading();
}

class ReportsLoaded extends ReportsState {
  const ReportsLoaded(this.records, this.type);
  final List<AttendanceEntity> records;
  final ReportType type;
  @override
  List<Object?> get props => [records, type];
}

class ReportsFailure extends ReportsState {
  const ReportsFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
