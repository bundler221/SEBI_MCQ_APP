import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/attempt.dart';
import '../../domain/repos/attempt_repository.dart';
import '../datasources/local/attempt_local_datasource.dart';
import '../datasources/remote/attempt_remote_datasource.dart';
import '../models/attempt_model.dart';

class AttemptRepositoryImpl implements AttemptRepository {
  final AttemptLocalDataSource localDataSource;
  final AttemptRemoteDataSource remoteDataSource;
  final Connectivity connectivity;
  
  AttemptRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.connectivity,
  });
  
  @override
  Future<void> saveAttempt(Attempt attempt) async {
    final model = AttemptModel.fromEntity(attempt);
    
    // Always save locally first
    await localDataSource.saveAttempt(model);
    Logger.info('Attempt saved locally: ${attempt.clientAttemptId}');
    
    // Try to sync immediately if online
    final connectivityResult = await connectivity.checkConnectivity();
    if (connectivityResult != ConnectivityResult.none) {
      try {
        await remoteDataSource.syncAttempt(model);
        
        // Mark as synced in local database
        await localDataSource.markAttemptSynced(attempt.clientAttemptId);
        Logger.info('Attempt synced immediately: ${attempt.clientAttemptId}');
      } catch (e) {
        Logger.warning('Failed to sync immediately, will retry later', error: e);
      }
    }
  }
  
  @override
  Future<List<Attempt>> getAllAttempts() async {
    try {
      final models = await localDataSource.getAllAttempts();
      return models.map((m) => m as Attempt).toList();
    } catch (e) {
      Logger.error('Failed to get all attempts', error: e);
      return [];
    }
  }
  
  @override
  Future<Attempt?> getAttemptById(String id) async {
    try {
      final model = await localDataSource.getAttemptById(id);
      return model;
    } catch (e) {
      Logger.error('Failed to get attempt by ID', error: e);
      return null;
    }
  }
  
  @override
  Future<List<Attempt>> getPendingAttempts() async {
    try {
      final models = await localDataSource.getPendingAttempts();
      return models.map((m) => m as Attempt).toList();
    } catch (e) {
      Logger.error('Failed to get pending attempts', error: e);
      return [];
    }
  }
  
  @override
  Future<void> markAttemptSynced(String attemptId) async {
    try {
      await localDataSource.markAttemptSynced(attemptId);
      Logger.info('Marked attempt as synced: $attemptId');
    } catch (e) {
      Logger.error('Failed to mark attempt as synced', error: e);
      rethrow;
    }
  }
  
  @override
  Future<void> syncPendingAttempts() async {
    try {
      final pendingAttempts = await localDataSource.getPendingAttempts();
      
      if (pendingAttempts.isEmpty) {
        Logger.info('No pending attempts to sync');
        return;
      }
      
      Logger.info('Syncing ${pendingAttempts.length} pending attempts...');
      
      for (final attempt in pendingAttempts) {
        try {
          await remoteDataSource.syncAttempt(attempt);
          
          // Mark as synced after successful upload
          await localDataSource.markAttemptSynced(attempt.clientAttemptId);
          Logger.info('Synced attempt: ${attempt.clientAttemptId}');
        } catch (e) {
          Logger.error('Failed to sync attempt: ${attempt.clientAttemptId}', error: e);
          // Continue with next attempt
        }
      }
      
      Logger.info('Sync completed');
    } catch (e) {
      Logger.error('Failed to sync pending attempts', error: e);
    }
  }
}
