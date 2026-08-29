import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';

class Auth with ChangeNotifier {
  String? _token;
  DateTime? _expiryDate;

  bool get isAuth {
    return token != null;
  }

  String? get token {
    if (_expiryDate != null &&
        _expiryDate!.isAfter(DateTime.now()) &&
        _token != null) {
      return _token;
    }
    return null;
  }

  Future<void> register(Map<String, dynamic> data) async {
    final url = Uri.parse('$backendUrl/user/register');
    var request = http.MultipartRequest('POST', url);
    request.fields['email'] = data['email'];
    request.fields['username'] = data['username'];
    request.fields['password'] = data['password'];
    request.fields['fullname'] = data['fullname'];
    request.fields['subjects'] = jsonEncode(data['subjects']);

    var response = await request.send();
    var body = await response.stream.bytesToString();
    var decodeBody = json.decode(body);
    if (response.statusCode != 200) {
      throw decodeBody['message'] ?? 'Registration failed';
    }
    var resData = decodeBody['data'];
    _token = resData['access_token'];
    _expiryDate = DateTime.now().add(const Duration(hours: 24));
    notifyListeners();
  }

  Future<void> login(Map<String, dynamic> data) async {
    final url = Uri.parse('$backendUrl/user/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    var body = json.decode(response.body);
    if (response.statusCode != 200) {
      throw body['message'] ?? 'Login failed';
    }
    var resData = body['data'];
    _token = resData['access_token'];
    _expiryDate = DateTime.now().add(const Duration(hours: 24));
    notifyListeners();
  }

  void logout() {
    _token = null;
    _expiryDate = null;
    notifyListeners();
  }
}
