import 'package:hive/hive.dart';

part 'tag_model.g.dart';

@HiveType(typeId: 6)  // ✅ Changed from 3 to 6
class TagModel {
  @HiveField(0)
  final String subject;
  
  @HiveField(1)
  final String topic;
  
  @HiveField(2)
  final String subtopic;
  
  TagModel({
    required this.subject,
    required this.topic,
    required this.subtopic,
  });
  
  factory TagModel.fromJson(Map<String, dynamic> json) {
    return TagModel(
      subject: json['subject'] as String? ?? '',
      topic: json['topic'] as String? ?? '',
      subtopic: json['subtopic'] as String? ?? '',
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'subject': subject,
      'topic': topic,
      'subtopic': subtopic,
    };
  }
}
