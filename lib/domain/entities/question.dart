import 'tag.dart';
class Question {
  final String id;
  final String question;
  final List<String> options;
  final int answer;
  final Tag tags;
  final String difficulty;
  final String explanation;  // ✅ Non-nullable
  final String source;
  
  Question({
    required this.id,
    required this.question,
    required this.options,
    required this.answer,
    required this.tags,
    required this.difficulty,
    this.explanation = '',  // ✅ Default empty string
    this.source = 'static',
  });
  
  Question copyWith({
    String? id,
    String? question,
    List<String>? options,
    int? answer,
    Tag? tags,
    String? difficulty,
    String? explanation,
    String? source,
  }) {
    return Question(
      id: id ?? this.id,
      question: question ?? this.question,
      options: options ?? this.options,
      answer: answer ?? this.answer,
      tags: tags ?? this.tags,
      difficulty: difficulty ?? this.difficulty,
      explanation: explanation ?? this.explanation,
      source: source ?? this.source,
    );
  }
}
