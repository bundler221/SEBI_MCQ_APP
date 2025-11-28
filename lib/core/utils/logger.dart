import 'package:flutter/foundation.dart';

class Logger {
  static void log(String message, {String tag = 'APP'}) {
    if (kDebugMode) {
      print('[$tag] ${DateTime.now().toIso8601String()} - $message');
    }
  }
  
  static void error(String message, {String tag = 'ERROR', Object? error, StackTrace? stackTrace}) {
    if (kDebugMode) {
      print('[$tag] ${DateTime.now().toIso8601String()} - $message');
      if (error != null) {
        print('Error details: $error');
      }
      if (stackTrace != null) {
        print('Stack trace: $stackTrace');
      }
    }
  }
  
  static void info(String message, {String tag = 'INFO'}) {
    log(message, tag: tag);
  }
  
  static void warning(String message, {String tag = 'WARNING', Object? error}) {
    if (kDebugMode) {
      print('[$tag] ${DateTime.now().toIso8601String()} - $message');
      if (error != null) {
        print('Warning details: $error');
      }
    }
  }
  
  static void debug(String message, {String tag = 'DEBUG'}) {
    log(message, tag: tag);
  }
}
