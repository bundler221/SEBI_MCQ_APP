import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import '../core/network/network_info.dart';
import '../core/network/firestore_service.dart';
import '../data/datasources/local/question_local_datasource.dart';
import '../data/datasources/local/attempt_local_datasource.dart';
import '../data/datasources/local/user_local_datasource.dart';
import '../data/datasources/remote/question_remote_datasource.dart';
import '../data/datasources/remote/attempt_remote_datasource.dart';
import '../data/datasources/remote/user_remote_datasource.dart';
import '../data/datasources/remote/ai_remote_datasource.dart';
import '../data/repositories/question_repository_impl.dart';
import '../data/repositories/attempt_repository_impl.dart';
import '../data/repositories/user_repository_impl.dart';
import '../domain/repos/question_repository.dart';
import '../domain/repos/attempt_repository.dart';
import '../domain/repos/user_repository.dart';
import '../domain/usecases/get_questions.dart';
import '../domain/usecases/submit_attempt.dart';
import '../domain/usecases/sync_pending_data.dart';
import '../domain/usecases/get_weak_topics.dart';
import '../services/sync/sync_manager.dart';
import '../services/auth/auth_service.dart';
import '../services/connectivity/connectivity_service.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/quiz_viewmodel.dart';
import 'viewmodels/results_viewmodel.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/history_viewmodel.dart';

// ============ CORE PROVIDERS ============

final connectivityProvider = Provider<Connectivity>((ref) => Connectivity());

final networkInfoProvider = Provider<NetworkInfo>((ref) {
  return ConnectivityService(connectivity: ref.watch(connectivityProvider));
});

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

// ============ AUTH PROVIDERS ============

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final firebaseAuthStateProvider = StreamProvider<auth.User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// ============ DATA SOURCE PROVIDERS - LOCAL ============

final questionLocalDataSourceProvider = Provider<QuestionLocalDataSource>((ref) {
  return QuestionLocalDataSourceImpl();
});

final attemptLocalDataSourceProvider = Provider<AttemptLocalDataSource>((ref) {
  return AttemptLocalDataSourceImpl();
});

final userLocalDataSourceProvider = Provider<UserLocalDataSource>((ref) {
  return UserLocalDataSourceImpl();
});

// ============ DATA SOURCE PROVIDERS - REMOTE ============

final questionRemoteDataSourceProvider = Provider<QuestionRemoteDataSource>((ref) {
  return QuestionRemoteDataSourceImpl(
    firestore: ref.watch(firestoreServiceProvider),
  );
});

final attemptRemoteDataSourceProvider = Provider<AttemptRemoteDataSource>((ref) {
  return AttemptRemoteDataSourceImpl(
    firestore: ref.watch(firestoreServiceProvider),
    auth: ref.watch(authServiceProvider),
  );
});

final userRemoteDataSourceProvider = Provider<UserRemoteDataSource>((ref) {
  return UserRemoteDataSourceImpl(
    firestore: ref.watch(firestoreServiceProvider),
  );
});

final aiRemoteDataSourceProvider = Provider<AIRemoteDataSource>((ref) {
  return AIRemoteDataSourceImpl(
    firestore: ref.watch(firestoreServiceProvider),
    auth: ref.watch(authServiceProvider),
  );
});

// ============ REPOSITORY PROVIDERS ============

final questionRepositoryProvider = Provider<QuestionRepositoryImpl>((ref) {
  return QuestionRepositoryImpl(
    localDataSource: ref.watch(questionLocalDataSourceProvider),
    remoteDataSource: ref.watch(questionRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final attemptRepositoryProvider = Provider<AttemptRepositoryImpl>((ref) {
  return AttemptRepositoryImpl(
    localDataSource: ref.watch(attemptLocalDataSourceProvider),
    remoteDataSource: ref.watch(attemptRemoteDataSourceProvider),
    connectivity: Connectivity(),
  );
});

final userRepositoryProvider = Provider<UserRepositoryImpl>((ref) {
  return UserRepositoryImpl(
    localDataSource: ref.watch(userLocalDataSourceProvider),
    remoteDataSource: ref.watch(userRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

// ============ USE CASE PROVIDERS ============

final getQuestionsProvider = Provider<GetQuestions>((ref) {
  return GetQuestions(ref.watch(questionRepositoryProvider));
});

final submitAttemptProvider = Provider<SubmitAttempt>((ref) {
  return SubmitAttempt(
    attemptRepository: ref.watch(attemptRepositoryProvider),
    userRepository: ref.watch(userRepositoryProvider),
  );
});

final syncManagerProvider = Provider<SyncManager>((ref) {
  return SyncManager(networkInfo: ref.watch(networkInfoProvider));
});

final syncPendingDataProvider = Provider<SyncPendingData>((ref) {
  return SyncPendingData(
    syncManager: ref.watch(syncManagerProvider),
    attemptRepository: ref.watch(attemptRepositoryProvider),
    userRepository: ref.watch(userRepositoryProvider),
  );
});

final getWeakTopicsProvider = Provider<GetWeakTopics>((ref) {
  return GetWeakTopics(
    userRepository: ref.watch(userRepositoryProvider),
    attemptRepository: ref.watch(attemptRepositoryProvider),
  );
});

// ============ VIEW MODEL PROVIDERS ============

final homeViewModelProvider = StateNotifierProvider<HomeViewModel, HomeState>((ref) {
  return HomeViewModel(
    userRepository: ref.watch(userRepositoryProvider),
    questionRepository: ref.watch(questionRepositoryProvider),
  );
});

final quizViewModelProvider = StateNotifierProvider<QuizViewModel, QuizState>((ref) {
  return QuizViewModel(
    getQuestions: ref.watch(getQuestionsProvider),
    submitAttempt: ref.watch(submitAttemptProvider),
    questionRepository: ref.watch(questionRepositoryProvider),
  );
});

final resultsViewModelProvider = StateNotifierProvider<ResultsViewModel, ResultsState>((ref) {
  return ResultsViewModel(
    attemptRepository: ref.watch(attemptRepositoryProvider),
  );
});

final authViewModelProvider = StateNotifierProvider<AuthViewModel, AuthState>((ref) {
  return AuthViewModel(
    authService: ref.watch(authServiceProvider),
    userRepository: ref.watch(userRepositoryProvider),
  );
});

final historyViewModelProvider = StateNotifierProvider<HistoryViewModel, HistoryState>((ref) {
  return HistoryViewModel(
    attemptRepository: ref.watch(attemptRepositoryProvider),
  );
});
