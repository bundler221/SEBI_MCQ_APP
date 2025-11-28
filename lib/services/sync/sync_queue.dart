import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/hive_constants.dart';
import '../../core/utils/logger.dart';
import 'queued_item.dart';

class SyncQueue {
  final Box<QueuedItem> _box;
  final _uuid = const Uuid();
  
  SyncQueue() : _box = Hive.box<QueuedItem>(HiveConstants.syncQueueBox);
  
  Future<void> enqueue({
    required String type,
    required Map<String, dynamic> data,
  }) async {
    final item = QueuedItem(
      id: _uuid.v4(),
      type: type,
      data: data,
      createdAt: DateTime.now(),
    );
    
    await _box.put(item.id, item);
    Logger.info('Enqueued item: ${item.type} (${item.id})');
  }
  
  List<QueuedItem> getPendingItems({String? type}) {
    if (type != null) {
      return _box.values.where((item) => item.type == type).toList();
    }
    return _box.values.toList();
  }
  
  Future<void> removeItem(String id) async {
    await _box.delete(id);
    Logger.debug('Removed queue item: $id');
  }
  
  Future<void> incrementRetryCount(String id) async {
    final item = _box.get(id);
    if (item != null) {
      await _box.put(id, item.copyWith(retryCount: item.retryCount + 1));
      Logger.debug('Incremented retry count for $id: ${item.retryCount + 1}');
    }
  }
  
  int get pendingCount => _box.length;
  
  Future<void> clear() async {
    await _box.clear();
    Logger.warning('Cleared all sync queue items');
  }
}
