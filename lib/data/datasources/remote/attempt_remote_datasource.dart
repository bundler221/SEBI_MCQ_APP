import '../../../core/network/firestore_service.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/utils/logger.dart';
import '../../../services/auth/auth_service.dart';
import '../../models/attempt_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract class AttemptRemoteDataSource {
  Future<void> syncAttempt(AttemptModel attempt);
  Future<List<AttemptModel>> getLatestAttempts({int limit = 10});
}

class AttemptRemoteDataSourceImpl implements AttemptRemoteDataSource {
  final FirestoreService firestore;
  final AuthService auth;
  
  AttemptRemoteDataSourceImpl({
    FirestoreService? firestore,
    AuthService? auth,
  })  : firestore = firestore ?? FirestoreService(),
        auth = auth ?? AuthService();
  
  @override
  Future<void> syncAttempt(AttemptModel attempt) async {
    try {
      final uid = auth.currentUserId;
      if (uid == null) {
        throw ServerException('User not authenticated');
      }
      
      await firestore.setDocument(
        'attempts/$uid/userAttempts/${attempt.clientAttemptId}',
        attempt.toJson(),
      );
      
      Logger.info('Attempt synced to Firestore: ${attempt.clientAttemptId}');
    } catch (e) {
      Logger.error('Failed to sync attempt', error: e);
      throw ServerException('Failed to sync attempt: $e');
    }
  }
  
  @override
  Future<List<AttemptModel>> getLatestAttempts({int limit = 10}) async {
    try {
      final uid = auth.currentUserId;
      if (uid == null) {
        throw ServerException('User not authenticated');
      }
      
      final data = await firestore.getCollection(
        'attempts/$uid/userAttempts',
        queryBuilder: (query) => query
            .orderBy('createdAtClient', descending: true)
            .limit(limit),
      );
      
      // ✅ Parse with fallback for missing status
      return data.map((json) {
        // Add default status if missing
        if (!json.containsKey('status')) {
          json['status'] = 'synced';  // Data from Firestore is already synced
        }
        return AttemptModel.fromJson(json);
      }).toList();
    } catch (e) {
      Logger.error('Failed to get latest attempts', error: e);
      throw ServerException('Failed to fetch attempts: $e');
    }
  }
}
