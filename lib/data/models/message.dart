import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'message.g.dart';

@HiveType(typeId: 0)
enum MessageSender {
  @HiveField(0)
  user,
  @HiveField(1)
  ai,
  @HiveField(2)
  system,
}

@HiveType(typeId: 1)
enum WidgetType {
  @HiveField(0)
  none,
  @HiveField(1)
  breathing,
  @HiveField(2)
  moodTracker,
  @HiveField(3)
  taskChecklist,
}

@HiveType(typeId: 2)
class Message extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String content;

  @HiveField(2)
  final MessageSender sender;

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  final WidgetType? widgetType;

  @HiveField(5)
  final Map<String, dynamic>? widgetData;

  Message({
    String? id,
    required this.content,
    required this.sender,
    DateTime? timestamp,
    this.widgetType,
    this.widgetData,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  Message copyWith({
    String? id,
    String? content,
    MessageSender? sender,
    DateTime? timestamp,
    WidgetType? widgetType,
    Map<String, dynamic>? widgetData,
  }) {
    return Message(
      id: id ?? this.id,
      content: content ?? this.content,
      sender: sender ?? this.sender,
      timestamp: timestamp ?? this.timestamp,
      widgetType: widgetType ?? this.widgetType,
      widgetData: widgetData ?? this.widgetData,
    );
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String?,
      content: json['content'] as String,
      sender: MessageSender.values.firstWhere(
        (e) => e.name == json['sender'],
        orElse: () => MessageSender.ai,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
      widgetType: json['widgetType'] != null
          ? WidgetType.values.firstWhere(
              (e) => e.name == json['widgetType'],
              orElse: () => WidgetType.none,
            )
          : null,
      widgetData: json['widgetData'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'sender': sender.name,
      'timestamp': timestamp.toIso8601String(),
      'widgetType': widgetType?.name,
      'widgetData': widgetData,
    };
  }
}
