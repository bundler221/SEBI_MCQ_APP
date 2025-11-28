import '../../../core/network/firestore_service.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/utils/logger.dart';
import '../../../services/auth/auth_service.dart';

abstract class AIRemoteDataSource {
  Future<void> saveAIRequest(String clientRequestId, String questionId);
  Future<void> updateAIResponse(String clientRequestId, String explanation);
  Future<List<Map<String, dynamic>>> getAIHistoryForQuestion(String questionId);
}

class AIRemoteDataSourceImpl implements AIRemoteDataSource {
  final FirestoreService _firestore;
  final AuthService _auth;
  
  AIRemoteDataSourceImpl({
    FirestoreService? firestore,
    AuthService? auth,
  })  : _firestore = firestore ?? FirestoreService(),
        _auth = auth ?? AuthService();
  
  @override
  Future<void> saveAIRequest(String clientRequestId, String questionId) async {
    try {
      final uid = _auth.currentUserId;
      if (uid == null) {
        throw ServerException('User not authenticated');
      }
      
      await _firestore.setDocument(
        'aiHistory/$uid/requests/$clientRequestId',
        {
          'questionId': questionId,
          'requestedAt': DateTime.now().toIso8601String(),
          'status': 'pending',
        },
      );
      
      Logger.info('AI request saved: $clientRequestId');
    } catch (e) {
      Logger.error('Failed to save AI request', error: e);
      throw ServerException('Failed to save AI request: $e');
    }
  }
  
  @override
  Future<void> updateAIResponse(String clientRequestId, String explanation) async {
    try {
      final uid = _auth.currentUserId;
      if (uid == null) {
        throw ServerException('User not authenticated');
      }
      
      await _firestore.updateDocument(
        'aiHistory/$uid/requests/$clientRequestId',
        {
          'explanation': explanation,
          'respondedAt': DateTime.now().toIso8601String(),
          'status': 'completed',
        },
      );
      
      Logger.info('AI response updated: $clientRequestId');
    } catch (e) {
      Logger.error('Failed to update AI response', error: e);
      throw ServerException('Failed to update AI response: $e');
    }
  }
  
  @override
  Future<List<Map<String, dynamic>>> getAIHistoryForQuestion(String questionId) async {
    try {
      final uid = _auth.currentUserId;
      if (uid == null) {
        throw ServerException('User not authenticated');
      }
      
      final data = await _firestore.getCollection(
        'aiHistory/$uid/requests',
        queryBuilder: (query) => query
            .where('questionId', isEqualTo: questionId)
            .orderBy('requestedAt', descending: true),
      );
      
      return data;
    } catch (e) {
      Logger.error('Failed to get AI history', error: e);
      throw ServerException('Failed to fetch AI history: $e');
    }
  }
}
