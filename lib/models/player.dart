

class Player {
  final String id;
  final String name;
  final int score;
  final bool ready;

  const Player({
    required this.id,
    required this.name,
    this.score = 0,
    this.ready = false,
  });

  factory Player.fromJson(Map<String, dynamic> json) => Player(
        id: json['id'] as String,
        name: json['name'] as String? ?? 'Anonymous',
        score: (json['score'] as num?)?.toInt() ?? 0,
        ready: json['ready'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'score': score,
        'ready': ready,
      };

  Player copyWith({int? score, bool? ready}) => Player(
        id: id,
        name: name,
        score: score ?? this.score,
        ready: ready ?? this.ready,
      );
}
