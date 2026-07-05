part of 'reports_bloc.dart';

sealed class ReportsEvent extends Equatable {
  const ReportsEvent();
  @override
  List<Object?> get props => [];
}

class ReportsLoadRequested extends ReportsEvent {
  const ReportsLoadRequested(this.type);
  final ReportType type;
  @override
  List<Object?> get props => [type];
}
