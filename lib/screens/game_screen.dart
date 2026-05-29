

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import '../widgets/waiting_room.dart';
import '../widgets/question_card.dart';
import '../widgets/scoreboard.dart';
import '../widgets/final_results.dart';

class GameScreen extends StatefulWidget {
  final String gameId;

  const GameScreen({
    super.key,
    required this.gameId,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      await context.read<GameProvider>().loadGame(widget.gameId);
    });

    // Auto refresh every 2 seconds
    _pollTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) async {
        if (!mounted) return;

        await context.read<GameProvider>().loadGame(widget.gameId);
      },
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        final leave = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Leave Game?'),
            content: const Text('Are you sure you want to leave?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Stay'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Leave'),
              ),
            ],
          ),
        );

        if (leave == true && context.mounted) {
          context.read<GameProvider>().reset();
          Navigator.pop(context);
        }
      },
      child: Consumer<GameProvider>(
        builder: (context, provider, _) {
          final game = provider.game;

          // Error state
          if (provider.phase == GamePhase.error) {
            return Scaffold(
              appBar: AppBar(title: const Text('Error')),
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(provider.error ?? 'Unknown error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        provider.reset();
                        Navigator.pop(context);
                      },
                      child: const Text('Back to Home'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Loading state
          if (game == null || provider.phase == GamePhase.loading) {
            return Scaffold(
              appBar: AppBar(
                title: Text('Game ${widget.gameId}'),
              ),
              body: const Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: Text('🎮 ${game.id}'),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Chip(
                    label: Text(
                      game.status.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    backgroundColor: game.isWaiting
                        ? Colors.orange
                        : game.isPlaying
                            ? Colors.green
                            : Colors.purple,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            body: () {
              if (game.isWaiting) {
                return const WaitingRoom();
              }

              if (game.isPlaying) {
                return const _PlayingLayout();
              }

              return const FinalResults();
            }(),
          );
        },
      ),
    );
  }
}

/// Two-column layout during gameplay
class _PlayingLayout extends StatelessWidget {
  const _PlayingLayout();

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 700;

    if (wide) {
      return const Row(
        children: [
          Expanded(
            flex: 2,
            child: QuestionCardWidget(),
          ),
          SizedBox(width: 8),
          SizedBox(
            width: 280,
            child: _SidePanel(),
          ),
        ],
      );
    }

    return const SingleChildScrollView(
      padding: EdgeInsets.all(12),
      child: Column(
        children: [
          QuestionCardWidget(),
          SizedBox(height: 16),
          _SidePanel(),
        ],
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final game = provider.game!;

    final myPlayer = game.players.firstWhere(
      (p) => p.id == provider.playerId,
      orElse: () => game.players.first,
    );

    return Column(
      children: [
        // Live scoreboard
        ScoreboardWidget(
          players: game.players,
          title: 'Live Scores',
        ),

        const SizedBox(height: 12),

        // My stats
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Stats',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${myPlayer.score} pts',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2563EB),
                  ),
                ),

                const SizedBox(height: 4),

                Row(
                  children: [
                    Icon(
                      provider.hasAnswered
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 16,
                      color: provider.hasAnswered
                          ? Colors.green
                          : Colors.grey,
                    ),

                    const SizedBox(width: 4),

                    Text(
                      provider.hasAnswered
                          ? 'Answer submitted'
                          : 'Waiting for your answer…',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),

                if (provider.lastAnswerCorrect != null) ...[
                  const SizedBox(height: 8),

                  _ResultBanner(
                    correct: provider.lastAnswerCorrect!,
                    points: provider.lastPointsEarned ?? 0,
                  ),
                ],
              ],
            ),
          ),
        ),

        // Host controls
        if (provider.isHost && provider.timeRemainingMs == 0) ...[
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: provider.nextQuestion,
              icon: const Icon(Icons.skip_next),
              label: const Text('Next Question'),
            ),
          ),
        ],
      ],
    );
  }
}

class _ResultBanner extends StatelessWidget {
  final bool correct;
  final int points;

  const _ResultBanner({
    required this.correct,
    required this.points,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: correct
            ? Colors.green.withOpacity(0.1)
            : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: correct ? Colors.green : Colors.red,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Text(
            correct ? '✅' : '❌',
            style: const TextStyle(fontSize: 16),
          ),

          const SizedBox(width: 8),

          Text(
            correct ? '+$points pts!' : 'Wrong!',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: correct
                  ? Colors.green[700]
                  : Colors.red[700],
            ),
          ),
        ],
      ),
    );
  }
}
