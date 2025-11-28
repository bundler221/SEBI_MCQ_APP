import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:workmanager/workmanager.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/logger.dart';

class SyncJobScheduler {
  static const String _syncTaskId = 'com.sebi.mcq.sync';
  static const String _syncTaskName = 'background_sync';
  
  static void schedulePeriodicSync() {
    if (kIsWeb) {
      Logger.warning('WorkManager not supported on web, skipping background sync setup');
      return;
    }
    
    try {
      Workmanager().registerPeriodicTask(
        _syncTaskId,
        _syncTaskName,
        frequency: AppConstants.syncInterval,
        constraints: Constraints(
          networkType: NetworkType.connected,
        ),
        inputData: {
          'task': 'sync_all',
        },
      );
      Logger.info('Periodic sync scheduled');
    } catch (e) {
      Logger.error('Failed to schedule periodic sync', error: e);
    }
  }
  
  static void scheduleOneTimeSync({Duration delay = Duration.zero}) {
    if (kIsWeb) return;
    
    try {
      Workmanager().registerOneOffTask(
        '${_syncTaskId}_onetime',
        _syncTaskName,
        initialDelay: delay,
        constraints: Constraints(
          networkType: NetworkType.connected,
        ),
      );
      Logger.info('One-time sync scheduled');
    } catch (e) {
      Logger.error('Failed to schedule one-time sync', error: e);
    }
  }
  
  static void cancelAllSync() {
    if (kIsWeb) return;
    
    try {
      Workmanager().cancelAll();
      Logger.info('All sync jobs cancelled');
    } catch (e) {
      Logger.error('Failed to cancel sync jobs', error: e);
    }
  }
}
