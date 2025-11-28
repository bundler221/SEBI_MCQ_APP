import '../entities/user.dart';
import '../repos/user_repository.dart';
import '../repos/attempt_repository.dart';

class GetWeakTopics {
  final UserRepository userRepository;
  final AttemptRepository attemptRepository;
  
  GetWeakTopics({
    required this.userRepository,
    required this.attemptRepository,
  });
  
  Future<Map<String, WeakTopicData>> call() async {
    final user = await userRepository.getCurrentUser();
    final attempts = await attemptRepository.getAllAttempts();
    
    final topicStats = <String, WeakTopicData>{};
    
    for (final attempt in attempts) {
      for (final result in attempt.questionResults) {
        if (result.topic != null) {
          final topic = result.topic!;
          
          if (!topicStats.containsKey(topic)) {
            topicStats[topic] = WeakTopicData(
              topic: topic,
              totalAttempted: 0,
              incorrectCount: 0,
            );
          }
          
          topicStats[topic] = topicStats[topic]!.copyWith(
            totalAttempted: topicStats[topic]!.totalAttempted + 1,
            incorrectCount: topicStats[topic]!.incorrectCount + (result.isCorrect ? 0 : 1),
          );
        }
      }
    }
    
    return topicStats;
  }
}

class WeakTopicData {
  final String topic;
  final int totalAttempted;
  final int incorrectCount;
  
  const WeakTopicData({
    required this.topic,
    required this.totalAttempted,
    required this.incorrectCount,
  });
  
  int get correctCount => totalAttempted - incorrectCount;
  double get accuracy => totalAttempted > 0 ? (correctCount / totalAttempted) * 100 : 0;
  bool get isWeak => accuracy < 60.0 && totalAttempted >= 3;
  
  WeakTopicData copyWith({
    String? topic,
    int? totalAttempted,
    int? incorrectCount,
  }) {
    return WeakTopicData(
      topic: topic ?? this.topic,
      totalAttempted: totalAttempted ?? this.totalAttempted,
      incorrectCount: incorrectCount ?? this.incorrectCount,
    );
  }
}
