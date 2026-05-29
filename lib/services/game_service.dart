
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants.dart';
import '../models/game.dart';

class GameService {
  static String get _base => AppConstants.baseUrl;
  static const Duration _timeout = Duration(seconds: 10);

  // GET /api/games  (list waiting games) 
  Future<List<Game>> getWaitingGames() async {
    final res = await http.get(Uri.parse('$_base/games')).timeout(_timeout);
    _checkStatus(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final list = data['games'] as List? ?? [];
    return list.map((g) => Game.fromJson(g as Map<String, dynamic>)).toList();
  }

  //  POST /api/games  (create game) 
  Future<Game> createGame({
    required String hostId,
    required String hostName,
  }) async {
    final res = await http.post(
      Uri.parse('$_base/games'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'hostId': hostId, 'hostName': hostName}),
    ).timeout(_timeout);
    _checkStatus(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final gameJson = data['game'];
    if (gameJson is Map<String, dynamic>) {
      return Game.fromJson(gameJson);
    }

    final gameId = data['gameId']?.toString();
    if (gameId != null && gameId.trim().isNotEmpty) {
      // Backward/forward compatibility: some servers may return only `gameId`.
      return getGame(gameId);
    }

    throw Exception('Invalid createGame response');
  }

  // GET /api/games/:id
  Future<Game> getGame(String gameId) async {
    final res = await http.get(Uri.parse('$_base/games/$gameId')).timeout(_timeout);
    _checkStatus(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return Game.fromJson(data['game'] as Map<String, dynamic>);
  }

  //  POST /api/games/:id/join 
  Future<Game> joinGame({
    required String gameId,
    required String playerId,
    required String playerName,
  }) async {
    final res = await http.post(
      Uri.parse('$_base/games/$gameId/join'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'playerId': playerId, 'playerName': playerName}),
    ).timeout(_timeout);
    _checkStatus(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return Game.fromJson(data['game'] as Map<String, dynamic>);
  }

  //  POST /api/games/:id/start 
  Future<Game> startGame(String gameId) async {
    final res = await http.post(Uri.parse('$_base/games/$gameId/start')).timeout(_timeout);
    _checkStatus(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return Game.fromJson(data['game'] as Map<String, dynamic>);
  }

  //  POST /api/games/:id/answer 
  Future<AnswerResult> submitAnswer({
    required String gameId,
    required String playerId,
    required int answerIndex,
    required int timeElapsedMs,
  }) async {
    final res = await http.post(
      Uri.parse('$_base/games/$gameId/answer'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'playerId': playerId,
        'answerIndex': answerIndex,
        'timeElapsed': timeElapsedMs,
      }),
    ).timeout(_timeout);
    _checkStatus(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final game = Game.fromJson(data['game'] as Map<String, dynamic>);
    final result = data['result'] as Map<String, dynamic>;
    return AnswerResult(
      game: game,
      isCorrect: result['isCorrect'] as bool? ?? false,
      points: (result['points'] as num?)?.toInt() ?? 0,
      correctAnswer: (result['correctAnswer'] as num?)?.toInt() ?? 0,
    );
  }

  //  POST /api/games/:id/next 
  Future<Game> nextQuestion(String gameId) async {
    final res = await http.post(Uri.parse('$_base/games/$gameId/next')).timeout(_timeout);
    _checkStatus(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return Game.fromJson(data['game'] as Map<String, dynamic>);
  }

  // helpers 
  void _checkStatus(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      String msg = 'Request failed (${res.statusCode})';
      try {
        final body = jsonDecode(res.body);
        if (body is Map<String, dynamic>) {
          msg = (body['error']?.toString().trim().isNotEmpty ?? false)
              ? body['error'].toString()
              : msg;
        } else if (body is String && body.trim().isNotEmpty) {
          msg = body;
        }
      } catch (_) {
        if (res.body.trim().isNotEmpty) msg = '${msg}: ${res.body}';
      }
      throw Exception(msg);
    }
  }
}

class AnswerResult {
  final Game game;
  final bool isCorrect;
  final int points;
  final int correctAnswer;

  const AnswerResult({
    required this.game,
    required this.isCorrect,
    required this.points,
    required this.correctAnswer,
  });
}
