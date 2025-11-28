import 'package:hive/hive.dart';
import '../../../core/utils/logger.dart';
import '../../models/attempt_model.dart';

abstract class AttemptLocalDataSource {
  Future<void> saveAttempt(AttemptModel attempt);
  Future<List<AttemptModel>> getAllAttempts();
  Future<AttemptModel?> getAttemptById(String id);  // ✅ Add this
  Future<List<AttemptModel>> getPendingAttempts();
  Future<void> markAttemptSynced(String clientAttemptId);
}

class AttemptLocalDataSourceImpl implements AttemptLocalDataSource {
  final Box<AttemptModel> _attemptsBox = Hive.box<AttemptModel>('attempts_box');
  
  @override
  Future<void> saveAttempt(AttemptModel attempt) async {
    try {
      await _attemptsBox.put(attempt.clientAttemptId, attempt);
      Logger.info('Attempt saved to local storage: ${attempt.clientAttemptId}');
    } catch (e) {
      Logger.error('Failed to save attempt locally', error: e);
      rethrow;
    }
  }
  
  @override
  Future<List<AttemptModel>> getAllAttempts() async {
    try {
      return _attemptsBox.values.toList();
    } catch (e) {
      Logger.error('Failed to get all attempts', error: e);
      return [];
    }
  }
  
  @override
  Future<AttemptModel?> getAttemptById(String id) async {
    try {
      return _attemptsBox.get(id);
    } catch (e) {
      Logger.error('Failed to get attempt by ID', error: e);
      return null;
    }
  }
  
  @override
  Future<List<AttemptModel>> getPendingAttempts() async {
    try {
      return _attemptsBox.values
          .where((attempt) => attempt.status == 'pending')
          .toList();
    } catch (e) {
      Logger.error('Failed to get pending attempts', error: e);
      return [];
    }
  }
  
  @override
  Future<void> markAttemptSynced(String clientAttemptId) async {
    try {
      final attempt = _attemptsBox.get(clientAttemptId);
      
      if (attempt == null) {
        Logger.warning('Attempt not found: $clientAttemptId');
        return;
      }
      
      // Create new model with synced status
      final syncedAttempt = AttemptModel(
        clientAttemptId: attempt.clientAttemptId,
        questionResults: attempt.questionResults,
        score: attempt.score,
        createdAtClient: attempt.createdAtClient,
        status: 'synced',  // Update status
        subject: attempt.subject,
      );
      
      await _attemptsBox.put(clientAttemptId, syncedAttempt);
      Logger.info('Attempt marked as synced: $clientAttemptId');
    } catch (e) {
      Logger.error('Failed to mark attempt as synced', error: e);
      rethrow;
    }
  }
}
