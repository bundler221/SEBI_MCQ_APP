import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app.dart';
import 'core/utils/logger.dart';
import 'data/db/hive_manager.dart';
import 'firebase_options.dart';
// ❌ REMOVE THIS:
// import 'services/ads/ad_service.dart';

// ✅ ADD THIS:
import 'services/ads/max_ad_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    Logger.info('Initializing Firebase...');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    Logger.info('Firebase initialized successfully');

    // ✅ REPLACE AdService with MaxAdService
    await MaxAdService.instance.init();
    Logger.info('MaxAdService initialized');

    Logger.info('Initializing Hive...');
    await Hive.initFlutter();
    await HiveManager.registerAdapters();
    await HiveManager.openBoxes();
    Logger.info('Hive initialized successfully');

    Logger.info('App initialized - Manual sync mode');

    runApp(
      const ProviderScope(
        child: MCQPracticeApp(),
      ),
    );
  } catch (e, stackTrace) {
    Logger.error('App initialization failed', error: e, stackTrace: stackTrace);
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text(
                    'Failed to initialize app',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('Error: $e'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
