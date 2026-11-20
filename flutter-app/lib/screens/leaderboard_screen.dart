import 'package:flutter/material.dart';
import '../services/api_service.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Classement')),
      body: FutureBuilder<List<dynamic>>(
        future: ApiService.getList('/classement'),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            final e = snap.error;
            return Center(child: Text(e is ApiException ? e.message : 'Erreur'));
          }
          final items = snap.data!;
          if (items.isEmpty) return const Center(child: Text('Aucun score'));
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, i) {
              final s = items[i];
              return ListTile(
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text('${s['utilisateur']}'),
                subtitle: Text('${s['mention']} • ${s['difficulte']}'),
                trailing: Text((s['score'] as num).toStringAsFixed(1),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              );
            },
          );
        },
      ),
    );
  }
}