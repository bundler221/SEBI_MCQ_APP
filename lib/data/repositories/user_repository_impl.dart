import '../../domain/entities/user.dart';
import '../../domain/repos/user_repository.dart';
import '../../core/network/network_info.dart';
import '../../core/utils/logger.dart';
import '../datasources/local/user_local_datasource.dart';
import '../datasources/remote/user_remote_datasource.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final UserLocalDataSource localDataSource;
  final UserRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;
  
  UserRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.networkInfo,
  });
  
  @override
  Future<User> getCurrentUser() async {
    try {
      // Always try local first (offline-first)
      return await localDataSource.getCurrentUser();
    } catch (e) {
      Logger.error('Failed to get current user from local', error: e);
      rethrow;
    }
  }
  
  @override
  Future<void> updateUser(User user) async {
    final model = UserModel.fromEntity(user);
    
    // Save locally first
    await localDataSource.updateUser(model);
    
    // Sync to remote if online
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.updateUser(model);
        Logger.info('User synced to Firestore');
      } catch (e) {
        Logger.warning('Failed to sync user to Firestore, will retry later', error: e);
        // Don't throw - local save succeeded
      }
    }
  }
  
  Future<void> syncUserFromRemote(String uid) async {
    try {
      if (!await networkInfo.isConnected) {
        Logger.warning('No connection - skipping user sync');
        return;
      }
      
      final remoteUser = await remoteDataSource.getUser(uid);
      await localDataSource.updateUser(remoteUser);
      Logger.info('User synced from Firestore to local');
    } catch (e) {
      Logger.error('Failed to sync user from remote', error: e);
      // Don't throw - just log
    }
  }
  
  Future<void> createUserIfNotExists(User user) async {
    final model = UserModel.fromEntity(user);
    
    // Save locally
    await localDataSource.updateUser(model);
    
    // Create in Firestore if online
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.createUser(model);
        Logger.info('User created in Firestore');
      } catch (e) {
        Logger.warning('Failed to create user in Firestore', error: e);
      }
    }
  }
  
  @override
  Future<void> incrementAIUsage() async {
    final currentUser = await getCurrentUser();
    final updatedUser = currentUser.copyWith(
      aiUsedToday: currentUser.aiUsedToday + 1,
    );
    await updateUser(updatedUser);
  }
  
  @override
  Future<void> updateWeakTopics(Map<String, int> weakTopics) async {
    final currentUser = await getCurrentUser();
    final updatedUser = currentUser.copyWith(weakTopics: weakTopics);
    await updateUser(updatedUser);
  }
  
  @override
  Future<void> incrementQuizCount() async {
    final currentUser = await getCurrentUser();
    final updatedUser = currentUser.copyWith(
      quizzesTaken: currentUser.quizzesTaken + 1,
    );
    await updateUser(updatedUser);
  }
}
