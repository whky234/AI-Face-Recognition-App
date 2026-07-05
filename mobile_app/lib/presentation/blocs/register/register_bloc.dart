import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/datasources/api_client.dart';
import '../../../data/repositories/api_repository_impl.dart';

part 'register_event.dart';
part 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  RegisterBloc(this._apiUserRepo) : super(const RegisterInitial()) {
    on<RegisterCaptureSample>(_onCapture);
    on<RegisterSubmitRequested>(_onSubmit);
    on<RegisterResetRequested>(_onReset);
    on<RegisterCaptureStarted>(_onCaptureStarted);
  }

  final ApiUserRepository _apiUserRepo;

  final List<List<int>> _imageBytes = [];

  void _onCaptureStarted(
    RegisterCaptureStarted event,
    Emitter<RegisterState> emit,
  ) {
    emit(RegisterCapturing(
      samples: _imageBytes.length,
      message: 'Camera active — Python server will validate faces',
    ));
  }

  Future<void> _onCapture(
    RegisterCaptureSample event,
    Emitter<RegisterState> emit,
  ) async {
    if (_imageBytes.length >= AppConstants.maxFaceSamples) {
      emit(RegisterCapturing(
        samples: _imageBytes.length,
        message: '${AppConstants.maxFaceSamples} samples captured. Tap Register User.',
      ));
      return;
    }

    try {
      final b64 = ApiClient.bytesToBase64(event.imageBytes);
      final result = await _apiUserRepo.validateSample(b64);
      final valid = result['valid'] as bool? ?? false;
      final message = result['message'] as String? ?? 'Validation failed';

      if (!valid) {
        emit(RegisterCapturing(
          samples: _imageBytes.length,
          message: message,
        ));
        return;
      }

      _imageBytes.add(event.imageBytes);
      emit(RegisterCapturing(
        samples: _imageBytes.length,
        message:
            'Captured ${_imageBytes.length}/${AppConstants.maxFaceSamples} — move head slightly',
      ));
    } catch (e) {
      emit(RegisterCapturing(
        samples: _imageBytes.length,
        message: 'Server error: $e',
      ));
    }
  }

  Future<void> _onSubmit(
    RegisterSubmitRequested event,
    Emitter<RegisterState> emit,
  ) async {
    if (_imageBytes.length < AppConstants.minFaceSamples) {
      emit(RegisterFailure(
        'Need ${AppConstants.minFaceSamples} samples, have ${_imageBytes.length}',
      ));
      return;
    }

    emit(const RegisterSubmitting());
    try {
      final images = _imageBytes.map(ApiClient.bytesToBase64).toList();
      await _apiUserRepo.registerUserWithImages(
        employeeId: event.employeeId,
        name: event.name,
        department: event.department,
        email: event.email,
        phone: event.phone,
        imagesBase64: images,
      );
      _imageBytes.clear();
      emit(const RegisterSuccess());
    } catch (e) {
      emit(RegisterFailure(e.toString()));
      emit(RegisterCapturing(
        samples: _imageBytes.length,
        message: 'Registration failed: $e',
      ));
    }
  }

  void _onReset(RegisterResetRequested event, Emitter<RegisterState> emit) {
    _imageBytes.clear();
    emit(const RegisterInitial());
  }
}
