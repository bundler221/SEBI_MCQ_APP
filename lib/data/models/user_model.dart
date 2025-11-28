import 'package:hive/hive.dart';
import '../../domain/entities/user.dart';

part 'user_model.g.dart';

@HiveType(typeId: 3)
class UserModel extends User {
  @HiveField(0)
  final String uid;
  
  @HiveField(1)
  final bool isPremium;
  
  @HiveField(2)
  final int aiUsedToday;
  
  @HiveField(3)
  final Map<String, int> weakTopics;
  
  @HiveField(4)
  final int quizzesTaken;
  
  @HiveField(5)
  final String? displayName;
  
  @HiveField(6)
  final String? email;
  
  @HiveField(7)
  final String? photoUrl;
  
  const UserModel({
    required this.uid,
    required this.isPremium,
    required this.aiUsedToday,
    required this.weakTopics,
    this.quizzesTaken = 0,
    this.displayName,
    this.email,
    this.photoUrl,
  }) : super(
          uid: uid,
          isPremium: isPremium,
          aiUsedToday: aiUsedToday,
          weakTopics: weakTopics,
          quizzesTaken: quizzesTaken,
          displayName: displayName,
          email: email,
          photoUrl: photoUrl,
        );
  
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      isPremium: json['premium'] as bool? ?? false,
      aiUsedToday: json['aiUsedToday'] as int? ?? 0,
      weakTopics: Map<String, int>.from(json['weakTopics'] ?? {}),
      quizzesTaken: json['quizzesTaken'] as int? ?? 0,
      displayName: json['displayName'] as String?,
      email: json['email'] as String?,
      photoUrl: json['photoUrl'] as String?,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'premium': isPremium,
      'aiUsedToday': aiUsedToday,
      'weakTopics': weakTopics,
      'quizzesTaken': quizzesTaken,
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
    };
  }
  
  factory UserModel.guest() {
    return const UserModel(
      uid: 'guest',
      isPremium: false,
      aiUsedToday: 0,
      weakTopics: {},
      quizzesTaken: 0,
    );
  }
  
  factory UserModel.fromEntity(User user) {
    return UserModel(
      uid: user.uid,
      isPremium: user.isPremium,
      aiUsedToday: user.aiUsedToday,
      weakTopics: user.weakTopics,
      quizzesTaken: user.quizzesTaken,
      displayName: user.displayName,
      email: user.email,
      photoUrl: user.photoUrl,
    );
  }
  
  @override
  UserModel copyWith({
    String? uid,
    bool? isPremium,
    int? aiUsedToday,
    Map<String, int>? weakTopics,
    int? quizzesTaken,
    String? displayName,
    String? email,
    String? photoUrl,
  }) {
    return UserModel(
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
