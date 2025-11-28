import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/question.dart';
import '../../domain/repos/user_repository.dart';
import '../../domain/repos/question_repository.dart';  // ✅ Change this import

class HomeState {
  final bool isLoading;
  final User? user;
  final String? error;
  final List<SubjectCard> subjects;
  final List<Question> dailyQuiz;
  
  const HomeState({
    this.isLoading = false,
    this.user,
    this.error,
    this.subjects = const [],
    this.dailyQuiz = const [],
  });
  
  HomeState copyWith({
    bool? isLoading,
    User? user,
    String? error,
    List<SubjectCard>? subjects,
    List<Question>? dailyQuiz,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: error,
      subjects: subjects ?? this.subjects,
      dailyQuiz: dailyQuiz ?? this.dailyQuiz,
    );
  }
}

class SubjectCard {
  final SEBISubject subject;
  final int questionCount;
  final int attemptedCount;
  
  const SubjectCard({
    required this.subject,
    required this.questionCount,
    this.attemptedCount = 0,
  });
}

class HomeViewModel extends StateNotifier<HomeState> {
  final UserRepository userRepository;
  final QuestionRepository questionRepository;  // ✅ Change to interface type
  
  HomeViewModel({
    required this.userRepository,
    required this.questionRepository,
  }) : super(const HomeState()) {
    loadInitialData();
  }
  
  Future<void> loadInitialData() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final user = await userRepository.getCurrentUser();
      
      // Try to fetch daily quiz
      List<Question> dailyQuiz = [];
      try {
        dailyQuiz = await questionRepository.getDailyQuiz();
      } catch (e) {
        Logger.warning('Failed to load daily quiz', error: e);
      }
      
      // Generate subject cards
      final subjects = SEBISubject.values.map((subject) {
        return SubjectCard(
          subject: subject,
          questionCount: 20,
          attemptedCount: 0,
        );
      }).toList();
      
      state = state.copyWith(
        isLoading: false,
        user: user,
        subjects: subjects,
        dailyQuiz: dailyQuiz,
      );
      
      Logger.info('Home data loaded for user: ${user.uid}');
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load data: $e',
      );
      Logger.error('Failed to load home data', error: e);
    }
  }
  
  void refresh() {
    loadInitialData();
  }
}
