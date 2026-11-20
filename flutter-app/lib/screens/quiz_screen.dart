import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/quiz_service.dart';
import '../services/translate_service.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final List<Question> questions;
  final String category;
  final String difficulty;

  const QuizScreen({
    super.key,
    required this.questions,
    required this.category,
    required this.difficulty,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const int _seconds = 15;
  int _index = 0;
  int _bonnes = 0;
  int _left = _seconds;
  String? _selected; // '' = temps écoulé
  Timer? _timer;

  bool _fr = false;
  bool _loadingTr = false;
  // index de la question -> [question traduite, réponse0, réponse1, ...]
  final Map<int, List<String>> _tr = {};

  Question get _q => widget.questions[_index];
  bool get _last => _index + 1 == widget.questions.length;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _left = _seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left--);
      if (_left <= 0) {
        t.cancel();
        setState(() => _selected = '');
      }
    });
  }

  Future<void> _translateCurrent() async {
    final i = _index;
    if (_tr.containsKey(i)) return;
    final q = widget.questions[i];
    setState(() => _loadingTr = true);
    try {
      final parts = await Future.wait([
        TranslateService.toFr(q.text),
        ...q.answers.map(TranslateService.toFr),
      ]);
      _tr[i] = parts;
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _fr = false);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${e.message} : question en anglais')));
      }
    } finally {
      if (mounted) setState(() => _loadingTr = false);
    }
  }

  Future<void> _toggleFr() async {
    setState(() => _fr = !_fr);
    if (_fr) await _translateCurrent();
  }

  void _answer(String a) {
    if (_selected != null) return;
    _timer?.cancel();
    setState(() {
      _selected = a;
      if (a == _q.correct) _bonnes++;
    });
  }

  void _next() {
    if (!_last) {
      setState(() {
        _index++;
        _selected = null;
      });
      _startTimer();
      if (_fr) _translateCurrent();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            categorie: widget.category,
            difficulte: widget.difficulty,
            bonnes: _bonnes,
            total: widget.questions.length,
          ),
        ),
      );
    }
  }

  Color? _color(String a) {
    if (_selected == null) return null;
    if (a == _q.correct) return Colors.green;
    if (a == _selected) return Colors.red;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    final tr = _fr ? _tr[_index] : null;
    final questionText = tr?[0] ?? _q.text;

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_index + 1}/${widget.questions.length}'),
        actions: [
          _loadingTr
              ? const Padding(
            padding: EdgeInsets.all(14),
            child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2)),
          )
              : IconButton(
            icon: Icon(Icons.translate,
                color: _fr ? Colors.amber : null),
            tooltip: _fr ? 'Afficher en anglais' : 'Traduire en français',
            onPressed: _toggleFr,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('$_left s',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _left <= 5 ? Colors.red : null)),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: _left / _seconds),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                children: [
                  Text(questionText, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 24),
                  for (var j = 0; j < _q.answers.length; j++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: _color(_q.answers[j]),
                          padding: const EdgeInsets.all(16),
                        ),
                        onPressed: () => _answer(_q.answers[j]),
                        child: Text(tr?[j + 1] ?? _q.answers[j]),
                      ),
                    ),
                  if (_selected == '')
                    const Text('Temps écoulé !',
                        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            if (_selected != null)
              FilledButton(onPressed: _next, child: Text(_last ? 'Terminer' : 'Suivant')),
          ],
        ),
      ),
    );
  }
}