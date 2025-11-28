import '../entities/question.dart';
import '../repos/question_repository.dart';

class GetQuestions {
  final QuestionRepository repository;
  
  GetQuestions(this.repository);
  
  Future<List<Question>> call({
    String? difficulty,
    String? topic,
    String? subject,
  }) async {
    return await repository.getQuestions(
      difficulty: difficulty,
      topic: topic,
      subject: subject,
    );
  }
  
  Future<List<Question>> getBySubject(String subject, {int limit = 10}) async {
    return await repository.getQuestionsBySubject(subject, limit: limit);
  }
}
