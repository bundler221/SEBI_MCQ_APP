import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/question.dart';
import '../../domain/entities/attempt.dart';
import '../../domain/usecases/get_questions.dart';
import '../../domain/usecases/submit_attempt.dart';
import '../../domain/repos/question_repository.dart';  // ✅ Change this import

class QuizState {
  final List<Question> questions;
  final int currentQuestionIndex;
  final Map<int, int> answers;
  final bool isLoading;
  final bool isSubmitting;
  final bool isCompleted;
  final Attempt? completedAttempt;
  final String? error;
  
  const QuizState({
    this.questions = const [],
    this.currentQuestionIndex = 0,
    this.answers = const {},
    this.isLoading = false,
    this.isSubmitting = false,
    this.isCompleted = false,
    this.completedAttempt,
    this.error,
  });
  
  Question? get currentQuestion =>
      questions.isNotEmpty && currentQuestionIndex < questions.length
          ? questions[currentQuestionIndex]
          : null;
  
  int? get currentAnswer => answers[currentQuestionIndex];
  bool get canGoNext => currentQuestionIndex < questions.length - 1;
  bool get canGoPrevious => currentQuestionIndex > 0;
  bool get canSubmit => answers.length == questions.length;
  
  QuizState copyWith({
    List<Question>? questions,
    int? currentQuestionIndex,
    Map<int, int>? answers,
    bool? isLoading,
    bool? isSubmitting,
    bool? isCompleted,
    Attempt? completedAttempt,
    String? error,
  }) {
    return QuizState(
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAttempt: completedAttempt ?? this.completedAttempt,
      error: error,
    );
  }
}

class QuizViewModel extends StateNotifier<QuizState> {
  final GetQuestions getQuestions;
  final SubmitAttempt submitAttempt;
  final QuestionRepository questionRepository;  // ✅ Change to interface type
  
  QuizViewModel({
    required this.getQuestions,
    required this.submitAttempt,
    required this.questionRepository,
  }) : super(const QuizState());
  
  Future<void> loadQuiz({String? subject, int limit = 10}) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      List<Question> questions;
      
      if (subject != null) {
        questions = await questionRepository.getQuestionsBySubject(
          subject,
          limit: limit,
        );
      } else {
        questions = await getQuestions();
      }
      
      if (questions.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          error: 'No questions available',
        );
        return;
      }
      
      questions.shuffle();
      
      state = state.copyWith(
        isLoading: false,
        questions: questions.take(limit).toList(),
      );
      
      Logger.info('Loaded ${state.questions.length} questions for quiz');
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load questions: $e',
      );
      Logger.error('Failed to load quiz questions', error: e);
    }
  }
  
  void selectAnswer(int answerIndex) {
    final updatedAnswers = Map<int, int>.from(state.answers);
    updatedAnswers[state.currentQuestionIndex] = answerIndex;
    state = state.copyWith(answers: updatedAnswers);
    Logger.debug('Selected answer $answerIndex for question ${state.currentQuestionIndex}');
  }
  
  void nextQuestion() {
    if (state.canGoNext) {
      state = state.copyWith(
        currentQuestionIndex: state.currentQuestionIndex + 1,
      );
    }
  }
  
  void previousQuestion() {
    if (state.canGoPrevious) {
      state = state.copyWith(
        currentQuestionIndex: state.currentQuestionIndex - 1,
      );
    }
  }
  
  void goToQuestion(int index) {
    if (index >= 0 && index < state.questions.length) {
      state = state.copyWith(currentQuestionIndex: index);
    }
  }
  
  Future<void> submitQuiz({String? subject}) async {
    if (!state.canSubmit) {
      Logger.warning('Cannot submit quiz - not all questions answered');
      return;
    }
    
    state = state.copyWith(isSubmitting: true, error: null);
    
    try {
      final attempt = await submitAttempt(
        state.questions,
        state.answers,
        subject: subject,
      );
      
      state = state.copyWith(
        isSubmitting: false,
        isCompleted: true,
        completedAttempt: attempt,
      );
      
      Logger.info('Quiz submitted successfully. Score: ${attempt.score}/${attempt.totalQuestions}');
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Failed to submit quiz: $e',
      );
      Logger.error('Failed to submit quiz', error: e);
    }
  }
  
  void reset() {
    state = const QuizState();
  }
}
