import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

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

  /// Dipanggil saat server menolak token yang tersimpan.
  void Function()? onExpired;

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<dynamic> _send(String method, String path,
      {Map<String, String>? body, Map<String, String>? files}) async {
    final uri = Uri.parse('$apiUrl/api$path');
    final http.Response response;
    final dynamic data;
    try {
      final http.BaseRequest request;
      if (files != null && files.isNotEmpty) {
        final multipart = http.MultipartRequest(method, uri)
          ..fields.addAll(body ?? {});
        for (final file in files.entries) {
          multipart.files
              .add(await http.MultipartFile.fromPath(file.key, file.value));
        }
        request = multipart;
      } else {
        final plain = http.Request(method, uri);
        if (body != null) plain.bodyFields = body;
        request = plain;
      }
      request.headers.addAll(_headers);
      response = await http.Response.fromStream(
          await request.send().timeout(const Duration(seconds: 30)));
      data = jsonDecode(response.body);
    } on TimeoutException {
      throw ApiException('Server tidak merespons. Coba lagi.');
    } on FormatException {
      throw ApiException('Jawaban server tidak dikenali.');
    } on Exception {
      throw ApiException('Tidak bisa terhubung ke server.');
    }
    if (response.statusCode == 401 && _token != null) {
      await _clearSession();
      onExpired?.call();
      throw ApiException('Sesi berakhir. Silakan masuk lagi.');
    }
    if (response.statusCode >= 400) {
      final message = data is Map ? data['message'] ?? data['error'] : null;
      throw ApiException('${message ?? 'Permintaan gagal.'}');
    }
    return data;
  }

  /// Memuat sesi tersimpan. Mengembalikan true jika sudah pernah masuk.
  Future<bool> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final saved = prefs.getString('user');
    if (token == null || saved == null) return false;
    _token = token;
    user = jsonDecode(saved) as Map<String, dynamic>;
    return true;
  }

  Future<void> _clearSession() async {
    _token = null;
    user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
  }

  Future<void> _signIn(String path, Map<String, String> body) async {
    final data =
        await _send('POST', path, body: body) as Map<String, dynamic>;
    _token = data['token'] as String;
    user = data['user'] as Map<String, dynamic>;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', _token!);
    await prefs.setString('user', jsonEncode(user));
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
      await _clearSession();
    }
  }

  Future<List<Car>> cars() async {
    final data = await _send('GET', '/cars') as List;
    return data.map((j) => Car.fromJson(j as Map<String, dynamic>)).toList();
  }

  Future<List<Booking>> myBookings() async {
    final data = await _send('GET', '/bookings/user') as List;
    final bookings =
        data.map((j) => Booking.fromJson(j as Map<String, dynamic>)).toList();
    return bookings.reversed.toList();
  }

  /// [files] berisi nama isian (ktp_image, sim_image) dan lokasi foto.
  Future<void> book(Map<String, String> fields, Map<String, String> files) =>
      _send('POST', '/bookings', body: fields, files: files);

  Future<void> cancel(int bookingId) =>
      _send('POST', '/bookings/$bookingId/cancel');

  /// Pesanan yang statusnya berubah sejak terakhir dilihat di perangkat ini.
  Future<List<Booking>> statusChanges(List<Booking> bookings) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'status_${user?['id']}';
    final old = jsonDecode(prefs.getString(key) ?? '{}') as Map<String, dynamic>;
    await prefs.setString(
        key, jsonEncode({for (final b in bookings) '${b.id}': b.status}));
    return changedBookings(old, bookings);
  }
}
