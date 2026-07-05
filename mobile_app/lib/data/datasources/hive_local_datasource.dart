import 'dart:io';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';

class HiveLocalDataSource {
  Box<Map>? _users;
  Box<Map>? _encodings;
  Box<Map>? _attendance;
  Box<Map>? _admin;
  Box<Map>? _settings;

  Future<void> init() async {
    await Hive.initFlutter();
    _users = await Hive.openBox<Map>(AppConstants.hiveBoxUsers);
    _encodings = await Hive.openBox<Map>(AppConstants.hiveBoxEncodings);
    _attendance = await Hive.openBox<Map>(AppConstants.hiveBoxAttendance);
    _admin = await Hive.openBox<Map>(AppConstants.hiveBoxAdmin);
    _settings = await Hive.openBox<Map>(AppConstants.hiveBoxSettings);
  }

  Box<Map> get users => _users!;
  Box<Map> get encodings => _encodings!;
  Box<Map> get attendance => _attendance!;
  Box<Map> get admin => _admin!;
  Box<Map> get settings => _settings!;

  Future<String> saveFaceImage(List<int> bytes, String employeeId, String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final facesDir = '${dir.path}/faces/$employeeId';
    await Directory(facesDir).create(recursive: true);
    final path = '$facesDir/$fileName';
    await File(path).writeAsBytes(bytes);
    return path;
  }

  Future<String> saveAttendanceImage(List<int> bytes, String employeeId) async {
    final dir = await getApplicationDocumentsDirectory();
    final attDir = '${dir.path}/attendance/${DateTime.now().toIso8601String().substring(0, 10)}';
    await Directory(attDir).create(recursive: true);
    final path = '$attDir/${employeeId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(path).writeAsBytes(bytes);
    return path;
  }
}
