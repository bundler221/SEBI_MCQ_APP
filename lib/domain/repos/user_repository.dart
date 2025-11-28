import '../entities/user.dart';

abstract class UserRepository {
  Future<User> getCurrentUser();
  Future<void> updateUser(User user);
  Future<void> incrementAIUsage();
  Future<void> updateWeakTopics(Map<String, int> weakTopics);
  Future<void> incrementQuizCount();
  Future<void> createUserIfNotExists(User user);  // ✅ Add this method
}
