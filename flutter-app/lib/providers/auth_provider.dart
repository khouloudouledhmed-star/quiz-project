import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  bool loading = true;
  String? email;

  bool get isLoggedIn => email != null;

  bool _expired(String t) {
    try {
      final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(t.split('.')[1]))));
      return DateTime.now().millisecondsSinceEpoch > payload['exp'] * 1000;
    } catch (_) {
      return true;
    }
  }

  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    final t = p.getString('token');
    if (t != null && !_expired(t)) {
      ApiService.token = t;
      email = p.getString('email');
    } else {
      await p.remove('token');
      await p.remove('email');
    }
    loading = false;
    notifyListeners();
  }

  Future<void> _save(Map<String, dynamic> d) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('token', d['token']);
    await p.setString('email', d['email']);
    ApiService.token = d['token'];
    email = d['email'];
    notifyListeners();
  }

  Future<void> login(String e, String pw) async => _save(await ApiService.auth('login', e, pw));

  Future<void> register(String e, String pw) async => _save(await ApiService.auth('register', e, pw));

  Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('token');
    await p.remove('email');
    ApiService.token = null;
    email = null;
    notifyListeners();
  }
}