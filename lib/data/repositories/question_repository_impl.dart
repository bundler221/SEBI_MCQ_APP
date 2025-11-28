import '../../domain/entities/question.dart';
import '../../domain/repos/question_repository.dart';
import '../../core/network/network_info.dart';
import '../../core/utils/logger.dart';
import '../datasources/local/question_local_datasource.dart';
import '../datasources/remote/question_remote_datasource.dart';
import '../models/question_model.dart';

class QuestionRepositoryImpl implements QuestionRepository {
  final QuestionLocalDataSource localDataSource;
  final QuestionRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;
  
  QuestionRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.networkInfo,
  });
  
  @override
  Future<List<Question>> getQuestions({
    String? difficulty,
    String? topic,
    String? subject,
  }) async {
    // Try remote first if online, then fallback to local
    if (await networkInfo.isConnected) {
      try {
        List<QuestionModel> remoteQuestions = [];
        
        if (subject != null) {
          remoteQuestions = await remoteDataSource.getQuestionsBySubject(subject);
        }
        
        if (remoteQuestions.isNotEmpty) {
          // Cache remotely fetched questions
          await localDataSource.cacheQuestions(remoteQuestions);
          Logger.info('Fetched ${remoteQuestions.length} questions from remote');
          return remoteQuestions;
        }
      } catch (e) {
        Logger.warning('Failed to fetch from remote, using local cache', error: e);
      }
    }
    
    // Fallback to local
    return await localDataSource.getQuestions(
      difficulty: difficulty,
      topic: topic,
      subject: subject,
    );
  }
  
  @override
  Future<Question> getQuestionById(String id) async {
    return await localDataSource.getQuestionById(id);
  }
  
  @override
  Future<void> cacheQuestions(List<Question> questions) async {
    final models = questions.map((q) => QuestionModel.fromEntity(q)).toList();
    await localDataSource.cacheQuestions(models);
  }
  
  @override
  Future<List<Question>> getLocalQuestions() async {
    return await localDataSource.getQuestions();
  }
  
  @override
  Future<List<Question>> getQuestionsBySubject(String subject, {int limit = 10}) async {
    // Try remote first
    if (await networkInfo.isConnected) {
      try {
        final remoteQuestions = await remoteDataSource.getQuestionsBySubject(
          subject,
          limit: limit,
        );
        
        if (remoteQuestions.isNotEmpty) {
          await localDataSource.cacheQuestions(remoteQuestions);
          return remoteQuestions;
        }
      } catch (e) {
        Logger.warning('Failed to fetch from remote, using local', error: e);
      }
    }
    
    // Fallback to local
    return await localDataSource.getQuestionsBySubject(subject, limit: limit);
  }
  
  Future<List<Question>> getDailyQuiz() async {
    if (!await networkInfo.isConnected) {
      Logger.warning('No connection for daily quiz');
      return [];
    }
    
    try {
      final questions = await remoteDataSource.getDailyQuiz();
      if (questions.isNotEmpty) {
        await localDataSource.cacheQuestions(questions);
      }
      return questions;
    } catch (e) {
      Logger.error('Failed to get daily quiz', error: e);
      return [];
    }
  }
}
