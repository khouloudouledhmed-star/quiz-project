import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/soap_service.dart';

class ResultScreen extends StatefulWidget {
  final String categorie;
  final String difficulte;
  final int bonnes;
  final int total;

  const ResultScreen({
    super.key,
    required this.categorie,
    required this.difficulte,
    required this.bonnes,
    required this.total,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final Future<Map<String, dynamic>> _future = _process();

  Future<Map<String, dynamic>> _process() async {
    final score = await SoapService.calculerScore(widget.bonnes, widget.total, widget.difficulte);
    final mention = await SoapService.mention(score);
    await ApiService.addScore({
      'categorie': widget.categorie,
      'difficulte': widget.difficulte,
      'bonnesReponses': widget.bonnes,
      'totalQuestions': widget.total,
      'score': score,
      'mention': mention,
    });
    return {'score': score, 'mention': mention};
  }

  Color _mentionColor(String m) {
    if (m == 'Excellent') return Colors.green;
    if (m == 'Bien') return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Résultat')),
      body: Center(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const CircularProgressIndicator();
            }
            if (snap.hasError) {
              final msg = snap.error is ApiException ? (snap.error as ApiException).message : 'Erreur';
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(msg, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                    child: const Text('Retour'),
                  ),
                ],
              );
            }
            final score = snap.data!['score'] as double;
            final mention = snap.data!['mention'] as String;
            final color = _mentionColor(mention);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: score),
                  duration: const Duration(seconds: 2),
                  builder: (context, v, _) => SizedBox(
                    width: 180,
                    height: 180,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 180,
                          height: 180,
                          child: CircularProgressIndicator(
                            value: v / 100,
                            strokeWidth: 12,
                            color: color,
                            backgroundColor: color.withValues(alpha: 0.15),
                          ),
                        ),
                        Text(v.toStringAsFixed(1),
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text('${widget.bonnes}/${widget.total}',
                    style: Theme.of(context).textTheme.headlineMedium),
                Text('Score ${score.toStringAsFixed(1)}/100',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                Chip(
                  label: Text(mention, style: const TextStyle(color: Colors.white)),
                  backgroundColor: color,
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                  child: const Text('Rejouer'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}