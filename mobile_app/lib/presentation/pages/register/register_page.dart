import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../../../core/constants/app_constants.dart';
import '../../blocs/register/register_bloc.dart';
import '../../widgets/camera_preview_widget.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _employeeId = TextEditingController();
  final _name = TextEditingController();
  final _department = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _cameraKey = GlobalKey<CameraPreviewWidgetState>();
  bool _capturing = false;
  bool _cameraReady = false;
  String _statusMessage = 'Position face in frame. Tap Start Capture.';

  @override
  void dispose() {
    _employeeId.dispose();
    _name.dispose();
    _department.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _onFrame(InputImage? input, List<int> bytes, int w, int h) {
    if (!_capturing) return;
    context.read<RegisterBloc>().add(RegisterCaptureSample(imageBytes: bytes));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: BlocConsumer<RegisterBloc, RegisterState>(
        listener: (context, state) {
          if (state is RegisterSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('User registered successfully')),
            );
            context.read<RegisterBloc>().add(const RegisterResetRequested());
            _employeeId.clear();
            _name.clear();
            _department.clear();
            _email.clear();
            _phone.clear();
            setState(() => _capturing = false);
            _cameraKey.currentState?.stopCapture();
          } else if (state is RegisterFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final samples = state is RegisterCapturing
              ? state.samples
              : state is RegisterInitial
                  ? 0
                  : 0;
          final message = state is RegisterCapturing
              ? state.message
              : _statusMessage;

          return LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 700;
              final form = _buildForm(context, state, samples);
              final camera = Column(
                children: [
                  CameraPreviewWidget(
                    key: _cameraKey,
                    onFrame: _onFrame,
                    onReady: () => setState(() => _cameraReady = true),
                    onError: (msg) => setState(() => _statusMessage = msg),
                    processEveryMs: 1500,
                  ),
                  const SizedBox(height: 8),
                  Text(message, style: const TextStyle(color: Colors.grey)),
                ],
              );
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: form),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: camera),
                  ],
                );
              }
              return SingleChildScrollView(
                child: Column(children: [form, const SizedBox(height: 16), camera]),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildForm(BuildContext context, RegisterState state, int samples) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Register User', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        TextField(
            controller: _employeeId,
            decoration: const InputDecoration(labelText: 'Employee ID *')),
        TextField(
            controller: _name, decoration: const InputDecoration(labelText: 'Full Name *')),
        TextField(
            controller: _department,
            decoration: const InputDecoration(labelText: 'Department')),
        TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
        TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone')),
        const SizedBox(height: 16),
        LinearProgressIndicator(
          value: samples / AppConstants.maxFaceSamples,
          minHeight: 8,
        ),
        Text('$samples / ${AppConstants.maxFaceSamples} samples'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            ElevatedButton(
              onPressed: !_cameraReady
                  ? null
                  : () {
                      setState(() => _capturing = !_capturing);
                      if (_capturing) {
                        context
                            .read<RegisterBloc>()
                            .add(const RegisterCaptureStarted());
                        _cameraKey.currentState?.startCapture();
                      } else {
                        _cameraKey.currentState?.stopCapture();
                        setState(() => _statusMessage = 'Capture stopped');
                      }
                    },
              child: Text(
                !_cameraReady
                    ? 'Camera loading...'
                    : _capturing
                        ? 'Stop Capture'
                        : 'Start Capture',
              ),
            ),
            ElevatedButton(
              onPressed: state is RegisterSubmitting
                  ? null
                  : () {
                      final email = _email.text.trim();
                      final phone = _phone.text.trim();
                      context.read<RegisterBloc>().add(RegisterSubmitRequested(
                            employeeId: _employeeId.text.trim(),
                            name: _name.text.trim(),
                            department: _department.text.trim(),
                            email: email.isEmpty ? null : email,
                            phone: phone.isEmpty ? null : phone,
                          ));
                    },
              child: state is RegisterSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Register User'),
            ),
            OutlinedButton(
              onPressed: () {
                context.read<RegisterBloc>().add(const RegisterResetRequested());
                _cameraKey.currentState?.stopCapture();
                setState(() => _capturing = false);
              },
              child: const Text('Reset'),
            ),
          ],
        ),
      ],
    );
  }
}
