import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

class ApiException implements Exception {
  final String message;
  final bool expired;
  ApiException(this.message, {this.expired = false});
}

class ApiService {
  static String? token;

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  static Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      final r = await request().timeout(const Duration(seconds: 10));
      if (r.statusCode == 401 && token != null) {
        throw ApiException('Session expirée', expired: true);
      }
      return r;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Serveur injoignable');
    }
  }

  static Future<Map<String, dynamic>> auth(String path, String email, String password) async {
    final r = await _send(() => http.post(Uri.parse('$restUrl/auth/$path'),
        headers: _headers, body: jsonEncode({'email': email, 'password': password})));
    if (r.statusCode == 200 || r.statusCode == 201) return jsonDecode(r.body);
    if (r.statusCode == 401) throw ApiException('Email ou mot de passe incorrect');
    if (r.statusCode == 409) throw ApiException('Cet email est déjà utilisé');
    throw ApiException('Données invalides');
  }

  static Future<List<dynamic>> getList(String path) async {
    final r = await _send(() => http.get(Uri.parse('$restUrl$path'), headers: _headers));
    if (r.statusCode != 200) throw ApiException('Erreur serveur (${r.statusCode})');
    return jsonDecode(utf8.decode(r.bodyBytes));
  }

  static Future<void> addScore(Map<String, dynamic> data) async {
    final r = await _send(() =>
        http.post(Uri.parse('$restUrl/scores'), headers: _headers, body: jsonEncode(data)));
    if (r.statusCode != 201) throw ApiException("Impossible d'enregistrer le score");
  }

  static Future<void> deleteScore(int id) async {
    final r = await _send(() => http.delete(Uri.parse('$restUrl/scores/$id'), headers: _headers));
    if (r.statusCode != 204) throw ApiException('Suppression impossible');
  }
}