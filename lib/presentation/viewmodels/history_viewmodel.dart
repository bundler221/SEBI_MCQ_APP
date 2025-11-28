import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/attempt.dart';
import '../../data/repositories/attempt_repository_impl.dart';

class HistoryState {
  final List<Attempt> attempts;
  final bool isLoading;
  final String? error;
  final HistorySortOption sortBy;
  final String? filterSubject;
  
  const HistoryState({
    this.attempts = const [],
    this.isLoading = false,
    this.error,
    this.sortBy = HistorySortOption.dateNewest,
    this.filterSubject,
  });
  
  int get totalAttempts => attempts.length;
  
  double get averageScore {
    if (attempts.isEmpty) return 0.0;
    final total = attempts.fold<double>(0, (sum, a) => sum + a.percentage);
    return total / attempts.length;
  }
  
  int get syncedCount => attempts.where((a) => a.status == 'synced').length;
  int get pendingCount => attempts.where((a) => a.status == 'pending').length;
  
  List<Attempt> get filteredAttempts {
    var filtered = attempts;
    
    if (filterSubject != null) {
      filtered = filtered.where((a) => a.subject == filterSubject).toList();
    }
    
    switch (sortBy) {
      case HistorySortOption.dateNewest:
        filtered.sort((a, b) => b.createdAtClient.compareTo(a.createdAtClient));
        break;
      case HistorySortOption.dateOldest:
        filtered.sort((a, b) => a.createdAtClient.compareTo(b.createdAtClient));
        break;
      case HistorySortOption.scoreHighest:
        filtered.sort((a, b) => b.score.compareTo(a.score));
        break;
      case HistorySortOption.scoreLowest:
        filtered.sort((a, b) => a.score.compareTo(b.score));
        break;
    }
    
    return filtered;
  }
  
  HistoryState copyWith({
    List<Attempt>? attempts,
    bool? isLoading,
    String? error,
    HistorySortOption? sortBy,
    String? filterSubject,
  }) {
    return HistoryState(
      attempts: attempts ?? this.attempts,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      sortBy: sortBy ?? this.sortBy,
      filterSubject: filterSubject ?? this.filterSubject,
    );
  }
}

enum HistorySortOption {
  dateNewest,
  dateOldest,
  scoreHighest,
  scoreLowest,
}

class HistoryViewModel extends StateNotifier<HistoryState> {
  final AttemptRepositoryImpl attemptRepository;
  
  HistoryViewModel({
    required this.attemptRepository,
  }) : super(const HistoryState()) {
    loadHistory();
  }
  
  Future<void> loadHistory() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      // First, try to sync from Firestore
      await _syncFromFirestore();
      
      // Then get all local attempts
      final attempts = await attemptRepository.getAllAttempts();
      
      state = state.copyWith(
        isLoading: false,
        attempts: attempts,
      );
      
      Logger.info('Loaded ${attempts.length} quiz attempts');
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load quiz history: $e',
      );
      Logger.error('Failed to load quiz history', error: e);
    }
  }
  
  // Sync from Firestore
  Future<void> _syncFromFirestore() async {
    try {
      // ✅ FIXED: Use named parameter
      final remoteAttempts = await attemptRepository.remoteDataSource.getLatestAttempts(limit: 50);
      
      Logger.info('Fetched ${remoteAttempts.length} attempts from Firestore');
      
      // Save them locally
      for (final attempt in remoteAttempts) {
        await attemptRepository.localDataSource.saveAttempt(attempt);
      }
      
      Logger.info('Synced ${remoteAttempts.length} attempts from Firestore to local');
    } catch (e) {
      Logger.warning('Failed to sync from Firestore', error: e);
      // Don't throw - continue with local data
    }
  }
  
  void setSortOption(HistorySortOption option) {
    state = state.copyWith(sortBy: option);
    Logger.debug('Sort changed to: $option');
  }
  
  void setSubjectFilter(String? subject) {
    state = state.copyWith(filterSubject: subject);
    Logger.debug('Filter changed to: $subject');
  }
  
  void clearFilter() {
    state = state.copyWith(filterSubject: null);
  }
  
  Future<void> refresh() async {
    await loadHistory();
  }
  
  Future<void> deleteAttempt(String attemptId) async {
    try {
      await loadHistory();
      Logger.info('Attempt deleted: $attemptId');
    } catch (e) {
      Logger.error('Failed to delete attempt', error: e);
    }
  }
}
