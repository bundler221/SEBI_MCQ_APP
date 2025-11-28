class AppConstants {
  // App Info
  static const String appName = 'SEBI Grade A IT Practice';
  static const String appVersion = '1.0.0';
  
  // Questions
  static const int initialQuestionsCount = 50;
  static const String questionsAssetPath = 'assets/data/questions.json';
  static const int questionsPerQuiz = 10;
  
  // Guest Limits
  static const int guestQuizLimit = 5;
  static const bool guestCanViewExplanations = false;
  static const bool guestCanViewWeakTopics = false;
  
  // Premium Features
  static const int premiumAIExplanationsPerDay = 10;
  static const int freeAIExplanationsPerDay = 0;
  
  // Firestore Collections (for future use)
  static const String firebaseCollectionQuestions = 'questions';
  static const String firebaseCollectionAttempts = 'attempts';
  static const String firebaseCollectionUsers = 'users';
  
  // Sync Settings
  static const int maxRetryAttempts = 5;
  static const Duration syncInterval = Duration(hours: 1);
  
  // Ad Settings
  static const bool showAdsToGuests = true;
  static const bool showAdsToPremium = false;
  static const int interstitialAdFrequency = 3; // Show after every 3 quizzes
}

// SEBI Grade A IT Subjects (Based on official syllabus)
enum SEBISubject {
  databaseConcepts,
  sqlQueries,
  programming,
  dataAnalytics,
  algorithms,
  networking,
  cyberSecurity,
  dataWarehousing,
  shellProgramming,
}

extension SEBISubjectExtension on SEBISubject {
  String get displayName {
    switch (this) {
      case SEBISubject.databaseConcepts:
        return 'Database Concepts';
      case SEBISubject.sqlQueries:
        return 'SQL Queries';
      case SEBISubject.programming:
        return 'Programming (Java/C++/Python)';
      case SEBISubject.dataAnalytics:
        return 'Data Analytics (Python/R)';
      case SEBISubject.algorithms:
        return 'Algorithms';
      case SEBISubject.networking:
        return 'Networking Concepts';
      case SEBISubject.cyberSecurity:
        return 'Information & Cyber Security';
      case SEBISubject.dataWarehousing:
        return 'Data Warehousing';
      case SEBISubject.shellProgramming:
        return 'Shell Programming';
    }
  }
  
  int get weightage {
    switch (this) {
      case SEBISubject.algorithms:
        return 30;
      case SEBISubject.programming:
        return 30;
      case SEBISubject.sqlQueries:
        return 10;
      case SEBISubject.dataAnalytics:
        return 10;
      case SEBISubject.networking:
        return 10;
      case SEBISubject.cyberSecurity:
        return 10;
      case SEBISubject.databaseConcepts:
        return 5;
      case SEBISubject.dataWarehousing:
        return 5;
      case SEBISubject.shellProgramming:
        return 5;
    }
  }
}

// Topic Maps (Based on SEBI syllabus)
class SEBITopics {
  static const Map<SEBISubject, List<String>> topicsBySubject = {
    SEBISubject.algorithms: [
      'Sorting Algorithms',
      'Searching Algorithms',
      'Greedy Algorithms',
      'Dynamic Programming',
      'Backtracking',
      'Divide and Conquer',
      'Pattern Searching',
      'Tree Traversals',
      'Graph Traversals',
    ],
    SEBISubject.databaseConcepts: [
      'Array',
      'Linked List',
      'Stack',
      'Queue',
      'Binary Tree',
      'Binary Search Tree',
      'Indexing',
      'Heap',
      'Hashing',
      'Matrix',
      'JSON Objects',
    ],
    SEBISubject.sqlQueries: [
      'SELECT',
      'VIEW',
      'TRUNCATE',
      'DELETE',
      'UPDATE',
      'ALTER',
      'Inner JOIN',
      'Outer JOINs',
      'Aggregate Functions',
      'UNION',
      'Nested Queries',
    ],
    SEBISubject.programming: [
      'Program Control',
      'Iteration',
      'Recursion',
      'Functions',
      'Scope of Variables',
      'Parameter Passing',
      'OOP Concepts',
      'Inheritance',
      'Class and Object',
      'Constructors',
      'Exception Handling',
    ],
    SEBISubject.dataAnalytics: [
      'Regex',
      'Slicing',
      'Data Reshaping',
      'DataFrames',
      'Dictionaries and Sets',
      'File Management',
      'Classes and Functions',
      'Data Mining',
      'Lists',
      'Charts and Graphs',
    ],
    SEBISubject.networking: [
      'ISO/OSI Stack',
      'LAN Technologies',
      'TCP/UDP',
      'IP Addressing',
      'Switches and Routers',
      'DNS',
      'SMTP',
      'HTTP',
      'Firewalls',
    ],
    SEBISubject.cyberSecurity: [
      'Cyber Attacks',
      'Software Development Security',
      'Network Security',
      'Authentication',
      'CIA Triad',
      'Network Audit',
      'Systems Audit',
    ],
    SEBISubject.dataWarehousing: [
      'Data Extraction',
      'Data Cleaning',
      'Data Transformation',
      'Data Loading',
      'Metadata',
      'Data Cube',
      'Data Mart',
      'Data Models',
    ],
    SEBISubject.shellProgramming: [
      'Shell Scripting Basics',
      'Shell Variables',
      'Shell Script Arguments',
      'If Statement',
      'Loops',
      'Return Statement',
      'Basic UNIX Commands',
    ],
  };
}

enum DifficultyLevel {
  easy,
  medium,
  hard,
}

extension DifficultyLevelExtension on DifficultyLevel {
  String get displayName {
    switch (this) {
      case DifficultyLevel.easy:
        return 'Easy';
      case DifficultyLevel.medium:
        return 'Medium';
      case DifficultyLevel.hard:
        return 'Hard';
    }
  }
}
