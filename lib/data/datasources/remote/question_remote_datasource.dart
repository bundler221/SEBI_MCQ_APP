import '../../../core/network/firestore_service.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/utils/logger.dart';
import '../../models/question_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract class QuestionRemoteDataSource {
  Future<List<QuestionModel>> getQuestionsBySubject(String subject, {int limit = 10});
  Future<List<QuestionModel>> getQuestionsByTopic(String subject, String topic, {int limit = 10});
  Future<List<QuestionModel>> getDailyQuiz();
}

class QuestionRemoteDataSourceImpl implements QuestionRemoteDataSource {
  final FirestoreService _firestore;
  
  QuestionRemoteDataSourceImpl({FirestoreService? firestore})
      : _firestore = firestore ?? FirestoreService();
  
  @override
  Future<List<QuestionModel>> getQuestionsBySubject(String subject, {int limit = 10}) async {
    try {
      final data = await _firestore.getCollection(
        'questions',
        queryBuilder: (query) => query
            .where('tags.subject', isEqualTo: subject)
            .limit(limit),
      );
      
      return data.map((json) => QuestionModel.fromJson(json)).toList();
    } catch (e) {
      Logger.error('Failed to get questions by subject', error: e);
      throw ServerException('Failed to fetch questions: $e');
    }
  }
  
  @override
  Future<List<QuestionModel>> getQuestionsByTopic(
    String subject,
    String topic, {
    int limit = 10,
  }) async {
    try {
      final data = await _firestore.getCollection(
        'questions',
        queryBuilder: (query) => query
            .where('tags.subject', isEqualTo: subject)
            .where('tags.topic', isEqualTo: topic)
            .limit(limit),
      );
      
      return data.map((json) => QuestionModel.fromJson(json)).toList();
    } catch (e) {
      Logger.error('Failed to get questions by topic', error: e);
      throw ServerException('Failed to fetch questions: $e');
    }
  }
  
  @override
  Future<List<QuestionModel>> getDailyQuiz() async {
    try {
      final today = DateTime.now();
      final dateKey = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      
      final data = await _firestore.getDocument('dailyQuiz/$dateKey');
      
      if (data == null || data['questions'] == null) {
        Logger.warning('No daily quiz found for $dateKey');
        return [];
      }
      
      final questionIds = List<String>.from(data['questions']);
      
      // Fetch questions by IDs
      final questions = <QuestionModel>[];
      for (final id in questionIds) {
        try {
          final questionData = await _firestore.getDocument('questions/$id');
          if (questionData != null) {
            questions.add(QuestionModel.fromJson(questionData));
          }
        } catch (e) {
          Logger.warning('Failed to fetch question $id', error: e);
        }
      }
      
      return questions;
    } catch (e) {
      Logger.error('Failed to get daily quiz', error: e);
      throw ServerException('Failed to fetch daily quiz: $e');
    }
  }
}
