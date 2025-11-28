import '../../../core/network/firestore_service.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/utils/logger.dart';
import '../../models/user_model.dart';

abstract class UserRemoteDataSource {
  Future<UserModel> getUser(String uid);
  Future<void> createUser(UserModel user);
  Future<void> updateUser(UserModel user);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final FirestoreService _firestore;
  
  UserRemoteDataSourceImpl({FirestoreService? firestore})
      : _firestore = firestore ?? FirestoreService();
  
  @override
  Future<UserModel> getUser(String uid) async {
    try {
      final data = await _firestore.getDocument('users/$uid');
      
      if (data == null) {
        throw ServerException('User not found: $uid');
      }
      
      return UserModel.fromJson(data);
    } catch (e) {
      Logger.error('Failed to get user from Firestore', error: e);
      throw ServerException('Failed to fetch user: $e');
    }
  }
  
  @override
  Future<void> createUser(UserModel user) async {
    try {
      await _firestore.setDocument(
        'users/${user.uid}',
        user.toJson(),
      );
      Logger.info('User created in Firestore: ${user.uid}');
    } catch (e) {
      Logger.error('Failed to create user in Firestore', error: e);
      throw ServerException('Failed to create user: $e');
    }
  }
  
  @override
  Future<void> updateUser(UserModel user) async {
    try {
      await _firestore.setDocument(
        'users/${user.uid}',
        user.toJson(),
        merge: true,
      );
      Logger.info('User updated in Firestore: ${user.uid}');
    } catch (e) {
      Logger.error('Failed to update user in Firestore', error: e);
      throw ServerException('Failed to update user: $e');
    }
  }
}
