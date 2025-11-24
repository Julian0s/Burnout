import 'package:hive_flutter/hive_flutter.dart';
import '../models/message.dart';
import '../models/mood_entry.dart';
import '../models/task_item.dart';
import '../models/user_state.dart';

class StorageService {
  static const String _messagesBox = 'messages';
  static const String _moodEntriesBox = 'mood_entries';
  static const String _taskItemsBox = 'task_items';
  static const String _userStateBox = 'user_state';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(MessageSenderAdapter());
    Hive.registerAdapter(WidgetTypeAdapter());
    Hive.registerAdapter(MessageAdapter());
    Hive.registerAdapter(MoodEntryAdapter());
    Hive.registerAdapter(TaskItemAdapter());
    Hive.registerAdapter(UserStateAdapter());

    // Open boxes
    await Hive.openBox<Message>(_messagesBox);
    await Hive.openBox<MoodEntry>(_moodEntriesBox);
    await Hive.openBox<TaskItem>(_taskItemsBox);
    await Hive.openBox<UserState>(_userStateBox);
  }

  // Messages
  static Box<Message> get messagesBox => Hive.box<Message>(_messagesBox);

  static Future<void> saveMessage(Message message) async {
    await messagesBox.put(message.id, message);
  }

  static List<Message> getAllMessages() {
    return messagesBox.values.toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  static Future<void> clearMessages() async {
    await messagesBox.clear();
  }

  // Mood Entries
  static Box<MoodEntry> get moodEntriesBox =>
      Hive.box<MoodEntry>(_moodEntriesBox);

  static Future<void> saveMoodEntry(MoodEntry entry) async {
    await moodEntriesBox.put(entry.id, entry);
  }

  static List<MoodEntry> getAllMoodEntries() {
    return moodEntriesBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  static List<MoodEntry> getMoodEntriesInRange(DateTime start, DateTime end) {
    return moodEntriesBox.values
        .where((entry) =>
            entry.timestamp.isAfter(start) && entry.timestamp.isBefore(end))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  // Task Items
  static Box<TaskItem> get taskItemsBox => Hive.box<TaskItem>(_taskItemsBox);

  static Future<void> saveTaskItem(TaskItem task) async {
    await taskItemsBox.put(task.id, task);
  }

  static List<TaskItem> getAllTaskItems() {
    return taskItemsBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static List<TaskItem> getPendingTasks() {
    return taskItemsBox.values.where((task) => !task.isCompleted).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static Future<void> deleteTaskItem(String id) async {
    await taskItemsBox.delete(id);
  }

  // User State
  static Box<UserState> get userStateBox => Hive.box<UserState>(_userStateBox);

  static UserState getUserState() {
    return userStateBox.get('user', defaultValue: UserState())!;
  }

  static Future<void> saveUserState(UserState state) async {
    await userStateBox.put('user', state);
  }

  static Future<void> updateUserState(UserState Function(UserState) update) async {
    final currentState = getUserState();
    final newState = update(currentState);
    await saveUserState(newState);
  }

  // Clear all data
  static Future<void> clearAllData() async {
    await messagesBox.clear();
    await moodEntriesBox.clear();
    await taskItemsBox.clear();
  }
}
