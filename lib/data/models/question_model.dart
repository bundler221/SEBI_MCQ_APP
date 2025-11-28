import 'package:hive/hive.dart';
import '../../domain/entities/question.dart';
import '../../domain/entities/tag.dart';
import 'tag_model.dart';

part 'question_model.g.dart';

@HiveType(typeId: 1)
class QuestionModel extends Question {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String question;
  
  @HiveField(2)
  final List<String> options;
  
  @HiveField(3)
  final int answer;
  
  @HiveField(4)
  final TagModel tagsModel;  // ✅ Renamed to avoid conflict
  
  @HiveField(5)
  final String difficulty;
  
  @HiveField(6)
  final String explanation;
  
  @HiveField(7)
  final String source;
  
  QuestionModel({
    required this.id,
    required this.question,
    required this.options,
    required this.answer,
    required this.tagsModel,
    required this.difficulty,
    required this.explanation,
    required this.source,
  }) : super(
          id: id,
          question: question,
          options: options,
          answer: answer,
          tags: Tag(  // ✅ Convert TagModel to Tag for parent
            subject: tagsModel.subject,
            topic: tagsModel.topic,
            subtopic: tagsModel.subtopic,
          ),
          difficulty: difficulty,
          explanation: explanation,
          source: source,
        );
  
  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] as String,
      question: json['question'] as String,
      options: (json['options'] as List).map((e) => e as String).toList(),
      answer: json['answer'] as int,
      tagsModel: TagModel.fromJson(json['tags'] as Map<String, dynamic>),
      difficulty: json['difficulty'] as String? ?? 'medium',
      explanation: json['explanation'] as String? ?? '',
      source: json['source'] as String? ?? 'static',
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'options': options,
      'answer': answer,
      'tags': tagsModel.toJson(),
      'difficulty': difficulty,
      'explanation': explanation,
      'source': source,
    };
  }
  
  factory QuestionModel.fromEntity(Question question) {
    return QuestionModel(
      id: question.id,
      question: question.question,
      options: question.options,
      answer: question.answer,
      tagsModel: TagModel(  // ✅ Convert Tag to TagModel
        subject: question.tags.subject,
        topic: question.tags.topic,
        subtopic: question.tags.subtopic,
      ),
      difficulty: question.difficulty,
      explanation: question.explanation,
      source: question.source,
    );
  }
}
