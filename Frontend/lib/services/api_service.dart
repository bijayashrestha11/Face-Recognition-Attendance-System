import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../models/user_info.dart';

class ApiService {
  // Generic fetch for GET/POST requests
  static Future<dynamic> _fetch(
    String url, {
    Map<String, Object?>? body,
    required String method,
    String? token,
  }) async {
    final header = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    http.Response response;
    if (method == 'POST') {
      final uri = Uri.parse(url);
      response = await http.post(uri, headers: header, body: jsonEncode(body));
    } else {
      final uri = Uri.parse(url);
      final newUri = uri.replace(queryParameters: body?.map(
        (key, value) => MapEntry(key, value?.toString() ?? ''),
      ));
      response = await http.get(newUri, headers: header);
    }

    final decoded = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw decoded['message'] ?? 'Request failed';
    }
    return decoded['data'];
  }

  // Upload images via multipart request
  static Future<dynamic> _uploadImages(
    List<String> filePaths,
    String url, {
    String? label,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse(url));

    for (final filepath in filePaths) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'images',
          File(filepath).readAsBytesSync(),
          filename: filepath.split('/').last,
        ),
      );
    }

    if (label != null) {
      request.fields['label'] = label;
    }

    final res = await request.send();
    final body = jsonDecode(await res.stream.bytesToString());

    if (res.statusCode != 200) {
      throw body['message'] ?? 'Upload failed';
    }
    return body['data'];
  }

  // --- Auth endpoints ---

  static Future<Map<String, dynamic>> login(Map<String, dynamic> data) async {
    final url = Uri.parse('$backendUrl/user/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    final body = json.decode(response.body);
    if (response.statusCode != 200) {
      throw body['message'] ?? 'Login failed';
    }
    return body['data'];
  }

  static Future<Map<String, dynamic>> register(
      http.MultipartRequest request) async {
    final response = await request.send();
    final body = await response.stream.bytesToString();
    final decoded = json.decode(body);
    if (response.statusCode != 200) {
      throw decoded['message'] ?? 'Registration failed';
    }
    return decoded['data'];
  }

  // --- User info ---

  static Future<UserInfo> getUserInfo(String? token) async {
    final data = await _fetch(
      '$backendUrl/api/userinfo',
      body: {},
      method: 'GET',
      token: token,
    );
    return UserInfo.fromJson(data);
  }

  // --- Attendance ---

  static Future<dynamic> takeAttendance({
    required String? classname,
    required String? subjectname,
    required String? time,
    String? token,
  }) async {
    return await _fetch(
      '$backendUrl/api/takeattendance',
      body: {
        'classname': classname,
        'subjectname': subjectname,
        'time': time,
      },
      method: 'POST',
      token: token,
    );
  }

  static Future<Map<String, dynamic>> getAttendanceList({
    required String? classname,
    required String? subjectname,
    String? token,
  }) async {
    final data = await _fetch(
      '$backendUrl/api/getattendancelist',
      body: {
        'classname': classname,
        'subjectname': subjectname,
      },
      method: 'GET',
      token: token,
    );
    return Map<String, dynamic>.from(data ?? {});
  }

  static Future<Map<String, dynamic>> getStudentInfo({
    required String? classname,
    required String? subjectname,
    String? token,
  }) async {
    final data = await _fetch(
      '$backendUrl/api/getinfo',
      body: {
        'classname': classname,
        'subjectname': subjectname,
      },
      method: 'GET',
      token: token,
    );
    return Map<String, dynamic>.from(data ?? {});
  }

  // --- Training ---

  static Future<Map<String, dynamic>> checkFaces(
      List<String> imagePaths) async {
    final data = await _uploadImages(
      imagePaths,
      '$backendUrl/train/check',
    );
    return Map<String, dynamic>.from(data ?? {});
  }

  static Future<void> uploadTrainingImages(
    List<String> imagePaths,
    String label,
  ) async {
    await _uploadImages(
      imagePaths,
      '$backendUrl/train/upload',
      label: label,
    );
  }

  static Future<void> startTraining() async {
    final uri = Uri.parse('$backendUrl/train/start');
    final response = await http.post(uri);
    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw body['message'] ?? 'Training failed to start';
    }
  }
}
