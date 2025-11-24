import 'package:hive/hive.dart';

part 'user_state.g.dart';

@HiveType(typeId: 5)
class UserState extends HiveObject {
  @HiveField(0)
  final bool hasCompletedOnboarding;

  @HiveField(1)
  final String preferredLanguage;

  @HiveField(2)
  final String themeMode; // 'light', 'dark', 'system'

  @HiveField(3)
  final int totalExercisesCompleted;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final DateTime lastActiveAt;

  UserState({
    this.hasCompletedOnboarding = false,
    this.preferredLanguage = 'en',
    this.themeMode = 'system',
    this.totalExercisesCompleted = 0,
    DateTime? createdAt,
    DateTime? lastActiveAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        lastActiveAt = lastActiveAt ?? DateTime.now();

  UserState copyWith({
    bool? hasCompletedOnboarding,
    String? preferredLanguage,
    String? themeMode,
    int? totalExercisesCompleted,
    DateTime? createdAt,
    DateTime? lastActiveAt,
  }) {
    return UserState(
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      themeMode: themeMode ?? this.themeMode,
      totalExercisesCompleted:
          totalExercisesCompleted ?? this.totalExercisesCompleted,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }
}
