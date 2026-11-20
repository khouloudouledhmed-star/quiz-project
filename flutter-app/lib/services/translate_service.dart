import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class TranslateService {
  static Future<String> toFr(String text) async {
    try {
      final uri = Uri.https('translate.googleapis.com', '/translate_a/single', {
        'client': 'gtx',
        'sl': 'en',
        'tl': 'fr',
        'dt': 't',
        'q': text,
      });
      final r = await http.get(uri).timeout(const Duration(seconds: 8));
      if (r.statusCode != 200) throw ApiException('Traduction indisponible');
      final data = jsonDecode(utf8.decode(r.bodyBytes));
      return (data[0] as List).map((s) => s[0] as String).join();
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Traduction impossible (internet ?)');
    }
  }
}