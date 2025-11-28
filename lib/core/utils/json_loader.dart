import 'dart:convert';
import 'package:flutter/services.dart';
import '../errors/exceptions.dart';
import 'logger.dart';

class JsonLoader {
  static Future<List<dynamic>> loadJsonAsset(String path) async {
    try {
      Logger.info('Loading JSON from: $path');
      final String jsonString = await rootBundle.loadString(path);
      final dynamic jsonData = json.decode(jsonString);
      
      if (jsonData is List) {
        Logger.info('Successfully loaded ${jsonData.length} items from JSON');
        return jsonData;
      } else if (jsonData is Map && jsonData.containsKey('questions')) {
        final List<dynamic> questions = jsonData['questions'];
        Logger.info('Successfully loaded ${questions.length} questions from JSON');
        return questions;
      } else {
        throw CacheException('Invalid JSON format in $path');
      }
    } catch (e, stackTrace) {
      Logger.error('Failed to load JSON from $path', error: e, stackTrace: stackTrace);
      throw CacheException('Failed to load JSON from $path: $e');
    }
  }
  
  static Future<Map<String, dynamic>> loadJsonObject(String path) async {
    try {
      final String jsonString = await rootBundle.loadString(path);
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      throw CacheException('Failed to load JSON object from $path: $e');
    }
  }
}
