import 'package:uuid/uuid.dart';
import '../entities/attempt.dart';
import '../entities/question.dart';
import '../repos/attempt_repository.dart';
import '../repos/user_repository.dart';

class SubmitAttempt {
  final AttemptRepository attemptRepository;
  final UserRepository userRepository;
  final _uuid = const Uuid();
  
  SubmitAttempt({
    required this.attemptRepository,
    required this.userRepository,
  });
  
  Future<Attempt> call(
    List<Question> questions,
    Map<int, int> answers, {
    String? subject,
  }) async {
    // Calculate results
    final questionResults = <QuestionResult>[];
    int score = 0;
    
    for (int i = 0; i < questions.length; i++) {
      final question = questions[i];
      final selectedAnswer = answers[i] ?? -1;
      final isCorrect = selectedAnswer == question.answer;
      
      if (isCorrect) score++;
      
      questionResults.add(QuestionResult(
        questionId: question.id,
        selectedAnswer: selectedAnswer,
        isCorrect: isCorrect,
        topic: question.tags.topic,
        subtopic: question.tags.subtopic,
      ));
    }
    
    // Create attempt
    final attempt = Attempt(
      clientAttemptId: _uuid.v4(),
      questionResults: questionResults,
      score: score,
      createdAtClient: DateTime.now(),
      status: 'pending',
      subject: subject,
    );
    
    // Save locally
    await attemptRepository.saveAttempt(attempt);
    
    // Update user stats
    await userRepository.incrementQuizCount();
    await _updateWeakTopics(questionResults);
    
    return attempt;
  }
  
  Future<void> _updateWeakTopics(List<QuestionResult> results) async {
    final currentUser = await userRepository.getCurrentUser();
    final weakTopics = Map<String, int>.from(currentUser.weakTopics);
    
    for (final result in results) {
      if (!result.isCorrect && result.topic != null) {
        weakTopics[result.topic!] = (weakTopics[result.topic!] ?? 0) + 1;
      }
    }
    
    await userRepository.updateWeakTopics(weakTopics);
  }
}
