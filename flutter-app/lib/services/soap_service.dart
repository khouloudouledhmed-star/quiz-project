import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import 'api_service.dart';

class SoapService {
  static Future<String> _call(String inner) async {
    final envelope = '''<?xml version="1.0" encoding="UTF-8"?>
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:q="http://soap.quiz.tn/">
  <soapenv:Body>$inner</soapenv:Body>
</soapenv:Envelope>''';
    try {
      final r = await http
          .post(Uri.parse(soapUrl),
          headers: {'Content-Type': 'text/xml; charset=utf-8', 'SOAPAction': '""'},
          body: utf8.encode(envelope))
          .timeout(const Duration(seconds: 10));
      final m = RegExp(r'<return>(.*?)</return>', dotAll: true).firstMatch(utf8.decode(r.bodyBytes));
      if (r.statusCode != 200 || m == null) throw ApiException('Réponse SOAP invalide');
      return m.group(1)!;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Service SOAP injoignable');
    }
  }

  static Future<double> calculerScore(int bonnes, int total, String difficulte) async {
    final res = await _call(
        '<q:calculerScore><bonnesReponses>$bonnes</bonnesReponses><totalQuestions>$total</totalQuestions><difficulte>$difficulte</difficulte></q:calculerScore>');
    return double.parse(res);
  }

  static Future<String> mention(double score) => _call('<q:mention><score>$score</score></q:mention>');
}