part of 'register_bloc.dart';

sealed class RegisterEvent extends Equatable {
  const RegisterEvent();
  @override
  List<Object?> get props => [];
}

class RegisterCaptureSample extends RegisterEvent {
  const RegisterCaptureSample({required this.imageBytes});

  final List<int> imageBytes;
}

class RegisterSubmitRequested extends RegisterEvent {
  const RegisterSubmitRequested({
    required this.employeeId,
    required this.name,
    required this.department,
    this.email,
    this.phone,
  });

  final String employeeId;
  final String name;
  final String department;
  final String? email;
  final String? phone;

  @override
  List<Object?> get props => [employeeId, name];
}

class RegisterResetRequested extends RegisterEvent {
  const RegisterResetRequested();
}

class RegisterCaptureStarted extends RegisterEvent {
  const RegisterCaptureStarted();
}
