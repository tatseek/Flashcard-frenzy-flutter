

class Question {
  final String text;
  final List<String> options;
  final int correctIndex;
  final String? category;

  const Question({
    required this.text,
    required this.options,
    required this.correctIndex,
    this.category,
  });

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        text: json['question'] as String,
        options: List<String>.from(json['options'] as List),
        correctIndex: (json['correct'] as num).toInt(),
        category: json['category'] as String?,
      );
}
