import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import '../models/question_model.dart';
import '../models/attempt_model.dart';
import '../models/user_model.dart';
import '../models/tag_model.dart';
import '../../core/utils/logger.dart';

class HiveManager {
  static Future<void> registerAdapters() async {
    Hive.registerAdapter(QuestionModelAdapter());
    Hive.registerAdapter(AttemptModelAdapter());
    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(QuestionResultModelAdapter());
    Hive.registerAdapter(TagModelAdapter());
    Logger.info('Hive adapters registered');
  }
  
  static Future<void> openBoxes() async {
    await Hive.openBox<QuestionModel>('questions_box');
    await Hive.openBox<AttemptModel>('attempts_box');
    await Hive.openBox<UserModel>('user_box');
    Logger.info('All Hive boxes opened');
    
    // Load initial questions
    await _loadInitialQuestions();
  }
  
  static Future<void> _loadInitialQuestions() async {
    try {
      final questionsBox = Hive.box<QuestionModel>('questions_box');
      
      // Only load if empty
      if (questionsBox.isEmpty) {
        Logger.info('Loading initial questions from assets...');
        
        final jsonString = await rootBundle.loadString('assets/data/questions.json');
        Logger.info('Loading JSON from: assets/data/questions.json');
        
        final jsonData = json.decode(jsonString) as Map<String, dynamic>;
        final questionsList = jsonData['questions'] as List;
        
        Logger.info('Successfully loaded ${questionsList.length} questions from JSON');
        
        for (final questionJson in questionsList) {
          try {
            final question = QuestionModel.fromJson(questionJson as Map<String, dynamic>);
            await questionsBox.put(question.id, question);
          } catch (e) {
            Logger.error('Failed to parse question', error: e);
          }
        }
        
        Logger.info('Loaded ${questionsBox.length} questions from assets');
      } else {
        Logger.info('Questions already loaded: ${questionsBox.length} questions in box');
      }
      
      // Initialize guest user
      await _initializeGuestUser();
    } catch (e, stackTrace) {
      Logger.error('Failed to load initial questions', error: e, stackTrace: stackTrace);
    }
  }
  
  static Future<void> _initializeGuestUser() async {
    try {
      final userBox = Hive.box<UserModel>('user_box');
      
      if (!userBox.containsKey('current_user')) {
        final guestUser = UserModel.guest();
        await userBox.put('current_user', guestUser);
        Logger.info('Guest user initialized');
      }
    } catch (e) {
      Logger.error('Failed to initialize guest user', error: e);
    }
  }
  
  static Future<void> clearAllData() async {
    await Hive.box<QuestionModel>('questions_box').clear();
    await Hive.box<AttemptModel>('attempts_box').clear();
    await Hive.box<UserModel>('user_box').clear();
    Logger.info('All Hive boxes cleared');
  }
}
