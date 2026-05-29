
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/game_provider.dart';
import 'game_screen.dart';
import 'lobby_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _nameCtrl = TextEditingController();
  bool _loading = false;
  int _selectedTab = 0; // 0 = Create, 1 = Join, 2 = History

  String _sanitizeDisplayName(String input) {
    final trimmed = input.trim();
    final cleaned = trimmed.replaceAll(RegExp(r'[^a-zA-Z0-9 _.-]'), '');
    return cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  @override
  void initState() {
    super.initState();
    _loadSavedName();
  }

  Future<void> _loadSavedName() async {
    final provider = context.read<GameProvider>();
    final saved = await provider.init();
    if (saved != null) {
      _nameCtrl.text = saved;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<bool> _ensureName() async {
    final name = _sanitizeDisplayName(_nameCtrl.text);
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name first')),
      );
      return false;
    }
    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name must be at least 2 characters')),
      );
      return false;
    }
    if (name.length > 20) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name must be 20 characters or less')),
      );
      return false;
    }
    await context.read<GameProvider>().setPlayerName(name);
    return true;
  }

  Future<void> _createGame() async {
    if (!await _ensureName()) return;
    setState(() => _loading = true);
    try {
      final game = await context.read<GameProvider>().createGame();
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => GameScreen(gameId: game.id)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create game: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _joinGame() async {
    if (!await _ensureName()) return;
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const LobbyScreen()));
  }

  // "How to Play" bottom sheet
  void _showHowToPlay() {
    const steps = [
      (Icons.login, 'Create or Join', 'Start a new game or enter a room code'),
      (Icons.people, 'Wait for Players', 'Invite friends (minimum 2 players)'),
      (Icons.flash_on, 'Answer Fast', 'Speed earns bonus points on top of base score'),
      (Icons.emoji_events, 'Win the Match', 'Most points after all questions wins'),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.55,
          minChildSize: 0.3,
          maxChildSize: 0.75,
          builder: (_, controller) {
            return SingleChildScrollView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'How to Play',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  ...steps.asMap().entries.map((e) {
                    final i = e.key;
                    final s = e.value;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppTheme.primary.withOpacity(0.15),
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Icon(s.$1, size: 22, color: AppTheme.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.$2,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  s.$3,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'Swipe down to close',
                      style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Tab body builders
  Widget _buildCreateTab() {
    return Column(
      children: [
        const SizedBox(height: 40),
        const Text('UwU', style: TextStyle(fontSize: 64)),
        const SizedBox(height: 12),
        const Text(
          'Flashcard Frenzy',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: Color(0xFF1E3A8A),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Challenge friends in real-time trivia battles!',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
        TextField(
          controller: _nameCtrl,
          maxLength: 20,
          decoration: const InputDecoration(
            hintText: 'Enter your name',
            prefixIcon: Icon(Icons.person),
            filled: true,
            fillColor: Colors.white,
            counterText: '',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _loading ? null : _createGame,
            icon: _loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.add_circle_outline),
            label: Text(_loading ? 'Creating...' : 'Create New Game'),
          ),
        ),
        const SizedBox(height: 40),
        const _FeatureRow(),
        const SizedBox(height: 32),
        // "How to Play" button
        OutlinedButton.icon(
          onPressed: _showHowToPlay,
          icon: const Icon(Icons.help_outline),
          label: const Text('How to Play'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildJoinTab() {
    return Column(
      children: [
        const SizedBox(height: 40),
        const Text('🤝', style: TextStyle(fontSize: 64)),
        const SizedBox(height: 12),
        const Text(
          'Join a Game',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Color(0xFF1E3A8A),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Enter your name and jump into an existing room.',
          style: TextStyle(fontSize: 15, color: Colors.grey[600]),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
        TextField(
          controller: _nameCtrl,
          maxLength: 20,
          decoration: const InputDecoration(
            hintText: 'Enter your name',
            prefixIcon: Icon(Icons.person),
            filled: true,
            fillColor: Colors.white,
            counterText: '',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _joinGame,
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.success),
            icon: const Icon(Icons.group),
            label: const Text('Join Game'),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTab,
        onTap: (i) => setState(() => _selectedTab = i),
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle),
            label: 'Create Game',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group_outlined),
            activeIcon: Icon(Icons.group),
            label: 'Join Game',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'Match History',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF6FF), Color(0xFFE0E7FF)],
          ),
        ),
        child: SafeArea(
          child: _selectedTab == 0
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: _buildCreateTab(),
                )
              : _selectedTab == 1
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: _buildJoinTab(),
                    )
                  : const _HistoryTabBody(), 
        ),
      ),
    );
  }
}

//  History tab body 
class _HistoryTabBody extends StatelessWidget {
  const _HistoryTabBody();

  @override
  Widget build(BuildContext context) {
    return const HistoryScreen(embedded: true);
  }
}

//  Feature row 
class _FeatureRow extends StatelessWidget {
  const _FeatureRow();

  @override
  Widget build(BuildContext context) {
    const features = [
      ('', 'Real-time\nBattles', 'Up to 6 players, live scoring'),
      ('', 'Smart\nScoring', 'Speed bonus for fast answers'),
      ('', 'Track\nProgress', 'Full match history & stats'),
    ];

    return Row(
      children: features
          .map(
            (f) => Expanded(
              child: Card(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Text(f.$1, style: const TextStyle(fontSize: 28)),
                      const SizedBox(height: 6),
                      Text(
                        f.$2,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        f.$3,
                        style:
                            TextStyle(fontSize: 10, color: Colors.grey[600]),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}