class Attempt {
  final String clientAttemptId;
  final List<QuestionResult> questionResults;
  final int score;
  final DateTime createdAtClient;
  final String status;
  final String? subject;
  
  const Attempt({
    required this.clientAttemptId,
    required this.questionResults,
    required this.score,
    required this.createdAtClient,
    required this.status,
    this.subject,
  });
  
  int get totalQuestions => questionResults.length;
  double get percentage => totalQuestions > 0 ? (score / totalQuestions) * 100 : 0;
  int get incorrectCount => totalQuestions - score;
  
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Attempt &&
          runtimeType == other.runtimeType &&
          clientAttemptId == other.clientAttemptId;
  
  @override
  int get hashCode => clientAttemptId.hashCode;
}

class QuestionResult {
  final String questionId;
  final int selectedAnswer;
  final bool isCorrect;
  final String? topic;
  final String? subtopic;
  
  const QuestionResult({
    required this.questionId,
    required this.selectedAnswer,
    required this.isCorrect,
    this.topic,
    this.subtopic,
  });
}
