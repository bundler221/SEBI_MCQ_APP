import '../../services/sync/sync_manager.dart';
import '../../data/repositories/attempt_repository_impl.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../core/utils/logger.dart';

class SyncPendingData {
  final SyncManager syncManager;
  final AttemptRepositoryImpl attemptRepository;
  final UserRepositoryImpl userRepository;
  
  SyncPendingData({
    required this.syncManager,
    required this.attemptRepository,
    required this.userRepository,
  });
  
  Future<void> call() async {
    Logger.info('Starting comprehensive sync...');
    
    try {
      // Sync attempts
      await attemptRepository.syncPendingAttempts();
      
      // Sync general queue (AI requests, etc.)
      await syncManager.syncAll();
      
      Logger.info('Sync completed successfully');
    } catch (e) {
      Logger.error('Sync failed', error: e);
    }
  }
  
  int get pendingCount => syncManager.pendingItemsCount;
}
