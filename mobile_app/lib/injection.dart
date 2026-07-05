import 'package:get_it/get_it.dart';

import 'core/config/api_config.dart';
import 'core/services/face_recognition_service.dart';
import 'data/datasources/api_client.dart';
import 'data/repositories/api_repository_impl.dart';
import 'domain/repositories/repositories.dart';
import 'presentation/blocs/attendance/attendance_bloc.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/dashboard/dashboard_bloc.dart';
import 'presentation/blocs/register/register_bloc.dart';
import 'presentation/blocs/reports/reports_bloc.dart';
import 'presentation/blocs/settings/settings_bloc.dart';
import 'presentation/blocs/users/users_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  sl.registerLazySingleton(ApiClient.new);
  sl.registerLazySingleton(FaceRecognitionService.new);

  sl.registerLazySingleton<ApiUserRepository>(
    () => ApiUserRepository(sl()),
  );
  sl.registerLazySingleton<ApiAttendanceRepository>(
    () => ApiAttendanceRepository(sl()),
  );
  sl.registerLazySingleton<ApiReportRepository>(
    () => ApiReportRepository(sl()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => ApiAuthRepository(sl()),
  );
  sl.registerLazySingleton<UserRepository>(
    () => sl<ApiUserRepository>(),
  );
  sl.registerLazySingleton<AttendanceRepository>(
    () => sl<ApiAttendanceRepository>(),
  );
  sl.registerLazySingleton<SettingsRepository>(
    ApiSettingsRepository.new,
  );

  sl.registerFactory(() => AuthBloc(sl(), sl()));
  sl.registerFactory(() => DashboardBloc(sl()));
  sl.registerFactory(() => RegisterBloc(sl()));
  sl.registerFactory(() => AttendanceBloc(sl()));
  sl.registerFactory(() => ReportsBloc(sl()));
  sl.registerFactory(() => UsersBloc(sl()));
  sl.registerFactory(() => SettingsBloc(sl()));

  // Log API target for debugging
  assert(() {
    // ignore: avoid_print
    print('FaceMatch API: ${ApiConfig.apiRoot}');
    return true;
  }());
}
