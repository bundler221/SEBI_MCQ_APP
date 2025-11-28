import '../entities/attempt.dart';

abstract class AttemptRepository {
  Future<void> saveAttempt(Attempt attempt);
  Future<List<Attempt>> getAllAttempts();
  Future<Attempt?> getAttemptById(String id);
  Future<List<Attempt>> getPendingAttempts();
  Future<void> markAttemptSynced(String attemptId);
  Future<void> syncPendingAttempts();  // ✅ Add this method
}
