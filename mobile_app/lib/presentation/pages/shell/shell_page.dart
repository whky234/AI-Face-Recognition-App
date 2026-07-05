import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../blocs/auth/auth_bloc.dart';

class ShellPage extends StatelessWidget {
  const ShellPage({super.key, required this.child});

  final Widget child;

  static const _routes = [
    ('/dashboard', Icons.dashboard, 'Dashboard'),
    ('/register', Icons.person_add, 'Register'),
    ('/users', Icons.people, 'Users'),
    ('/attendance', Icons.camera_alt, 'Attendance'),
    ('/reports', Icons.assessment, 'Reports'),
    ('/settings', Icons.settings, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final selectedIndex = _routes.indexWhere((r) => location.startsWith(r.$1)).clamp(0, _routes.length - 1);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(const AuthLogoutRequested());
              context.go('/login');
            },
          ),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: (i) => context.go(_routes[i].$1),
            labelType: NavigationRailLabelType.all,
            destinations: _routes
                .map((r) => NavigationRailDestination(
                      icon: Icon(r.$2),
                      label: Text(r.$3),
                    ))
                .toList(),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}
