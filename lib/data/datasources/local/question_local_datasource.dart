import 'package:hive/hive.dart';
import '../../../core/utils/logger.dart';
import '../../models/question_model.dart';

abstract class QuestionLocalDataSource {
  Future<List<QuestionModel>> getQuestions({
    String? difficulty,
    String? topic,
    String? subject,
  });
  Future<QuestionModel> getQuestionById(String id);
  Future<void> cacheQuestions(List<QuestionModel> questions);
  Future<List<QuestionModel>> getQuestionsBySubject(String subject, {int limit = 10});
}

class QuestionLocalDataSourceImpl implements QuestionLocalDataSource {
  final Box<QuestionModel> _questionsBox = Hive.box<QuestionModel>('questions_box');
  
  // ✅ Helper function to normalize subject names
  String _normalizeSubject(String subject) {
    return subject
        .toLowerCase()
        .replaceAll(' ', '')
        .replaceAll('(', '')
        .replaceAll(')', '')
        .replaceAll('/', '')
        .replaceAll('&', '');
  }
  
  @override
  Future<List<QuestionModel>> getQuestions({
    String? difficulty,
    String? topic,
    String? subject,
  }) async {
    try {
      var questions = _questionsBox.values.toList();
      
      Logger.info('Total questions in box: ${questions.length}');
      
      // Filter by subject
      if (subject != null && subject.isNotEmpty) {
        final normalizedSearch = _normalizeSubject(subject);
        
        questions = questions.where((q) {
          final normalizedQSubject = _normalizeSubject(q.tagsModel.subject);
          
          Logger.debug('Comparing: "$normalizedQSubject" with "$normalizedSearch"');
          
          return normalizedQSubject.contains(normalizedSearch) || 
                 normalizedSearch.contains(normalizedQSubject);
        }).toList();
        
        Logger.info('After subject filter "$subject": ${questions.length} questions');
      }
      
      // Filter by difficulty
      if (difficulty != null && difficulty.isNotEmpty) {
        questions = questions.where((q) => 
          q.difficulty.toLowerCase() == difficulty.toLowerCase()
        ).toList();
        
        Logger.info('After difficulty filter: ${questions.length} questions');
      }
      
      // Filter by topic
      if (topic != null && topic.isNotEmpty) {
        questions = questions.where((q) => 
          q.tagsModel.topic.toLowerCase().contains(topic.toLowerCase())
        ).toList();
        
        Logger.info('After topic filter: ${questions.length} questions');
      }
      
      return questions;
    } catch (e) {
      Logger.error('Failed to get questions from local storage', error: e);
      return [];
    }
  }
  
  @override
  Future<List<QuestionModel>> getQuestionsBySubject(String subject, {int limit = 10}) async {
    try {
      Logger.info('Getting questions for subject: $subject');
      
      var questions = _questionsBox.values.toList();
      Logger.info('Total questions available: ${questions.length}');
      
      if (subject.isNotEmpty) {
        final normalizedSearch = _normalizeSubject(subject);
        
        questions = questions.where((q) {
          final normalizedQSubject = _normalizeSubject(q.tagsModel.subject);
          
          return normalizedQSubject.contains(normalizedSearch) || 
                 normalizedSearch.contains(normalizedQSubject);
        }).toList();
        
        Logger.info('Questions matching subject "$subject": ${questions.length}');
      }
      
      // Shuffle for randomness
      questions.shuffle();
      
      // Limit results
      if (questions.length > limit) {
        questions = questions.sublist(0, limit);
      }
      
      Logger.info('Returning ${questions.length} questions');
      return questions;
    } catch (e) {
      Logger.error('Failed to get questions by subject', error: e);
      return [];
    }
  }
  
  @override
  Future<QuestionModel> getQuestionById(String id) async {
    try {
      final question = _questionsBox.values.firstWhere(
        (q) => q.id == id,
        orElse: () => throw Exception('Question not found: $id'),
      );
      return question;
    } catch (e) {
      Logger.error('Failed to get question by ID', error: e);
      rethrow;
    }
  }
  
  @override
  Future<void> cacheQuestions(List<QuestionModel> questions) async {
    try {
      for (final question in questions) {
        await _questionsBox.put(question.id, question);
      }
      Logger.info('Cached ${questions.length} questions');
    } catch (e) {
      Logger.error('Failed to cache questions', error: e);
      rethrow;
    }
  }
}
