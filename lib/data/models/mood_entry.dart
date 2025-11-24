import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'mood_entry.g.dart';

@HiveType(typeId: 3)
class MoodEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int level; // 1-10

  @HiveField(2)
  final DateTime timestamp;

  @HiveField(3)
  final String? note;

  MoodEntry({
    String? id,
    required this.level,
    DateTime? timestamp,
    this.note,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      id: json['id'] as String?,
      level: json['level'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'level': level,
      'timestamp': timestamp.toIso8601String(),
      'note': note,
    };
  }
}
