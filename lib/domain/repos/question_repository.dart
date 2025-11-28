import '../entities/question.dart';

abstract class QuestionRepository {
  Future<List<Question>> getQuestions({String? difficulty, String? topic, String? subject});
  Future<Question> getQuestionById(String id);
  Future<void> cacheQuestions(List<Question> questions);
  Future<List<Question>> getLocalQuestions();
  Future<List<Question>> getQuestionsBySubject(String subject, {int limit});
  Future<List<Question>> getDailyQuiz();  // ✅ Add this method
}
