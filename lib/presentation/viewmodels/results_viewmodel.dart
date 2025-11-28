import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/attempt.dart';
import '../../domain/repos/attempt_repository.dart';
import '../../services/ads/max_ad_service.dart';
import '../../core/utils/logger.dart';

class ResultsState {
  final Attempt? attempt;
  final bool isLoading;
  
  const ResultsState({
    this.attempt,
    this.isLoading = false,
  });
  
  int get correctAnswers => attempt?.score ?? 0;
  int get totalQuestions => attempt?.totalQuestions ?? 0;
  int get incorrectAnswers => attempt?.incorrectCount ?? 0;
  double get percentage => attempt?.percentage ?? 0;
  
  String get grade {
    if (percentage >= 90) return 'A+';
    if (percentage >= 80) return 'A';
    if (percentage >= 70) return 'B+';
    if (percentage >= 60) return 'B';
    if (percentage >= 50) return 'C';
    return 'F';
  }
  
  ResultsState copyWith({
    Attempt? attempt,
    bool? isLoading,
  }) {
    return ResultsState(
      attempt: attempt ?? this.attempt,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ResultsViewModel extends StateNotifier<ResultsState> {
  final AttemptRepository attemptRepository;
  
  ResultsViewModel({
    required this.attemptRepository,
  }) : super(const ResultsState());
  
  Future<void> setAttempt(Attempt attempt) async {
    state = state.copyWith(attempt: attempt);
    
    // ✅ Show MAX interstitial ad after quiz completion
    try {
      await MaxAdService.instance.showInterstitialIfReady();
    } catch (e) {
      Logger.error('Failed to show interstitial ad', error: e);
      // Don't block app flow if ad fails
    }
  }
  
  void clear() {
    state = const ResultsState();
  }
  
  Future<void> loadAttemptById(String attemptId) async {
    state = state.copyWith(isLoading: true);
    
    try {
      final attempt = await attemptRepository.getAttemptById(attemptId);
      state = state.copyWith(
        attempt: attempt,
        isLoading: false,
      );
    } catch (e) {
      Logger.error('Failed to load attempt by ID', error: e);
      state = state.copyWith(isLoading: false);
    }
  }
}
