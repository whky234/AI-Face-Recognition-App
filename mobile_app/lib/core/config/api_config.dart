class ApiConfig {
  /// Android emulator → host machine localhost
  static const String defaultBaseUrl = 'http://10.0.2.2:8000';

  /// Override at build time:
  /// flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: defaultBaseUrl,
  );

  static const String apiPrefix = '/api/v1';
  static String get apiRoot => '$baseUrl$apiPrefix';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 60);
}
