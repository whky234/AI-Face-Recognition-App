import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../injection.dart';
import '../../presentation/blocs/attendance/attendance_bloc.dart';
import '../../presentation/blocs/auth/auth_bloc.dart';
import '../../presentation/blocs/dashboard/dashboard_bloc.dart';
import '../../presentation/blocs/register/register_bloc.dart';
import '../../presentation/blocs/reports/reports_bloc.dart';
import '../../presentation/blocs/settings/settings_bloc.dart';
import '../../presentation/blocs/users/users_bloc.dart';
import '../../presentation/pages/attendance/attendance_page.dart';
import '../../presentation/pages/dashboard/dashboard_page.dart';
import '../../presentation/pages/login/login_page.dart';
import '../../presentation/pages/register/register_page.dart';
import '../../presentation/pages/reports/reports_page.dart';
import '../../presentation/pages/settings/settings_page.dart';
import '../../presentation/pages/users/users_page.dart';
import '../../presentation/pages/shell/shell_page.dart';
import '../../presentation/pages/splash/splash_page.dart';

class AppRouter {
  static final _rootKey = GlobalKey<NavigatorState>();

  static GoRouter create() {
    return GoRouter(
      navigatorKey: _rootKey,
      initialLocation: '/splash',
      routes: [
        GoRoute(
          path: '/splash',
          builder: (_, __) => const SplashPage(),
        ),
        GoRoute(
          path: '/login',
          builder: (_, __) => BlocProvider(
            create: (_) => sl<AuthBloc>(),
            child: const LoginPage(),
          ),
        ),
        ShellRoute(
          builder: (context, state, child) => BlocProvider(
            create: (_) => sl<AuthBloc>(),
            child: ShellPage(child: child),
          ),
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (_, __) => BlocProvider(
                create: (_) => sl<DashboardBloc>()..add(const DashboardLoadRequested()),
                child: const DashboardPage(),
              ),
            ),
            GoRoute(
              path: '/register',
              builder: (_, __) => BlocProvider(
                create: (_) => sl<RegisterBloc>(),
                child: const RegisterPage(),
              ),
            ),
            GoRoute(
              path: '/attendance',
              builder: (_, __) => BlocProvider(
                create: (_) => sl<AttendanceBloc>()..add(const AttendanceInitRequested()),
                child: const AttendancePage(),
              ),
            ),
            GoRoute(
              path: '/users',
              builder: (_, __) => BlocProvider(
                create: (_) => sl<UsersBloc>()..add(const UsersLoadRequested()),
                child: const UsersPage(),
              ),
            ),
            GoRoute(
              path: '/reports',
              builder: (_, __) => BlocProvider(
                create: (_) => sl<ReportsBloc>(),
                child: const ReportsPage(),
              ),
            ),
            GoRoute(
              path: '/settings',
              builder: (_, __) => BlocProvider(
                create: (_) => sl<SettingsBloc>()..add(const SettingsLoadRequested()),
                child: const SettingsPage(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
