
import 'package:flutter/material.dart';
import '../services/session_service.dart';

class HistoryScreen extends StatefulWidget {
  final bool embedded;
  const HistoryScreen({super.key, required this.embedded});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final h = await SessionService().getHistory();
    setState(() {
      _history = h;
      _loading = false;
    });
  }

  String _fmtDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return '${dt.day}/${dt.month}/${dt.year}  ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
Widget build(BuildContext context) {
  final body = _loading
      ? const Center(child: CircularProgressIndicator())
      : _history.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('📭', style: TextStyle(fontSize: 48)),
                  SizedBox(height: 12),
                  Text('No games played yet'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _history.length,
              itemBuilder: (_, i) {
                final entry = _history[i];
                final rank = entry['rank'] as int? ?? 0;
                final total = entry['totalPlayers'] as int? ?? 0;
                final score = entry['score'] as int? ?? 0;
                final qs = entry['totalQuestions'] as int? ?? 0;
                final date = _fmtDate(entry['playedAt'] as String? ?? '');
                final medal = rank == 1
                    ? '🥇'
                    : rank == 2
                        ? '🥈'
                        : rank == 3
                            ? '🥉'
                            : '🎮';

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Text(medal, style: const TextStyle(fontSize: 28)),
                    title: Text(
                      'Game ${entry['gameId']}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('$date\n$qs questions · Rank $rank/$total'),
                    isThreeLine: true,
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$score',
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF2563EB)),
                        ),
                        const Text('pts',
                            style: TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                  ),
                );
              },
            );

  //  embedded in HomeScreen, skips the Scaffold entirely
  if (widget.embedded) return body;

  return Scaffold(
    appBar: AppBar(title: const Text('Match History')),
    body: body,
  );
}
  
}
