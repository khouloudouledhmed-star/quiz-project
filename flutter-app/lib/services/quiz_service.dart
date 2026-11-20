import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class Question {
  final String text;
  final String correct;
  final List<String> answers;
  Question(this.text, this.correct, this.answers);
}

class QuizService {
  static const categories = {
    9: 'Culture générale',
    17: 'Science et nature',
    18: 'Informatique',
    21: 'Sport',
    22: 'Géographie',
    23: 'Histoire',
  };

  static Future<List<Question>> fetch(int category, String difficulty) async {
    final url =
        'https://opentdb.com/api.php?amount=10&category=$category&difficulty=$difficulty&type=multiple&encode=url3986';
    try {
      final r = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      final data = jsonDecode(r.body);
      if (data['response_code'] == 5) throw ApiException('Trop de requêtes, attends 5 secondes');
      if (data['response_code'] != 0) throw ApiException('Pas assez de questions pour ce choix');
      String d(String s) => Uri.decodeComponent(s);
      return (data['results'] as List).map<Question>((q) {
        final correct = d(q['correct_answer']);
        final answers = <String>[correct, ...(q['incorrect_answers'] as List).map((e) => d(e))]
          ..shuffle();
        return Question(d(q['question']), correct, answers);
      }).toList();
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Impossible de charger les questions (internet ?)');
    }
  }
}