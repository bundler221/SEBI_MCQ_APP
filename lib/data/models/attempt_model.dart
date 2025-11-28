import 'package:hive/hive.dart';
import '../../domain/entities/attempt.dart';

part 'attempt_model.g.dart';

@HiveType(typeId: 2)
class AttemptModel extends Attempt {
  @HiveField(0)
  final String clientAttemptId;
  
  @HiveField(1)
  final List<QuestionResultModel> questionResults;
  
  @HiveField(2)
  final int score;
  
  @HiveField(3)
  final DateTime createdAtClient;
  
  @HiveField(4)
  final String status;
  
  @HiveField(5)
  final String? subject;
  
  const AttemptModel({
    required this.clientAttemptId,
    required this.questionResults,
    required this.score,
    required this.createdAtClient,
    required this.status,
    this.subject,
  }) : super(
          clientAttemptId: clientAttemptId,
          questionResults: questionResults,
          score: score,
          createdAtClient: createdAtClient,
          status: status,
          subject: subject,
        );
  
  factory AttemptModel.fromJson(Map<String, dynamic> json) {
    return AttemptModel(
      clientAttemptId: json['clientAttemptId'] as String,
      questionResults: (json['questionResults'] as List)
          .map((e) => QuestionResultModel.fromJson(e))
          .toList(),
      score: json['score'] as int,
      createdAtClient: DateTime.parse(json['createdAtClient'] as String),
      status: json['status'] as String,
      subject: json['subject'] as String?,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'clientAttemptId': clientAttemptId,
      'questionResults': questionResults.map((e) => e.toJson()).toList(),
      'score': score,
      'createdAtClient': createdAtClient.toIso8601String(),
      'status': status,
      'subject': subject,
    };
  }
  
  factory AttemptModel.fromEntity(Attempt attempt) {
    return AttemptModel(
      clientAttemptId: attempt.clientAttemptId,
      questionResults: attempt.questionResults
          .map((r) => QuestionResultModel.fromEntity(r))
          .toList(),
      score: attempt.score,
      createdAtClient: attempt.createdAtClient,
      status: attempt.status,
      subject: attempt.subject,
    );
  }
}

@HiveType(typeId: 5)
class QuestionResultModel extends QuestionResult {
  @HiveField(0)
  final String questionId;
  
  @HiveField(1)
  final int selectedAnswer;
  
  @HiveField(2)
  final bool isCorrect;
  
  @HiveField(3)
  final String? topic;
  
  @HiveField(4)
  final String? subtopic;
  
  const QuestionResultModel({
    required this.questionId,
    required this.selectedAnswer,
    required this.isCorrect,
    this.topic,
    this.subtopic,
  }) : super(
          questionId: questionId,
          selectedAnswer: selectedAnswer,
          isCorrect: isCorrect,
          topic: topic,
          subtopic: subtopic,
        );
  
  factory QuestionResultModel.fromJson(Map<String, dynamic> json) {
    return QuestionResultModel(
      questionId: json['questionId'] as String,
      selectedAnswer: json['selectedAnswer'] as int,
      isCorrect: json['isCorrect'] as bool,
      topic: json['topic'] as String?,
      subtopic: json['subtopic'] as String?,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'selectedAnswer': selectedAnswer,
      'isCorrect': isCorrect,
      'topic': topic,
      'subtopic': subtopic,
    };
  }
  
  factory QuestionResultModel.fromEntity(QuestionResult result) {
    return QuestionResultModel(
      questionId: result.questionId,
      selectedAnswer: result.selectedAnswer,
      isCorrect: result.isCorrect,
      topic: result.topic,
      subtopic: result.subtopic,
    );
  }
}
