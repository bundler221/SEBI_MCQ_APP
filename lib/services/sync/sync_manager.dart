import '../../core/network/network_info.dart';
import '../../core/utils/logger.dart';
import '../../core/constants/app_constants.dart';
import '../connectivity/connectivity_service.dart';
import '../../data/repositories/attempt_repository_impl.dart';
import 'sync_queue.dart';
import 'sync_status.dart';
import 'queued_item.dart';

class SyncManager {
  final SyncQueue _syncQueue = SyncQueue();
  final NetworkInfo _networkInfo;
  AttemptRepositoryImpl? _attemptRepository;
  
  SyncManager({
    NetworkInfo? networkInfo,
    AttemptRepositoryImpl? attemptRepository,
  }) : _networkInfo = networkInfo ?? ConnectivityService(),
       _attemptRepository = attemptRepository;
  
  void setAttemptRepository(AttemptRepositoryImpl repository) {
    _attemptRepository = repository;
  }
  
  Future<SyncResult> syncAll() async {
    if (!await _networkInfo.isConnected) {
      Logger.log('No internet connection, skipping sync', tag: 'SYNC');
      return const SyncResult(
        status: SyncStatus.failure,
        message: 'No internet connection',
      );
    }
    
    try {
      Logger.log('Starting sync...', tag: 'SYNC');
      
      int synced = 0;
      
      // Sync attempts if repository is available
      if (_attemptRepository != null) {
        try {
          await _attemptRepository!.syncPendingAttempts();
          synced += 1;
        } catch (e) {
          Logger.error('Failed to sync attempts', error: e, tag: 'SYNC');
        }
      }
      
      // Sync queue items
      final pendingItems = _syncQueue.getPendingItems();
      
      for (var item in pendingItems) {
        try {
          await _syncItem(item);
          await _syncQueue.removeItem(item.id);
          synced++;
        } catch (e) {
          Logger.error('Failed to sync item ${item.id}', error: e, tag: 'SYNC');
          await _syncQueue.incrementRetryCount(item.id);
          
          if (item.retryCount >= AppConstants.maxRetryAttempts) {
            await _syncQueue.removeItem(item.id);
            Logger.log('Removed item ${item.id} after max retries', tag: 'SYNC');
          }
        }
      }
      
      Logger.log('Sync completed. Items synced: $synced', tag: 'SYNC');
      
      return SyncResult(
        status: SyncStatus.success,
        message: 'Synced $synced items',
        itemsSynced: synced,
      );
    } catch (e) {
      Logger.error('Sync failed', error: e, tag: 'SYNC');
      return SyncResult(
        status: SyncStatus.failure,
        message: e.toString(),
      );
    }
  }
  
  Future<void> _syncItem(QueuedItem item) async {
    Logger.log('Syncing item: ${item.type}', tag: 'SYNC');
    
    switch (item.type) {
      case 'ai_explanation':
        // Handle AI explanation sync when backend is ready
        break;
      case 'purchase':
        // Handle purchase sync
        break;
      default:
        Logger.warning('Unknown sync item type: ${item.type}');
    }
    
    await Future.delayed(const Duration(milliseconds: 100));
  }
  
  Future<void> queueAttempt(Map<String, dynamic> attemptData) async {
    await _syncQueue.enqueue(
      type: 'attempt',
      data: attemptData,
    );
  }
  
  Future<void> queueAIExplanation(String questionId) async {
    await _syncQueue.enqueue(
      type: 'ai_explanation',
      data: {'questionId': questionId},
    );
  }
  
  int get pendingItemsCount => _syncQueue.pendingCount;
}
