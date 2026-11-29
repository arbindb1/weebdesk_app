import 'package:hive/hive.dart';

class StreakModel extends HiveObject {
  StreakModel({required this.currentStreak, required this.lastPlayedDate});

  int currentStreak;
  DateTime? lastPlayedDate;
}

class StreakModelAdapter extends TypeAdapter<StreakModel> {
  @override
  final int typeId = 0;

  @override
  StreakModel read(BinaryReader reader) {
    final fieldCount = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < fieldCount; i++) reader.readByte(): reader.read(),
    };
    return StreakModel(
      currentStreak: fields[0] as int,
      lastPlayedDate: fields[1] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, StreakModel obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.currentStreak)
      ..writeByte(1)
      ..write(obj.lastPlayedDate);
  }
}
