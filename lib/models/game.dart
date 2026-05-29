
import 'player.dart';
import 'question.dart';

class Game {
  final String id;
  final String hostId;
  final String hostName;
  final String status;          // waiting | playing | finished
  final List<Player> players;
  final List<Question> questions;
  final int currentQuestion;
  final DateTime? questionStartTime;

  const Game({
    required this.id,
    required this.hostId,
    required this.hostName,
    required this.status,
    required this.players,
    required this.questions,
    required this.currentQuestion,
    this.questionStartTime,
  });

  factory Game.fromJson(Map<String, dynamic> json) {
    final rawPlayers = json['players'] as List? ?? [];
    final rawQuestions = json['questions'] as List? ?? [];

    DateTime? qStart;
    final raw = json['questionStartTime'];
    if (raw != null) {
      qStart = DateTime.tryParse(raw.toString());
    }

    return Game(
      id: json['id'] as String,
      hostId: json['hostId'] as String,
      hostName: json['hostName'] as String? ?? 'Host',
      status: json['status'] as String? ?? 'waiting',
      players: rawPlayers.map((p) => Player.fromJson(p as Map<String, dynamic>)).toList(),
      questions: rawQuestions.map((q) => Question.fromJson(q as Map<String, dynamic>)).toList(),
      currentQuestion: (json['currentQuestion'] as num?)?.toInt() ?? 0,
      questionStartTime: qStart,
    );
  }

  //Helpers

  bool get isWaiting  => status == 'waiting';
  bool get isPlaying  => status == 'playing';
  bool get isFinished => status == 'finished';

  Question? get currentQ =>
      questions.isNotEmpty && currentQuestion < questions.length
          ? questions[currentQuestion]
          : null;

  int get timeRemainingMs {
    if (questionStartTime == null || !isPlaying) return 0;
    final elapsed = DateTime.now().difference(questionStartTime!).inMilliseconds;
    return (15000 - elapsed).clamp(0, 15000);
  }

  List<Player> get leaderboard =>
      [...players]..sort((a, b) => b.score.compareTo(a.score));
}
