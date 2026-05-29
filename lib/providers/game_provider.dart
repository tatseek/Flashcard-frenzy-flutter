import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/constants.dart';
import '../models/game.dart';
import '../services/game_service.dart';
import '../services/session_service.dart';

enum GamePhase { idle, loading, lobby, playing, finished, error }

class GameProvider extends ChangeNotifier {
  final _api = GameService();
  final _session = SessionService();
  final _supabase = Supabase.instance.client;  // ← Supabase client
  final GameService _gameService = GameService();

  

  Game? _game;
  GamePhase _phase = GamePhase.idle;
  String? _error;
  String _playerId = '';
  String _playerName = '';
  bool _hasAnswered = false;
  int _lastQuestionIndex = -1;
  int _timeRemainingMs = 0;
  int? _selectedAnswerIndex;
  bool? _lastAnswerCorrect;
  int? _lastPointsEarned;

  // Supabase channel 
  RealtimeChannel? _channel;
  Timer? _countdownTimer;
  Timer? _pollTimer; 

  // Getters 
  Game?      get game              => _game;
  GamePhase  get phase             => _phase;
  String?    get error             => _error;
  String     get playerId          => _playerId;
  String     get playerName        => _playerName;
  bool       get hasAnswered       => _hasAnswered;
  int        get timeRemainingMs   => _timeRemainingMs;
  int        get timeRemainingS    => (_timeRemainingMs / 1000).ceil().clamp(0, 15);
  int?       get selectedAnswer    => _selectedAnswerIndex;
  bool?      get lastAnswerCorrect => _lastAnswerCorrect;
  int?       get lastPointsEarned  => _lastPointsEarned;
  bool       get isHost            => _game?.hostId == _playerId;

  // Initialization and player setup  
  Future<String?> init() async => _session.getSavedName();

  Future<void> setPlayerName(String name) async {
    await _session.saveName(name);
    final player = await _session.getOrCreatePlayer(name);
    _playerId = player['id']!;
    _playerName = player['name']!;
  }

  // Create / join / start 
  Future<Game> createGame() async {
    _setPhase(GamePhase.loading);
    try {
      final game = await _api.createGame(hostId: _playerId, hostName: _playerName);
      _game = game;
      _setPhase(GamePhase.lobby);
      _subscribeToGame(game.id);   // real-time instead of polling
      return game;
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  Future<void> joinGame(String gameId) async {
    _setPhase(GamePhase.loading);
    try {
      final game = await _api.joinGame(
        gameId: gameId,
        playerId: _playerId,
        playerName: _playerName,
      );
      _game = game;
      _setPhase(GamePhase.lobby);
      _subscribeToGame(game.id);   // real-time instead of polling
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  Future<void> startGame() async {
    if (_game == null) return;
    try {
      final game = await _api.startGame(_game!.id);
      _applyGameUpdate(game);
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> submitAnswer(int answerIndex) async {
    if (_game == null || _hasAnswered || _game!.questionStartTime == null) return;
    final timeElapsed = DateTime.now()
        .difference(_game!.questionStartTime!)
        .inMilliseconds;

    _hasAnswered = true;
    _selectedAnswerIndex = answerIndex;
    _lastAnswerCorrect = null;
    _lastPointsEarned = null;
    notifyListeners();

    try {
      final result = await _api.submitAnswer(
        gameId: _game!.id,
        playerId: _playerId,
        answerIndex: answerIndex,
        timeElapsedMs: timeElapsed,
      );
      _lastAnswerCorrect = result.isCorrect;
      _lastPointsEarned = result.points;
      _applyGameUpdate(result.game);
    } catch (e) {
      _hasAnswered = false;
      _selectedAnswerIndex = null;
      _setError(e.toString());
    }
  }

  Future<void> nextQuestion() async {
    if (_game == null) return;
    try {
      final game = await _api.nextQuestion(_game!.id);
      _applyGameUpdate(game);
    } catch (e) {
      _setError(e.toString());
    }
  }
  Future<void> loadGame(String gameId) async {
  try {
    final updatedGame =
        await _gameService.getGame(gameId);

    _game = updatedGame;

    notifyListeners();
  } catch (e) {
    debugPrint('Failed to load game: $e');
  }
}

  // Supabase real-time subscription 
  void _subscribeToGame(String gameId) {
  _pollTimer?.cancel();
  _pollTimer = Timer.periodic(AppConstants.pollInterval, (_) async {
    try {
      final game = await _api.getGame(gameId);
      _applyGameUpdate(game);
    } catch (_) {}
  });
}

  // Applying incoming game state 
  void _applyGameUpdate(Game game) {
    if (game.currentQuestion != _lastQuestionIndex) {
      _lastQuestionIndex = game.currentQuestion;
      _hasAnswered = false;
      _selectedAnswerIndex = null;
      _lastAnswerCorrect = null;
      _lastPointsEarned = null;
      _restartCountdown(game);
    }

    _game = game;

    if (game.isPlaying && _phase != GamePhase.playing) {
      _setPhase(GamePhase.playing);
      _restartCountdown(game);
    } else if (game.isFinished) {
      _setPhase(GamePhase.finished);
      _stopTimers();
      _saveToHistory(game);
    } else {
      notifyListeners();
    }
  }

  // Countdown timer management  
  void _restartCountdown(Game game) {
    _countdownTimer?.cancel();
    if (game.questionStartTime == null) return;
    final serverStart = game.questionStartTime!.millisecondsSinceEpoch;

    _countdownTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final elapsed = DateTime.now().millisecondsSinceEpoch - serverStart;
      _timeRemainingMs = (15000 - elapsed).clamp(0, 15000);
      notifyListeners();

      if (_timeRemainingMs == 0) {
        _countdownTimer?.cancel();
        if (isHost && _phase == GamePhase.playing) {
          Future.delayed(const Duration(seconds: 3), nextQuestion);
        }
      }
    });
  }

  void _saveToHistory(Game game) {
    final myPlayer = game.players.firstWhere(
      (p) => p.id == _playerId,
      orElse: () => game.players.first,
    );
    final rank = game.leaderboard.indexWhere((p) => p.id == _playerId) + 1;
    _session.addHistoryEntry({
      'gameId': game.id,
      'playedAt': DateTime.now().toIso8601String(),
      'score': myPlayer.score,
      'rank': rank,
      'totalPlayers': game.players.length,
      'totalQuestions': game.questions.length,
    });
  }

  void reset() {
    _stopTimers();
    _channel?.unsubscribe();
    _channel = null;
    _pollTimer?.cancel();
    _pollTimer = null;
    _game = null;
    _phase = GamePhase.idle;
    _error = null;
    _hasAnswered = false;
    _lastQuestionIndex = -1;
    _timeRemainingMs = 0;
    _selectedAnswerIndex = null;
    _lastAnswerCorrect = null;
    _lastPointsEarned = null;
    notifyListeners();
  }

  void _stopTimers() {
    _countdownTimer?.cancel();
    _pollTimer?.cancel();
  }

  void _setPhase(GamePhase p) { _phase = p; notifyListeners(); }
  void _setError(String msg)  { _error = msg; _phase = GamePhase.error; notifyListeners(); }
  void clearError()           { _error = null; _phase = _game == null ? GamePhase.idle : GamePhase.lobby; notifyListeners(); }

  @override
  void dispose() {
    _stopTimers();
    _channel?.unsubscribe();
    super.dispose();
  }
}
