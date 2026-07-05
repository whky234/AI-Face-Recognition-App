import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/settings/settings_bloc.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  double _tolerance = 0.5;
  double _confidence = 0.5;
  bool _darkTheme = true;
  bool _requireBlink = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: BlocConsumer<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is SettingsLoaded || state is SettingsSaved) {
            final s = state is SettingsLoaded
                ? state.settings
                : (state as SettingsSaved).settings;
            setState(() {
              _tolerance = (s['tolerance'] as num?)?.toDouble() ?? 0.5;
              _confidence = (s['confidence'] as num?)?.toDouble() ?? 0.5;
              _darkTheme = s['darkTheme'] as bool? ?? true;
              _requireBlink = s['requireBlink'] as bool? ?? true;
            });
          }
          if (state is SettingsSaved) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Settings saved')),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Settings',
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 24),
                  Text('Match tolerance: ${_tolerance.toStringAsFixed(2)}'),
                  Slider(
                    value: _tolerance,
                    min: 0.3,
                    max: 0.6,
                    onChanged: (v) => setState(() => _tolerance = v),
                  ),
                  Text('Confidence threshold: ${_confidence.toStringAsFixed(2)}'),
                  Slider(
                    value: _confidence,
                    min: 0.3,
                    max: 1.0,
                    onChanged: (v) => setState(() => _confidence = v),
                  ),
                  SwitchListTile(
                    title: const Text('Dark theme'),
                    value: _darkTheme,
                    onChanged: (v) => setState(() => _darkTheme = v),
                  ),
                  SwitchListTile(
                    title: const Text('Require blink for liveness'),
                    value: _requireBlink,
                    onChanged: (v) => setState(() => _requireBlink = v),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<SettingsBloc>().add(SettingsSaveRequested({
                            'tolerance': _tolerance,
                            'confidence': _confidence,
                            'darkTheme': _darkTheme,
                            'requireBlink': _requireBlink,
                          }));
                    },
                    child: const Text('Save Settings'),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Threshold guide:\n0.40 strict · 0.45 high · 0.50 normal',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
