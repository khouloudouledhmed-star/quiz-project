import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<dynamic>> _future = ApiService.getList('/scores');

  void _reload() {
    setState(() {
      _future = ApiService.getList('/scores');
    });
  }

  Future<void> _delete(int id) async {
    try {
      await ApiService.deleteScore(id);
      _reload();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Widget _stat(String label, String value) => Column(
    children: [
      Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(label),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon historique')),
      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            final e = snap.error;
            if (e is ApiException && e.expired) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                context.read<AuthProvider>().logout();
                Navigator.of(context).popUntil((r) => r.isFirst);
              });
            }
            return Center(child: Text(e is ApiException ? e.message : 'Erreur'));
          }
          final items = snap.data!;
          if (items.isEmpty) return const Center(child: Text('Aucun score pour le moment'));

          final scores = items.map<double>((s) => (s['score'] as num).toDouble()).toList();
          final moyenne = scores.reduce((a, b) => a + b) / scores.length;
          final meilleur = scores.reduce((a, b) => a > b ? a : b);

          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _stat('Parties', '${items.length}'),
                      _stat('Moyenne', moyenne.toStringAsFixed(1)),
                      _stat('Meilleur', meilleur.toStringAsFixed(1)),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final s = items[i];
                    return ListTile(
                      leading: CircleAvatar(child: Text('${(s['score'] as num).round()}')),
                      title: Text('${s['categorie']} (${s['difficulte']})'),
                      subtitle: Text(
                          '${s['bonnesReponses']}/${s['totalQuestions']} • Score ${(s['score'] as num).toStringAsFixed(1)}/100 • ${s['mention']}\n${s['dateJeu'].toString().substring(0, 10)}'),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _delete(s['id']),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}