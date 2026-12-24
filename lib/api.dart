import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

/// Alamat admin panel. Bawaan 10.0.2.2 adalah komputer host dari emulator Android.
const apiUrl =
    String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:8000');

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class Api {
  String? _token;
  Map<String, dynamic>? user;

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<dynamic> _send(String method, String path,
      [Map<String, String>? body]) async {
    final request = http.Request(method, Uri.parse('$apiUrl/api$path'))
      ..headers.addAll(_headers);
    if (body != null) request.bodyFields = body;

    final http.Response response;
    final dynamic data;
    try {
      response = await http.Response.fromStream(
          await request.send().timeout(const Duration(seconds: 15)));
      data = jsonDecode(response.body);
    } on TimeoutException {
      throw ApiException('Server tidak merespons. Coba lagi.');
    } on FormatException {
      throw ApiException('Jawaban server tidak dikenali.');
    } on Exception {
      throw ApiException('Tidak bisa terhubung ke server.');
    }
    if (response.statusCode >= 400) {
      final message = data is Map ? data['message'] ?? data['error'] : null;
      throw ApiException('${message ?? 'Permintaan gagal.'}');
    }
    return data;
  }

  Future<void> _signIn(String path, Map<String, String> body) async {
    final data = await _send('POST', path, body) as Map<String, dynamic>;
    _token = data['token'] as String;
    user = data['user'] as Map<String, dynamic>;
  }

  Future<void> login(String email, String password) =>
      _signIn('/login', {'email': email, 'password': password});

  Future<void> register(String name, String email, String password) =>
      _signIn(
          '/register', {'name': name, 'email': email, 'password': password});

  Future<void> logout() async {
    try {
      await _send('POST', '/logout');
    } finally {
      _token = null;
      user = null;
    }
  }

  Future<List<Car>> cars() async {
    final data = await _send('GET', '/cars') as List;
    return data.map((j) => Car.fromJson(j as Map<String, dynamic>)).toList();
  }

  Future<List<Booking>> myBookings() async {
    final data = await _send('GET', '/bookings/user') as List;
    return data
        .map((j) => Booking.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<void> book(Map<String, String> fields) =>
      _send('POST', '/bookings', fields);
}
