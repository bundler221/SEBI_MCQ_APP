enum SyncStatus {
  idle,
  syncing,
  success,
  failure,
}

class SyncResult {
  final SyncStatus status;
  final String? message;
  final int itemsSynced;
  
  const SyncResult({
    required this.status,
    this.message,
    this.itemsSynced = 0,
  });
}
