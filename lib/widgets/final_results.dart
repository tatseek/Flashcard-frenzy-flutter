
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/game_provider.dart';
import 'scoreboard.dart';

class FinalResults extends StatelessWidget {
  const FinalResults({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final game = provider.game!;
    final leaderboard = game.leaderboard;
    final winner = leaderboard.isNotEmpty ? leaderboard.first : null;
    final myPlayer = game.players.firstWhere(
      (p) => p.id == provider.playerId,
      orElse: () => game.players.first,
    );
    final myRank =
        leaderboard.indexWhere((p) => p.id == provider.playerId) + 1;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Winner banner
          if (winner != null)
            Card(
              color: const Color(0xFFFFFBEB),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppTheme.gold, width: 2)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text('🏆', style: TextStyle(fontSize: 56)),
                    const SizedBox(height: 8),
                    const Text('Winner!',
                        style: TextStyle(
                            fontSize: 14,
                            color: Colors.orange,
                            fontWeight: FontWeight.bold)),
                    Text(
                      winner.name,
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w900),
                    ),
                    Text(
                      '${winner.score} points',
                      style: const TextStyle(
                          fontSize: 18,
                          color: AppTheme.gold,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          // My result
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.primary.withOpacity(0.15),
                child: Text(
                  myPlayer.name.isNotEmpty ? myPlayer.name[0].toUpperCase() : '?',
                  style: const TextStyle(
                      color: AppTheme.primary, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(myPlayer.name,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Rank #$myRank of ${game.players.length}'),
              trailing: Text(
                '${myPlayer.score} pts',
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Full scoreboard
          ScoreboardWidget(players: game.players, title: 'Final Results'),

          const SizedBox(height: 24),

          // Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    provider.reset();
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                  icon: const Icon(Icons.home),
                  label: const Text('Home'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    provider.reset();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.replay),
                  label: const Text('Play Again'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.success),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
