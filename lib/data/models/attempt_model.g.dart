// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attempt_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AttemptModelAdapter extends TypeAdapter<AttemptModel> {
  @override
  final int typeId = 2;

  @override
  AttemptModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AttemptModel(
      clientAttemptId: fields[0] as String,
      questionResults: (fields[1] as List).cast<QuestionResultModel>(),
      score: fields[2] as int,
      createdAtClient: fields[3] as DateTime,
      status: fields[4] as String,
      subject: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, AttemptModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.clientAttemptId)
      ..writeByte(1)
      ..write(obj.questionResults)
      ..writeByte(2)
      ..write(obj.score)
      ..writeByte(3)
      ..write(obj.createdAtClient)
      ..writeByte(4)
      ..write(obj.status)
      ..writeByte(5)
      ..write(obj.subject);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttemptModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class QuestionResultModelAdapter extends TypeAdapter<QuestionResultModel> {
  @override
  final int typeId = 5;

  @override
  QuestionResultModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return QuestionResultModel(
      questionId: fields[0] as String,
      selectedAnswer: fields[1] as int,
      isCorrect: fields[2] as bool,
      topic: fields[3] as String?,
      subtopic: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, QuestionResultModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.questionId)
      ..writeByte(1)
      ..write(obj.selectedAnswer)
      ..writeByte(2)
      ..write(obj.isCorrect)
      ..writeByte(3)
      ..write(obj.topic)
      ..writeByte(4)
      ..write(obj.subtopic);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuestionResultModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
