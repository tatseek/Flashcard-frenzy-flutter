
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/player.dart';

class ScoreboardWidget extends StatelessWidget {
  final List<Player> players;
  final String title;

  const ScoreboardWidget({
    super.key,
    required this.players,
    this.title = 'Leaderboard',
  });

  @override
  Widget build(BuildContext context) {
    final sorted = [...players]
      ..sort((a, b) => b.score.compareTo(a.score));

    final maxScore =
        sorted.isEmpty ? 1 : (sorted.first.score == 0 ? 1 : sorted.first.score);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            if (sorted.isEmpty)
              const Text('No players yet',
                  style: TextStyle(color: Colors.grey))
            else
              ...sorted.asMap().entries.map((e) {
                final rank = e.key + 1;
                final player = e.value;
                return _PlayerRow(
                  rank: rank,
                  player: player,
                  maxScore: maxScore,
                );
              }),
            if (sorted.length > 1) ...[
              const Divider(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _StatChip(
                      label: 'High',
                      value: '${sorted.first.score}',
                    ),
                  ),
                  Expanded(
                    child: _StatChip(
                      label: 'Avg',
                      value:
                          '${(sorted.map((p) => p.score).reduce((a, b) => a + b) / sorted.length).round()}',
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  final int rank;
  final Player player;
  final int maxScore;

  const _PlayerRow({
    required this.rank,
    required this.player,
    required this.maxScore,
  });

  Color get _rankColor {
    switch (rank) {
      case 1:
        return AppTheme.gold;
      case 2:
        return AppTheme.silver;
      case 3:
        return AppTheme.bronze;
      default:
        return Colors.grey[400]!;
    }
  }

  String get _rankEmoji {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '#$rank';
    }
  }

  @override
  Widget build(BuildContext context) {
    final fraction =
        maxScore > 0 ? (player.score / maxScore).clamp(0.0, 1.0) : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              _rankEmoji,
              style: TextStyle(
                  fontSize: rank <= 3 ? 18 : 13,
                  fontWeight: FontWeight.bold,
                  color: _rankColor),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(player.name,
                    style:
                        const TextStyle(fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: fraction.toDouble(),
                    minHeight: 4,
                    backgroundColor: Colors.grey[200],
                    valueColor:
                        AlwaysStoppedAnimation<Color>(_rankColor),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${player.score}',
            style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: _rankColor),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w800, fontSize: 18)),
        Text(label,
            style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
