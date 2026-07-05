part of 'register_bloc.dart';

sealed class RegisterState extends Equatable {
  const RegisterState();
  @override
  List<Object?> get props => [];
}

class RegisterInitial extends RegisterState {
  const RegisterInitial();
}

class RegisterCapturing extends RegisterState {
  const RegisterCapturing({required this.samples, required this.message});
  final int samples;
  final String message;
  @override
  List<Object?> get props => [samples, message];
}

class RegisterSubmitting extends RegisterState {
  const RegisterSubmitting();
}

class RegisterSuccess extends RegisterState {
  const RegisterSuccess();
}

class RegisterFailure extends RegisterState {
  const RegisterFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
