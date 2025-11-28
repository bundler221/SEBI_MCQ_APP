class User {
  final String uid;
  final bool isPremium;
  final int aiUsedToday;
  final Map<String, int> weakTopics;
  final int quizzesTaken;
  final String? displayName;
  final String? email;
  final String? photoUrl;
  
  const User({
    required this.uid,
    required this.isPremium,
    required this.aiUsedToday,
    required this.weakTopics,
    this.quizzesTaken = 0,
    this.displayName,
    this.email,
    this.photoUrl,
  });
  
  bool get isGuest => uid == 'guest';
  
  User copyWith({
    String? uid,
    bool? isPremium,
    int? aiUsedToday,
    Map<String, int>? weakTopics,
    int? quizzesTaken,
    String? displayName,
    String? email,
    String? photoUrl,
  }) {
    return User(
      uid: uid ?? this.uid,
      isPremium: isPremium ?? this.isPremium,
      aiUsedToday: aiUsedToday ?? this.aiUsedToday,
      weakTopics: weakTopics ?? this.weakTopics,
      quizzesTaken: quizzesTaken ?? this.quizzesTaken,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
