import 'package:hive/hive.dart';
import '../../../core/constants/hive_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/utils/logger.dart';
import '../../models/user_model.dart';

abstract class UserLocalDataSource {
  Future<UserModel> getCurrentUser();
  Future<void> updateUser(UserModel user);
}

class UserLocalDataSourceImpl implements UserLocalDataSource {
  final Box<UserModel> _box;
  
  UserLocalDataSourceImpl()
      : _box = Hive.box<UserModel>(HiveConstants.userBox);
  
  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final user = _box.get('current_user');
      if (user == null) {
        Logger.warning('No user found, returning guest');
        return UserModel.guest();
      }
      return user;
    } catch (e) {
      Logger.error('Failed to get current user', error: e);
      throw CacheException('Failed to get current user: $e');
    }
  }
  
  @override
  Future<void> updateUser(UserModel user) async {
    try {
      await _box.put('current_user', user);
      Logger.info('Updated user: ${user.uid}');
    } catch (e) {
      Logger.error('Failed to update user', error: e);
      throw CacheException('Failed to update user: $e');
    }
  }
}
