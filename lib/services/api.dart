import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Api {
  // Untuk Chrome: pakai localhost
  // Untuk emulator Android: pakai 10.0.2.2
  // Untuk HP fisik: pakai IP komputer (cek dengan ipconfig)
  static const String base = 'https://flutter-tugas-backend-production.up.railway.app';

  static Future<String?> _token() async {
    final p = await SharedPreferences.getInstance();
    return p.getString('token');
  }

  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final h = {'Content-Type': 'application/json'};
    if (auth) {
      final t = await _token();
      if (t != null) h['Authorization'] = 'Bearer $t';
    }
    return h;
  }

  // AUTH
  static Future<Map<String, dynamic>> register(
      String name, String email, String pass) async {
    try {
      final res = await http
          .post(
            Uri.parse('$base/auth/register'),
            headers: await _headers(),
            body: jsonEncode({'name': name, 'email': email, 'password': pass}),
          )
          .timeout(const Duration(seconds: 10));
      return {'ok': res.statusCode == 201, 'data': jsonDecode(res.body)};
    } catch (e) {
      return {'ok': false, 'data': {'message': 'Tidak bisa konek ke server. Pastikan backend sudah jalan.'}};
    }
  }

  static Future<Map<String, dynamic>> login(
      String email, String pass) async {
    try {
      final res = await http
          .post(
            Uri.parse('$base/auth/login'),
            headers: await _headers(),
            body: jsonEncode({'email': email, 'password': pass}),
          )
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        final p = await SharedPreferences.getInstance();
        await p.setString('token', data['data']['accessToken']);
        await p.setString('refresh', data['data']['refreshToken']);
        await p.setString('name', data['data']['user']['name']);
        await p.setString('email', data['data']['user']['email']);
      }
      return {'ok': res.statusCode == 200, 'data': data};
    } catch (e) {
      return {'ok': false, 'data': {'message': 'Tidak bisa konek ke server. Pastikan backend sudah jalan.'}};
    }
  }

  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.clear();
  }

  static Future<bool> isLoggedIn() async {
    final p = await SharedPreferences.getInstance();
    return p.getString('token') != null;
  }

  static Future<String> getName() async {
    final p = await SharedPreferences.getInstance();
    return p.getString('name') ?? '';
  }

  // TASKS
  static Future<Map<String, dynamic>> getTasks({String? status, String? search}) async {
    try {
      String url = '$base/tasks';
      final params = <String>[];
      if (status != null && status != 'all') params.add('status=$status');
      if (search != null && search.isNotEmpty) params.add('search=$search');
      if (params.isNotEmpty) url += '?${params.join('&')}';

      final res = await http
          .get(Uri.parse(url), headers: await _headers(auth: true))
          .timeout(const Duration(seconds: 10));

      if (res.statusCode == 401) {
        // Coba refresh token
        final refreshed = await _refresh();
        if (refreshed) {
          final res2 = await http
              .get(Uri.parse(url), headers: await _headers(auth: true))
              .timeout(const Duration(seconds: 10));
          return {'ok': res2.statusCode == 200, 'data': jsonDecode(res2.body)};
        }
        return {'ok': false, 'data': {'message': 'Sesi habis, silakan login ulang'}};
      }
      return {'ok': res.statusCode == 200, 'data': jsonDecode(res.body)};
    } catch (e) {
      return {'ok': false, 'data': {'message': 'Tidak bisa konek ke server'}};
    }
  }

  static Future<Map<String, dynamic>> createTask(Map<String, dynamic> body) async {
    try {
      final res = await http
          .post(Uri.parse('$base/tasks'),
              headers: await _headers(auth: true), body: jsonEncode(body))
          .timeout(const Duration(seconds: 10));
      return {'ok': res.statusCode == 201, 'data': jsonDecode(res.body)};
    } catch (e) {
      return {'ok': false, 'data': {'message': 'Gagal membuat tugas'}};
    }
  }

  static Future<Map<String, dynamic>> updateTask(
      String id, Map<String, dynamic> body) async {
    try {
      final res = await http
          .put(Uri.parse('$base/tasks/$id'),
              headers: await _headers(auth: true), body: jsonEncode(body))
          .timeout(const Duration(seconds: 10));
      return {'ok': res.statusCode == 200, 'data': jsonDecode(res.body)};
    } catch (e) {
      return {'ok': false, 'data': {'message': 'Gagal update tugas'}};
    }
  }

  static Future<Map<String, dynamic>> deleteTask(String id) async {
    try {
      final res = await http
          .delete(Uri.parse('$base/tasks/$id'),
              headers: await _headers(auth: true))
          .timeout(const Duration(seconds: 10));
      return {'ok': res.statusCode == 200, 'data': jsonDecode(res.body)};
    } catch (e) {
      return {'ok': false, 'data': {'message': 'Gagal hapus tugas'}};
    }
  }

  static Future<bool> _refresh() async {
    try {
      final p = await SharedPreferences.getInstance();
      final refresh = p.getString('refresh');
      if (refresh == null) return false;
      final res = await http.post(
        Uri.parse('$base/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': refresh}),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        await p.setString('token', data['data']['accessToken']);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
