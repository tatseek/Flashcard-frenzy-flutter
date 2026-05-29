
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/game.dart';
import '../providers/game_provider.dart';
import '../services/game_service.dart';
import 'game_screen.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  final _codeCtrl = TextEditingController();
  final _api = GameService();
  List<Game> _games = [];
  bool _loadingGames = true;
  bool _joining = false;

  @override
  void initState() {
    super.initState();
    _fetchGames();
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchGames() async {
    setState(() => _loadingGames = true);
    try {
      final games = await _api.getWaitingGames();
      setState(() => _games = games);
    } catch (_) {
      setState(() => _games = []);
    } finally {
      setState(() => _loadingGames = false);
    }
  }

  Future<void> _joinById(String gameId) async {
    if (gameId.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a Game ID')));
      return;
    }
    setState(() => _joining = true);
    try {
      await context.read<GameProvider>().joinGame(gameId.trim().toUpperCase());
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) => GameScreen(gameId: gameId.trim().toUpperCase())),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to join: $e')));
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join a Game'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchGames,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Enter code manually 
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Enter Game Code',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _codeCtrl,
                            textCapitalization: TextCapitalization.characters,
                            maxLength: 8,
                            decoration: const InputDecoration(
                              hintText: 'e.g. ABC123',
                              counterText: '',
                              prefixIcon: Icon(Icons.vpn_key),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed:
                              _joining ? null : () => _joinById(_codeCtrl.text),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.success),
                          child: _joining
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Text('Join'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Browse open games
            Row(
              children: [
                const Text('Open Games',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const Spacer(),
                if (_loadingGames)
                  const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ),

            const SizedBox(height: 8),

            Expanded(
              child: _loadingGames && _games.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : _games.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.search_off,
                                  size: 48, color: Colors.grey[400]),
                              const SizedBox(height: 8),
                              Text('No open games found',
                                  style:
                                      TextStyle(color: Colors.grey[600])),
                              const SizedBox(height: 4),
                              TextButton(
                                  onPressed: _fetchGames,
                                  child: const Text('Refresh')),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _games.length,
                          itemBuilder: (_, i) => _GameTile(
                            game: _games[i],
                            onJoin: () => _joinById(_games[i].id),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameTile extends StatelessWidget {
  final Game game;
  final VoidCallback onJoin;

  const _GameTile({required this.game, required this.onJoin});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFDBEAFE),
          child: Text('🎮'),
        ),
        title: Text('Game: ${game.id}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
            'Host: ${game.hostName} · ${game.players.length}/6 players'),
        trailing: ElevatedButton(
          onPressed: onJoin,
          style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.success, padding: EdgeInsets.zero),
          child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text('Join')),
        ),
      ),
    );
  }
}
