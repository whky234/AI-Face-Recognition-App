import 'dart:convert';

import 'package:dio/dio.dart';

import '../../core/config/api_config.dart';

class ApiClient {
  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.apiRoot,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_token != null) {
            options.headers['Authorization'] = 'Bearer $_token';
          }
          handler.next(options);
        },
      ),
    );
  }

  late final Dio _dio;
  String? _token;

  void setToken(String? token) => _token = token;
  String? get token => _token;

  Future<Map<String, dynamic>> login(String username, String password) async {
    final res = await _dio.post('/auth/login', data: {
      'username': username,
      'password': password,
    });
    final data = res.data as Map<String, dynamic>;
    _token = data['access_token'] as String?;
    return data;
  }

  Future<Map<String, dynamic>> validateSample(String imageBase64) async {
    final res = await _dio.post('/users/validate-sample', data: {
      'image': imageBase64,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> registerUser({
    required String employeeId,
    required String name,
    required String department,
    String? email,
    String? phone,
    required List<String> imagesBase64,
  }) async {
    final res = await _dio.post('/users/register', data: {
      'employee_id': employeeId,
      'name': name,
      'department': department,
      'email': email,
      'phone': phone,
      'images': imagesBase64,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> processAttendance({
    required String imageBase64,
    required bool livenessVerified,
  }) async {
    final res = await _dio.post('/attendance/process', data: {
      'image': imageBase64,
      'liveness_verified': livenessVerified,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> dashboardStats() async {
    final res = await _dio.get('/dashboard/stats');
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<List<Map<String, dynamic>>> getReports(String type) async {
    final res = await _dio.get('/reports', queryParameters: {'report_type': type});
    final data = res.data as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['records'] as List);
  }

  Future<List<Map<String, dynamic>>> listUsers() async {
    final res = await _dio.get('/users');
    final data = res.data as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['users'] as List);
  }

  Future<Map<String, dynamic>> updateUser({
    required int userId,
    String? employeeId,
    String? name,
    String? department,
    String? email,
    String? phone,
  }) async {
    final res = await _dio.put('/users/$userId', data: {
      if (employeeId != null) 'employee_id': employeeId,
      if (name != null) 'name': name,
      if (department != null) 'department': department,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<void> deleteUser(int userId) async {
    await _dio.delete('/users/$userId');
  }

  static String bytesToBase64(List<int> bytes) => base64Encode(bytes);
}
