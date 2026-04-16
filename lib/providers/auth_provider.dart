import 'package:flutter/material.dart';
import '../services/api.dart';

enum Status { idle, loading, done, error }

class AuthProvider extends ChangeNotifier {
  Status status = Status.idle;
  String error = '';
  String name = '';

  Future<bool> login(String email, String pass) async {
    status = Status.loading;
    error = '';
    notifyListeners();
    final res = await Api.login(email, pass);
    if (res['ok']) {
      name = await Api.getName();
      status = Status.done;
    } else {
      error = res['data']['message'] ?? 'Login gagal';
      status = Status.error;
    }
    notifyListeners();
    return res['ok'];
  }

  Future<bool> register(String name, String email, String pass) async {
    status = Status.loading;
    error = '';
    notifyListeners();
    final res = await Api.register(name, email, pass);
    if (res['ok']) {
      status = Status.done;
    } else {
      final d = res['data'];
      error = d['errors'] != null
          ? (d['errors'] as List).map((e) => e['msg']).join(', ')
          : (d['message'] ?? 'Registrasi gagal');
      status = Status.error;
    }
    notifyListeners();
    return res['ok'];
  }

  Future<void> logout() async {
    await Api.logout();
    status = Status.idle;
    name = '';
    notifyListeners();
  }

  void reset() {
    status = Status.idle;
    error = '';
    notifyListeners();
  }
}
