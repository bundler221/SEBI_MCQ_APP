class Tag {
  final String subject;
  final String topic;
  final String subtopic;
  
  Tag({
    required this.subject,
    required this.topic,
    required this.subtopic,
  });
  
  Tag copyWith({
    String? subject,
    String? topic,
    String? subtopic,
  }) {
    return Tag(
      subject: subject ?? this.subject,
      topic: topic ?? this.topic,
      subtopic: subtopic ?? this.subtopic,
    );
  }
}
